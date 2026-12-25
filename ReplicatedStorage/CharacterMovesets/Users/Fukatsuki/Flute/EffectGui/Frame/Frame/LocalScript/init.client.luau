-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

for _, child in pairs(script.Parent:GetChildren()) do
    if child:IsA("TextButton") then
        child.Text = child.Name
        child.MouseButton1Click:Connect(function() -- line: 5
            -- upvalues: child (copy)
            script.ChangeEffect:FireServer(child.Name)
        end)
        child.TouchTap:Connect(function() -- line: 9
            -- upvalues: child (copy)
            script.ChangeEffect:FireServer(child.Name)
        end)
    end
end
