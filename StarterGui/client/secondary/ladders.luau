--[[
    LADDERS  (client side)

    Lets the local character climb the map ladders while it is one of the EXE characters
    ("sonicexe", "kolossos", "knuckles", "rouge"). Climbing is enabled by tag: when the
    character has the tag, the ladder parts of currentMap.<Folder>.default.ladders are made
    visible / climbable; while the character is stunned, grabbing somebody or has lost the
    tag, the ladders are hidden and non-collidable again.

    setLadders(...) arguments (from the call in StarterGui/client/init.client.luau):
      character          Model              the local player's character (tags are checked on it)
      humanoid           Humanoid           character.Humanoid (Climbing state enabled / disabled)
      collectionService  CollectionService  (tag added / removed signals)
      currentMap         Instance           workspace.game.currentMap (its Folder child holds the ladders)
      displayPlayers     Instance           ReplicatedStorage.displayPlayers (watched for "grabbing")
]]
return {
	setLadders = function(character, humanoid, collectionService, currentMap, displayPlayers)
		local laddersFolderAddedConnection = nil
		-- every Model in the ladders folder gets the given transparency / collision, and
		-- parts added later too (that watcher stops at the first Transparency change)
		local function setLadderParts(laddersFolder, transparency, canCollide)
			for _, ladderModel in pairs(laddersFolder:GetChildren()) do
				if ladderModel.ClassName == "Model" then
					local initialChildAddedConnection = nil
					for _, part in pairs(ladderModel:GetChildren()) do
						part.Transparency = transparency
						part.CanCollide = canCollide
					end
					do
						local childAddedConnection = initialChildAddedConnection
						childAddedConnection = ladderModel.ChildAdded:Connect(function(newPart)
							newPart.Transparency = transparency
							newPart.CanCollide = canCollide
							local transparencyConnection = nil
							transparencyConnection = newPart:GetPropertyChangedSignal("Transparency"):Connect(function()
								transparencyConnection:Disconnect()
								transparencyConnection = nil
								if childAddedConnection ~= nil then
									childAddedConnection:Disconnect()
									childAddedConnection = nil
								end
							end)
						end)
					end
				end
			end
		end
		local function setLaddersEnabled(enabled)
			local mapFolder = currentMap:FindFirstChildOfClass("Folder")
			if mapFolder ~= nil then
				local laddersFolder = mapFolder:WaitForChild("default"):WaitForChild("ladders")
				if enabled == true then
					humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, true)
					setLadderParts(laddersFolder, 0, true)
					return
				else
					humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
					setLadderParts(laddersFolder, 1, false)
				end
			end
		end
		local function watchExeTag(exeTagName)
			local hooksInstalled = false
			local tagAddedConnection = nil
			local function installLadderHooks()
				if hooksInstalled == false then
					hooksInstalled = true
					setLaddersEnabled(true)
					local myDisplayFolder = displayPlayers:WaitForChild(character.Name)
					local stunnedAddedConnection = nil
					local grabbingAddedConnection = nil
					local initialTagRemovedConnection = nil
					-- grabbed somebody: ladders off until the "grabbing" child is destroyed
					grabbingAddedConnection = myDisplayFolder.ChildAdded:Connect(function(child)
						if child.Name == "grabbing" then
							setLaddersEnabled(false)
							local initialGrabbingRemovedConnection = nil
							do
								local grabbingRemovedConnection = initialGrabbingRemovedConnection
								grabbingRemovedConnection = child.Destroying:Connect(function()
									grabbingRemovedConnection:Disconnect()
									grabbingRemovedConnection = nil
									if collectionService:HasTag(character, exeTagName) and not collectionService:HasTag(character, "stunned") then
										setLaddersEnabled(true)
									end
								end)
							end
						end
					end)
					-- stunned: ladders off until the "stunned" tag is removed again
					stunnedAddedConnection = collectionService:GetInstanceAddedSignal("stunned"):Connect(function(stunnedInstance)
						if stunnedInstance == character then
							setLaddersEnabled(false)
							local initialStunnedRemovedConnection = nil
							do
								local stunnedRemovedConnection = initialStunnedRemovedConnection
								stunnedRemovedConnection = collectionService:GetInstanceRemovedSignal("stunned"):Connect(function(instance)
									if instance == character then
										stunnedRemovedConnection:Disconnect()
										stunnedRemovedConnection = nil
										if collectionService:HasTag(character, exeTagName) and myDisplayFolder:FindFirstChild("grabbing") == nil then
											setLaddersEnabled(true)
										end
									end
								end)
							end
						end
					end)
					do
						local tagRemovedConnection = initialTagRemovedConnection
						tagRemovedConnection = collectionService:GetInstanceRemovedSignal(exeTagName):Connect(function(instance)
							if instance == character then
								setLaddersEnabled(false)
								tagRemovedConnection:Disconnect()
								tagRemovedConnection = nil
							end
						end)
					end
				end
			end
			if collectionService:HasTag(character, exeTagName) then
				installLadderHooks()
			else
				tagAddedConnection = collectionService:GetInstanceAddedSignal(exeTagName):Connect(function(instance)
					if instance == character then
						installLadderHooks()
					end
				end)
			end
		end
		setLaddersEnabled(false)
		laddersFolderAddedConnection = currentMap.ChildAdded:Connect(function(child)
			if child.ClassName == "Folder" then
				setLaddersEnabled(false)
			end
		end)
		watchExeTag("sonicexe")
		watchExeTag("kolossos")
		watchExeTag("knuckles")
		watchExeTag("rouge")
	end
}
