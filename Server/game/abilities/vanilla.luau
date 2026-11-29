--!strict
local vanilla = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local serverGameFolder = game.ServerScriptService:FindFirstChild("game")
local modules = game.ServerScriptService:FindFirstChild("modules")

local stunning = require(serverGameFolder:FindFirstChild("stunning"))
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects"))
local cooldowns = require(modules:FindFirstChild("cooldowns"))
local abilitiesRemote = ReplicatedStorage:WaitForChild("remotes"):WaitForChild("abilities")

local activeGrabs = {}

function vanilla.startGrab(player: Player)
	local character = player.Character
	if not character then return end
	character:AddTag("canGrabExe")
	task.delay(0.5, function()
		if character then character:RemoveTag("canGrabExe") end
	end)
end

function vanilla.initiateGrab(vanillaPlayer: Player, exePlayer: Player, vanillaChar: Model, exeChar: Model)
	if activeGrabs[vanillaPlayer] or exeChar:HasTag("grabbed") then return end
	
	vanillaChar:RemoveTag("canGrabExe")
	vanillaChar:AddTag("grabbing")
	exeChar:AddTag("grabbed")
	
	local vanillaRoot = vanillaChar:FindFirstChild("HumanoidRootPart")
	local exeRoot = exeChar:FindFirstChild("HumanoidRootPart")
	local exeHum = exeChar:FindFirstChildOfClass("Humanoid")
	if not vanillaRoot or not exeRoot or not exeHum then return end
	
	exeHum.PlatformStand = true
	for _, part in ipairs(exeChar:GetChildren()) do
		if part:IsA("BasePart") then part.Massless = true end
	end
	
	local weld = Instance.new("Motor6D")
	weld.Name = "VanillaGrabWeld"
	weld.Part0 = vanillaRoot
	weld.Part1 = exeRoot
	weld.C0 = CFrame.new(0, 0, -3.5) * CFrame.Angles(0, math.rad(180), 0)
	weld.Parent = vanillaRoot
	
	local grabData = {
		target = exeChar,
		targetPlayer = exePlayer,
		punches = 0,
		struggleCount = 0,
		weld = weld,
		connections = {}
	}
	activeGrabs[vanillaPlayer] = grabData
	
	-- Mecánica de Forcejeo (Mashing Space)
	table.insert(grabData.connections, exeHum:GetPropertyChangedSignal("Jump"):Connect(function()
		if exeHum.Jump then
			grabData.struggleCount += 1
			if grabData.struggleCount >= 10 then
				vanilla.releaseExe(vanillaPlayer)
			end
		end
	end))
	
	abilitiesRemote:FireClient(vanillaPlayer, "vanillaGrabSuccess")
	
	-- Timeout de 5 Segundos
	task.delay(5, function()
		if activeGrabs[vanillaPlayer] == grabData then
			vanilla.releaseExe(vanillaPlayer)
		end
	end)
end

function vanilla.punch(player: Player)
	local grabData = activeGrabs[player]
	if not grabData then return end
	
	grabData.punches += 1
	soundEffects.playSound(player, "hit")
	
	if grabData.punches >= 3 then
		vanilla.releaseExe(player)
	end
end

function vanilla.releaseExe(vanillaPlayer: Player)
	local grabData = activeGrabs[vanillaPlayer]
	if not grabData then return end
	
	local exeChar = grabData.target
	local vanillaChar = vanillaPlayer.Character
	local punches = grabData.punches
	
	for _, conn in ipairs(grabData.connections) do conn:Disconnect() end
	if grabData.weld then grabData.weld:Destroy() end
	
	if exeChar and exeChar.Parent then
		exeChar:RemoveTag("grabbed")
		local exeHum = exeChar:FindFirstChildOfClass("Humanoid")
		if exeHum then exeHum.PlatformStand = false end
		for _, part in ipairs(exeChar:GetChildren()) do
			if part:IsA("BasePart") then part.Massless = false end
		end
	end
	
	if vanillaChar then
		vanillaChar:RemoveTag("grabbing")
	end
	
	-- Aplicar Stun solo al soltar (1 segundo por cada golpe dado)
	if punches > 0 and exeChar and vanillaChar then
		local stunTime = punches * 1
		local exeRoot = exeChar:FindFirstChild("HumanoidRootPart")
		local vanRoot = vanillaChar:FindFirstChild("HumanoidRootPart")
		local dir = vanRoot and (exeRoot.Position - vanRoot.Position).Unit or Vector3.new(0,0,1)
		
		stunning.ApplyStun(grabData.targetPlayer, stunTime, vanillaChar, {
			vector = dir * 55 + Vector3.new(0, 20, 0),
			duration = 0.5,
			power = Vector3.new(20000, 20000, 20000)
		})
		soundEffects.playSound(vanillaPlayer, "stun")
	end
	
	activeGrabs[vanillaPlayer] = nil
	abilitiesRemote:FireClient(vanillaPlayer, "vanillaGrabEnd")
	cooldowns.createCooldown(vanillaPlayer, "vanillaGrabCooldown", 20)
end

return vanilla