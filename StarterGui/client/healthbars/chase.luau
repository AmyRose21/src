--[[
    CHASE INDICATOR HANDS  (client side)

    Every healthbar has three "chase" frames (chase, secondaryChase, minionChase) with two
    hands each (the "left" / "right" ImageLabels). The server reports the chase state of every
    player through remotes.actions ("beingChased", "notBeingChased", "minionBeingChased", ...);
    setChaseStates colours those frames green / red accordingly and picks the hand images of
    the chaser (Tails Doll, Kolossos or the default hands). setChaseAnimations, called once per
    healthbar, shows a frame that turns green and makes its hands jitter every frame (random
    rotation while the player is not grabbed, fixed "grabbed" images while they are). When the
    frame turns red again the hands return to their place, fade out and the frame hides 1 s later.

    Exported functions (callers: healthbars/init.luau and healthbars/healthbarShortcuts.luau):
      setChaseStateVariables(character, actionsRemote, tweenService, runService, collectionService,
                            healthbarsHud, clientScreenEffects)
        character           Model              the local player's character (its Name selects healthbarsHud.player)
        actionsRemote       RemoteEvent        remotes.actions (OnClientEvent: chaseState, player, chaserModel)
        tweenService        TweenService
        runService          RunService         (Stepped hand jitter)
        collectionService   CollectionService  (HasTag "tailsdoll" / "kolossos" on the chaser)
        healthbarsHud       GuiObject          hud.healthbars (list.<player> / player frames)
        clientScreenEffects module             clientReplication.screenEffects (not used)
      setChaseStates()                          no arguments; connects actionsRemote.OnClientEvent
      setChaseAnimations(displayPlayer, chase, secondaryChase, minionChase)
        displayPlayer       Instance           displayPlayers.<player> (its "grabbed" child is watched)
        chase               GuiObject          healthbar.chase (hands fade to 0.5 transparency)
        secondaryChase      GuiObject          healthbar.secondaryChase (hands fade to 0.2)
        minionChase         GuiObject          healthbar.minionChase (hands fade to 0.5)
]]
local chase = {}

function chase.setChaseStateVariables(character, actionsRemote, tweenService, runService, collectionService, healthbarsHud, _)
	local flashTweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local fadeTweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	-- hand images chosen by the chaser's tag (setChaseHands); the "grabbed" pair is also the
	-- look of a chased player's hands while that player is being grabbed
	local grabbedRightHandImage = "rbxassetid://" .. 14889589092
	local grabbedLeftHandImage = "rbxassetid://" .. 14889868680
	local defaultLeftHandImage = "rbxassetid://" .. 75928829449332
	local defaultRightHandImage = "rbxassetid://" .. 111248573942376
	local kolossosLeftHandImage = "rbxassetid://" .. 95802377233905
	local kolossosRightHandImage = "rbxassetid://" .. 97767254757446
	local tailsDollLeftHandImage = "rbxassetid://" .. 134033677360013
	local tailsDollRightHandImage = "rbxassetid://" .. 112999054137115
	local function disconnectConnections(connections)
		for _, connection in pairs(connections) do
			if connection ~= nil then
				connection:Disconnect()
				connection = nil
			end
		end
	end
	-- rightHand = chase.right and leftHand = chase.left; the "left" label is the one placed at
	-- positive X here (positions kept exactly as in the original)
	local function setChaseHands(chaserModel, rightHand, leftHand)
		if collectionService:HasTag(chaserModel, "tailsdoll") then
			leftHand.Image = tailsDollLeftHandImage
			leftHand.Position = UDim2.new(0.14, 0, -0.218, 0)
			leftHand.Size = UDim2.new(0.214, 0, 0.721, 0)
			rightHand.Image = tailsDollRightHandImage
			rightHand.Position = UDim2.new(-0.2, 0, -0.218, 0)
			rightHand.Size = UDim2.new(0.214, 0, 0.721, 0)
			return
		elseif collectionService:HasTag(chaserModel, "kolossos") then
			leftHand.Image = kolossosLeftHandImage
			leftHand.Position = UDim2.new(0, 0, -0.218, 0)
			leftHand.Size = UDim2.new(0.416, 0, 1.414, 0)
			rightHand.Image = kolossosRightHandImage
			rightHand.Position = UDim2.new(-0.22, 0, -0.546, 0)
			rightHand.Size = UDim2.new(0.231, 0, 1.049, 0)
			return
		else
			leftHand.Image = defaultLeftHandImage
			leftHand.Position = UDim2.new(0.14, 0, -0.218, 0)
			leftHand.Size = UDim2.new(0.214, 0, 0.721, 0)
			rightHand.Image = defaultRightHandImage
			rightHand.Position = UDim2.new(-0.2, 0, -0.218, 0)
			rightHand.Size = UDim2.new(0.214, 0, 0.721, 0)
			return
		end
	end
	function chase.setChaseStates()
		local chaseStateChangedConnection = nil
		chaseStateChangedConnection = actionsRemote.OnClientEvent:Connect(function(chaseState, player, chaserModel)
			if player ~= nil then
				local playerFrame = nil
				if healthbarsHud.list:FindFirstChild(player.Name) then
					playerFrame = healthbarsHud.list[player.Name]
				elseif healthbarsHud:FindFirstChild("player") and player.Name == character.Name then
					playerFrame = healthbarsHud.player
				end
				if playerFrame ~= nil then
					local healthbar = playerFrame:WaitForChild("healthbar")
					local chaseFrame = healthbar:WaitForChild("chase")
					local secondaryChaseFrame = healthbar:WaitForChild("secondaryChase")
					local minionChaseFrame = healthbar:WaitForChild("minionChase")
					local leftHand = chaseFrame:WaitForChild("left")
					local secondaryLeftHand = secondaryChaseFrame:WaitForChild("left")
					local rightHand = chaseFrame:WaitForChild("right")
					local secondaryRightHand = secondaryChaseFrame:WaitForChild("right")
					if chaseState == "beingChased" or chaseState == "doubleChase" then
						setChaseHands(chaserModel, rightHand, leftHand)
						chaseFrame.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
						return
					elseif chaseState == "doubleChase" then
						-- never reached: "doubleChase" is already handled by the branch above
						setChaseHands(chaserModel, secondaryRightHand, secondaryLeftHand)
						secondaryChaseFrame.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
						return
					elseif chaseState == "notBeingChased" then
						chaseFrame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
						secondaryChaseFrame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
						return
					elseif chaseState == "minionBeingChased" then
						minionChaseFrame.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
						return
					elseif chaseState == "minionNotBeingChased" then
						minionChaseFrame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
					end
				end
			end
		end)
	end
	function chase.setChaseAnimations(displayPlayer, chaseFrame, secondaryChaseFrame, minionChaseFrame)
		-- rotation tweens of the shaking hands (one pair shared by the three frames)
		local rightRotationTween = nil
		local leftRotationTween = nil
		local function setChaseState(frame, idleTransparency)
			local rightHand = frame:WaitForChild("right")
			local leftHand = frame:WaitForChild("left")
			-- rest positions the hands jitter around (updated while the chase lasts)
			local rightRestPosition = rightHand.Position
			local leftRestPosition = leftHand.Position
			-- { image, position, size } of the hands before the chase changed them
			local savedRightHand = nil
			local savedLeftHand = nil
			local handsBusy = false
			local chaseStartedConnection = nil
			local chaseEndedConnection = nil
			local shakeConnection = nil
			chaseStartedConnection = frame:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
				if frame.BackgroundColor3 == Color3.fromRGB(0, 255, 0) then
					if displayPlayer:FindFirstChild("grabbed") == nil or savedRightHand == nil and savedLeftHand == nil then
						savedRightHand = {
							rightHand.Image,
							rightHand.Position,
							rightHand.Size
						}
						savedLeftHand = {
							leftHand.Image,
							leftHand.Position,
							leftHand.Size
						}
					end
					rightRestPosition = rightHand.Position
					leftRestPosition = leftHand.Position
					rightHand.ImageTransparency = 0
					leftHand.ImageTransparency = 0
					frame.Visible = true
					local rightHideTween = tweenService:Create(rightHand, flashTweenInfo, {
						ImageTransparency = 1
					})
					local leftHideTween = tweenService:Create(leftHand, flashTweenInfo, {
						ImageTransparency = 1
					})
					local rightIdleTween = tweenService:Create(rightHand, fadeTweenInfo, {
						ImageTransparency = idleTransparency
					})
					local leftIdleTween = tweenService:Create(leftHand, fadeTweenInfo, {
						ImageTransparency = idleTransparency
					})
					-- still chased after 3 s: the hands settle at their idle transparency
					task.delay(3, function()
						if frame.BackgroundColor3 ~= Color3.fromRGB(255, 0, 0) and leftIdleTween ~= nil and rightIdleTween ~= nil then
							leftIdleTween:Play()
							rightIdleTween:Play()
						end
					end)
					-- every frame while the frame is green: jitter the hands
					shakeConnection = runService.Stepped:Connect(function()
						if handsBusy == false and frame.BackgroundColor3 == Color3.fromRGB(0, 255, 0) then
							handsBusy = true
							if rightRotationTween ~= nil then
								rightRotationTween:Cancel()
								rightRotationTween = nil
							end
							if leftRotationTween ~= nil then
								leftRotationTween:Cancel()
								leftRotationTween = nil
							end
							if displayPlayer:FindFirstChild("grabbed") == nil then
								-- hands changed by somebody else (setChaseHands): put the saved ones back
								if leftHand.Image ~= savedLeftHand[1] or rightHand.Image ~= savedRightHand[1] then
									leftHand.Image = savedLeftHand[1]
									leftHand.Position = savedLeftHand[2]
									leftHand.Size = savedLeftHand[3]
									rightHand.Image = savedRightHand[1]
									rightHand.Position = savedRightHand[2]
									rightHand.Size = savedRightHand[3]
									rightRestPosition = savedRightHand[2]
									leftRestPosition = savedLeftHand[2]
								end
								rightRotationTween = tweenService:Create(rightHand, flashTweenInfo, {
									Rotation = -math.random(0, 25)
								})
								rightRotationTween:Play()
								leftRotationTween = tweenService:Create(leftHand, flashTweenInfo, {
									Rotation = math.random(0, 25)
								})
								leftRotationTween:Play()
							elseif leftHand.Image ~= grabbedLeftHandImage or rightHand ~= grabbedRightHandImage then
								-- (the second comparison pits the ImageLabel against a string, so it is
								-- always true: the grabbed look is re-applied every frame, as in the original)
								leftHand.Image = grabbedLeftHandImage
								leftHand.Size = UDim2.new(0.214, 0, 0.721, 0)
								rightHand.Image = grabbedRightHandImage
								rightHand.Size = UDim2.new(0.214, 0, 0.721, 0)
								leftHand.Rotation = 90
								rightHand.Rotation = -90
								rightRestPosition = UDim2.new(0.2, 0, 0, 0)
								leftRestPosition = UDim2.new(-0.24, 0, 0, 0)
							end
							local rightJitterX = math.random(-17, 17) / 1000
							local leftJitterX = math.random(-17, 17) / 1000
							local rightJitterY = math.random(-15, 15) / 1000
							local leftJitterY = math.random(-15, 15) / 1000
							rightHand.Position = rightRestPosition + UDim2.new(rightJitterX, 0, rightJitterY, 0)
							leftHand.Position = leftRestPosition + UDim2.new(leftJitterX, 0, leftJitterY, 0)
							task.wait(0.05)
							handsBusy = false
						end
					end)
					chaseEndedConnection = frame:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
						if frame.BackgroundColor3 == Color3.fromRGB(255, 0, 0) then
							rightHand.Position = rightRestPosition
							leftHand.Position = leftRestPosition
							disconnectConnections({
								chaseEndedConnection,
								shakeConnection
							})
							rightHideTween:Play()
							leftHideTween:Play()
							task.delay(1, function()
								frame.Visible = false
							end)
						end
					end)
				end
			end)
		end
		setChaseState(chaseFrame, 0.5)
		setChaseState(secondaryChaseFrame, 0.2)
		setChaseState(minionChaseFrame, 0.5)
	end
end

return chase
