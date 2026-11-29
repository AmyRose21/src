local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")

-- Función Quirúrgica: Generar el Orbe (Spell Shard)
local function spawnSpellShard(abilityName: string, iconAssetId: number, spawnCFrame: CFrame)
	-- 1. Crear el Orbe Físico
	local orb = Instance.new("Part")
	orb.Name = "SpellShard_" .. abilityName
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.new(2.5, 2.5, 2.5)
	orb.Material = Enum.Material.Neon
	orb.Color = Color3.fromRGB(0, 255, 255) -- Cyan brillante (Estilo Zoe)
	orb.Transparency = 0.6
	orb.CanCollide = false
	orb.Anchored = true
	orb.CFrame = spawnCFrame * CFrame.new(0, 1.5, 0)
	orb.Parent = workspace
	
	-- 2. Partículas para darle ese toque mágico
	local sparkles = Instance.new("ParticleEmitter")
	sparkles.Texture = "rbxassetid://243098098"
	sparkles.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
	sparkles.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.8), NumberSequenceKeypoint.new(1, 0)})
	sparkles.Rate = 10
	sparkles.Speed = NumberRange.new(1, 3)
	sparkles.Lifetime = NumberRange.new(0.5, 1.5)
	sparkles.Parent = orb
	
	-- 3. Crear el BillboardGui (El icono que siempre mira a la cámara)
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.new(1.8, 0, 1.8, 0)
	billboard.AlwaysOnTop = true -- El icono se ve a través del neón del orbe
	billboard.LightInfluence = 0
	billboard.Parent = orb
	
	local icon = Instance.new("ImageLabel")
	icon.Size = UDim2.new(1, 0, 1, 0)
	icon.BackgroundTransparency = 1
	icon.Image = "rbxassetid://" .. tostring(iconAssetId)
	icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
	icon.Parent = billboard

	-- 4. Animación de levitación suave (Bobbing)
	local tweenInfo = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	local floatTween = TweenService:Create(orb, tweenInfo, {
		CFrame = orb.CFrame * CFrame.new(0, 1, 0)
	})
	floatTween:Play()

	-- 5. Lógica de Recolección (Touched)
	local debounce = false
	orb.Touched:Connect(function(hit)
		if debounce then return end
		
		local character = hit:FindFirstAncestorOfClass("Model")
		if character then
			-- VERIFICACIÓN ESTRICTA: Solo Amy Prime o Diva Doll pueden agarrarlo
			if character:GetAttribute("IsAmyPrime") or character:GetAttribute("DivaDoll") or character:GetAttribute("IsSallyTrue") or character:HasTag("amyrosefrontier") then
				debounce = true
				
				local player = Players:GetPlayerFromCharacter(character)
				if player then
					-- Efecto de sonido al recoger
					local sfx = Instance.new("Sound")
					sfx.SoundId = "rbxassetid://6007425121" -- Sonido de campana/magia (Ejemplo)
					sfx.Volume = 1.5
					sfx.Parent = character.PrimaryPart
					sfx:Play()
					Debris:AddItem(sfx, 2)
					
					-- [AQUÍ SE ENVIARÁ EL REMOTE AL CLIENTE PARA ACTUALIZAR LA GUI]
					-- Ejemplo: remoteThief:FireClient(player, "Collected", abilityName, iconAssetId)
					
					print("¡" .. player.Name .. " ha robado la habilidad: " .. abilityName .. "!")
				end
				
				orb:Destroy()
			end
		end
	end)

	-- Zoe's passive: The orb disappears after 40 seconds
	Debris:AddItem(orb, 40)
end