--!strict

local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")

local collisionGroupName = "R6PlayersNoCollide"

local success, result = pcall(function()
	return PhysicsService:RegisterCollisionGroup(collisionGroupName)
end)

if not success then
	warn("Failed collisions")
	return
end

local collisionGroup = PhysicsService:GetCollisionGroupId(collisionGroupName)
if not collisionGroup then
	warn("ok brochacho")
	return
end

PhysicsService:CollisionGroupSetCollidable(collisionGroupName, collisionGroupName, false)

local function setupCharacterCollisions(character: any): ()
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		humanoid = character:WaitForChild("Humanoid", 5)
	end

	if humanoid and humanoid.RigType == Enum.HumanoidRigType.R6 then
		for _, part in ipairs(character:GetDescendants()) do
			if part:IsA("BasePart") then
				pcall(function()
					part.CollisionGroupId = collisionGroup
				end)
			end
		end
	end
end


local function onPlayerAdded(player: Player? | any): ()
	player.CharacterAdded:Connect(function(character: any)
		task.wait()
		setupCharacterCollisions(character)
	end)

	if player.Character then
		task.wait()
		setupCharacterCollisions(player.Character)
	end
end


for _, player in ipairs(Players:GetPlayers()) do
	if player.Character then
		task.wait()
		setupCharacterCollisions(player.Character)
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)