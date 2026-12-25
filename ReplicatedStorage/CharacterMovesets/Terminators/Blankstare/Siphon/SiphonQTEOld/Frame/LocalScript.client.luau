-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

uis = game:GetService("UserInputService")
script.Parent.Script.CurrentVal.Changed:Connect(function(p1) -- line: 3
    local v1

    if p1 >= 0 and p1 <= 20 then
        v1 = 0
    elseif p1 > 20 and p1 < 40 then
        v1 = 0.2
    elseif p1 >= 40 and p1 <= 60 then
        v1 = 0.4
    elseif p1 > 60 and p1 <= 80 then
        v1 = 0.6
    elseif p1 > 80 and p1 <= 100 then
        v1 = 0.8
    end

    script.Parent.Bar.GreenFrame.Position = UDim2.new(v1, 0, 0, 0)
end)
script.Parent.Script.EscapeValue.Changed:Connect(function(p2) -- line: 20
    script.Parent.Progress.Bar.Size = UDim2.new(p2 / 12, 0, 1, 0)
end)

local Volume = game.SoundService.Music.Volume

task.wait()
game.SoundService.Music.Volume = 0
script.Parent.grab:Play()
colorcorrect = script.colorcorrect:Clone()
colorcorrect.Parent = game.Lighting
script.Parent.Script.EscapeClient.OnClientEvent:Connect(function() -- line: 31
    -- upvalues: Volume (copy)
    script.Parent.grab:Stop()
    game.SoundService.Music.Volume = Volume
    colorcorrect:Destroy()
end)

function SkillCheck() -- line: 37
    if script.Skillcheck:InvokeServer() == true then
        script.ding.PlaybackSpeed = 1 + script.Parent.Script.EscapeValue.Value * 0.05
        script.ding:Play()
    else
        script.fail:Play()
    end
end

script.Parent.TextButton.MouseButton1Click:Connect(SkillCheck)
script.Parent.TextButton.TouchTap:Connect(SkillCheck)
uis.InputBegan:Connect(function(p3, p4) -- line: 50
    if p4 == false and p3.KeyCode == Enum.KeyCode.Space then
        SkillCheck()
    end
end)
