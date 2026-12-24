-- Services
local Camera = workspace.CurrentCamera
local Replicated = game:GetService('ReplicatedStorage')
local TweenService = game:GetService('TweenService')
local Debris = game:GetService('Debris')

-- Assets
local Assets = Replicated.Assets
local Particles = Assets.Particles
local Meshes = Assets.Meshes

local Modules = script.Parent.Parent.Parent
local CameraShaker = require(Modules.Auxiliary.CameraShaker)
local BoltModule = require(Modules.Auxiliary.LightningBolt)
local SparksModule = require(Modules.Auxiliary.LightningBolt.LightningSparks)
local RockModule = require(Modules.Auxiliary.RockModule)

-- Functions
local CamShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(CF)
	Camera.CFrame = Camera.CFrame * CF
end)

local function PlaySound(Id, Volume, Parent, Duration)
	local s = Instance.new('Sound')
	s.SoundId = Id
	s.Volume = Volume
	s.Parent = Parent
	s:Play()
	Debris:AddItem(s, Duration or 1)
	return s
end

CamShake:Start()

return 
	function(...)

	local Parameters = {...}
	local Table = {
		{'rbxassetid://8085495824', 'rbxassetid://8085497649', 'rbxassetid://8085500784', 'rbxassetid://8085501916', 'rbxassetid://8085503013', 'rbxassetid://8085504232', 'rbxassetid://8085505431', 'rbxassetid://8085505431', 'rbxassetid://8085513823', 'rbxassetid://8085515188', 'rbxassetid://8085516591', 'rbxassetid://8085517428', 'rbxassetid://8085518688', 'rbxassetid://8085519966', ''} ,
		{'rbxassetid://8093600781', 'rbxassetid://8093600781', 'rbxassetid://8093604474', 'rbxassetid://8093603463', 'rbxassetid://8093605608', 'rbxassetid://8093607276', 'rbxassetid://8093608645', 'rbxassetid://8093609787', ''}
	}
	
	local Connection
	local StopSpinning = false
	
	task.wait(0.1)
	
	local Charge = Particles.Xiangling.Charge.Attachment:Clone()
	Charge.Parent = Parameters[1]
	Charge.Wind:Emit(10)
	Charge.WindDark:Emit(35)
	Debris:AddItem(Charge, 1)
	
	task.wait(0.55)
	
	PlaySound('rbxassetid://8486083330', 0.85, Parameters[1], 2)
	local FlameCharge = Particles.Xiangling.FlameCharge.Attachment:Clone()
	FlameCharge.Parent = Parameters[1]
	FlameCharge.Flames:Emit(50)
	FlameCharge.Flames1:Emit(50)
	TweenService:Create(FlameCharge.PointLight, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Brightness = 0}):Play()
	Debris:AddItem(FlameCharge, 1)
	
	local Pyronado = Particles.Xiangling.Pyronado:Clone()
	Pyronado:SetPrimaryPartCFrame(CFrame.new(Parameters[1].CFrame.Position) * CFrame.new(0, 1.5, 0))
	Pyronado.Parent = workspace.Effects
	TweenService:Create(Pyronado.Blade, TweenInfo.new(0.255, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), {Orientation = Pyronado.Blade.Orientation + Vector3.new(0, -360, 0)}):Play()
	
	task.spawn(function()
		Connection = game:GetService('RunService').RenderStepped:Connect(function()
			if not StopSpinning then
				Pyronado:SetPrimaryPartCFrame(Pyronado:GetPrimaryPartCFrame() * CFrame.Angles(0, math.rad(-4), 0))
			else
				Connection:Disconnect()
			end
		end)
	end)
end
