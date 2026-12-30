--[[
    MAP REACTORS  (client side)

    Watches the current map for "reactors" folders (one inside every Folder child of
    workspace.game.currentMap). While a part of the local character touches a reactor part,
    the "reactorZone" attribute of the stats folder is set to that reactor's name; the
    attribute is only written when the zone changed and at most once every 0.25 s per reactor.
    secondary/objects and secondary/mechanics read the attribute from the client side.

    setMapReactors(...) arguments (from the call in StarterGui/client/init.client.luau):
      character   Model     the local player's character (Touched hits must descend from it)
      stats       Instance  PlayerGui.stats (attribute store; receives "reactorZone")
      currentMap  Instance  workspace.game.currentMap (its Folder children are watched)
]]
return {
	setMapReactors = function(character, stats, currentMap)
		local mapChildAddedConnection = nil
		local function watchReactors(folder)
			local reactors = folder and folder:WaitForChild("reactors")
			local reactorAddedConnection = nil
			if reactors then
				reactorAddedConnection = reactors.ChildAdded:Connect(function(reactor)
					local touchedConnection = nil
					local coolingDown = false
					touchedConnection = reactor.Touched:Connect(function(hitPart)
						if coolingDown == false
							and hitPart:IsDescendantOf(character) == true
							and stats:GetAttribute("reactorZone") ~= reactor.Name then
							coolingDown = true
							stats:SetAttribute("reactorZone", reactor.Name)
							task.wait(0.25)
							coolingDown = false
						end
					end)
				end)
				-- reactors that already exist get the same Touched handler; the decompiled file
				-- keeps its cooldown flag in a separate closure scope (kept 1:1)
				for _, reactor in pairs(reactors:GetChildren()) do
					local touchedConnection = nil
					local initialCoolingDown = false
					do
						local coolingDown = initialCoolingDown
						touchedConnection = reactor.Touched:Connect(function(hitPart)
							if coolingDown == false
								and hitPart:IsDescendantOf(character) == true
								and stats:GetAttribute("reactorZone") ~= reactor.Name then
								coolingDown = true
								stats:SetAttribute("reactorZone", reactor.Name)
								task.wait(0.25)
								coolingDown = false
							end
						end)
					end
				end
			end
		end
		mapChildAddedConnection = currentMap.ChildAdded:Connect(function(child)
			if child.ClassName == "Folder" then
				watchReactors(child)
			end
		end)
		if currentMap:FindFirstChildOfClass("Folder") ~= nil then
			watchReactors(currentMap:FindFirstChildOfClass("Folder"))
		end
	end
}
