--!strict
-- [PURSUITCORE ADAPTADO — SESION 19] GameModules.DamageModule ==================
-- ADAPTACION del DamageModule original de PursuitCore (work/nucleo/
-- StarterGui/GameModules/DamageModule/init.luau, 330 lineas) al equivalente TD.
--
-- QUE HACE EL ORIGINAL: Stun(victim, duration, knockback, sourcePosition, attacker)
--   * gira a la victima hacia el atacante (PivotTo lookAt),
--   * aplica LinearVelocity "StunVelocity" (knockback que decae por tween),
--   * Stats.StunTime = duration (el stun-logico lo lleva el round-system),
--   * sonidos + status indicator "Stunned",
--   * Damage(victim, amount, attacker, ...): resta vida, hitmarker al
--     atacante, sangrado visual, xp del DataManager.
--
-- ADAPTACION TD (equivalente, MISMA firma):
--   * Stun -> stunning.ApplyStun del TD (EL stun real del juego: tag
--     "stunned", WalkSpeed=0, knockback server-side, watchers, anti-repetition).
--     El puente ya sincroniza Stats.StunTime <-> tag "stunned" en ambos
--     sentidos, asi que aqui solo usamos la via oficial y la sincronizacion
--     ocurre sola. En TD stun SOLO aplica a killer-side (exe/minion) por
--     regla propia del hitReg (usuarios pursuit no stunan a otros usuarios).
--   * Damage -> señal "pursuitDamageRequested" del global/signals (el
--     listener del hitReg aplica la cadena oficial TD: evasion -> escudo ->
--     temporalHealth -> health + heridas + setHurtFrame). MISMA cadena
--     que ya usa el DealDamage del puente: una sola via de daño.
--   * Todo lo visual del original (LocalVisual "Bleed", indicadores,
--     hitmarkers) lo aplican los listeners TD ya existentes — no se duplica.
--   * DataManager.AwardPointsAndXP -> stub existente (no-op).
--   * SIN clamps R6: el knockback usa la potencia que trae cada moveset
--     tal cual (25 el Quick Swing, 25 el Wingbeat).
-- ============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")

local DamageModule = {}

-- DataManager stub (shipped as real file Server/ProfileFolder/DataManager.luau)
local dataManager: any = nil
if RunService:IsServer() then
	local ok, result = pcall(function()
		return require(ServerScriptService:WaitForChild("ProfileFolder"):WaitForChild("DataManager"))
	end)
	if ok then
		dataManager = result
	end
end

local statusIndicators: any = nil
do
	local ok, result = pcall(function()
		return require(script.Parent:WaitForChild("StatusEffectIndicators"))
	end)
	if ok then
		statusIndicators = result
	end
end

-- stunning del TD (la via oficial del stun)
local stunning: any = nil
if RunService:IsServer() then
	local gameFolder = ServerScriptService:FindFirstChild("game")
	if gameFolder then
		local stunScript = gameFolder:FindFirstChild("stunning")
		if stunScript then
			local ok, result = pcall(function()
				return require(stunScript)
			end)
			if ok then
				stunning = result
			end
		end
	end
end

-- señal "pursuitDamageRequested" en global/signals (la misma que usa el
-- DealDamage del puente; hitReg la escucha y aplica la cadena oficial TD)
local pursuitSignal: any = nil
if RunService:IsServer() then
	local globalFolder = ServerScriptService:FindFirstChild("global")
	local signalsFolder = globalFolder and globalFolder:FindFirstChild("signals")
	if signalsFolder then
		local existing = signalsFolder:FindFirstChild("pursuitDamageRequested")
		if existing and existing:IsA("BindableEvent") then
			pursuitSignal = existing
		end
	end
end

-- TD killer-side check: a quien puede golpear/stunear un User de PursuitCore
local function isKillerSide(victimModel: Model): boolean
	return victimModel:HasTag("exe") or victimModel:HasTag("minion") or victimModel:HasTag("decoy")
end

-- resolver el rig interno (visible) de una victima pursuit — el original
-- escribia Stats.StunTime del MODELO que le pasaban (en PursuitCore puro,
-- el modelo ES el rig). En TD el moveset recibe v4.Parent del HitboxModule:
-- para un exe TD es su character directo; para una victima pursuit anidada,
-- Stats vive en el avatar (character) — resolvemos hacia arriba.
local function resolveStatsContainer(victimModel: Instance): Model?
	local stats = victimModel:FindFirstChild("Stats")
	if stats then
		return victimModel :: Model
	end
	local ascendantModel = victimModel:FindFirstAncestorOfClass("Model")
	while ascendantModel do
		if ascendantModel:FindFirstChild("Stats") then
			return ascendantModel
		end
		local nextAscendant = ascendantModel:FindFirstAncestorOfClass("Model")
		if nextAscendant == ascendantModel then
			break
		end
		ascendantModel = nextAscendant
	end
	return nil
end

function DamageModule.Stun(victim: any, duration: any, knockback: any, sourcePosition: any, attacker: any): boolean
	if not victim or not victim.Parent then
		return false
	end
	if type(duration) ~= "number" or duration <= 0 then
		return false
	end

	-- modelo victima: el moveset pasa v4.Parent (modelo dueño de la parte
	-- golpeada); si nos pasan un Player, resolvemos su Character
	local victimModel = victim
	if typeof(victim) == "Instance" and victim:IsA("Player") then
		victimModel = victim.Character
	end
	if not victimModel or not victimModel.Parent then
		return false
	end

	-- Stats container (avatar para pursuit, character directo para TD)
	local statsContainer = resolveStatsContainer(victimModel)
	if not statsContainer then
		return false
	end

	-- girar la victima hacia el atacante (semantica original del PivotTo)
	if sourcePosition and typeof(sourcePosition) == "Vector3" then
		local victimRoot = statsContainer:FindFirstChild("HumanoidRootPart")
		if victimRoot and victimRoot:IsA("BasePart") then
			local flat = Vector3.new(sourcePosition.X - victimRoot.Position.X, 0, sourcePosition.Z - victimRoot.Position.Z)
			if flat.Magnitude > 0.05 then
				local targetCFrame = CFrame.lookAt(victimRoot.Position, victimRoot.Position + flat.Unit)
				pcall(function()
					victimModel:PivotTo(targetCFrame)
				end)
			end
		end
	end

	-- STUN por la via oficial del TD: ApplyStun (tag "stunned", velocidad 0,
	-- knockback server-side con su propia decaencia). El puente sincroniza
	-- Stats.StunTime <-> tag "stunned" (statsProvider.attachTagBridges) para
	-- que los movesets y el InputControl lean el stun que ellos esperan.
	local stunApplied = false
	if stunning and stunning.ApplyStun then
		local victimPlayer = Players:GetPlayerFromCharacter(statsContainer)
		if victimPlayer then
			-- para el stun TD la unidad de "duration" es SEGUNDOS de stun:
			-- el original usaba Stats.StunTime en segundos (1s = Quick Swing
			-- con 0.8-2s; 1.5s Wingbeat) — TD ApplyStun tambien usa segundos.
			local ok = pcall(function()
				stunning.ApplyStun(victimPlayer, duration, nil, nil, nil)
			end)
			stunApplied = ok
		elseif typeof(victim) == "Instance" and victim:IsA("Player") then
			local ok = pcall(function()
				stunning.ApplyStun(victim, duration, nil, nil, nil)
			end)
			stunApplied = ok
		end
	end

	-- knockback del moveset (potencia tal cual, sin clamps R6): si el stun
	-- oficial ya aplico el suyo, el del moveset se descarta para no duplicar
	-- (el knockback TD es parte de ApplyStun via knockbackInfo). Knockback
	-- manual solo cuando la via oficial no esta disponible.
	if not stunApplied and knockback and typeof(knockback) == "number" and sourcePosition then
		local victimRoot = statsContainer:FindFirstChild("HumanoidRootPart")
		if victimRoot and victimRoot:IsA("BasePart") then
			pcall(function()
				local direction = (victimRoot.Position - sourcePosition) * Vector3.new(1, 0, 1)
				if direction.Magnitude > 0.01 then
					local lv = Instance.new("LinearVelocity")
					lv.Attachment0 = victimRoot:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", victimRoot)
					lv.MaxAxesForce = Vector3.new(150000, 0, 150000)
					lv.VectorVelocity = direction.Unit * -knockback
					lv.Parent = victimRoot
					game:GetService("Debris"):AddItem(lv, 1)
				end
			end)
		end
	end

	-- indicador de estado (si el modulo adaptado existe): "Stunned" —
	-- la version TD la dibuja el sistema propio; aqui solo se informa
	if statusIndicators and statusIndicators.AddStatusEffectIndicator and attacker then
		local attackerPlayer = typeof(attacker) == "Instance" and attacker:IsA("Player") and attacker or nil
		if attackerPlayer then
			pcall(function()
				statusIndicators.AddStatusEffectIndicator(attackerPlayer, "Stunned", "rbxassetid://15865449793", duration)
			end)
		end
	end

	return stunApplied
end

function DamageModule.Damage(victim: any, amount: any, attacker: any, damageFlag: any): boolean
	if not victim or not victim.Parent then
		return false
	end
	if type(amount) ~= "number" or amount <= 0 then
		return false
	end

	local victimModel = victim
	if typeof(victim) == "Instance" and victim:IsA("Player") then
		victimModel = victim.Character
	end
	if not victimModel or not victimModel.Parent then
		return false
	end

	-- TD killer-side: un User de PursuitCore solo dana a exe/minion/decoy
	if not isKillerSide(victimModel) then
		return false
	end

	local victimPlayer = Players:GetPlayerFromCharacter(victimModel)
	if not victimPlayer then
		return false
	end

	-- via oficial TD: señal "pursuitDamageRequested" (hitReg listener aplica
	-- evasion -> escudo -> temporal -> health + heridas + setHurtFrame)
	if pursuitSignal then
		pursuitSignal:Fire(attacker, victimModel, amount)
		return true
	end

	-- fallback (senal no disponible): TakeDamage directo con el DamageMult
	local humanoid = victimModel:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 then
		local damageMult = humanoid:GetAttribute("DamageMult")
		if type(damageMult) == "number" then
			amount = amount * damageMult
		end
		pcall(function()
			humanoid:TakeDamage(amount)
		end)
		return true
	end
	return false
end

function DamageModule.ToggleRagdoll(victimModel: any, enable: any)
	-- equivalente TD del ragdoll del original: el estado TD de knock/ragdoll
	-- lo gestionan los sistemas propios del juego; este adaptador NO inventa
	-- un ragdoll paralelo (evitariamos pelear con el sistema real). No-op
	-- documentado: ningun moveset de Dante lo usa (verificado en el dump).
	return false
end

if dataManager and dataManager.AwardPointsAndXP then
	-- el moveset llama datamanager.AwardPointsAndXP(...) tras cada golpe —
	-- el stub ya es no-op; nada que hacer aqui (se mantiene la llamada del
	-- moveset intacta y silenciosa).
end

return DamageModule
