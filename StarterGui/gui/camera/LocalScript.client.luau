--@ brooo

local l_CurrentCamera_0 = workspace.CurrentCamera
script.Parent.MouseButton1Click:Connect(function()
    l_CurrentCamera_0.CameraType = Enum.CameraType.Scriptable
    l_CurrentCamera_0.CFrame = workspace:WaitForChild("camera").CFrame
end)
