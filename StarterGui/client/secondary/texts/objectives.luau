--[[
    TEXTS · OBJECTIVES  (client side)

    Keeps hud.timer.objective's text in sync with the state of the round: survivor
    objectives ("SURVIVE UNTIL THE EXIT OPENS", "LEAVE THE STAGE", ...) while the local
    character is not the EXE, killer objectives ("KILL THE REMAINING SURVIVORS", ...)
    otherwise. The text is recomputed every time a tag it depends on is added or removed,
    until the local character is untagged "morphed".
    texts/init.luau calls setObjectives once at startup.

    setObjectives(...) arguments (from texts/init.luau):
      objective          TextLabel        hud.timer.objective (its Text is set here)
      collectionService  CollectionService ("exe" / "morphed" / "exit" / "dullRing" / "collapsing" / "alive" / "downed" tags)
      character          Model            the local player's character (the tag checks refer to it)
      currentMap         Model            workspace.game.currentMap ("you can't run" / "not perfect" children)
      gamemode           Value            settingsDisplay.gamemode ("teamVsTeam" switches the objectives)
]]
return {
	setObjectives = function(objective, collectionService, character, currentMap, gamemode)
		local morphedAddedConnection = nil
		local function updateObjective()
			if not collectionService:HasTag(character, "exe") then
				if gamemode.Value ~= "teamVsTeam" then
					if not collectionService:HasTag(character, "collapsing") then
						if currentMap:FindFirstChild("you can't run") then
							objective.Text = "SURVIVE UNTIL THE EXIT OPENS"
							if #collectionService:GetTagged("exit") > 0 then
								objective.Text = "FIND THE EXIT AND ESCAPE"
								return
							end
						elseif currentMap:FindFirstChild("not perfect") then
							if #collectionService:GetTagged("dullRing") > 0 and not collectionService:HasTag(character, "collapsingImmunity") then
								objective.Text = "LEAVE THE STAGE"
								return
							elseif #collectionService:GetTagged("exit") <= 0 and collectionService:HasTag(character, "collapsingImmunity") then
								objective.Text = "SURVIVE UNTIL THE EXIT SPAWNS"
								return
							elseif #collectionService:GetTagged("exit") > 0 and collectionService:HasTag(character, "collapsingImmunity") then
								objective.Text = "FIND THE EXIT AND ESCAPE"
								return
							else
								objective.Text = "SURVIVE UNTIL YOU CAN LEAVE THE STAGE"
								return
							end
						else
							objective.Text = "SURVIVE UNTIL THE EXIT SPAWNS"
							if #collectionService:GetTagged("exit") > 0 then
								objective.Text = "FIND THE EXIT AND ESCAPE"
								return
							end
						end
					else
						objective.Text = "LEAVE"
						return
					end
				elseif gamemode.Value == "teamVsTeam" then
					objective.Text = "SURVIVE LONGER THAN THE OTHER TEAM"
					return
				end
			elseif gamemode.Value ~= "teamVsTeam" or not collectionService:HasTag(character, "minion") then
				if #collectionService:GetTagged("alive") == 1 and #collectionService:GetTagged("downed") <= 0 then
					objective.Text = "KILL " .. string.upper(collectionService:GetTagged("alive")[1].Name)
				else
					objective.Text = "KILL THE REMAINING SURVIVORS"
				end
				if #collectionService:GetTagged("exit") > 0 then
					if #collectionService:GetTagged("alive") == 1 and #collectionService:GetTagged("downed") <= 0 then
						objective.Text = "MAKE SURE " .. string.upper(collectionService:GetTagged("alive")[1].Name) .. " DOES NOT ESCAPE"
						return
					else
						objective.Text = "MAKE SURE NOBODY ESCAPES"
						return
					end
				end
			elseif gamemode.Value == "teamVsTeam" then
				objective.Text = "KILL THE OTHER TEAM MEMBERS"
			end
		end
		morphedAddedConnection = collectionService:GetInstanceAddedSignal("morphed"):Connect(function(addedInstance)
			if addedInstance == character then
				updateObjective()
				local exitAddedConnectionSlot = nil
				local dullRingAddedConnectionSlot = nil
				local collapsingAddedConnectionSlot = nil
				local collapsingRemovedConnectionSlot = nil
				local collapsingImmunityAddedConnectionSlot = nil
				local collapsingImmunityRemovedConnectionSlot = nil
				local aliveAddedConnectionSlot = nil
				local aliveRemovedConnectionSlot = nil
				local downedAddedConnectionSlot = nil
				local downedRemovedConnectionSlot = nil
				local exeAddedConnectionSlot = nil
				local morphedRemovedConnectionSlot = nil
				exitAddedConnectionSlot = collectionService:GetInstanceAddedSignal("exit"):Connect(updateObjective)
				dullRingAddedConnectionSlot = collectionService:GetInstanceAddedSignal("dullRing"):Connect(updateObjective)
				collapsingAddedConnectionSlot = collectionService:GetInstanceAddedSignal("collapsing"):Connect(updateObjective)
				collapsingRemovedConnectionSlot = collectionService:GetInstanceRemovedSignal("collapsing"):Connect(updateObjective)
				collapsingImmunityAddedConnectionSlot = collectionService:GetInstanceAddedSignal("collapsingImmunity"):Connect(function(addedInstance)
					if addedInstance == character then
						updateObjective()
					end
				end)
				collapsingImmunityRemovedConnectionSlot = collectionService:GetInstanceRemovedSignal("collapsingImmunity"):Connect(function(removedInstance)
					if removedInstance == character then
						updateObjective()
					end
				end)
				aliveAddedConnectionSlot = collectionService:GetInstanceAddedSignal("alive"):Connect(updateObjective)
				aliveRemovedConnectionSlot = collectionService:GetInstanceRemovedSignal("alive"):Connect(updateObjective)
				downedAddedConnectionSlot = collectionService:GetInstanceAddedSignal("downed"):Connect(updateObjective)
				downedRemovedConnectionSlot = collectionService:GetInstanceRemovedSignal("downed"):Connect(updateObjective)
				do
					-- the do block copies the slots into its own locals, which the cleanup callback below captures
					local exitAddedConnection, dullRingAddedConnection, collapsingAddedConnection, collapsingRemovedConnection, collapsingImmunityAddedConnection, collapsingImmunityRemovedConnection, aliveAddedConnection, aliveRemovedConnection, downedAddedConnection, downedRemovedConnection, exeAddedConnection, morphedRemovedConnection =
						exitAddedConnectionSlot, dullRingAddedConnectionSlot, collapsingAddedConnectionSlot, collapsingRemovedConnectionSlot, collapsingImmunityAddedConnectionSlot, collapsingImmunityRemovedConnectionSlot, aliveAddedConnectionSlot, aliveRemovedConnectionSlot, downedAddedConnectionSlot, downedRemovedConnectionSlot, exeAddedConnectionSlot, morphedRemovedConnectionSlot
					morphedRemovedConnection = collectionService:GetInstanceRemovedSignal("morphed"):Connect(function(removedInstance)
						if removedInstance == character then
							morphedRemovedConnection:Disconnect()
							morphedRemovedConnection = nil
							exitAddedConnection:Disconnect()
							exitAddedConnection = nil
							dullRingAddedConnection:Disconnect()
							dullRingAddedConnection = nil
							collapsingAddedConnection:Disconnect()
							collapsingAddedConnection = nil
							collapsingRemovedConnection:Disconnect()
							collapsingRemovedConnection = nil
							collapsingImmunityAddedConnection:Disconnect()
							collapsingImmunityAddedConnection = nil
							collapsingImmunityRemovedConnection:Disconnect()
							collapsingImmunityRemovedConnection = nil
							aliveAddedConnection:Disconnect()
							aliveAddedConnection = nil
							aliveRemovedConnection:Disconnect()
							aliveRemovedConnection = nil
							downedAddedConnection:Disconnect()
							downedAddedConnection = nil
							downedRemovedConnection:Disconnect()
							downedRemovedConnection = nil
							exeAddedConnection:Disconnect()
							exeAddedConnection = nil
						end
					end)
					exeAddedConnection = collectionService:GetInstanceAddedSignal("exe"):Connect(function(addedInstance)
						if addedInstance == character then
							updateObjective()
						end
					end)
				end
			end
		end)
	end
}
