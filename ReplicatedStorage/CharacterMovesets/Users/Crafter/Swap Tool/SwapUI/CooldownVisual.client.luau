-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

local Stats = script.Parent.Parent.Parent.Character:WaitForChild("Stats")
local Variables = Stats:WaitForChild("Variables")
local Cooldowns = Stats:WaitForChild("Cooldowns")
local UtilityCD = Variables:WaitForChild("UtilityCD")
local SwordCD = Variables:WaitForChild("SwordCD")
local Tool = Cooldowns:WaitForChild("Tool")
local CurrentTool = Variables:WaitForChild("CurrentTool")

if CurrentTool.Value == "Sword" then
    Tool:GetPropertyChangedSignal("Value"):Connect(function() -- line: 13
        -- upvalues: Tool (copy)
        local Value = Tool.Value

        if not (Value > 0) then
            script.Parent.Frame.Sword.ImageLabel.ImageColor3 = Color3.new(1, 1, 1)
            script.Parent.Frame.Sword.Cooldown.Visible = false

            return
        end

        script.Parent.Frame.Sword.ImageLabel.ImageColor3 = Color3.new(0.25, 0.25, 0.25)
        script.Parent.Frame.Sword.Cooldown.Visible = true
        script.Parent.Frame.Sword.Cooldown.Text = math.ceil(Value)
    end)
else
    SwordCD:GetPropertyChangedSignal("Value"):Connect(function() -- line: 25
        -- upvalues: SwordCD (copy)
        local Value = SwordCD.Value

        if not (Value > 0) then
            script.Parent.Frame.Sword.ImageLabel.ImageColor3 = Color3.new(1, 1, 1)
            script.Parent.Frame.Sword.Cooldown.Visible = false

            return
        end

        script.Parent.Frame.Sword.ImageLabel.ImageColor3 = Color3.new(0.25, 0.25, 0.25)
        script.Parent.Frame.Sword.Cooldown.Visible = true
        script.Parent.Frame.Sword.Cooldown.Text = math.ceil(Value)
    end)
end

if CurrentTool.Value == "Utility" then
    Tool:GetPropertyChangedSignal("Value"):Connect(function() -- line: 39
        -- upvalues: Tool (copy)
        local Value = Tool.Value

        if not (Value > 0) then
            script.Parent.Frame.Utility.ImageLabel.ImageColor3 = Color3.new(1, 1, 1)
            script.Parent.Frame.Utility.Cooldown.Visible = false

            return
        end

        script.Parent.Frame.Utility.ImageLabel.ImageColor3 = Color3.new(0.25, 0.25, 0.25)
        script.Parent.Frame.Utility.Cooldown.Visible = true
        script.Parent.Frame.Utility.Cooldown.Text = math.ceil(Value)
    end)
else
    UtilityCD:GetPropertyChangedSignal("Value"):Connect(function() -- line: 51
        -- upvalues: UtilityCD (copy)
        local Value = UtilityCD.Value

        if not (Value > 0) then
            script.Parent.Frame.Utility.ImageLabel.ImageColor3 = Color3.new(1, 1, 1)
            script.Parent.Frame.Utility.Cooldown.Visible = false

            return
        end

        script.Parent.Frame.Utility.ImageLabel.ImageColor3 = Color3.new(0.25, 0.25, 0.25)
        script.Parent.Frame.Utility.Cooldown.Visible = true
        script.Parent.Frame.Utility.Cooldown.Text = math.ceil(Value)
    end)
end
