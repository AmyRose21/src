-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
-- [FIX] Variable externa
local updateConnection = nil

v0.setDirectionalIndicators = function(v0_playerPos, v1, v2, v3, v4) 
    local v5 = false
    local v6 = nil
    local v7 = nil
    
    -- [FIX] Limpieza si se vuelve a llamar la función
    if updateConnection then
        updateConnection:Disconnect()
        updateConnection = nil
    end

    v6 = v1.ChildAdded:Connect(function(_) 
        if v5 == false then
            v5 = true
            if updateConnection == nil then
                updateConnection = v3.Stepped:Connect(function() 
                    -- Si la GUI desaparece o el jugador muere, paramos esto
                    if not v2 or not v2.list or not v2.Parent then
                         if updateConnection then updateConnection:Disconnect() updateConnection = nil end
                         return
                    end

                    for _, v11 in pairs(v2.list:GetChildren()) do
                        local v12 = workspace:FindFirstChild(v11.Name) or v4:GetTagged(v11.Name)[1]
                        if v12 ~= nil then
                            local l_PrimaryPart_0 = v12.PrimaryPart
                            local l_radar_0 = v11:FindFirstChild("radar")
                            if l_radar_0 ~= nil and l_PrimaryPart_0 ~= nil then
                                local l_arrow_0 = l_radar_0.arrow
                                local l_Position_0 = v0_playerPos.CFrame.Position
                                local l_Unit_0 = (CFrame.new(l_Position_0, l_Position_0 + v0_playerPos.CFrame.LookVector * Vector3.new(1, 0, 1, 0)):PointToObjectSpace(l_PrimaryPart_0.Position) * Vector3.new(1, 0, 1, 0)).Unit
                                local v18 = math.atan2(l_Unit_0.Z, l_Unit_0.X)
                                l_radar_0.Position = UDim2.new(0.435, l_Unit_0.X * 150, 0.41, l_Unit_0.Z * 150)
                                l_arrow_0.Position = UDim2.new(0.333, l_Unit_0.X * 25, 0.213, l_Unit_0.Z * 25)
                                l_arrow_0.Rotation = math.deg(v18)
                                local _, v20 = v0_playerPos:WorldToScreenPoint(l_PrimaryPart_0.Position)
                                if v20 then
                                    v11.Visible = false
                                else
                                    v11.Visible = true
                                end
                            end
                        end
                    end
                end)
            end
        end
    end)

    v7 = v1.ChildRemoved:Connect(function() 
        if #v1:GetChildren() <= 0 and v5 == true then
            v5 = false
            if updateConnection ~= nil then
                updateConnection:Disconnect()
                updateConnection = nil
            end
        end
    end)
end
return v0