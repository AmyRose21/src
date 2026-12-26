-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- Original SourceAssetId: https://assetdelivery.roblox.com/v1/asset/?id=4959861186

-- ! Source from the asset above; the game may have edited it since.

script.Parent:WaitForChild("Humanoid").Died:Connect(function()
	local Effect
	for i,v in pairs(script.Parent:GetChildren()) do
		if v:IsA("BasePart") then
			v.BrickColor = BrickColor.new("Toothpaste")
			v.Transparency = 0.8
			v.Anchored = true
		end
	end
	for i,v in pairs(script.Parent:GetChildren()) do
		if v:IsA("Shirt") or v:IsA("Pants") then
			v:Destroy()
		end
	end
	for i,v in pairs(script.Parent:GetChildren()) do
		if v:IsA("Accessory") then
			v:Destroy()
		end
	end
	for i,v in pairs(script.Parent.Head:GetChildren()) do
		if v:IsA("Decal") then
			v:Destroy()
		end
	end
	for i,v in pairs(script.Parent:GetChildren()) do
		if v:IsA("BasePart") then
			v.Anchored = true
			Effect = script.Particles:Clone()
			Effect.Parent = v
			v.BrickColor = BrickColor.new("Toothpaste")
			v.Transparency = 1 
			wait(0.01)
		end
	end
	Effect.Enabled = true
	wait(0.5)
	Effect.Enabled = false
end)