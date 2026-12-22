--!native
--!strict
-- ============================================================
-- [NUEVO: PUENTE PURSUITCORE] pursuitHost.luau (ORQUESTADOR)
-- Monta el entorno minimo que los scripts de PursuitCore presuponen
-- y engancha cada personaje PursuitCore al TD:
--
--   1. remotes de compatibilidad bajo ReplicatedStorage.Remotes
--      (DealDamage, LocalVisual, Hitmarker, LocalHitbox, Controller,
--       DreamerEffectDisplay) — creados SOLO si no existen, con el
--      mismo patron si-falta del TD (joined.server.luau:134).
--   2. valores de compatibilidad: PlayerGui.LobbyGUI.SelectedUser y
--      GameData.RoundType (movesets y DamageModule los leen).
--   3. listener servidor de DealDamage — el validador real de
--      PursuitCore se perdio con el dump (scripts de servidor
--      imposibles de guardar), asi que AQUI lo escribimos nosotros
--      con el estandar del TD: rango + anti-spam + reinyeccion por
--      hitReg.injectPursuitDamage.
--   4. attach/detach por jugador de healthBridge + statsProvider +
--      faceBridge cuando el morph es PursuitCore.
--
-- Instalacion: Server/game/misc/pursuitBridge/pursuitHost.luau
-- Llamada desde morphs.server.luau (ver GUIA_SESION10.md, punto 4).
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local healthBridge = require(script.Parent.healthBridge)
local statsProvider = require(script.Parent.statsProvider)
local faceBridge = require(script.Parent.faceBridge)

local pursuitHost = {}

-- [NUEVO: SIGNAL] hitReg.server.luau es un Script (no ModuleScript): la
-- via canonica del TD para hablar entre scripts es la carpeta signals
-- (patron roundEnded). El host crea pursuitDamageRequested si falta y
-- hitReg escucha .Event — asi el puente nunca hace require de un Script.
local signalsFolder = ServerScriptService:WaitForChild("global"):WaitForChild("signals")

local function ensurePursuitSignal()
	local signal = signalsFolder:FindFirstChild("pursuitDamageRequested")
	if not signal then
		signal = Instance.new("BindableEvent")
		signal.Name = "pursuitDamageRequested"
		signal.Parent = signalsFolder
	end
	return signal :: BindableEvent
end

function pursuitHost.getPursuitDamageSignal(): BindableEvent
	return ensurePursuitSignal()
end

-- ================== 1. remotes de compatibilidad ==================
local COMPAT_REMOTES: { string } = {
	"DealDamage", "LocalVisual", "Hitmarker",
	"LocalHitbox", "Controller", "DreamerEffectDisplay",
}

local function ensureRemotes()
	local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotesFolder then
		remotesFolder = Instance.new("Folder")
		remotesFolder.Name = "Remotes"
		remotesFolder.Parent = ReplicatedStorage
	end
	for _, name in ipairs(COMPAT_REMOTES) do
		if not remotesFolder:FindFirstChild(name) then
			local remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = remotesFolder
		end
	end
	return remotesFolder
end

-- ================== 2. valores de compatibilidad ==================
-- SelectedUser: quien es el personaje PursuitCore activo del jugador
-- (InputControl lo lee para elegir moveset; DamageModule para skins).
local function ensureSelectedUser(player: Player, pursuitName: string)
	local lobby = player:FindFirstChild("PlayerGui") and
		player.PlayerGui:FindFirstChild("LobbyGUI")
	if not lobby then
		return -- el cliente PursuitCore creara el suyo; el host es best-effort
	end
	local selected = lobby:FindFirstChild("SelectedUser")
	if not selected then
		selected = Instance.new("StringValue")
		selected.Name = "SelectedUser"
		selected.Parent = lobby
	end
	(selected :: StringValue).Value = pursuitName
end

-- RoundType: DamageModule chequea "IWBTU"/"Versus". El TD no usa esos
-- modos: valor neutro "Classic" para que las ramas especiales no activen.
local function ensureRoundType()
	local gameData = ReplicatedStorage:FindFirstChild("GameData")
	if not gameData then
		gameData = Instance.new("Folder")
		gameData.Name = "GameData"
		gameData.Parent = ReplicatedStorage
	end
	local roundType = gameData:FindFirstChild("RoundType")
	if not roundType then
		roundType = Instance.new("StringValue")
		roundType.Name = "RoundType"
		roundType.Parent = gameData
	end
	(roundType :: StringValue).Value = "Classic"
end

-- ================== 3. validador servidor de DealDamage ==================
-- El moveset cliente pide aplicar dano; NOSOTROS validamos (el original
-- se perdio). Politica = estandar TD: rango limite + anti-spam +
-- reinyeccion por la via canonica. Parametro segun dump:
--   FireServer(victima, { Damage = n, ... })
local DEALDAMAGE_RANGE = 25 -- algo mas generoso que los 13 del TD melee
local DEALDAMAGE_COOLDOWN = 0.25
local dealDamageLast: { [number]: number } = {}

local function wireDealDamage(remotesFolder: Folder)
	local dealDamage = remotesFolder:FindFirstChild("DealDamage") :: RemoteEvent?

	dealDamage.OnServerEvent:Connect(function(attacker: Player, victim: any, payload: any)
		if not (attacker and attacker.Parent) then return end
		if typeof(victim) ~= "Instance" or not victim:IsA("Model") then return end

		local attackerChar = attacker.Character
		if not attackerChar or not attackerChar:GetAttribute("HasPursuitAdapter") then
			return -- solo personajes PursuitCore usan esta via
		end

		-- anti-spam por atacante
		local now = os.clock()
		if dealDamageLast[attacker.UserId] and now - dealDamageLast[attacker.UserId] < DEALDAMAGE_COOLDOWN then
			return
		end
		dealDamageLast[attacker.UserId] = now

		local victimPlayer = Players:GetPlayerFromCharacter(victim)
		if not victimPlayer then return end

		-- rango: distancia entre raices
		local aRoot = attackerChar:FindFirstChild("HumanoidRootPart") :: BasePart?
		local vRoot = victim:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not (aRoot and vRoot) then return end
		if (aRoot.Position - vRoot.Position).Magnitude > DEALDAMAGE_RANGE then
			return -- fuera de rango: descartar (anti-cheat basico)
		end

		-- objetivos invulnerables del TD
		if victim:HasTag("iframes") or victim:HasTag("invincibility")
			or victim:HasTag("dead") or victim:HasTag("downed") then
			return
		end

		local amount = 0
		if type(payload) == "table" and type(payload.Damage) == "number" then
			amount = math.max(0, payload.Damage)
		end
		if amount <= 0 then return end

		-- reinyectar por la via canonica del TD (evasion -> escudo ->
		-- temporal -> health + heridas + sonidos), via signal de hitReg
		ensurePursuitSignal():Fire(victimPlayer, amount)
	end)
end

-- ================== 4. attach / detach por jugador ==================
function pursuitHost.attach(player: Player, pursuitName: string)
	local char = player.Character
	if not char then
		return
	end

	ensureSelectedUser(player, pursuitName)
	statsProvider.provision(char, pursuitName)
	healthBridge.attach(player)
	faceBridge.attach(player)
	char:SetAttribute("PursuitCharacter", pursuitName)
end

function pursuitHost.detach(player: Player)
	healthBridge.detach(player)
	faceBridge.detach(player)
	local char = player.Character
	if char then
		statsProvider.detach(char)
		char:SetAttribute("PursuitCharacter", nil)
	end
	dealDamageLast[player.UserId] = nil
end

-- ================== arranque ==================
local remotesFolder = ensureRemotes()
ensureRoundType()
wireDealDamage(remotesFolder)

-- [FIX MEMORIA]
Players.PlayerRemoving:Connect(function(player)
	pursuitHost.detach(player)
end)

return pursuitHost
