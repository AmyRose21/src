-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

RunService = game:GetService("RunService")
tweenservice = game:GetService("TweenService")
uis = game:GetService("UserInputService")
cam = workspace.CurrentCamera
player = game.Players.LocalPlayer
char = player.Character
fuelfocustime = 1
termifocustime = 100
genfocustime = 1
utilfocustime = 1

local t1 = {}

if workspace.CurrentMap:FindFirstChildOfClass("Model") then
    for _, child in pairs(workspace.CurrentMap:FindFirstChildOfClass("Model"):GetChildren()) do
        if child.Name == "MainFuelGen" or child.Name == "MiniGen" then
            table.insert(t1, child)
        end
    end
end

if #game.Teams.Users:GetPlayers() <= 1 then
    termifocustime = 87
end

if player.PlayerGui.LobbyGUI.Device.Value == "Mobile" then
    script.Parent.MobileFrame.Visible = true
end

task.delay(0.15, function() -- line: 33
    script.Parent.open:Play()
    tweenservice:Create(script.Parent.Black, TweenInfo.new(0.5, Enum.EasingStyle.Linear), {
        BackgroundTransparency = 1
    }):Play()
end)
game.Teams.Users.PlayerRemoved:Connect(function() -- line: 39
    if #game.Teams.Users:GetPlayers() <= 1 then
        termifocustime = 87
    end
end)
fuelcams = {}
fullfocus = {}
focusvalues = {}
enabled = true
cdsound = false
player.Character.Stats.Variables.SnapshotCD.Changed:Connect(function(p1) -- line: 52
    if not (p1 > 0) or cdsound ~= false then
        if p1 <= 0 then
            cdsound = false
        end
    else
        cdsound = true
        script.Parent.recharge:Play()
    end

    script.Parent.Frame.TextLabel.Bar.Size = UDim2.new(player.Character.Stats.Variables.SnapshotCD.Value / 100, 0, 1, 0)
end)
script.Close.OnClientEvent:Connect(function() -- line: 62
    for _, v1 in pairs(fuelcams) do
        v1.Enabled = false
        game:GetService("Debris"):AddItem(v1, 1)
    end

    enabled = false
    script.Parent.Black.BackgroundTransparency = 0
    script.Parent.open:Play()
    script.Parent.Frame.Visible = false
    tweenservice:Create(script.Parent.Black, TweenInfo.new(0.5, Enum.EasingStyle.Linear), {
        BackgroundTransparency = 1
    }):Play()
    task.wait(1)
    script.Parent.open:Stop()
end)
deb = false

function Snapshot() -- line: 82
    if enabled ~= true or not (player.Character.Stats.Variables.Power.Value >= 15) or not (player.Character.Stats.Variables.SnapshotCD.Value <= 0) or deb ~= false then
        return
    end

    deb = true
    script.Snapshot:FireServer(fullfocus)

    for _, _ in pairs(focusvalues) do
    end

    script.Parent.Frame.Frame.BackgroundTransparency = 0
    task.delay(0.1, function() -- line: 98
        tweenservice:Create(script.Parent.Frame.Frame, TweenInfo.new(0.5, Enum.EasingStyle.Linear), {
            BackgroundTransparency = 0.9
        }):Play()
        deb = false
    end)
end

uis.InputBegan:Connect(function(p2) -- line: 105
    if p2.UserInputType == Enum.UserInputType.MouseButton1 or p2.KeyCode == Enum.KeyCode.ButtonR2 then
        Snapshot()
    end
end)
script.Parent.MobileFrame.AttackButton.TouchTap:Connect(function() -- line: 111
    Snapshot()
end)
beepdeb = false
player.Character.Stats.Variables.Power.Changed:Connect(function() -- line: 117
    if enabled ~= true then
        return
    end

    if player.Character.Stats.Variables.Power.Value <= 35 then
        if beepdeb == false then
            beepdeb = true

            for _ = 1, 3 do
                script.Parent.uhoh:Play()
                script.Parent.Frame.TextLabel.lowpower.Visible = true
                task.wait(0.25)
                script.Parent.Frame.TextLabel.lowpower.Visible = false
                task.wait(0.25)
            end
        end
    elseif beepdeb == true then
        beepdeb = false
    end
end)

local v2 = cam.ViewportSize.X * 0.4375
local v3 = cam.ViewportSize.Y * 0.175
local n1 = 0

for _, child in pairs(workspace.Players.Terminators:GetChildren()) do
    local n2 = 0

    table.insert(focusvalues, 0)

    local clone = script.TermiCam:Clone()

    clone.Parent = child.HumanoidRootPart
    table.insert(fuelcams, clone)

    local v4 = false

    clone.Active = true
    RunService.RenderStepped:Connect(function(p3) -- line: 153
        -- upvalues: v2 (copy), v3 (copy), n1 (ref), n2 (ref), clone (copy), child (copy), v4 (ref)
        n1 += p3

        if not (n1 < 0.016666666666666666) then
            n1 = 0

            if enabled == true then
                local v5, v6 = cam:WorldToViewportPoint(child.HumanoidRootPart.Position)

                if n2 > termifocustime then
                    n2 = termifocustime
                elseif n2 < 0 then
                    n2 = 0
                end

                local v8 = n2 >= 0

                v8 = v8 and n2 <= termifocustime

                if v8 then
                    clone.Focus.ImageTransparency = 1 - n2 / termifocustime

                    local v11 = 1 + (2 - 2 * (n2 / termifocustime))

                    clone.Focus.Size = UDim2.new(v11, 0, v11, 0)
                    clone.Focus.Rotation = 180 - 180 * (n2 / termifocustime)
                end

                if n2 >= termifocustime then
                    if not table.find(fullfocus, child.HumanoidRootPart) then
                        table.insert(fullfocus, child.HumanoidRootPart)
                        script.Parent.blip3:Play()
                        clone.TextLabel.Visible = true
                    end
                elseif table.find(fullfocus, child.HumanoidRootPart) then
                    table.remove(fullfocus, table.find(fullfocus, child.HumanoidRootPart))
                    clone.TextLabel.Visible = false
                end

                if v6 then
                    if #cam:GetPartsObscuringTarget({
                        workspace.CurrentCamera.CFrame.Position,
                        child.HumanoidRootPart.Position
                    }, {
                        child.HumanoidRootPart,
                        workspace.Players
                    }) == 0 then
                        v4 = true
                        clone.Enabled = true
                    else
                        v4 = false
                        clone.Enabled = false
                    end

                    if v5.X >= v2 and v5.X <= cam.ViewportSize.X - v2 and v5.Y >= v3 and v5.Y <= cam.ViewportSize.Y - v3 and v4 == true then
                        n2 += 1
                    else
                        n2 -= 1
                    end
                else
                    n2 -= 1
                end
            end
        end
    end)
end

for _, child in pairs(workspace.GameObjects:GetChildren()) do
    if child.Name == "Fuel" then
        local n3 = 0

        table.insert(focusvalues, 0)

        local clone = script.FuelCam:Clone()

        clone.Parent = child
        clone.Active = true
        table.insert(fuelcams, clone)
        RunService.RenderStepped:Connect(function(p4) -- line: 226
            -- upvalues: v2 (copy), v3 (copy), n1 (ref), child (copy), n3 (ref), clone (copy)
            n1 += p4

            if not (n1 < 0.016666666666666666) then
                n1 = 0

                if enabled == true then
                    local v15, v16 = cam:WorldToViewportPoint(child.Position)

                    if n3 > fuelfocustime then
                        n3 = fuelfocustime
                    elseif n3 < 0 then
                        n3 = 0
                    end

                    local v18 = n3 >= 0

                    v18 = v18 and n3 <= fuelfocustime

                    if v18 then
                        clone.Focus.ImageTransparency = 1 - n3 / fuelfocustime

                        local v21 = 1 + (2 - 2 * (n3 / fuelfocustime))

                        clone.Focus.Size = UDim2.new(v21, 0, v21, 0)
                        clone.Focus.Rotation = 180 - 180 * (n3 / fuelfocustime)
                    end

                    if n3 >= fuelfocustime then
                        if not table.find(fullfocus, child) then
                            table.insert(fullfocus, child)
                            script.Parent.blip3:Play()
                            clone.TextLabel.Visible = true
                        end
                    elseif table.find(fullfocus, child) then
                        table.remove(fullfocus, table.find(fullfocus, child))
                        clone.TextLabel.Visible = false
                    end

                    if v16 and v15.X >= v2 and v15.X <= cam.ViewportSize.X - v2 and v15.Y >= v3 and v15.Y <= cam.ViewportSize.Y - v3 then
                        n3 += 1
                    else
                        n3 -= 1
                    end
                end
            end
        end)
    elseif child.Name == "Totem" or child.Name == "Mine" then
        local n4 = 0
        local v25 = false

        table.insert(focusvalues, 0)

        local clone = script.UtilCam:Clone()
        local v26, PrimaryPart

        if child:IsA("BasePart") then
            PrimaryPart = child
            v26 = child
        elseif child:IsA("Model") then
            PrimaryPart = child.PrimaryPart
            v26 = PrimaryPart
        end

        clone.Parent = PrimaryPart
        clone.Active = true
        table.insert(fuelcams, clone)

        if child.Name == "Totem" then
            v26 = child:FindFirstChild("Collision")
        end

        RunService.RenderStepped:Connect(function(p5) -- line: 300
            -- upvalues: v2 (copy), v3 (copy), n1 (ref), child (copy), n4 (ref), v25 (ref), clone (copy), v26 (ref)
            n1 += p5

            if not (n1 < 0.016666666666666666) then
                n1 = 0

                if enabled == true then
                    local v27, v28 = cam:WorldToViewportPoint(v26.Position)

                    if n4 > utilfocustime then
                        n4 = utilfocustime
                    elseif n4 < 0 then
                        n4 = 0
                    end

                    local v30 = n4 >= 0

                    v30 = v30 and n4 <= utilfocustime

                    if v30 then
                        clone.Focus.ImageTransparency = 1 - n4 / utilfocustime

                        local v33 = 1 + (2 - 2 * (n4 / utilfocustime))

                        clone.Focus.Size = UDim2.new(v33, 0, v33, 0)
                        clone.Focus.Rotation = 180 - 180 * (n4 / utilfocustime)
                    end

                    if n4 >= utilfocustime then
                        if not table.find(fullfocus, child) then
                            table.insert(fullfocus, child)
                            script.Parent.blip3:Play()
                            clone.TextLabel.Visible = true
                        end
                    elseif table.find(fullfocus, child) then
                        table.remove(fullfocus, table.find(fullfocus, child))
                        clone.TextLabel.Visible = false
                    end

                    if v28 then
                        local v38 = v26.Position + Vector3.new(0, v26.Size.Y / 2 + 1, 0)

                        if #cam:GetPartsObscuringTarget({
                            workspace.CurrentCamera.CFrame.Position,
                            v38
                        }, {
                            v26,
                            workspace.Players
                        }) == 0 then
                            v25 = true
                            clone.Enabled = true
                        else
                            v25 = false
                            clone.Enabled = false
                        end

                        if v27.X >= v2 and v27.X <= cam.ViewportSize.X - v2 and v27.Y >= v3 and v27.Y <= cam.ViewportSize.Y - v3 and v25 == true then
                            n4 += 1
                        else
                            n4 -= 1
                        end
                    else
                        n4 -= 1
                    end
                end
            end
        end)
    end
end

for _, v39 in pairs(t1) do
    local Fuel = v39:FindFirstChild("Fuel")
    local n5 = 0

    table.insert(focusvalues, 0)

    local clone = script.GenCam:Clone()

    clone.Parent = Fuel
    clone.Active = true
    table.insert(fuelcams, clone)
    RunService.RenderStepped:Connect(function(p6) -- line: 374
        -- upvalues: v2 (copy), v3 (copy), n1 (ref), v39 (copy), Fuel (copy), n5 (ref), clone (copy)
        n1 += p6

        if not (n1 < 0.016666666666666666) then
            n1 = 0

            if enabled == true then
                local v40, v41 = cam:WorldToViewportPoint(Fuel.Position)

                if n5 > genfocustime then
                    n5 = genfocustime
                elseif n5 < 0 then
                    n5 = 0
                end

                local v43 = n5 >= 0

                v43 = v43 and n5 <= genfocustime

                if v43 then
                    clone.Focus.ImageTransparency = 1 - n5 / genfocustime

                    local v46 = 1 + (2 - 2 * (n5 / genfocustime))

                    clone.Focus.Size = UDim2.new(v46, 0, v46, 0)
                    clone.Focus.Rotation = 180 - 180 * (n5 / genfocustime)
                end

                if n5 >= genfocustime then
                    if not table.find(fullfocus, v39) then
                        table.insert(fullfocus, v39)
                        script.Parent.blip3:Play()
                        clone.TextLabel.Visible = true
                    end
                elseif table.find(fullfocus, v39) then
                    table.remove(fullfocus, table.find(fullfocus, v39))
                    clone.TextLabel.Visible = false
                end

                if v41 and v40.X >= v2 and v40.X <= cam.ViewportSize.X - v2 and v40.Y >= v3 and v40.Y <= cam.ViewportSize.Y - v3 then
                    n5 += 1
                else
                    n5 -= 1
                end
            end
        end
    end)
end
