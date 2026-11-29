--!strict

local ServerStorage = game:GetService("ServerStorage")

local function clear()
	ServerStorage:FindFirstChild("guiBackup"):Destroy()
	ServerStorage:FindFirstChild("modguiOLD"):Destroy()
	ServerStorage:FindFirstChild("leakPreventionold"):Destroy()
end

task.spawn(clear)