--!strict

local RunService = game:GetService("RunService")

local ring = script.Parent
local spinSpeed = 4
while true do
	ring.CFrame = ring.CFrame * CFrame.Angles(math.rad(spinSpeed), 0, 0)
	RunService.Heartbeat:Wait()
end