--[[
    SONIC.EXE · DECOY  (client side)

    Spawns decoys through the server while the EXE is invisible. The server tags
    every live decoy "<player name>'s decoy"; this module only mirrors that count
    on the ability slot and refuses to ask for more than 4.

    setDecoy(...) arguments (verified at runtime, not from the old dictionary):
      character         Model        the local player's character (its Name builds the decoy tag)
      collectionService CollectionService (decoy tag counting / added / removed signals)
      cooldowns         Folder       displayPlayers.<player>.cooldowns (local cooldown values)
      abilitiesRemote   RemoteEvent  remotes.abilities (FireServer "decoy")
      slots             table        { decoy = { regularSlot, mobileSlot }, invisibility = {...} }
      shortcuts         module       abilities/shortcuts (checkForCooldowns / secureLocalCooldowns)
]]
local decoy = {}

function decoy.setDecoy(character, collectionService, cooldowns, abilitiesRemote, slots, shortcuts)
	slots.decoy[1].Visible = false

	local remaining = 4 - #collectionService:GetTagged(character.Name .. "'s decoy")

	-- Begin only: legal while invisible, under the decoy cap and outside the cooldown
	function decoy.decoy(inputState)
		if inputState == Enum.UserInputState.Begin
			and shortcuts.checkForCooldowns(cooldowns, "sonicExeDecoyCooldown") == false
			and slots.invisibility[1]:GetAttribute("active") == true
			and #collectionService:GetTagged(character.Name .. "'s decoy") < 4 then
			shortcuts.secureLocalCooldowns(cooldowns, "sonicExeDecoyCooldown")
			abilitiesRemote:FireServer("decoy")
		end
	end

	function decoy.cancelDecoy() end

	-- the server owns the decoy count: keep the slot text in sync with its tags
	collectionService:GetInstanceAddedSignal(character.Name .. "'s decoy"):Connect(function()
		remaining = 4 - #collectionService:GetTagged(character.Name .. "'s decoy")
		slots.decoy[1].abilityText.Text = remaining
	end)
	collectionService:GetInstanceRemovedSignal(character.Name .. "'s decoy"):Connect(function()
		remaining = 4 - #collectionService:GetTagged(character.Name .. "'s decoy")
		slots.decoy[1].abilityText.Text = remaining
	end)

	slots.decoy[1].abilityText.Text = remaining
end

return decoy
