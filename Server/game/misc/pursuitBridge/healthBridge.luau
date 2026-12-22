--!native
--!strict
-- ============================================================
-- [NUEVO: PUENTE PURSUITCORE] healthBridge.luau
-- Puente de vida: displayPlayers.health (amo) <==> Humanoid (espejo).
--
-- Regla de oro del TD: la vida REAL de todos los personajes vive en
-- ReplicatedStorage.displayPlayers.<jugador>.health (NumberValue con
-- atributos maxHealth / temporalHealth). El Humanoid de PursuitCore
-- se convierte en ESPEJO de solo lectura para que su cliente
-- (HealthChanged, chequeos Health > 0, SpectateUI) funcione intacto.
--
-- Flujo 1 (TD -> espejo): hitReg/rounds/actions cambian el NumberValue
--   -> hp.Changed -> aplicamos el mismo % en Humanoid.Health.
-- Flujo 2 (PursuitCore -> TD): un moveset hace Humanoid:TakeDamage o
--   Health = X -> HealthChanged detecta dano -> lo re-inyectamos por
--   la via canonica del TD (hitReg.injectPursuitDamage) -> restauramos
--   el espejo. El Humanoid NUNCA guarda el resultado.
--
-- Flag __tdMirrorBusy: mientras el puente escribe el espejo, ignora los
-- eventos que el mismo provoca (evita bucle infinito de reescrituras).
--
-- Instalacion: Server/game/misc/pursuitBridge/healthBridge.luau
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")

local healthBridge = {}

-- [FIX MEMORIA] mismo patron que hitReg: tabla por UserId, desconexión
-- garantizada en PlayerRemoving y detach manual.
local bridges: { [number]: { conns: { RBXScriptConnection } } } = {}

local PENDING_KEY = "__tdMirrorBusy"
local MIRROR_TAG = "tdHealthMirror" -- marca que el espejo esta activo

-- Cantidad maxima de eventos de reescritura tolerados por golpe antes de
-- cortar (cinturon de seguridad anti-bucle; 3 es lo normal: take -> TD -> espejo).
local MAX_EVENTS_PER_HIT = 6
local eventCounter = 0
local lastEventReset = os.clock()

local function resetCounterIfNeeded()
	if os.clock() - lastEventReset > 1 then
		eventCounter = 0
		lastEventReset = os.clock()
	end
end

-- Mostrar la vida del TD en el Humanoid (incluir temporalHealth, igual
-- que hace el HUD del TD en healthbarShortcuts.luau:303-304).
local function applyMirror(hum: Humanoid, hp: NumberValue)
	local maxHealth = hp:GetAttribute("maxHealth") or 100
	local temporal = hp:GetAttribute("temporalHealth") or 0
	local shown = math.max(0, hp.Value + temporal)

	hum:SetAttribute(PENDING_KEY, true)
	hum.MaxHealth = math.max(1, maxHealth)
	hum.Health = math.clamp(shown, 0, maxHealth)
	hum:SetAttribute(PENDING_KEY, false)
end

function healthBridge.attach(player: Player)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local disp = displayPlayers:FindFirstChild(player.Name)
	local hp = disp and disp:FindFirstChild("health") :: NumberValue?
	if not (hum and hp) then
		return
	end

	-- re-attach limpio si ya habia uno (respawn / re-morph)
	healthBridge.detach(player)

	applyMirror(hum, hp)
	char:AddTag(MIRROR_TAG)

	local conns: { RBXScriptConnection } = {}

	-- Flujo 1: el TD cambio la vida -> reflejar en el espejo
	table.insert(conns, hp.Changed:Connect(function()
		if hum.Parent then
			applyMirror(hum, hp)
		end
	end))

	-- Flujo 2: algo escribio el Humanoid (via PursuitCore) -> redirigir
	table.insert(conns, hum.HealthChanged:Connect(function(newHealth: number)
		if hum:GetAttribute(PENDING_KEY) then
			return -- la escritura la provoco el propio puente
		end

		resetCounterIfNeeded()
		eventCounter += 1
		if eventCounter > MAX_EVENTS_PER_HIT then
			-- [FIX ANTI-BUCLE] algo externo esta bombeando escrituras:
			-- ignorar este ciclo y dejar que el amo (NumberValue) mande.
			task.defer(applyMirror, hum, hp)
			return
		end

		local shown = hp.Value + (hp:GetAttribute("temporalHealth") or 0)
		if newHealth < shown then
			-- dano entrante por via PursuitCore: reinyectar por el TD
			local incoming = shown - newHealth
			local hitReg = require(script.Parent.Parent.misc.hitReg)
			if hitReg.injectPursuitDamage then
				hitReg.injectPursuitDamage(player, incoming)
			else
				-- fallback si hitReg no expone aun la funcion: resta directa
				hp.Value = math.max(0, hp.Value - incoming)
			end
			task.defer(applyMirror, hum, hp)
		elseif newHealth > shown then
			-- curacion intentada por via PursuitCore: ignorar, restaurar
			task.defer(applyMirror, hum, hp)
		end
		-- newHealth == shown: escritura especular, nada que hacer
	end))

	bridges[player.UserId] = { conns = conns }

	-- mantener MaxHealth sincronizado si el TD cambia el maximo (items de
	-- vida en actions.server.luau:342-352 escriben el atributo maxHealth)
	table.insert(conns, hp:GetAttributeChangedSignal("maxHealth"):Connect(function()
		applyMirror(hum, hp)
	end))
end

function healthBridge.detach(player: Player)
	local bridge = bridges[player.UserId]
	if not bridge then
		return
	end
	for _, conn in ipairs(bridge.conns) do
		conn:Disconnect()
	end
	bridges[player.UserId] = nil

	local char = player.Character
	if char then
		char:RemoveTag(MIRROR_TAG)
	end
end

function healthBridge.isAttached(player: Player): boolean
	return bridges[player.UserId] ~= nil
end

-- [FIX MEMORIA] desconexión garantizada, igual que hitReg/damageCoroutines
Players.PlayerRemoving:Connect(function(player)
	healthBridge.detach(player)
end)

return healthBridge
