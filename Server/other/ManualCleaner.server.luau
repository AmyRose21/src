--!strict
-- ManualCleaner.server.luau
-- Ubicación: ServerScriptService
-- Descripción: Limpia forzosamente habilidades pegadas y residuos del mapa al recibir la señal.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

-- [CONFIGURACIÓN DE LIMPIEZA]
local TAGS_TO_REMOVE = {
	"healing", "speedBoostEnabled", "boostedSpeedEnabled", -- Cream
	"stunned", "iframes", "invincibility", -- Estados
	"charging", "pushing", "spinning", "gliding", "flying", "rolling", -- Acciones
	"grabbed", "grabbing", "heatWaveTarget", "canGrabPunch", -- Combate
	"blinded", "hallucinating" -- Efectos
}

local INSTANCES_TO_DESTROY = {
	"healTag", "shieldTag", "panicTimer", -- Tags Lógicos
	"knockback", "knockbackOrientation", -- Stun Physics
	"lunge", "lungeSlowdown", "spindashBoost", -- Sonic Physics
	"chargeBoost", "chargeOrientation", -- Kolossos Physics
	"liftBoost", "liftBoostAttack", "shadowBoost", -- Shadow Physics
	"glideBoost", "lockMovement", "jetpackBoost", -- Tails/Eggman Physics
	"fireTornadoBoost", "pushBoost", "rollBoost", "rollOrientation", -- Otros
	"waterShieldBoost", "linearVelocity", "attackBoost" -- Genericos
}

-- Configuración del Remote
local remotes = ReplicatedStorage:FindFirstChild("remotes")
if not remotes then
	remotes = Instance.new("Folder")
	remotes.Name = "remotes"
	remotes.Parent = ReplicatedStorage
end

local cleanRemote = remotes:FindFirstChild("DebugForceClean")
if not cleanRemote then
	cleanRemote = Instance.new("RemoteEvent")
	cleanRemote.Name = "DebugForceClean"
	cleanRemote.Parent = remotes
end

local function CleanMapDebris()
	-- Limpiar sangre y proyectiles del workspace
	-- Basado en tus scripts, la sangre se suele llamar "Blood" o ser partes sueltas.
	
	-- 1. Limpiar carpeta "currentMap" (donde bloodPool.luau pone la sangre)
	local gameFolder = Workspace:FindFirstChild("game")
	local currentMap = gameFolder and gameFolder:FindFirstChild("currentMap")
	
	if currentMap then
		for _, child in ipairs(currentMap:GetChildren()) do
			-- La sangre suele ser Part/MeshPart con nombre generico o específico
			if child.Name == "Blood" or child.Name == "Effect" or child.Name == "BloodPool" then
				child:Destroy()
			end
		end
	end

	-- 2. Limpiar Proyectiles sueltos
	for _, obj in ipairs(Workspace:GetChildren()) do
		if obj.Name == "pickUpHammer" or obj.Name == "orb" or obj.Name == "HeatwaveRadius" or obj.Name == "SuperHammerAuraZone" then
			obj:Destroy()
		end
		
		if obj:IsA("Model") and (string.find(obj.Name, "sensor") or string.find(obj.Name, "trap")) then
			-- Opcional: Limpiar trampas si quieres resetear todo
			-- obj:Destroy() 
		end
	end
end

local function CleanCharacter(player: Player)
	local char = player.Character
	if not char then return end

	local humanoid = char:FindFirstChildOfClass("Humanoid")
	
	-- 1. Remover Tags Lógicos
	for _, tag in ipairs(TAGS_TO_REMOVE) do
		if char:HasTag(tag) then
			char:RemoveTag(tag)
		end
	end

	-- 2. Destruir Instancias Físicas/Lógicas
	for _, desc in ipairs(char:GetDescendants()) do
		if table.find(INSTANCES_TO_DESTROY, desc.Name) then
			desc:Destroy()
		end
		
		-- Limpiar Motores de Agarre Bugueados
		if desc:IsA("Motor6D") and (desc.Name == "grabPart" or desc.Name == "eggmanGrabPart") then
			if desc.Part1 == nil then -- Si no agarra nada, es basura
				-- desc:Destroy() -- Descomentar si los agarres se bugean mucho
			end
		end
	end

	-- 3. Restaurar estado físico
	if humanoid then
		humanoid.PlatformStand = false
		humanoid.WalkSpeed = 16 -- Restaurar velocidad base segura
		humanoid.AutoRotate = true
	end
	
	-- 4. Limpiar efectos visuales en el personaje
	local head = char:FindFirstChild("head")
	if head then
		local face = head:FindFirstChild("face")
		-- Restaurar visibilidad si estaba invisible
		if face then 
			-- Lógica custom si es necesario
		end
	end
end

cleanRemote.OnServerEvent:Connect(function(player)
	-- [SEGURIDAD P0] Solo la dueña puede forzar la limpieza global. Antes:
	-- cualquiera podía resetear WalkSpeed/estado de TODOS los jugadores.
	if player.UserId ~= 9052988857 and player.Name ~= "AmyRose_Dm0" then
		return
	end
	
	print("[CLEANER] Solicitud de limpieza recibida de: " .. player.Name)
	
	-- 1. Limpiar Jugadores
	for _, p in ipairs(Players:GetPlayers()) do
		CleanCharacter(p)
	end
	
	-- 2. Limpiar Mapa
	CleanMapDebris()
	
	print("[CLEANER] Limpieza completada.")
end)