--[[
    SELECTION CAMERA LOOP  (client side)

    Handles the camera of the character selection screen: setCameraLoop gives the camera back to
    the player when the selection screen is hidden or the humanoid dies, and setSelectionCamera
    places it on one of the "cameraN" targets of the selection intro. selection/init.luau requires
    this module and calls both functions from enableSelectionScreen.

    setCameraLoop(...) arguments (from the call in StarterGui/client/selection/init.luau):
      currentCamera      Camera         workspace.CurrentCamera
      humanoid           Humanoid       the local player's humanoid (camera subject, Died signal)
      screen             GuiObject      selectionHud.screen (its Visible property is watched)
      selectionIntro     Instance       workspace.game.selectionIntro (holds the "cameraN" targets)
      currentMap         Instance       workspace.game.currentMap (waited on for its selection cameras)
      _                  RunService     not used
      _                  TweenService   not used
      _                  module         clientReplication.screenEffects, not used

    setSelectionCamera(cameraName) arguments (same caller):
      cameraName         string         "camera1" / "camera3" (picked at random) or "camera2"
]]
local cameraLoop = {}

function cameraLoop.setCameraLoop(currentCamera, humanoid, screen, selectionIntro, currentMap, _, _, _)
	-- TweenInfo built by the original and never used (kept on purpose)
	local _ = TweenInfo.new(15, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local pendingCameraTween = nil -- never assigned in the original, so always nil
	-- yields until the selection cameras of the current map exist; the folder itself is not used
	local _ = currentMap:FindFirstChildOfClass("Folder"):WaitForChild("default"):WaitForChild("cameras")
		:WaitForChild("selection")
	local visibleConnection = nil
	local diedConnection = nil
	local pendingCameraTweenConnection = nil -- never assigned in the original, so always nil

	visibleConnection = screen:GetPropertyChangedSignal("Visible"):Connect(function()
		if screen.Visible == false then
			visibleConnection:Disconnect()
			visibleConnection = nil
			if pendingCameraTweenConnection ~= nil then
				pendingCameraTweenConnection:Disconnect()
				pendingCameraTweenConnection = nil
			end
			if pendingCameraTween ~= nil then
				pendingCameraTween:Cancel()
				pendingCameraTween = nil
			end
			currentCamera.CameraType = Enum.CameraType.Custom
			currentCamera.CameraSubject = humanoid
			diedConnection:Disconnect()
			diedConnection = nil
		end
	end)

	diedConnection = humanoid.Died:Connect(function()
		if pendingCameraTween ~= nil then
			pendingCameraTween:Cancel()
			pendingCameraTween = nil
		end
		if pendingCameraTweenConnection ~= nil then
			pendingCameraTweenConnection:Disconnect()
			pendingCameraTweenConnection = nil
		end
		currentCamera.CameraType = Enum.CameraType.Custom
		currentCamera.CameraSubject = humanoid
	end)

	function cameraLoop.setSelectionCamera(cameraName)
		if cameraName then
			currentCamera.CameraType = Enum.CameraType.Scriptable

			local cameraTarget = selectionIntro:WaitForChild(cameraName, 1)
			if cameraTarget then
				currentCamera.CFrame = cameraTarget.CFrame
			else
				warn("Camera target '" .. cameraName .. "' not found in time, picking a random camera")
				currentCamera.CFrame = game.Workspace.game.selectionIntro["camera" .. math.random(1, 2)].CFrame
			end
		end
	end
end

return cameraLoop
