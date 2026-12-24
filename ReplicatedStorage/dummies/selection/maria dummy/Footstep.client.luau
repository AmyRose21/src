-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert/
local t = {
	[Enum.Material.Grass] = "rbxassetid://507863105",
	[Enum.Material.Metal] = "rbxassetid://944089664",
	[Enum.Material.DiamondPlate] = "rbxassetid://944089664",
	[Enum.Material.Pebble] = "rbxassetid://944090255",
	[Enum.Material.Wood] = "rbxassetid://944075408",
	[Enum.Material.WoodPlanks] = "rbxassetid://944075408",
	[Enum.Material.Plastic] = "rbxassetid://944075408",
	[Enum.Material.SmoothPlastic] = "rbxassetid://944075408",
	[Enum.Material.Sand] = "rbxassetid://944090255",
	[Enum.Material.Brick] = "rbxassetid://4981969796",
	[Enum.Material.Cobblestone] = "rbxassetid://4981969796",
	[Enum.Material.Concrete] = "rbxassetid://944075408",
	[Enum.Material.CorrodedMetal] = "rbxassetid://4981969796",
	[Enum.Material.Fabric] = "rbxassetid://4981969796",
	[Enum.Material.Foil] = "rbxassetid://4981969796",
	[Enum.Material.ForceField] = "rbxassetid://4981969796",
	[Enum.Material.Glass] = "rbxassetid://944075408",
	[Enum.Material.Granite] = "rbxassetid://944075408",
	[Enum.Material.Ice] = "rbxassetid://4981969796",
	[Enum.Material.Marble] = "rbxassetid://944075408",
	[Enum.Material.Neon] = "rbxassetid://4981969796",
	[Enum.Material.Slate] = "rbxassetid://944075408"
}
local v1 = script.Parent
local Humanoid = v1:WaitForChild("Humanoid")
local Running = v1:WaitForChild("HumanoidRootPart"):WaitForChild("Running")
Humanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(function() --[[ Line: 32 | Upvalues: Humanoid (copy), t (copy), Running (copy) ]]
	local v1 = t[Humanoid.FloorMaterial]
	if v1 then
		Running.SoundId = v1
	else
		Running.SoundId = "rbxasset://sounds/action_footsteps_plastic.mp3"
	end
end)