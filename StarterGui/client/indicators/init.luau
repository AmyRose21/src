--[[
    INDICATORS  (client side)

    Entry point of the client indicator system. Builds the shared pieces (a blank
    Highlight template, clones of the tag / arrow templates, the radar template and
    its list) and starts every detector in a fixed order; the detectors only store
    their signal connections, so this function just sets everything up. The indicator
    GUI is shown while the local character is "in-game", is made visible whenever the
    intro hides and hidden whenever the game over screen shows; when the local
    humanoid dies every "morphed" character loses its highlight, tag and arrow tag.
    A hand-written block near the end also starts the Soul Sight detector.

    setIndicators(...) arguments (from the call in init.client.luau):
      intro               Instance     hud.intro (Visible -> false shows the indicators)
      gameOver            Instance     hud.gameOver (Visible -> true hides the indicators)
      displayStats        Folder       ReplicatedStorage.displayStats (passed to setShortcuts)
      currentCamera       Camera       workspace.CurrentCamera (directional indicators)
      humanoid            Humanoid     the local character's Humanoid (Died)
      character           Model        the local player's character
      indicatorsHud       Instance     hud.indicators (children "template" and "list")
      tagTemplate         Instance     localStorage.tag (cloned for setShortcuts)
      arrowTemplate       Instance     localStorage.arrow (cloned for setShortcuts)
      collectionService   CollectionService
      userInputService    UserInputService (passed to setShortcuts, unused there)
      tweenService        TweenService (downed detector)
      runService          RunService   (directional indicators / sensor detector)
      displayPlayers      Folder       ReplicatedStorage.displayPlayers
      players             Players      (morphed / indicated detectors)
      stats               Instance     PlayerGui.stats (soul sight)
      localStorage        Folder       ReplicatedStorage.localStorage (ability detector)

    The Spanish comment of the hand-written block was translated to English.
]]

return {
	setIndicators = function(intro, gameOver, displayStats, currentCamera, humanoid, character, indicatorsHud, tagTemplate, arrowTemplate,
		collectionService, userInputService, tweenService, runService, displayPlayers, players, stats, localStorage)
		local directionalTemplate = indicatorsHud:WaitForChild("template")
		local indicatorList = indicatorsHud:WaitForChild("list")
		local highlightTemplate = Instance.new("Highlight")
		local detectors = script.detectors
		local tagTemplateCopy = tagTemplate:Clone()
		local arrowTemplateCopy = arrowTemplate:Clone()
		local introVisibilityConnection = nil
		local gameOverVisibilityConnection = nil
		local humanoidDiedConnection = nil
		local shortcuts = require(script.shortcuts)
		local directionalIndicators = require(script.directionalIndicators)
		local downedDetector = require(detectors.downedDetector)
		local indicatedDetector = require(detectors.indicatedDetector)
		local morphedDetector = require(detectors.morphedDetector)
		local redRingDetector = require(detectors.redRingDetector)
		local sensorDetector = require(detectors.sensorDetector)
		local exeDetector = require(detectors.exeDetector)
		local abilityDetector = require(detectors.abilityDetector)
		local hitIndicator = require(detectors.hitIndicator)
		local teamDetector = require(detectors.teamDetector)
		highlightTemplate.FillColor = Color3.fromRGB(255, 255, 255)
		highlightTemplate.Name = "highlight"
		highlightTemplate.FillTransparency = 0.999
		highlightTemplate.OutlineTransparency = 1
		if collectionService:HasTag(character, "in-game") then
			indicatorsHud.Visible = true
		else
			indicatorsHud.Visible = false
		end
		introVisibilityConnection = intro:GetPropertyChangedSignal("Visible"):Connect(function()
			if intro.Visible == false then
				indicatorsHud.Visible = true
			end
		end)
		gameOverVisibilityConnection = gameOver:GetPropertyChangedSignal("Visible"):Connect(function()
			if gameOver.Visible == true then
				indicatorsHud.Visible = false
			end
		end)
		humanoidDiedConnection = humanoid.Died:Connect(function()
			humanoidDiedConnection:Disconnect()
			humanoidDiedConnection = nil
			for _, morphedCharacter in pairs(collectionService:GetTagged("morphed")) do
				shortcuts.hideHighlight(morphedCharacter)
				shortcuts.removeTag(morphedCharacter)
				shortcuts.removeArrowTag(morphedCharacter)
			end
		end)

		-- [INJECTION SURGERY: ACTIVATION OF THE FIXED SOUL SIGHT] (translated from the Spanish original)
		local soulSightModule = require(detectors:WaitForChild("soulSight"))
		if soulSightModule then
			soulSightModule.setSoulSight(character, stats)
		end

		shortcuts.setShortcuts(character, collectionService, displayStats, highlightTemplate, tagTemplateCopy, arrowTemplateCopy, userInputService,
			tweenService, directionalTemplate, indicatorList)
		abilityDetector.setAbilityDetector(shortcuts, collectionService, character, localStorage, displayPlayers)
		hitIndicator.setHitIndicator(shortcuts, abilityDetector, character, collectionService)
		directionalIndicators.setDirectionalIndicators(currentCamera, indicatorList, indicatorsHud, runService,
			collectionService)
		downedDetector.setDownedDetector(shortcuts, collectionService, tweenService, character, displayPlayers, indicatorList)
		indicatedDetector.setIndicatedDetector(shortcuts, collectionService, character, displayPlayers, players)
		morphedDetector.setMorphedDetector(shortcuts, collectionService, players)
		redRingDetector.setRedRingDetector(shortcuts, collectionService, character, displayPlayers, indicatorList)
		sensorDetector.setSensorDetector(shortcuts, hitIndicator, collectionService, runService, character, humanoid, stats)
		exeDetector.setExeDetector(shortcuts, sensorDetector, collectionService, character, humanoid)
		teamDetector.setTeamsDetector(character, collectionService, shortcuts)
	end
}
