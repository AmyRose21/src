--[[
    CLIENT REPLICATION · UNRELIABLE EVENTS  (client side)

    Connects the "unreliableReplication" RemoteEvent once and dispatches its event names to the
    effect functions of clientReplication/shortcuts. secondary/clientReplication/init.luau calls
    setUnreliableClientReplication(...) after the reliable replication is set up.

    setUnreliableClientReplication(...) arguments (from secondary/clientReplication/init.luau):
      character                    Model        local player's character (its own events are skipped)
      unreliableReplicationRemote  RemoteEvent  remotes.unreliableReplication (OnClientEvent)
      _                            module       clientReplication.unreliableReplication (this module; not used)
      shortcuts                    module       clientReplication.shortcuts (the effect functions)

    OnClientEvent payload (eventName, targetCharacter, position) and the shortcut called:
      "waterSplash"   position = CFrame of the splash   shortcuts.replicateWaterSplashEffect(position)
      "waterRipple"                                      shortcuts.replicateWaterRippleEffect(targetCharacter)
      "syncTailsBeam" position = beam target            shortcuts.syncTailsBeam(targetCharacter, position)
      "moveWater"                                        shortcuts.replicateMoveWaterEffect(targetCharacter)
    Every branch needs a targetCharacter and skips it when it is the local player's own. The else
    branch only acts on "moveWater"; any other event name does nothing.
]]
return {
	setUnreliableClientReplication = function(character, unreliableReplicationRemote, _, shortcuts)
		local onClientEventConnection = nil -- never read: the connection lives on its own
		onClientEventConnection = unreliableReplicationRemote.OnClientEvent:Connect(function(eventName, targetCharacter, position)
			if eventName == "waterSplash" and targetCharacter ~= nil and position ~= nil and targetCharacter ~= character then
				shortcuts.replicateWaterSplashEffect(position)
				return
			elseif eventName == "waterRipple" and targetCharacter ~= nil and targetCharacter ~= character then
				shortcuts.replicateWaterRippleEffect(targetCharacter)
				return
			elseif eventName == "syncTailsBeam" and targetCharacter ~= nil and targetCharacter ~= character then
				shortcuts.syncTailsBeam(targetCharacter, position)
				return
			else
				if eventName == "moveWater" and targetCharacter ~= nil and targetCharacter ~= character then
					shortcuts.replicateMoveWaterEffect(targetCharacter)
				end
				return
			end
		end)
	end
}
