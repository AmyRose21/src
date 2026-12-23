-- Services
local Replicated = game:GetService('ReplicatedStorage')
local Debris = game:GetService('Debris')

-- Assets
local Assets = Replicated.Assets
local Remote = Assets.Remotes.Ability
local FXRemote = Assets.Remotes.FX

-- Modules
local Hitbox = require(script.Hitbox)
local MockPart = require(Replicated.Modules.Shared.MockPart)
local Bezier = require(Replicated.Modules.Shared.Bezier)

Remote.OnServerEvent:Connect(function(Player, Input, ...)
	local Character = Player.Character
	local RootPart = Character.HumanoidRootPart
	local Humanoid = Character.Humanoid
	
	local Parameters = {...}
	
	if Input == 'Xiangling' then
		local Sound = Instance.new('Sound')
		Sound.SoundId = 'rbxassetid://8477152736'
		Sound.Volume = 1.5
		Sound.Parent = RootPart
		Sound:Play()
		Debris:AddItem(Sound, 1)
		
		FXRemote:FireAllClients('Xiangling', RootPart)
	end
end)