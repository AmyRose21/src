-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw
-- [MODIFICADO] Fix definitivo de Yields infinitos, Escáner Global de Mapas y Debug de Trampolines.

local v0 = {}

v0.setObjects = function(_, _, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, _, v16, v17) --[[ Line: 3 ]] --[[ Name: setObjects ]]
    local v18 = nil
    local v19 = nil
    local v20 = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, math.huge, true, 0)
    local v21 = TweenInfo.new(0.25, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v22 = nil
    
    local l_Animation_0 = Instance.new("Animation")
    l_Animation_0.AnimationId = "rbxassetid://" .. 131844718297148 -- trampolin
    local l_Animation_1 = Instance.new("Animation")
    l_Animation_1.AnimationId = "rbxassetid://" .. 71159279017345 -- red rings
    
    local v25 = nil
    local v26 = nil
    local v27 = nil
    local v28 = nil
    local v29 = nil
    local v30 = nil

    v0.checkSpringAssets = function(v31)
        if v31:GetAttribute("SpringInitialized") then return end

        local l_controller_0 = v31:FindFirstChild("controller")
        local l_main_0 = v31:FindFirstChild("main")
        local l_pad_0 = v31:FindFirstChild("pad")
        local l_hitbox_0 = v31:FindFirstChild("hitbox")

        if l_controller_0 and l_main_0 and l_pad_0 and l_hitbox_0 then
            v31:SetAttribute("SpringInitialized", true)
            print("🔧 [SPRING INIT] Trampolín activado:", v31:GetFullName())
            v0.setSpring(l_controller_0, l_main_0, l_pad_0, l_hitbox_0)
        else
            local v36 = nil
            local v37 = nil
            v36 = v31.ChildAdded:Connect(function(v38)
                if v31:GetAttribute("SpringInitialized") then return end

                if v38.Name == "controller" then l_controller_0 = v38
                elseif v38.Name == "main" then l_main_0 = v38
                elseif v38.Name == "pad" then l_pad_0 = v38
                elseif v38.Name == "hitbox" then l_hitbox_0 = v38 end
                
                if l_controller_0 and l_main_0 and l_pad_0 and l_hitbox_0 then
                    v31:SetAttribute("SpringInitialized", true)
                    print("🔧 [SPRING INIT] Trampolín ensamblado y activado:", v31:GetFullName())
                    v0.setSpring(l_controller_0, l_main_0, l_pad_0, l_hitbox_0)
                end
            end)

            l_v37_0 = v31.Destroying:Connect(function()
                if l_v37_0 then l_v37_0:Disconnect() l_v37_0 = nil end
                if v36 then v36:Disconnect() v36 = nil end
            end)
        end
    end

    v0.setSpring = function(v41, v42, v43, v44, v45) 
        -- Agregamos un Timeout (3s) para evitar que el script se cuelgue si falta la parte
        local l_position_0 = v43:WaitForChild("position", 3)
        local l_attachment_0 = v43:WaitForChild("attachment", 3)
        
        if not l_position_0 or not l_attachment_0 then
            warn("❌[SPRING ERROR] Trampolín defectuoso, le falta position o attachment:", v43.Parent:GetFullName())
            return
        end

        if v43:FindFirstChild("springSound") == nil then
            local l_Sound_0 = Instance.new("Sound")
            l_Sound_0.Name = "springSound"
            l_Sound_0.SoundId = "rbxassetid://" .. 92245411686015
            l_Sound_0.Volume = 1.5
            l_Sound_0.SoundGroup = v6.soundEffects
            l_Sound_0.Parent = v43
        end
        
        local v49 = v41:LoadAnimation(l_Animation_0)
        local v50 = nil
        local v51 = nil
        local v52 = {}
        local v53 = false
        local v54 = 5
        local l_Color_0 = v43.Color
        
        v42.Transparency = 1
        v44.Transparency = 1
        
        if v45 ~= true then
            for _, v57 in pairs(v43:GetChildren()) do
                if v57.ClassName == "Attachment" then
                    v57.Visible = false
                elseif v57.ClassName == "Beam" then
                    v57.Enabled = false
                end
            end
        end
        
        v50 = v4.Died:Connect(function() 
            if v50 then v50:Disconnect() v50 = nil end
            if v51 then v51:Disconnect() v51 = nil end
            v43.Color = l_Color_0
        end)
        
        v51 = v44.Touched:Connect(function(v58) 
            print("🚀 [SPRING TOUCH] Algo tocó el trampolín:", v58.Name)
            
            local localPlayer = game.Players.LocalPlayer
            local localChar = localPlayer.Character

            -- [FIX RIGS ANIDADOS] Antes: FindFirstAncestorOfClass("Model")
            -- devolvia el submodelo "torso"/"lower" del rig (los cuerpos
            -- custom usan submodelos) y nunca llegaba al personaje raiz:
            -- el trampolin DETECTABA el toque pero la validacion quedaba
            -- en "Valido: false" y no impulsaba a nadie. Ahora:
            --   1) Los hitboxes de habilidad (hammerSpinHitbox,
            --      spindashHitbox, chargeHitbox, homingAttackHitbox,
            --      pushHitbox, etc.) NO disparan el rebote: evita
            --      impulsos accidentales al pasar cerca con el martillo.
            --   2) Si la parte pertenece a TU personaje, eres tu
            --      (funciona con cualquier profundidad de submodelos).
            --   3) Si no, se sube por la cadena de Models hasta dar con
            --      un senuelo (tag "decoy") o un jugador (display).
            local hitCharacter = nil

            if string.find(v58.Name:lower(), "hitbox", 1, true) then
                return
            end

            if localChar and localChar:IsAncestorOf(v58) then
                hitCharacter = localChar
            else
                local l_m_0 = v58:FindFirstAncestorOfClass("Model")
                while l_m_0 do
                    if v9:HasTag(l_m_0, "decoy") then
                        hitCharacter = l_m_0
                        break
                    end
                    if v13:FindFirstChild(l_m_0.Name) then
                        hitCharacter = l_m_0
                        break
                    end
                    l_m_0 = l_m_0:FindFirstAncestorOfClass("Model")
                end
            end

            if not hitCharacter then return end
            
            -- Ignorar señuelos
            if v9:HasTag(hitCharacter, "decoy") then
                if table.find(v52, hitCharacter) == nil then
                    table.insert(v52, hitCharacter)
                    v49:Play(0.2)
                    v43.springSound:Play()
                    l_attachment_0.smoke:Emit(15)
                    task.delay(2, function()
                        local idx = table.find(v52, hitCharacter)
                        if idx then table.remove(v52, idx) end
                    end)
                end
                return 
            end

            local v59 = nil 
            local v60 = nil 
            local v61 = nil 
            
            if hitCharacter == localChar then
                v59 = localChar
                v60 = v13:FindFirstChild(localPlayer.Name) 
                v61 = localChar:FindFirstChild("HumanoidRootPart")
            elseif v13:FindFirstChild(hitCharacter.Name) then
                v59 = hitCharacter
                v60 = v13:FindFirstChild(v59.Name) 
                v61 = v59:FindFirstChild("HumanoidRootPart")
            end

            print("⚙️ [SPRING VALIDATION] Identificando a:", hitCharacter.Name, "| Valido:", v59 ~= nil, "| Display:", v60 ~= nil, "| Root:", v61 ~= nil)

            if v59 ~= nil and v60 ~= nil and v61 ~= nil then
                local isStunned = v11:GetAttribute("isStunned") == true
                local isDead = v11:GetAttribute("isDead") == true
                local isGrabbed = v60:FindFirstChild("grabbing") or v60:FindFirstChild("grabbed")
                local hasLunge = v61:FindFirstChild("lunge") or v61:FindFirstChild("knockback")

                print("⚖️ [SPRING STATUS] Stun:", isStunned, "Dead:", isDead, "Grab:", isGrabbed ~= nil, "Lunge/KB:", hasLunge ~= nil)

                if not isGrabbed and (v59 ~= localChar or (not isStunned and not isDead)) and not hasLunge then
                    
                    if v59 == localChar and v53 == false then
                        print("✅ [SPRING ACTIVATE] ¡Lanzando al jugador local!")
                        v53 = true
                        
                        if v12 and v12.FireServer then 
                             v12:FireServer("playSpringSound", v43) 
                        end
                        
                        l_attachment_0.smoke:Emit(15)
                        v43.Color = Color3.fromRGB(0, 0, 0)
                        
                        local l_WorldPosition_0 = l_position_0.WorldPosition
                                                for _, v66 in pairs(v61:GetChildren()) do
                                                        if v66:IsA("LinearVelocity") or v66:IsA("BodyVelocity") then
                                                                if v66:IsA("LinearVelocity") then
                                                                        v66.Enabled = false
                                                                elseif v66:IsA("BodyVelocity") then
                                                                        -- Guardamos el MaxForce original para poder restaurarlo después del salto
                                                                        if not v66:GetAttribute("OriginalMaxForce") then
                                                                                v66:SetAttribute("OriginalMaxForce", v66.MaxForce)
                                                                        end
                                                                        v66.MaxForce = Vector3.new(0, 0, 0) -- Apagamos la fuerza del BodyVelocity de forma segura
                                                                end
                                                                if v66.Name == "springBoost" then v66:Destroy() end
                                                        end
                                                end
                        
                        local l_LinearVelocity_0 = Instance.new("LinearVelocity")
                        l_LinearVelocity_0.Name = "springBoost"
                        
                        local targetAttachment = v61:FindFirstChild("RootAttachment") or v61:FindFirstChildOfClass("Attachment")
                        if not targetAttachment then
                            targetAttachment = Instance.new("Attachment")
                            targetAttachment.Name = "SpringAttachmentFallback"
                            targetAttachment.Parent = v61
                        end
                        
                        l_LinearVelocity_0.Attachment0 = targetAttachment
                        l_LinearVelocity_0.RelativeTo = Enum.ActuatorRelativeTo.World
                        l_LinearVelocity_0.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
                        l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                        l_LinearVelocity_0.MaxAxesForce = Vector3.new(0, 100000, 0)
                        
                        local customForce = (v41.Parent and v41.Parent:GetAttribute("BounceForce")) or 70
                        l_LinearVelocity_0.VectorVelocity = Vector3.new(0, customForce, 0)
                        l_LinearVelocity_0.Parent = v61

                        -- [FIX TRAMPOLIN EN SUELO] El Humanoid en estado Running fija su
                        -- velocidad Y a 0 y le ganaba el pulso al LinearVelocity: por eso
                        -- el trampolin no despegaba si lo tocabas parado en el piso (y en
                        -- el aire si, porque en Freefall ya no pelea). Solucion: pasar el
                        -- humanoid a Freefall al crear el impulso + nudge de despegue en
                        -- el primer frame para que nada lo frene.
                        local l_Humanoid_0 = (v61.Parent and v61.Parent:FindFirstChildOfClass("Humanoid")) or nil
                        if l_Humanoid_0 then
                            pcall(function()
                                l_Humanoid_0:ChangeState(Enum.HumanoidStateType.Freefall)
                            end)
                        end
                        local l_AssemblyVel_0 = v61.AssemblyLinearVelocity
                        v61.AssemblyLinearVelocity = Vector3.new(l_AssemblyVel_0.X, math.max(l_AssemblyVel_0.Y, customForce), l_AssemblyVel_0.Z)

                        local l_ActivateTime_0 = tick()

                        -- [FIX POTENCIA VANILLA] La altura del 'position' del pad ES el afinado
                        -- por mapa de los trampolines vanilla: el corte original (|v70| < 8)
                        -- soltaba el impulso al LLEGAR a esa altura y les ponia un tope. El
                        -- corte 100% fisico del fix del suelo les quito ese tope y ahora la
                        -- rampa les paga de mas ~78 studs sobre el 'position' (por eso los
                        -- trampolines ya afinados pegan mas fuerte de lo debido). Capturamos
                        -- la altura relativa EN EL MOMENTO DEL TOQUE para devolverles el tope
                        -- original SOLO cuando el toque viene de abajo del 'position' (el caso
                        -- afinado por mapa), sin tocar el caso tierra / mapas 1.0-OM que el fix
                        -- del suelo arreglo.
                        local v70_touch = math.floor(l_WorldPosition_0.Y - v61.Position.Y)
                        local v68 = nil
                        local v69 = nil
                        v68 = v7.RenderStepped:Connect(function()
                            if not v61 or not v61.Parent or not l_LinearVelocity_0.Parent then 
                                if v68 then v68:Disconnect() end
                                return
                            end
                            
                            local baseForce = (v41.Parent and v41.Parent:GetAttribute("BounceForce")) or 70
                            local v70 = math.floor(l_WorldPosition_0.Y - v61.Position.Y)
                            
                            l_LinearVelocity_0.VectorVelocity = Vector3.new(0, math.floor(v70 * 0.9 + baseForce), 0)

                            -- [FIX TRAMPOLIN EN SUELO + POTENCIA VANILLA] Corte dual:
                            -- * Toque clasico desde abajo (v70_touch >= 8, root 8+ studs
                            --   bajo el 'position'): TOPE ORIGINAL restaurado, el impulso
                            --   se suelta al LLEGAR al 'position' (v70 < 8). Esto devuelve
                            --   a los trampolines vanilla su potencia afinada por mapa.
                            -- * Toque a ras o desde arriba del 'position' (v70_touch < 8,
                            --   tiros desde el piso y mapas 1.0/OM): corte 100% fisico del
                            --   fix del suelo (0.3s sin subir), que es el que arreglo el
                            --   despegue desde tierra.
                            -- El corte fisico queda ademas como red de seguridad para el
                            -- caso clasico (techo que bloquea el ascenso y te deja colgado).
                            if (v70_touch >= 8 and v70 < 8) or (tick() - l_ActivateTime_0 > 0.3 and v61.AssemblyLinearVelocity.Y <= 0) then
                                l_LinearVelocity_0:Destroy()
                            end
                        end)
                        
                        do
                            local l_v68_0, l_v69_0 = v68, v69
                                                        l_v69_0 = l_LinearVelocity_0.Destroying:Connect(function()
                                                                if l_v69_0 then l_v69_0:Disconnect() l_v69_0 = nil end
                                                                if l_v68_0 then l_v68_0:Disconnect() l_v68_0 = nil end
                                                                if v61 then
                                                                        for _, v74 in pairs(v61:GetChildren()) do
                                                                                if (v74:IsA("LinearVelocity") or v74:IsA("BodyVelocity")) and v74.Name ~= "springBoost" then
                                                                                        -- [FIX PEEL OUT / DROP DASH]: Encendemos las físicas de vuelta de forma segura
                                                                                        if v74:IsA("LinearVelocity") then
                                                                                                v74.Enabled = true
                                                                                        elseif v74:IsA("BodyVelocity") then
                                                                                                local origForce = v74:GetAttribute("OriginalMaxForce")
                                                                                                v74.MaxForce = origForce or Vector3.new(100000, 100000, 100000)
                                                                                                v74:SetAttribute("OriginalMaxForce", nil) -- Limpiar atributo de respaldo
                                                                                        end
                                                                                end
                                                                        end
                                                                end
                                                        end)
                            
                            v10:AddItem(l_LinearVelocity_0, 1)
                            
                            v54 = v9:HasTag(localChar, "exe") and 2 or 5
                            task.delay(v54, function()
                                v43.Color = l_Color_0
                                v53 = false
                            end)
                        end

                    elseif v59 ~= localChar and table.find(v52, v59) == nil then
                        table.insert(v52, v59)
                        v49:Play(0.2)
                        v43.springSound:Play()
                        l_attachment_0.smoke:Emit(15)
                        
                        v54 = v9:HasTag(v59, "exe") and 2 or 5
                        task.delay(v54, function()
                            local idx = table.find(v52, v59)
                            if idx then table.remove(v52, idx) end
                        end)
                    end
                else
                    print("🛑 [SPRING] Rechazado por validaciones de estado (Stun, Muerte, Lunge o Grab).")
                end
            end
        end)
    end
    
    task.spawn(function()
        if game:GetService("RunService"):IsStudio() then
            local success, response = pcall(function()
                return workspace.game:WaitForChild("structure", 3)
            end)

            if success and response then
                local springInStructure = response:FindFirstChild("spring")
                if springInStructure then
                    v0.checkSpringAssets(springInStructure)
                end
            end
        end
    end)
    
    v0.checkRingAssets = function(v77)
        local l_hitbox_1 = v77:FindFirstChild("hitbox")
        local l_controller_1 = v77:FindFirstChild("controller")
        local l_ring_0 = v77:FindFirstChild("ring")
        local l_main_1 = v77:FindFirstChild("main")
        
        if l_hitbox_1 ~= nil and l_controller_1 ~= nil and l_ring_0 ~= nil and l_main_1 ~= nil then
            v0.setRing(v77, l_hitbox_1, l_controller_1, l_ring_0, l_main_1)
        else
            local v82 = nil
            local v83 = nil
            v82 = v77.ChildAdded:Connect(function(v84)
                if v84.Name == "hitbox" then l_hitbox_1 = v84
                elseif v84.Name == "controller" then l_controller_1 = v84
                elseif v84.Name == "ring" then l_ring_0 = v84
                elseif v84.Name == "main" then l_main_1 = v84 end
                
                if l_hitbox_1 ~= nil and l_controller_1 ~= nil and l_ring_0 ~= nil and l_main_1 ~= nil then
                    v0.setRing(v77, l_hitbox_1, l_controller_1, l_ring_0, l_main_1)
                end
            end)
            
            l_v83_0 = v77.Destroying:Connect(function()
                if l_v83_0 then l_v83_0:Disconnect() l_v83_0 = nil end
                if v82 then v82:Disconnect() v82 = nil end
            end)
        end
    end
    
    v0.setRing = function(v87, v88, v89, v90, v91)
        local v92 = false
        local v93 = nil
        if v88.Color == Color3.fromRGB(255, 0, 0) then
            local l_Sound_1 = Instance.new("Sound")
            l_Sound_1.Name = "picked"
            l_Sound_1.SoundId = "rbxassetid://" .. 1044837777
            l_Sound_1.Volume = 0.6
            l_Sound_1.SoundGroup = v6.soundEffects
            l_Sound_1.Parent = v90
            local l_Sound_2 = Instance.new("Sound")
            l_Sound_2.Looped = true
            l_Sound_2.Name = "sfx"
            l_Sound_2.SoundId = "rbxassetid://9126656749"
            l_Sound_2.Volume = 2
            l_Sound_2.SoundGroup = v6.soundEffects
            l_Sound_2.Parent = v90
            l_Sound_2:Play()
            v88.Color = Color3.fromRGB(0, 255, 0)
            v88.Transparency = 1
            v91.Transparency = 1
            v89:LoadAnimation(l_Animation_1):Play(0.2)
        end
        v93 = v88.Touched:Connect(function(v96)
            local localChar = game.Players.LocalPlayer.Character
            local localDisplay = v13:FindFirstChild(game.Players.LocalPlayer.Name)
            
            if localChar and localChar:IsAncestorOf(v96) == true and localDisplay ~= nil and v92 == false and v9:HasTag(localChar, "alive") and v90.Transparency ~= 1 then
                if v90.Color == Color3.fromRGB(255, 0, 0) and localDisplay:FindFirstChild("hallucinations") == nil then
                    v92 = true
                    v12:FireServer("ringCollected", v87) 
                    v90.Transparency = 1
                    v90.light.Enabled = false
                    v90.attachment.sparkles:Emit(50)
                    v90.picked:Play()
                    return
                elseif v90.Color == Color3.fromRGB(255, 176, 0) then
                    v92 = true
                    v12:FireServer("ringCollected", v87)
                    v90.Transparency = 1
                    v90.light.Enabled = false
                    v90.attachment.sparkles:Emit(50)
                    v90.picked:Play()
                end
            end
        end)
    end
    
    v0.lookForMapObjects = function()
        v0.findCurrentMap()
        if v19 ~= nil then
            print("🗺️[MAP SCAN] Iniciando escaneo de mapa para:", v19.Name)
            
            local l_default_0 = v19:FindFirstChild("default")
            
            if l_default_0 then
                local l_springs_0 = l_default_0:FindFirstChild("springs")
                local l_rings_0 = l_default_0:FindFirstChild("rings")
                
                if l_springs_0 then
                    print("✅ [MAP SCAN] Carpeta 'springs' encontrada!")
                    for _, v104 in pairs(l_springs_0:GetDescendants()) do
                        if v104.Name == "spring" then v0.checkSpringAssets(v104) end
                    end
                    v25 = l_springs_0.DescendantAdded:Connect(function(v107)
                        if v107.Name == "spring" then v0.checkSpringAssets(v107) end
                    end)
                end
                
                if l_rings_0 then
                    for _, v106 in pairs(l_rings_0:GetDescendants()) do
                        if v106.Name == "red ring" then v0.checkRingAssets(v106) end
                    end
                    v26 = l_rings_0.DescendantAdded:Connect(function(v108)
                        if v108.Name == "red ring" then v0.checkRingAssets(v108) end
                    end)
                end
            end

            -- [NUEVO] Escaneo Global Seguro (Busca trampolines sueltos que no estén en la carpeta 'springs')
            print("🌐 [MAP SCAN] Escaneo secundario global en progreso...")
            for _, obj in ipairs(v19:GetDescendants()) do
                if obj.Name == "spring" then
                    v0.checkSpringAssets(obj)
                elseif obj.Name == "red ring" then
                    v0.checkRingAssets(obj)
                end
            end

            v27 = v19.DescendantAdded:Connect(function(desc)
                if desc.Name == "spring" then
                    v0.checkSpringAssets(desc)
                elseif desc.Name == "red ring" then
                    v0.checkRingAssets(desc)
                end
            end)

            if v19 then
                v28 = v19.Destroying:Connect(function()
                    if v28 then v28:Disconnect() v28 = nil end
                    if v25 then v25:Disconnect() v25 = nil end
                    if v26 then v26:Disconnect() v26 = nil end
                    if v27 then v27:Disconnect() v27 = nil end
                end)
            end
        end
    end

    v0.findCurrentMap = function()
        if v14:FindFirstChildOfClass("Folder") then
            v19 = v14:FindFirstChildOfClass("Folder")
        elseif v14:FindFirstChildOfClass("Model") then
            v19 = v14:FindFirstChildOfClass("Model")
        else
            v19 = nil
        end
        return v19
    end

    v0.setTurret = function(v112)
        local l_PrimaryPart_0 = v112.PrimaryPart
        local l_settings = v112:WaitForChild("settings", 3)
        if not l_settings then return end
        local l_target_0 = l_settings:WaitForChild("target", 3)
        if not l_target_0 then return end
        
        local v115 = false
        local v116 = nil
        local v117 = nil
        local v118 = nil
        
        v117 = v7.RenderStepped:Connect(function()
            if v115 == false then
                v115 = true
                if l_target_0.Value ~= "none" and workspace:FindFirstChild(l_target_0.Value) then
                    pcall(function()
                        local l_HumanoidRootPart_0 = workspace[l_target_0.Value].HumanoidRootPart
                        local v120 = CFrame.lookAt(l_PrimaryPart_0.Position, (Vector3.new(l_HumanoidRootPart_0.Position.X, l_PrimaryPart_0.Position.Y, l_HumanoidRootPart_0.Position.Z)))
                        v116 = v8:Create(l_PrimaryPart_0, v21, {
                            CFrame = v120
                        })
                        v116:Play()
                    end)
                end
                task.wait(0.2)
                v115 = false
            end
        end)
        v118 = v9:GetInstanceRemovedSignal("turret"):Connect(function(v121)
            if v121 == v112 then
                if v118 then v118:Disconnect() v118 = nil end
                if v117 then v117:Disconnect() v117 = nil end
            end
        end)
    end
    
    v0.indicateRing = function(v122, v123, v124, v125, v126)
        local l_hitbox_2 = v122:WaitForChild("hitbox", 3)
        local l_ring_1 = v122:WaitForChild("ring", 3)
        local l_main_2 = v122:WaitForChild("main", 3)
        
        if not l_hitbox_2 or not l_ring_1 or not l_main_2 then return end
        
        local v130 = nil
        local v131 = nil
        local v132 = nil
        
        l_hitbox_2.Transparency = 1
        l_main_2.Transparency = 1
        
        if v124 == true then
            if v125 == nil then
                v0.showRing(v122, v123, v126)
            else
                local v133 = false
                for _, v135 in pairs(v125) do
                    if v133 == false and v11:GetAttribute("reactorZone") == v135 then
                        v133 = true
                    end
                end
                if v133 == true then
                    v0.showRing(v122, v123, v126)
                end
                v130 = v11:GetAttributeChangedSignal("reactorZone"):Connect(function()
                    local v136 = false
                    for _, v138 in pairs(v125) do
                        if v136 == false and v11:GetAttribute("reactorZone") == v138 then
                            v136 = true
                        end
                    end
                    if v136 == true then
                        v0.showRing(v122, v123, v126)
                    else
                        v0.hideRing(v122)
                    end
                end)
            end
            
            v131 = l_ring_1:GetPropertyChangedSignal("Transparency"):Connect(function()
                if l_ring_1.Transparency >= 1 then
                    v0.hideRing(v122)
                end
            end)
        end
        v132 = v122.Destroying:Connect(function()
            v0.hideRing(v122)
            if v132 then v132:Disconnect() v132 = nil end
            if v131 then v131:Disconnect() v131 = nil end
            if v130 then v130:Disconnect() v130 = nil end
        end)
    end
    
    v0.showRing = function(v139, v140, v141)
        if v139:FindFirstChild("ringHighlight") == nil then
            local l_Highlight_0 = Instance.new("Highlight")
            local v143 = v16.arrow:Clone()
            l_Highlight_0.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            l_Highlight_0.OutlineColor = v140
            l_Highlight_0.FillColor = v140
            l_Highlight_0.Name = "ringHighlight"
            l_Highlight_0.Parent = v139
            v143.arrow.ImageColor3 = v140
            v143.Parent = v139
            v22 = v8:Create(v143, v20, {
                StudsOffset = Vector3.new(0, 20, 0, 0)
            })
            v22:Play()
            if v141 == true then
                v17.createDirectionalIndicator(v139, v140, nil)
            end
        end
    end
    
    v0.hideRing = function(v144)
        if v144:FindFirstChild("ringHighlight") then
            v144.ringHighlight:Destroy()
        end
        if v144:FindFirstChild("arrow") then
            v144.arrow:Destroy()
        end
        v17.removeSpecificDirectionalIndicator(v144)
    end
    
    v9:GetInstanceAddedSignal("exit"):Connect(function(v145)
        local mapFolder = v14:FindFirstChildOfClass("Folder") or v14:FindFirstChildOfClass("Model")
        if mapFolder and mapFolder.Name ~= "not perfect" then
            v0.indicateRing(v145, Color3.fromRGB(170, 255, 0), true, nil)
        else
            v0.indicateRing(v145, Color3.fromRGB(170, 255, 0), true, {"not perfect stage 2"})
        end
    end)
    
    v9:GetInstanceAddedSignal("dullRing"):Connect(function(v146)
        v0.indicateRing(v146, Color3.fromRGB(255, 255, 255), true, {"none", "stage collapse"}, true)
    end)
    
    v9:GetInstanceAddedSignal("exeRing"):Connect(function(v147)
        local v148 = nil
        local v149 = nil
        if v9:HasTag(v3, "exe") then
            v0.indicateRing(v147, Color3.fromRGB(255, 0, 0), true, {"not perfect stage 2"})
        else
            v0.indicateRing(v147, Color3.fromRGB(255, 0, 0), false, nil)
            v148 = v9:GetInstanceAddedSignal("exe"):Connect(function(v150)
                if v150 == v3 then
                    v0.indicateRing(v147, Color3.fromRGB(255, 0, 0), true, {"not perfect stage 2"})
                    if v148 then v148:Disconnect() v148 = nil end
                end
            end)
        end
        v149 = v9:GetInstanceRemovedSignal("exeRing"):Connect(function(v151)
            if v151 == v147 then
                if v149 then v149:Disconnect() v149 = nil end
                if v148 then v148:Disconnect() v148 = nil end
            end
        end)
    end)
    
    v14.ChildAdded:Connect(function(v152)
        if v152.ClassName == "Folder" or v152.ClassName == "Model" then
            v0.lookForMapObjects()
        end
    end)
    
    v29 = v9:GetInstanceAddedSignal("morphed"):Connect(function(v153)
        if v153 == v3 then
            v18 = v13:WaitForChild(v153.Name)
            if v29 then v29:Disconnect() v29 = nil end
        end
    end)
    
    v30 = v9:GetInstanceAddedSignal("turret"):Connect(function(v154)
        v0.setTurret(v154)
    end)
    
    for _, v156 in pairs(v9:GetTagged("turret")) do
        v0.setTurret(v156)
    end
    
    for _, v158 in pairs(v9:GetTagged("debugSpring")) do
        local l_controller_2 = v158:FindFirstChild("controller")
        local l_main_3 = v158:FindFirstChild("main")
        local l_pad_1 = v158:FindFirstChild("pad")
        local l_hitbox_3 = v158:FindFirstChild("hitbox")
        v0.setSpring(l_controller_2, l_main_3, l_pad_1, l_hitbox_3, true)
    end
    
    if v0.findCurrentMap() ~= nil then
        v0.lookForMapObjects()
    end
end

return v0