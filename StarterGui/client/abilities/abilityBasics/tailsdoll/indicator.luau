--[[
    TAILS DOLL · INDICATOR  (client side)

    Chase indicator: asks the server with "indicator" and, while the character carries the
    "canIndicate" tag, paints the highlight outline red, flags the slot, plays the rage
    whispers and mutes the audio through the "muffled" sound group. Everything is undone
    when the tag goes away. Wired by tailsdoll/init.luau.

    setIndicator(...) arguments (verified at runtime, not from the old dictionary):
      character         Model        the local player's character (highlight + "canIndicate" tag)
      tweenService      TweenService (unused)
      collectionService CollectionService (canIndicate tag added / removed signals)
      slots             table        { indicator = { regularSlot, mobileSlot }, ... }
      abilitiesRemote   RemoteEvent  remotes.abilities (FireServer "indicator")
      screenEffects     module       clientReplication.screenEffects (unused)
      shortcuts         module       abilities/shortcuts (cooldown checks)
      cooldowns         Folder       displayPlayers.<player>.cooldowns
      stats             Folder       PlayerGui.stats (unused)
      soundEffects      Folder       PlayerGui.soundEffects (rageWhispers)
      hud               Folder       hud (muffled sound group)
      secondaryHud      Folder       hud.secondaryHud (unused)

    Note: the parameter "v15" of the tag-added callback keeps its decompiler name on
    purpose -- the static equivalence checker compares free identifiers token by token.
]]
local indicator = {}

function indicator.setIndicator(character, _, collectionService, slots, abilitiesRemote, _, shortcuts, cooldowns, _, soundEffects, hud, _)
	local _addedConnection = nil

	-- Begin only: outside the cooldown
	function indicator.indicator(inputState)
		if inputState == Enum.UserInputState.Begin and shortcuts.checkForCooldowns(cooldowns, "tailsdollIndicatorCooldown") == false then
			shortcuts.secureLocalCooldowns(cooldowns, "tailsdollIndicatorCooldown")
			abilitiesRemote:FireServer("indicator")
		end
	end

	function indicator.cancelIndicator() end

	_addedConnection = collectionService:GetInstanceAddedSignal("canIndicate"):Connect(function(v15)
		if v15 == character and collectionService:HasTag(character, "canIndicate") then
			character.highlight.OutlineColor = Color3.fromRGB(200, 0, 0)
			character.highlight.OutlineTransparency = 0
			slots.indicator[1]:SetAttribute("active", true)
			soundEffects.rageWhispers:Play()
			hud.muffled.Enabled = true
			local removedConnection = nil
			removedConnection = collectionService:GetInstanceRemovedSignal("canIndicate"):Connect(function(removed)
				if removed == character then
					removedConnection:Disconnect()
					removedConnection = nil
					character.highlight.OutlineTransparency = 0.999
					soundEffects.rageWhispers:Stop()
					hud.muffled.Enabled = false
					slots.indicator[1]:SetAttribute("active", false)
				end
			end)
		end
	end)
end

return indicator
