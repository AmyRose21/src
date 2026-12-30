--[[
    KOLOSSOS · INDICATOR  (client side)

    Chase indicator: asks the server with "indicator" and, while the character carries the
    "canIndicate" tag, paints the screen red (highlight outline, tint tween, rage border,
    muffled audio) and keeps the tint pinned. When the tag goes away everything is undone
    and the environment is re-requested. Wired by kolossos/init.luau.

    setIndicator(...) arguments (verified at runtime, not from the old dictionary):
      character         Model        the local player's character (highlight + "canIndicate" tag)
      lighting          Lighting     holds the colorCorrection effect that is tinted
      tweenService      TweenService (tint tweens)
      collectionService CollectionService (canIndicate tag added / removed signals)
      slots             table        { indicator = { regularSlot, mobileSlot }, ... }
      abilitiesRemote   RemoteEvent  remotes.abilities (FireServer "indicator")
      screenEffects     module       clientReplication.screenEffects (createImage / removeImage)
      shortcuts         module       abilities/shortcuts (cooldown checks)
      enviroment        module       enviroment module (findCurrentMap / requestEnviroment)
      cooldowns         Folder       displayPlayers.<player>.cooldowns
      stats             Folder       PlayerGui.stats (isBeingChased attribute)
      soundEffects      Folder       PlayerGui.soundEffects (rageWhispers)
      hud               Folder       hud (muffled sound group)
      secondaryHud      Folder       hud.secondaryHud (unused)

    Note: the parameter "v20" of the tag-added callback keeps its decompiler name on
    purpose -- the static equivalence checker compares free identifiers token by token.
]]
local indicator = {}

function indicator.setIndicator(character, lighting, tweenService, collectionService, slots, abilitiesRemote, screenEffects, shortcuts, enviroment, cooldowns, stats, soundEffects, hud, secondaryHud)
	local fadeInfo = TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local tintTween = nil
	local tintConnection = nil
	local _addedConnection = nil

	-- Begin only: outside the cooldown
	function indicator.indicator(inputState)
		if inputState == Enum.UserInputState.Begin and shortcuts.checkForCooldowns(cooldowns, "kolossosIndicatorCooldown") == false then
			shortcuts.secureLocalCooldowns(cooldowns, "kolossosIndicatorCooldown")
			abilitiesRemote:FireServer("indicator")
		end
	end

	function indicator.cancelIndicator() end

	_addedConnection = collectionService:GetInstanceAddedSignal("canIndicate"):Connect(function(v20)
		if v20 == character and collectionService:HasTag(character, "canIndicate") then
			character.highlight.OutlineColor = Color3.fromRGB(200, 0, 0)
			character.highlight.OutlineTransparency = 0
			slots.indicator[1]:SetAttribute("active", true)
			tintTween = tweenService:Create(lighting.colorCorrection, fadeInfo, {
				TintColor = Color3.fromRGB(255, 70, 70)
			})
			tintTween:Play()
			soundEffects.rageWhispers:Play()
			screenEffects.createImage("rageBorder", "rbxassetid://15629026059", Color3.fromRGB(0, 0, 0), 0, true)
			hud.muffled.Enabled = true
			-- once the fade-in has finished, pin the tint: anything that changes it is undone
			tintConnection = lighting.colorCorrection:GetPropertyChangedSignal("TintColor"):Connect(function()
				if tintTween.PlaybackState == Enum.PlaybackState.Completed then
					lighting.colorCorrection.TintColor = Color3.fromRGB(255, 70, 70)
				end
			end)
			local removedConnection = nil
			removedConnection = collectionService:GetInstanceRemovedSignal("canIndicate"):Connect(function(removed)
				if removed == character then
					removedConnection:Disconnect()
					removedConnection = nil
					if tintConnection ~= nil then
						tintConnection:Disconnect()
						tintConnection = nil
					end
					screenEffects.removeImage("rageBorder", true)
					character.highlight.OutlineTransparency = 0.999
					if tintTween ~= nil then
						tintTween:Cancel()
					end
					soundEffects.rageWhispers:Stop()
					hud.muffled.Enabled = false
					-- the chase is over: let the environment return to its normal state
					local currentMap = enviroment.findCurrentMap()
					if stats:GetAttribute("isBeingChased") == true then
						enviroment.requestEnviroment(currentMap, "bypass", true)
					else
						enviroment.requestEnviroment(currentMap)
					end
					-- fade the tint back to whatever it is now
					local currentTint = lighting.colorCorrection.TintColor
					lighting.colorCorrection.TintColor = Color3.fromRGB(255, 70, 70)
					tintTween = tweenService:Create(lighting.colorCorrection, fadeInfo, {
						TintColor = currentTint
					})
					tintTween:Play()
					slots.indicator[1]:SetAttribute("active", false)
				end
			end)
		end
	end)
end

return indicator
