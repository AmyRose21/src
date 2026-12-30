--[[
    GUI · CAMERA BUTTON  (client side, LocalScript)

    Lives inside the "camera" TextButton of the gui ScreenGui. Clicking the button switches
    the current camera to Scriptable and places it where the workspace instance named
    "camera" is.
]]
--@ brooo

local currentCamera = workspace.CurrentCamera
script.Parent.MouseButton1Click:Connect(function()
	currentCamera.CameraType = Enum.CameraType.Scriptable
	currentCamera.CFrame = workspace:WaitForChild("camera").CFrame
end)
