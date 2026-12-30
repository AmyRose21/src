--[[
    MAP OBJECTS  (client side)

    Client behaviour of the interactive map objects: springs (trampolines), red
    rings, turrets and the exit / dull / EXE ring indicators. StarterGui/client/
    init.client.luau calls setObjects once during the client set-up; every other
    export is internal to this module (springs and rings are wired as the map's
    descendants stream in, turrets through the "turret" tag).

    Original file note: [MODIFIED] definitive fix for infinite yields, global map
    scanner and trampoline debug. String literals (Spanish text and emoji included)
    are kept byte-identical; comments were translated from Spanish.

    setObjects(...) arguments (from StarterGui/client/init.client.luau):
      localPlayer         Player             (not used)
      currentCamera       Camera             (not used)
      character           Model              the local player's character ("exe" tag checks, morphed)
      humanoid            Humanoid           character.Humanoid (Died resets a used spring)
      humanoidRootPart    Part               (not used)
      soundService        SoundService       soundService.soundEffects is the SoundGroup of the created sounds
      runService          RunService
      tweenService        TweenService
      collectionService   CollectionService
      debris              Debris
      stats               Folder             PlayerGui.stats (isStunned / isDead / reactorZone attributes)
      actionsRemote       RemoteEvent        remotes.actions ("playSpringSound", "ringCollected")
      displayPlayers      Folder             ReplicatedStorage.displayPlayers
      currentMap          Folder             workspace.game.currentMap (its first Folder / Model is the map)
      replicationRemote   RemoteEvent        (not used)
      localStorage        Folder             ReplicatedStorage.localStorage (arrow template for the ring indicator)
      indicatorsShortcuts module             indicators/shortcuts (createDirectionalIndicator / removeSpecificDirectionalIndicator)

    Other exports, argument roles read from the call sites inside this module:
      checkSpringAssets(springModel)                       wires a "spring" model once controller / main / pad / hitbox exist
      setSpring(controller, main, pad, hitbox, debugSpring) controller: part with the Animator; pad: part holding "position" / "attachment";
                                                          debugSpring == true keeps the pad's attachments / beams visible
      checkRingAssets(ringModel) / setRing(ringModel, hitbox, controller, ring, main)
      lookForMapObjects() / findCurrentMap()              scan the current map for springs and rings
      setTurret(turretModel)                              aims the turret at its settings.target
      indicateRing(ringModel, color, show, reactorZones, directionalIndicator)
      showRing(ringModel, color, directionalIndicator) / hideRing(ringModel)
]]
local objects = {}

function objects.setObjects(_, _, character, humanoid, _, soundService, runService, tweenService, collectionService, debris, stats, actionsRemote, displayPlayers, currentMap, _, localStorage, indicatorsShortcuts)
	local localDisplayFolder = nil -- assigned when the local character morphs, never read (kept from the decompiled file)
	local currentMapFolder = nil -- set by findCurrentMap()
	local arrowBobInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, math.huge, true, 0)
	local turretAimInfo = TweenInfo.new(0.25, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local arrowBobTween = nil

	local springAnimation = Instance.new("Animation")
	springAnimation.AnimationId = "rbxassetid://" .. 131844718297148 -- trampolin
	local ringAnimation = Instance.new("Animation")
	ringAnimation.AnimationId = "rbxassetid://" .. 71159279017345 -- red rings

	local springsDescendantAddedConnection = nil
	local ringsDescendantAddedConnection = nil
	local mapDescendantAddedConnection = nil
	local mapDestroyingConnection = nil
	local morphedAddedConnection = nil
	local turretAddedConnection = nil -- assigned below, never read (kept from the decompiled file)

	function objects.checkSpringAssets(springModel)
		if springModel:GetAttribute("SpringInitialized") then return end

		local controller = springModel:FindFirstChild("controller")
		local main = springModel:FindFirstChild("main")
		local pad = springModel:FindFirstChild("pad")
		local hitbox = springModel:FindFirstChild("hitbox")

		if controller and main and pad and hitbox then
			springModel:SetAttribute("SpringInitialized", true)
			print("🔧 [SPRING INIT] Trampolín activado:", springModel:GetFullName())
			objects.setSpring(controller, main, pad, hitbox)
		else
			local childAddedConnection = nil
			-- placeholder holder; the matching copy is the undeclared global below (see the note)
			local _destroyingConnection = nil
			childAddedConnection = springModel.ChildAdded:Connect(function(addedChild)
				if springModel:GetAttribute("SpringInitialized") then return end

				if addedChild.Name == "controller" then controller = addedChild
				elseif addedChild.Name == "main" then main = addedChild
				elseif addedChild.Name == "pad" then pad = addedChild
				elseif addedChild.Name == "hitbox" then hitbox = addedChild end

				if controller and main and pad and hitbox then
					springModel:SetAttribute("SpringInitialized", true)
					print("🔧 [SPRING INIT] Trampolín ensamblado y activado:", springModel:GetFullName())
					objects.setSpring(controller, main, pad, hitbox)
				end
			end)

			-- BUG kept on purpose: springDestroyingConnection is NOT declared anywhere in the decompiled
			-- file, so it is a global of this module's environment that every spring taking this
			-- path shares (destroying one spring disconnects the stored connection of the last one).
			springDestroyingConnection = springModel.Destroying:Connect(function()
				if springDestroyingConnection then
					springDestroyingConnection:Disconnect()
					springDestroyingConnection = nil
				end
				if childAddedConnection then
					childAddedConnection:Disconnect()
					childAddedConnection = nil
				end
			end)
		end
	end

	function objects.setSpring(controller, main, pad, hitbox, debugSpring)
		-- We add a Timeout (3s) so the script does not hang if the part is missing
		local position = pad:WaitForChild("position", 3)
		local attachment = pad:WaitForChild("attachment", 3)

		if not position or not attachment then
			warn("❌[SPRING ERROR] Trampolín defectuoso, le falta position o attachment:", pad.Parent:GetFullName())
			return
		end

		if pad:FindFirstChild("springSound") == nil then
			local springSound = Instance.new("Sound")
			springSound.Name = "springSound"
			springSound.SoundId = "rbxassetid://" .. 92245411686015
			springSound.Volume = 1.5
			springSound.SoundGroup = soundService.soundEffects
			springSound.Parent = pad
		end

		local bounceAnimation = controller:LoadAnimation(springAnimation)
		local diedConnection = nil
		local touchedConnection = nil
		local bouncingCharacters = {}
		local localPlayerBouncing = false
		local bounceCooldown = 5
		local originalPadColor = pad.Color

		main.Transparency = 1
		hitbox.Transparency = 1

		if debugSpring ~= true then
			for _, child in pairs(pad:GetChildren()) do
				if child.ClassName == "Attachment" then
					child.Visible = false
				elseif child.ClassName == "Beam" then
					child.Enabled = false
				end
			end
		end

		diedConnection = humanoid.Died:Connect(function()
			if diedConnection then
				diedConnection:Disconnect()
				diedConnection = nil
			end
			if touchedConnection then
				touchedConnection:Disconnect()
				touchedConnection = nil
			end
			pad.Color = originalPadColor
		end)

		touchedConnection = hitbox.Touched:Connect(function(hitPart)
			print("🚀 [SPRING TOUCH] Algo tocó el trampolín:", hitPart.Name)

			local localPlayer = game.Players.LocalPlayer
			local localChar = localPlayer.Character

			-- [NESTED RIGS FIX] Before: FindFirstAncestorOfClass("Model") returned
			-- the rig's sub-model ("torso" / "lower") (custom bodies use sub-models)
			-- and never reached the root character: the trampoline DETECTED the touch
			-- but the validation stayed at "Valido: false" and launched nobody. Now:
			--   1) Ability hitboxes (hammerSpinHitbox, spindashHitbox, chargeHitbox,
			--      homingAttackHitbox, pushHitbox, etc.) do NOT trigger the bounce:
			--      it avoids accidental impulses when passing nearby with the hammer.
			--   2) If the part belongs to YOUR character, it is you
			--      (works with any depth of sub-models).
			--   3) If not, walk up the Model chain until finding a decoy
			--      (tag "decoy") or a player (display).
			local hitCharacter = nil

			if string.find(hitPart.Name:lower(), "hitbox", 1, true) then
				return
			end

			if localChar and localChar:IsAncestorOf(hitPart) then
				hitCharacter = localChar
			else
				local ancestorModel = hitPart:FindFirstAncestorOfClass("Model")
				while ancestorModel do
					if collectionService:HasTag(ancestorModel, "decoy") then
						hitCharacter = ancestorModel
						break
					end
					if displayPlayers:FindFirstChild(ancestorModel.Name) then
						hitCharacter = ancestorModel
						break
					end
					ancestorModel = ancestorModel:FindFirstAncestorOfClass("Model")
				end
			end

			if not hitCharacter then return end

			-- Ignore decoys
			if collectionService:HasTag(hitCharacter, "decoy") then
				if table.find(bouncingCharacters, hitCharacter) == nil then
					table.insert(bouncingCharacters, hitCharacter)
					bounceAnimation:Play(0.2)
					pad.springSound:Play()
					attachment.smoke:Emit(15)
					task.delay(2, function()
						local idx = table.find(bouncingCharacters, hitCharacter)
						if idx then table.remove(bouncingCharacters, idx) end
					end)
				end
				return
			end

			local bounceCharacter = nil
			local bounceDisplay = nil
			local bounceRootPart = nil

			if hitCharacter == localChar then
				bounceCharacter = localChar
				bounceDisplay = displayPlayers:FindFirstChild(localPlayer.Name)
				bounceRootPart = localChar:FindFirstChild("HumanoidRootPart")
			elseif displayPlayers:FindFirstChild(hitCharacter.Name) then
				bounceCharacter = hitCharacter
				bounceDisplay = displayPlayers:FindFirstChild(bounceCharacter.Name)
				bounceRootPart = bounceCharacter:FindFirstChild("HumanoidRootPart")
			end

			print("⚙️ [SPRING VALIDATION] Identificando a:", hitCharacter.Name, "| Valido:", bounceCharacter ~= nil, "| Display:", bounceDisplay ~= nil, "| Root:", bounceRootPart ~= nil)

			if bounceCharacter ~= nil and bounceDisplay ~= nil and bounceRootPart ~= nil then
				local isStunned = stats:GetAttribute("isStunned") == true
				local isDead = stats:GetAttribute("isDead") == true
				local isGrabbed = bounceDisplay:FindFirstChild("grabbing") or bounceDisplay:FindFirstChild("grabbed")
				local hasLunge = bounceRootPart:FindFirstChild("lunge") or bounceRootPart:FindFirstChild("knockback")

				print("⚖️ [SPRING STATUS] Stun:", isStunned, "Dead:", isDead, "Grab:", isGrabbed ~= nil, "Lunge/KB:", hasLunge ~= nil)

				if not isGrabbed and (bounceCharacter ~= localChar or (not isStunned and not isDead)) and not hasLunge then

					if bounceCharacter == localChar and localPlayerBouncing == false then
						print("✅ [SPRING ACTIVATE] ¡Lanzando al jugador local!")
						localPlayerBouncing = true

						if actionsRemote and actionsRemote.FireServer then
							actionsRemote:FireServer("playSpringSound", pad)
						end

						attachment.smoke:Emit(15)
						pad.Color = Color3.fromRGB(0, 0, 0)

						local springWorldPosition = position.WorldPosition
						for _, child in pairs(bounceRootPart:GetChildren()) do
							if child:IsA("LinearVelocity") or child:IsA("BodyVelocity") then
								if child:IsA("LinearVelocity") then
									child.Enabled = false
								elseif child:IsA("BodyVelocity") then
									-- We save the original MaxForce to restore it after the jump
									if not child:GetAttribute("OriginalMaxForce") then
										child:SetAttribute("OriginalMaxForce", child.MaxForce)
									end
									child.MaxForce = Vector3.new(0, 0, 0) -- We safely turn off the BodyVelocity force
								end
								if child.Name == "springBoost" then child:Destroy() end
							end
						end

						local linearVelocity = Instance.new("LinearVelocity")
						linearVelocity.Name = "springBoost"

						local targetAttachment = bounceRootPart:FindFirstChild("RootAttachment") or bounceRootPart:FindFirstChildOfClass("Attachment")
						if not targetAttachment then
							targetAttachment = Instance.new("Attachment")
							targetAttachment.Name = "SpringAttachmentFallback"
							targetAttachment.Parent = bounceRootPart
						end

						linearVelocity.Attachment0 = targetAttachment
						linearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
						linearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
						linearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
						linearVelocity.MaxAxesForce = Vector3.new(0, 100000, 0)

						local customForce = (controller.Parent and controller.Parent:GetAttribute("BounceForce")) or 70
						linearVelocity.VectorVelocity = Vector3.new(0, customForce, 0)
						linearVelocity.Parent = bounceRootPart

						-- [TRAMPOLINE ON THE GROUND FIX] A Humanoid in the Running state pins its
						-- Y velocity to 0 and overpowered the LinearVelocity: that is why the
						-- trampoline did not launch you when touched while standing on the ground
						-- (but did in the air, because in Freefall it no longer fights).
						-- Solution: switch the humanoid to Freefall when the impulse is created +
						-- a lift-off nudge on the first frame so nothing brakes it.
						local bounceHumanoid = (bounceRootPart.Parent and bounceRootPart.Parent:FindFirstChildOfClass("Humanoid")) or nil
						if bounceHumanoid then
							pcall(function()
								bounceHumanoid:ChangeState(Enum.HumanoidStateType.Freefall)
							end)
						end
						local assemblyVelocity = bounceRootPart.AssemblyLinearVelocity
						bounceRootPart.AssemblyLinearVelocity = Vector3.new(assemblyVelocity.X, math.max(assemblyVelocity.Y, customForce), assemblyVelocity.Z)

						local activateTime = tick()

						-- [VANILLA POWER FIX] The height of the pad's 'position' IS the per-map
						-- tuning of the vanilla trampolines: the original cut (|currentHeight| < 8)
						-- released the impulse on REACHING that height and capped them. The 100%
						-- physical cut of the ground fix removed that cap and now the ramp
						-- overshoots by ~78 studs above the 'position' (that is why the
						-- already-tuned trampolines hit harder than they should). We capture
						-- the relative height AT THE MOMENT OF THE TOUCH to give them back the
						-- original cap ONLY when the touch comes from below the 'position' (the
						-- per-map tuned case), without touching the ground / 1.0-OM maps case
						-- that the ground fix solved.
						local touchHeight = math.floor(springWorldPosition.Y - bounceRootPart.Position.Y)
						local boostConnection = nil
						local _linearVelocityDestroyingConnection = nil
						boostConnection = runService.RenderStepped:Connect(function()
							if not bounceRootPart or not bounceRootPart.Parent or not linearVelocity.Parent then
								if boostConnection then boostConnection:Disconnect() end
								return
							end

							local baseForce = (controller.Parent and controller.Parent:GetAttribute("BounceForce")) or 70
							local currentHeight = math.floor(springWorldPosition.Y - bounceRootPart.Position.Y)

							linearVelocity.VectorVelocity = Vector3.new(0, math.floor(currentHeight * 0.9 + baseForce), 0)

							-- [TRAMPOLINE ON THE GROUND + VANILLA POWER FIX] Dual cut:
							-- * Classic touch from below (touchHeight >= 8, root 8+ studs
							--   under the 'position'): ORIGINAL CAP restored, the impulse
							--   is released on REACHING the 'position' (currentHeight < 8). This
							--   gives the vanilla trampolines back their per-map tuned power.
							-- * Touch at surface level or from above the 'position' (touchHeight < 8,
							--   shots from the ground and 1.0/OM maps): 100% physical cut of the
							--   ground fix (0.3s without going up), the one that fixed the
							--   lift-off from the ground.
							-- The physical cut also remains as a safety net for the classic
							-- case (a ceiling that blocks the ascent and leaves you hanging).
							if (touchHeight >= 8 and currentHeight < 8) or (tick() - activateTime > 0.3 and bounceRootPart.AssemblyLinearVelocity.Y <= 0) then
								linearVelocity:Destroy()
							end
						end)

						-- The cleanup callback below closes over copies of the two locals above
						-- (block kept from the decompiled file)
						do
							local boostConnectionCopy, linearVelocityDestroyingConnection = boostConnection, _linearVelocityDestroyingConnection
							linearVelocityDestroyingConnection = linearVelocity.Destroying:Connect(function()
								if linearVelocityDestroyingConnection then
									linearVelocityDestroyingConnection:Disconnect()
									linearVelocityDestroyingConnection = nil
								end
								if boostConnectionCopy then
									boostConnectionCopy:Disconnect()
									boostConnectionCopy = nil
								end
								if bounceRootPart then
									for _, child in pairs(bounceRootPart:GetChildren()) do
										if (child:IsA("LinearVelocity") or child:IsA("BodyVelocity")) and child.Name ~= "springBoost" then
											-- [PEEL OUT / DROP DASH FIX] We safely turn the physics back on
											if child:IsA("LinearVelocity") then
												child.Enabled = true
											elseif child:IsA("BodyVelocity") then
												local origForce = child:GetAttribute("OriginalMaxForce")
												child.MaxForce = origForce or Vector3.new(100000, 100000, 100000)
												child:SetAttribute("OriginalMaxForce", nil) -- Clear the backup attribute
											end
										end
									end
								end
							end)

							debris:AddItem(linearVelocity, 1)

							bounceCooldown = collectionService:HasTag(localChar, "exe") and 2 or 5
							task.delay(bounceCooldown, function()
								pad.Color = originalPadColor
								localPlayerBouncing = false
							end)
						end

					elseif bounceCharacter ~= localChar and table.find(bouncingCharacters, bounceCharacter) == nil then
						table.insert(bouncingCharacters, bounceCharacter)
						bounceAnimation:Play(0.2)
						pad.springSound:Play()
						attachment.smoke:Emit(15)

						bounceCooldown = collectionService:HasTag(bounceCharacter, "exe") and 2 or 5
						task.delay(bounceCooldown, function()
							local idx = table.find(bouncingCharacters, bounceCharacter)
							if idx then table.remove(bouncingCharacters, idx) end
						end)
					end
				else
					print("🛑 [SPRING] Rechazado por validaciones de estado (Stun, Muerte, Lunge o Grab).")
				end
			end
		end)
	end

	task.spawn(function()
		if game:GetService("RunService"):IsStudio() then
			local success, response = pcall(function()
				return workspace.game:WaitForChild("structure", 3)
			end)

			if success and response then
				local springInStructure = response:FindFirstChild("spring")
				if springInStructure then
					objects.checkSpringAssets(springInStructure)
				end
			end
		end
	end)

	function objects.checkRingAssets(ringModel)
		local hitbox = ringModel:FindFirstChild("hitbox")
		local controller = ringModel:FindFirstChild("controller")
		local ring = ringModel:FindFirstChild("ring")
		local main = ringModel:FindFirstChild("main")

		if hitbox ~= nil and controller ~= nil and ring ~= nil and main ~= nil then
			objects.setRing(ringModel, hitbox, controller, ring, main)
		else
			local childAddedConnection = nil
			-- placeholder holder; the matching copy is the undeclared global below (see the note)
			local _destroyingConnection = nil
			childAddedConnection = ringModel.ChildAdded:Connect(function(addedChild)
				if addedChild.Name == "hitbox" then hitbox = addedChild
				elseif addedChild.Name == "controller" then controller = addedChild
				elseif addedChild.Name == "ring" then ring = addedChild
				elseif addedChild.Name == "main" then main = addedChild end

				if hitbox ~= nil and controller ~= nil and ring ~= nil and main ~= nil then
					objects.setRing(ringModel, hitbox, controller, ring, main)
				end
			end)

			-- BUG kept on purpose: ringDestroyingConnection is NOT declared anywhere in the decompiled
			-- file, so it is a global of this module's environment that every ring taking this path
			-- shares (destroying one ring disconnects the stored connection of the last one).
			ringDestroyingConnection = ringModel.Destroying:Connect(function()
				if ringDestroyingConnection then
					ringDestroyingConnection:Disconnect()
					ringDestroyingConnection = nil
				end
				if childAddedConnection then
					childAddedConnection:Disconnect()
					childAddedConnection = nil
				end
			end)
		end
	end

	function objects.setRing(ringModel, hitbox, controller, ring, main)
		local collected = false
		local touchedConnection = nil
		if hitbox.Color == Color3.fromRGB(255, 0, 0) then
			local pickedSound = Instance.new("Sound")
			pickedSound.Name = "picked"
			pickedSound.SoundId = "rbxassetid://" .. 1044837777
			pickedSound.Volume = 0.6
			pickedSound.SoundGroup = soundService.soundEffects
			pickedSound.Parent = ring
			local loopSound = Instance.new("Sound")
			loopSound.Looped = true
			loopSound.Name = "sfx"
			loopSound.SoundId = "rbxassetid://9126656749"
			loopSound.Volume = 2
			loopSound.SoundGroup = soundService.soundEffects
			loopSound.Parent = ring
			loopSound:Play()
			hitbox.Color = Color3.fromRGB(0, 255, 0)
			hitbox.Transparency = 1
			main.Transparency = 1
			controller:LoadAnimation(ringAnimation):Play(0.2)
		end
		touchedConnection = hitbox.Touched:Connect(function(hitPart)
			local localChar = game.Players.LocalPlayer.Character
			local localDisplay = displayPlayers:FindFirstChild(game.Players.LocalPlayer.Name)

			if localChar and localChar:IsAncestorOf(hitPart) == true and localDisplay ~= nil and collected == false
			and collectionService:HasTag(localChar, "alive") and ring.Transparency ~= 1 then
				if ring.Color == Color3.fromRGB(255, 0, 0) and localDisplay:FindFirstChild("hallucinations") == nil then
					collected = true
					actionsRemote:FireServer("ringCollected", ringModel)
					ring.Transparency = 1
					ring.light.Enabled = false
					ring.attachment.sparkles:Emit(50)
					ring.picked:Play()
					return
				elseif ring.Color == Color3.fromRGB(255, 176, 0) then
					collected = true
					actionsRemote:FireServer("ringCollected", ringModel)
					ring.Transparency = 1
					ring.light.Enabled = false
					ring.attachment.sparkles:Emit(50)
					ring.picked:Play()
				end
			end
		end)
	end

	function objects.lookForMapObjects()
		objects.findCurrentMap()
		if currentMapFolder ~= nil then
			print("🗺️[MAP SCAN] Iniciando escaneo de mapa para:", currentMapFolder.Name)

			local defaultFolder = currentMapFolder:FindFirstChild("default")

			if defaultFolder then
				local springsFolder = defaultFolder:FindFirstChild("springs")
				local ringsFolder = defaultFolder:FindFirstChild("rings")

				if springsFolder then
					print("✅ [MAP SCAN] Carpeta 'springs' encontrada!")
					for _, descendant in pairs(springsFolder:GetDescendants()) do
						if descendant.Name == "spring" then objects.checkSpringAssets(descendant) end
					end
					springsDescendantAddedConnection = springsFolder.DescendantAdded:Connect(function(descendant)
						if descendant.Name == "spring" then objects.checkSpringAssets(descendant) end
					end)
				end

				if ringsFolder then
					for _, descendant in pairs(ringsFolder:GetDescendants()) do
						if descendant.Name == "red ring" then objects.checkRingAssets(descendant) end
					end
					ringsDescendantAddedConnection = ringsFolder.DescendantAdded:Connect(function(descendant)
						if descendant.Name == "red ring" then objects.checkRingAssets(descendant) end
					end)
				end
			end

			-- [NEW] Safe global scan (looks for loose springs that are not inside the 'springs' folder)
			print("🌐 [MAP SCAN] Escaneo secundario global en progreso...")
			for _, obj in ipairs(currentMapFolder:GetDescendants()) do
				if obj.Name == "spring" then
					objects.checkSpringAssets(obj)
				elseif obj.Name == "red ring" then
					objects.checkRingAssets(obj)
				end
			end

			mapDescendantAddedConnection = currentMapFolder.DescendantAdded:Connect(function(desc)
				if desc.Name == "spring" then
					objects.checkSpringAssets(desc)
				elseif desc.Name == "red ring" then
					objects.checkRingAssets(desc)
				end
			end)

			if currentMapFolder then
				mapDestroyingConnection = currentMapFolder.Destroying:Connect(function()
					if mapDestroyingConnection then
						mapDestroyingConnection:Disconnect()
						mapDestroyingConnection = nil
					end
					if springsDescendantAddedConnection then
						springsDescendantAddedConnection:Disconnect()
						springsDescendantAddedConnection = nil
					end
					if ringsDescendantAddedConnection then
						ringsDescendantAddedConnection:Disconnect()
						ringsDescendantAddedConnection = nil
					end
					if mapDescendantAddedConnection then
						mapDescendantAddedConnection:Disconnect()
						mapDescendantAddedConnection = nil
					end
				end)
			end
		end
	end

	function objects.findCurrentMap()
		if currentMap:FindFirstChildOfClass("Folder") then
			currentMapFolder = currentMap:FindFirstChildOfClass("Folder")
		elseif currentMap:FindFirstChildOfClass("Model") then
			currentMapFolder = currentMap:FindFirstChildOfClass("Model")
		else
			currentMapFolder = nil
		end
		return currentMapFolder
	end

	function objects.setTurret(turretModel)
		local primaryPart = turretModel.PrimaryPart
		local settings = turretModel:WaitForChild("settings", 3)
		if not settings then return end
		local target = settings:WaitForChild("target", 3)
		if not target then return end

		local isAiming = false
		local aimTween = nil
		local aimConnection = nil
		local tagRemovedConnection = nil

		aimConnection = runService.RenderStepped:Connect(function()
			if isAiming == false then
				isAiming = true
				if target.Value ~= "none" and workspace:FindFirstChild(target.Value) then
					pcall(function()
						local targetRootPart = workspace[target.Value].HumanoidRootPart
						local aimCFrame = CFrame.lookAt(primaryPart.Position,
							(Vector3.new(targetRootPart.Position.X, primaryPart.Position.Y, targetRootPart.Position.Z)))
						aimTween = tweenService:Create(primaryPart, turretAimInfo, {
							CFrame = aimCFrame
						})
						aimTween:Play()
					end)
				end
				task.wait(0.2)
				isAiming = false
			end
		end)
		tagRemovedConnection = collectionService:GetInstanceRemovedSignal("turret"):Connect(function(removedInstance)
			if removedInstance == turretModel then
				if tagRemovedConnection then
					tagRemovedConnection:Disconnect()
					tagRemovedConnection = nil
				end
				if aimConnection then
					aimConnection:Disconnect()
					aimConnection = nil
				end
			end
		end)
	end

	function objects.indicateRing(ringModel, color, show, reactorZones, directionalIndicator)
		local hitbox = ringModel:WaitForChild("hitbox", 3)
		local ring = ringModel:WaitForChild("ring", 3)
		local main = ringModel:WaitForChild("main", 3)

		if not hitbox or not ring or not main then return end

		local reactorZoneConnection = nil
		local ringTransparencyConnection = nil
		local ringModelDestroyingConnection = nil

		hitbox.Transparency = 1
		main.Transparency = 1

		if show == true then
			if reactorZones == nil then
				objects.showRing(ringModel, color, directionalIndicator)
			else
				local zoneMatches = false
				for _, zone in pairs(reactorZones) do
					if zoneMatches == false and stats:GetAttribute("reactorZone") == zone then
						zoneMatches = true
					end
				end
				if zoneMatches == true then
					objects.showRing(ringModel, color, directionalIndicator)
				end
				reactorZoneConnection = stats:GetAttributeChangedSignal("reactorZone"):Connect(function()
					local zoneMatches = false
					for _, zone in pairs(reactorZones) do
						if zoneMatches == false and stats:GetAttribute("reactorZone") == zone then
							zoneMatches = true
						end
					end
					if zoneMatches == true then
						objects.showRing(ringModel, color, directionalIndicator)
					else
						objects.hideRing(ringModel)
					end
				end)
			end

			ringTransparencyConnection = ring:GetPropertyChangedSignal("Transparency"):Connect(function()
				if ring.Transparency >= 1 then
					objects.hideRing(ringModel)
				end
			end)
		end
		ringModelDestroyingConnection = ringModel.Destroying:Connect(function()
			objects.hideRing(ringModel)
			if ringModelDestroyingConnection then
				ringModelDestroyingConnection:Disconnect()
				ringModelDestroyingConnection = nil
			end
			if ringTransparencyConnection then
				ringTransparencyConnection:Disconnect()
				ringTransparencyConnection = nil
			end
			if reactorZoneConnection then
				reactorZoneConnection:Disconnect()
				reactorZoneConnection = nil
			end
		end)
	end

	function objects.showRing(ringModel, color, directionalIndicator)
		if ringModel:FindFirstChild("ringHighlight") == nil then
			local highlight = Instance.new("Highlight")
			local arrow = localStorage.arrow:Clone()
			highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			highlight.OutlineColor = color
			highlight.FillColor = color
			highlight.Name = "ringHighlight"
			highlight.Parent = ringModel
			arrow.arrow.ImageColor3 = color
			arrow.Parent = ringModel
			arrowBobTween = tweenService:Create(arrow, arrowBobInfo, {
				StudsOffset = Vector3.new(0, 20, 0, 0)
			})
			arrowBobTween:Play()
			if directionalIndicator == true then
				indicatorsShortcuts.createDirectionalIndicator(ringModel, color, nil)
			end
		end
	end

	function objects.hideRing(ringModel)
		if ringModel:FindFirstChild("ringHighlight") then
			ringModel.ringHighlight:Destroy()
		end
		if ringModel:FindFirstChild("arrow") then
			ringModel.arrow:Destroy()
		end
		indicatorsShortcuts.removeSpecificDirectionalIndicator(ringModel)
	end

	collectionService:GetInstanceAddedSignal("exit"):Connect(function(exitRing)
		local mapFolder = currentMap:FindFirstChildOfClass("Folder") or currentMap:FindFirstChildOfClass("Model")
		if mapFolder and mapFolder.Name ~= "not perfect" then
			objects.indicateRing(exitRing, Color3.fromRGB(170, 255, 0), true, nil)
		else
			objects.indicateRing(exitRing, Color3.fromRGB(170, 255, 0), true, {"not perfect stage 2"})
		end
	end)

	collectionService:GetInstanceAddedSignal("dullRing"):Connect(function(dullRing)
		objects.indicateRing(dullRing, Color3.fromRGB(255, 255, 255), true, {"none", "stage collapse"}, true)
	end)

	collectionService:GetInstanceAddedSignal("exeRing"):Connect(function(exeRing)
		local exeAddedConnection = nil
		local exeRingRemovedConnection = nil
		if collectionService:HasTag(character, "exe") then
			objects.indicateRing(exeRing, Color3.fromRGB(255, 0, 0), true, {"not perfect stage 2"})
		else
			objects.indicateRing(exeRing, Color3.fromRGB(255, 0, 0), false, nil)
			exeAddedConnection = collectionService:GetInstanceAddedSignal("exe"):Connect(function(taggedCharacter)
				if taggedCharacter == character then
					objects.indicateRing(exeRing, Color3.fromRGB(255, 0, 0), true, {"not perfect stage 2"})
					if exeAddedConnection then
						exeAddedConnection:Disconnect()
						exeAddedConnection = nil
					end
				end
			end)
		end
		exeRingRemovedConnection = collectionService:GetInstanceRemovedSignal("exeRing"):Connect(function(removedInstance)
			if removedInstance == exeRing then
				if exeRingRemovedConnection then
					exeRingRemovedConnection:Disconnect()
					exeRingRemovedConnection = nil
				end
				if exeAddedConnection then
					exeAddedConnection:Disconnect()
					exeAddedConnection = nil
				end
			end
		end)
	end)

	currentMap.ChildAdded:Connect(function(addedChild)
		if addedChild.ClassName == "Folder" or addedChild.ClassName == "Model" then
			objects.lookForMapObjects()
		end
	end)

	morphedAddedConnection = collectionService:GetInstanceAddedSignal("morphed"):Connect(function(morphedCharacter)
		if morphedCharacter == character then
			localDisplayFolder = displayPlayers:WaitForChild(morphedCharacter.Name)
			if morphedAddedConnection then
				morphedAddedConnection:Disconnect()
				morphedAddedConnection = nil
			end
		end
	end)

	turretAddedConnection = collectionService:GetInstanceAddedSignal("turret"):Connect(function(turret)
		objects.setTurret(turret)
	end)

	for _, turret in pairs(collectionService:GetTagged("turret")) do
		objects.setTurret(turret)
	end

	for _, debugSpringModel in pairs(collectionService:GetTagged("debugSpring")) do
		local controller = debugSpringModel:FindFirstChild("controller")
		local main = debugSpringModel:FindFirstChild("main")
		local pad = debugSpringModel:FindFirstChild("pad")
		local hitbox = debugSpringModel:FindFirstChild("hitbox")
		objects.setSpring(controller, main, pad, hitbox, true)
	end

	if objects.findCurrentMap() ~= nil then
		objects.lookForMapObjects()
	end
end

return objects
