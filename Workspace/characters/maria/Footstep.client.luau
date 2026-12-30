--[[
    MARIA · FOOTSTEPS  (client side)

    Footstep sound selection for the Maria character: whenever the material
    under the character (Humanoid.FloorMaterial) changes, the "Running" sound
    inside HumanoidRootPart gets the sound id mapped to that material in the
    table below, or Roblox's default plastic footsteps when the material has no
    entry.

    Runs without parameters; script.Parent is the character model. This script
    exists as two byte-identical copies (keep them identical):
      Workspace/characters/maria/Footstep.client.luau
      ReplicatedStorage/dummies/selection/maria dummy/Footstep.client.luau
]]
local footstepSoundIds = {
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
local character = script.Parent
local humanoid = character:WaitForChild("Humanoid")
local runningSound = character:WaitForChild("HumanoidRootPart"):WaitForChild("Running")
humanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
	local soundId = footstepSoundIds[humanoid.FloorMaterial]
	if soundId then
		runningSound.SoundId = soundId
	else
		runningSound.SoundId = "rbxasset://sounds/action_footsteps_plastic.mp3"
	end
end)
