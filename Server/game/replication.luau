--!strict

-- Top
local replication = {}

-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- Reference
local remotes = ReplicatedStorage:WaitForChild("remotes")
local isStudio = RunService:IsStudio()

-- Variables
local replicationRemote = remotes:WaitForChild("replication")
local unreliableReplicationRemote = remotes:WaitForChild("unreliableReplication")

-- Internal
function replication.handleReplication(player: Player?, ...): ()
	if player then
		replicationRemote:FireClient(player, ...)
		return
	end
	
	replicationRemote:FireAllClients(...)
end

function replication.handleUnreliableReplication(player: Player?, ...): ()
	if player then
		unreliableReplicationRemote:FireClient(player, ...)
		return
	end

	unreliableReplicationRemote:FireAllClients(...)
end

return replication