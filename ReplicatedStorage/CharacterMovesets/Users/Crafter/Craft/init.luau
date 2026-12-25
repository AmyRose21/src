-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

craftinglist = require(script.CraftingList)

local UserInputService = game:GetService("UserInputService")
local t1 = {
    Dirt = "rbxassetid://95459054882777",
    Stone = "rbxassetid://92803667555468",
    Iron = "rbxassetid://388003730",
    Gold = "rbxassetid://122091851",
    Diamond = "rbxassetid://5396931907"
}
local t2 = {
    ["Dirt Barrier"] = "rbxassetid://95459054882777",
    ["Stone Wall"] = "rbxassetid://138387781636785",
    Minecart = "rbxassetid://6490406223"
}
local t3 = {
    Wood = "rbxassetid://103927668159108",
    Stone = "rbxassetid://124658527614341",
    Iron = "rbxassetid://135488704959282",
    Gold = "rbxassetid://78053419054721",
    Diamond = "rbxassetid://127463230677075"
}

function craftItem(p1, p2, p3) -- line: 38
    local v1 = craftinglist[p2]

    for v2, v3 in pairs(v1.Reqs) do
        if v3 <= p1.InventoryServer[v2].Value then
            p1.InventoryServer[v2].Value -= v3
        end
    end

    p1.Stats.Variables[v1.Group].Value = v1.Set
    task.wait()
    p1.Stats.Cooldowns:FindFirstChild(script.Name).Value = 13
    p1.HumanoidRootPart.Craft:Play()

    if v1.Texture then
        p1.Tools.Pickaxe.TextureID = v1.Texture
        p1.Tools.Sword.TextureID = v1.Texture
    end

    task.wait()
    p1.Stats.Variables.UIOpen.Value = false
    p3:Destroy()
end

function QuickCraftSetup(p4, p5, p6, p7) -- line: 60
    -- upvalues: t3 (copy)
    local PlayerFromCharacter = game.Players:GetPlayerFromCharacter(p5)
    local InventoryServer = p5.InventoryServer
    local v4
    local ToolTier = p5.Stats.Variables.ToolTier
    local QuickCraftController

    if p6 == true then
        QuickCraftController = p4.Frame.QuickCraftController
        p4.Frame.QuickCraft:Destroy()
    else
        QuickCraftController = p4.Frame.QuickCraft
        p4.Frame.QuickCraftController:Destroy()
    end

    QuickCraftController.Visible = true

    local v5

    if ToolTier.Value == "Wood" then
        v4 = "Stone"
        v5 = "Stone"
    elseif ToolTier.Value == "Stone" then
        v4 = "Iron"
        v5 = "Iron"
    elseif ToolTier.Value == "Iron" then
        if InventoryServer:FindFirstChild("Diamond").Value >= 5 then
            v4 = "Diamond"
            v5 = "Diamond"
        else
            v4 = "Gold"
            v5 = "Gold"
        end
    end

    if ToolTier.Value == "Gold" then
        if InventoryServer:FindFirstChild("Diamond").Value < 5 then
            v4 = "Iron"
            v5 = "Iron"
        else
            v4 = "Diamond"
            v5 = "Diamond"
        end
    elseif ToolTier.Value == "Diamond" then
        v4 = "Gold"
        v5 = "Gold"
    end

    QuickCraftController.BestTool.ImageLabel.Image = t3[v5]

    if table.find(p7, v5 .. "Tools") then
        QuickCraftController.BestTool.ImageLabel.ImageColor3 = Color3.fromRGB(255, 255, 255)
    end

    for _, child in pairs(QuickCraftController:GetChildren()) do
        if child:IsA("ImageButton") and table.find(p7, child.Name) then
            child.ImageLabel.ImageColor3 = Color3.fromRGB(255, 255, 255)
        end
    end

    local connection

    QuickCraftController.BestTool.MouseButton1Click:Connect(function() -- line: 113
        -- upvalues: p4 (copy), p5 (copy), p7 (copy), PlayerFromCharacter (copy), v4 (ref)
        if not table.find(p7, v4 .. "Tools") then
            return
        end

        craftItem(p5, v4 .. "Tools", p4)
        script.QuicklyCraftin:FireClient(PlayerFromCharacter)
    end)
    QuickCraftController.DirtWall.MouseButton1Click:Connect(function() -- line: 120
        -- upvalues: p4 (copy), p5 (copy), p7 (copy), PlayerFromCharacter (copy)
        if not table.find(p7, "DirtWall") then
            return
        end

        craftItem(p5, "DirtWall", p4)
        script.QuicklyCraftin:FireClient(PlayerFromCharacter)
    end)
    QuickCraftController.StoneWall.MouseButton1Click:Connect(function() -- line: 127
        -- upvalues: p4 (copy), p5 (copy), p7 (copy), PlayerFromCharacter (copy)
        if not table.find(p7, "StoneWall") then
            return
        end

        craftItem(p5, "StoneWall", p4)
        script.QuicklyCraftin:FireClient(PlayerFromCharacter)
    end)
    QuickCraftController.Minecart.MouseButton1Click:Connect(function() -- line: 134
        -- upvalues: p4 (copy), p5 (copy), p7 (copy), PlayerFromCharacter (copy)
        if not table.find(p7, "Minecart") then
            return
        end

        craftItem(p5, "Minecart", p4)
        script.QuicklyCraftin:FireClient(PlayerFromCharacter)
    end)
    p4.Destroying:Connect(function() -- line: 141
        -- upvalues: PlayerFromCharacter (copy), connection (ref)
        connection:Disconnect()
        script.QuicklyCraftin:FireClient(PlayerFromCharacter)
    end)
    connection = script.QuicklyCraftin.OnServerEvent:Connect(function(p8, p9) -- line: 146
        -- upvalues: p4 (copy), p5 (copy), p7 (copy), PlayerFromCharacter (copy), v4 (ref), connection (ref)
        if p8 ~= PlayerFromCharacter then
            return
        end

        if p9 == Enum.KeyCode.One or p9 == Enum.KeyCode.DPadUp then
            if table.find(p7, v4 .. "Tools") then
                craftItem(p5, v4 .. "Tools", p4)
                connection:Disconnect()
                script.QuicklyCraftin:FireClient(PlayerFromCharacter)
            end
        elseif p9 == Enum.KeyCode.Two or p9 == Enum.KeyCode.DPadLeft then
            if table.find(p7, "DirtWall") then
                craftItem(p5, "DirtWall", p4)
                connection:Disconnect()
                script.QuicklyCraftin:FireClient(PlayerFromCharacter)
            end
        elseif p9 == Enum.KeyCode.Three or p9 == Enum.KeyCode.DPadDown then
            if table.find(p7, "StoneWall") then
                craftItem(p5, "StoneWall", p4)
                connection:Disconnect()
                script.QuicklyCraftin:FireClient(PlayerFromCharacter)
            end
        elseif (p9 == Enum.KeyCode.Four or p9 == Enum.KeyCode.DPadRight) and table.find(p7, "Minecart") then
            craftItem(p5, "Minecart", p4)
            connection:Disconnect()
            script.QuicklyCraftin:FireClient(PlayerFromCharacter)
        end
    end)
end

function OpenCraftInfo(p10, p11) -- line: 178
    -- upvalues: t1 (copy)
    local CraftInfo = p10.Frame.Window.CraftInfo

    CraftInfo.Icon.Image = p11.Icon
    CraftInfo.ItemName.Text = p11.Display

    for _, child in pairs(CraftInfo.Frame:GetChildren()) do
        if child.Name ~= "UIGridLayout" and child.Name ~= "MaterialReq" then
            child:Destroy()
        end
    end

    for v6, v7 in pairs(p11.Reqs) do
        local clone = CraftInfo.Frame.MaterialReq:Clone()

        clone.Name = v6 .. "Req"
        clone.ImageLabel.Image = t1[v6]
        clone.TextLabel.Text = v7
        clone.Visible = true
        clone.Parent = CraftInfo.Frame
    end
end

return {
    Stats = {
        Name = "Craft",
        LayoutOrder = 2,
        Mouse1 = false,
        Icon = "rbxassetid://14934173224",
        Cooldown = 2,
        Keybind = Enum.KeyCode.E
    },
    Function = function(p12) -- Function | line: 211
        -- upvalues: UserInputService (copy), t2 (copy), t3 (copy)
        local Character = p12.Character
        local _ = game.ReplicatedStorage.GameData.UserStacks

        if runservice:IsServer() == true then
            if p12.PlayerGui:FindFirstChild("CraftingUI") ~= nil or Character.Stats.Variables.UIOpen.Value ~= false then
                if p12.PlayerGui:FindFirstChild("CraftingUI") ~= nil and Character.Stats.Variables.UIOpen.Value == true then
                    p12.PlayerGui:FindFirstChild("CraftingUI"):Destroy()
                    script.QuicklyCraftin:FireClient(p12)
                    Character.Stats.Variables.UIOpen.Value = false
                end
            else
                local clone = script.CraftingUI:Clone()
                local v8
                local connection = script.ControllerSender.OnServerEvent:Connect(function(_, p14) -- line: 221
                    -- upvalues: v8 (ref)
                    v8 = p14 == true
                end)

                repeat
                    task.wait()
                until v8 ~= nil

                connection:Disconnect()
                clone.Frame.ToolTier.ImageLabel.Image = t3[Character.Stats.Variables.ToolTier.Value]

                if Character.Stats.Variables.Utility.Value ~= "None" then
                    clone.Frame.CurrentUtility.ImageLabel.Image = t2[Character.Stats.Variables.Utility.Value]
                end

                clone.Parent = p12.PlayerGui
                Character.Stats.Variables.UIOpen.Value = true

                if Character.Stats.Variables.Mining.Value == true then
                    Character.Stats.Variables.Mining.Value = false
                end

                clone.Frame.Window.CraftInfo.CraftButton.MouseButton1Click:Connect(function() -- line: 247
                    -- upvalues: Character (copy), clone (copy)
                    if craftinglist[clone.CurrentItem.Value] then
                        local v9 = craftinglist[clone.CurrentItem.Value]

                        for v10, v11 in pairs(v9.Reqs) do
                            if v11 <= Character.InventoryServer[v10].Value then
                                Character.InventoryServer[v10].Value -= v11
                            end
                        end

                        Character.Stats.Variables[v9.Group].Value = v9.Set
                        task.wait()
                        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 13
                        Character.HumanoidRootPart.Craft:Play()

                        if v9.Texture then
                            Character.Tools.Pickaxe.TextureID = v9.Texture
                            Character.Tools.Sword.TextureID = v9.Texture
                        end

                        task.wait()
                        Character.Stats.Variables.UIOpen.Value = false
                        clone:Destroy()
                    end
                end)

                local t5 = {}

                for v12, v13 in pairs(craftinglist) do
                    local v14 = true

                    for v15, v16 in pairs(v13.Reqs) do
                        local v17 = Character.InventoryServer:FindFirstChild(v15)

                        if not v17 or v17.Value < v16 then
                            v14 = false
                            break
                        end
                    end

                    if v14 then
                        table.insert(t5, v12)

                        local clone2 = clone.Frame.Window.Selection.ImageLabel:Clone()

                        clone2.Parent = clone.Frame.Window.Selection
                        clone2.ImageButton.Image = v13.Icon
                        clone2.Visible = true
                        clone2.ImageButton.MouseButton1Click:Connect(function() -- line: 294
                            -- upvalues: clone (copy), v13 (copy), v12 (copy)
                            clone.CurrentItem.Value = v12
                            OpenCraftInfo(clone, v13)
                        end)
                    end
                end

                QuickCraftSetup(clone, Character, v8, t5)
            end

            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 1
        else
            local v18 = UserInputService.GamepadEnabled == true

            script.ControllerSender:FireServer(v18)

            local connection = UserInputService.InputBegan:Connect(function(p15, p16) -- line: 328
                if not p16 then
                    script.QuicklyCraftin:FireServer(p15.KeyCode)
                end
            end)
            local connection2

            connection2 = script.QuicklyCraftin.OnClientEvent:Connect(function(_) -- line: 336
                -- upvalues: connection (copy), connection2 (ref)
                connection:Disconnect()
                connection2:Disconnect()
            end)
        end
    end
}
