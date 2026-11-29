-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}

-- Variables
local localPlayer = game.Players.LocalPlayer
local replicatedStorage = game:GetService("ReplicatedStorage")
local displayPlayers = replicatedStorage:WaitForChild("displayPlayers")

v0.setGrab = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21) 
    v19.linkSwingToAnimation(v13.grab, v2.swing)
    local displayFolder = displayPlayers:FindFirstChild(localPlayer.Name)
    local v22 = nil
    local v23 = nil
    local v27 = {}
    local v28 = v20.createMobileButton("grabPunch", "sonicExeAttack", "reviveButton", false, nil, true)
    local l_grabPart_0 = v18.torso:WaitForChild("grabPart")
    local l_bind_0 = v1:WaitForChild("bind")
    local v31 = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v32 = v7:Create(l_bind_0.dualBind, v31, {
        Size = UDim2.new(1, 0, 1, 0), 
        Position = UDim2.new(0, 0, 0, 0)
    })
    
    -- ==========================================
    -- [SISTEMA DE DEBUG]
    -- ==========================================
    local DEBUG_MODE = true
    local function debugLog(msg)
        if DEBUG_MODE then
            print("[KOLOSSOS GRAB DEBUG] " .. tostring(msg))
        end
    end
    -- ==========================================
    
    -- Variables de control
    local canPunch = true
    local punchWindowActive = false
    local PUNCH_COOLDOWN = 0.7 
    local PUNCH_WINDOW_DURATION = 6 
    local uiTimeoutConnection = nil
    
    -- Variables de seguridad absoluta
    local stopConnection = nil
    local enabledConnection = nil
    local forcedTimeout = nil
    local isCancelling = false
    
    v0.cancelGrab = function()
        if isCancelling then return end
        isCancelling = true
        
        debugLog("Iniciando cancelGrab(). Limpiando estados...")
        
        if forcedTimeout then task.cancel(forcedTimeout) forcedTimeout = nil end
        if stopConnection then stopConnection:Disconnect() stopConnection = nil end
        if enabledConnection then enabledConnection:Disconnect() enabledConnection = nil end

        if v5:FindFirstChild("lunge") then
            v5.lunge:Destroy()
        end
        
        v13.grab:Stop(0.2)
        v13.grabbing:Stop(0.2)
        v13.grabbingEggman:Stop(0.2)
        v16:FireServer("cancelGrab")
        
        -- [FIX UI] Forzar reseteo de la UI
        if v12.grab and v12.grab[1] then
            v12.grab[1]:SetAttribute("active", false)
        end
        if v12.attack and v12.attack[1] then
            v12.attack[1].Visible = true
        end
        
        if v14 then
            v14:SetAttribute("canRun", true)
            v14:SetAttribute("canJump", true)
        end
        
        punchWindowActive = false
        canPunch = true
        
        -- Quitamos el Tag del personaje (v4 es el personaje)
        if v4:HasTag("canGrabPunch") then
            v4:RemoveTag("canGrabPunch")
        end
        
        if l_bind_0 then l_bind_0.Visible = false end
        if v28 then v28.Visible = false end
        v10:UnbindAction("grabPunch")
        
        if uiTimeoutConnection then
            task.cancel(uiTimeoutConnection)
            uiTimeoutConnection = nil
        end
        
        debugLog("cancelGrab() finalizado.")
        task.delay(0.1, function() isCancelling = false end)
    end
    
    v0.grab = function(v33)
        if v33 == Enum.UserInputState.Begin then
            if v12.grab[1]:GetAttribute("active") == false and v12.attack[1]:GetAttribute("active") == false and v12.charge[1]:GetAttribute("active") == false and v12.block[1]:GetAttribute("active") == false and v19.checkForCooldowns(v15, "kolossosGrabCooldown") == false and v5:FindFirstChild("knockback") == nil and not displayFolder:FindFirstChild("grappled") then
                debugLog("Condiciones cumplidas. Ejecutando agarre...")
                v19.secureLocalCooldowns(v15, "kolossosGrabCooldown")
                v16:FireServer("grab")
                task.delay(0.05, function()
                    v0.callGrab()
                end)
            end
        end
    end
    
    v0.callGrab = function()
        v12.grab[1]:SetAttribute("active", true)
        v13.attack:Stop(0.1)
        v19.syncHitboxes(v13.grab, {
            v18.arm1.hitbox, 
            v18.arm2.hitbox
        }, v27, v21, false, 1.4)
        table.clear(v27)
        
        if enabledConnection then enabledConnection:Disconnect() end
        enabledConnection = v12.grab[1]:GetAttributeChangedSignal("enabled"):Connect(function()
            if v12.grab[1]:GetAttribute("enabled") == false then
                v0.cancelGrab()
            end
        end)

        if stopConnection then stopConnection:Disconnect() end
        stopConnection = v13.grab.Stopped:Connect(function()
            -- [FIX GHOST MOTOR] Comprobamos el TAG verdadero, no el Motor6D base
            if not v4:HasTag("canGrabPunch") then
                debugLog("Animación .Stopped. No hay jugador atrapado. Cancelando...")
                v0.cancelGrab()
            else
                debugLog("Animación .Stopped, pero tenemos jugador atrapado. Ignorando...")
            end
        end)
        
        if forcedTimeout then task.cancel(forcedTimeout) end
        forcedTimeout = task.delay(1.1, function()
            if v12.grab[1]:GetAttribute("active") == true then
                if not v4:HasTag("canGrabPunch") then
                    debugLog("Forced Timeout (1.1s): No se atrapó a nadie. FORZANDO CANCELACIÓN.")
                    v0.cancelGrab()
                end
            end
        end)
    end
    
    local function attemptPunch(inputState)
        if inputState == Enum.UserInputState.Begin then
            if not punchWindowActive then return end
            if not canPunch then return end
            
            v32:Cancel()
            l_bind_0.dualBind.Position = UDim2.new(0, 0, -0.24, 0)
            l_bind_0.dualBind.Size = UDim2.new(1, 0, 1.361, 0)
            
            if v22 ~= nil and v4:HasTag("canGrabPunch") then
                local currentTargetName = v22.Name
                local targetChar = workspace:FindFirstChild(currentTargetName)
                
                if targetChar then
                    v13.grabPunch:Stop()
                    v13.grabPunchEggman:Stop()
                    
                    if v11:HasTag(targetChar, "eggman") then
                        v13.grabPunchEggman:Play(0.05, nil, 0.8)
                    else
                        v13.grabPunch:Play(0.05)
                    end
                    
                    task.delay(0.25, function()
                        if v22 and v22.Name == currentTargetName and v12.grab[1]:GetAttribute("active") then
                             local validTarget = workspace:FindFirstChild(currentTargetName)
                             if validTarget then
                                 v17:FireServer(validTarget)
                             end
                        end
                    end)
                    
                    canPunch = false
                    task.delay(PUNCH_COOLDOWN, function()
                        canPunch = true
                    end)
                end
            end
        elseif inputState == Enum.UserInputState.End then
            v32:Play()
        end
    end
    
    local function v39(v35, v36)
        if v35 == "grabPunch" then
            attemptPunch(v36)
        end
    end
    
    v23 = l_grabPart_0.ChildAdded:Connect(function(v42)
        -- [FIX INFALIBLE] Solo activa si el Motor6D tiene el nombre de un jugador real (ignora motores fantasmas)
        if v42.ClassName == "Motor6D" and v42.Parent ~= nil and game.Players:FindFirstChild(v42.Name) then
            debugLog("¡Objetivo atrapado de verdad! " .. v42.Name)
            if forcedTimeout then task.cancel(forcedTimeout) forcedTimeout = nil end

            if v5:FindFirstChild("lunge") then
                v5.lunge:Destroy()
            end
            v12.grab[1]:SetAttribute("active", true)
            v12.attack[1].Visible = false
            v22 = v42
            local v43 = workspace:FindFirstChild(v42.Name)
            if v43 and v11:HasTag(v43, "eggman") then
                v13.grabbingEggman:Play(0.2)
            else
                v13.grabbing:Play(0.2)
            end
            v14:SetAttribute("canRun", false)
            v14:SetAttribute("canJump", false)
            
            v4:AddTag("canGrabPunch")
            
            canPunch = true
            punchWindowActive = true
            
            if uiTimeoutConnection then task.cancel(uiTimeoutConnection) end
            uiTimeoutConnection = task.delay(PUNCH_WINDOW_DURATION, function()
                debugLog("Ventana de golpeos terminada (6s).")
                punchWindowActive = false
                canPunch = false 
                v28.Visible = false
                l_bind_0.Visible = false
            end)
            
            local v44 = nil
            local v45 = nil
            if v14:GetAttribute("currentActiveDevice") ~= "mobile" then
                l_bind_0.Visible = true
                if v14:GetAttribute("currentActiveDevice") == "computer" then
                    l_bind_0.bind.Visible = false
                    l_bind_0.dualBind.Visible = true
                elseif v14:GetAttribute("currentActiveDevice") == "xbox" or v14:GetAttribute("currentActiveDevice") == "playstation" then
                    l_bind_0.bind.Visible = true
                    l_bind_0.dualBind.Visible = false
                end
            end
            
            v44 = v3.Button1Down:Connect(function()
                attemptPunch(Enum.UserInputState.Begin)
                local v46 = false
                v46 = v3.Button1Up:Connect(function()
                    if v46 then v46:Disconnect() end
                    v46 = nil
                    attemptPunch(Enum.UserInputState.End)
                end)
            end)
            
            v10:BindActionAtPriority("grabPunch", v39, false, 2002, Enum.KeyCode.F, Enum.KeyCode.ButtonR2)
            v45 = v28.button.MouseButton1Click:Connect(function()
                attemptPunch(Enum.UserInputState.Begin)
            end)
            
            if v9.TouchEnabled then
                v28.Visible = true
            end
            
            local v49 = nil
            v49 = v42:GetPropertyChangedSignal("Parent"):Connect(function()
                if v42.Parent == nil then
                    debugLog("El jugador escapó/murió o finalizó el agarre. Soltando...")
                    if v44 then v44:Disconnect() end
                    if v45 then v45:Disconnect() end
                    if v49 then v49:Disconnect() end
                    
                    v0.cancelGrab()
                end
            end)
        end
    end)
    
    local boostConn
    boostConn = v13.grab:GetMarkerReachedSignal("boost"):Connect(function()
        if v14:GetAttribute("isRunning") ~= true or v6.MoveDirection.Magnitude < 0.1 then
            return
        end

        local v50_stoppedConn, v51_endConn, v52_steppedConn
        local v53_hasReachedEnd = false
        local v54_currentSpeed = 65 
        
        if v5:FindFirstChild("lunge") then
            v5.lunge:Destroy()
        end
        
        local originalRunSpeed = v14:GetAttribute("runningSpeed") or 41

        local l_LinearVelocity_0 = Instance.new("LinearVelocity")
        l_LinearVelocity_0.Name = "lunge"
        l_LinearVelocity_0.Attachment0 = v5:FindFirstChildOfClass("Attachment")
        l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
        l_LinearVelocity_0.MaxAxesForce = Vector3.new(45000, 0, 45000)
        l_LinearVelocity_0.Parent = v5

        v52_steppedConn = v8.Stepped:Connect(function()
            if v14:GetAttribute("isRunning") == true and v6.MoveDirection.Magnitude > 0.1 then
                if v53_hasReachedEnd then
                    if v54_currentSpeed < 85 then 
                        v54_currentSpeed = v54_currentSpeed + 1
                    end
                end
                l_LinearVelocity_0.VectorVelocity = v6.MoveDirection * v54_currentSpeed
            else
                l_LinearVelocity_0.VectorVelocity = Vector3.zero
            end
        end)

        v50_stoppedConn = v13.grab.Stopped:Connect(function()
            if v50_stoppedConn then v50_stoppedConn:Disconnect(); v50_stoppedConn = nil end
            if v51_endConn then v51_endConn:Disconnect(); v51_endConn = nil end
            if v52_steppedConn then v52_steppedConn:Disconnect(); v52_steppedConn = nil end

            if l_LinearVelocity_0 and l_LinearVelocity_0.Parent then
                l_LinearVelocity_0:Destroy()
            end

            v14:SetAttribute("runningSpeed", 15)

            task.delay(1.5, function()
                if v14 and v14.Parent then
                    if not v13.grab.IsPlaying then
                        v14:SetAttribute("runningSpeed", originalRunSpeed)
                    end
                end
            end)
        end)
        
        v51_endConn = v13.grab:GetMarkerReachedSignal("end"):Connect(function()
            v53_hasReachedEnd = true
            if v51_endConn then v51_endConn:Disconnect(); v51_endConn = nil end
        end)
    end)

    v6.Died:Connect(function()
        v0.cancelGrab()
    end)
end
return v0