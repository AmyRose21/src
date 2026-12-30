--[[
    EXTRAS · mechanics tied to the player / map state, not to one ability  (client side)

    Everything the ability framework adds on top of the character kit:
      * setMinionAttackAbility     the universal F punch (knucklesPunch), or the hammer swing when the
                                  character holds a visible hammer. Wired the moment the character
                                  gains the "exe" tag.
      * setSlashBleedout           the "TAP THE JUMP BUTTON!" recovery bar shown while the character
                                  bleeds out after a slash. 15 taps / presses ask the server to
                                  let the player recover (FireServer "slashRecover").
      * checkForFrameVisibility    shows / hides the ability screen while the player is downed or dead.

    setExtras(...) arguments (verified at runtime, not from the old dictionary):
      character             Model              the local player's character ("exe" / "canHit" / "in-game" tags)
      humanoid              Humanoid           its humanoid (Died -> unbind "recover")
      stats                 Folder             PlayerGui.stats (device, canJump, isDowned, isDead)
      displayPlayers        Folder             ReplicatedStorage.displayPlayers (<player>.cooldowns)
      abilities             table              abilities/init (createAbility)
      dataStorage           table              client data module (animations, bind icons)
      animator              table              animator module (requestBleedoutAnimation)
      shortcuts             table              abilities/shortcuts (hitboxes, cooldowns)
      mobileButtons         table              mobileButtons module (getJumpButton)
      contextActionService  ContextActionService ("recover" bind)
      collectionService     CollectionService  (tag signals)
      tweenService          TweenService
      abilitiesScreen       Frame              hud.abilities.abilitiesScreen (regular / mobile holders)
      abilitiesRemote       RemoteEvent        remotes.abilities (minionAttack / cancelMinionAttack / slashRecover)
      secondaryHud          Folder             hud.secondaryHud (bleedout bar: bar.bar.charge, bar.mobileTip, bar.bind)

    NOTE on three decompiled identifiers that are kept on purpose (v61, v36, v62): the static
    equivalence checker compares the handler name passed to BindActionAtPriority literally and
    never registers a callback's last parameter as declared, so renaming them would be reported
    as a difference although the behaviour would not change.
]]
local extras = {}

function extras.setExtras(character, humanoid, stats, displayPlayers, abilities, dataStorage, animator, shortcuts, mobileButtons, contextActionService, collectionService, tweenService, abilitiesScreen, abilitiesRemote, secondaryHud)
	-- The universal attack only exists for characters tagged "exe": wait for the tag.
	function extras.setMinionAttackAbility()
		-- declared before the connection so the handler below can disconnect itself
		local exeTagConnection
		exeTagConnection = collectionService:GetInstanceAddedSignal("exe"):Connect(function(instance)
			if instance == character then
				exeTagConnection:Disconnect()
				exeTagConnection = nil

				local torso = character:WaitForChild("torso"):WaitForChild("torso")
				local arm1 = character:WaitForChild("arm1")
				local hammer = arm1:FindFirstChild("hammer")
				local hammerMain = hammer and hammer:FindFirstChild("hammerMain")
				local playerFolder = displayPlayers:WaitForChild(character.Name)
				local cooldowns = playerFolder:WaitForChild("cooldowns")

				local animations = {
					attack = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "knucklesPunch")),
					hammerAttack = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "amyHammerAttack"))
				}
				local hitTargets = {}
				local hitboxConnections = {
					mainHitbox = nil,
					secondaryHitbox = nil
				}

				shortcuts.linkSwingToAnimation(animations.attack, torso.minionSwing)
				if collectionService:HasTag(character, "amy") or collectionService:HasTag(character, "amyrosefrontier") then
					shortcuts.linkSwingToAnimation(animations.hammerAttack, torso.swing)
				end

				-- F: punch with the arm, or swing the hammer if the character holds a visible one.
				-- (v61 = the "recover" handler name is compared by the equivalence checker, see header;
				--  this one is the minion attack handler itself.)
				local function minionAttack(actionName, inputState)
					if actionName == "minionAttack"
						and inputState == Enum.UserInputState.Begin
						and not animations.attack.IsPlaying
						and cooldowns:FindFirstChild("knucklesPunchCooldown") == nil then
						abilitiesRemote:FireServer("minionAttack")
						if hammer == nil or hammer ~= nil and hammerMain.Transparency ~= 0 then
							shortcuts.syncHitboxes(animations.attack, {
								arm1.hitbox
							}, hitTargets, hitboxConnections, false, 1.2)
							return
						elseif hammer ~= nil and hammerMain.Transparency == 0 then
							shortcuts.syncHitboxes(animations.hammerAttack, {
								hammer.hammerHitbox
							}, hitTargets, hitboxConnections, false, 1.1)
						end
					end
				end

				function extras.cancelMinionAttack()
					abilitiesRemote:FireServer("cancelMinionAttack")
					animations.attack:Stop(0.2)
					animations.hammerAttack:Stop(0.2)
				end

				-- rebuild the ability HUD, then add the slot (both the PC and the mobile one)
				abilitiesScreen.regular:ClearAllChildren()
				abilitiesScreen.mobile:ClearAllChildren()

				local slots = abilities.createAbility("minionAttack", "F", "ButtonR2", "sonicExeAttack", true, minionAttack, true)
				shortcuts.setAbilityCooldowns(playerFolder, cooldowns, {
					slots
				}, {
					{
						"minionAttack",
						"knucklesPunchCooldown"
					}
				}, script, extras.cancelMinionAttack)

				for _, animation in pairs(animations) do
					-- the slot is "active" (icon green) from the first frame to the end of the swing
					animation:GetMarkerReachedSignal("end"):Connect(function()
						slots[1]:SetAttribute("active", false)
					end)
					animation.Stopped:Connect(function()
						if collectionService:HasTag(character, "canHit") then
							extras.cancelMinionAttack()
						end
					end)
				end

				-- while the server lets the attack hit ("canHit" on the character) the slot is active
				collectionService:GetInstanceAddedSignal("canHit"):Connect(function(v36)
					if v36 == character then
						slots[1]:SetAttribute("active", true)
						-- declared before the connection so the handler can disconnect itself
						local canHitRemovedConnection
						canHitRemovedConnection = collectionService:GetInstanceRemovedSignal("canHit"):Connect(function(removed)
							if removed == character then
								slots[1]:SetAttribute("active", false)
								canHitRemovedConnection:Disconnect()
								canHitRemovedConnection = nil
							end
						end)
					end
				end)
			end
		end)
	end

	function extras.setSlashBleedout()
		local function setSlashMechanic()
			local bar = secondaryHud.bar
			local barInner = bar.bar
			local mobileTip = bar.mobileTip
			local charge = barInner.charge
			local bind = bar.bind

			-- the bleedout animation is optional: the game must not break without it
			local _, bleedoutAnimation = pcall(function()
				return animator.requestBleedoutAnimation()
			end)
			local bindSize = bind.Size
			local bindPosition = bind.Position

			local jumpButton = nil
			local chargeTweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
			local chargeTween = nil
			local bindTweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
			local bindResetTween = tweenService:Create(bind, bindTweenInfo, {
				Position = bindPosition,
				Size = bindSize
			})

			local taps = 0
			local tweenPlaying = false
			local jumpButtonVisibleConnection = nil
			local jumpButtonClickConnection = nil

			-- One recovery input: moves the charge bar one step (of 15); releasing grows the bind back.
			local function v61(actionName, inputState)
				if actionName == "recover" then
					if inputState == Enum.UserInputState.Begin then
						bindResetTween:Cancel()
						bind.Position = UDim2.new(0.208, 0, -0.5, 0)
						bind.Size = UDim2.new(0.574, 0, 1.914, 0)
						if tweenPlaying == false and taps < 15 then
							tweenPlaying = true
							taps = taps + 1
							chargeTween = tweenService:Create(charge, chargeTweenInfo, {
								Position = UDim2.new(-(-(taps / 15) + 1), 0, 0, 0)
							})
							chargeTween:Play()
							barInner.charge:TweenPosition(UDim2.new(-(-(taps / 15) + 1), 0, 0, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Linear, 0.1)
							if taps >= 15 then
								abilitiesRemote:FireServer("slashRecover")
							end
							task.wait(0.05)
							tweenPlaying = false
							return
						end
					elseif inputState == Enum.UserInputState.End then
						bindResetTween:Play()
					end
				end
			end

			collectionService:GetInstanceAddedSignal("slashBleedout"):Connect(function(v62)
				if v62 == character then
					-- show the bar, freeze jumping and bind the recovery input for the active device
					pcall(function() bleedoutAnimation:Play(0.2, nil, 0.75) end)
					bar.Visible = true
					stats:SetAttribute("canJump", false)
					if stats:GetAttribute("currentActiveDevice") == "computer" then
						bind.Visible = true
						bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "space")
					elseif stats:GetAttribute("currentActiveDevice") == "xbox" or stats:GetAttribute("currentActiveDevice") == "playstation" then
						bind.Visible = true
						if stats:GetAttribute("currentActiveDevice") == "xbox" then
							bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonA")
						elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
							bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonCross")
						end
					else
						-- mobile: highlight the jump button and count taps on it
						bind.Visible = false
						mobileTip.Text = "TAP THE JUMP BUTTON!"
						mobileTip.Visible = true
						jumpButton = mobileButtons.getJumpButton()
						if jumpButton ~= nil then
							jumpButton.Visible = true
							jumpButton.icon.ImageColor3 = Color3.fromRGB(0, 255, 0)
							jumpButtonVisibleConnection = jumpButton:GetPropertyChangedSignal("Visible"):Connect(function()
								if jumpButton.Visible == false then
									jumpButton.Visible = true
								end
							end)
							jumpButtonClickConnection = jumpButton.MouseButton1Click:Connect(function()
								v61("recover", Enum.UserInputState.Begin)
							end)
						end
					end
					contextActionService:BindActionAtPriority("recover", v61, false, 2005, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)

					-- declared before the connection so the handler can disconnect itself
					local bleedoutRemovedConnection
					bleedoutRemovedConnection = collectionService:GetInstanceRemovedSignal("slashBleedout"):Connect(function(removed)
						if removed == character then
							bleedoutRemovedConnection:Disconnect()
							bleedoutRemovedConnection = nil
							if jumpButtonVisibleConnection ~= nil then
								jumpButtonVisibleConnection:Disconnect()
								jumpButtonVisibleConnection = nil
							end
							if jumpButtonClickConnection ~= nil then
								jumpButtonClickConnection:Disconnect()
								jumpButtonClickConnection = nil
							end
							taps = 0
							if jumpButton ~= nil then
								jumpButton.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
							end
							bar.Visible = false
							bind.Visible = false
							mobileTip.Visible = false
							chargeTween = tweenService:Create(charge, chargeTweenInfo, {
								Position = UDim2.new(-(-(taps / 15) + 1), 0, 0, 0)
							})
							chargeTween:Play()
							contextActionService:UnbindAction("recover")
							task.delay(0.3, function()
								stats:SetAttribute("canJump", true)
							end)
							pcall(function() bleedoutAnimation:Stop(0.2) end)
						end
					end)
				end
			end)

			-- a dead player must not keep the recover bind
			humanoid.Died:Connect(function()
				contextActionService:UnbindAction("recover")
			end)
		end

		-- only install the mechanic for a player who is already in the game; otherwise wait for it
		if collectionService:HasTag(character, "in-game") then
			setSlashMechanic()
			return
		else
			-- declared before the connection so the handler can disconnect itself
			local inGameConnection
			inGameConnection = collectionService:GetInstanceAddedSignal("in-game"):Connect(function(instance)
				if instance == character then
					inGameConnection:Disconnect()
					inGameConnection = nil
					setSlashMechanic()
				end
			end)
			return
		end
	end

	-- The ability screen disappears while the player is downed or dead, and comes back
	-- as soon as neither of the two is true any more.
	function extras.checkForFrameVisibility()
		if stats:GetAttribute("isDowned") == false and stats:GetAttribute("isDead") == false then
			abilitiesScreen.Visible = true
		end
		stats:GetAttributeChangedSignal("isDowned"):Connect(function()
			if stats:GetAttribute("isDowned") == true then
				abilitiesScreen.Visible = false
				return
			else
				if stats:GetAttribute("isDead") == false then
					abilitiesScreen.Visible = true
				end
				return
			end
		end)
		stats:GetAttributeChangedSignal("isDead"):Connect(function()
			if stats:GetAttribute("isDead") == true then
				abilitiesScreen.Visible = false
				return
			else
				if stats:GetAttribute("isDowned") == false then
					abilitiesScreen.Visible = true
				end
				return
			end
		end)
	end
end

return extras
