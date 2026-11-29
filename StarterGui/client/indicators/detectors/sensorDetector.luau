-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw
-- sensorDetector.luau

local v0 = {}
-- [FIX] Variables de conexión externa
local sensorLoopConnection = nil
local structureLoopConnection = nil

v0.setSensorDetector = function(v1, v2, v3, v4, v5, v6, v7) 
    local _ = {}
    local v9 = nil
    local v10 = nil
    local v11 = nil
    local v12 = Color3.fromRGB(0, 200, 255)
    local v13 = Color3.fromRGB(0, 135, 255)
    local v14 = Color3.fromRGB(255, 0, 0)
    local v15 = v2.requestTeammateOutlineColor()

    -- [FIX] Función hideTarget corregida (Del fix anterior)
    v0.hideTarget = function(v17, v18, v19)
	-- [OPTIMIZADO] Buscamos en TODOS los descendientes del personaje (incluyendo Torso y Cabeza)
	for _, v23 in pairs(v17:GetDescendants()) do
		if (v23:IsA("Decal") or v23:IsA("Texture")) then
			local lowName = string.lower(v23.Name)
			-- Si contiene la palabra "blood" (sangre) o "wound" (herida), la ocultamos
			if string.find(lowName, "blood") or string.find(lowName, "wound") then
				if v19 >= 0.5 then 
					v23.Transparency = 1 
				else 
					v23.Transparency = 0 
				end
			end
		elseif (v23:IsA("BasePart") or v23:IsA("UnionOperation") or v23:IsA("MeshPart")) then
			-- Filtros de colisión e hitboxes del juego
			if v23.Name ~= "collision" and v23.Name ~= "main" and v23.Name ~= "hitbox"
				and v23.Name ~= "grabPart" and v23.Name ~= "spindash" and v23.Name ~= "spindashHitbox"
				and v23.Name ~= "chargeHitbox" and v23.Parent.Name ~= "spindashChargeFrames"
				and v23.Name ~= "HumanoidRootPart" and v23.Name ~= "CollisionPart" and v23.Parent.Name ~= "RigBuffer" then
				
				if v23.Transparency == v18 or v18 == 2 then
					if v19 >= 0.9 then 
						v23.Transparency = 0.999 
					else 
						v23.Transparency = v19 
					end
				end
			end
		end
	end
end

    local function v27() -- setInvisiblePlayers
        local v16 = nil
        v16 = v3:GetInstanceAddedSignal("invisible"):Connect(function(v24)
            if v24 ~= v5 then
                if v3:HasTag(v24, "invisible") then
                    local l_head_0 = v24:WaitForChild("head"):WaitForChild("head")
                    if l_head_0.Transparency == 2 then
                        v0.hideTarget(v24, 2, 0.999)
                        return
                    else
                        local v26 = nil
                        v26 = l_head_0:GetPropertyChangedSignal("Transparency"):Connect(function() 
                            if l_head_0.Transparency == 2 or l_head_0.Transparency == 0 then
                                v26:Disconnect()
                                v26 = nil
                                if v3:HasTag(v24, "invisible") and l_head_0.Transparency == 2 then
                                    v0.hideTarget(v24, 2, 0.999)
                                end
                            end
                        end)
                        return
                    end
                else
                    v0.hideTarget(v24, 0.999, 0)
                end
            end
        end)
    end

    local function v61(_) -- setSensors
        local v29 = false
        local v30 = nil
        local v31 = nil
        -- v32 era la conexion del loop
        local v33 = nil

        local function v55() -- setSensorLoops
            -- [FIX] Limpieza
            if sensorLoopConnection then sensorLoopConnection:Disconnect() sensorLoopConnection = nil end

            local v34 = nil
            v34 = v3:GetInstanceRemovedSignal("sensor"):Connect(function(_)
                if #v3:GetTagged("sensor") <= 0 then
                    v34:Disconnect()
                    v34 = nil
                    if sensorLoopConnection then sensorLoopConnection:Disconnect() sensorLoopConnection = nil end
                    for _, v37 in pairs(v3:GetTagged("morphed")) do
                        if v37:FindFirstChildOfClass("Highlight") and v37:FindFirstChildOfClass("Highlight").OutlineColor == v12 then
                            v1.removeTag(v37)
                            v1.hideHighlight(v37)
                            v1.removeSpecificDirectionalIndicator(v37)
                        end
                    end
                end
            end)
            
			sensorLoopConnection = v4.Stepped:Connect(function()
				if v29 == false then
					v29 = true
					for _, v39 in pairs(v3:GetTagged("alive")) do
						if v39:HasTag("TimeEraseActive") then continue end -- [AÑADIDO] Ignorar a Amy en Borrado de Tiempo
						if v39 ~= v5 and v39:FindFirstChild("HumanoidRootPart") then
							local v40 = false
                            local l_HumanoidRootPart_0 = v39.HumanoidRootPart
                            for _, v43 in pairs(v3:GetTagged("sensor")) do
                                if (v43.main.Position - l_HumanoidRootPart_0.Position).Magnitude <= 40 and v40 == false and v3:HasTag(v5, "alive") then
                                    v40 = true
                                end
                            end
                            -- Lógica de resaltado (sin cambios)
                            if v40 == true and v39:FindFirstChild("shieldTag") == nil and v39:FindFirstChild("healTag") == nil then
                                local v44 = v1.getHighlightColor(v39)
                                local l_Highlight_0 = v39:FindFirstChildOfClass("Highlight")
                                local v46 = v3:HasTag(v5, "team1") and "team1" or v3:HasTag(v5, "team2") and "team2" or nil
                                local v47 = true
                                if v44 ~= v12 or l_Highlight_0.OutlineTransparency ~= 0 then
                                    if v3:HasTag(v5, "beingHealed") and v3:HasTag(v39, "healing") then
                                        v47 = false
                                    elseif v44 == v15 and l_Highlight_0.OutlineTransparency <= 0 then
                                        v47 = false
                                    elseif v3:HasTag(v5, "speedRadius") and v3:HasTag(v39, "speedRadiusBoost") then
                                        v47 = false
                                    elseif v46 ~= nil and not v3:HasTag(v39, v46) then
                                        v47 = false
                                    end
                                    if v47 == true then
                                        v1.setHighlightColors(v39, v12)
                                        v1.showHighlight(v39, 0)
                                        v1.createDirectionalIndicator(v39, v12)
                                        v1.createTag(v39, v12, nil)
                                        v1.changeTag(v39, v12, nil)
                                    end
                                end
                            elseif v40 == false or v39:FindFirstChild("shieldTag") or v39:FindFirstChild("healTag") then
                                local l_tag_0 = v39:FindFirstChild("tag")
                                if l_tag_0 ~= nil and l_tag_0:FindFirstChild("username").TextColor3 == v12 then
                                    v1.removeTag(v39)
                                    v1.removeSpecificDirectionalIndicator(v39)
                                    local v49 = v1.getHighlightColor(v39)
                                    if v49 == v12 then
                                        v1.hideHighlight(v39)
                                    end
                                end
                            end
                        end
                    end
                    task.wait(0.25)
                    v29 = false
                end
            end)
            
            v33 = v3:GetInstanceRemovedSignal("alive"):Connect(function(v51) 
                local v52 = v1.getDirectionalIndicatorColor(v51)
                local l_Highlight_2 = v51:FindFirstChildOfClass("Highlight")
                if l_Highlight_2 ~= nil and l_Highlight_2.OutlineColor == v12 then
                    v1.removeTag(v51)
                    v1.hideHighlight(v51)
                end
                if v52 == v12 then
                    v1.removeSpecificDirectionalIndicator(v51)
                end
            end)
        end
        v30 = v3:GetInstanceAddedSignal("indicated"):Connect(function(v56)
            if v56 ~= v5 and not v3:HasTag(v5, "exe") then
                v1.setHighlightColors(v56, v14)
                v1.showHighlight(v56, 0)
                v1.createDirectionalIndicator(v56, v14)
                if v0.hideTarget then v0.hideTarget(v56, 1, 0.999) end

                local v57 = nil
                do
                    local l_v57_0 = v57
                    l_v57_0 = v3:GetInstanceRemovedSignal("indicated"):Connect(function(v59)
                        if v59 == v56 then
                            l_v57_0:Disconnect()
                            l_v57_0 = nil
                            if not v3:HasTag(v5, "exe") then
                                v1.hideHighlight(v56)
                            end
                            v1.removeSpecificDirectionalIndicator(v56)
                            if v0.hideTarget then v0.hideTarget(v56, 0.999, 1) end
                        end
                    end)
                end
            end
        end)
        if #v3:GetTagged("sensor") > 0 and sensorLoopConnection == nil then
            v55()
        end
        v31 = v3:GetInstanceAddedSignal("sensor"):Connect(function(_)
            if #v3:GetTagged("sensor") > 0 and sensorLoopConnection == nil then
                v55()
            end
        end)
    end
    v9 = v3:GetInstanceAddedSignal("alive"):Connect(function(v62) 
        if v62 == v5 then
            v9:Disconnect()
            v9 = nil
            v61()
        end
    end)
    v27()
    v10 = v3:GetInstanceAddedSignal("morphed"):Connect(function(v63)
        if v63 == v5 then
            v10:Disconnect()
            v10 = nil
            if not v3:HasTag(v5, "exe") then
                local v64 = nil
                local v65 = nil
                local v66 = nil
                local v67 = false
                do
                    local l_v64_0, l_v65_0, l_v67_0 = v64, v65, v67
                    local function v78() -- setStructureLoop
                        -- [FIX] Limpieza
                        if structureLoopConnection then structureLoopConnection:Disconnect() structureLoopConnection = nil end

                        structureLoopConnection = v4.RenderStepped:Connect(function() 
                            if l_v67_0 == false then
                                l_v67_0 = true
								for _, v72 in pairs(v3:GetTagged("structure")) do
									if v72 and v72.PrimaryPart then
										local v73 = false
										local v74 = true
										if v3:HasTag(v72, "turret") and v3:HasTag(v5, "eggman") then
											v74 = false
										elseif v3:HasTag(v72, "remoteTrap") and (v3:HasTag(v5, "rouge") or v3:HasTag(v5, "fiona")) then
											v74 = false
										end
										if v74 == true then
											for _, v76 in pairs(v3:GetTagged("sensor")) do
												if v73 == false and (v72.PrimaryPart.Position - v76.PrimaryPart.Position).Magnitude <= 40 then
													v73 = true
												end
											end
											local v77 = v72:FindFirstChildOfClass("Highlight") or v72:FindFirstChild("highlight")
											if v77 ~= nil then
												if v73 == true and v77.Enabled ~= true then
													v77.OutlineColor = v13
													v77.FillColor = v13
													v77.Enabled = true
													v1.showHighlight(v72, 0)
												elseif v73 == false and v77.Enabled == true then
													v77.Enabled = false
													v1.hideHighlight(v72)
												end
											end
										end
									end
                                end
                                task.wait(0.25)
                                l_v67_0 = false
                            end
                        end)
                    end
                    if #v3:GetTagged("structure") > 0 and structureLoopConnection == nil then
                        v78()
                    end
                    -- (El resto del código de estructura es igual, solo asegurate de usar structureLoopConnection en lugar de l_v64_0)
                     v11 = v3:GetInstanceAddedSignal("structure"):Connect(function(v79)
                        if structureLoopConnection == nil then
                            v78()
                        end
                        -- ...
                     end)

                     l_v65_0 = v7:GetAttributeChangedSignal("isDead"):Connect(function()
                        if v7:GetAttribute("isDead") == true then
                            if structureLoopConnection then structureLoopConnection:Disconnect() structureLoopConnection = nil end
                            -- ...
                        end
                     end)
                end
            end
        end
    end)
end
return v0