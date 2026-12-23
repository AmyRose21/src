local v0 = {}
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

v0.setChargeChoke = function(character, collectionService, cooldownsFolder, abilityRemote, abilitiesUI, animationsTable, shortcuts, cameraModule)
    local isFlyingLocal = false
    local flightConn = nil
    local flyVel = nil
    local alignOri = nil
    local lastGhostTime = 0

    local function spawnGhost()
        if not character or not character.Parent then return end
        local ghostFolder = Instance.new("Folder")
        ghostFolder.Name = "ChargeGhost"
        ghostFolder.Parent = workspace.CurrentCamera
        
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Transparency < 1 then
                local wasArchivable = part.Archivable
                part.Archivable = true
                local clone = part:Clone()
                part.Archivable = wasArchivable
                
                if clone then
                    clone:ClearAllChildren()
                    clone.Anchored = true
                    clone.CanCollide = false
                    clone.CanQuery = false
                    clone.Massless = true
                    clone.Color = Color3.fromRGB(139, 0, 0) -- Rojo Oscuro Fantasma
                    clone.Material = Enum.Material.Neon
                    clone.Transparency = 0.4
                    if clone:IsA("MeshPart") then clone.TextureID = "" end
                    clone.CFrame = part.CFrame
                    clone.Parent = ghostFolder
                    
                    TweenService:Create(clone, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Transparency = 1}):Play()
                end
            end
        end
        Debris:AddItem(ghostFolder, 1.5)
    end

    v0.chargeChoke = function(inputState)
        if inputState == Enum.UserInputState.Begin and shortcuts.checkForCooldowns(cooldownsFolder, "sonicExeChargeChokeCooldown") == false then
            if isFlyingLocal then return end
            v0.callChargeChoke()
            shortcuts.secureLocalCooldowns(cooldownsFolder, "sonicExeChargeChokeCooldown")
            abilityRemote:FireServer("chargeChoke")
        end
    end

    v0.callChargeChoke = function()
	abilitiesUI.chargeChoke[1]:SetAttribute("active", true)
	task.delay(2.5, function()
		if abilitiesUI.chargeChoke[1]:GetAttribute("active") then
			isFlyingLocal = true
			animationsTable.chargeChoke:Play(0.1, nil, 1.5)
			lastGhostTime = tick()
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			local hrp = character:FindFirstChild("HumanoidRootPart")
			local cam = workspace.CurrentCamera
			if hrp and humanoid then
				humanoid.PlatformStand = true
				humanoid.AutoRotate = false
				
				flyVel = Instance.new("LinearVelocity")
				flyVel.Name = "ChargeFlyVel"
				flyVel.Attachment0 = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
				flyVel.ForceLimitMode = Enum.ForceLimitMode.PerAxis
				flyVel.MaxAxesForce = Vector3.new(100000, 100000, 100000)
				flyVel.Parent = hrp

				-- ELIMINAMOS AlignOri de aquí, ya no lo necesitamos

				if cameraModule then cameraModule.activateShiftLock() end
				
				if flightConn then flightConn:Disconnect() end
				flightConn = RunService.RenderStepped:Connect(function()
					if collectionService:HasTag(character, "stunned") or collectionService:HasTag(character, "dead") then
						v0.cancelChargeChoke()
						return
					end
					
					local lookDir = cam.CFrame.LookVector
					flyVel.VectorVelocity = lookDir * 115
					
					-- [SOLUCIÓN TIPO SPINDASH/DROPDASH]: Alineamos el cuerpo directamente a la cámara 
					hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + lookDir)
					
					if tick() - lastGhostTime >= 1 then
						lastGhostTime = tick()
						spawnGhost()
					end
				end)
			end
		end
	end)
end

    v0.cancelChargeChoke = function()
	abilitiesUI.chargeChoke[1]:SetAttribute("active", false)
	animationsTable.chargeChoke:Stop(0.2)
	isFlyingLocal = false
	if flightConn then flightConn:Disconnect(); flightConn = nil end
	if flyVel then flyVel:Destroy(); flyVel = nil end
	-- alignOri ya no existe, eliminamos la línea de alignOri:Destroy()
	
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.PlatformStand = false
		humanoid.AutoRotate = true
	end
	if cameraModule then
		cameraModule.deactivateShiftLock()
	end
end

    local conn1 = nil
    conn1 = collectionService:GetInstanceAddedSignal("ChargeChokeActive"):Connect(function(c)
        if c == character then
            local conn2 = nil
            conn2 = collectionService:GetInstanceRemovedSignal("ChargeChokeActive"):Connect(function(removedChar)
                if removedChar == character then
                    v0.cancelChargeChoke()
                    if conn2 then conn2:Disconnect() end
                end
            end)
        end
    end)
end

return v0