-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local module = {}

function module.setBarriersMechanic(v0, v1) --[[ Line: 4 ]] --[[ Name: setBarriersMechanic ]]
    local v2 = nil
    
    local function enforceCollision(barrierInstance)
        -- Verificar si soy Exe
        if v1:HasTag(v0, "exe") then
            -- [FIX] Soporte para Modelos o Partes
            local parts = {}
            if barrierInstance:IsA("BasePart") then
                table.insert(parts, barrierInstance)
            elseif barrierInstance:IsA("Model") then
                for _, child in ipairs(barrierInstance:GetChildren()) do
                    if child:IsA("BasePart") then table.insert(parts, child) end
                end
            end

            for _, part in ipairs(parts) do
                part.CanCollide = true
                
                -- [FIX CRÍTICO] Monitor de integridad
                -- Si el tween o el motor de física lo apaga, lo volvemos a encender
                local keepCollidable
                keepCollidable = part:GetPropertyChangedSignal("CanCollide"):Connect(function()
                    if part.CanCollide == false then
                        part.CanCollide = true
                    end
                end)
                
                -- Limpieza de memoria
                part.Destroying:Connect(function()
                    if keepCollidable then keepCollidable:Disconnect() end
                end)
            end
        end
    end

    -- Conectar a nuevas barreras
    v2 = v1:GetInstanceAddedSignal("barrier"):Connect(function(v3)
        enforceCollision(v3)
    end)
    
    -- Revisar barreras existentes (por si entraste tarde o hubo lag)
    for _, existingBarrier in ipairs(v1:GetTagged("barrier")) do
        enforceCollision(existingBarrier)
    end
end

function module.setShieldsMechanic(v4, v5, v6, _, v8, v9, _, v11, v12, v13, v14) --[[ Line: 21 ]] --[[ Name: setShieldsMechanic ]]
    local v15 = require(v11.shortcuts)
    local ReplicatedStorage = game:GetService("ReplicatedStorage") -- Necesario para detectar LMS en el cliente

    -- Función auxiliar para inicializar la lógica en el torso (evita duplicación)
    local function initializeShieldListeners(torsoPart)
        local v39 = nil
        v39 = torsoPart.ChildAdded:Connect(function(v40)
            -- [MODIFICACIÓN] Eliminamos "shield" de esta lista para que la tecla Espacio no haga nada con el escudo normal
            if v40.ClassName == "Attachment" and (v40.Name == "waterShield" or v40.Name == "fireShield") then
                
                -- [SISTEMA DE USOS]
                local isLMS = ReplicatedStorage:GetAttribute("LMSActive") == true
                local currentUses = 0
                local maxUses = 1 -- Por defecto 1 uso (Normal Mode)

                -- Si es LMS, aumentar usos según el tipo
                if isLMS then
                    if v40.Name == "fireShield" then
                        maxUses = 2
                    elseif v40.Name == "waterShield" then
                        maxUses = 3
                    end
                end

                local v41 = v14.getJumpButton()
                local v42 = false -- Debounce local
                local v43 = nil
                local v44 = nil
                local v45 = nil
                local v46 = nil
                local v47 = nil
                
                -- Referencia al UI del botón
                local shieldBindUI = v12.shieldBind

                do
                    local l_v42_0, l_v43_0, l_v44_0, l_v45_0, l_v46_0, l_v47_0 = v42, v43, v44, v45, v46, v47
                    
                    -- Función de activación de habilidad
                    local function v56(v54, v55)
                        if v54 == "doShieldThing" and v55 == Enum.UserInputState.Begin then
                            -- Verificar debounce local
                            if l_v42_0 == false then
                                -- Verificar límite de usos
                                if currentUses < maxUses then
                                    l_v42_0 = true -- Activar debounce
                                    currentUses = currentUses + 1
                                    
                                    -- Ejecutar acción (Salto/Dash/Invul)
                                    v15.doShieldAction(v5, v40.Name)
                                    
                                    -- Si se gastaron todos los usos, limpiar listeners y ocultar botón
                                    if currentUses >= maxUses then
                                        if l_v44_0 ~= nil then l_v44_0:Disconnect() l_v44_0 = nil end
                                        if l_v43_0 ~= nil then l_v43_0:Disconnect() l_v43_0 = nil end
                                        shieldBindUI.Visible = false
                                        v8:UnbindAction("doShieldThing")
                                    else
                                        -- Si quedan usos, desactivar debounce rápido para permitir combo
                                        task.delay(0.2, function()
                                            l_v42_0 = false
                                        end)
                                    end
                                end
                            end
                        end
                    end

                    -- Configuración de Iconos según dispositivo
                    if v4:GetAttribute("currentActiveDevice") == "computer" then
                        shieldBindUI.bind.Image = "rbxassetid://" .. v13.requestAsset("bindIcons", "space")
                    elseif v4:GetAttribute("currentActiveDevice") == "xbox" then
                        shieldBindUI.bind.Image = "rbxassetid://" .. v13.requestAsset("bindIcons", "ButtonA")
                    elseif v4:GetAttribute("currentActiveDevice") == "playstation" then
                        shieldBindUI.bind.Image = "rbxassetid://" .. v13.requestAsset("bindIcons", "ButtonCross")
                    elseif v4:GetAttribute("currentActiveDevice") == "mobile" and v41 ~= nil then
                        l_v43_0 = v41:GetPropertyChangedSignal("Visible"):Connect(function()
                            if v41.Visible == false then
                                v41.Visible = true
                            end
                        end)
                    end

                    -- [LÓGICA INICIAL: AIRE]
                    -- Si al recibir el escudo ya estamos en el aire y tenemos usos
                    if v6.FloorMaterial == Enum.Material.Air and currentUses < maxUses then
                        if v4:GetAttribute("currentActiveDevice") ~= "mobile" then
                            shieldBindUI.Visible = true
                        end

                        if v41 ~= nil then
                            v41.icon.ImageColor3 = Color3.fromRGB(0, 255, 0)
                            task.delay(0.1, function()
                                l_v44_0 = v41.MouseButton1Click:Connect(function()
                                    if v6.FloorMaterial == Enum.Material.Air then
                                        v56("doShieldThing", Enum.UserInputState.Begin)
                                    end
                                end)
                            end)
                        end
                        v8:BindActionAtPriority("doShieldThing", v56, false, 2001, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
                    end

                    -- [LISTENER DE CAMBIO DE ESTADO (SUELO/AIRE)]
                    l_v45_0 = v6:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
                        if v6.FloorMaterial == Enum.Material.Air then
                            -- Entramos al aire: Habilitar si quedan usos
                            if currentUses < maxUses then
                                if l_v42_0 == false then -- Si no hay debounce activo
                                    if v4:GetAttribute("currentActiveDevice") ~= "mobile" then
                                        shieldBindUI.Visible = true
                                    end
                                    if v41 ~= nil then
                                        v41.icon.ImageColor3 = Color3.fromRGB(0, 255, 0)
                                        task.delay(0.1, function()
                                            if l_v44_0 then l_v44_0:Disconnect() end
                                            l_v44_0 = v41.MouseButton1Click:Connect(function()
                                                if v6.FloorMaterial == Enum.Material.Air then
                                                    v56("doShieldThing", Enum.UserInputState.Begin)
                                                end
                                            end)
                                        end)
                                    end
                                    v8:BindActionAtPriority("doShieldThing", v56, false, 2001, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
                                end
                            end
                        else
                            -- Tocamos suelo: Ocultar botón temporalmente (no gasta usos)
                            shieldBindUI.Visible = false
                            if v41 ~= nil then
                                v41.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
                                if l_v44_0 ~= nil then
                                    l_v44_0:Disconnect()
                                    l_v44_0 = nil
                                end
                            end
                            v8:UnbindAction("doShieldThing")
                        end
                    end)

                    -- Limpieza por muerte
                    l_v46_0 = v6.Died:Connect(function()
                        v8:UnbindAction("doShieldThing")
                    end)

                    -- Limpieza por destrucción del escudo
                    l_v47_0 = v40.bubble.Destroying:Connect(function()
                        l_v47_0:Disconnect()
                        l_v47_0 = nil
                        if l_v43_0 ~= nil then l_v43_0:Disconnect() l_v43_0 = nil end
                        if l_v44_0 ~= nil then l_v44_0:Disconnect() l_v44_0 = nil end
                        l_v45_0:Disconnect() l_v45_0 = nil
                        l_v46_0:Disconnect() l_v46_0 = nil
                        v56 = nil
                        v8:UnbindAction("doShieldThing")
                        shieldBindUI.Visible = false
                    end)
                end
            end
        end)
    end

    -- Inyección de lógica (Si ya está morpheado o cuando lo esté)
    -- [SESION 17 — PURSUITCORE] Guard: rigs PursuitCore (Dante, R15 anidado)
    -- no tienen la carpeta R6 "torso" con la parte "torso" adentro. Antes el
    -- WaitForChild se colgaba para siempre y mataba el resto del cableado del
    -- cliente para Dante (agua/ahogo, etc). Con guard: Dante simplemente no
    -- tiene escudo-agarrable (no es un personaje con escudo), todo lo demas
    -- sigue cableandose.
    local function tryInitializeShieldListeners()
        local torsoFolder = v5:FindFirstChild("torso")
        local torsoPart = torsoFolder and torsoFolder:FindFirstChild("torso")
        if torsoPart then
            initializeShieldListeners(torsoPart)
        end
    end
    if v9:HasTag(v5, "morphed") then
        tryInitializeShieldListeners()
    else
        local morphConn = nil
        morphConn = v9:GetInstanceAddedSignal("morphed"):Connect(function(char)
            if char == v5 then
                morphConn:Disconnect()
                morphConn = nil
                tryInitializeShieldListeners()
            end
        end)
    end
end

function module.setMapMechanics(v79, v80, v81, v82, v83, v84, v85, v86, v87, v88, v89, v90, v91, v92, v93, v94, v95, v96, v97, _, v99, _, v101, v102) --[[ Line: 331 ]] --[[ Name: setMapMechanics ]]
    local v103 = nil
    local v104 = nil
    local v105 = nil
    local v106 = nil
    local v107 = nil
    local l_timer_0 = v91.timer
    local l_list_0 = v94.list
    local l_regularSoundEffects_0 = v90:WaitForChild("regularSoundEffects")
    local l_Position_0 = l_timer_0.Position
    local v112 = TweenInfo.new(9, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
    local v113 = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v114 = v89:Create(v91.background, v112, {
        ImageTransparency = 0
    })
    local v115 = nil
    local v116 = nil
    local v117 = nil
    local v118 = nil
    local v119 = nil
    local v120 = nil
    local v121 = nil
    local v122 = nil
    local v123 = false
    local v124 = 100
    local v125 = false
    local v126 = false
    local v127 = false
    if v87:HasTag(v83, "morphed") then
        -- [SESION 17 — PURSUITCORE] Guard: rigs PursuitCore (Dante) no tienen
        -- la carpeta R6 "torso" ni su "collision". FindFirstChild en vez de
        -- WaitForChild: sin torso-colision el mapa simplemente no dispara el
        -- minijuego de colisiones para ese rig, sin colgar el hilo.
        local torsoFolder = v83:FindFirstChild("torso")
        v104 = torsoFolder and torsoFolder:FindFirstChild("collision")
		local headFolder = v83:FindFirstChild("head")
		local nosePart = nil

		if headFolder then
			-- Intentar buscar en la jerarquía nueva (head > head > nose) o la clásica (head > face > nose)
			local headSubFolder = headFolder:FindFirstChild("head")
			local faceFolder = headFolder:FindFirstChild("face")
			if headSubFolder then
				nosePart = headSubFolder:FindFirstChild("nose")
			elseif faceFolder then
				nosePart = faceFolder:FindFirstChild("nose")
			end

			-- Si sigue sin encontrarse (como plan C), la buscamos de forma recursiva
			if not nosePart then
				nosePart = headFolder:FindFirstChild("nose", true)
			end
		end

		-- Fallback definitivo: si no hay nariz, usamos la cabeza (Head) o el sub-head
		v107 = nosePart or v83:FindFirstChild("Head") or (headFolder and headFolder:FindFirstChild("head"))
		if v107 then
			v107.CanQuery = true
		end
    else
        local v128 = nil
        do
            local l_v128_0 = v128
            l_v128_0 = v87:GetInstanceAddedSignal("morphed"):Connect(function(v130) --[[ Line: 415 ]]
                -- upvalues: v83 (copy), l_v128_0 (ref), v103 (ref), v104 (ref), v105 (ref), v106 (ref), v107 (ref)
                if v130 == v83 then
                    l_v128_0:Disconnect()
                    l_v128_0 = nil
                    -- [SESION 17 — PURSUITCORE] Guard: rig PursuitCore (Dante)
                    -- sin estructura R6 torso/head/face/nose -> sin minijuego de
                    -- colisiones, pero el hilo NO se cuelga y el resto del mapa
                    -- (agua/ahogo, timers) sigue cableandose.
                    v103 = v83:FindFirstChild("torso")
                    v104 = v103 and v103:FindFirstChild("collision")
                    v105 = v83:FindFirstChild("head")
                    local headSubFolder = v105 and v105:FindFirstChild("head")
                    local faceFolder = v105 and v105:FindFirstChild("face")
                    local noseCandidate = (headSubFolder and headSubFolder:FindFirstChild("nose"))
                        or (faceFolder and faceFolder:FindFirstChild("nose"))
                        or (v105 and v105:FindFirstChild("nose", true))
                    v107 = noseCandidate or v83:FindFirstChild("Head") or headSubFolder
                    if v107 then
                        v107.CanQuery = true
                    end
                end
            end)
        end
    end
    v115 = v87:GetInstanceAddedSignal("water"):Connect(function(v131) --[[ Line: 442 ]]
        -- upvalues: v125 (ref), v88 (copy), l_timer_0 (copy), l_regularSoundEffects_0 (copy), v107 (ref), v104 (ref), v87 (copy), v81 (copy), v83 (copy), v124 (ref), v114 (copy), v91 (copy), v85 (copy), v127 (ref), v102 (copy), v101 (copy), v126 (ref), v84 (copy), v123 (ref), v89 (copy), v113 (copy), l_Position_0 (copy), v79 (copy), v92 (copy)
        if v125 == false then
            v125 = true

            -- Connections
            local gameLoopConnection = nil
            local drowningSoundConnection = nil
            local waterRemoveConnection = nil

            -- State
            local isFullySubmerged = false
            local lastRippleTime = 0
            local isSplashing = false
            local isDead = false

            -- Constants
            local OXYGEN_CAPACITY = 100
            local OXYGEN_DEPLETION_RATE = 25 -- per second
            local DROWN_TIME = 5 -- seconds after oxygen runs out
            local RIPPLE_INTERVAL = 0.3
            local SPLASH_VELOCITY_THRESHOLD = 20

            v124 = OXYGEN_CAPACITY -- Reset oxygen state

            -- Main Game Loop
            gameLoopConnection = v88.Heartbeat:Connect(function(dt)
                if not v83 or not v84 or v84:GetState() == Enum.HumanoidStateType.Dead then
                    isDead = true
                    return
                end
                isDead = false

                -- 1. Update Water Status
                isFullySubmerged = v107 and v87:HasTag(v107, "water") or false

                local anyPartInWater = false
                if isFullySubmerged then
                    anyPartInWater = true
                else
                    for _, part in ipairs(v83:GetChildren()) do
                        if part:IsA("BasePart") and v87:HasTag(part, "water") then
                            anyPartInWater = true
                            break
                        end
                    end
                end

                if anyPartInWater then
                    if v81:GetAttribute("inPartialWater") == false then v81:SetAttribute("inPartialWater", true) end
                elseif v81:GetAttribute("inPartialWater") == true then
                    v81:SetAttribute("inPartialWater", false)
                end

                -- 2. Handle Effects
                if anyPartInWater and not isDead then
                    if v84.MoveDirection.Magnitude > 0 and not isFullySubmerged then
                        v101:FireServer("moveWater", v83)
                    end
                    if tick() - lastRippleTime > RIPPLE_INTERVAL then
                        lastRippleTime = tick()
                        v101:FireServer("waterRipple", v83)
                    end
                    if math.abs(v85.AssemblyLinearVelocity.Y) > SPLASH_VELOCITY_THRESHOLD and not isSplashing then
                        isSplashing = true
                        v101:FireServer("waterSplash", v83, v85.CFrame + Vector3.new(0, 1, 0))
                        task.delay(0.5, function() isSplashing = false end)
                    end
                end

                -- 3. Handle Oxygen
                if isDead or v87:HasTag(v83, "exe") then
                    v124 = OXYGEN_CAPACITY
                elseif isFullySubmerged then
                    local prevOxygen = v124
                    v124 = math.max(0, v124 - OXYGEN_DEPLETION_RATE * dt)
                    if (prevOxygen > 75 and v124 <= 75) or (prevOxygen > 50 and v124 <= 50) then
                        l_regularSoundEffects_0.drowningWarn:Play()
                    end
                else
                    v124 = math.min(OXYGEN_CAPACITY, v124 + OXYGEN_DEPLETION_RATE * dt * 2)
                end

                if v81:GetAttribute("inWater") ~= isFullySubmerged then
                    v81:SetAttribute("inWater", isFullySubmerged)
                end

                -- 4. Update Drowning UI
                if v124 > 0 or not isFullySubmerged or isDead then
                    if v91.Visible then
                        v91.Visible = false
                        l_regularSoundEffects_0.drowning:Stop()
                        l_timer_0.Position = l_Position_0
                        l_timer_0.TextColor3 = Color3.fromRGB(255, 255, 255)
                    end
                    return
                end

                v91.Visible = true
                if not l_regularSoundEffects_0.drowning.IsPlaying then
                    l_regularSoundEffects_0.drowning:Play()
                end

                local timeLeft = math.max(0, DROWN_TIME - l_regularSoundEffects_0.drowning.TimePosition)
                l_timer_0.Text = tostring(math.ceil(timeLeft))

                if timeLeft < 3 and l_timer_0.TextColor3 ~= Color3.fromRGB(255, 0, 0) then
                    l_timer_0.TextColor3 = Color3.fromRGB(255, 0, 0)
                elseif timeLeft >= 3 and l_timer_0.TextColor3 ~= Color3.fromRGB(255, 255, 255) then
                    l_timer_0.TextColor3 = Color3.fromRGB(255, 255, 255)
                end

                local shakeIntensity = (DROWN_TIME - timeLeft) * 0.002
                local shakeX = math.random() * shakeIntensity * 2 - shakeIntensity
                local shakeY = math.random() * shakeIntensity * 2 - shakeIntensity
                l_timer_0.Position = UDim2.new(l_Position_0.X.Scale + shakeX, l_Position_0.X.Offset, l_Position_0.Y.Scale + shakeY, l_Position_0.Y.Offset)
            end)

            -- Handle drowning sound end
            drowningSoundConnection = l_regularSoundEffects_0.drowning.Ended:Connect(function()
                if isFullySubmerged and v124 == 0 and not isDead then
                    v92:FireServer("drown")
                    v91.Visible = false
                    l_regularSoundEffects_0.drowned:Play()
                end
            end)

            -- Handle water instance removal for cleanup
            waterRemoveConnection = v87:GetInstanceRemovedSignal("water"):Connect(function(removedInstance)
                if removedInstance == v131 then
                    if waterRemoveConnection then
                        waterRemoveConnection:Disconnect()
                        waterRemoveConnection = nil
                    end
                    if gameLoopConnection then
                        gameLoopConnection:Disconnect()
                        gameLoopConnection = nil
                    end
                    if drowningSoundConnection then
                        drowningSoundConnection:Disconnect()
                        drowningSoundConnection = nil
                    end
                    v125 = false
                end
            end)
        end
    end)
    v116 = v87:GetInstanceAddedSignal("collapsing"):Connect(function(v173) --[[ Line: 893 ]]
        -- upvalues: v83 (copy), v97 (copy), v87 (copy)
        if v173 == v83 then
            v97.createImage("collapsingBorder", "rbxassetid://15902674337", Color3.fromRGB(100, 0, 0), 0, 0.3, true)
            v97.createStatic("collapseStatic", Color3.fromRGB(100, 0, 0), 0.2)
            v97.removeStatic("collapseStatic")
            local v174 = nil
            do
                local l_v174_0 = v174
                l_v174_0 = v87:GetInstanceRemovedSignal("collapsing"):Connect(function(v176) --[[ Line: 910 ]]
                    -- upvalues: v83 (ref), l_v174_0 (ref), v97 (ref)
                    if v176 == v83 then
                        l_v174_0:Disconnect()
                        l_v174_0 = nil
                        v97.removeImage("collapsingBorder", false, true)
                    end
                end)
            end
        end
    end)
    v117 = v87:GetInstanceAddedSignal("pinball"):Connect(function(v177) --[[ Line: 927 ]]
        -- upvalues: v83 (copy), v85 (copy), v86 (copy)
        local l_hitbox_0 = v177:WaitForChild("hitbox")
        local l_outter_0 = v177:WaitForChild("outter")
        local l_inner_0 = v177:WaitForChild("inner")
        local v181 = nil
        local v182 = false
        local v183 = {}
        v181 = l_hitbox_0.Touched:Connect(function(v184) --[[ Line: 947 ]]
            -- upvalues: v83 (ref), v182 (ref), v85 (ref), l_hitbox_0 (copy), l_outter_0 (copy), l_inner_0 (copy), v86 (ref), v183 (copy)
            if v184.Name == "collision" then
                if v83:IsAncestorOf(v184) == true and v182 == false then
                    v182 = true
                    v85.Velocity = Vector3.new(0, 0, 0, 0)
                    local v185 = CFrame.lookAt(v85.Position, l_hitbox_0.Position)
                    local l_LinearVelocity_0 = Instance.new("LinearVelocity")
                    l_outter_0.pinball:Play()
                    l_outter_0.Material = Enum.Material.Neon
                    l_inner_0.Material = Enum.Material.Neon
                    task.delay(0.1, function() --[[ Line: 973 ]]
                        -- upvalues: l_outter_0 (ref), l_inner_0 (ref)
                        l_outter_0.Material = Enum.Material.SmoothPlastic
                        l_inner_0.Material = Enum.Material.SmoothPlastic
                    end)
                    if v85:FindFirstChild("glideBoost") then
                        v85.glideBoost:Destroy()
                    elseif v85:FindFirstChild("liftBoost") then
                        v85.liftBoost:Destroy()
                    end
                    l_LinearVelocity_0.Name = "pinballBoost"
                    l_LinearVelocity_0.VectorVelocity = -v185.LookVector * 100
                    l_LinearVelocity_0.Attachment0 = v85:FindFirstChildOfClass("Attachment")
                    l_LinearVelocity_0.MaxForce = 20000
                    l_LinearVelocity_0.Parent = v85
                    v86:AddItem(l_LinearVelocity_0, 0.1)
                    task.wait(0.1)
                    v182 = false
                    return
                elseif v83:IsAncestorOf(v184) == false then
                    local l_Parent_0 = v184.Parent.Parent
                    if table.find(v183, l_Parent_0) == nil then
                        table.insert(v183, l_Parent_0)
                        l_outter_0.pinball:Play()
                        l_outter_0.Material = Enum.Material.Neon
                        l_inner_0.Material = Enum.Material.Neon
                        task.delay(0.15, function() --[[ Line: 1036 ]]
                            -- upvalues: l_outter_0 (ref), l_inner_0 (ref)
                            l_outter_0.Material = Enum.Material.SmoothPlastic
                            l_inner_0.Material = Enum.Material.SmoothPlastic
                        end)
                        task.delay(0.1, function() --[[ Line: 1044 ]]
                            -- upvalues: v183 (ref), l_Parent_0 (copy)
                            for v188, v189 in pairs(v183) do
                                if v189 == l_Parent_0 then
                                    table.remove(v183, v188)
                                end
                            end
                        end)
                    end
                end
            end
        end)
    end)
    v118 = v87:GetInstanceAddedSignal("buzzsaw"):Connect(function(v190) --[[ Line: 1064 ]]
        -- upvalues: v83 (copy), v87 (copy), v92 (copy)
        local l_hitbox_1 = v190:WaitForChild("hitbox")
        local l_controller_0 = v190:WaitForChild("controller")
        local l_rootPart_0 = v190:WaitForChild("rootPart")
        local v194 = false
        local l_Animation_0 = Instance.new("Animation")
        l_Animation_0.AnimationId = "rbxassetid://" .. 138235706935221
        l_controller_0:LoadAnimation(l_Animation_0):Play()
        if l_rootPart_0 then
            l_rootPart_0:WaitForChild("idle"):Play()
        end
        local v197 = nil
        v197 = l_hitbox_1.Touched:Connect(function(v198) --[[ Line: 1097 ]]
            -- upvalues: v83 (ref), v194 (ref), v87 (ref), v92 (ref), v190 (copy)
            if v198.Name == "collision" and v83:IsAncestorOf(v198) == true and v194 == false then
                v194 = true
                if not v87:HasTag(v83, "iframes") and not v87:HasTag(v83, "invincibility") then
                    v92:FireServer("buzzsawHit", v190)
                end
                task.wait(1)
                v194 = false
            end
        end)
    end)
    v119 = v87:GetInstanceAddedSignal("blackout"):Connect(function(_) --[[ Line: 1123 ]]
        -- upvalues: v87 (copy), v83 (copy), l_list_0 (copy)
        if v87:HasTag(v83, "in-game") then
            l_list_0.Visible = false
            local v200 = nil
            do
                local l_v200_0 = v200
                l_v200_0 = v87:GetInstanceRemovedSignal("blackout"):Connect(function(_) --[[ Line: 1135 ]]
                    -- upvalues: l_v200_0 (ref), l_list_0 (ref)
                    l_v200_0:Disconnect()
                    l_v200_0 = nil
                    l_list_0.Visible = true
                end)
            end
        end
    end)
    v120 = v87:GetInstanceAddedSignal("fuseBox"):Connect(function(v203) --[[ Line: 1149 ]]
        -- upvalues: v87 (copy), v83 (copy), v93 (copy), v92 (copy)
        if v87:HasTag(v83, "alive") or v87:HasTag(v83, "downed") then
            local l_ProximityPrompt_0 = Instance.new("ProximityPrompt")
            local v205 = v93:WaitForChild("fuseBoxTag"):Clone()
            local l_rootPart_1 = v203:WaitForChild("rootPart")
            l_ProximityPrompt_0.KeyboardKeyCode = "R"
            l_ProximityPrompt_0.GamepadKeyCode = "ButtonY"
            l_ProximityPrompt_0.ActionText = "PULL"
            l_ProximityPrompt_0.ObjectText = ""
            l_ProximityPrompt_0.MaxActivationDistance = 7
            l_ProximityPrompt_0.HoldDuration = 2
            l_ProximityPrompt_0.Parent = l_rootPart_1
            v205.Parent = l_rootPart_1
            local v207 = nil
            local v208 = nil
            do
                local l_v207_0, l_v208_0 = v207, v208
                l_v207_0 = l_ProximityPrompt_0.TriggerEnded:Connect(function() --[[ Line: 1185 ]]
                    -- upvalues: l_v207_0 (ref), v92 (ref), v203 (copy), l_ProximityPrompt_0 (copy), v205 (copy)
                    l_v207_0:Disconnect()
                    l_v207_0 = nil
                    v92:FireServer("leverPulled", v203)
                    l_ProximityPrompt_0.Enabled = false
                    v205.Enabled = false
                end)
                l_v208_0 = v87:GetInstanceRemovedSignal("fuseBox"):Connect(function(v211) --[[ Line: 1202 ]]
                    -- upvalues: v203 (copy), l_v208_0 (ref), l_v207_0 (ref), l_ProximityPrompt_0 (copy), v205 (copy)
                    if v211 == v203 then
                        l_v208_0:Disconnect()
                        l_v208_0 = nil
                        if l_v207_0 ~= nil then
                            l_v207_0:Disconnect()
                            l_v207_0 = nil
                        end
                        l_ProximityPrompt_0:Destroy()
                        v205:Destroy()
                    end
                end)
            end
        end
    end)
    v121 = v87:GetInstanceAddedSignal("cameraControl"):Connect(function(v212) --[[ Line: 1229 ]]
        -- upvalues: v95 (copy), v81 (copy), v93 (copy), v82 (copy), v83 (copy), v92 (copy), v80 (copy), v97 (copy), v99 (copy), v96 (copy), v88 (copy), v84 (copy), v87 (copy)
        local l_Parent_1 = v212.Parent
        local l_cameras_0 = l_Parent_1:WaitForChild("cameras")
        local l_Parent_2 = l_Parent_1.Parent
        local l_doorValues_0 = l_Parent_2:WaitForChild("doorValues")
        local l_laserDoors_0 = l_Parent_2:WaitForChild("laserDoors")
        local l_doors_0 = v95.doors
        local l_leave_0 = v95:WaitForChild("leave")
        local l_list_1 = v95:WaitForChild("list")
        local l_icon_0 = v95:WaitForChild("icon")
        local l_player_0 = v95:WaitForChild("player")
        local l_1_0 = l_cameras_0:WaitForChild("1")
        local l_ProximityPrompt_1 = Instance.new("ProximityPrompt")
        local v225 = nil
        local v226 = nil
        local v227 = nil
        local l_v81_Attribute_0 = v81:GetAttribute("reactorZone")
        local v229 = false
        local v230 = nil
        l_ProximityPrompt_1.KeyboardKeyCode = "R"
        l_ProximityPrompt_1.GamepadKeyCode = "ButtonY"
        l_ProximityPrompt_1.ActionText = "WATCH CAMERAS"
        l_ProximityPrompt_1.ObjectText = ""
        l_ProximityPrompt_1.MaxActivationDistance = 10
        l_ProximityPrompt_1.HoldDuration = 0.5
        l_ProximityPrompt_1.Parent = v212
        local function v235(v231) --[[ Line: 1288 ]]
            -- upvalues: l_laserDoors_0 (copy), v93 (ref)
            for _, v233 in pairs(l_laserDoors_0:GetDescendants()) do
                if v233.Name == "hitbox" and v233.Parent.Name == "door" .. v231 then
                    local v234 = v93.tag:Clone()
                    v234.arrow.Visible = true
                    v234.username.Text = "DOOR " .. v231
                    v234.Parent = v233
                end
            end
        end
        local function v238() --[[ Line: 1310 ]]
            -- upvalues: l_laserDoors_0 (copy)
            for _, v237 in pairs(l_laserDoors_0:GetDescendants()) do
                if v237.Name == "hitbox" and v237:FindFirstChild("tag") then
                    v237.tag:Destroy()
                end
            end
        end
        v225 = l_ProximityPrompt_1.TriggerEnded:Connect(function() --[[ Line: 1325 ]]
            -- upvalues: v81 (ref), v82 (ref), v83 (ref), l_v81_Attribute_0 (ref), v212 (copy), l_doors_0 (copy), v235 (copy), l_doorValues_0 (copy), v95 (ref), v92 (ref), l_list_1 (copy), l_cameras_0 (copy), v80 (ref), v230 (ref), v97 (ref), v99 (ref), l_player_0 (copy), l_ProximityPrompt_1 (copy), l_1_0 (copy), v96 (ref), v88 (ref), v229 (ref), l_icon_0 (copy), v84 (ref), v238 (copy), l_leave_0 (copy)
            if v81:GetAttribute("isDowned") == false and v81:GetAttribute("isDead") == false then
                local l_health_0 = v82:WaitForChild(v83.Name):WaitForChild("health")
                local l_Value_0 = l_health_0.Value
                local v241 = nil
                l_v81_Attribute_0 = v81:GetAttribute("reactorZone")
                if v212.Name == "control3" then
                    v241 = {
                        1, 
                        2, 
                        6
                    }
                elseif v212.Name == "control2" then
                    v241 = {
                        3, 
                        4, 
                        5
                    }
                elseif v212.Name == "control1" then
                    v241 = {
                        1, 
                        2, 
                        3, 
                        4, 
                        5, 
                        6
                    }
                end
                for _, v243 in pairs(l_doors_0:GetChildren()) do
                    v243.Visible = false
                    for _, v245 in pairs(v241) do
                        if "door" .. v245 == v243.Name then
                            v243.Visible = true
                            v235(v245)
                        end
                    end
                end
                for _, v247 in pairs(l_doorValues_0:GetChildren()) do
                    local v248 = nil
                    local v249 = nil
                    local v250 = nil
                    local function v251() --[[ Line: 1393 ]]
                        -- upvalues: v247 (copy), l_doors_0 (ref)
                        if v247.Value == true then
                            if v247:GetAttribute("cooldown") <= 0 then
                                l_doors_0[v247.Name].BackgroundColor3 = Color3.fromRGB(85, 255, 0)
                                l_doors_0[v247.Name].BorderColor3 = Color3.fromRGB(0, 85, 0)
                                l_doors_0[v247.Name].TextColor3 = Color3.fromRGB(0, 85, 0)
                                return
                            else
                                l_doors_0[v247.Name].BackgroundColor3 = Color3.fromRGB(148, 148, 148)
                                l_doors_0[v247.Name].BorderColor3 = Color3.fromRGB(0, 0, 0)
                                l_doors_0[v247.Name].TextColor3 = Color3.fromRGB(0, 0, 0)
                                return
                            end
                        else
                            l_doors_0[v247.Name].BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                            l_doors_0[v247.Name].BorderColor3 = Color3.fromRGB(85, 0, 0)
                            l_doors_0[v247.Name].TextColor3 = Color3.fromRGB(85, 0, 0)
                            return
                        end
                    end
                    v251()
                    v248 = v247:GetAttributeChangedSignal("cooldown"):Connect(v251)
                    v249 = v247:GetPropertyChangedSignal("Value"):Connect(v251)
                    do
                        local l_v249_0, l_v250_0, l_v251_0 = v249, v250, v251
                        l_v250_0 = v95:GetPropertyChangedSignal("Visible"):Connect(function() --[[ Line: 1436 ]]
                            -- upvalues: v95 (ref), l_v251_0 (ref), l_v250_0 (ref), l_v249_0 (ref)
                            if v95.Visible == false then
                                l_v251_0 = nil
                                l_v250_0:Disconnect()
                                l_v250_0 = nil
                                l_v249_0:Disconnect()
                                l_v249_0 = nil
                            end
                        end)
                    end
                end
                for _, v256 in pairs(l_doors_0:GetChildren()) do
                    local v257 = nil
                    local v258 = nil
                    v257 = v256.MouseButton1Click:Connect(function() --[[ Line: 1466 ]]
                        -- upvalues: v92 (ref), v256 (copy)
                        v92:FireServer("lockDoor", v256.Name)
                    end)
                    do
                        local l_v257_0, l_v258_0 = v257, v258
                        l_v258_0 = v95:GetPropertyChangedSignal("Visible"):Connect(function() --[[ Line: 1473 ]]
                            -- upvalues: v95 (ref), l_v258_0 (ref), l_v257_0 (ref)
                            if v95.Visible == false then
                                l_v258_0:Disconnect()
                                l_v258_0 = nil
                                l_v257_0:Disconnect()
                                l_v257_0 = nil
                            end
                        end)
                    end
                end
                for _, v262 in pairs(l_list_1:GetChildren()) do
                    if v262.ClassName == "TextButton" then
                        local v263 = nil
                        local v264 = nil
                        v263 = v262.MouseButton1Click:Connect(function() --[[ Line: 1503 ]]
                            -- upvalues: l_cameras_0 (ref), v262 (copy), v80 (ref), v230 (ref), v97 (ref), l_list_1 (ref), v81 (ref), v99 (ref)
                            local v265 = l_cameras_0:WaitForChild(v262.Name)
                            v80.CameraSubject = v265
                            v80.CFrame = v265.CFrame
                            v230 = v262.Name
                            v97.createStatic("switchStatic", Color3.fromRGB(100, 150, 150), 0.65)
                            v97.removeStatic("switchStatic")
                            for _, v267 in pairs(l_list_1:GetChildren()) do
                                if v267.Name == v230 then
                                    v267.BackgroundColor3 = Color3.fromRGB(85, 0, 0)
                                    v267.BorderColor3 = Color3.fromRGB(255, 0, 0)
                                    v267.stroke.Color = Color3.fromRGB(85, 0, 0)
                                    v81:SetAttribute("reactorZone", v265:GetAttribute("cameraAmbience"))
                                else
                                    v267.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                                    v267.BorderColor3 = Color3.fromRGB(255, 255, 255)
                                    v267.stroke.Color = Color3.fromRGB(0, 0, 0)
                                end
                            end
                            v99.cameraSwitch:Play()
                        end)
                        do
                            local l_v263_0, l_v264_0 = v263, v264
                            l_v264_0 = v95:GetPropertyChangedSignal("Visible"):Connect(function() --[[ Line: 1552 ]]
                                -- upvalues: v95 (ref), l_v264_0 (ref), l_v263_0 (ref)
                                if v95.Visible == false then
                                    l_v264_0:Disconnect()
                                    l_v264_0 = nil
                                    l_v263_0:Disconnect()
                                    l_v263_0 = nil
                                end
                            end)
                        end
                    end
                end
                v97.createStatic("cameraTransitionStatic", Color3.fromRGB(100, 100, 100), 0.2)
                v97.removeStatic("cameraTransitionStatic")
                if v212.Name == "control1" then
                    l_player_0.Position = UDim2.new(0.92, 0, 0.44, 0)
                elseif v212.Name == "control2" then
                    l_player_0.Position = UDim2.new(0.757, 0, 0.409, 0)
                elseif v212.Name == "control3" then
                    l_player_0.Position = UDim2.new(0.687, 0, 0.604, 0)
                end
                v81:SetAttribute("canMove", false)
                l_ProximityPrompt_1.Enabled = false
                v99.cameraOpen:Play()
                v97.createStatic("cameraStatic", Color3.fromRGB(255, 255, 255), 0.93)
                v230 = "1"
                for _, v271 in pairs(l_list_1:GetChildren()) do
                    if v271.Name == v230 then
                        v271.BackgroundColor3 = Color3.fromRGB(85, 0, 0)
                        v271.BorderColor3 = Color3.fromRGB(255, 0, 0)
                        v271.stroke.Color = Color3.fromRGB(85, 0, 0)
                        local v272 = l_cameras_0:WaitForChild(v271.Name)
                        v81:SetAttribute("reactorZone", v272:GetAttribute("cameraAmbience"))
                    else
                        v271.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                        v271.BorderColor3 = Color3.fromRGB(255, 255, 255)
                        v271.stroke.Color = Color3.fromRGB(0, 0, 0)
                    end
                end
                v80.CameraSubject = l_1_0
                v80.CFrame = l_1_0.CFrame
                v95.Visible = true
                v96.Visible = false
                local v273 = nil
                local v274 = nil
                local v275 = nil
                local v276 = nil
                local v277 = nil
                v277 = v88.RenderStepped:Connect(function() --[[ Line: 1661 ]]
                    -- upvalues: v229 (ref), l_icon_0 (ref)
                    if v229 == false then
                        v229 = true
                        if l_icon_0.Visible == true then
                            l_icon_0.Visible = false
                        else
                            l_icon_0.Visible = true
                        end
                        task.wait(1.5)
                        v229 = false
                    end
                end)
                do
                    local l_v273_0, l_v275_0, l_v276_0, l_v277_0 = v273, v275, v276, v277
                    l_v273_0 = v95:GetPropertyChangedSignal("Visible"):Connect(function() --[[ Line: 1686 ]]
                        -- upvalues: v95 (ref), v81 (ref), l_v81_Attribute_0 (ref), v99 (ref), l_ProximityPrompt_1 (ref), v96 (ref), l_v273_0 (ref), l_v275_0 (ref), l_v276_0 (ref), l_v277_0 (ref), v80 (ref), v84 (ref), v238 (ref), v97 (ref)
                        if v95.Visible == false then
                            v81:SetAttribute("reactorZone", l_v81_Attribute_0)
                            v99.cameraDown:Play()
                            l_ProximityPrompt_1.Enabled = true
                            v96.Visible = true
                            v81:SetAttribute("canMove", true)
                            l_v273_0:Disconnect()
                            l_v273_0 = nil
                            l_v275_0:Disconnect()
                            l_v275_0 = nil
                            l_v276_0:Disconnect()
                            l_v276_0 = nil
                            l_v277_0:Disconnect()
                            l_v277_0 = nil
                            v80.CameraSubject = v84
                            v238()
                            v97.removeStatic("cameraStatic")
                        end
                    end)
                    v274 = l_health_0:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 1739 ]]
                        -- upvalues: l_health_0 (copy), l_Value_0 (copy), v95 (ref)
                        if l_health_0.Value < l_Value_0 then
                            v95.Visible = false
                        end
                    end)
                    l_v275_0 = v84.Jumping:Connect(function() --[[ Line: 1750 ]]
                        -- upvalues: v95 (ref)
                        v95.Visible = false
                    end)
                    l_v276_0 = l_leave_0.MouseButton1Click:Connect(function() --[[ Line: 1757 ]]
                        -- upvalues: v95 (ref)
                        v95.Visible = false
                    end)
                end
            end
        end)
        v227 = v87:GetInstanceRemovedSignal("cameraControl"):Connect(function(v282) --[[ Line: 1766 ]]
            -- upvalues: v212 (copy), v227 (ref), v225 (ref), v226 (ref)
            if v212 == v282 then
                if v227 ~= nil then
                    v227:Disconnect()
                    v227 = nil
                end
                v225:Disconnect()
                v225 = nil
                if v226 ~= nil then
                    v226:Disconnect()
                    v226 = nil
                end
            end
        end)
    end)
    v122 = v87:GetInstanceAddedSignal("laserDoorPart"):Connect(function(v283) --[[ Line: 1795 ]]
        -- upvalues: v88 (copy), v83 (copy), v87 (copy), v85 (copy), v102 (copy), v92 (copy)
        local v284 = false
        local v285 = 0.05
        local v286 = nil
        local v287 = nil
        v286 = v88.RenderStepped:Connect(function() --[[ Line: 1808 ]]
            -- upvalues: v284 (ref), v285 (ref), v283 (copy), v83 (ref), v87 (ref), v85 (ref), v102 (ref), v92 (ref)
            if v284 == false then
                v284 = true
                v285 = 0.05
                local l_workspace_PartsInPart_2 = workspace:GetPartsInPart(v283)
                for _, v290 in pairs(l_workspace_PartsInPart_2) do
                    if v290.Name == "collision" and v83:IsAncestorOf(v290) == true then
                        local v291 = false
                        local l_direction_0 = v283:FindFirstChild("direction")
                        if v87:HasTag(v83, "exe") and v87:HasTag(v283, "survivorSide") then
                            v291 = true
                        elseif not v87:HasTag(v83, "exe") and v87:HasTag(v283, "exeSide") then
                            v291 = true
                        end
                        if v291 == true then
                            local v293 = -v85.CFrame.LookVector * 60
                            if l_direction_0 ~= nil then
                                v293 = l_direction_0.WorldCFrame.LookVector * 60
                            end
                            v102.createKnockback(v293, 1.1, 0.8)
                            v92:FireServer("laserHit")
                            v285 = 1
                        end
                    end
                end
                task.wait(v285)
                v284 = false
            end
        end)
        v287 = v87:GetInstanceRemovedSignal("laserDoorPart"):Connect(function(v294) --[[ Line: 1881 ]]
            -- upvalues: v283 (copy), v287 (ref), v286 (ref)
            if v294 == v283 then
                v287:Disconnect()
                v287 = nil
                v286:Disconnect()
                v286 = nil
            end
        end)
    end)
end

return module