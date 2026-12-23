-- Services
local Camera = workspace.CurrentCamera

local Players = game:GetService('Players')
local Replicated = game:GetService('ReplicatedStorage')

local UIS = game:GetService('UserInputService')
local TweenService = game:GetService('TweenService')
local RunService = game:GetService('RunService')
local Debris = game:GetService('Debris')

-- Character
local Player = Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild('Humanoid')
local Animator = Humanoid:WaitForChild('Animator')
local RootPart = Character:WaitForChild('HumanoidRootPart')

local Mouse = Player:GetMouse()

-- Assets
local Assets = Replicated.Assets
local Remote = Assets.Remotes.Ability

-- Variables
local Pressed = false

local CreateVel = require(Replicated.Modules.Shared.Velocity)

UIS.InputBegan:Connect(function(Input)
	if UIS:GetFocusedTextBox() then return end
	
	if Input.KeyCode == Enum.KeyCode.C then
		local Anim = Animator:LoadAnimation(Replicated.Spin)
		Anim:Play()
		
		Remote:FireServer('Xiangling')
	end
end)