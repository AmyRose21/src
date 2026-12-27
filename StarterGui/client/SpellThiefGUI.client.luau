local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local CollectionService = game:GetService("CollectionService")
local LocalPlayer = Players.LocalPlayer

local remotes = ReplicatedStorage:WaitForChild("remotes", 10)
local thiefRemote = remotes:WaitForChild("SpellThiefRemote", 10)
if not thiefRemote then return end

local dataStorage = require(LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("client"):WaitForChild("dataStorage"))
local playerGui = LocalPlayer:WaitForChild("PlayerGui")
local existingGui = playerGui:FindFirstChild("SpellThiefUI")
if existingGui then existingGui:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SpellThiefUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local mainFrame = Instance.new("ImageButton")
mainFrame.Name = "SpellSlot"
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 20, 35)
mainFrame.AutoButtonColor = false
mainFrame.Visible = false
mainFrame.Parent = screenGui

local uiAspectRatio = Instance.new("UIAspectRatioConstraint")
uiAspectRatio.AspectRatio = 1
uiAspectRatio.DominantAxis = Enum.DominantAxis.Width
uiAspectRatio.Parent = mainFrame

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(1, 0)
uiCorner.Parent = mainFrame

local uiStroke = Instance.new("UIStroke")
uiStroke.Color = Color3.fromRGB(255, 50, 180)
uiStroke.Thickness = 3.5
uiStroke.Parent = mainFrame

local uiScale = Instance.new("UIScale")
uiScale.Scale = 0
uiScale.Parent = mainFrame

local bloodBg = Instance.new("ImageLabel")
bloodBg.Size = UDim2.new(1.4, 0, 1.4, 0)
bloodBg.Position = UDim2.new(-0.2, 0, -0.2, 0)
bloodBg.BackgroundTransparency = 1
bloodBg.Image = "rbxassetid://9685346757"
bloodBg.ImageColor3 = Color3.fromRGB(0, 0, 0)
bloodBg.ImageTransparency = 0.4
bloodBg.ZIndex = -1
bloodBg.Parent = mainFrame

local spellIcon = Instance.new("ImageLabel")
spellIcon.Size = UDim2.new(0.7, 0, 0.7, 0)
spellIcon.Position = UDim2.new(0.15, 0, 0.15, 0)
spellIcon.BackgroundTransparency = 1
spellIcon.Parent = mainFrame

local bindContainer = Instance.new("Frame")
bindContainer.Size = UDim2.new(0.35, 0, 0.35, 0)
bindContainer.Position = UDim2.new(0.75, 0, -0.1, 0)
bindContainer.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
bindContainer.Parent = mainFrame
Instance.new("UICorner", bindContainer).CornerRadius = UDim.new(1, 0)

local bindStroke = Instance.new("UIStroke", bindContainer)
bindStroke.Color = Color3.fromRGB(0, 255, 255)
bindStroke.Thickness = 1.5

local bindText = Instance.new("TextLabel")
bindText.Size = UDim2.new(1, 0, 1, 0)
bindText.BackgroundTransparency = 1
bindText.TextColor3 = Color3.fromRGB(255, 255, 255)
bindText.Font = Enum.Font.FredokaOne
bindText.TextSize = 16
bindText.Text = "V"
bindText.Parent = bindContainer

local nameLabel = Instance.new("TextLabel")
nameLabel.Size = UDim2.new(2, 0, 0, 20)
nameLabel.Position = UDim2.new(-0.5, 0, 1.1, 0)
nameLabel.BackgroundTransparency = 1
nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
nameLabel.Font = Enum.Font.FredokaOne
nameLabel.TextSize = 14
nameLabel.TextStrokeTransparency = 0
nameLabel.Text = "STOLEN"
nameLabel.Parent = mainFrame

local chargeBadge = Instance.new("Frame")
chargeBadge.Size = UDim2.new(0.35, 0, 0.35, 0)
chargeBadge.Position = UDim2.new(-0.1, 0, -0.1, 0)
chargeBadge.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
chargeBadge.Visible = false
chargeBadge.Parent = mainFrame
Instance.new("UICorner", chargeBadge).CornerRadius = UDim.new(1, 0)

local chargeText = Instance.new("TextLabel")
chargeText.Size = UDim2.new(1, 0, 1, 0)
chargeText.BackgroundTransparency = 1
chargeText.TextColor3 = Color3.new(1, 1, 1)
chargeText.Font = Enum.Font.FredokaOne
chargeText.TextSize = 16
chargeText.Text = "x1"
chargeText.Parent = chargeBadge

local hasStoredSpell = false
local storedSpellName = ""
local tweenInfoIn = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local tweenInfoOut = TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.In)

-- [ANTI-SPAM Y LIMPIEZA]
local isCasting = false
local caosBlastCancelled = false
local activeConns = {}

local function cleanupActiveConns()
	for _, conn in ipairs(activeConns) do
		if conn and typeof(conn) == "RBXScriptConnection" and conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(activeConns)
end

-- [FUNCIÓN DE BLOQUEO VISUAL VERDE NATIVO]
local function setNativeButtonState(spellName, isActive)
	local gui = playerGui:FindFirstChild("gui")
	local hud = gui and gui:FindFirstChild("hud")
	local abilitiesHud = hud and hud:FindFirstChild("abilities")
	local abilitiesScreen = abilitiesHud and abilitiesHud:FindFirstChild("abilitiesScreen")
	if not abilitiesScreen then return end

	local pcBtn = abilitiesScreen.regular:FindFirstChild(spellName)
	local mobileBtn = abilitiesScreen.mobile:FindFirstChild(spellName)

	-- Al cambiar el atributo "active", el script nativo del juego se encarga de pintar de verde y ocultar el cooldown
	if pcBtn then 
		pcBtn:SetAttribute("active", isActive)
	end
	if mobileBtn then
		mobileBtn:SetAttribute("active", isActive)
	end

	-- Aplicar también a la interfaz del Thief si está visible
	if mainFrame.Visible then
		mainFrame.Active = not isActive
		spellIcon.ImageColor3 = isActive and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 255, 255)
		uiStroke.Color = isActive and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 180)
	end

	-- [FIX ANTI-SPAM Y VISUAL] Sincronizar el estado de casteo con el botón visual
	isCasting = isActive
end

local function playLocalSound(parentPart: BasePart?, soundId: string, volume: number, rollMin: number?, rollMax: number?, customName: string?, speed: number?)
	if not parentPart then return end
	local sfx = Instance.new("Sound")
	sfx.Name = customName or "ThiefLocalSfx"
	sfx.SoundId = soundId
	sfx.Volume = volume or 2
	sfx.RollOffMode = Enum.RollOffMode.Inverse
	sfx.RollOffMinDistance = rollMin or 15
	sfx.RollOffMaxDistance = rollMax or 10000
	sfx.PlaybackSpeed = speed or 1
	local sfxGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
	if sfxGroup then
		sfx.SoundGroup = sfxGroup
	end
	sfx.Parent = parentPart
	sfx:Play()
	Debris:AddItem(sfx, 5)
end

local function updateSlotPosition()
	local stats = playerGui:FindFirstChild("stats")
	local device = stats and stats:GetAttribute("currentActiveDevice") or "computer"
	if device == "mobile" then
		local mSize = dataStorage.requestAsset("mobileButtons", "button5", 1) or UDim2.new(0.08, 0, 0.173, 0)
		local mPos = dataStorage.requestAsset("mobileButtons", "button5", 2) or UDim2.new(0.787, 0, 0.672, 0)
		mainFrame.Size = mSize
		mainFrame.Position = mPos - UDim2.new(0, 0, 0.15, 0)
		bindContainer.Visible = false
	else
		local pcSize = dataStorage.requestAsset("abilityPositions", 5, 1) or UDim2.new(0.082, 0, 0.137, 0)
		local pcPos = dataStorage.requestAsset("abilityPositions", 5, 2) or UDim2.new(0.87, 0, 0.55, 0)
		mainFrame.Size = UDim2.new(pcSize.X.Scale * 0.85, 0, pcSize.Y.Scale * 0.85, 0)
		mainFrame.Position = pcPos
		bindContainer.Visible = true
		if device == "xbox" or device == "playstation" then
			bindText.Text = "^"
		else
			bindText.Text = "V"
		end
	end
end

task.spawn(function()
	local gui = playerGui:WaitForChild("gui", 10)
	local hud = gui and gui:WaitForChild("hud", 5)
	local abilities = hud and hud:WaitForChild("abilities", 5)
	if abilities then
		abilities:GetPropertyChangedSignal("Visible"):Connect(function()
			screenGui.Enabled = abilities.Visible
		end)
	end
end)

local SPELL_ICONS = {
	["speedBoost"] = 11112625709,
	["spinSlash"] = 18426815197,
	["grandSlam"] = 11112471440,
	["overheal"] = 13841100489,
	["slide"] = 11133717709,
	["dropDash"] = 18426815197,
	["peelOut"] = 18520324476,
	["fireTornado"] = 18927463561,
	["heatWave"] = 134171392550921,
	["armCannon"] = 11112394959,
	["homingAttack"] = 18520250528,
	["punch"] = 11112471440,
	["block"] = 12896808037,
	["shield"] = 11112672063,
	["shieldShare"] = 13400930988,
	["barrier"] = 18927463663,
	["speedRadius"] = 18927463215,
	["flashbang"] = 16652740464,
	["sensors"] = 11131994651,
	["remoteTrap"] = 119392146848682,
	["grapple"] = 18207109514,
	["orb"] = 18927463351,
	["zapper"] = 110764033166108,
	["hammerThrow"] = 11112324255,
	["fly"] = 101446657645120,
	["push"] = 18207109317,
	["selfDestruct"] = 95555584993626,
	["caosSpear"] = 18927463351,
	["caosBlast"] = 95555584993626,
	["ringBlade"] = 11112462748
}

local function showSpellSlot(spellName, iconId, charges)
	hasStoredSpell = true
	storedSpellName = spellName
	local realIconId = SPELL_ICONS[spellName] or iconId or 18520250528
	spellIcon.Image = "rbxassetid://" .. tostring(realIconId)
	if charges and charges > 1 then
		nameLabel.Text = string.upper(spellName)
		chargeBadge.Visible = true
		chargeText.Text = "x" .. tostring(charges)
	else
		nameLabel.Text = string.upper(spellName)
		chargeBadge.Visible = false
	end
	updateSlotPosition()
	mainFrame.Visible = true
	TweenService:Create(uiScale, tweenInfoIn, {Scale = 1}):Play()
end

local function updateSpellCharges(newCharges)
	if newCharges and newCharges > 1 then
		chargeBadge.Visible = true
		chargeText.Text = "x" .. tostring(newCharges)
		chargeBadge.Size = UDim2.new(0.45, 0, 0.45, 0)
		TweenService:Create(chargeBadge, TweenInfo.new(0.3), {Size = UDim2.new(0.35, 0, 0.35, 0)}):Play()
	else
		chargeBadge.Visible = false
	end
end

local function hideSpellSlot()
	hasStoredSpell = false
	storedSpellName = ""
	local hideTween = TweenService:Create(uiScale, tweenInfoOut, {Scale = 0})
	hideTween:Play()
	hideTween.Completed:Connect(function()
		if not hasStoredSpell then
			mainFrame.Visible = false
			spellIcon.Image = ""
		end
	end)
end

local function restoreCameraState()
	LocalPlayer:GetMouse().Icon = ""
	LocalPlayer:SetAttribute("IsAimingSpell", nil)
	local cameraModule = require(LocalPlayer.PlayerGui:WaitForChild("client"):WaitForChild("secondary"):WaitForChild("camera"))
	if cameraModule then
		cameraModule.deactivateLookAtMouse()
		cameraModule.deactivateShiftLock()
	end
end

local function playLocalAbilityEffects(spellName)
	local char = LocalPlayer.Character
	if not char then return false end
	local hum = char:FindFirstChild("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp then return false end
	local animator = hum:FindFirstChild("Animator") or Instance.new("Animator", hum)
	local stats = LocalPlayer.PlayerGui:FindFirstChild("stats")
	local device = stats and stats:GetAttribute("currentActiveDevice") or "computer"

	local function playAnim(assetName, speed, looped)
		local animId = dataStorage.requestAsset("abilityAnimations", assetName)
		if not animId and assetName == "shadowJump" then animId = 129579871523008 end
		if not animId and assetName == "sonicExeSpindash" then animId = 79108798189399 end
		if not animId and assetName == "metalsonicPush" then animId = 115727097178990 end
		if not animId and assetName == "metalSonicGrappleIdle" then animId = 100358500084731 end
		if animId then
			local anim = Instance.new("Animation")
			anim.AnimationId = "rbxassetid://" .. tostring(animId)
			local track = animator:LoadAnimation(anim)
			if looped then track.Looped = true end
			track:Play(0.1, nil, speed or 1)
			return track
		end
		return nil
	end

	local function createDash(speed, duration)
		local lv = Instance.new("LinearVelocity")
		lv.Attachment0 = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
		lv.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		lv.MaxAxesForce = Vector3.new(100000, 0, 100000)
		lv.VectorVelocity = hrp.CFrame.LookVector * speed
		lv.Parent = hrp
		Debris:AddItem(lv, duration)
		return lv
	end

	local spellResponses = {
		["push"] = function()
			local pushTrack = playAnim("metalsonicPush", 3, true)
			if stats then
				stats:SetAttribute("canJump", false)
				stats:SetAttribute("muteFootstepSounds", true)
			end
			playLocalSound(hrp, "rbxassetid://8741569477", 0.8, 25, 10000, "Thief_PushBoost", 1)
			local loopSound = Instance.new("Sound")
			loopSound.Name = "Thief_PushRocket"
			loopSound.SoundId = "rbxassetid://4454997815"
			loopSound.Volume = 1
			loopSound.RollOffMinDistance = 10
			loopSound.RollOffMaxDistance = 10000
			loopSound.RollOffMode = Enum.RollOffMode.Inverse
			loopSound.Looped = true
			local sfxGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
			if sfxGroup then loopSound.SoundGroup = sfxGroup end
			loopSound.Parent = hrp
			loopSound:Play()
			Debris:AddItem(loopSound, 3)

			local lv = Instance.new("LinearVelocity")
			lv.Name = "pushBoost"
			lv.Attachment0 = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
			lv.ForceLimitMode = Enum.ForceLimitMode.PerAxis
			lv.MaxAxesForce = Vector3.new(50000, 0, 50000)
			lv.Parent = hrp
			local function updatePushVel()
				if hum.MoveDirection.Magnitude > 0 then
					lv.VectorVelocity = hum.MoveDirection * 55
				else
					lv.VectorVelocity = hrp.CFrame.LookVector * 55
				end
			end
			updatePushVel()
			local steerConn
			steerConn = RunService.RenderStepped:Connect(function()
				if not lv or not lv.Parent then
					if steerConn then steerConn:Disconnect() end
					return
				end
				updatePushVel()
			end)
			task.delay(3, function()
				if steerConn then steerConn:Disconnect() end
				if pushTrack then pushTrack:Stop(0.2) end
				if stats then
					stats:SetAttribute("canJump", true)
					stats:SetAttribute("muteFootstepSounds", false)
				end
				if loopSound then loopSound:Destroy() end
				if lv then lv:Destroy() end
				setNativeButtonState("push", false)
				thiefRemote:FireServer("ApplyCustomCooldown", "push")
			end)
			return true
		end,
		["selfDestruct"] = function()
			task.delay(0.1, function()
				setNativeButtonState("selfDestruct", false)
				thiefRemote:FireServer("ApplyCustomCooldown", "selfDestruct")
			end)
			return false
		end,
		["caosSpear"] = function()
			local function setButtonState(isActive) setNativeButtonState("caosSpear", isActive) end
			setButtonState(true)

			local isCancelled = false
			local hasFired = false
			local stats = LocalPlayer.PlayerGui:FindFirstChild("stats")
			local device = stats and stats:GetAttribute("currentActiveDevice") or "computer"

			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChild("Humanoid")
			local animator = hum and (hum:FindFirstChild("Animator") or Instance.new("Animator", hum))
			local aimTrack = nil
			if animator then
				local aimAnim = Instance.new("Animation")
				aimAnim.AnimationId = "rbxassetid://111029729162534"
				aimTrack = animator:LoadAnimation(aimAnim)
				aimTrack:Play(0.2)
			end

			local aimGui = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
			aimGui.Name = "ThiefCaosSpearPrompt"

			local infoText = Instance.new("TextLabel", aimGui)
			infoText.Size = UDim2.new(1, 0, 0, 40)
			infoText.Position = UDim2.new(0, 0, 0.65, 0)
			infoText.BackgroundTransparency = 1
			infoText.Font = Enum.Font.FredokaOne
			infoText.TextSize = 24
			infoText.TextColor3 = Color3.new(1, 1, 0)
			infoText.TextStrokeTransparency = 0
			infoText.Text = (device == "mobile") and "READY! TAP SCREEN TO SHOOT!" or "READY! CLICK/RT TO SHOOT!"

			local cancelText = Instance.new("TextLabel", aimGui)
			cancelText.Size = UDim2.new(1, 0, 0, 30)
			cancelText.Position = UDim2.new(0, 0, 0.72, 0)
			cancelText.BackgroundTransparency = 1
			cancelText.Font = Enum.Font.FredokaOne
			cancelText.TextSize = 18
			cancelText.TextColor3 = Color3.fromRGB(255, 100, 100)
			cancelText.TextStrokeTransparency = 0
			cancelText.Text = (device == "mobile") and "USE JUMP TO CANCEL" or "PRESS Q / B TO CANCEL"

			local function doCancel()
				if isCancelled or hasFired then return end
				isCancelled = true
				if aimGui then aimGui:Destroy() end
				if aimTrack then aimTrack:Stop(0.2) end
				restoreCameraState()

				setButtonState(false)
				thiefRemote:FireServer("ApplyCustomCooldown", "caosSpear")
			end

			local cancelConn, mobileCancelConn
			cancelConn = UserInputService.InputBegan:Connect(function(input, gpe)
				if gpe then return end
				if input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonB then
					doCancel()
					if cancelConn then cancelConn:Disconnect() end
				end
			end)

			local touchGui = LocalPlayer.PlayerGui:FindFirstChild("TouchGui")
			local jumpButton = touchGui and touchGui:FindFirstChild("TouchControlFrame") and touchGui.TouchControlFrame:FindFirstChild("JumpButton")
			if jumpButton and device == "mobile" then
				mobileCancelConn = jumpButton.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
						doCancel()
						if mobileCancelConn then mobileCancelConn:Disconnect() end
					end
				end)
			end

			LocalPlayer:GetMouse().Icon = "rbxassetid://11684121219"
			LocalPlayer:SetAttribute("IsAimingSpell", "caosSpear")

			local cameraModule = require(LocalPlayer.PlayerGui:WaitForChild("client"):WaitForChild("secondary"):WaitForChild("camera"))
			if device == "computer" then cameraModule.activateLookAtMouse() else cameraModule.activateShiftLock() end

			local shootConn, mobileShootConn
			local function doShoot()
				if hasFired or isCancelled then return end
				hasFired = true
				if shootConn then shootConn:Disconnect() end
				if mobileShootConn then mobileShootConn:Disconnect() end
				if cancelConn then cancelConn:Disconnect() end
				if mobileCancelConn then mobileCancelConn:Disconnect() end
				if aimGui then aimGui:Destroy() end
				if aimTrack then aimTrack:Stop(0.1) end

				restoreCameraState()

				local mouse = LocalPlayer:GetMouse()
				local ray = (device == "mobile") and Ray.new(workspace.CurrentCamera.CFrame.Position, workspace.CurrentCamera.CFrame.LookVector) or mouse.UnitRay

				local rayParams = RaycastParams.new()
				rayParams.FilterType = Enum.RaycastFilterType.Exclude
				local excludeList = {char}
				for _, m in pairs(CollectionService:GetTagged("morphed")) do
					if not m:HasTag("exe") and not m:HasTag("decoy") then table.insert(excludeList, m) end
				end
				rayParams.FilterDescendantsInstances = excludeList

				local dir = ray.Direction * 1000
				local result = workspace:Raycast(ray.Origin, dir, rayParams)
				local targetPos = result and result.Position or (ray.Origin + dir)

				setButtonState(false)
				thiefRemote:FireServer("ApplyCustomCooldown", "caosSpear")
				thiefRemote:FireServer("CastStoredSpell", targetPos, "caosSpearShoot")

				task.spawn(function()
					for i = 1, 3 do
						if animator then
							local anim = Instance.new("Animation")
							anim.AnimationId = "rbxassetid://140148655270929"
							local track = animator:LoadAnimation(anim)
							track:Play(0.1, nil, 2.0)
						end
						task.wait(0.2)
					end
				end)
			end

			shootConn = UserInputService.InputBegan:Connect(function(input, gpe)
				if gpe then return end
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2 then
					doShoot()
				end
			end)

			if device == "mobile" then
				mobileShootConn = UserInputService.TouchTap:Connect(function()
					doShoot()
				end)
			end

			return true
		end,
		["caosBlast"] = function()
			local function setButtonState(isActive) setNativeButtonState("caosBlast", isActive) end
			setButtonState(true)

			local castChar = LocalPlayer.Character
			caosBlastCancelled = false

			thiefRemote:FireServer("CastStoredSpell", nil, "caosBlast")

			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChild("Humanoid")
			local animator = hum and (hum:FindFirstChild("Animator") or Instance.new("Animator", hum))
			local chargeTrack
			if animator then
				local chargeAnim = Instance.new("Animation")
				chargeAnim.AnimationId = "rbxassetid://111029729162534"
				chargeTrack = animator:LoadAnimation(chargeAnim)
				chargeTrack:Play(0.2)
			end

			task.delay(2.2, function()
				if chargeTrack then chargeTrack:Stop(0.2) end

				-- [FIX] Si el servidor cancelo el blast (aturdido/muerto/destruido
				-- durante la carga), NO se aplica el cooldown de 35s ni la
				-- animacion de explosion de una carga que nunca ocurrio
				local currentChar = LocalPlayer.Character
				local wasCancelled = caosBlastCancelled
					or not currentChar
					or currentChar ~= castChar
					or currentChar:HasTag("dead")
					or currentChar:HasTag("downed")
					or currentChar:HasTag("stunned")

				if wasCancelled then
					setButtonState(false)
					return
				end

				if animator then
					local blastAnim = Instance.new("Animation")
					blastAnim.AnimationId = "rbxassetid://140148655270929"
					local track = animator:LoadAnimation(blastAnim)
					track:Play(0.1, nil, 1.5)
				end

				setButtonState(false)
				thiefRemote:FireServer("ApplyCustomCooldown", "caosBlast")
			end)

			return true
		end,

		["spinSlash"] = function()
			if stats then stats:SetAttribute("canMove", false) end
			hrp.CFrame = hrp.CFrame + Vector3.new(0, 4, 0)
			local startupTrack = playAnim("shadowJump")

			local targetPart = nil
			local minDst = 150
			for _, target in ipairs(CollectionService:GetTagged("exe")) do
				if target and target:IsA("Model") and target ~= char then
					local targetHrp = target:FindFirstChild("HumanoidRootPart")
					local targetHum = target:FindFirstChild("Humanoid")
					if targetHrp and targetHum and targetHum.Health > 0 and not target:HasTag("dead") and not target:HasTag("stunned") then
						local dist = (targetHrp.Position - hrp.Position).Magnitude
						if dist < minDst then
							minDst = dist
							targetPart = targetHrp
						end
					end
				end
			end

			local homingSpeed = 220
			local manualDashDirection = workspace.CurrentCamera.CFrame.LookVector.Unit

			local dashLv = Instance.new("LinearVelocity")
			dashLv.Attachment0 = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
			dashLv.ForceLimitMode = Enum.ForceLimitMode.Magnitude
			dashLv.MaxForce = 100000
			dashLv.Parent = hrp

			local hasHit = false
			local renderConn
			local overlapParams = OverlapParams.new()
			overlapParams.FilterType = Enum.RaycastFilterType.Exclude
			overlapParams.FilterDescendantsInstances = {char}

			renderConn = RunService.Heartbeat:Connect(function(dt)
				if hasHit or not dashLv.Parent then
					if renderConn then renderConn:Disconnect() end
					return
				end

				local hitboxes = workspace:GetPartBoundsInRadius(hrp.Position, 7, overlapParams)
				for _, part in ipairs(hitboxes) do
					local model = part.Parent
					if model and model:IsA("Model") and (model:HasTag("exe") or model:HasTag("decoy")) and not model:HasTag("dead") then
						hasHit = true
						dashLv:Destroy()

						thiefRemote:FireServer("CastStoredSpell", model, "spinSlashHit")

						hrp.AssemblyLinearVelocity = Vector3.zero
						local spinTrack = playAnim("sonicExeSpindash", 2.8, true)

						local lockConn
						lockConn = RunService.Heartbeat:Connect(function()
							if hrp and model and model.PrimaryPart then
								local dir = (model.PrimaryPart.Position - hrp.Position)
								hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + Vector3.new(dir.X, 0, dir.Z))
								hrp.AssemblyLinearVelocity = Vector3.zero
							end
						end)

						task.delay(1.2, function()
							if lockConn then lockConn:Disconnect() end
							if spinTrack then spinTrack:Stop(0.1) end
							if stats then stats:SetAttribute("canMove", true) end
							hrp.AssemblyLinearVelocity = (-hrp.CFrame.LookVector * 55) + Vector3.new(0, 30, 0)
							setNativeButtonState("spinSlash", false)
							thiefRemote:FireServer("ApplyCustomCooldown", "spinSlash")
						end)
						return
					end
				end

				if targetPart and targetPart.Parent then
					local direction = (targetPart.Position - hrp.Position).Unit
					dashLv.VectorVelocity = direction * homingSpeed
					hrp.CFrame = CFrame.lookAt(hrp.Position, targetPart.Position)
				else
					dashLv.VectorVelocity = manualDashDirection * homingSpeed
					hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + manualDashDirection)
				end
			end)

			Debris:AddItem(dashLv, 0.6)
			task.delay(0.6, function()
				if renderConn then renderConn:Disconnect() end
				if not hasHit then
					if startupTrack then startupTrack:Stop(0.1) end
					if stats then stats:SetAttribute("canMove", true) end
					setNativeButtonState("spinSlash", false)
					thiefRemote:FireServer("ApplyCustomCooldown", "spinSlash")
				end
			end)
			return true
		end,

		["grandSlam"] = function()
			local targetModel = nil
			local minDst = 100
			for _, target in ipairs(CollectionService:GetTagged("exe")) do
				if target and target:IsA("Model") and target ~= char and not target:HasTag("dead") then
					local tHrp = target:FindFirstChild("HumanoidRootPart")
					if tHrp then
						local dist = (tHrp.Position - hrp.Position).Magnitude
						if dist < minDst then
							minDst = dist
							targetModel = target
						end
					end
				end
			end

			if not targetModel then 
				setNativeButtonState("grandSlam", false)
				thiefRemote:FireServer("ApplyCustomCooldown", "grandSlam")
				return false 
			end

			if stats then stats:SetAttribute("canMove", false) end
			local targetHrp = targetModel:FindFirstChild("HumanoidRootPart")

			hrp.CFrame = CFrame.lookAt(targetHrp.Position + Vector3.new(0, 35, 0), targetHrp.Position)
			hrp.AssemblyLinearVelocity = Vector3.zero

			playLocalSound(hrp, "rbxassetid://130390977008468", 2.5, 15, 200, "GrandSlamTeleport")
			local jumpTrack = playAnim("shadowJump", 1.5)

			local floatLv = Instance.new("LinearVelocity")
			floatLv.Attachment0 = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
			floatLv.MaxAxesForce = Vector3.new(100000, 100000, 100000)
			floatLv.VectorVelocity = Vector3.zero
			floatLv.Parent = hrp

			thiefRemote:FireServer("CastStoredSpell", targetModel, "grandSlamPrep")

			task.delay(0.5, function()
				if jumpTrack then jumpTrack:Stop(0.1) end
				floatLv:Destroy()

				local smashTrack = playAnim("amyHammerAttack", 2.5)
				playLocalSound(hrp, "rbxassetid://89334943746523", 2)

				local dropLv = Instance.new("LinearVelocity")
				dropLv.Attachment0 = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
				dropLv.MaxAxesForce = Vector3.new(100000, 100000, 100000)
				dropLv.VectorVelocity = Vector3.new(0, -350, 0)
				dropLv.Parent = hrp

				task.delay(0.15, function()
					dropLv:Destroy()
					if smashTrack then smashTrack:Stop(0.2) end
					if stats then stats:SetAttribute("canMove", true) end

					thiefRemote:FireServer("CastStoredSpell", targetModel, "grandSlamHit")

					local shortcuts = require(LocalPlayer.PlayerGui.client.secondary.clientReplication.shortcuts)
					shortcuts.shakeScreen(10, 20, 30)
					setNativeButtonState("grandSlam", false)
					thiefRemote:FireServer("ApplyCustomCooldown", "grandSlam")
				end)
			end)

			return true
		end,

		["grapple"] = function()
			if stats then
				stats:SetAttribute("canJump", false)
				stats:SetAttribute("canRun", false)
			end
			local idleTrack = playAnim("metalSonicGrappleIdle", 1, true)
			thiefRemote:FireServer("CastStoredSpell", nil, "grappleEquip")
			local isCancelled = false
			local hasFired = false
			local aimGui = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
			aimGui.Name = "ThiefGrapplePrompt"
			local infoText = Instance.new("TextLabel", aimGui)
			infoText.Size = UDim2.new(1, 0, 0, 40)
			infoText.Position = UDim2.new(0, 0, 0.65, 0)
			infoText.BackgroundTransparency = 1
			infoText.Font = Enum.Font.FredokaOne
			infoText.TextSize = 24
			infoText.TextColor3 = Color3.new(0.5, 0.8, 1)
			infoText.TextStrokeTransparency = 0
			infoText.Text = (device == "mobile") and "READY! TAP SCREEN TO SHOOT!" or "READY! CLICK/RT TO SHOOT!"
			local cancelText = Instance.new("TextLabel", aimGui)
			cancelText.Size = UDim2.new(1, 0, 0, 30)
			cancelText.Position = UDim2.new(0, 0, 0.72, 0)
			cancelText.BackgroundTransparency = 1
			cancelText.Font = Enum.Font.FredokaOne
			cancelText.TextSize = 18
			cancelText.TextColor3 = Color3.fromRGB(255, 100, 100)
			cancelText.TextStrokeTransparency = 0
			cancelText.Text = (device == "mobile") and "USE JUMP TO CANCEL" or "PRESS Q / B TO CANCEL"

			local function doCancel()
				if isCancelled or hasFired then return end
				isCancelled = true
				if idleTrack then idleTrack:Stop(0.1) end
				if aimGui then aimGui:Destroy() end
				restoreCameraState()
				if stats then stats:SetAttribute("canJump", true); stats:SetAttribute("canRun", true) end
				thiefRemote:FireServer("CastStoredSpell", nil, "grappleCancel")
				setNativeButtonState("grapple", false)
				thiefRemote:FireServer("ApplyCustomCooldown", "grapple")
			end
			local cancelConn, mobileCancelConn
			cancelConn = UserInputService.InputBegan:Connect(function(input, gpe)
				if gpe then return end
				if input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonB then
					doCancel()
					if cancelConn then cancelConn:Disconnect() end
				end
			end)
			local touchGui = LocalPlayer.PlayerGui:FindFirstChild("TouchGui")
			local jumpButton = touchGui and touchGui:FindFirstChild("TouchControlFrame") and touchGui.TouchControlFrame:FindFirstChild("JumpButton")
			if jumpButton and device == "mobile" then
				mobileCancelConn = jumpButton.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
						doCancel()
						if mobileCancelConn then mobileCancelConn:Disconnect() end
					end
				end)
			end

			LocalPlayer:GetMouse().Icon = "rbxassetid://11684121219"
			LocalPlayer:SetAttribute("IsAimingSpell", "grapple")
			local cameraModule = require(LocalPlayer.PlayerGui:WaitForChild("client"):WaitForChild("secondary"):WaitForChild("camera"))
			if device == "computer" then cameraModule.activateLookAtMouse() else cameraModule.activateShiftLock() end

			local shootConn, mobileShootConn
			local function doShoot()
				if hasFired or isCancelled then return end
				hasFired = true
				if shootConn then shootConn:Disconnect() end
				if mobileShootConn then mobileShootConn:Disconnect() end
				if cancelConn then cancelConn:Disconnect() end
				if mobileCancelConn then mobileCancelConn:Disconnect() end
				if aimGui then aimGui:Destroy() end

				local shootAnim = playAnim("tailsCannonShoot")
				local mouse = LocalPlayer:GetMouse()
				local ray = (device == "mobile") and Ray.new(workspace.CurrentCamera.CFrame.Position, workspace.CurrentCamera.CFrame.LookVector) or mouse.UnitRay
				local rayParams = RaycastParams.new()
				rayParams.FilterType = Enum.RaycastFilterType.Exclude
				local excludeList = {char}
				for _, m in pairs(CollectionService:GetTagged("morphed")) do
					if not m:HasTag("exe") and not m:HasTag("decoy") then table.insert(excludeList, m) end
				end
				rayParams.FilterDescendantsInstances = excludeList
				local dir = ray.Direction * 100
				local origin = hrp.Position
				local result = workspace:Raycast(ray.Origin, dir, rayParams)
				local targetPos = result and result.Position or (ray.Origin + dir)

				local hitChar = nil
				if result and result.Instance then
					local possibleChar = result.Instance:FindFirstAncestorWhichIsA("Model")
					while possibleChar and possibleChar ~= workspace do
						if CollectionService:HasTag(possibleChar, "exe") or CollectionService:HasTag(possibleChar, "decoy") then
							hitChar = possibleChar
							break
						end
						possibleChar = possibleChar.Parent and possibleChar.Parent:FindFirstAncestorWhichIsA("Model")
					end
				end

				thiefRemote:FireServer("CastStoredSpell", targetPos, "grappleShoot", hitChar)
				if hitChar then
					local struggleAnim = Instance.new("Animation")
					struggleAnim.AnimationId = "rbxassetid://129905384227419"
					local struggleTrack = animator:LoadAnimation(struggleAnim)
					struggleTrack:Play(0.1)
					task.delay(2, function() struggleTrack:Stop(0.2) end)
				end
				task.delay(0.5, function()
					if idleTrack then idleTrack:Stop(0.1) end
					restoreCameraState()
					if stats then stats:SetAttribute("canJump", true); stats:SetAttribute("canRun", true) end
					setNativeButtonState("grapple", false)
					thiefRemote:FireServer("ApplyCustomCooldown", "grapple")
				end)
			end

			shootConn = UserInputService.InputBegan:Connect(function(input, gpe)
				if gpe then return end
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2 then
					doShoot()
				end
			end)
			if device == "mobile" then
				mobileShootConn = UserInputService.TouchTap:Connect(function()
					doShoot()
				end)
			end
			return true
		end,
		["speedBoost"] = function()
			local boostTrack = playAnim("creamBoosted")
			createDash(100, 0.3)
			task.delay(0.3, function() if boostTrack then boostTrack:Stop(0.2) end end)
			return false
		end,
		["overheal"] = function()
			local healTrack = playAnim("creamHeal", 1, true)
			if stats then
				stats:SetAttribute("canJump", false)
				stats:SetAttribute("canMove", false)
			end
			local cleaned = false
			local function doCleanup()
				if cleaned then return end
				cleaned = true
				if healTrack then healTrack:Stop(0.2) end
				if stats then
					stats:SetAttribute("canJump", true)
					stats:SetAttribute("canMove", true)
				end
			end
			local cleanupConn
			cleanupConn = CollectionService:GetInstanceRemovedSignal("spellThiefHealing"):Connect(function(removedChar)
				if removedChar == char then
					doCleanup()
					if cleanupConn then cleanupConn:Disconnect() end
				end
			end)
			task.delay(7.5, function() doCleanup() if cleanupConn then cleanupConn:Disconnect() end end)
			return false
		end,
		["slide"] = function()
			local slideTrack = playAnim("rougeSlide")
			local lv = createDash(85, 0.8)
			local steerConn
			steerConn = RunService.RenderStepped:Connect(function()
				if not hrp or not hrp.Parent or not lv or not lv.Parent then
					if steerConn then steerConn:Disconnect() end
					return
				end
				if hum.MoveDirection.Magnitude > 0.1 then
					lv.VectorVelocity = hum.MoveDirection * 85
					hrp.CFrame = hrp.CFrame:Lerp(CFrame.lookAt(hrp.Position, hrp.Position + hum.MoveDirection), 0.5)
				else
					lv.VectorVelocity = hrp.CFrame.LookVector * 85
				end
			end)
			task.delay(0.8, function()
				if steerConn then steerConn:Disconnect() end
				if slideTrack then slideTrack:Stop(0.1) end
				playAnim("rougeSlideUp")
			end)
			return false
		end,
		["dropDash"] = function()
			local dropDashTrack = playAnim("sonicExeSpindash")
			local abilitiesRemote = game:GetService("ReplicatedStorage").remotes.abilities

			abilitiesRemote:FireServer("sonicDropDashStart")

			local trailAtt0 = Instance.new("Attachment", hrp)
			trailAtt0.Position = Vector3.new(0, 0.5, 0)
			local trailAtt1 = Instance.new("Attachment", hrp)
			trailAtt1.Position = Vector3.new(0, -0.5, 0)

			local trail = Instance.new("Trail", hrp)
			trail.Name = "ThiefSonicTrail"
			trail.Attachment0 = trailAtt0
			trail.Attachment1 = trailAtt1
			trail.Color = ColorSequence.new(Color3.fromRGB(0, 255, 255))
			trail.Lifetime = 0.4
			trail.Enabled = true

			local light = Instance.new("PointLight", hrp)
			light.Name = "ThiefSonicLight"
			light.Color = Color3.fromRGB(0, 255, 255)
			light.Range = 15
			light.Brightness = 3
			light.Enabled = true

			if stats then stats:SetAttribute("muteFootstepSounds", true) end

			local isRolling = true
			local isBouncing = false
			local hasLanded = false
			local isJumping = false
			local lastYVelocity = 0
			local isFadingMesh = false

			local startTime = tick()
			local MAX_SPEED = 65
			local currentScalarSpeed = 20
			local ACCELERATION = 43.3
			local TURN_DECEL = 45
			local MIN_DRIFT_SPEED = 25
			local TRACTION = 4.5
			local hitCount = 0

			local rayParams = RaycastParams.new()
			rayParams.FilterType = Enum.RaycastFilterType.Exclude
			rayParams.FilterDescendantsInstances = {char}

			local function GetSlopeData()
				local downRay = workspace:Raycast(hrp.Position, Vector3.new(0, -6, 0), rayParams)
				if downRay then
					local surfaceNormal = downRay.Normal
					local forwardVector = hrp.CFrame.LookVector
					local rightVector = forwardVector:Cross(surfaceNormal)
					local slopeForward = surfaceNormal:Cross(rightVector)
					return slopeForward, surfaceNormal, downRay.Distance
				end
				local camDir = workspace.CurrentCamera.CFrame.LookVector
				camDir = Vector3.new(camDir.X, 0, camDir.Z).Unit
				return camDir, nil, nil
			end

			local currentVelocityVector = hrp.CFrame.LookVector * currentScalarSpeed

			local bodyVel = Instance.new("LinearVelocity")
			bodyVel.Name = "ThiefDropDashVel"
			bodyVel.Attachment0 = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
			bodyVel.ForceLimitMode = Enum.ForceLimitMode.PerAxis
			bodyVel.MaxAxesForce = Vector3.new(0, 0, 0)
			bodyVel.Parent = hrp

			local _, normal, dist = GetSlopeData()
			if (normal ~= nil) or (dist and dist < 5) then
				isJumping = true
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
				hrp.CFrame = hrp.CFrame + Vector3.new(0, 1, 0)
				currentVelocityVector = hrp.CFrame.LookVector * MAX_SPEED
				hrp.AssemblyLinearVelocity = Vector3.new(currentVelocityVector.X, 60, currentVelocityVector.Z)
				task.delay(0.35, function() isJumping = false end)
			else
				currentVelocityVector = hrp.CFrame.LookVector * MAX_SPEED
			end

			local jumpConnection, physicsConnection

			local function cancelDropDash()
				if not isRolling then return end
				isRolling = false
				if physicsConnection then physicsConnection:Disconnect() end
				if jumpConnection then jumpConnection:Disconnect() end
				if bodyVel then bodyVel:Destroy() end
				if trail then trail:Destroy() end
				if light then light:Destroy() end
				if trailAtt0 then trailAtt0:Destroy() end
				if trailAtt1 then trailAtt1:Destroy() end
				if dropDashTrack then dropDashTrack:Stop(0.2) end
				if stats then stats:SetAttribute("muteFootstepSounds", false) end
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default

				abilitiesRemote:FireServer("sonicDropDashEnd")
				setNativeButtonState("dropDash", false)
				thiefRemote:FireServer("ApplyCustomCooldown", "dropDash")
			end

			jumpConnection = UserInputService.JumpRequest:Connect(function()
				if isRolling and hasLanded then
					local _, jNormal, jDist = GetSlopeData()
					if (jNormal or (jDist and jDist < 6)) and not isJumping then
						isJumping = true
						hrp.AssemblyLinearVelocity = Vector3.new(currentVelocityVector.X, 70, currentVelocityVector.Z)
						if bodyVel then bodyVel.MaxAxesForce = Vector3.new(0, 0, 0) end
						task.delay(0.3, function() isJumping = false end)
					end
				end
			end)

			physicsConnection = RunService.Heartbeat:Connect(function(dt)
				if not isRolling or not char.Parent or hum.Health <= 0 or char:HasTag("stunned") then
					cancelDropDash()
					return
				end

				local elapsedTime = tick() - startTime

				if hasLanded and elapsedTime > 6 and not isFadingMesh then
					isFadingMesh = true
					abilitiesRemote:FireServer("sonicDropDashFade")
				end

				if hasLanded and elapsedTime > 7 then
					cancelDropDash()
					return
				end

				UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
				local slopeDir, surfaceNormal, distToGround = GetSlopeData()
				local camLook = workspace.CurrentCamera.CFrame.LookVector
				local lookDir = Vector3.new(camLook.X, 0, camLook.Z).Unit

				local isGrounded = (surfaceNormal ~= nil) and (distToGround and distToGround < 4)
				if hrp.AssemblyLinearVelocity.Y < 0 then
					lastYVelocity = hrp.AssemblyLinearVelocity.Y
				end

				if not hasLanded then
					if hrp.AssemblyLinearVelocity.Y > 5 then
						if bodyVel then bodyVel.MaxAxesForce = Vector3.new(0, 0, 0) end
						local targetCFrame = CFrame.lookAt(hrp.Position, hrp.Position + lookDir)
						hrp.CFrame = hrp.CFrame:Lerp(targetCFrame, 0.5)
						currentVelocityVector = hrp.AssemblyLinearVelocity * Vector3.new(1,0,1)
						return
					end

					if isGrounded and not isJumping then
						if lastYVelocity < -40 then
							local bouncePower = math.abs(lastYVelocity) * 0.35
							hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, bouncePower, hrp.AssemblyLinearVelocity.Z)
							playLocalSound(hrp, "rbxassetid://89334943746523", 2, 15, 150, "Thief_DropDash", 1)
							lastYVelocity = 0
							return
						else
							hasLanded = true
							startTime = tick()
							if bodyVel then bodyVel.MaxAxesForce = Vector3.new(100000, 0, 100000) end
							local landVel = hrp.AssemblyLinearVelocity * Vector3.new(1,0,1)
							if landVel.Magnitude > 20 then
								currentVelocityVector = landVel
								currentScalarSpeed = landVel.Magnitude
							else
								currentVelocityVector = lookDir * currentScalarSpeed
							end
						end
					else
						if bodyVel then bodyVel.MaxAxesForce = Vector3.new(0, 0, 0) end
						local targetCFrame = CFrame.lookAt(hrp.Position, hrp.Position + lookDir)
						hrp.CFrame = hrp.CFrame:Lerp(targetCFrame, 0.5)
						return
					end
				end

				if isBouncing and bodyVel then
					bodyVel.MaxAxesForce = Vector3.new(100000, 0, 100000)
					return
				end

				local moveDirNorm = currentVelocityVector.Unit
				if moveDirNorm.Magnitude == 0 then moveDirNorm = hrp.CFrame.LookVector end
				local hitRay = workspace:Raycast(hrp.Position, moveDirNorm * 3.5, rayParams)

				if hitRay and hitRay.Instance and not isBouncing then
					local targetModel = hitRay.Instance:FindFirstAncestorOfClass("Model")
					if targetModel and targetModel:FindFirstChild("Humanoid") and targetModel ~= char then
						if targetModel:HasTag("exe") or targetModel:HasTag("minion") or targetModel:HasTag("decoy") then
							hitCount = hitCount + 1
							isBouncing = true
							abilitiesRemote:FireServer("sonicDropDashHit", targetModel)

							if hitCount >= 3 then
								if bodyVel then bodyVel:Destroy() bodyVel = nil end
								hrp.Velocity = (moveDirNorm * -60) + Vector3.new(0, 35, 0)
								cancelDropDash()
								return
							else
								if bodyVel then
									bodyVel.MaxAxesForce = Vector3.new(100000, 0, 100000)
									bodyVel.VectorVelocity = -moveDirNorm * 45
								end
								hrp.AssemblyLinearVelocity = Vector3.new(0, 25, 0)
								currentScalarSpeed = currentScalarSpeed * 0.8
								currentVelocityVector = -moveDirNorm * 45
								task.delay(0.35, function() if isRolling then isBouncing = false end end)
								return
							end
						end
					end
				end

				if bodyVel and not isBouncing and hasLanded then
					bodyVel.MaxAxesForce = Vector3.new(100000, 0, 100000)
					local currentDir = currentVelocityVector.Unit
					if currentVelocityVector.Magnitude < 1 then currentDir = lookDir end
					local turnDot = currentDir:Dot(lookDir)
					if turnDot < 0.6 then
						local brakeForce = (1 - math.max(0, turnDot)) * TURN_DECEL * dt
						currentScalarSpeed = math.max(MIN_DRIFT_SPEED, currentScalarSpeed - brakeForce)
					else
						currentScalarSpeed = math.min(MAX_SPEED, currentScalarSpeed + (ACCELERATION * dt))
					end

					local targetVector = lookDir * currentScalarSpeed
					local lerpAlpha = math.clamp(TRACTION * dt, 0, 1)
					currentVelocityVector = currentVelocityVector:Lerp(targetVector, lerpAlpha)

					local targetCFrame = CFrame.lookAt(hrp.Position, Vector3.new(hrp.Position.X + lookDir.X, hrp.Position.Y, hrp.Position.Z + lookDir.Z))
					hrp.CFrame = hrp.CFrame:Lerp(targetCFrame, 0.8)

					local wallRay = workspace:Raycast(hrp.Position, currentVelocityVector.Unit * 3.5, rayParams)
					local isHittingWall = false
					if wallRay and wallRay.Instance and wallRay.Instance.CanCollide and math.abs(wallRay.Normal.Y) < 0.5 then
						isHittingWall = true
					end

					if isHittingWall then
						bodyVel.VectorVelocity = Vector3.zero
						currentVelocityVector = Vector3.zero
						currentScalarSpeed = 0 
					else
						bodyVel.VectorVelocity = currentVelocityVector
					end
				end
			end)
			return true
		end,
		["peelOut"] = function()
			local abilitiesRemote = game:GetService("ReplicatedStorage").remotes.abilities
			local isCharging = true
			local isDashing = false
			local chargeStartTime = tick()
			local startTime = nil
			local PEEL_SPEED = 135
			local currentVelocityVector = nil
			local currentlyCarrying = nil
			local carryAnimTrack = nil
			local isCarryingAtStart = false

			if stats then
				stats:SetAttribute("canMove", false)
				stats:SetAttribute("canJump", true)
			end

			isCarryingAtStart = char:HasTag("CarryingAmy") or char:HasTag("ThiefCarrying")
			local chargeTrack = nil

			if isCarryingAtStart then
				local carryAnim = Instance.new("Animation")
				carryAnim.AnimationId = "rbxassetid://104020614200355"
				carryAnimTrack = hum:WaitForChild("Animator"):LoadAnimation(carryAnim)
				carryAnimTrack.Priority = Enum.AnimationPriority.Action4
				carryAnimTrack.Looped = true
				carryAnimTrack:Play(0.1)
				carryAnimTrack:AdjustSpeed(0.1)
				chargeTrack = carryAnimTrack
			else
				local runAnim = Instance.new("Animation")
				runAnim.AnimationId = "rbxassetid://118502482099031"
				local normalTrack = hum:WaitForChild("Animator"):LoadAnimation(runAnim)
				normalTrack.Priority = Enum.AnimationPriority.Action4
				normalTrack.Looped = true
				normalTrack:Play(0.1)
				normalTrack:AdjustSpeed(0.1)
				chargeTrack = normalTrack
			end

			abilitiesRemote:FireServer("sonicPeelOutEffect", "charge")
			local bodyVel = nil
			local trail = nil
			local renderConn, physicsConn

			local function GetSlopeData()
				local rayParams = RaycastParams.new()
				rayParams.FilterType = Enum.RaycastFilterType.Exclude
				rayParams.FilterDescendantsInstances = {char}
				local downRay = workspace:Raycast(hrp.Position, Vector3.new(0, -6, 0), rayParams)
				if downRay then
					local surfaceNormal = downRay.Normal
					local forwardVector = hrp.CFrame.LookVector
					local rightVector = forwardVector:Cross(surfaceNormal)
					local slopeForward = surfaceNormal:Cross(rightVector)
					return slopeForward, surfaceNormal, downRay.Distance
				end
				local camDir = workspace.CurrentCamera.CFrame.LookVector
				return Vector3.new(camDir.X, 0, camDir.Z).Unit, nil, nil
			end

			local function cancelPeelOut()
				isCharging = false
				isDashing = false
				if renderConn then renderConn:Disconnect() end
				if physicsConn then physicsConn:Disconnect() end
				if bodyVel then bodyVel:Destroy() end
				if trail then trail:Destroy() end
				if chargeTrack then chargeTrack:Stop(0.2) end
				if stats then
					stats:SetAttribute("canMove", true)
					stats:SetAttribute("canJump", true)
					stats:SetAttribute("muteFootstepSounds", false)
				end
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
				abilitiesRemote:FireServer("sonicPeelOutEffect", "off")
				thiefRemote:FireServer("CastStoredSpell", nil, "peelOutDrop")
				abilitiesRemote:FireServer("sonicPeelOutDashEnded")
				setNativeButtonState("peelOut", false)
				thiefRemote:FireServer("ApplyCustomCooldown", "peelOut")
			end

			renderConn = RunService.RenderStepped:Connect(function()
				if not isCharging then return end
				local elapsed = tick() - chargeStartTime

				if elapsed >= 2.8 then
					isCharging = false
					if renderConn then renderConn:Disconnect() renderConn = nil end

					isDashing = true
					startTime = tick()
					currentVelocityVector = hrp.CFrame.LookVector * PEEL_SPEED

					if stats then stats:SetAttribute("muteFootstepSounds", true) end
					if chargeTrack then chargeTrack:AdjustSpeed(5.5) end

					abilitiesRemote:FireServer("sonicPeelOutStart")
					abilitiesRemote:FireServer("sonicPeelOutEffect", "dash")

					local att0 = Instance.new("Attachment", hrp)
					att0.Position = Vector3.new(0, 1, 0)
					local att1 = Instance.new("Attachment", hrp)
					att1.Position = Vector3.new(0, -1, 0)

					trail = Instance.new("Trail", hrp)
					trail.Name = "ThiefPeelOutTrail"
					trail.Attachment0 = att0
					trail.Attachment1 = att1
					trail.Color = ColorSequence.new(Color3.fromRGB(0, 170, 255))
					trail.LightEmission = 1
					trail.Transparency = NumberSequence.new(0.5, 1)
					trail.Lifetime = 0.5
					trail.Enabled = true

					bodyVel = Instance.new("LinearVelocity")
					bodyVel.Name = "ThiefPeelOutVel"
					bodyVel.Attachment0 = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
					bodyVel.ForceLimitMode = Enum.ForceLimitMode.PerAxis
					bodyVel.MaxAxesForce = Vector3.new(100000, 0, 100000)
					bodyVel.VectorVelocity = currentVelocityVector
					bodyVel.Parent = hrp

					physicsConn = RunService.Heartbeat:Connect(function(dt)
						if not isDashing or not char.Parent or hum.Health <= 0 or char:HasTag("stunned") then
							cancelPeelOut()
							return
						end
						if tick() - startTime > 7 then
							cancelPeelOut()
							return
						end

						UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
						local slopeDir, surfaceNormal, distToGround = GetSlopeData()
						local camLook = workspace.CurrentCamera.CFrame.LookVector
						local lookDir = Vector3.new(camLook.X, 0, camLook.Z).Unit

						local rayParams2 = RaycastParams.new()
						rayParams2.FilterType = Enum.RaycastFilterType.Exclude
						rayParams2.FilterDescendantsInstances = {char}

						local wallRay = workspace:Raycast(hrp.Position, lookDir * 3.5, rayParams2)
						local isHittingWall = false
						if wallRay and wallRay.Instance and wallRay.Instance.CanCollide and math.abs(wallRay.Normal.Y) < 0.5 then
							isHittingWall = true
						end

						if isHittingWall then
							bodyVel.VectorVelocity = Vector3.zero
						else
							bodyVel.VectorVelocity = lookDir * PEEL_SPEED
						end

						local targetCFrame = CFrame.lookAt(hrp.Position, Vector3.new(hrp.Position.X + lookDir.X, hrp.Position.Y, hrp.Position.Z + lookDir.Z))
						hrp.CFrame = hrp.CFrame:Lerp(targetCFrame, 0.5)

						local isLMS = game:GetService("ReplicatedStorage"):GetAttribute("LMSActive") == true
						local pickupRadius = isLMS and 14.4 or 12
						local parts = workspace:GetPartBoundsInRadius(hrp.Position, pickupRadius)
						for _, p in pairs(parts) do
							local model = p:FindFirstAncestorOfClass("Model")
							if model and model ~= char and not model:HasTag("decoy") and model:FindFirstChild("HumanoidRootPart") then
								if model:HasTag("in-game") and not model:HasTag("exe") and not model:HasTag("dead") then
									if not model:HasTag("eggman") and not model:HasTag("metalsonic") then
										if currentlyCarrying ~= model and not model:HasTag("CarriedByThief") then
											currentlyCarrying = model
											thiefRemote:FireServer("CastStoredSpell", nil, "peelOutPickup", model)
										end
									end
								end
							end
						end
					end)
				else
					local progress = math.clamp(elapsed / 3, 0, 1)
					if chargeTrack then
						chargeTrack:AdjustSpeed(0.1 + (4.9 * progress))
					end
				end
			end)

			local cancelMonitor
			cancelMonitor = hum.Changed:Connect(function()
				if char:HasTag("stunned") or hum.Health <= 0 then
					cancelPeelOut()
					if cancelMonitor then cancelMonitor:Disconnect() end
				end
			end)

			task.spawn(function()
				while isCharging or isDashing do
					if not char.Parent then break end
					task.wait(0.2)
				end
				if cancelMonitor then cancelMonitor:Disconnect() end
			end)

			return true
		end,
		["fly"] = function()
			local flyTrack = playAnim("tailsDollFly", 1, true)
			local flightDuration = 5
			local startTime = tick()
			local flyConn = nil
			thiefRemote:FireServer("CastStoredSpell", nil, "flyStart")
			flyConn = RunService.RenderStepped:Connect(function()
				if tick() - startTime >= flightDuration or not char or not hrp.Parent or hum.Health <= 0 or char:HasTag("stunned") or char:HasTag("dead") or char:HasTag("downed") or char:HasTag("knocked") then
					if flyConn then flyConn:Disconnect() flyConn = nil end
					if flyTrack then flyTrack:Stop(0.2) end
					hrp.AssemblyLinearVelocity = Vector3.zero
					thiefRemote:FireServer("CastStoredSpell", nil, "flyEnd")
					setNativeButtonState("fly", false)
					thiefRemote:FireServer("ApplyCustomCooldown", "fly")
					return
				end
				local camY = workspace.CurrentCamera.CFrame.LookVector.Y
				local moveDir = hum.MoveDirection
				local targetVel = Vector3.new(moveDir.X, camY, moveDir.Z)
				if moveDir.Magnitude > 0.1 then
					hrp.AssemblyLinearVelocity = (targetVel * 70) + Vector3.new(0, 5, 0)
					if flyTrack and not flyTrack.IsPlaying then flyTrack:Play(0.2) end
				else
					hrp.AssemblyLinearVelocity = targetVel * 2
					if flyTrack and flyTrack.IsPlaying then flyTrack:Stop(0.2) end
				end
			end)
			return true
		end,
		["fireTornado"] = function()
			local chargeTrack = playAnim("blazeFireTornadoCharge")
			if stats then
				stats:SetAttribute("canMove", false)
				stats:SetAttribute("canJump", false)
			end
			task.delay(0.5, function()
				if chargeTrack then chargeTrack:Stop(0.1) end
				if char and char.Parent and not char:HasTag("dead") and not char:HasTag("downed") and not char:HasTag("stunned") then
					thiefRemote:FireServer("CastStoredSpell", nil, "fireTornado")
					local spinTrack = playAnim("blazeFireTornado", 1.3, true)
					if stats then stats:SetAttribute("canMove", true) end
					if hum then hum.AutoRotate = false end
					local lv = createDash(125, 3)
					local speed = 125
					local lastDecay = tick()
					local updateConn
					updateConn = RunService.RenderStepped:Connect(function()
						if not hrp or not hrp.Parent or not lv.Parent then
							if updateConn then updateConn:Disconnect() end
							return
						end
						if hum.MoveDirection.Magnitude > 0.1 then
							lv.VectorVelocity = hum.MoveDirection * speed
						else
							lv.VectorVelocity = hrp.CFrame.LookVector * speed
						end
						if tick() - lastDecay >= 0.1 then
							lastDecay = tick()
							speed = speed * 0.95
						end
					end)
					task.delay(3, function()
						if updateConn then updateConn:Disconnect() end
						if spinTrack then spinTrack:Stop(0.1) end
						if stats then stats:SetAttribute("canJump", true) end
						if hum then hum.AutoRotate = true end
						CollectionService:RemoveTag(char, "thiefSpinning")
						setNativeButtonState("fireTornado", false)
						thiefRemote:FireServer("ApplyCustomCooldown", "fireTornado")
					end)
				end
			end)
			return true
		end,
		["armCannon"] = function()
			if stats then
				stats:SetAttribute("canJump", false)
				stats:SetAttribute("canRun", false)
			end
			local chargeTrack = playAnim("tailsCannonCharge")
			if not chargeTrack then chargeTrack = playAnim("blazeFireTornadoCharge") end
			thiefRemote:FireServer("CastStoredSpell", nil, "armCannonCharge")
			local isSolo = ReplicatedStorage:GetAttribute("LMSActive") == true
			local chargeTime = isSolo and 1.5 or 5.0
			local isCancelled = false
			local hasFired = false
			local aimGui = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
			aimGui.Name = "ThiefCannonPrompt"
			local infoText = Instance.new("TextLabel", aimGui)
			infoText.Size = UDim2.new(1, 0, 0, 40)
			infoText.Position = UDim2.new(0, 0, 0.65, 0)
			infoText.BackgroundTransparency = 1
			infoText.Font = Enum.Font.FredokaOne
			infoText.TextSize = 24
			infoText.TextColor3 = Color3.new(1, 1, 0)
			infoText.TextStrokeTransparency = 0
			infoText.Text = "CHARGING CANNON..."
			local cancelText = Instance.new("TextLabel", aimGui)
			cancelText.Size = UDim2.new(1, 0, 0, 30)
			cancelText.Position = UDim2.new(0, 0, 0.72, 0)
			cancelText.BackgroundTransparency = 1
			cancelText.Font = Enum.Font.FredokaOne
			cancelText.TextSize = 18
			cancelText.TextColor3 = Color3.fromRGB(255, 100, 100)
			cancelText.TextStrokeTransparency = 0
			cancelText.Text = (device == "mobile") and "USE JUMP TO CANCEL" or "PRESS Q / B TO CANCEL"

			local function doCancel()
				if isCancelled or hasFired then return end
				isCancelled = true
				if chargeTrack then chargeTrack:Stop(0.1) end
				if aimGui then aimGui:Destroy() end
				restoreCameraState()
				if stats then
					stats:SetAttribute("canJump", true)
					stats:SetAttribute("canRun", true)
				end
				thiefRemote:FireServer("CastStoredSpell", nil, "armCannonCancel")
				setNativeButtonState("armCannon", false)
				thiefRemote:FireServer("ApplyCustomCooldown", "armCannon")
			end
			local cancelConn, mobileCancelConn
			cancelConn = UserInputService.InputBegan:Connect(function(input, gpe)
				if gpe then return end
				if input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonB then
					doCancel()
					if cancelConn then cancelConn:Disconnect() end
				end
			end)
			local touchGui = LocalPlayer.PlayerGui:FindFirstChild("TouchGui")
			local jumpButton = touchGui and touchGui:FindFirstChild("TouchControlFrame") and touchGui.TouchControlFrame:FindFirstChild("JumpButton")
			if jumpButton and device == "mobile" then
				mobileCancelConn = jumpButton.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
						doCancel()
						if mobileCancelConn then mobileCancelConn:Disconnect() end
					end
				end)
			end

			task.delay(chargeTime, function()
				if isCancelled then return end
				if chargeTrack then chargeTrack:Stop(0.1) end
				thiefRemote:FireServer("CastStoredSpell", nil, "armCannonReady")
				infoText.Text = (device == "mobile") and "READY! TAP SCREEN TO FIRE!" or "READY! CLICK/RT TO FIRE!"
				infoText.TextColor3 = Color3.new(0, 1, 0)

				LocalPlayer:GetMouse().Icon = "rbxassetid://11684121219"
				LocalPlayer:SetAttribute("IsAimingSpell", "armCannon")
				local aimTrack = playAnim("tailsCannonAim")
				local idleTrack = playAnim("tailsCannonIdle")
				local cameraModule = require(LocalPlayer.PlayerGui:WaitForChild("client"):WaitForChild("secondary"):WaitForChild("camera"))
				if device == "computer" then
					cameraModule.activateLookAtMouse()
				else
					cameraModule.activateShiftLock()
				end

				local shootConn, mobileShootConn
				local function doShoot()
					if hasFired or isCancelled then return end
					hasFired = true
					if shootConn then shootConn:Disconnect() end
					if mobileShootConn then mobileShootConn:Disconnect() end
					if cancelConn then cancelConn:Disconnect() end
					if mobileCancelConn then mobileCancelConn:Disconnect() end
					if aimGui then aimGui:Destroy() end

					if aimTrack then aimTrack:Play(0.1) end
					if idleTrack then idleTrack:Play(0.1) end
					thiefRemote:FireServer("CastStoredSpell", nil, "armCannonAboutToShoot")

					task.delay(0.2, function()
						local shortcuts = require(LocalPlayer.PlayerGui.client.secondary.clientReplication.shortcuts)
						shortcuts.shakeScreen(4, 3, 6)
						thiefRemote:FireServer("CastStoredSpell", nil, "armCannonShoot")

						local activeDuration = 4
						local startTime = tick()
						local lastHitTimes = {}
						local arm1 = char:FindFirstChild("arm1")
						local armCannon = arm1 and arm1:FindFirstChild("armCannon")
						local cannonMain = armCannon and armCannon:FindFirstChild("cannonMain")
						local cannonPos = cannonMain and cannonMain:FindFirstChild("position")

						local beamPart = Instance.new("Part")
						beamPart.Name = "ContinuousBeam_Thief"
						beamPart.Color = Color3.fromRGB(255, 255, 150)
						beamPart.Material = Enum.Material.Neon
						beamPart.Anchored = true
						beamPart.CanCollide = false
						beamPart.CanTouch = false
						beamPart.CanQuery = false
						beamPart.Parent = workspace
						local impactLightPart = Instance.new("Part")
						impactLightPart.Name = "ImpactLight_Local"
						impactLightPart.Transparency = 1
						impactLightPart.Anchored = true
						impactLightPart.CanCollide = false
						impactLightPart.CanQuery = false
						impactLightPart.Size = Vector3.new(1,1,1)
						impactLightPart.Parent = workspace
						local impactLight = Instance.new("PointLight")
						impactLight.Color = Color3.fromRGB(255, 255, 150)
						impactLight.Range = 15
						impactLight.Brightness = 3
						impactLight.Parent = impactLightPart

						local torsoFolder = char:FindFirstChild("torso")
						local actualTorso = (torsoFolder and torsoFolder:FindFirstChild("torso")) or hrp
						local fireSound = Instance.new("Sound")
						fireSound.SoundId = "rbxassetid://8421058187"
						fireSound.Volume = 3.5
						fireSound.Parent = actualTorso or hrp
						fireSound:Play()

						local lastServerSync = 0
						local renderConn
						renderConn = RunService.RenderStepped:Connect(function()
							if tick() - startTime >= activeDuration or not char or not hrp.Parent or hum.Health <= 0 then
								if renderConn then renderConn:Disconnect() end
								if beamPart then beamPart:Destroy() end
								if fireSound then fireSound:Destroy() end
								if impactLightPart then impactLightPart:Destroy() end
								if aimTrack then aimTrack:Stop(0.1) end
								if idleTrack then idleTrack:Stop(0.1) end
								restoreCameraState()
								if hum.Health > 0 then
									local shootAnim = playAnim("tailsCannonShoot")
									if shootAnim then shootAnim:Play(0.1) end
									local lv = Instance.new("LinearVelocity")
									lv.Name = "cannonKnockback"
									local att = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
									lv.Attachment0 = att
									lv.ForceLimitMode = Enum.ForceLimitMode.PerAxis
									lv.MaxAxesForce = Vector3.new(20000, 0, 20000)
									lv.VectorVelocity = -(hrp.CFrame.LookVector * 15)
									lv.Parent = hrp
									Debris:AddItem(lv, 0.2)
								end
								if stats then
									stats:SetAttribute("canJump", true)
									stats:SetAttribute("canRun", true)
								end
								thiefRemote:FireServer("CastStoredSpell", nil, "armCannonEnd")
								setNativeButtonState("armCannon", false)
								thiefRemote:FireServer("ApplyCustomCooldown", "armCannon")
								return
							end

							local mouse = LocalPlayer:GetMouse()
							local ray = (device == "mobile") and Ray.new(workspace.CurrentCamera.CFrame.Position, workspace.CurrentCamera.CFrame.LookVector) or mouse.UnitRay
							local rayParams = RaycastParams.new()
							rayParams.FilterType = Enum.RaycastFilterType.Exclude
							local excludeList = {char}
							for _, m in pairs(CollectionService:GetTagged("morphed")) do
								if not m:HasTag("exe") and not m:HasTag("decoy") then
									table.insert(excludeList, m)
								else
									for _, p in ipairs(m:GetChildren()) do
										if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
											table.insert(excludeList, p)
										end
									end
								end
							end
							rayParams.FilterDescendantsInstances = excludeList
							local dir = ray.Direction * 1000
							local origin = cannonPos and cannonPos.WorldPosition or (char:FindFirstChild("Right Arm") and char["Right Arm"].Position) or hrp.Position
							local result = workspace:Raycast(ray.Origin, dir, rayParams)
							local targetPos = result and result.Position or (ray.Origin + dir)

							local dist = (targetPos - origin).Magnitude
							beamPart.Size = Vector3.new(0.6, 0.6, dist)
							beamPart.CFrame = CFrame.lookAt(origin, targetPos) * CFrame.new(0, 0, -dist / 2)
							impactLightPart.Position = targetPos

							local hitChar = nil
							if result and result.Instance then
								local possibleChar = result.Instance:FindFirstAncestorWhichIsA("Model")
								while possibleChar and possibleChar ~= workspace do
									if CollectionService:HasTag(possibleChar, "exe") or CollectionService:HasTag(possibleChar, "decoy") then
										hitChar = possibleChar
										break
									end
									possibleChar = possibleChar.Parent and possibleChar.Parent:FindFirstAncestorWhichIsA("Model")
								end
							end

							if tick() - lastServerSync > 0.06 then
								lastServerSync = tick()
								thiefRemote:FireServer("CastStoredSpell", targetPos, "syncThiefBeam")
							end

							if hitChar then
								if not lastHitTimes[hitChar] or tick() - lastHitTimes[hitChar] > 0.25 then
									lastHitTimes[hitChar] = tick()
									thiefRemote:FireServer("CastStoredSpell", targetPos, "armCannonHit", hitChar)
									local sparks = Instance.new("ParticleEmitter")
									sparks.Texture = "rbxassetid://243098098"
									sparks.Color = ColorSequence.new(Color3.fromRGB(255, 255, 150))
									sparks.Size = NumberSequence.new(0.5, 0)
									sparks.Speed = NumberRange.new(20, 40)
									sparks.Lifetime = NumberRange.new(0.1, 0.2)
									sparks.Parent = hitChar.PrimaryPart or hitChar:FindFirstChildWhichIsA("BasePart")
									sparks:Emit(5)
									Debris:AddItem(sparks, 0.2)
								end
							end
							shortcuts.shakeScreen(1, 1, 2)
						end)
					end)
				end

				shootConn = UserInputService.InputBegan:Connect(function(input, gpe)
					if gpe then return end
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2 then
						doShoot()
					end
				end)
				if device == "mobile" then
					mobileShootConn = UserInputService.TouchTap:Connect(function()
						doShoot()
					end)
				end
			end)
			return true
		end,
		["homingAttack"] = function()
			if stats then stats:SetAttribute("canMove", false) end
			hrp.CFrame = hrp.CFrame + Vector3.new(0, 4, 0)
			local startupTrack = playAnim("shadowJump")

			local cameraModule = require(LocalPlayer.PlayerGui:WaitForChild("client"):WaitForChild("secondary"):WaitForChild("camera"))
			local aimGui = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
			aimGui.Name = "ThiefAimPrompt"
			local aimText = Instance.new("TextLabel", aimGui)
			aimText.Size = UDim2.new(1, 0, 0, 40)
			aimText.Position = UDim2.new(0, 0, 0.65, 0)
			aimText.BackgroundTransparency = 1
			aimText.Font = Enum.Font.FredokaOne
			aimText.TextSize = 24
			aimText.TextColor3 = Color3.new(1,1,1)
			aimText.TextStrokeTransparency = 0
			aimText.Text = (device == "mobile") and "TAP OR JUMP TO DASH!" or "CLICK OR SPACE TO DASH!"
			local cancelText = Instance.new("TextLabel", aimGui)
			cancelText.Size = UDim2.new(1, 0, 0, 30)
			cancelText.Position = UDim2.new(0, 0, 0.72, 0)
			cancelText.BackgroundTransparency = 1
			cancelText.Font = Enum.Font.FredokaOne
			cancelText.TextSize = 18
			cancelText.TextColor3 = Color3.fromRGB(255, 100, 100)
			cancelText.TextStrokeTransparency = 0
			cancelText.Text = (device == "mobile") and "USE CANCEL BUTTON TO ABORT" or "PRESS Q / B TO CANCEL"

			if device == "computer" then
				cameraModule.activateLookAtMouse()
			else
				cameraModule.activateShiftLock()
			end

			thiefRemote:FireServer("CastStoredSpell", hrp.Position, "homingAttackStart")

			local liftLv = Instance.new("LinearVelocity")
			liftLv.Name = "thiefLiftBoost"
			liftLv.Attachment0 = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
			liftLv.ForceLimitMode = Enum.ForceLimitMode.PerAxis
			liftLv.MaxAxesForce = Vector3.new(0, 10000, 0)
			liftLv.VectorVelocity = Vector3.zero
			liftLv.Parent = hrp

			local fired = false
			local connection, mobileJumpConn, mobileCancelConn
			local touchGui = LocalPlayer.PlayerGui:FindFirstChild("TouchGui")
			local jumpButton = touchGui and touchGui:FindFirstChild("TouchControlFrame") and touchGui.TouchControlFrame:FindFirstChild("JumpButton")

			local cancelBtn = nil
			if device == "mobile" then
				cancelBtn = Instance.new("TextButton", aimGui)
				cancelBtn.Size = UDim2.new(0.2, 0, 0.1, 0)
				cancelBtn.Position = UDim2.new(0.75, 0, 0.8, 0)
				cancelBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
				cancelBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
				cancelBtn.Font = Enum.Font.FredokaOne
				cancelBtn.TextSize = 20
				cancelBtn.Text = "CANCEL"
				Instance.new("UICorner", cancelBtn).CornerRadius = UDim.new(0, 8)
			end

			local function cleanupAiming()
				if fired then return end
				fired = true
				if connection then connection:Disconnect() end
				if mobileJumpConn then mobileJumpConn:Disconnect() end
				if mobileCancelConn then mobileCancelConn:Disconnect() end
				restoreCameraState()
				if liftLv then liftLv:Destroy() end
				if aimGui then aimGui:Destroy() end
				if startupTrack then startupTrack:Stop(0.1) end
			end

			local function cancelDash()
				cleanupAiming()
				if stats then stats:SetAttribute("canMove", true) end
				setNativeButtonState("homingAttack", false)
				thiefRemote:FireServer("ApplyCustomCooldown", "homingAttack")
			end

			local function executeDash()
				cleanupAiming()
				if not char or not char.Parent or not hrp or not hrp.Parent then return end

				local camLook = workspace.CurrentCamera.CFrame.LookVector
				local flatCamLook = Vector3.new(camLook.X, 0, camLook.Z).Unit

				hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flatCamLook)

				local targetPart = nil
				local minDst = 150
				for _, target in ipairs(CollectionService:GetTagged("exe")) do
					if target and target:IsA("Model") and target ~= char then
						local targetHrp = target:FindFirstChild("HumanoidRootPart")
						local targetHum = target:FindFirstChild("Humanoid")
						if targetHrp and targetHum and targetHum.Health > 0 and not target:HasTag("dead") and not target:HasTag("stunned") then
							local dist = (targetHrp.Position - hrp.Position).Magnitude
							if dist < minDst then
								minDst = dist
								targetPart = targetHrp
							end
						end
					end
				end

				thiefRemote:FireServer("CastStoredSpell", targetPart and targetPart.Position or hrp.Position, "homingAttack")
				if not hrp or not hrp.Parent then return end

				local dashTrack = playAnim("sonicExeSpindash", 1.5)
				local homingSpeed = 195

				local manualDashDirection = camLook.Unit

				local dashLv = Instance.new("LinearVelocity")
				dashLv.Attachment0 = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
				dashLv.ForceLimitMode = Enum.ForceLimitMode.Magnitude
				dashLv.MaxForce = 100000
				dashLv.Parent = hrp

				local hasHit = false
				local renderConn
				local overlapParams = OverlapParams.new()
				overlapParams.FilterType = Enum.RaycastFilterType.Exclude
				overlapParams.FilterDescendantsInstances = {char}

				renderConn = RunService.Heartbeat:Connect(function(dt)
					if hasHit or not dashLv.Parent then
						if renderConn then renderConn:Disconnect() end
						return
					end
					local hitboxes = {}
					local serverHitbox = char:FindFirstChild("homingAttackHitbox", true)
					if serverHitbox and serverHitbox:IsA("BasePart") then
						hitboxes = workspace:GetPartsInPart(serverHitbox, overlapParams)
					else
						hitboxes = workspace:GetPartBoundsInRadius(hrp.Position, 5, overlapParams)
					end
					for _, part in ipairs(hitboxes) do
						local model = part.Parent
						if model and model:IsA("Model") and (model:HasTag("exe") or model:HasTag("decoy")) then
							if not model:HasTag("dead") then
								hasHit = true
								thiefRemote:FireServer("CastStoredSpell", nil, "homingAttackHit", model)
								dashLv:Destroy()
								local bounceVel = Instance.new("LinearVelocity")
								bounceVel.Name = "revertHitBoost"
								bounceVel.Attachment0 = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
								bounceVel.MaxAxesForce = Vector3.new(30000, 30000, 30000)
								bounceVel.ForceLimitMode = Enum.ForceLimitMode.PerAxis
								bounceVel.VectorVelocity = (-hrp.CFrame.LookVector * 45) + Vector3.new(0, 35, 0)
								bounceVel.Parent = hrp
								Debris:AddItem(bounceVel, 0.4)
								if dashTrack then dashTrack:Stop(0.1) end
								if stats then stats:SetAttribute("canMove", true) end
								if renderConn then renderConn:Disconnect() end
								setNativeButtonState("homingAttack", false)
								thiefRemote:FireServer("ApplyCustomCooldown", "homingAttack")
								return
							end
						end
					end
					if targetPart and targetPart.Parent then
						local direction = (targetPart.Position - hrp.Position).Unit
						dashLv.VectorVelocity = direction * homingSpeed
						hrp.CFrame = CFrame.lookAt(hrp.Position, targetPart.Position)
					else
						dashLv.VectorVelocity = manualDashDirection * homingSpeed
					end
				end)
				Debris:AddItem(dashLv, 0.6)
				task.delay(0.6, function()
					if renderConn then renderConn:Disconnect() end
					if not hasHit then
						if dashTrack then dashTrack:Stop(0.1) end
						if stats then stats:SetAttribute("canMove", true) end
						setNativeButtonState("homingAttack", false)
						thiefRemote:FireServer("ApplyCustomCooldown", "homingAttack")
					end
				end)
			end

			connection = UserInputService.InputBegan:Connect(function(input, gpe)
				if gpe then return end
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.ButtonR2 or input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA then
					executeDash()
				elseif input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonB then
					cancelDash()
				end
			end)

			if jumpButton then
				mobileJumpConn = jumpButton.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
						executeDash()
					end
				end)
			end

			if cancelBtn then
				mobileCancelConn = cancelBtn.MouseButton1Click:Connect(function()
					cancelDash()
				end)
			end
			return true
		end,
		["punch"] = function()
			playLocalSound(hrp, "rbxassetid://2174941179", 1.25, 25, 100, "Thief_Swing", 1)
			playAnim("knucklesPunch")
			return false
		end,
		["block"] = function()
			local blockTrack = playAnim("knucklesBlock", 1, true)
			local cleaned = false
			local function doCleanup()
				if cleaned then return end
				cleaned = true
				if blockTrack then blockTrack:Stop(0.1) end
				if char:HasTag("stunned") or (stats and stats:GetAttribute("isStunned")) then
					local usedTrack = playAnim("knucklesBlockUsed", 1, false)
					task.delay(1.5, function()
						if usedTrack then usedTrack:Stop(0.2) end
					end)
				end
			end
			local cleanupConn
			cleanupConn = CollectionService:GetInstanceRemovedSignal("blocking"):Connect(function(removedChar)
				if removedChar == char then
					doCleanup()
					if cleanupConn then cleanupConn:Disconnect() end
				end
			end)
			task.delay(2.6, function()
				doCleanup()
				if cleanupConn then cleanupConn:Disconnect() end
			end)
			return false
		end,
		["shield"] = function() playAnim("sallyShield") return false end,
		["shieldShare"] = function() playAnim("sallyShield") return false end,
		["ringBlade"] = function()
			local char = LocalPlayer.Character
			if not char then return end
			local hum = char:FindFirstChildOfClass("Humanoid")
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if not hum or not hrp then return end

			for _, child in ipairs(hrp:GetChildren()) do
				if child:IsA("LinearVelocity") or child:IsA("BodyVelocity") then
					child:Destroy()
				end
			end

			local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
			local punchAnim = Instance.new("Animation")
			punchAnim.AnimationId = "rbxassetid://140148655270929"
			local track = animator:LoadAnimation(punchAnim)
			track.Priority = Enum.AnimationPriority.Action4
			track:Play(0.1, nil, 1.4)

			if stats then
				stats:SetAttribute("canMove", false)
				stats:SetAttribute("canJump", false)
				stats:SetAttribute("muteFootstepSounds", true)
			end

			-- [FIX] Attachment dedicado: antes reutilizaba CUALQUIER attachment
			-- del HRP (FindFirstChildOfClass) y podia interferir con otros
			-- sistemas (knockback,etc.) que usan attachments propios
			local att = Instance.new("Attachment")
			att.Name = "ringBladeAtt"
			att.Parent = hrp

			local lv = Instance.new("LinearVelocity")
			lv.Name = "ringBladeVelocity"
			lv.Attachment0 = att
			lv.ForceLimitMode = Enum.ForceLimitMode.PerAxis
			lv.MaxAxesForce = Vector3.new(30000, 30000, 30000)
			local lookDir = hrp.CFrame.LookVector
			lv.VectorVelocity = lookDir * 175
			lv.Parent = hrp

			char:AddTag("invincibility")
			char:AddTag("iframes")
			char:AddTag("ringBlade")

			task.delay(0.2, function()
				if lv and lv.Parent then
					lv.VectorVelocity = lookDir * 15
				end
				if char and char.Parent then
					char:RemoveTag("ringBlade")
				end
			end)

			task.delay(0.5, function()
				if lv then lv:Destroy() end
				if att and att.Parent then att:Destroy() end
				if track then track:Stop(0.1) end
				if char and char.Parent then
					char:RemoveTag("invincibility")
					char:RemoveTag("iframes")
				end
				if stats then
					stats:SetAttribute("canMove", true)
					stats:SetAttribute("canJump", true)
					stats:SetAttribute("muteFootstepSounds", false)
				end
			end)

			return false
		end,

		["slashCounter"] = function()
			return false 
		end,
		["barrier"] = function()
			local barrierTrack = playAnim("silverBarrier")
			local isCancelled = false
			local hasFired = false
			local aimGui = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
			aimGui.Name = "ThiefBarrierPrompt"
			local infoText = Instance.new("TextLabel", aimGui)
			infoText.Size = UDim2.new(1, 0, 0, 40)
			infoText.Position = UDim2.new(0, 0, 0.65, 0)
			infoText.BackgroundTransparency = 1
			infoText.Font = Enum.Font.FredokaOne
			infoText.TextSize = 24
			infoText.TextColor3 = Color3.new(0.5, 1, 0.5)
			infoText.TextStrokeTransparency = 0
			infoText.Text = (device == "mobile") and "READY! TAP TO PLACE BARRIER!" or "READY! CLICK/RT TO PLACE!"
			local cancelText = Instance.new("TextLabel", aimGui)
			cancelText.Size = UDim2.new(1, 0, 0, 30)
			cancelText.Position = UDim2.new(0, 0, 0.72, 0)
			cancelText.BackgroundTransparency = 1
			cancelText.Font = Enum.Font.FredokaOne
			cancelText.TextSize = 18
			cancelText.TextColor3 = Color3.fromRGB(255, 100, 100)
			cancelText.TextStrokeTransparency = 0
			cancelText.Text = (device == "mobile") and "USE JUMP TO CANCEL" or "PRESS Q / B TO CANCEL"

			LocalPlayer:GetMouse().Icon = "rbxassetid://11684121219"
			LocalPlayer:SetAttribute("IsAimingSpell", "barrier")
			local cameraModule = require(LocalPlayer.PlayerGui:WaitForChild("client"):WaitForChild("secondary"):WaitForChild("camera"))
			if device == "computer" then
				cameraModule.activateLookAtMouse()
			else
				cameraModule.activateShiftLock()
			end

			local localStorage = game:GetService("ReplicatedStorage"):FindFirstChild("localStorage")
			local barrierTemplate = localStorage and localStorage:FindFirstChild("barrier")
			local fakeBarrier = nil
			if barrierTemplate then
				fakeBarrier = barrierTemplate:Clone()
				fakeBarrier.Color = Color3.fromRGB(0, 255, 0)
				fakeBarrier.Name = "fakeBarrier_Thief"
				fakeBarrier.Transparency = 0.5
				fakeBarrier.Parent = workspace.CurrentCamera
				if fakeBarrier:FindFirstChild("barrier") then fakeBarrier.barrier:Destroy() end
			end

			local cancelConn, mobileCancelConn, renderConn
			local function doCancel()
				if isCancelled or hasFired then return end
				isCancelled = true
				if barrierTrack then barrierTrack:Stop(0.1) end
				if aimGui then aimGui:Destroy() end
				if fakeBarrier then fakeBarrier:Destroy() end
				restoreCameraState()
				thiefRemote:FireServer("CastStoredSpell", nil, "barrierCancel")
				setNativeButtonState("barrier", false)
				thiefRemote:FireServer("ApplyCustomCooldown", "barrier")
			end

			cancelConn = UserInputService.InputBegan:Connect(function(input, gpe)
				if gpe then return end
				if input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonB then
					doCancel()
					if cancelConn then cancelConn:Disconnect() end
				end
			end)
			local touchGui = LocalPlayer.PlayerGui:FindFirstChild("TouchGui")
			local jumpButton = touchGui and touchGui:FindFirstChild("TouchControlFrame") and touchGui.TouchControlFrame:FindFirstChild("JumpButton")
			if jumpButton and device == "mobile" then
				mobileCancelConn = jumpButton.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
						doCancel()
						if mobileCancelConn then mobileCancelConn:Disconnect() end
					end
				end)
			end

			renderConn = RunService.RenderStepped:Connect(function()
				if not fakeBarrier or not fakeBarrier.Parent then
					if renderConn then renderConn:Disconnect() end
					return
				end
				local targetCFrame = cameraModule.activateLookAtMouseOnce(true)
				if not targetCFrame and hrp then targetCFrame = hrp.CFrame end
				if targetCFrame then
					fakeBarrier.CFrame = targetCFrame + Vector3.new(0, 3, 0) + targetCFrame.LookVector * 4
				end
			end)

			local shootConn, mobileShootConn
			local function doPlace()
				if hasFired or isCancelled then return end
				hasFired = true
				if shootConn then shootConn:Disconnect() end
				if mobileShootConn then mobileShootConn:Disconnect() end
				if cancelConn then cancelConn:Disconnect() end
				if mobileCancelConn then mobileCancelConn:Disconnect() end
				if renderConn then renderConn:Disconnect() end
				if aimGui then aimGui:Destroy() end

				local placeCFrame = fakeBarrier and fakeBarrier.CFrame
				if not placeCFrame then
					local targetCFrame = cameraModule.activateLookAtMouseOnce(true) or hrp.CFrame
					placeCFrame = targetCFrame + Vector3.new(0, 3, 0) + targetCFrame.LookVector * 4
				end
				if fakeBarrier then fakeBarrier:Destroy() end

				thiefRemote:FireServer("CastStoredSpell", nil, "barrierPlace", placeCFrame)
				task.delay(0.5, function()
					if barrierTrack then barrierTrack:Stop(0.1) end
					restoreCameraState()
					setNativeButtonState("barrier", false)
					thiefRemote:FireServer("ApplyCustomCooldown", "barrier")
				end)
			end

			shootConn = UserInputService.InputBegan:Connect(function(input, gpe)
				if gpe then return end
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2 then
					doPlace()
				end
			end)
			if device == "mobile" then
				mobileShootConn = UserInputService.TouchTap:Connect(function()
					doPlace()
				end)
			end

			return true
		end,
		["speedRadius"] = function() playAnim("silverSpeedRadius") return false end,
		["heatWave"] = function()
			local waveTrack = playAnim("blazeHeatWave")
			if stats then
				stats:SetAttribute("canMove", false)
				stats:SetAttribute("canJump", false)
			end
			task.delay(0.4, function()
				if stats then
					stats:SetAttribute("canMove", true)
					stats:SetAttribute("canJump", true)
				end
				local targetPos = nil
				local mouse = LocalPlayer:GetMouse()
				if mouse and mouse.Hit then
					targetPos = mouse.Hit.Position
				else
					if hrp then targetPos = hrp.Position + (hrp.CFrame.LookVector * 15) end
				end
				thiefRemote:FireServer("CastStoredSpell", targetPos, "heatWave")
				setNativeButtonState("heatWave", false)
				thiefRemote:FireServer("ApplyCustomCooldown", "heatWave")
			end)
			return true
		end,
		["flashbang"] = function() playAnim("rougeFlashbang") return false end,
		["sensors"] = function()
			local sensorTrack = playAnim("rougeSensor")
			if stats then
				stats:SetAttribute("canMove", false)
				stats:SetAttribute("canJump", false)
			end
			task.delay(0.5, function()
				if stats then
					stats:SetAttribute("canMove", true)
					stats:SetAttribute("canJump", true)
				end
			end)
			return false
		end,
	}

	if spellResponses[spellName] then
		return spellResponses[spellName]()
	else
		playAnim("amyHammerAttack")
		return false
	end
end

local function castSpell()
	if not hasStoredSpell or isCasting then return end
	local char = LocalPlayer.Character
	if not char or char:HasTag("stunned") or char:HasTag("dead") or char:HasTag("downed") then return end

	setNativeButtonState(storedSpellName, true)

	TweenService:Create(uiScale, TweenInfo.new(0.1), {Scale = 0.8}):Play()
	task.wait(0.1)
	local spellToCast = storedSpellName
	if spellToCast ~= "sensors" then
		hideSpellSlot()
	else
		TweenService:Create(uiScale, tweenInfoIn, {Scale = 1}):Play()
	end

	local isTwoPhaseSpell = playLocalAbilityEffects(spellToCast)

	if not isTwoPhaseSpell then
		local targetPos = nil
		if spellToCast == "sensors" or spellToCast == "remoteTrap" or spellToCast == "flashbang" then
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if hrp then
				local rayParams = RaycastParams.new()
				rayParams.FilterType = Enum.RaycastFilterType.Exclude
				local excludeList = {char}
				for _, m in pairs(CollectionService:GetTagged("morphed")) do table.insert(excludeList, m) end
				rayParams.FilterDescendantsInstances = excludeList

				local origin = hrp.Position
				local dir
				if spellToCast == "flashbang" then
					dir = hrp.CFrame.LookVector * 5 + Vector3.new(0, -40, 0)
				else
					dir = hrp.CFrame.LookVector * 4 + Vector3.new(0, -8, 0)
				end

				local result = workspace:Raycast(origin, dir, rayParams)
				if result then
					targetPos = result.Position
				else
					targetPos = origin + hrp.CFrame.LookVector * (spellToCast == "flashbang" and 5 or 4)
				end
			end
		else
			local mouse = LocalPlayer:GetMouse()
			if mouse and mouse.Hit then
				targetPos = mouse.Hit.Position
			else
				if char.PrimaryPart then targetPos = char.PrimaryPart.Position + (char.PrimaryPart.CFrame.LookVector * 15) end
			end
		end
		thiefRemote:FireServer("CastStoredSpell", targetPos)

		task.delay(0.5, function()
			setNativeButtonState(spellToCast, false)
			if spellToCast ~= "caosSpear" and spellToCast ~= "caosBlast" then
				thiefRemote:FireServer("ApplyCustomCooldown", spellToCast)
			end
		end)
	end
end

thiefRemote.OnClientEvent:Connect(function(action, abilityName, iconId, extraData)
	if action == "Collected" then
		showSpellSlot(abilityName, iconId, extraData)
	elseif action == "UpdateCharges" then
		updateSpellCharges(extraData)
	elseif action == "CaosBlastCancelled" then
		caosBlastCancelled = true
	end
end)

LocalPlayer:GetAttributeChangedSignal("StoredSpell"):Connect(function()
	if not LocalPlayer:GetAttribute("StoredSpell") and hasStoredSpell then
		hideSpellSlot()
	end
end)

UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if input.KeyCode == Enum.KeyCode.V or input.KeyCode == Enum.KeyCode.DPadUp then castSpell() end
end)

mainFrame.MouseButton1Click:Connect(function() castSpell() end)

LocalPlayer.CharacterAdded:Connect(function() 
	hideSpellSlot()
	cleanupActiveConns()
end)

if LocalPlayer.PlayerGui:FindFirstChild("stats") then
	LocalPlayer.PlayerGui.stats:GetAttributeChangedSignal("currentActiveDevice"):Connect(updateSlotPosition)
end

-- =========================================================================
-- MOTOR UNIVERSAL PARA HABILIDADES CUSTOM DE LOS LOADOUTS EN CUALQUIER PERSONAJE
-- =========================================================================
local SPELL_COOLDOWN_NAMES = {
	speedBoost = "creamSpeedBoostCooldown",
	grandSlam = "thiefGrandSlamCooldown",
	spinSlash = "thiefSpinSlashCooldown",
	overheal = "creamOverhealCooldown",
	slide = "rougeSlideCooldown",
	dropDash = "sonicDropDashCooldown",
	peelOut = "sonicPeelOutCooldown",
	fireTornado = "blazeFireTornadoCooldown",
	heatWave = "blazeHeatWaveCooldown",
	armCannon = "tailsArmCannonCooldown",
	homingAttack = "shadowHomingAttackCooldown",
	punch = "knucklesPunchCooldown",
	block = "knucklesBlockCooldown",
	shield = "sallyShieldCooldown",
	shieldShare = "sallyShieldShareCooldown",
	barrier = "silverBarrierCooldown",
	speedRadius = "silverSpeedRadiusCooldown",
	flashbang = "rougeFlashbangCooldown",
	sensors = "rougeSensorCooldown",
	remoteTrap = "rougeRemoteTrapCooldown",
	grapple = "metalsonicGrappleCooldown",
	push = "metalsonicPushCooldown",
	selfDestruct = "metalsonicSelfDestructCooldown",
	orb = "silverOrbCooldown",
	fly = "tailsdollFlyCooldown",
	grab = "vanillaGrabCooldown",
	caosSpear = "lilacCaosSpearCooldown",
	caosBlast = "lilacCaosBlastCooldown",
	slashCounter = "thiefSlashCounterCooldown",
	ringBlade = "sallyRingBladeCooldown"
}

_G.CastCustomLoadoutSpell = function(spellName, inputState)
	local char = LocalPlayer.Character
	if not char or char:HasTag("stunned") or char:HasTag("dead") or char:HasTag("downed") then return end

	-- [SESION 37b] DESVIO PURSUITCORE ==========================================
	-- El HUD de habilidades del TD ahora muestra botones para Dante (E =
	-- quickSwing, Q = wingbeat, anadidos en abilities/init.luau). Antes este
	-- hook mandaba esos nombres por thiefRemote ("CastStoredSpell") y el
	-- servidor respondia "[SpellThief] Fase de habilidad no implementada:
	-- quickSwing" — son MOVES de PursuitCore, no hechizos del ladron. Aqui los
	-- interceptamos y disparamos el moveset correspondiente EXACTAMENTE como
	-- lo hace el InputControl copiado (rama cliente local + eco al servidor
	-- via su ServerRemote), para que el boton del HUD TD y las teclas E/Q
	-- hagan LO MISMO. Los nombres de hechizo reales siguen su camino normal.
	if inputState == Enum.UserInputState.Begin
		and (spellName == "quickSwing" or spellName == "wingbeat") then
		local pursuitMove = nil
		local teamFolder = ReplicatedStorage:FindFirstChild("CharacterMovesets")
			and (ReplicatedStorage.CharacterMovesets:FindFirstChild(char:GetAttribute("PursuitTeam") or "Users") or ReplicatedStorage.CharacterMovesets.Users)
		if teamFolder then
			local movesetName = (spellName == "quickSwing") and "Quick Swing" or "Wingbeat"
			local moveScript = teamFolder:FindFirstChild(movesetName)
			-- [S37] Wingbeat es CARPETA con init.luau dentro: resolver igual
			-- que el host (IsA ModuleScript solo rechazaba la carpeta).
			if moveScript and not moveScript:IsA("ModuleScript") and moveScript:IsA("Folder") then
				local inner = moveScript:FindFirstChild("init")
				if inner and inner:IsA("ModuleScript") then
					moveScript = inner
				end
			end
			if moveScript and moveScript:IsA("ModuleScript") then
				local okReq, moveset = pcall(function()
					return require(moveScript)
				end)
				if okReq and type(moveset) == "table" and type(moveset.Function) == "function" then
					pursuitMove = moveset
				end
			end
		end
		if pursuitMove then
			-- rama CLIENTE del moveset (misma que dispara el InputControl)
			pcall(function()
				pursuitMove.Function(LocalPlayer)
			end)
			-- eco al servidor (mismo efecto que ServerRemote:FireServer(v1)
			-- del InputControl: el host S37 corre la rama server del move)
			local backpack = LocalPlayer:FindFirstChild("Backpack")
			local inputControl = backpack and backpack:FindFirstChild("InputControl")
			local serverRemote = inputControl and inputControl:FindFirstChild("ServerRemote")
			if serverRemote and serverRemote:IsA("RemoteEvent") then
				serverRemote:FireServer(pursuitMove)
			end
			-- feedback visual corto del boton (no hay thief-cooldown para moves)
			setNativeButtonState(spellName, true)
			task.delay(0.25, function()
				setNativeButtonState(spellName, false)
			end)
		else
			warn("[PursuitCore] HUD TD: moveset de '" .. tostring(spellName) .. "' no resoluble — el boton TD lo ignora (usa las teclas E/Q).")
		end
		return
	end
	-- ===========================================================================

	if inputState == Enum.UserInputState.Begin then
		if isCasting then return end

		local cdName = SPELL_COOLDOWN_NAMES[spellName]
		local myDisplay = game:GetService("ReplicatedStorage").displayPlayers:FindFirstChild(LocalPlayer.Name)

		if cdName and myDisplay and myDisplay:FindFirstChild("cooldowns") then
			if myDisplay.cooldowns:FindFirstChild(cdName) or myDisplay.cooldowns:FindFirstChild("local_" .. cdName) then
				return
			end
			local val = Instance.new("NumberValue")
			val.Name = "local_" .. cdName
			val.Parent = myDisplay.cooldowns
			game:GetService("Debris"):AddItem(val, 1)
		end

		setNativeButtonState(spellName, true)

		local isTwoPhaseSpell = playLocalAbilityEffects(spellName)

		if not isTwoPhaseSpell then
			local targetPos = nil
			local mouse = LocalPlayer:GetMouse()
			if mouse and mouse.Hit then
				targetPos = mouse.Hit.Position
			else
				if char.PrimaryPart then
					targetPos = char.PrimaryPart.Position + (char.PrimaryPart.CFrame.LookVector * 15)
				end
			end
			thiefRemote:FireServer("CastStoredSpell", targetPos, spellName)

			task.delay(0.5, function()
				setNativeButtonState(spellName, false)
				if spellName ~= "caosSpear" and spellName ~= "caosBlast" then
					thiefRemote:FireServer("ApplyCustomCooldown", spellName)
				end
			end)
		end
	end
end

print("[SpellThief UI]: Motor Dinámico de HUD activado para todos los jugadores.")

-- =========================================================================
-- DEBUG GUI PARA TESTERS Y AMY PRIME
-- =========================================================================
local ATTR_DEBUG_X = "SpellThiefDebug_X"
local ATTR_DEBUG_Y = "SpellThiefDebug_Y"

local savedDebugX = LocalPlayer:GetAttribute(ATTR_DEBUG_X)
local savedDebugY = LocalPlayer:GetAttribute(ATTR_DEBUG_Y)

local startDebugPos = UDim2.new(0, 10, 0.5, -150)
if savedDebugX and savedDebugY then
	local xOff = LocalPlayer:GetAttribute(ATTR_DEBUG_X .. "_Off") or 0
	local yOff = LocalPlayer:GetAttribute(ATTR_DEBUG_Y .. "_Off") or 0
	startDebugPos = UDim2.new(savedDebugX, xOff, savedDebugY, yOff)
end

local debugScreenGui = Instance.new("ScreenGui")
debugScreenGui.Name = "SpellThiefDebugGUI"
debugScreenGui.ResetOnSpawn = false
debugScreenGui.Parent = playerGui

local debugWrapper = Instance.new("Frame")
debugWrapper.Name = "SpellDebugWrapper"
debugWrapper.Size = UDim2.new(0, 150, 0, 325)
debugWrapper.Position = startDebugPos
debugWrapper.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
debugWrapper.BorderSizePixel = 2
debugWrapper.BorderColor3 = Color3.fromRGB(0, 255, 255)
debugWrapper.Visible = false
debugWrapper.Parent = debugScreenGui

local titleBar = Instance.new("TextLabel")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 25)
titleBar.BackgroundColor3 = Color3.fromRGB(0, 255, 255)
titleBar.TextColor3 = Color3.fromRGB(0, 0, 0)
titleBar.Text = "SPELL PANEL"
titleBar.Font = Enum.Font.FredokaOne
titleBar.TextSize = 14
titleBar.Active = true
titleBar.Parent = debugWrapper

local debugFrame = Instance.new("ScrollingFrame")
debugFrame.Name = "SpellDebugMenu"
debugFrame.Size = UDim2.new(1, 0, 1, -25)
debugFrame.Position = UDim2.new(0, 0, 0, 25)
debugFrame.BackgroundTransparency = 1
debugFrame.ScrollBarThickness = 4
debugFrame.Parent = debugWrapper

local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 2)
layout.Parent = debugFrame

layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	debugFrame.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y)
end)

local dragging, dragInput, dragStart, lastPos

titleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		lastPos = debugWrapper.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
				LocalPlayer:SetAttribute(ATTR_DEBUG_X, debugWrapper.Position.X.Scale)
				LocalPlayer:SetAttribute(ATTR_DEBUG_Y, debugWrapper.Position.Y.Scale)
				LocalPlayer:SetAttribute(ATTR_DEBUG_X .. "_Off", debugWrapper.Position.X.Offset)
				LocalPlayer:SetAttribute(ATTR_DEBUG_Y .. "_Off", debugWrapper.Position.Y.Offset)
			end
		end)
	end
end)

titleBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		debugWrapper.Position = UDim2.new(lastPos.X.Scale, lastPos.X.Offset + delta.X, lastPos.Y.Scale, lastPos.Y.Offset + delta.Y)
	end
end)

local spellsToTest = {
	"speedBoost", "overheal", "shield", "shieldShare", "slide", 
	"flashbang", "sensors", "punch", "block", "barrier", 
	"speedRadius", "fireTornado", "heatWave", "dropDash", 
	"peelOut", "armCannon", "homingAttack", "fly", "remoteTrap", "push", "grapple", "selfDestruct"
}

for _, spell in ipairs(spellsToTest) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 25)
	btn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Text = spell
	btn.Font = Enum.Font.SourceSansBold
	btn.TextSize = 14
	btn.Parent = debugFrame

	btn.MouseButton1Click:Connect(function()
		thiefRemote:FireServer("DebugGiveSpell", spell)
	end)
end

local function checkDebugVisibility()
	if RunService:IsStudio() then
		debugWrapper.Visible = true
		return
	end
	local isLMS = ReplicatedStorage:GetAttribute("LMSActive") == true
	local char = LocalPlayer.Character
	local isAllowedClass = false
	if char then
		if char:GetAttribute("IsAmyPrime") == true or char:GetAttribute("DivaDoll") == true or char:GetAttribute("IsSallyTrue") == true or char:HasTag("amyrosefrontier") or char:HasTag("amyspectr") or char:HasTag("sallyspect") then
			isAllowedClass = true
		end
	end
	debugWrapper.Visible = (isLMS and isAllowedClass)
end

ReplicatedStorage:GetAttributeChangedSignal("LMSActive"):Connect(checkDebugVisibility)
LocalPlayer.CharacterAdded:Connect(function(char)
	char:GetAttributeChangedSignal("IsAmyPrime"):Connect(checkDebugVisibility)
	char:GetAttributeChangedSignal("DivaDoll"):Connect(checkDebugVisibility)
	char:GetAttributeChangedSignal("IsSallyTrue"):Connect(checkDebugVisibility)
	task.wait(0.5)
	checkDebugVisibility()
end)

if LocalPlayer.Character then
	LocalPlayer.Character:GetAttributeChangedSignal("IsAmyPrime"):Connect(checkDebugVisibility)
	LocalPlayer.Character:GetAttributeChangedSignal("DivaDoll"):Connect(checkDebugVisibility)
	LocalPlayer.Character:GetAttributeChangedSignal("IsSallyTrue"):Connect(checkDebugVisibility)
end

checkDebugVisibility()