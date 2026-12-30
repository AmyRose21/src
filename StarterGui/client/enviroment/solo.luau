--[[
    SOLO STATE  (client side)

    Keeps the "solo" attribute of the local player's stats folder up to date: it is set when a
    single survivor is left against three or more EXEs (and nobody has escaped yet) and cleared
    when the round ends (no "in-game" players left). enviroment/init.luau requires this module and
    calls setSoloState once from setEnviromentSystem; requestEnviroment reads the attribute.

    setSoloState(...) arguments (from the call in StarterGui/client/enviroment/init.luau):
      stats               Instance        PlayerGui.stats (attribute store)
      collectionService   CollectionService  tag queries and tag signals
      displayPlayers      Folder          ReplicatedStorage.displayPlayers (one folder per player)
]]
return {
	setSoloState = function(stats, collectionService, displayPlayers)
		-- the four connections below are stored in these locals and never disconnected
		local inGameRemovedConnection = nil
		local aliveRemovedConnection = nil
		local downedRemovedConnection = nil
		local exeAddedConnection = nil
		-- solo round: exactly one player alive, nobody downed, three or more EXEs and nobody escaped
		local function checkSoloState()
			if #collectionService:GetTagged("alive") == 1 and #collectionService:GetTagged("downed") <= 0 and #collectionService:GetTagged("exe") >= 3 then
				local someoneEscaped = false
				for _, playerFolder in pairs(displayPlayers:GetChildren()) do
					if someoneEscaped == false and playerFolder:FindFirstChild("escaped") then
						someoneEscaped = true
					end
				end
				if someoneEscaped == false then
					stats:SetAttribute("solo", true)
				end
			end
		end
		inGameRemovedConnection = collectionService:GetInstanceRemovedSignal("in-game"):Connect(function()
			if #collectionService:GetTagged("in-game") <= 0 then
				stats:SetAttribute("solo", false)
			end
		end)
		aliveRemovedConnection = collectionService:GetInstanceRemovedSignal("alive"):Connect(function()
			checkSoloState()
		end)
		downedRemovedConnection = collectionService:GetInstanceRemovedSignal("downed"):Connect(function()
			checkSoloState()
		end)
		exeAddedConnection = collectionService:GetInstanceAddedSignal("exe"):Connect(function()
			checkSoloState()
		end)
	end
}
