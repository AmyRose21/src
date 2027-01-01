--[[
    INDICATED DETECTOR  (client side)

    Runs while the LOCAL character is tagged "canIndicate" (the exe's global
    indicator; the targets are tracked 3 seconds after the tag arrives). Every other
    "alive" character that has a folder in displayPlayers gets a yellow outline, a
    yellow radar arrow and an arrow tag, unless the local player is "blinded" or the
    target owns a "hallucinations" child; the indicators go when either condition
    returns, when the target stops being "alive" or when the local character loses
    "canIndicate". Targets carrying the "TimeEraseActive" tag or the "DivaDoll"
    attribute are never indicated (hand-written addition). When another character
    receives "canIndicate" and the LOCAL character has the "DivaDoll" attribute, a
    warning message and a heartbeat sound are shown (hand-written addition).
    [S77] Targets carrying the "KitUntrackable" tag (The Kit, 4 s after loading his
    save) are not indicated either, and an indicator already drawn on them is removed
    until the tag goes away.

    The local character's own highlight follows its "invisible" tag. Note that part
    of the hand-written "invisible" handling calls shortcuts.hideTarget, a function
    indicators/shortcuts does not define (kept as in the original).

    setIndicatedDetector(...) arguments (from the call in indicators/init.luau):
      shortcuts          module       indicators/shortcuts
      collectionService  CollectionService (tag queries and signals)
      character          Model        the local player's character
      displayPlayers     Folder       ReplicatedStorage.displayPlayers (per-player folders by name)
      _                  Players      (not used here)

    The Spanish comments of the hand-written additions were translated to English.
]]

return {
	setIndicatedDetector = function(shortcuts, collectionService, character, displayPlayers, _)
		local indicatedColor = Color3.fromRGB(255, 255, 0)
		local invisibleAddedConnection = nil
		local canIndicateAddedConnection = nil
		local function disconnectConnections(connections)
			for _, connection in pairs(connections) do
				if connection ~= nil then
					connection:Disconnect()
					connection = nil
				end
			end
		end
		local function setTarget(target)
			-- [NEW IMMUNITY - DIVA DOLL ROUGE]
			if target:GetAttribute("DivaDoll") then
				return
			end
			if target:HasTag("TimeEraseActive") then
				return -- [ADDED] avoid being indicated by the global ability
			end

			if displayPlayers:FindFirstChild(target.Name) then
				local playerEntry = displayPlayers:WaitForChild(target.Name)
				local blindedAddedConnectionRegister = nil
				local blindedRemovedConnectionRegister = nil
				local playerEntryChildRemovedConnectionRegister = nil
				local aliveRemovedConnectionRegister = nil
				local canIndicateRemovedConnectionRegister = nil
				local untrackableAddedConnectionRegister = nil -- [S77 · THE KIT] 4 s tras revivir no se le rastrea
				local untrackableRemovedConnectionRegister = nil
				if playerEntry:FindFirstChild("hallucinations") == nil and not collectionService:HasTag(character, "blinded")
					and not collectionService:HasTag(target, "KitUntrackable") then
					shortcuts.setHighlightColors(target, indicatedColor, true)
					shortcuts.showHighlight(target, 0, true)
					shortcuts.createDirectionalIndicator(target, indicatedColor, nil, true)
					shortcuts.createArrowTag(target, indicatedColor, true)
				end
				blindedAddedConnectionRegister = collectionService:GetInstanceAddedSignal("blinded"):Connect(function(instance)
					if instance == character and shortcuts.getHighlightColor(target) == indicatedColor then
						shortcuts.hideHighlight(target)
						shortcuts.removeSpecificDirectionalIndicator(target)
						shortcuts.removeArrowTag(target)
					end
				end)
				blindedRemovedConnectionRegister = collectionService:GetInstanceRemovedSignal("blinded"):Connect(function(instance)
					if instance == character
						and collectionService:HasTag(target, "alive")
						and collectionService:HasTag(character, "canIndicate")
						and playerEntry:FindFirstChild("hallucinations") == nil
							and not collectionService:HasTag(target, "KitUntrackable") then

						shortcuts.setHighlightColors(target, indicatedColor, true)
						shortcuts.showHighlight(target, 0, true)
						shortcuts.createDirectionalIndicator(target, indicatedColor, nil, true)
						shortcuts.createArrowTag(target, indicatedColor, true)
					end
				end)
				playerEntryChildRemovedConnectionRegister = playerEntry.ChildRemoved:Connect(function(removedChild)
					if removedChild.Name == "hallucinations"
						and collectionService:HasTag(target, "alive")
						and collectionService:HasTag(character, "canIndicate")
						and not collectionService:HasTag(character, "blinded")
							and not collectionService:HasTag(target, "KitUntrackable") then

						shortcuts.setHighlightColors(target, indicatedColor, true)
						shortcuts.showHighlight(target, 0, true)
						shortcuts.createDirectionalIndicator(target, indicatedColor, nil, true)
						shortcuts.createArrowTag(target, indicatedColor, true)
					end
				end)
				-- [S77 · THE KIT "ANTI-CAMPEO"] Mientras el objetivo lleve la marca KitUntrackable (4 s tras
				-- cargar su save) el asesino no puede rastrearlo: el indicador global le quita el contorno,
				-- la flecha y la etiqueta, y se los devuelve cuando la marca se va (si sigue activo).
				untrackableAddedConnectionRegister = collectionService:GetInstanceAddedSignal("KitUntrackable"):Connect(function(instance)
					if instance == target and shortcuts.getHighlightColor(target) == indicatedColor then
						shortcuts.hideHighlight(target)
						shortcuts.removeSpecificDirectionalIndicator(target)
						shortcuts.removeArrowTag(target)
					end
				end)
				untrackableRemovedConnectionRegister = collectionService:GetInstanceRemovedSignal("KitUntrackable"):Connect(function(instance)
					if instance == target
						and collectionService:HasTag(target, "alive")
						and collectionService:HasTag(character, "canIndicate")
						and not collectionService:HasTag(character, "blinded")
						and playerEntry:FindFirstChild("hallucinations") == nil then

						shortcuts.setHighlightColors(target, indicatedColor, true)
						shortcuts.showHighlight(target, 0, true)
						shortcuts.createDirectionalIndicator(target, indicatedColor, nil, true)
						shortcuts.createArrowTag(target, indicatedColor, true)
					end
				end)
				do
					-- scope copies made by the decompiler: the callbacks below close over these
					-- copies; the outer variables above are never read again
					local blindedAddedConnection, blindedRemovedConnection, playerEntryChildRemovedConnection, aliveRemovedConnection,
						canIndicateRemovedConnection = blindedAddedConnectionRegister, blindedRemovedConnectionRegister,
						playerEntryChildRemovedConnectionRegister, aliveRemovedConnectionRegister, canIndicateRemovedConnectionRegister
						local untrackableAddedConnection, untrackableRemovedConnection = untrackableAddedConnectionRegister, untrackableRemovedConnectionRegister
					aliveRemovedConnection = collectionService:GetInstanceRemovedSignal("alive"):Connect(function(instance)
						if instance == target then
							disconnectConnections({
								aliveRemovedConnection,
								blindedAddedConnection,
								blindedRemovedConnection,
								playerEntryChildRemovedConnection,
								canIndicateRemovedConnection,
								untrackableAddedConnection,
								untrackableRemovedConnection
							})
							if shortcuts.getHighlightColor(target) == indicatedColor then
								shortcuts.hideHighlight(instance)
								shortcuts.removeSpecificDirectionalIndicator(instance)
								shortcuts.removeArrowTag(instance)
							end
						end
					end)
					canIndicateRemovedConnection = collectionService:GetInstanceRemovedSignal("canIndicate"):Connect(function(instance)
						if instance == character then
							disconnectConnections({
								aliveRemovedConnection,
								blindedAddedConnection,
								blindedRemovedConnection,
								playerEntryChildRemovedConnection,
								canIndicateRemovedConnection,
								untrackableAddedConnection,
								untrackableRemovedConnection
							})
						end
					end)
				end
			end
		end
		invisibleAddedConnection = collectionService:GetInstanceAddedSignal("invisible"):Connect(function(instance)
			-- [FIX] REFRESH THE VISUAL STATE
			if instance ~= character then
				-- Case A: a marked exe becomes INVISIBLE
				if collectionService:HasTag(instance, "indicated") then
					task.delay(0.05, function()
						-- force the update: body -> 0.999, blood -> 1
						shortcuts.hideTarget(instance, 2, 1)
					end)
				end

				-- Case B: detect when it becomes VISIBLE again to restore the blood
				local invisibleRemovedConnection = nil
				invisibleRemovedConnection = collectionService:GetInstanceRemovedSignal("invisible"):Connect(function(removedInstance)
					if removedInstance == instance then
						if invisibleRemovedConnection then
							invisibleRemovedConnection:Disconnect()
							invisibleRemovedConnection = nil
						end

						-- if it is still marked when it becomes visible, restore: body -> 0, blood -> 0
						if collectionService:HasTag(removedInstance, "indicated") then
							shortcuts.hideTarget(removedInstance, 2, 0)
						end
					end
				end)
			end

			-- original local client logic (kept intact)
			if instance == character and collectionService:HasTag(character, "invisible") then
				shortcuts.showHighlight(character, 0)
				-- renamed in the original to avoid clashing with the connection declared above
				local localInvisibleRemovedConnectionRegister = nil
				do
					-- scope copy made by the decompiler: the callback below closes over this copy
					local localInvisibleRemovedConnection = localInvisibleRemovedConnectionRegister
					localInvisibleRemovedConnection = collectionService:GetInstanceRemovedSignal("invisible"):Connect(function(removedInstance)
						if removedInstance == character then
							shortcuts.hideHighlight(character)
							disconnectConnections({
								localInvisibleRemovedConnection
							})
						end
					end)
				end
			end
		end)
		canIndicateAddedConnection = collectionService:GetInstanceAddedSignal("canIndicate"):Connect(function(instance)
			-- [NEW] WARNING MESSAGE EXCLUSIVE TO DIVA DOLL
			if instance ~= character and character:GetAttribute("DivaDoll") then
				local playerGui = game.Players.LocalPlayer:FindFirstChild("PlayerGui")
				local hud = playerGui and playerGui:FindFirstChild("gui") and playerGui.gui:FindFirstChild("hud")
				local msgLabel = hud and hud:FindFirstChild("gamemodeMessage")

				if msgLabel then
					msgLabel.Text = "EL EXE ESTA TRATANDO DE INDICARTE"
					msgLabel.Visible = true
					msgLabel.TextTransparency = 0
					if msgLabel:FindFirstChild("stroke") then
						msgLabel.stroke.Transparency = 0
					end

					local soundEffects = game.SoundService:FindFirstChild("soundEffects")
					if soundEffects
						and soundEffects:FindFirstChild("regularSoundEffects")
						and soundEffects.regularSoundEffects:FindFirstChild("heartbeat") then

						soundEffects.regularSoundEffects.heartbeat:Play()
					end

					task.delay(4, function()
						local tweenService = game:GetService("TweenService")
						local fadeTweenInfo = TweenInfo.new(0.5)
						tweenService:Create(msgLabel, fadeTweenInfo, { TextTransparency = 1 }):Play()
						if msgLabel:FindFirstChild("stroke") then
							tweenService:Create(msgLabel.stroke, fadeTweenInfo, { Transparency = 1 }):Play()
						end
						task.delay(0.5, function()
							msgLabel.Visible = false
						end)
					end)
				end
			end

			if instance == character and collectionService:HasTag(character, "canIndicate") then
				local aliveAddedConnectionRegister = nil
				local canIndicateRemovedConnectionRegister = nil
				do
					-- scope copies made by the decompiler: the callbacks below close over these
					-- copies; the outer variables above are never read again
					local aliveAddedConnection, canIndicateRemovedConnection = aliveAddedConnectionRegister,
						canIndicateRemovedConnectionRegister
					task.delay(3, function()
						if collectionService:HasTag(character, "canIndicate") then
							aliveAddedConnection = collectionService:GetInstanceAddedSignal("alive"):Connect(function(newAlive)
								if newAlive ~= character then
									setTarget(newAlive)
								end
							end)
							for _, aliveTarget in pairs(collectionService:GetTagged("alive")) do
								if aliveTarget ~= character then
									setTarget(aliveTarget)
								end
							end
						end
					end)
					canIndicateRemovedConnection = collectionService:GetInstanceRemovedSignal("canIndicate"):Connect(function(removedInstance)
						if removedInstance == character then
							for _, aliveTarget in pairs(collectionService:GetTagged("alive")) do
								if aliveTarget:FindFirstChildOfClass("Highlight")
									and aliveTarget:FindFirstChildOfClass("Highlight").OutlineColor == indicatedColor then

									shortcuts.hideHighlight(aliveTarget)
									shortcuts.removeSpecificDirectionalIndicator(aliveTarget)
									shortcuts.removeArrowTag(aliveTarget)
								end
							end
							disconnectConnections({
								canIndicateRemovedConnection,
								aliveAddedConnection
							})
						end
					end)
				end
			end
		end)
	end
}
