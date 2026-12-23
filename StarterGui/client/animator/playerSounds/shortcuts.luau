-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setShortcuts = function(v1, v2, v3, v4, _, v6, v7, _, v9, v10) --[[ Line: 3 ]] --[[ Name: setShortcuts ]]
    -- upvalues: v0 (copy)
    v0.requestTable = function(v11) --[[ Line: 6 ]] --[[ Name: requestTable ]]
        return ({
            footstepSounds = {
                {
                    {
                        "Grass", 
                        "LeafyGrass"
                    }, 
                    {
                        "rbxassetid://131293837026312", 
                        0.2
                    }, 
                    {
                        "rbxassetid://8871078725", 
                        3
                    }
                }, 
                {
                    {
                        "Ground"
                    }, 
                    {
                        "rbxassetid://549000724", 
                        8
                    }, 
                    {
                        "rbxassetid://8871078725", 
                        3
                    }
                }, 
                {
                    {
                        "Sand", 
                        "Snow"
                    }, 
                    {
                        "rbxassetid://98556994809595", 
                        1.5
                    }, 
                    {
                        "rbxassetid://8871078725", 
                        2
                    }
                }, 
                {
                    {
                        "Plastic", 
                        "SmoothPlastic"
                    }, 
                    {
                        "rbxassetid://772157562", 
                        0.2
                    }, 
                    {
                        "rbxassetid://7483914685", 
                        1.5
                    }
                }, 
                {
                    {
                        "Cobblestone", 
                        "Slate", 
                        "Pavement", 
                        "Basalt", 
                        "Brick"
                    }, 
                    {
                        "rbxassetid://5761648082", 
                        0.3
                    }, 
                    {
                        "rbxassetid://6214472296", 
                        3
                    }
                }, 
                {
                    {
                        "Marble", 
                        "Concrete"
                    }, 
                    {
                        "rbxassetid://7483861341", 
                        0.3
                    }, 
                    {
                        "rbxassetid://6214472296", 
                        3
                    }
                }, 
                {
                    {
                        "Metal"
                    }, 
                    {
                        "rbxassetid://379482691", 
                        0.7
                    }, 
                    {
                        "rbxassetid://6465820937", 
                        1
                    }
                }, 
                {
                    {
                        "CorrodedMetal"
                    }, 
                    {
                        "rbxassetid://85406315701143", 
                        0.3
                    }, 
                    {
                        "rbxassetid://6465820937", 
                        1
                    }
                }, 
                {
                    {
                        "DiamondPlate"
                    }, 
                    {
                        "rbxassetid://348649563", 
                        0.6
                    }, 
                    {
                        "rbxassetid://7483914750", 
                        3
                    }
                }, 
                {
                    {
                        "WoodPlanks"
                    }, 
                    {
                        "rbxassetid://2812419402", 
                        2
                    }, 
                    {
                        "rbxassetid://7483914685", 
                        3
                    }
                }, 
                {
                    {
                        "Wood"
                    }, 
                    {
                        "rbxassetid://1612936942", 
                        0.3
                    }, 
                    {
                        "rbxassetid://7483914685", 
                        3
                    }
                }, 
                {
                    {
                        "Ice", 
                        "Glass"
                    }, 
                    {
                        "rbxassetid://94536404584760", 
                        1
                    }, 
                    {
                        "rbxassetid://9117950896", 
                        4
                    }
                }
            }, 
            jumpSounds = {
                type1 = {
                    "rbxassetid://151681170", 
                    1.2
                }, 
                type2 = {
                    "rbxassetid://1295417556", 
                    0.7
                }, 
                type3 = {
                    "rbxassetid://4849582573", 
                    1.4
                }
            }
        })[v11]
    end
    v0.createSound = function(v12, v13, v14, v15, v16, v17) --[[ Line: 56 ]] --[[ Name: createSound ]]
        -- upvalues: v9 (copy), v3 (copy)
        if v17:FindFirstChild(v12) == nil then
            local l_Sound_0 = Instance.new("Sound")
            local l_PitchShiftSoundEffect_0 = Instance.new("PitchShiftSoundEffect")
            l_Sound_0.Name = v12
            l_Sound_0.Volume = v13
            l_Sound_0.PlaybackSpeed = v15
            l_Sound_0.SoundId = v16
            l_Sound_0.SoundGroup = v9.soundEffects
            l_Sound_0.Parent = v17
            l_PitchShiftSoundEffect_0.Name = "pitch"
            l_PitchShiftSoundEffect_0.Octave = v14 or 1
            l_PitchShiftSoundEffect_0.Parent = l_Sound_0
            if v17 ~= v3 then
                l_Sound_0.RollOffMinDistance = 15
            end
            return l_Sound_0
        else
            return
        end
    end
    v0.setTargetSounds = function(v20) --[[ Line: 98 ]] --[[ Name: setTargetSounds ]]
        -- upvalues: v0 (ref), v7 (copy)
        local l_HumanoidRootPart_0 = v20:WaitForChild("HumanoidRootPart")
        if l_HumanoidRootPart_0:FindFirstChild("walk") == nil then
            v0.removeRootSounds(l_HumanoidRootPart_0)
            v0.createSound("walk", 0.4, 1, 1, "rbxassetid://" .. 7483861341, l_HumanoidRootPart_0)
            v0.createSound("land", 1, 1, 1, "rbxassetid://" .. 6214472296, l_HumanoidRootPart_0)
            v0.createSound("crawl", 3, 1, 1, "rbxassetid://" .. 9113702211, l_HumanoidRootPart_0)
            v0.createSound("jump", 0.4, 1, 1, "rbxassetid://" .. 4732049288, l_HumanoidRootPart_0)
            v0.createSound("softSound", 1, 1, 1, "rbxassetid://" .. 9113486175, l_HumanoidRootPart_0)
            v0.createSound("hardSound", 0.8, 1, 1, "rbxassetid://" .. 9113493156, l_HumanoidRootPart_0)
            v0.createSound("climb", 1, 1, 1, "rbxassetid://" .. 6214569720, l_HumanoidRootPart_0)
            
            if v7:HasTag(v20, "metalsonic") then
                v0.createSound("cling", 0.15, 1, 1, "rbxassetid://" .. 8086631549, l_HumanoidRootPart_0)
                return
            elseif v7:HasTag(v20, "kolossos") then
                v0.createSound("heavy", 0.25, 1, 1, "rbxassetid://" .. 76634052345508, l_HumanoidRootPart_0)
            end
        end
    end
    v0.updateFootstepSounds = function(v22, v23, v24, _, v26) --[[ Line: 140 ]] --[[ Name: updateFootstepSounds ]]
        -- upvalues: v0 (ref)
        if v22 ~= nil and v23 ~= nil then
            local v27 = v0.requestTable("footstepSounds")
            for _, v29 in pairs(v27) do
                for _, v31 in pairs(v29[1]) do
                    if tostring(v24) == "Enum.Material." .. v31 and v23.SoundId ~= v29[3][2] then
                        if v26 == false then
                            v22.SoundId = v29[2][1]
                            v22.Volume = v29[2][2]
                        end
                        v23.SoundId = v29[3][1]
                        v23.Volume = v29[3][2]
                    end
                end
            end
        end
    end
    v0.removeRootSounds = function(v32) --[[ Line: 180 ]] --[[ Name: removeRootSounds ]]
        for _, v34 in pairs(v32:GetChildren()) do
            if v34.ClassName == "Sound" then
                v34:Destroy()
            end
        end
    end
    v0.getRotationBetween = function(v35, v36) --[[ Line: 195 ]] --[[ Name: getRotationBetween ]]
        local _ = v35:Dot(v36)
        local v38 = v35:Cross(v36)
        return CFrame.Angles(v38.X, v38.Y, v38.Z)
    end
    v0.setCharacterUniqueSounds = function(v39, v40, v41) --[[ Line: 205 ]] --[[ Name: setCharacterUniqueSounds ]]
        -- upvalues: v7 (copy)
        local v42 = nil
        local function _(v43) --[[ Line: 211 ]]
            -- upvalues: v40 (copy), v41 (copy)
            local v44 = v43:WaitForChild("HumanoidRootPart"):WaitForChild(v40)
            v44.SoundId = "rbxassetid://" .. v41[1]
            v44.Volume = v41[2]
            v44.PlaybackSpeed = v41[3]
        end
        for _, v47 in pairs(v7:GetTagged(v39)) do
            local v48 = v47:WaitForChild("HumanoidRootPart"):WaitForChild(v40)
            v48.SoundId = "rbxassetid://" .. v41[1]
            v48.Volume = v41[2]
            v48.PlaybackSpeed = v41[3]
        end
        v42 = v7:GetInstanceAddedSignal(v39):Connect(function(v49) --[[ Line: 234 ]]
            -- upvalues: v40 (copy), v41 (copy)
            local v50 = v49:WaitForChild("HumanoidRootPart"):WaitForChild(v40)
            v50.SoundId = "rbxassetid://" .. v41[1]
            v50.Volume = v41[2]
            v50.PlaybackSpeed = v41[3]
        end)
    end
    v0.linkAnimationFootsteps = function(v51, v52, v53, v54) --[[ Line: 242 ]] --[[ Name: linkAnimationFootsteps ]]
        -- upvalues: v1 (copy), v3 (copy), v10 (copy), v2 (copy)
        local l_pitch_0 = v52:WaitForChild("pitch")
        local v56 = nil
        v56 = v51:GetMarkerReachedSignal("footstep"):Connect(function() --[[ Line: 251 ]]
            -- upvalues: v1 (ref), v52 (copy), v3 (ref), l_pitch_0 (copy), v53 (copy), v54 (copy), v10 (ref), v2 (ref)
            if v1:GetAttribute("muteFootstepSounds") ~= true then
                if v52.Name == "walk" and v3:FindFirstChild("heavy") then
                    l_pitch_0.Octave = math.random(60, 80) / 100
                    v52.Volume = 0.8
                end
                v52.PlaybackSpeed = math.random(v53, v54) / 100
                v52:Play()
                v10:FireServer("footstep", v2.FloorMaterial)
            end
            if v3:FindFirstChild("cling") or v3:FindFirstChild("heavy") then
                local v57 = v3:FindFirstChild("cling") or v3:FindFirstChild("heavy")
                if v1:GetAttribute("muteFootstepSounds") ~= true then
                    v57:Play()
                    v57.PlaybackSpeed = math.random(v53, v54) / 100
                end
            end
        end)
    end
    v0.createFootstep = function(v58, v59, v60, v61) --[[ Line: 293 ]] --[[ Name: createFootstep ]]
        -- upvalues: v4 (copy), v0 (ref), v6 (copy), v3 (copy)
        local v62 = v4:WaitForChild("footsteps")[v58]:Clone()
        local v63 = v0.getRotationBetween(v62.CFrame.UpVector, v59.Normal)
        local l_Color_0 = v59.Instance.Color
        v62.footstep.Color3 = v60 or Color3.new(l_Color_0.R * 0.7, l_Color_0.G * 0.7, l_Color_0.B * 0.7)
        v62.footstep.Transparency = v61 or 0
        v62.Parent = v6
        v62.CFrame = v62.CFrame * v63
        v62.CFrame = CFrame.new(v59.Position) * CFrame.Angles(0, math.rad(v3.Orientation.Y + 180), 0)
        v62.Position = v62.Position + Vector3.new(0, 0.05000000074505806, 0, 0)
    end
end
return v0