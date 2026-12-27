local default = {}
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local HapticService = game:GetService("HapticService")
local localPlayer = Players.LocalPlayer
local character = (localPlayer.Character or localPlayer.CharacterAdded:Wait());
local currentCamera = game.Workspace.CurrentCamera
local client = script.Parent
local secondaryFolder = client:FindFirstChild("secondary")
local humanoid = character:WaitForChild("Humanoid")
local playerGui = localPlayer:WaitForChild("PlayerGui")
local statsConfig = playerGui:FindFirstChild("stats")
local cameraModule = require(secondaryFolder:FindFirstChild("camera"))

function default.removeStarterGuiStuff()
        StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
        StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
        StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
        StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu, false)
end

function default.setDeviceDetector()
        local stringForButtonA = UserInputService:GetStringForKeyCode(Enum.KeyCode.ButtonA)
        local connection = UserInputService.Changed:Connect(function()
                local lastInputType = UserInputService:GetLastInputType()
                stringForButtonA = UserInputService:GetStringForKeyCode(Enum.KeyCode.ButtonA)
                if lastInputType == Enum.UserInputType.Gamepad1 then
                        statsConfig:SetAttribute("currentActiveDevice", "xbox")
                        if stringForButtonA == "ButtonCross" then
                                statsConfig:SetAttribute("currentActiveDevice", "playstation")
                                return
                        end
                elseif lastInputType == Enum.UserInputType.MouseButton2 or lastInputType == Enum.UserInputType.MouseMovement then
                        statsConfig:SetAttribute("currentActiveDevice", "computer")
                        return
                elseif lastInputType == Enum.UserInputType.Touch then
                        statsConfig:SetAttribute("currentActiveDevice", "mobile")
                end
        end)
        if UserInputService.TouchEnabled then
                statsConfig:SetAttribute("currentActiveDevice", "mobile")
        elseif UserInputService.GamepadEnabled then
                statsConfig:SetAttribute("currentActiveDevice", "xbox")
                if stringForButtonA == "ButtonCross" then
                        statsConfig:SetAttribute("currentActiveDevice", "playstation")
                end
        elseif UserInputService.KeyboardEnabled then
                statsConfig:SetAttribute("currentActiveDevice", "computer")
        end
end

function default.resetControllerVibration()
        HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Small, 0)
        HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Large, 0)
        HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.LeftHand, 0)
        HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.RightHand, 0)
        HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.LeftTrigger, 0)
        HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.RightTrigger, 0)
end

function default.resetCamera()
        currentCamera.CameraType = Enum.CameraType.Custom
        currentCamera.CameraSubject = humanoid
        cameraModule.deactivateShiftLock()
        cameraModule.deactivateLookAtMouse()
end

function default.setCustomJumpButton(v12, v13, v14, v15, v16, _, v18)
        local v19 = nil
        local function v55(v20)
                local v21 = "rbxassetid://" .. 16897406308
                local l_TouchControlFrame_0 = v20:WaitForChild("TouchControlFrame")
                repeat
                        task.wait(0.1)
                until l_TouchControlFrame_0:FindFirstChild("JumpButton")
                local l_JumpButton_0 = l_TouchControlFrame_0.JumpButton
                local l_mobileButtonPositions_0 = v14:WaitForChild("mobileButtonPositions")
                local l_templateButton_0 = l_mobileButtonPositions_0.templateButton
                local l_Position_0 = l_JumpButton_0.Position
                local _ = l_JumpButton_0.Size
                local l_X_0 = v12.ViewportSize.X
                local l_Y_0 = v12.ViewportSize.Y
                local v30 = UDim2.new(0, l_X_0 - l_X_0 * 0.8, 0, l_Y_0 - l_Y_0 * 0.8)
                local v31 = nil
                v31 = v12:GetPropertyChangedSignal("ViewportSize"):Connect(function()
                        l_X_0 = v12.ViewportSize.X
                        l_Y_0 = v12.ViewportSize.Y
                        v30 = UDim2.new(0, l_X_0 - l_X_0 * 0.8, 0, l_Y_0 - l_Y_0 * 0.8)
                        default.changeSize(default.button1, 0.85, l_Position_0 - UDim2.new(0, l_X_0 * 0.12, 0, l_Y_0 * 0.05))
                        default.changeSize(default.button2, 0.65, l_Position_0 - UDim2.new(0, l_X_0 * 0.033, 0, l_Y_0 * 0.15))
                        default.changeSize(default.button3, 0.6, l_Position_0 - UDim2.new(0, l_X_0 * -0.06, 0, l_Y_0 * 0.14))
                        default.changeSize(default.button4, 0.5, l_Position_0 - UDim2.new(0, l_X_0 * -0.05, 0, l_Y_0 * 0.25))
                        default.changeSize(default.button5, 0.5, l_Position_0 - UDim2.new(0, l_X_0 * 0.033, 0, l_Y_0 * 0.27))
                        default.changeSize(default.button6, 0.5, l_Position_0 - UDim2.new(0, l_X_0 * 0.1, 0, l_Y_0 * 0.15))
                        default.changeSize(default.runButton, 0.5, UDim2.new(1, l_Position_0.X.Offset * 1.3, 0.89, 0))
                        default.changeSize(default.pingButton, 0.5, UDim2.new(1, l_Position_0.X.Offset * 1.8, 0.89, 0))
                        default.changeSize(default.reviveButton, 0.9, l_Position_0 - UDim2.new(0, l_X_0 * 0.25, 0, l_Y_0 * 0.05))
                        default.changeSize(default.downedButton, 0.8, l_Position_0 - UDim2.new(0, l_X_0 * 0.12, 0, l_Y_0 * 0.05))
                        v15.updateMobileButtonsData(v16)
                end)
                default.createButton = function(v32, v33, v34, v35)
                        local v36 = l_templateButton_0:Clone()
                        v36.Size = v30
                        v36.Visible = v34
                        v36.button.message.Text = v35
                        v36.button.Image = "rbxassetid://" .. v33
                        v36.button.PressedImage = "rbxassetid://" .. v33
                        v36.Name = v32
                        return v36
                end
                default.changeSize = function(v37, v38, v39)
                        local l_v30_0 = v30
                        local l_X_1 = l_v30_0.X
                        local l_Y_1 = l_v30_0.Y
                        v37.Size = UDim2.new(l_X_1.Scale * v38, l_X_1.Offset * v38, l_Y_1.Scale * v38, l_Y_1.Offset * v38)
                        v37.Position = v39
                        v37.Parent = l_mobileButtonPositions_0
                end
                default.button1 = default.createButton("button1", 11112471440, true, "ability1")
                default.changeSize(default.button1, 0.85, l_Position_0 - UDim2.new(0, l_X_0 * 0.12, 0, l_Y_0 * 0.05))
                default.button2 = default.createButton("button2", 11112462748, true, "ability2")
                default.changeSize(default.button2, 0.65, l_Position_0 - UDim2.new(0, l_X_0 * 0.033, 0, l_Y_0 * 0.15))
                default.button3 = default.createButton("button3", 11112493182, true, "ability3")
                default.changeSize(default.button3, 0.6, l_Position_0 - UDim2.new(0, l_X_0 * -0.06, 0, l_Y_0 * 0.14))
                default.button4 = default.createButton("button4", 11112559480, true, "ability4")
                default.changeSize(default.button4, 0.5, l_Position_0 - UDim2.new(0, l_X_0 * -0.05, 0, l_Y_0 * 0.25))
                default.button5 = default.createButton("button5", 11112559480, true, "ability5")
                default.changeSize(default.button5, 0.5, l_Position_0 - UDim2.new(0, l_X_0 * 0.033, 0, l_Y_0 * 0.27))
                default.button6 = default.createButton("button6", 11112559480, true, "ability6")
                default.changeSize(default.button6, 0.5, l_Position_0 - UDim2.new(0, l_X_0 * 0.1, 0, l_Y_0 * 0.15))
                default.runButton = default.createButton("runButton", 9341634922, true, "run")
                default.changeSize(default.runButton, 0.5, UDim2.new(1, l_Position_0.X.Offset * 1.3, 0.89, 0))
                default.pingButton = default.createButton("pingButton", 15039423524, true, "ping")
                default.changeSize(default.pingButton, 0.5, UDim2.new(1, l_Position_0.X.Offset * 1.8, 0.89, 0))
                default.reviveButton = default.createButton("reviveButton", 11216125120, true, "revive")
                default.changeSize(default.reviveButton, 0.9, l_Position_0 - UDim2.new(0, l_X_0 * 0.25, 0, l_Y_0 * 0.05))
                default.downedButton = default.createButton("downedButton", 11213118676, true, "downed")
                default.changeSize(default.downedButton, 0.8, l_Position_0 - UDim2.new(0, l_X_0 * 0.12, 0, l_Y_0 * 0.05))
                v15.updateMobileButtonsData(v16)
                if l_JumpButton_0:FindFirstChild("icon") == nil then
                        local l_ImageLabel_0 = Instance.new("ImageLabel")
                        local v44 = l_ImageLabel_0:Clone()
                        local v45 = l_ImageLabel_0:Clone()
                        l_ImageLabel_0.Name = "icon"
                        l_ImageLabel_0.Size = UDim2.new(1, 0, 1, 0)
                        l_ImageLabel_0.BackgroundTransparency = 1
                        l_ImageLabel_0.Image = v21
                        l_ImageLabel_0.ImageTransparency = 0.3
                        l_ImageLabel_0.Parent = l_JumpButton_0
                        v44.Name = "stains"
                        v44.ZIndex = -2
                        v44.BackgroundTransparency = 1
                        v44.ImageColor3 = Color3.fromRGB(0, 0, 0)
                        v44.Size = UDim2.new(1.6, 0, 1.7, 0)
                        v44.Position = UDim2.new(-0.3, 0, -0.3, 0)
                        v44.Image = "rbxassetid://9685346757"
                        v44.ImageTransparency = 0.5
                        v44.Parent = l_JumpButton_0
                        v45.Name = "ring"
                        v45.ZIndex = -2
                        v45.BackgroundTransparency = 1
                        v45.ImageColor3 = Color3.fromRGB(0, 0, 0)
                        v45.Size = UDim2.new(1.1, 0, 1.1, 0)
                        v45.Position = UDim2.new(-0.05, 0, -0.05, 0)
                        v45.Image = "rbxassetid://12074939493"
                        v45.ImageTransparency = 0.2
                        v45.Parent = l_JumpButton_0
                end
                local l_Position_1 = l_JumpButton_0.icon.Position
                local l_Size_1 = l_JumpButton_0.icon.Size
                local _ = UDim2.new(l_Position_1.X.Scale, l_Position_1.X.Offset * 1.1, l_Position_1.Y.Scale, l_Position_1.Y.Offset * 1.1)
                local _ = UDim2.new(l_Size_1.X.Scale, l_Size_1.X.Offset * 1.1, l_Size_1.Y.Scale, l_Size_1.Y.Offset * 1.1)
                local v50 = TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
                local v51 = nil
                local v52 = nil
                local v53 = nil
                local v54 = nil
                v52 = l_JumpButton_0.MouseButton1Down:Connect(function()
                        if v51 ~= nil then
                                v51:Cancel()
                        end
                        l_JumpButton_0.icon.Size = UDim2.new(1.2, 0, 1.2, 0)
                        l_JumpButton_0.icon.Position = UDim2.new(-0.115, 0, -0.115, 0)
                end)
                v53 = l_JumpButton_0:GetPropertyChangedSignal("Visible"):Connect(function()
                        if l_JumpButton_0.Visible == false then
                                if v51 ~= nil then
                                        v51:Cancel()
                                end
                                v51 = v18:Create(l_JumpButton_0.icon, v50, {
                                        Size = UDim2.new(1, 0, 1, 0),
                                        Position = UDim2.new(0, 0, 0, 0)
                                })
                                v51:Play()
                        end
                end)
                v54 = l_JumpButton_0.MouseButton1Up:Connect(function()
                        if v51 ~= nil then
                                v51:Cancel()
                        end
                        v51 = v18:Create(l_JumpButton_0.icon, v50, {
                                Size = UDim2.new(1, 0, 1, 0),
                                Position = UDim2.new(0, 0, 0, 0)
                        })
                        v51:Play()
                end)
                l_JumpButton_0.ImageTransparency = 1
                if l_JumpButton_0:FindFirstChild("icon") then
                        l_JumpButton_0.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
                end
        end
        if v13:FindFirstChild("TouchGui") then
                v55(v13.TouchGui)
        end
        v19 = v13.ChildAdded:Connect(function(v56)
                if v56.Name == "TouchGui" then
                        v55(v56)
                end
        end)
end

function default.clearObjectsOnMapRemoval(v57)
        local v58 = nil
        v58 = v57.ChildRemoved:Connect(function(v59)
                if v59.ClassName == "Folder" then
                        v57:ClearAllChildren()
                end
        end)
end

function default.setMovementReplication(v60, v61, v62, v63, v64, v65, v66)
        local v67 = nil
        local v68 = nil
        local v69 = nil
        local v70 = false
        local v71 = TweenInfo.new(0.06, Enum.EasingStyle.Linear)
        local function v79(v72)
                local v73 = nil
                local v74 = nil
                v73 = v72.ChildAdded:Connect(function(v75)
                        if v75.Name == "grabbed" or v75.Name == "grabbing" or v75.Name == "grappled" or v75.Name == "grappling" or v75.Name == "peelOutCarrying" or v75.Name == "pushed" or v75.Name == "pushing" or v75.Name == "Pickup" or v75.Name == "ThiefPickup" or v75.Name == "Psychokinesis" or v75.Name == "SilverThrown" then
                                local l_HumanoidRootPart_0 = workspace:WaitForChild(v72.Name):WaitForChild("HumanoidRootPart")
                                l_HumanoidRootPart_0.Anchored = false
                                local v77 = nil
                                do
                                        local l_v77_0 = v77
                                        l_v77_0 = v75.Destroying:Connect(function()
                                                l_v77_0:Disconnect()
                                                l_v77_0 = nil
                                                l_HumanoidRootPart_0.Anchored = false
                                        end)
                                end
                        end
                end)
                v74 = v72.Destroying:Connect(function()
                        v74:Disconnect()
                        v74 = nil
                        v73:Disconnect()
                        v73 = nil
                end)
        end
        v67 = v65.ChildAdded:Connect(function(v80)
                v79(v80)
        end)
        for _, v82 in pairs(v65:GetChildren()) do
                v79(v82)
        end
        v68 = v66.OnClientEvent:Connect(function(v83, v84)
                if v83 ~= nil and v84 ~= nil and v83:FindFirstChild("HumanoidRootPart") then
                        local l_HumanoidRootPart_1 = v83.HumanoidRootPart
                        if v83 ~= v60 and v65:FindFirstChild(v83.Name) then
                                local v86 = v65[v83.Name]
                                if v86:FindFirstChild("grabbed") == nil and v83:FindFirstChild("grabbing") == nil and v86:FindFirstChild("grappled") == nil and v83:FindFirstChild("grappling") == nil and v86:FindFirstChild("peelOutCarrying") == nil and v86:FindFirstChild("pushed") == nil and v86:FindFirstChild("pushing") == nil and v86:FindFirstChild("Pickup") == nil and v86:FindFirstChild("ThiefPickup") == nil and v86:FindFirstChild("Psychokinesis") == nil and v86:FindFirstChild("SilverThrown") == nil then
                                        l_HumanoidRootPart_1.Anchored = true
                                        v63:Create(l_HumanoidRootPart_1, v71, {
                                                CFrame = v84
                                        }):Play()
                                        return
                                else
                                        l_HumanoidRootPart_1.Anchored = false
                                        return
                                end
                        elseif v83 ~= v60 and v65:FindFirstChild(v83.Name) == nil then
                                l_HumanoidRootPart_1.Anchored = false
                        end
                end
        end)
        v69 = v64.RenderStepped:Connect(function()
                if v70 == false then
                        v70 = true
                        if v60 and v62:HasTag(v60, "morphed") then
                                v66:FireServer(v61.CFrame)
                        end
                        task.wait(0.03)
                        v70 = false
                end
        end)
end

function default.setResetButton(v87, v88, v89, v90)
        local v91 = nil
        local v92 = nil
        if v88:HasTag(v89, "exe") then
                pcall(function()
                        v87:SetCore("ResetButtonCallback", false)
                end)
        else
                pcall(function()
                        v87:SetCore("ResetButtonCallback", true)
                end)
        end
        v91 = v88:GetInstanceAddedSignal("exe"):Connect(function(v93)
                if v93 == v89 then
                        v87:SetCore("ResetButtonCallback", false)
                end
        end)
        v92 = v90.Died:Connect(function()
                v87:SetCore("ResetButtonCallback", true)
        end)
end

function default.removeDefaultScripts(v94)
        if v94:FindFirstChild("RbxCharacterSounds") then
                v94.RbxCharacterSounds:Destroy()
        end
end

function default.hideOwnNametag(v95)
        if v95:FindFirstChild("nametag") then
                v95:WaitForChild("nametag").Enabled = false
                return
        else
                local v96 = nil
                v96 = v95.ChildAdded:Connect(function(v97)
                        if v97.Name == "nametag" then
                                v96:Disconnect()
                                v96 = nil
                                v97.Enabled = false
                        end
                end)
                return
        end
end

function default.setDebugStuff(v98, v99, v100, v101, v102, v103, morphRemote, expressionsRemote, actionsRemote, v106, v107)
        if not v99.Value then
                return
        end
        v101.Parent.Visible = true
        if v107.debugMode.Value then
                for _, characterName in pairs(v101:GetChildren()) do
                        if characterName.ClassName == "TextButton" then
                                local connected = false
                                characterName.MouseButton1Click:Connect(function()
                                        if not connected then
                                                connected = true
                                                v101.Visible = false
                                                v103.Visible = true
                                                morphRemote:FireServer(characterName.Name)
                                        end
                                end)
                        end
                end
                for _, actionName in pairs(v101.Parent.actions:GetChildren()) do
                        if actionName.ClassName == "TextButton" then
                                actionName.MouseButton1Click:Connect(function()
                                        actionsRemote:FireServer("debug", actionName.Name)
                                end)
                        end
                end
        else
                v101.Visible = false
        end
        for _, expression in pairs(v102:GetDescendants()) do
                if expression.ClassName == "TextButton" then
                        expression.MouseButton1Click:Connect(function()
                                expressionsRemote:FireServer(expression.Name)
                        end)
                end
        end
        local cooldownConnection
        cooldownConnection = v106.ChildAdded:Connect(function(v118)
                if v118.Name == v98.Name then
                        local l_cooldowns_0 = v118:WaitForChild("cooldowns")
                        cooldownConnection:Disconnect()
                        l_cooldowns_0.ChildAdded:Connect(function(cooldownChild)
                                local v124 = string.split(cooldownChild.Name, "local_")
                                local v125 = v100.template:Clone()
                                v125.text.Text = cooldownChild.Name .. " (" .. cooldownChild.Value .. "s)"
                                v125.Visible = true
                                v125.Parent = v100
                                if #v124 == 2 then
                                        v125.text.TextColor3 = Color3.fromRGB(255, 255, 0)
                                end
                                local valueConnection
                                valueConnection = cooldownChild:GetPropertyChangedSignal("Value"):Connect(function()
                                        v125.text.Text = cooldownChild.Name .. " (" .. cooldownChild.Value .. "s)"
                                end)
                                local destroyConnection
                                destroyConnection = cooldownChild.Destroying:Connect(function()
                                        v125:Destroy()
                                        valueConnection:Disconnect()
                                        destroyConnection:Disconnect()
                                end)
                        end)
                end
        end)
end

function default.setTiltingSystem(v126, v127, v128, v129, v130)
        v128:GetInstanceAddedSignal("morphed"):Connect(function(v131)
                if v131 == v126 then
                        -- [FIX SESION 21c] Rigs sin folder "torso" (Dante/PursuitCore R15):
                        -- el WaitForChild infinito colgaba este hilo para siempre
                        -- ("Infinite yield possible on 'Workspace.<jugador>:WaitForChild("torso")'",
                        -- la línea 414 de la consola). El tilting es cosmético: si no
                        -- hay torso en 5s, no hay inclinación y el juego sigue igual.
                        local torsoFolder = v126:WaitForChild("torso", 5)
                        if not torsoFolder then
                                return
                        end
                        local l_torso_0 = torsoFolder:WaitForChild("torso", 5)
                        if not l_torso_0 then
                                return
                        end

                        -- [BÚSQUEDA ROBUSTA DE MOTOR6D 'main']:
                        -- Evita congelamiento infinito tanto en Rigs clásicos como en Rigs modernos (torso > Torso > main)
                        local function findMainMotor(character, rootPart)
                                local motor = rootPart:FindFirstChild("main")
                                if motor and motor:IsA("Motor6D") then
                                        return motor
                                end
                                local torsoFolder = character:FindFirstChild("torso")
                                local physicalTorso = torsoFolder and torsoFolder:FindFirstChild("Torso")
                                if physicalTorso then
                                        motor = physicalTorso:FindFirstChild("main")
                                        if motor and motor:IsA("Motor6D") then
                                                return motor
                                        end
                                end
                                for _, desc in ipairs(character:GetDescendants()) do
                                        if desc:IsA("Motor6D") and desc.Name == "main" then
                                                return desc
                                        end
                                end
                                return rootPart:WaitForChild("main", 5)
                        end

                        local l_main_0 = findMainMotor(v126, v127)
                        local l_mainAtt_0 = l_torso_0:FindFirstChild("mainAtt")
                        local l_mainAtt2_0 = l_torso_0:FindFirstChild("mainAtt2")
                        local v136 = nil
                        local v137 = nil
                        local v138 = nil
                        local v139 = 0
                        local v140 = 0
                        local l_C0_0 = l_main_0 and l_main_0.C0 or CFrame.new()
                        local l_C0_1 = l_mainAtt_0 and l_mainAtt_0.C0 or CFrame.new()
                        local l_C0_2 = l_mainAtt2_0 and l_mainAtt2_0.C0 or CFrame.new()
                        do
                                local l_v136_0, l_v137_0, l_v139_0, l_v140_0 = v136, v137, v139, v140
                                v138 = v129.Stepped:Connect(function()
                                        if not l_main_0 or not l_main_0.Parent then return end
                                        l_v136_0 = v127.AssemblyLinearVelocity * Vector3.new(1, 0, 1)

                                        -- [FIX] Desactivamos la inclinación si está rodando o haciendo otra acción especial
                                        local isDoingAction = v126:HasTag("dropDashing") or v126:HasTag("rolling") or v126:HasTag("spinning") or v126:HasTag("thiefSpinning") or v126:HasTag("peelingOut")

                                        if l_v136_0.Magnitude > 2 and v130:GetAttribute("isDowned") == false and v130:GetAttribute("isStunned") == false and v130:GetAttribute("isDead") == false and not isDoingAction then
                                                l_v137_0 = l_v136_0.Unit
                                                l_v139_0 = v127.CFrame.RightVector:Dot(l_v137_0)
                                                l_v140_0 = v127.CFrame.LookVector:Dot(l_v137_0)
                                                -- [AMY LEGACY TD 1.0] Los modelos legacy NO usan inclinaciones
                                                -- NUNCA (ni al caminar ni al correr). Antes esto solo se anulaba
                                                -- bajo 25 studs/s, pero moverse normal en este juego es correr
                                                -- a 45, y a esa velocidad el torso se le inclinaba hacia atras.
                                                -- Cubre tambien futuros modelos legacy (nombre o tag "legacy").
                                                if v126.Name == "amylegacy" or v126:HasTag("amylegacy") or string.find(string.lower(v126.Name), "legacy") then
                                                        l_v139_0 = 0
                                                        l_v140_0 = 0
                                                end

                                                -- [FIX] Evitamos que el sistema doble el torso de sallyspect hacia los lados
                                                if v126.Name == "sallyspect" or v126:HasTag("sallyspect") then
                                                        l_v139_0 = 0
                                                        l_v140_0 = 0
                                                end
                                        else
                                                l_v139_0 = 0
                                                l_v140_0 = 0
                                        end
                                        l_main_0.C0 = l_main_0.C0:Lerp(l_C0_0 * CFrame.Angles(math.rad(l_v140_0 * 10), math.rad(-l_v139_0 * 10), 0), 0.2)
                                        if l_mainAtt_0 then
                                                l_mainAtt_0.C0 = l_mainAtt_0.C0:Lerp(l_C0_1 * CFrame.Angles(math.rad(l_v139_0 * 10), 0, 0), 0.2)
                                        end
                                        if l_mainAtt2_0 then
                                                l_mainAtt2_0.C0 = l_mainAtt2_0.C0:Lerp(l_C0_2 * CFrame.Angles(math.rad(-l_v139_0 * 10), 0, 0), 0.2)
                                        end
                                end)
                        end
                end
        end)
end

-- [SESION 38c · FIX DEL SALTO FIRMA C] Tras el cooldown de 1.8s del
-- aterrizaje, la re-habilitacion exigia stats.canJump == true — pero NADIE
-- escribe ese atributo en el flujo normal (solo los agarres/habilidades del
-- EXE lo tocan temporalmente al soltar). Con canJump == nil, el estado
-- Jumping quedaba DESHABILITADO para siempre tras el primer aterrizaje:
-- personaje caminando normal, sin stun, sin poder saltar ("camina pero no
-- salta"). Los tres gates de re-habilitacion pasan a ser nil-safe
-- (canJump == false es la unica restriccion explicita) + backup ChildRemoved
-- del knockback.
function default.SetJumpCooldown(v148, v149, v150)
        local v151 = nil
        local v152 = nil
        local v153 = false
        local v154 = nil
        local v155 = false
        v151 = v150:GetAttributeChangedSignal("canJump"):Connect(function()
                if v150:GetAttribute("canJump") == true and v155 == false then
                        v148:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
                        return
                else
                        v148:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
                        return
                end
        end)
        v152 = v149.ChildAdded:Connect(function(v156)
                if v156.Name == "knockback" and v156.Parent ~= nil then
                        v150:SetAttribute("canJump", false)
                        local v157 = nil
                        do
                                local l_v157_0 = v157
                                l_v157_0 = v156.Destroying:Connect(function()
                                        l_v157_0:Disconnect()
                                        l_v157_0 = nil
                                        v150:SetAttribute("canJump", true)
                                end)
                        end
                end
        end)
        -- [SESION 38c · FIX SALTO] Backup del v152: si el server quita el
        -- knockback sin que el Destroying llegue a disparar en el cliente
        -- (remocion por Parent=nil o destruccion server-side), canJump
        -- quedaba clavado en false y el salto moria para siempre con el
        -- personaje completamente normal. ChildRemoved restaura si ya no
        -- queda ningun knockback vivo en el HRP.
        local v152b = v149.ChildRemoved:Connect(function(removed)
                if removed.Name == "knockback"
                        and v150:GetAttribute("canJump") == false
                        and not v149:FindFirstChild("knockback") then
                        v150:SetAttribute("canJump", true)
                end
        end)
        local function v164()
                if v155 == false then
                        v155 = true
                        local char = v148.Parent
                        -- [FIX SESION 27] FIRMA C PERSISTENTE (trazado DANTE-DEBUG: en=0 a +23ms de la
                        -- senal, velY clavada en -0.0, canJump=true, guard en silencio total):
                        -- la rama "not keepJumpActive -> disable EN EL MISMO FRAME del impulso" mataba el
                        -- salto de cualquier personaje NO reconocido por la lista de tags (avatar
                        -- re-creado tras downed/revive que perdio el tag, morphs nuevos, etc.). Ese
                        -- apagado inmediato no le da a la maquina de estados NI UN frame para aplicar el
                        -- impulso: Jumping se deshabilita antes de despegar y Running re-clava velY=0.
                        -- keepJumpActive pasa a ser INCONDICIONAL: el cooldown 1.8s del TD se aplica
                        -- IGUAL (las 3 ramas de aterrizaje deshabilitan tras aterrizar y re-habilitan a
                        -- los 1.8s), pero NADIE recibe el apagado en el frame del impulso.
                        local keepJumpActive = true
                        if v148:GetState() == Enum.HumanoidStateType.Landed or v148:GetState() == Enum.HumanoidStateType.Climbing then
                                if v153 == false then
                                        v153 = true
                                        if keepJumpActive then v148:SetStateEnabled(Enum.HumanoidStateType.Jumping, false) end
                                        task.wait(1.8)
                                        if v150:GetAttribute("canJump") ~= false then
                                                v148:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
                                                print("[FIRMA-C S38c] salto re-habilitado tras cooldown (canJump=" .. tostring(v150:GetAttribute("canJump")) .. ")")
                                        else
                                                warn("[FIRMA-C S38c] salto sigue bloqueado: canJump=false (grab/knockback activo)")
                                        end
                                        v153 = false
                                        v155 = false
                                        return
                                end
                        else
                                local v160 = nil
                                local v161 = nil
                                v160 = v148:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
                                        if v148.FloorMaterial ~= Enum.Material.Air then
                                                if v160 then v160:Disconnect() v160 = nil end
                                                if v161 then v161:Disconnect() v161 = nil end
                                                if v153 == false then
                                                        v153 = true
                                                        if keepJumpActive then v148:SetStateEnabled(Enum.HumanoidStateType.Jumping, false) end
                                                        task.wait(1.8)
                                                        if v150:GetAttribute("canJump") ~= false then
                                                                v148:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
                                                                print("[FIRMA-C S38c] salto re-habilitado tras cooldown (canJump=" .. tostring(v150:GetAttribute("canJump")) .. ")")
                                                        else
                                                                warn("[FIRMA-C S38c] salto sigue bloqueado: canJump=false (grab/knockback activo)")
                                                        end
                                                        v153 = false
                                                        v155 = false
                                                end
                                        end
                                end)
                                v161 = v148.StateChanged:Connect(function()
                                        if v148:GetState() == Enum.HumanoidStateType.Landed or v148:GetState() == Enum.HumanoidStateType.Climbing then
                                                if v161 then v161:Disconnect() v161 = nil end
                                                if v160 then v160:Disconnect() v160 = nil end
                                                if v153 == false then
                                                        v153 = true
                                                        if keepJumpActive then v148:SetStateEnabled(Enum.HumanoidStateType.Jumping, false) end
                                                        task.wait(1.8)
                                                        if v150:GetAttribute("canJump") ~= false then
                                                                v148:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
                                                                print("[FIRMA-C S38c] salto re-habilitado tras cooldown (canJump=" .. tostring(v150:GetAttribute("canJump")) .. ")")
                                                        else
                                                                warn("[FIRMA-C S38c] salto sigue bloqueado: canJump=false (grab/knockback activo)")
                                                        end
                                                        v153 = false
                                                        v155 = false
                                                end
                                        end
                                end)
                        end
                end
        end
        v154 = v148.Jumping:Connect(v164)
end

function default.setPerformanceStats(v165, v166, v167)
        local v168 = 0
        local v169 = 0
        local v170 = 0
        local l_Heartbeat_0 = v166.Heartbeat
        local v172 = nil
        local v173 = {}
        local v174 = tick()
        local l_ms_0 = v167:WaitForChild("ms")
        local l_fps_0 = v167:WaitForChild("fps")
        local v177 = Color3.fromRGB(255, 255, 255)
        local v178 = Color3.fromRGB(255, 255, 0)
        local v179 = Color3.fromRGB(213, 115, 61)
        local v180 = Color3.fromRGB(255, 0, 0)
        local v190 = tick()
        v165:InvokeServer(v168, v169)
        local v192 = math.floor(math.abs(v190 - tick()) * 1000)
        v169 = v192
        local l_v192_0 = v192
        l_ms_0.Text = tostring(l_v192_0 == nil and "error" or l_v192_0) .. " ms"
        if l_v192_0 < 100 then
                l_ms_0.TextColor3 = v177
        elseif l_v192_0 >= 100 and l_v192_0 <= 150 then
                l_ms_0.TextColor3 = v178
        elseif l_v192_0 >= 150 and l_v192_0 <= 250 then
                l_ms_0.TextColor3 = v179
        elseif l_v192_0 > 250 then
                l_ms_0.TextColor3 = v180
        end
        spawn(function()
                while task.wait(1.5) do
                        local v194 = tick()
                        v165:InvokeServer(v168, v169)
                        local v196 = math.floor(math.abs(v194 - tick()) * 1000)
                        v169 = v196
                        local l_v196_0 = v196
                        l_ms_0.Text = tostring(l_v196_0 == nil and "error" or l_v196_0) .. " ms"
                        if l_v196_0 < 100 then
                                l_ms_0.TextColor3 = v177
                        elseif l_v196_0 >= 100 and l_v196_0 <= 150 then
                                l_ms_0.TextColor3 = v178
                        elseif l_v196_0 >= 150 and l_v196_0 <= 250 then
                                l_ms_0.TextColor3 = v179
                        elseif l_v196_0 > 250 then
                                l_ms_0.TextColor3 = v180
                        end
                end
        end)
        l_Heartbeat_0:Connect(function()
                v172 = tick()
                for v198 = #v173, 1, -1 do
                        v173[v198 + 1] = v173[v198] >= v172 - 1 and v173[v198] or nil
                end
                v173[1] = v172
                local v199 = math.floor(tick() - v174 >= 1 and #v173 or #v173 / (tick() - v174))
                local v200 = tick()
                if math.abs(v170 - v200) >= 0.075 then
                        v170 = v200
                        l_fps_0.Text = "" .. v199 .. " fps"
                        v168 = v199
                        if v199 >= 60 then
                                l_fps_0.TextColor3 = v177
                                return
                        elseif v199 < 60 and v199 > 30 then
                                l_fps_0.TextColor3 = v179
                                return
                        elseif v199 < 20 then
                                l_fps_0.TextColor3 = v180
                        end
                end
        end)
end

task.spawn(function()
        default.removeStarterGuiStuff()
        default.setDeviceDetector()
        default.resetControllerVibration()
        default.resetCamera()
end)

return default