-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

local Parent = script.Parent
local BackingBar = Parent.InteractiveBar.BackingBar
local _ = #BackingBar:GetChildren() - 1
local Progress = Parent.ProgressBar.BackingBar.ProgressFrame.Progress
local CheckButton, Success, _, Fail = Parent.CheckButton, Parent.Success, Parent.Win, Parent.Fail
local UserInputService = game:GetService("UserInputService")
local v1 = script.Parent.Script.CurrentVal.Value
local v2
local n1 = 0
local n2 = 0.1

if game.Players.LocalPlayer.PlayerGui.LobbyGUI.Device.Value == "Console" or UserInputService.GamepadEnabled == true then
    Parent.CheckButtonConsole.Visible = true
end

function ClearTransparency() -- line: 27
    -- upvalues: BackingBar (copy)
    for _, child in pairs(BackingBar:GetChildren()) do
        if child:IsA("ImageLabel") and child.ImageTransparency == 0 then
            child.ImageTransparency = 1
        end
    end
end

local Volume = game.SoundService.Music.Volume

task.wait()
game.SoundService.Music.Volume = 0
script.Parent.grab:Play()

local clone = script.colorcorrect:Clone()

clone.Parent = game.Lighting
script.Parent.EscapeClient.OnClientEvent:Connect(function() -- line: 42
    -- upvalues: Volume (copy), clone (copy)
    print(clone)
    clone.Brightness = 0
    game:GetService("Debris"):AddItem(clone, 1)
    game.SoundService.Music.Volume = Volume
    script.Parent.grab:Stop()
end)
script.Parent.Script.CurrentVal.Changed:Connect(function(p1) -- line: 50
    -- upvalues: BackingBar (copy), v1 (ref), v2 (ref)
    ClearTransparency()
    task.wait()
    BackingBar:FindFirstChild((tostring(p1))).ImageTransparency = 0
    v2 = BackingBar:FindFirstChild((tostring(v1)))
    v1 = p1
end)
script.Parent.Script.EscapeValue.Changed:Connect(function(p2) -- line: 97
    -- upvalues: Progress (copy)
    Progress.Size = UDim2.new(p2 / 12, 0, 1, 0)
end)

local function checkInput() -- line: 102
    -- upvalues: Success (copy), Fail (copy), n1 (ref), n2 (ref)
    if script.Skillcheck:InvokeServer() == true then
        Success:Play()
        n1 += 1
        n2 *= 0.9
        Success.PlaybackSpeed = n1 / 10 + 1
    else
        n2 = 0.1
        Fail:Play()
    end

    ClearTransparency()
end

CheckButton.Activated:Connect(checkInput)
UserInputService.InputBegan:Connect(function(p3, p4) -- line: 129
    -- upvalues: Success (copy), Fail (copy), n1 (ref), n2 (ref)
    if p4 or p3.KeyCode ~= Enum.KeyCode.Space and p3.KeyCode ~= Enum.KeyCode.ButtonA and p3.KeyCode ~= Enum.KeyCode.ButtonR2 then
        return
    end

    if script.Skillcheck:InvokeServer() == true then
        Success:Play()
        n1 += 1
        n2 *= 0.9
        Success.PlaybackSpeed = n1 / 10 + 1
    else
        n2 = 0.1
        Fail:Play()
    end

    ClearTransparency()
end)
