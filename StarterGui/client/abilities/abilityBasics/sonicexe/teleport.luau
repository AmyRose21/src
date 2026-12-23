local v0 = {}

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

v0.setTeleport = function(v1, v2, v3, _, _, v6, v7, v8, v9, v10, v11, v12, _, v14, v15, _, v17, v18, v19)
	local isTrickeryActive = false
	local TRICKERY_WINDUP = 1.8 

	v0.teleport = function(inputState)
		if inputState == Enum.UserInputState.Begin then
			-- [NUEVO] Evitar uso durante la invisibilidad
			if v1:HasTag("invisible") then return end
			
			if v15.checkForCooldowns(v9, "sonicExeTeleportCooldown") == false and not isTrickeryActive then
				v0.callTeleport()
			end
		end
	end

	v0.callTeleport = function()
		isTrickeryActive = true
		v15.secureLocalCooldowns(v9, "sonicExeTeleportCooldown")
		v11.teleport[1]:SetAttribute("active", true)
		v11.teleport[1].abilityText.Text = "TRICKERY"
		
		-- Avisar al servidor
		v12:FireServer("teleport")
		
		-- Ralentizar al EXE mientras se prepara el TP
		v8:SetAttribute("walkingSpeed", 6)
		v8:SetAttribute("runningSpeed", 8)
		
		-- Sonido de preparación local (el nuevo que pasaste)
		local hrp = v1:FindFirstChild("HumanoidRootPart") or v1.PrimaryPart
		if hrp then
			local prepSound = Instance.new("Sound")
			prepSound.SoundId = "rbxassetid://88631266198268" -- [SONIDO ACTUALIZADO]
			prepSound.Volume = 3
			prepSound.Parent = hrp 
			prepSound:Play()
			game:GetService("Debris"):AddItem(prepSound, TRICKERY_WINDUP)
		end

		-- Restaurar todo cuando termine el efecto
		task.delay(TRICKERY_WINDUP, function()
			isTrickeryActive = false
			
			-- Restaurar velocidad normal de Sonic.exe
			v8:SetAttribute("walkingSpeed", 16)
			v8:SetAttribute("runningSpeed", 45)
			
			v11.teleport[1]:SetAttribute("active", false)
			v11.teleport[1].abilityText.Text = ""
		end)
	end

	v3.Died:Connect(function()
		isTrickeryActive = false
	end)
end

return v0