-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

local Parent = script.Parent
local Humanoid = Parent:WaitForChild("Humanoid")
local v1 = "Standing"

Parent:WaitForChild("HumanoidRootPart", 1e999):WaitForChild("Running").Volume = 0
Parent:WaitForChild("HumanoidRootPart", 1e999):WaitForChild("Died").Volume = 0

local ok, result = pcall(function() -- line: 12
    return UserSettings():IsUserFeatureEnabled("UserAnimateScaleRun")
end)
local v2 = ok and result

local function getRigScale() -- line: 15
    -- upvalues: Parent (copy), v2 (copy)
    if v2 then
        return Parent:GetScale()
    end

    return 1
end

local v3 = ""
local anim, track, v4
local n1 = 1
local t1 = {}
local t2 = {
    idle = {
        {
            id = "http://www.roblox.com/asset/?id=180435571",
            weight = 9
        },
        {
            id = "http://www.roblox.com/asset/?id=180435792",
            weight = 1
        }
    },
    walk = {
        {
            id = "http://www.roblox.com/asset/?id=180426354",
            weight = 10
        }
    },
    run = {
        {
            id = "run.xml",
            weight = 10
        }
    },
    jump = {
        {
            id = "http://www.roblox.com/asset/?id=125750702",
            weight = 10
        }
    },
    fall = {
        {
            id = "http://www.roblox.com/asset/?id=180436148",
            weight = 10
        }
    },
    climb = {
        {
            id = "http://www.roblox.com/asset/?id=180436334",
            weight = 10
        }
    },
    sit = {
        {
            id = "http://www.roblox.com/asset/?id=178130996",
            weight = 10
        }
    },
    toolnone = {
        {
            id = "http://www.roblox.com/asset/?id=182393478",
            weight = 10
        }
    },
    toolslash = {
        {
            id = "http://www.roblox.com/asset/?id=129967390",
            weight = 10
        }
    },
    toollunge = {
        {
            id = "http://www.roblox.com/asset/?id=129967478",
            weight = 10
        }
    },
    wave = {
        {
            id = "http://www.roblox.com/asset/?id=128777973",
            weight = 10
        }
    },
    point = {
        {
            id = "http://www.roblox.com/asset/?id=128853357",
            weight = 10
        }
    },
    dance1 = {
        {
            id = "http://www.roblox.com/asset/?id=182435998",
            weight = 10
        },
        {
            id = "http://www.roblox.com/asset/?id=182491037",
            weight = 10
        },
        {
            id = "http://www.roblox.com/asset/?id=182491065",
            weight = 10
        }
    },
    dance2 = {
        {
            id = "http://www.roblox.com/asset/?id=182436842",
            weight = 10
        },
        {
            id = "http://www.roblox.com/asset/?id=182491248",
            weight = 10
        },
        {
            id = "http://www.roblox.com/asset/?id=182491277",
            weight = 10
        }
    },
    dance3 = {
        {
            id = "http://www.roblox.com/asset/?id=182436935",
            weight = 10
        },
        {
            id = "http://www.roblox.com/asset/?id=182491368",
            weight = 10
        },
        {
            id = "http://www.roblox.com/asset/?id=182491423",
            weight = 10
        }
    },
    laugh = {
        {
            id = "http://www.roblox.com/asset/?id=129423131",
            weight = 10
        }
    },
    cheer = {
        {
            id = "http://www.roblox.com/asset/?id=129423030",
            weight = 10
        }
    },
    downed = {
        {
            id = "http://www.roblox.com/asset/?id=140045885855455",
            weight = 10
        }
    },
    crawl = {
        {
            id = "http://www.roblox.com/asset/?id=71615767369070",
            weight = 10
        }
    }
}
local t3 = {
    "dance1",
    "dance2",
    "dance3"
}
local t4 = {
    wave = false,
    point = false,
    dance1 = true,
    dance2 = true,
    dance3 = true,
    laugh = false,
    cheer = false
}

function configureAnimationSet(p1, p2) -- line: 101
    -- upvalues: t1 (copy)
    if t1[p1] ~= nil then
        for _, v5 in pairs(t1[p1].connections) do
            v5:disconnect()
        end
    end

    t1[p1] = {}
    t1[p1].count = 0
    t1[p1].totalWeight = 0
    t1[p1].connections = {}

    local v6 = script:FindFirstChild(p1)

    if v6 ~= nil then
        table.insert(t1[p1].connections, v6.ChildAdded:connect(function(_) -- line: 116
            -- upvalues: p1 (copy), p2 (copy)
            configureAnimationSet(p1, p2)
        end))
        table.insert(t1[p1].connections, v6.ChildRemoved:connect(function(_) -- line: 117
            -- upvalues: p1 (copy), p2 (copy)
            configureAnimationSet(p1, p2)
        end))

        local n2 = 1

        for _, child in pairs(v6:GetChildren()) do
            if child:IsA("Animation") then
                table.insert(t1[p1].connections, child.Changed:connect(function(_) -- line: 121
                    -- upvalues: p1 (copy), p2 (copy)
                    configureAnimationSet(p1, p2)
                end))
                t1[p1][n2] = {}
                t1[p1][n2].anim = child

                local Weight = child:FindFirstChild("Weight")

                if Weight ~= nil then
                    t1[p1][n2].weight = Weight.Value
                else
                    t1[p1][n2].weight = 1
                end

                t1[p1].count = t1[p1].count + 1
                t1[p1].totalWeight = t1[p1].totalWeight + t1[p1][n2].weight
                n2 += 1
            end
        end
    end

    if t1[p1].count <= 0 then
        for v10, v11 in pairs(p2) do
            t1[p1][v10] = {}
            t1[p1][v10].anim = Instance.new("Animation")
            t1[p1][v10].anim.Name = p1
            t1[p1][v10].anim.AnimationId = v11.id
            t1[p1][v10].weight = v11.weight
            t1[p1].count = t1[p1].count + 1
            t1[p1].totalWeight = t1[p1].totalWeight + v11.weight
        end
    end
end

function scriptChildModified(p6) -- line: 154
    -- upvalues: t2 (copy)
    local v12 = t2[p6.Name]

    if v12 ~= nil then
        configureAnimationSet(p6.Name, v12)
    end
end

script.ChildAdded:connect(scriptChildModified)
script.ChildRemoved:connect(scriptChildModified)

local Animator = if Humanoid then Humanoid:FindFirstChildOfClass("Animator") else nil

if Animator then
    local PlayingAnimationTracks = Animator:GetPlayingAnimationTracks()

    for _, v13 in ipairs(PlayingAnimationTracks) do
        v13:Stop(0)
        v13:Destroy()
    end
end

for v14, v15 in pairs(t2) do
    configureAnimationSet(v14, v15)
end

local v16 = "None"
local n3 = 0
local n4 = 0

function stopAllAnimations() -- line: 195
    -- upvalues: v3 (ref), anim (ref), track (ref), v4 (ref), t4 (copy)
    local v17 = v3

    if t4[v17] ~= nil and t4[v17] == false then
        v17 = "idle"
    end

    v3 = ""
    anim = nil

    if v4 ~= nil then
        v4:disconnect()
    end

    if track ~= nil then
        track:Stop()
        track:Destroy()
        track = nil
    end

    return v17
end

function setAnimationSpeed(p7) -- line: 217
    -- upvalues: track (ref), n1 (ref)
    if p7 == n1 then
        return
    end

    n1 = p7
    track:AdjustSpeed(n1)
end

function keyFrameReachedFunc(p8) -- line: 224
    -- upvalues: Humanoid (copy), v3 (ref), n1 (ref), t4 (copy)
    if p8 ~= "End" then
        return
    end

    local v19 = v3

    if t4[v19] ~= nil and t4[v19] == false then
        v19 = "idle"
    end

    local v20 = n1

    playAnimation(v19, 0, Humanoid)
    setAnimationSpeed(v20)
end

function playAnimation(p9, p10, p11) -- line: 240
    -- upvalues: v3 (ref), anim (ref), track (ref), v4 (ref), n1 (ref), t1 (copy)
    local v21 = math.random(1, t1[p9].totalWeight)
    local n5 = 1

    while t1[p9][n5].weight < v21 do
        v21 -= t1[p9][n5].weight
        n5 += 1
    end

    local anim2 = t1[p9][n5].anim

    if anim2 == anim then
        return
    end

    if track ~= nil then
        track:Stop(p10)
        track:Destroy()
    end

    n1 = 1
    track = p11:LoadAnimation(anim2)
    track.Priority = Enum.AnimationPriority.Core
    track:Play(p10)
    v3 = p9
    anim = anim2
    track.KeyframeReached:Connect(function(_) -- line: 271
        -- upvalues: p11 (copy)
        local Children = p11.Parent.HumanoidRootPart.FeetAttach:GetChildren()

        Children[math.random(1, #Children)]:Play()
    end)

    if v4 ~= nil then
        v4:disconnect()
    end

    v4 = track.KeyframeReached:connect(keyFrameReachedFunc)
end

local v22 = ""
local track2, anim2, v23

function toolKeyFrameReachedFunc(p13) -- line: 296
    -- upvalues: Humanoid (copy), v22 (ref)
    if p13 == "End" then
        playToolAnimation(v22, 0, Humanoid)
    end
end

function playToolAnimation(p14, p15, p16, p17) -- line: 304
    -- upvalues: t1 (copy), v22 (ref), track2 (ref), anim2 (ref), v23 (ref)
    local v24 = math.random(1, t1[p14].totalWeight)
    local n6 = 1

    while t1[p14][n6].weight < v24 do
        v24 -= t1[p14][n6].weight
        n6 += 1
    end

    local anim = t1[p14][n6].anim

    if anim2 == anim then
        return
    end

    local v25

    if track2 ~= nil then
        track2:Stop()
        v25 = 0
        track2:Destroy()
    else
        v25 = p15
    end

    track2 = p16:LoadAnimation(anim)

    if p17 then
        track2.Priority = p17
    end

    track2:Play(v25)
    v22 = p14
    anim2 = anim
    v23 = track2.KeyframeReached:connect(toolKeyFrameReachedFunc)
end

function stopToolAnimations() -- line: 339
    -- upvalues: v22 (ref), track2 (ref), anim2 (ref), v23 (ref)
    local v26 = v22

    if v23 ~= nil then
        v23:disconnect()
    end

    v22 = ""
    anim2 = nil

    if track2 ~= nil then
        track2:Stop()
        track2:Destroy()
        track2 = nil
    end

    return v26
end

function onRunning(p18) -- line: 362
    -- upvalues: Parent (copy), Humanoid (copy), v1 (ref), v2 (copy), v3 (ref), anim (ref), t4 (copy)
    local v27 = p18 / (if v2 then Parent:GetScale() else 1)

    if v27 > 0.01 then
        if Humanoid.Health > 0 then
            if Humanoid.Parent:WaitForChild("Stats", 1e999).Sprinting.Value == false then
                playAnimation("walk", 0, Humanoid)
            else
                playAnimation("run", 0, Humanoid)
            end
        else
            playAnimation("crawl", 0, Humanoid)
        end

        if anim and anim.AnimationId == "http://www.roblox.com/asset/?id=180426354" then
            setAnimationSpeed(v27 / 14.5)
        end

        v1 = "Running"
    elseif t4[v3] == nil then
        if Humanoid.Health > 0 then
            playAnimation("idle", 0, Humanoid)
        else
            playAnimation("downed", 0, Humanoid)
        end

        v1 = "Standing"
    end
end

function onDied() -- line: 395
    -- upvalues: v1 (ref)
    v1 = "Dead"
end

function onJumping() -- line: 399
    -- upvalues: Humanoid (copy), v1 (ref), n4 (ref)
    playAnimation("jump", 0, Humanoid)
    n4 = 0.4
    v1 = "Jumping"
end

function onGettingUp() -- line: 415
    -- upvalues: v1 (ref)
    v1 = "GettingUp"
end

function onFreeFall() -- line: 419
    -- upvalues: Humanoid (copy), v1 (ref), n4 (ref)
    if n4 <= 0 then
        playAnimation("fall", 0, Humanoid)
    end

    v1 = "FreeFall"
end

function onFallingDown() -- line: 426
    -- upvalues: v1 (ref)
    v1 = "FallingDown"
end

function onSeated() -- line: 430
    -- upvalues: v1 (ref)
    v1 = "Seated"
end

function onPlatformStanding() -- line: 434
    -- upvalues: v1 (ref)
    v1 = "PlatformStanding"
end

function onSwimming(p19) -- line: 438
    -- upvalues: v1 (ref)
    v1 = if p19 > 0 then "Running" else "Standing"
end

function getTool() -- line: 446
    -- upvalues: Parent (copy)
    for _, child in ipairs(Parent:GetChildren()) do
        if child.className == "Tool" then
            return child
        end
    end

    return nil
end

function getToolAnim(p20) -- line: 453
    for _, child in ipairs(p20:GetChildren()) do
        if child.Name == "toolanim" and child.className == "StringValue" then
            return child
        end
    end

    return nil
end

function animateTool() -- line: 462
    -- upvalues: Humanoid (copy), v16 (ref)
    if v16 == "None" then
        playToolAnimation("toolnone", 0, Humanoid, Enum.AnimationPriority.Idle)
    elseif v16 == "Slash" then
        playToolAnimation("toolslash", 0, Humanoid, Enum.AnimationPriority.Action)
    elseif v16 == "Lunge" then
        playToolAnimation("toollunge", 0, Humanoid, Enum.AnimationPriority.Action)
    end
end

function healthChanged() -- line: 480
    -- upvalues: Humanoid (copy), v1 (ref)
    if Humanoid.Health <= 0 then
        if Humanoid:GetAttribute("Downs") > 0 then
            playAnimation("downed", 0.1, Humanoid)
        end
    elseif v1 == "Standing" then
        playAnimation("idle", 0.1, Humanoid)
    end
end

local n7 = 0

function move(p21) -- line: 494
    -- upvalues: Humanoid (copy), v1 (ref), v16 (ref), n3 (ref), n4 (ref), anim2 (ref), n7 (ref)
    local v28 = p21 - n7

    n7 = p21

    if n4 > 0 then
        n4 -= v28
    end

    if v1 == "FreeFall" and n4 <= 0 then
        playAnimation("fall", 0, Humanoid)

        local v29 = getTool()
        local Handle = if v29 then v29:FindFirstChild("Handle") else nil

        if not v29 or not Handle then
            stopToolAnimations()
            v16 = "None"
            anim2 = nil
            n3 = 0
        else
            local v30 = getToolAnim(v29)

            if v30 then
                v16 = v30.Value
                v30.Parent = nil
                n3 = p21 + 0.3
            end

            if n3 < p21 then
                n3 = 0
                v16 = "None"
            end

            animateTool()
        end
    elseif v1 == "Seated" then
        playAnimation("sit", 0.5, Humanoid)
    else
        if v1 == "Running" then
            if Humanoid.Health > 0 then
                if Humanoid.Parent:WaitForChild("Stats", 1e999).Sprinting.Value == false then
                    playAnimation("walk", 0, Humanoid)
                else
                    playAnimation("run", 0, Humanoid)
                end
            else
                playAnimation("crawl", 0, Humanoid)
            end
        elseif v1 == "Dead" or v1 == "GettingUp" or v1 == "FallingDown" or v1 == "Seated" or v1 == "PlatformStanding" then
            stopAllAnimations()
        end

        local v32 = getTool()

        if v32 and v32:FindFirstChild("Handle") then
            local v33 = getToolAnim(v32)

            if v33 then
                v16 = v33.Value
                v33.Parent = nil
                n3 = p21 + 0.3
            end

            if n3 < p21 then
                n3 = 0
                v16 = "None"
            end

            animateTool()
        else
            stopToolAnimations()
            v16 = "None"
            anim2 = nil
            n3 = 0
        end
    end
end

Humanoid.Died:connect(onDied)
Humanoid.Running:connect(onRunning)
Humanoid.Jumping:connect(onJumping)
Humanoid.Climbing:connect(onClimbing)
Humanoid.GettingUp:connect(onGettingUp)
Humanoid.FreeFalling:connect(onFreeFall)
Humanoid.FallingDown:connect(onFallingDown)
Humanoid.Seated:connect(onSeated)
Humanoid.PlatformStanding:connect(onPlatformStanding)
Humanoid.Swimming:connect(onSwimming)
Humanoid.HealthChanged:connect(healthChanged)
game:GetService("Players").LocalPlayer.Chatted:connect(function(p22) -- line: 571
    -- upvalues: Humanoid (copy), v1 (ref), t3 (copy), t4 (copy)
    local v35 = if p22 == "/e dance" then t3[math.random(1, #t3)]
        elseif string.sub(p22, 1, 3) == "/e " then string.sub(p22, 4)
        elseif string.sub(p22, 1, 7) == "/emote " then string.sub(p22, 8)
        else ""

    if v1 == "Standing" and t4[v35] ~= nil then
        playAnimation(v35, 0, Humanoid)
    end
end)

script:WaitForChild("PlayEmote").OnInvoke = function(p23) -- line: 588
    -- upvalues: Humanoid (copy), v1 (ref), track (ref), t4 (copy)
    if v1 ~= "Standing" then
        return
    end

    if t4[p23] == nil then
        return false
    end

    playAnimation(p23, 0.1, Humanoid)

    return true, track
end

playAnimation("idle", 0.1, Humanoid)
v1 = "Standing"

while Parent.Parent ~= nil do
    local _, v36 = wait(0.1)

    move(v36)
end
