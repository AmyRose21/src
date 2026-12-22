--!native
--!strict
-- ============================================================
-- [NUEVO: PUENTE PURSUITCORE] statsProvider.luau
-- Provisiona la carpeta Character.Stats que los movesets de PursuitCore
-- presuponen (verificado en el dump):
--   - InputControl/init.client.luau:68   char.Stats.Cooldowns:FindFirstChild(...)
--   - InputControl/init.client.luau:109  char.Stats.StunTime.Value <= 0
--   - LocalHitboxHandler.client.luau:65  Humanoid.Parent.Stats.IFrames.Value <= 0
--   - MainController:45                  char.Stats.Sprinting.CanSprintToggle
--   - movesets (Wingbeat:245-248)        Stats.Variables.* y Stats.Cooldowns
--
-- Sin esta carpeta, cualquier habilidad muere con "attempt to index nil
-- with 'Cooldowns'" — de ahi el provisionador.
--
-- Bridging bidireccional con el TD (tags/valores):
--   stunned (tag TD)   <==> Stats.StunTime (PursuitCore)
--   iframes (tag TD)   ==> Stats.IFrames   (solo lectura: TD manda)
--
-- Instalacion: Server/game/misc/pursuitBridge/statsProvider.luau
-- ============================================================

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local statsProvider = {}

-- [NUEVO: PURSUIT BRIDGE] modulo stunning del TD para stuns cruzados
local stunning = require(script.Parent.Parent.stunning)

-- Duracion por defecto de un stun TD (ARM_CANNON_STUN_DURATION en el
-- stunning.luau del TD = 8s) para que ambos lados stunneen igual.
local TD_STUN_DURATION = 8

local function numValue(name: string, parent: Instance, value: number): NumberValue
	local nv = Instance.new("NumberValue")
	nv.Name = name
	nv.Value = value
	nv.Parent = parent
	return nv
end

-- Crea un IntValue de cooldown por cada ModuleScript del moveset del
-- personaje PursuitCore (la forma que Wingbeat usa en su tabla Stats:
-- Cooldown = 0.1 se escribe en Character.Stats.Cooldowns.<NombreMove>).
local function buildCooldowns(movesetFolder: Folder?): { string }
	local names: { string } = {}
	if not movesetFolder then
		return names
	end
	for _, desc in ipairs(movesetFolder:GetDescendants()) do
		if desc:IsA("ModuleScript") and not desc.Name:find("^init$") then
			table.insert(names, desc.Name)
		end
	end
	return names
end

-- ============================================================
-- provision(character, pursuitName)
--   character  : el Model del jugador (player.Character)
--   pursuitName: nombre del moveset PursuitCore (ej. "Dante") bajo
--                ReplicatedStorage.CharacterMovesets.Users
-- ============================================================
function statsProvider.provision(character: Model, pursuitName: string)
	if character:FindFirstChild("Stats") then
		return -- ya provisionado (re-morph)
	end

	local stats = Instance.new("Folder")
	stats.Name = "Stats"

	-- Cooldowns: un IntValue por habilidad del moveset real
	local cooldowns = Instance.new("Folder")
	cooldowns.Name = "Cooldowns"
	cooldowns.Parent = stats

	local movesetRoot = ReplicatedStorage:FindFirstChild("CharacterMovesets")
	local moveset = movesetRoot and movesetRoot:FindFirstChild("Users") and
		movesetRoot.Users:FindFirstChild(pursuitName)
	for _, moveName in ipairs(buildCooldowns(moveset)) do
		numValue(moveName, cooldowns, 0)
	end
	-- movesets "General" de fallback (Zombies usa General)
	if not moveset then
		numValue("General", cooldowns, 0)
	end

	-- StunTime / IFrames: los chequeos de interrupcion
	local stunTime = numValue("StunTime", stats, 0)
	local iframes = numValue("IFrames", stats, 0)

	-- Sprinting + CanSprintToggle (MainController del cliente)
	local sprinting = Instance.new("BoolValue")
	sprinting.Name = "Sprinting"
	sprinting.Value = false
	sprinting.Parent = stats
	local sprintToggle = Instance.new("BoolValue")
	sprintToggle.Name = "CanSprintToggle"
	sprintToggle.Value = true
	sprintToggle.Parent = sprinting

	-- Variables por habilidad (Wingbeat crea las suyas aqui)
	local vars = Instance.new("Folder")
	vars.Name = "Variables"
	vars.Parent = stats

	stats.Parent = character
	character:SetAttribute("HasPursuitAdapter", true)

	-- ================= bridging de estado =================

	-- (A) TD aturde al PursuitCore -> moveset se interrumpe
	--     (InputControl line 109 chequea StunTime <= 0)
	CollectionService:GetInstanceAddedSignal("stunned"):Connect(function(tagged: Instance)
		if tagged ~= character then return end
		stunTime.Value = TD_STUN_DURATION
	end)
	CollectionService:GetInstanceRemovedSignal("stunned"):Connect(function(untagged: Instance)
		if untagged ~= character then return end
		stunTime.Value = 0
	end)

	-- (B) PursuitCore aturde (DamageModule.Stun escribe StunTime) ->
	--     activar el modulo stunning del TD para el resto de efectos
	-- (B) PursuitCore aturde (DamageModule.Stun escribe StunTime) ->
	--     activar stun.ApplyStun del TD (firma real: (target, duration,
	--     source, knockbackInfo?, damageKey?) -> (bool, string?))
	stunTime.Changed:Connect(function(newVal: number)
		if newVal > 0 and not character:HasTag("stunned") then
			pcall(function()
				stunning.ApplyStun(character, newVal, nil, nil, nil)
			end)
		elseif newVal <= 0 and character:HasTag("stunned") then
			-- el moveset termino su propio stun: liberar en el TD tambien
			character:RemoveTag("stunned")
		end
	end)

	-- (C) iframes del TD -> reflejar en Stats.IFrames para que el
	--     LocalHitboxHandler rechaste hits durante la invulnerabilidad
	CollectionService:GetInstanceAddedSignal("iframes"):Connect(function(tagged: Instance)
		if tagged ~= character then return end
		iframes.Value = 7 -- misma ventana que usa hitReg (task.wait(7))
	end)
	CollectionService:GetInstanceRemovedSignal("iframes"):Connect(function(untagged: Instance)
		if untagged ~= character then return end
		iframes.Value = 0
	end)
end

-- Limpieza: nada que desconectar aqui (las senales filtran por
-- identidad del character, y el character muere con el jugador),
-- pero exponemos detach para simetria con healthBridge.
function statsProvider.detach(character: Model)
	local stats = character:FindFirstChild("Stats")
	if stats then
		stats:Destroy()
	end
	character:SetAttribute("HasPursuitAdapter", nil)
end

return statsProvider
