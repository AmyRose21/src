--[[
    Author: Nextix (ne_tix)
    Date: 06/24/2025
    Description:
    NextixX1 — 4:53 AM
    Forwarded
    What if everyone was a car in td

    Sonic.EXE: The Disaster | Reborn  •  4:53 AM
    Just so you know
    This will be something in the panel.
    I found it funny.
]]

-- <- Services -> --
local Players = game:GetService('Players');

-- <- Private Variables -> --

-- <- Return -> --
return {
	Place = 'developerSettings',
	Permission = 1,
	Callback = function(Player: Player)
		for _, Value: Player in Players:GetChildren() do 
			if Value.Character then
				if Value:FindFirstChild('CarModel') then
					Value:FindFirstChild('CarModel'):Destroy();
				end
				--
				for _, Parts in Value.Character:GetDescendants() do 
					if Parts:IsA('BasePart') then
						Parts.Transparency = 1
					end
				end
				--
				local NewCarModel = script.CarModel:Clone();
				NewCarModel:PivotTo(Value.Character.PrimaryPart.CFrame * CFrame.Angles(0, math.rad(90), 0));
				NewCarModel.Parent = Value.Character
				--
				for _, Parts in NewCarModel:GetChildren() do 
					if Parts:IsA('BasePart') then
						Parts.CanCollide = false
						Parts.CanQuery = false
						Parts.CanTouch = false
						Parts.Anchored = false
						--
						local NewMotor = Instance.new('Motor6D');
						NewMotor.Part0 = Value.Character.HumanoidRootPart
						NewMotor.Part1 = Parts
						NewMotor.C0 = Value.Character.PrimaryPart.CFrame:ToObjectSpace(Parts.CFrame);
						NewMotor.C1 = CFrame.new();
						NewMotor.Parent = Parts
						--
						if math.random(1, 2) == 2 then
							Parts.Color = Color3.fromRGB(math.random(0, 255), math.random(0, 255), math.random(0, 255));
						end
					end
				end
			end
		end
	end,
}