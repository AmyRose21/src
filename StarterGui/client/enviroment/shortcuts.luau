-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw
-- [FIXED]: Patched changeCurrentAudio to prevent nil reference on Game Over.

local v0 = {}
local ReplicatedStorage = game:GetService("ReplicatedStorage") -- Necesario para chequear LMS global
local Lighting = game:GetService("Lighting")

v0.setShortcuts = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16) --[[ Line: 3 ]] --[[ Name: setShortcuts ]]
    -- upvalues: v0 (copy)
    
    -- Helper para verificar LMS
    local function isLMSActive()
        return ReplicatedStorage:GetAttribute("LMSActive") == true
    end

    v0.setEnviroment = function(v17, v18) --[[ Line: 6 ]] --[[ Name: setEnviroment ]]
        -- upvalues: v0 (ref), v16 (copy), v5 (copy), v9 (copy), v12 (copy)
        
        -- 1. Aplicar la base visual del mapa (Siempre debe ejecutarse)
        v0.callEnviromentTemplate(v17)
        
        -- 2. Lógica de Selección/Lobby (Niebla densa para selección)
        if v16.Visible == true and v18 == nil or v18 == "selection" then
            v0.setBlur(7)
            v5.Density = 0.7
        end

        local lmsMode = isLMSActive()

        -- 3. Lógica específica por mapa (Visuales + Audio condicional)
        if v17 == "lobby" then
            if not lmsMode then v9.wind:Play() end
            return
        else
            if v17 == "hill" or v17 == "GREEN HILL" or v17 == "hill 1.0" then -- [SERIE 1.0] misma logica que hill
                if #v12:GetTagged("exit") > 0 or v18 == "escape" then
                    -- Visuales (Siempre)
                    v0.setColorCorrection(0.15, 0.4, -0.9, Color3.fromRGB(250, 50, 0))
                    v0.setBlur(8)
                    
                    -- Audio (Solo si no hay LMS)
                    if not lmsMode then
                        v9.tornado:Play()
                        v9.hardRain:Play()
                        v9.wind:Play()
                        v9.storm:Play()
                        v9.waves:Play()
                    end
                    return
                elseif v16.Visible == false or v18 == "regular" then
                    if not lmsMode then
                        v9.rain:Play()
                        v9.wind:Play()
                        v9.storm:Play()
                        v9.waves:Play()
                    end
                    return
                end
            elseif v17 == "act 9" then
                return
            elseif v17 == "you can't run" or v17 == "you can't run 1.0" then -- [SERIE 1.0]
                return
            elseif v17 == "hide and seek" or v17 == "hide and seek 1.0" then -- [SERIE 1.0]
                if #v12:GetTagged("exit") > 0 or v18 == "escape" then
                    -- Visuales
                    v0.setColorCorrection(0, 0.2, -0.5, Color3.fromRGB(255, 49, 49))
                    
                    -- Audio
                    if not lmsMode then
                        v9.lava:Play()
                        v9.fire:Play()
                    end
                    return
                elseif v16.Visible == false or v18 == "regular" then
                    if not lmsMode then
                        v9.lava:Play()
                        v9.fire:Play()
                    end
                    return
                end
            elseif v17 == "hide and seek act 2" or v17 == "mystic cave" or v17 == "hide and seek act 2 1.0" then -- [SERIE 1.0]
                if #v12:GetTagged("exit") > 0 or v18 == "escape" then
                    if not lmsMode then
                        v9.cave:Play()
                        v0.setSoundAmbient(300, 2, "ConcertHall")
                    end
                    return
                elseif v16.Visible == false or v18 == "regular" then
                    if not lmsMode then
                        v9.cave:Play()
                        v0.setSoundAmbient(300, 2, "ConcertHall")
                    end
                    return
                end
            elseif v17 == "..." or v17 == "x's castle" then -- [X CASTLE] misma logica que "..." (pedido de la duena)
                if #v12:GetTagged("exit") > 0 or v18 == "escape" then
                    -- Visuales
                    v0.setColorCorrection(0.3, 0.5, -0.5, Color3.fromRGB(216, 119, 119))
                    
                    -- Audio
                    if not lmsMode then
                        v0.setSoundAmbient(300, 2, "ConcertHall")
                    end
                    return
                elseif v16.Visible == false or v18 == "regular" then
                    if not lmsMode then
                        v0.setSoundAmbient(300, 2, "ConcertHall")
                    end
                    return
                end
            elseif v17 == "YCR" then -- [MAPA OM] Ciudad morada de noche con tormenta (audio original: truenos)
                if #v12:GetTagged("exit") > 0 or v18 == "escape" then
                    -- Visuales: mismas que la fase normal (asi era su Final80 original)
                    -- Audio: la tormenta sigue; la musica Final80 hace el drama
                    if not lmsMode then
                        v9.storm:Play()
                        v9.wind:Play()
                    end
                    return
                elseif v16.Visible == false or v18 == "regular" then
                    if not lmsMode then
                        v9.storm:Play()
                        v9.wind:Play()
                    end
                    return
                end
            elseif v17 == "Green HillV0.1" then -- [MAPA OM] Despejado de dia (SIN lluvia ni niebla en fase normal)
                if #v12:GetTagged("exit") > 0 or v18 == "escape" then
                    -- Final80 original: cielo cargado con reflejo (glare 4.11) y tinte lavanda
                    v0.setColorCorrection(0.28, 0.7, -0.8, Color3.fromRGB(220, 180, 255))
                    v0.setAtmosphere(0.393, Color3.fromRGB(152, 152, 152), Color3.fromRGB(99, 99, 99), 4.11, 1.88)
                    v0.setBlur(3)
                    -- Audio: tormenta electrica (el Final80 original tenia rayos cayendo)
                    if not lmsMode then
                        v9.storm:Play()
                        v9.hardRain:Play()
                        v9.wind:Play()
                    end
                    return
                elseif v16.Visible == false or v18 == "regular" then
                    -- Fase normal: mapa despejado, sin niebla y sin lluvia (pedido de la duena)
                    if not lmsMode then
                        v0.setSoundAmbient(300, 2, "NoReverb")
                    end
                    return
                end
            elseif v17 == "kind and fair" or v17 == "kind and fair 1.0" then -- [SERIE 1.0]
                if #v12:GetTagged("exit") > 0 or v18 == "escape" then
                    -- Visuales (Críticas para este mapa en escape)
                    v0.setLighting(Color3.fromRGB(70, 70, 70), 1, 1, 1, Color3.fromRGB(0, 0, 0), 0)
                    v0.setColorCorrection(0, 0, -0.3, Color3.fromRGB(222, 216, 255))
                    return
                end
            elseif v17 == "base" then
                if #v12:GetTagged("exit") > 0 or v18 == "escape" then
                    -- Visuales
                    v0.setColorCorrection(0.1, 0, -0.7, Color3.fromRGB(255, 106, 106))
                    v0.setBlur(8)
                    
                    -- Audio
                    if not lmsMode then
                        v9.alarm:Play()
                    end
                    return
                elseif v16.Visible == false or v18 == "regular" then
                    if not lmsMode then
                        v9.machines:Play()
                    end
                    return
                end
            elseif v17 == "not perfect" or v17 == "not perfect OM" then
                if #v12:GetTagged("exit") > 0 or v18 == "escape" then
                    -- Visuales
                    v0.callReactorTemplate("not perfect stage 2", true)
                    
                    -- Audio
                    if not lmsMode then
                        v9.whispers:Play()
                    end
                    return
                elseif v16.Visible == false or v18 == "regular" then
                    if not lmsMode then
                        v9.wind:Play()
                    end
                end
                        end
            return
        end
    end
    v0.callEnviromentTemplate = function(v19) --[[ Line: 162 ]] --[[ Name: callEnviromentTemplate ]]
        -- upvalues: v0 (ref)
        if v19 == "lobby" then
            v0.setColorCorrection(0, 0, -0.5, Color3.fromRGB(255, 255, 255))
            v0.setAtmosphere(0.5, Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255), 0, 0)
            v0.setLighting(Color3.fromRGB(255, 255, 255), 3, 1, 1, Color3.fromRGB(150, 150, 150), 0)
            v0.setEnviromentEffect(nil)
            v0.setBlur(7)
            return
        elseif v19 == "hill" or v19 == "GREEN HILL" or v19 == "hill 1.0" then -- [SERIE 1.0] misma ambientacion que hill
            v0.setColorCorrection(0.2, 0.5, -0.9, Color3.fromRGB(203, 220, 198))
            v0.setAtmosphere(0.6, Color3.fromRGB(200, 200, 200), Color3.fromRGB(200, 200, 200), 2, 2)
            v0.setLighting(Color3.fromRGB(70, 70, 70), 2, 1, 1, Color3.fromRGB(70, 70, 70), 0)
            v0.setEnviromentEffect("rain")
            v0.setBlur(7)
            return
        elseif v19 == "you can't run" or v19 == "you can't run 1.0" then -- [SERIE 1.0]
            v0.setColorCorrection(0.1, 0.2, -0.5, Color3.fromRGB(255, 117, 117))
            v0.setAtmosphere(0.5, Color3.fromRGB(150, 0, 0), Color3.fromRGB(150, 0, 0), 0, 5)
            v0.setLighting(Color3.fromRGB(70, 70, 70), 2, 1, 1, Color3.fromRGB(70, 70, 70), 12)
            v0.setEnviromentEffect(nil)
            v0.setBlur(7)
            return
        elseif v19 == "hide and seek" or v19 == "hide and seek 1.0" then -- [SERIE 1.0]
            v0.setColorCorrection(0, 1.4, -0.5, Color3.fromRGB(255, 255, 200))
            v0.setAtmosphere(0.5, Color3.fromRGB(170, 0, 0), Color3.fromRGB(85, 0, 0), 0, 2)
            v0.setLighting(Color3.fromRGB(70, 70, 70), 2, 1, 1, Color3.fromRGB(70, 70, 70), 12)
            v0.setEnviromentEffect("ashes")
            v0.setBlur(7)
            return
        elseif v19 == "hide and seek act 2" or v19 == "mystic cave" or v19 == "hide and seek act 2 1.0" then -- [SERIE 1.0]
            v0.setColorCorrection(0.3, 0.5, -0.9, Color3.fromRGB(200, 200, 200))
            v0.setAtmosphere(0.6, Color3.fromRGB(100, 100, 100), Color3.fromRGB(70, 70, 70), 0, 0)
            v0.setLighting(Color3.fromRGB(210, 210, 210), 0, 1, 1, Color3.fromRGB(70, 70, 70), 0)
            v0.setEnviromentEffect(nil)
            v0.setBlur(8)
            return
        elseif v19 == "..." or v19 == "x's castle" then -- [X CASTLE] misma ambientacion oscura que "..."
            v0.setColorCorrection(0.5, 1, -0.5, Color3.fromRGB(250, 223, 255))
            v0.setAtmosphere(0.5, Color3.fromRGB(0, 0, 0), Color3.fromRGB(0, 0, 0), 0, 0)
            v0.setLighting(Color3.fromRGB(150, 150, 150), 0, 1, 1, Color3.fromRGB(0, 0, 0), 0)
            v0.setBlur(8)
            return
        elseif v19 == "YCR" then -- [MAPA OM] Valores EXACTOS de su Configuration "Lighting" original
            v0.setColorCorrection(0.1, 0.4, -0.8, Color3.fromRGB(255, 198, 198))
            v0.setAtmosphere(0.446, Color3.fromRGB(144, 8, 96), Color3.fromRGB(58, 23, 42), 0.18, 5.89)
            v0.setLighting(Color3.fromRGB(70, 70, 70), 2, 1, 1, Color3.fromRGB(70, 70, 70), 0)
            v0.setEnviromentEffect(nil)
            v0.setBlur(0)
            return
        elseif v19 == "Green HillV0.1" then -- [MAPA OM] Valores EXACTOS de su NormalLighting original: despejado, dia, SIN niebla
            v0.setColorCorrection(0.28, 0.7, -0.8, Color3.fromRGB(255, 255, 255))
            v0.setAtmosphere(0.446, Color3.fromRGB(131, 131, 131), Color3.fromRGB(54, 54, 54), 0, 0.01)
            v0.setLighting(Color3.fromRGB(70, 70, 70), 2, 1, 1, Color3.fromRGB(70, 70, 70), 12)
            v0.setEnviromentEffect(nil)
            v0.setBlur(4)
            return
        elseif v19 == "kind and fair" or v19 == "kind and fair 1.0" then -- [SERIE 1.0]
            v0.setColorCorrection(0.2, 0.4, 0.2, Color3.fromRGB(222, 215, 255))
            v0.setAtmosphere(0.45, Color3.fromRGB(255, 255, 255), Color3.fromRGB(0, 0, 0), 0.6, 2.5)
            v0.setLighting(Color3.fromRGB(70, 70, 70), 1, 1, 1, Color3.fromRGB(70, 70, 70), 12)
            v0.setEnviromentEffect(nil)
            v0.setBlur(5)
            return
        elseif v19 == "base" then
            v0.setColorCorrection(0.1, 0.2, -0.3, Color3.fromRGB(255, 251, 212))
            v0.setAtmosphere(0.6, Color3.fromRGB(255, 0, 0), Color3.fromRGB(50, 80, 0), 0, 10)
            v0.setLighting(Color3.fromRGB(255, 255, 255), 0, 1, 1, Color3.fromRGB(70, 70, 70), 12)
            v0.setEnviromentEffect(nil)
            v0.setBlur(5)
            return
        elseif v19 == "not perfect" or v19 == "not perfect OM" then
            v0.setColorCorrection(0, 0.2, 0, Color3.fromRGB(255, 213, 255))
            v0.setAtmosphere(0.6, Color3.fromRGB(130, 130, 130), Color3.fromRGB(170, 0, 127), 0, 2)
            v0.setLighting(Color3.fromRGB(255, 255, 255), 0, 1, 1, Color3.fromRGB(150, 150, 150), 12)
            v0.setEnviromentEffect(nil)
            v0.setBlur(7)
            return
        elseif v19 == "act 9" then
            v0.setColorCorrection(0.1, 0.2, -0.5, Color3.fromRGB(255, 117, 117))
            v0.setAtmosphere(0.5, Color3.fromRGB(150, 0, 0), Color3.fromRGB(150, 0, 0), 0, 5)
            v0.setLighting(Color3.fromRGB(70, 70, 70), 2, 1, 1, Color3.fromRGB(70, 70, 70), 12)
            v0.setEnviromentEffect(nil)
            v0.setBlur(7)
            return
        elseif v19 == "test zone" then
                        v0.setColorCorrection(0.1, 0, -0.8, Color3.fromRGB(200, 200, 200))
            v0.setAtmosphere(0.5, Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255))
                        v0.setLighting(Color3.fromRGB(70, 70, 70), 1, 1, 1, Color3.fromRGB(70, 70, 70), 12)
            v0.setEnviromentEffect(nil)
            v0.setBlur(7)
            return
                end
    end
    v0.callReactorTemplate = function(v20, v21) --[[ Line: 284 ]] --[[ Name: callReactorTemplate ]]
        -- upvalues: v0 (ref)
        if v21 ~= true then
            v0.changeCurrentAudio(v20)
        end
        if v20 == "lab" then
            v0.setAtmosphere(0.7, Color3.fromRGB(255, 50, 50), Color3.fromRGB(50, 0, 0), 0, 10)
            v0.setColorCorrection(0.1, 0.2, 0, Color3.fromRGB(255, 60, 60))
            return
        elseif v20 == "stage collapse" then
            v0.setAtmosphere(0.6, Color3.fromRGB(88, 0, 0), Color3.fromRGB(0, 0, 0), 0, 5)
            v0.setColorCorrection(0, 0.2, -0.5, Color3.fromRGB(255, 203, 199))
            return
        else
            if v20 == "not perfect stage 2" then
                v0.setAtmosphere(0.6, Color3.fromRGB(80, 80, 80), Color3.fromRGB(0, 0, 0), 2, 2)
                v0.setColorCorrection(0, 0.2, -0.8, Color3.fromRGB(255, 100, 100))
                v0.setLighting(Color3.fromRGB(255, 255, 255), 0, 1, 1, Color3.fromRGB(150, 150, 150), 0)
            end
            return
        end
    end
    v0.resetSoundFilters = function() --[[ Line: 318 ]] --[[ Name: resetSoundFilters ]]
        -- upvalues: v11 (copy)
        for _, v23 in pairs(v11:GetDescendants()) do
            if v23.ClassName == "EqualizerSoundEffect" then
                v23.Enabled = false
            end
        end
    end
    v0.setSoundAmbient = function(v24, v25, v26) --[[ Line: 333 ]] --[[ Name: setSoundAmbient ]]
        -- upvalues: v11 (copy)
        v11.DistanceFactor = v24
        v11.DopplerScale = v25
        v11.AmbientReverb = v26
    end
        v0.changeCurrentAudio = function(v27, v28)
                local stats = game:GetService("Players").LocalPlayer and game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("stats")

                -- Variable para detectar si es una canción de Game Over
                local isEnding = v27 and string.find(v27, "ending") ~= nil

                if ReplicatedStorage:GetAttribute("LMSActive") == true and not isEnding then
                        v3:Stop()
                        return
                end

                local isChased = false
                if stats then
                        isChased = stats:GetAttribute("isBeingChased")
                end

                -- Si no lo persiguen, si está forzado (v28), O SI ES UN ENDING
                if isChased == false or v28 == true or isEnding then
                        local v29 = v15.requestAsset("soundtracks", v27)
                        if v29 ~= nil then
                                local l_SoundId_0 = v3.SoundId
                                v3.SoundId = "rbxassetid://" .. v29[1]
                                v3.Volume = v29[2]
                                v3.PlaybackSpeed = v29[3]
                                -- [FIX MUSICA ADELANTADA] Siempre Stop + Play para reiniciar TimePosition a 0.
                                -- Antes, si el SoundId era el mismo (lobby -> ronda con mismo ID), se llamaba
                                -- a Resume() y la cancion continuaba desde donde se quedó. Esto provocaba
                                -- que la 1ra ronda del servidor arrancara con la musica adelantada.
                                v3:Stop()
                                v3:Play()
                                return
                        end
                end
        end
    v0.clearSkybox = function() --[[ Line: 384 ]] --[[ Name: clearSkybox ]]
        -- upvalues: v4 (copy)
        for _, v32 in pairs(v4:GetChildren()) do
            if v32.ClassName == "Sky" then
                v32:Destroy()
            end
        end
    end
    v0.setSkybox = function(v33) --[[ Line: 399 ]] --[[ Name: setSkybox ]]
        -- upvalues: v0 (ref), v7 (copy), v4 (copy)
        v0.clearSkybox()
        -- [X CASTLE + SERIE 1.0] El cielo se busca por nombre; mientras un
        -- mapa no tenga cielo propio en ReplicatedStorage > skyboxes, usa el
        -- de su mapa base (misma ambientacion). Si creas un cielo con el
        -- nombre exacto del mapa, se usara solo ese.
        local l_skybox_0 = v7:FindFirstChild(v33)
        if not l_skybox_0 then
            local fallbacks = {
                ["x's castle"] = "...",
                ["kind and fair 1.0"] = "kind and fair",
                ["hill 1.0"] = "hill",
                ["you can't run 1.0"] = "you can't run",
                ["hide and seek 1.0"] = "hide and seek",
                ["hide and seek act 2 1.0"] = "hide and seek act 2",
                ["YCR"] = "you can't run",
                ["Green HillV0.1"] = "GREEN HILL"
            }
            local fallback = fallbacks[v33]
            if fallback then
                l_skybox_0 = v7:FindFirstChild(fallback)
            end
        end
        if l_skybox_0 then
                l_skybox_0:Clone().Parent = v4
        end
    end
    v0.setColorCorrection = function(v34, v35, v36, v37) --[[ Line: 412 ]] --[[ Name: setColorCorrection ]]
        -- upvalues: v6 (copy)
        v6.Brightness = v34
        v6.Contrast = v35
        v6.Saturation = v36
        v6.TintColor = v37
    end
    v0.setAtmosphere = function(v38, v39, v40, v41, v42) --[[ Line: 424 ]] --[[ Name: setAtmosphere ]]
        -- upvalues: v5 (copy)
        v5.Density = v38
        v5.Color = v39
        v5.Decay = v40
        v5.Glare = v41
        v5.Haze = v42
    end
    v0.setLighting = function(v43, v44, v45, v46, v47, v48) --[[ Line: 438 ]] --[[ Name: setLighting ]]
        -- upvalues: v4 (copy)
        v4.Ambient = v43
        v4.Brightness = v44
        v4.OutdoorAmbient = v47
        v4.EnvironmentDiffuseScale = v45
        v4.EnvironmentSpecularScale = v46
        v4.ClockTime = v48

        local h, s, v = v47:ToHSV() 
        if v < 0.4 and v45 >= 1 then
             v4.OutdoorAmbient = Color3.fromHSV(h, s, math.clamp(v + 0.15, 0, 1))
        end
        
        if v44 <= 0.1 then
            v4.Brightness = 0.8
        end
    end
    v0.setBlur = function(v49) --[[ Line: 454 ]] --[[ Name: setBlur ]]
        -- upvalues: v10 (copy)
        v10.Size = v49
    end
    v0.stopAllSfx = function() --[[ Line: 460 ]] --[[ Name: stopAllSfx ]]
        -- upvalues: v8 (copy)
        for _, v51 in pairs(v8:GetChildren()) do
            v51:Stop()
        end
    end
    v0.stopAllEnviromentSfx = function() --[[ Line: 469 ]] --[[ Name: stopAllEnviromentSfx ]]
        -- upvalues: v9 (copy)
        for _, v53 in pairs(v9:GetChildren()) do
            v53:Stop()
        end
    end
    v0.checkCamera = function(v54) --[[ Line: 478 ]] --[[ Name: checkCamera ]]
        -- upvalues: v0 (ref)
        if v54.Name == "rain" or v54.Name == "hardRain" then
            v0.connectCameraEffect(v54, 17)
            return
        elseif v54.Name == "snow" then
            v0.connectCameraEffect(v54, 25)
            return
        else
            if v54.Name == "ashes" then
                v0.connectCameraEffect(v54, 4)
            end
            return
        end
    end
    v0.setEnviromentEffect = function(v55) --[[ Line: 498 ]] --[[ Name: setEnviromentEffect ]]
        -- upvalues: v2 (copy), v14 (copy), v0 (ref)
        v2:ClearAllChildren()
        if v55 ~= nil and v14:FindFirstChild(v55) then
            local v56 = v14[v55]:Clone()
            v56.Parent = v2
            v0.checkCamera(v56)
        end
    end
    v0.connectCameraEffect = function(v57, v58) --[[ Line: 517 ]] --[[ Name: connectCameraEffect ]]
        -- upvalues: v13 (copy), v2 (copy)
        local v59 = nil
        local v60 = nil
        v59 = v13.Stepped:Connect(function() --[[ Line: 525 ]]
            -- upvalues: v57 (copy), v2 (ref), v58 (copy)
            v57.Position = v2.CFrame.Position + Vector3.new(0, v58, 0)
        end)
        v60 = v57.Destroying:Connect(function() --[[ Line: 531 ]]
            -- upvalues: v60 (ref), v59 (ref)
            v60:Disconnect()
            v60 = nil
            v59:Disconnect()
            v59 = nil
        end)
    end
end
return v0