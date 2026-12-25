-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
uis = game:GetService("UserInputService")

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
    crafterstorage = game.ServerStorage.CharacterFolders.Users.Crafter.UtilityModels
end

local t1 = {
    Wood = "rbxassetid://103927668159108",
    Stone = "rbxassetid://124658527614341",
    Iron = "rbxassetid://135488704959282",
    Gold = "rbxassetid://78053419054721",
    Diamond = "rbxassetid://127463230677075"
}
local t2 = {
    Wood = "rbxassetid://13749331597",
    Stone = "rbxassetid://131494312831116",
    Iron = "rbxassetid://137685708369635",
    Gold = "rbxassetid://81554434847473",
    Diamond = "rbxassetid://134288260399750"
}
local t3 = {
    ["Dirt Barrier"] = "rbxassetid://95459054882777",
    ["Stone Wall"] = "rbxassetid://138387781636785",
    Minecart = "rbxassetid://6490406223"
}

function SwapTool(p1, p2, p3, p4) -- line: 34
    if p2 ~= p4 and (p2 ~= "Utility" or p2 == "Utility" and p1.Stats.Variables.Utility.Value ~= "None") then
        p1.Stats.Variables.CurrentTool.Value = p2
        task.wait()

        if p4 == "Sword" or p4 == "Utility" then
            if p1.Stats.Cooldowns.Tool.Value > 0 then
                p1.Stats.Variables:FindFirstChild(p4 .. "CD").Value = p1.Stats.Cooldowns.Tool.Value
                tweenservice:Create(p1.Stats.Variables:FindFirstChild(p4 .. "CD"), TweenInfo.new(p1.Stats.Variables:FindFirstChild(p4 .. "CD").Value, Enum.EasingStyle.Linear), {
                    Value = 0
                }):Play()
            end

            task.wait()
            p1.Stats.Cooldowns.Tool.Value = 1
        end

        if p4 == "Utility" then
            p1.Tools.Utility:ClearAllChildren()
        end

        if p2 == "Sword" or p2 == "Utility" then
            p1.Stats.Cooldowns.Tool.Value = p1.Stats.Variables:FindFirstChild(p2 .. "CD").Value
            task.wait()
            p1.Stats.Variables:FindFirstChild(p2 .. "CD").Value = 0
        end

        for _, child in pairs(p1.Tools:GetChildren()) do
            child.Transparency = 1
        end

        if p2 == "Utility" then
            local clone = crafterstorage:FindFirstChild(p1.Stats.Variables.Utility.Value).Handheld:Clone()

            clone.Parent = p1.Tools.Utility

            local Weld = Instance.new("Weld", clone)

            Weld.Part0 = p1.Tools.Utility
            Weld.Part1 = clone.Core
        else
            p1.Tools:FindFirstChild(p2).Transparency = 0
        end
    end

    task.wait()
    p3:Destroy()
end

return {
    Stats = {
        Name = "Swap Tool",
        LayoutOrder = 1,
        Mouse1 = false,
        Icon = "rbxassetid://16893883682",
        Cooldown = 3,
        Keybind = Enum.KeyCode.R,
        Variables = {
            { "CurrentTool", "String", "Sword" },
            { "PreviousTool", "String", "None" }
        }
    },
    Function = function(p5) -- Function | line: 100
        -- upvalues: t1 (copy), t2 (copy), t3 (copy)
        local Character = p5.Character
        local _ = game.ReplicatedStorage.GameData.UserStacks

        if runservice:IsServer() ~= true then
            coroutine.resume(coroutine.create(function() -- line: 171
                -- upvalues: p5 (copy)
                repeat
                    task.wait()
                until p5.PlayerGui:FindFirstChild("SwapUI")

                local SwapUI = p5.PlayerGui:FindFirstChild("SwapUI")

                if uis.GamepadEnabled == true then
                    for _, descendant in pairs(SwapUI:GetDescendants()) do
                        if descendant.Name == "DpadHelper" then
                            descendant.Visible = true
                        elseif descendant.Name == "Count" then
                            descendant.Visible = false
                        end
                    end
                end

                uis.InputBegan:Connect(function(p6, p7) -- line: 183
                    -- upvalues: p5 (copy)
                    if p7 == false and p5.PlayerGui:FindFirstChild("SwapUI") then
                        script.Swapperoni:FireServer(p6.KeyCode)
                    end
                end)
            end))

            return
        end

        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 1

        local v1 = false

        if p5.PlayerGui:FindFirstChild("SwapUI") ~= nil or Character.Stats.Variables.UIOpen.Value ~= false then
            p5.PlayerGui:FindFirstChild("SwapUI"):Destroy()
            Character.Stats.Variables.UIOpen.Value = false

            return
        end

        Character.Stats.Variables.UIOpen.Value = true

        if Character.Stats.Variables.Mining.Value == true then
            Character.Stats.Variables.Mining.Value = false
        end

        Character.Stats.Variables.PreviousTool.Value = Character.Stats.Variables.CurrentTool.Value
        task.wait()

        local Value = Character.Stats.Variables.PreviousTool.Value
        local clone = script.SwapUI:Clone()

        clone.Parent = p5.PlayerGui
        clone.Frame.Pickaxe.ImageLabel.Image = t1[Character.Stats.Variables.ToolTier.Value]
        clone.Frame.Sword.ImageLabel.Image = t2[Character.Stats.Variables.ToolTier.Value]

        if Character.Stats.Variables.Utility.Value == "None" then
            clone.Frame.Utility.ImageLabel.Image = "rbxassetid://89023836321883"
        else
            clone.Frame.Utility.ImageLabel.Image = t3[Character.Stats.Variables.Utility.Value]
        end

        clone.CooldownVisual.Enabled = true

        for _, child in pairs(clone.Frame:GetChildren()) do
            if child:IsA("ImageButton") then
                child.MouseButton1Click:Connect(function() -- line: 139
                    -- upvalues: Character (copy), Value (copy), clone (copy), child (copy)
                    Character.Stats.Variables.UIOpen.Value = false
                    SwapTool(Character, child.Name, clone, Value)
                end)
            end
        end

        script.Swapperoni.OnServerEvent:Connect(function(p8, p9) -- line: 146
            -- upvalues: p5 (copy), Character (copy), v1 (ref), Value (copy), clone (copy)
            if p8 ~= p5 then
                return
            end

            local v2 = if p9 == Enum.KeyCode.One or p9 == Enum.KeyCode.DPadLeft then "Sword"
                elseif p9 == Enum.KeyCode.Two or p9 == Enum.KeyCode.DPadUp then "Pickaxe"
                elseif p9 == Enum.KeyCode.Three or p9 == Enum.KeyCode.DPadRight then "Utility"
                else nil

            if v2 and v1 == false then
                v1 = true
                Character.Stats.Variables.UIOpen.Value = false
                SwapTool(Character, v2, clone, Value)
            end
        end)
    end
}
