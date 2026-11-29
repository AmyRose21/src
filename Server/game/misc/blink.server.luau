--!strict

-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Reference
local remotes = ReplicatedStorage:WaitForChild("remotes")

-- Variables
local blink = remotes:WaitForChild("blink")

blink.OnServerEvent:Connect(function(player: Player): ()
	local character = player.Character
	if not character then
		return
	end
	
	blink:FireAllClients(character)
end)