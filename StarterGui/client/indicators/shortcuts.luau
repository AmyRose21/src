--[[
    INDICATOR SHORTCUTS  (client side)

    Shared helpers of the client indicator system: every detector (and
    secondary/objects.luau, which receives this module as its indicatorsShortcuts
    argument) goes through here to recolour / show / hide a character's Highlight, to
    manage the name tags ("tag" BillboardGui with a "username" label), the arrow tags
    ("arrow" BillboardGui) and the radar arrows (children of hud.indicators.list, one
    per target and named after it).

    Most functions take a `teamFilter` (see checkFunctionState) that compares the team
    tag of the local character with the target's:
      false  only targets on the local team (a missing team on either side passes too)
      true   only targets NOT on the local team (a missing team on either side passes too)
      nil    every target

    Only one show tween is remembered (the last one created): hideHighlight cancels it,
    whoever its target was.

    setShortcuts(...) arguments (from the call in indicators/init.luau):
      character           Model        the local player's character (its team tag is the reference)
      collectionService   CollectionService (team tags)
      displayStats        Folder       ReplicatedStorage.displayStats (adminSettings.fakeUsername of a tag)
      highlightTemplate   Highlight    blank Highlight cloned by createHighlight
      tagTemplate         Instance     clone of localStorage.tag ("username" label)
      arrowTemplate       Instance     clone of localStorage.arrow ("arrow" label)
      _                   UserInputService (not used here)
      tweenService        TweenService (showHighlight tween)
      directionalTemplate Instance     hud.indicators.template (radar frame cloned per target)
      indicatorList       Instance     hud.indicators.list (parent of the radar frames)
]]

local shortcuts = {}

function shortcuts.setShortcuts(character, collectionService, displayStats, highlightTemplate, tagTemplate, arrowTemplate, _,
	tweenService, directionalTemplate, indicatorList)
	local activeHighlightTween = nil
	-- [S72] The indicators must never repaint the server's iframe glow ("ExeIframeHighlight",
	-- Stunning.luau): it is outline-only now and keeps its gold / red colour. The indicator
	-- highlight is the one named "highlight"; anything else that is not the iframe glow is
	-- accepted as a fallback so the detectors keep working on characters without one.
	local IFRAME_HIGHLIGHT_NAME = "ExeIframeHighlight"
	local function indicatorHighlight(target)
		local named = target:FindFirstChild("highlight")
		if named and named:IsA("Highlight") then
			return named
		end
		for _, child in ipairs(target:GetChildren()) do
			if child:IsA("Highlight") and child.Name ~= IFRAME_HIGHLIGHT_NAME then
				return child
			end
		end
		return nil
	end
	local highlightTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	function shortcuts.setHighlightColors(target, color, teamFilter)
		-- team tag of each side: "team1", "team2" or nil
		local localTeam = collectionService:HasTag(character, "team1") and "team1" or collectionService:HasTag(character, "team2") and "team2" or nil
		local targetTeam = collectionService:HasTag(target, "team1") and "team1" or collectionService:HasTag(target, "team2") and "team2" or nil
		if shortcuts.checkFunctionState(localTeam, targetTeam, teamFilter) == true and indicatorHighlight(target) then
			local highlight = indicatorHighlight(target)
			highlight.OutlineColor = color
			highlight.FillColor = color
		end
	end
	function shortcuts.showHighlight(target, outlineTransparency, teamFilter)
		local localTeam = collectionService:HasTag(character, "team1") and "team1" or collectionService:HasTag(character, "team2") and "team2" or nil
		local targetTeam = collectionService:HasTag(target, "team1") and "team1" or collectionService:HasTag(target, "team2") and "team2" or nil
		if shortcuts.checkFunctionState(localTeam, targetTeam, teamFilter) == true and indicatorHighlight(target) then
			local highlight = indicatorHighlight(target)
			local fillTransparency = outlineTransparency
			-- teammates keep an empty fill; everybody else gets at least 0.8
			if targetTeam == localTeam and localTeam ~= nil then
				fillTransparency = 1
			elseif outlineTransparency < 0.8 then
				fillTransparency = 0.8
			end
			activeHighlightTween = tweenService:Create(highlight, highlightTweenInfo, {
				OutlineTransparency = outlineTransparency,
				FillTransparency = fillTransparency
			})
			activeHighlightTween:Play()
		end
	end
	function shortcuts.hideHighlight(target)
		local localTeam = collectionService:HasTag(character, "team1") and "team1" or collectionService:HasTag(character, "team2") and "team2" or nil
		local targetTeam = collectionService:HasTag(target, "team1") and "team1" or collectionService:HasTag(target, "team2") and "team2" or nil
		if indicatorHighlight(target) then
			if activeHighlightTween ~= nil then
				activeHighlightTween:Cancel()
				activeHighlightTween = nil
			end
			local highlight = indicatorHighlight(target)
			-- a teammate keeps the grey teammate outline
			if localTeam == targetTeam and localTeam ~= nil then
				highlight.OutlineColor = Color3.fromRGB(222, 222, 222)
				highlight.FillTransparency = 1
				return
			else
				highlight.OutlineTransparency = 0.999
				highlight.FillTransparency = 0.999
			end
		end
	end
	function shortcuts.getHighlightColor(target)
		local outlineColor = nil
		if indicatorHighlight(target) then
			outlineColor = indicatorHighlight(target).OutlineColor
		end
		return outlineColor
	end
	function shortcuts.createHighlight(target)
		if indicatorHighlight(target) == nil then
			highlightTemplate:Clone().Parent = target
		end
	end
	function shortcuts.createDirectionalIndicator(target, color, strokeColor, teamFilter)
		local localTeam = collectionService:HasTag(character, "team1") and "team1" or collectionService:HasTag(character, "team2") and "team2" or nil
		local targetTeam = collectionService:HasTag(target, "team1") and "team1" or collectionService:HasTag(target, "team2") and "team2" or nil
		if shortcuts.checkFunctionState(localTeam, targetTeam, teamFilter) == true and indicatorList:FindFirstChild(target.Name) == nil then
			local indicatorFrame = directionalTemplate:Clone()
			local arrow = indicatorFrame.radar.arrow
			indicatorFrame.Name = target.Name
			indicatorFrame.Visible = false
			indicatorFrame.Parent = indicatorList
			arrow.TextColor3 = color
			arrow.TextStrokeColor3 = strokeColor or Color3.fromRGB(0, 0, 0)
		end
	end
	function shortcuts.changeDirectionalIndicatorColor(target, color)
		if indicatorList:FindFirstChild(target.Name) then
			indicatorList[target.Name].radar.arrow.TextColor3 = color
		end
	end
	function shortcuts.getDirectionalIndicatorColor(target)
		local color = nil
		if indicatorList:FindFirstChild(target.Name) then
			color = indicatorList[target.Name].radar.arrow.TextColor3
		end
		return color
	end
	function shortcuts.removeSpecificDirectionalIndicator(target)
		if indicatorList:FindFirstChild(target.Name) then
			indicatorList[target.Name]:Destroy()
		end
	end
	function shortcuts.removeAllDirectionalIndicators()
		for _, indicatorFrame in pairs(indicatorList:GetChildren()) do
			indicatorFrame:Destroy()
		end
	end
	function shortcuts.createTag(target, color, text, teamFilter)
		local localTeam = collectionService:HasTag(character, "team1") and "team1" or collectionService:HasTag(character, "team2") and "team2" or nil
		local targetTeam = collectionService:HasTag(target, "team1") and "team1" or collectionService:HasTag(target, "team2") and "team2" or nil
		if shortcuts.checkFunctionState(localTeam, targetTeam, teamFilter) == true and target:FindFirstChild("tag") == nil then
			local tag = tagTemplate:Clone()
			local username = tag:WaitForChild("username")
			local displayName = target.Name
			local playerStats = displayStats:FindFirstChild(target.Name)
			if playerStats ~= nil then
				local adminSettings = playerStats:FindFirstChild("adminSettings")
				if adminSettings ~= nil then
					local fakeUsername = adminSettings:WaitForChild("fakeUsername")
					if fakeUsername.Value ~= "" then
						displayName = fakeUsername.Value
					end
				end
			end
			username.TextColor3 = color
			username.Text = text or displayName
			tag.Parent = target
		end
	end
	function shortcuts.changeTag(target, color, text)
		if target:FindFirstChild("tag") then
			local username = target.tag:WaitForChild("username")
			username.TextColor3 = color or username.TextColor3
			username.Text = text or username.Text
		end
	end
	function shortcuts.removeTag(target)
		local localTeam = collectionService:HasTag(character, "team1") and "team1" or collectionService:HasTag(character, "team2") and "team2" or nil
		local targetTeam = collectionService:HasTag(target, "team1") and "team1" or collectionService:HasTag(target, "team2") and "team2" or nil
		if target:FindFirstChild("tag") then
			local tag = target.tag
			local username = tag.username
			-- a teammate keeps a white tag with its real name
			if localTeam == targetTeam and localTeam ~= nil then
				username.Text = target.Name
				username.TextColor3 = Color3.fromRGB(255, 255, 255)
				return
			else
				tag:Destroy()
			end
		end
	end
	function shortcuts.createArrowTag(target, color, teamFilter)
		local localTeam = collectionService:HasTag(character, "team1") and "team1" or collectionService:HasTag(character, "team2") and "team2" or nil
		local targetTeam = collectionService:HasTag(target, "team1") and "team1" or collectionService:HasTag(target, "team2") and "team2" or nil
		if shortcuts.checkFunctionState(localTeam, targetTeam, teamFilter) == true and target:FindFirstChild("arrow") == nil then
			local arrowTag = arrowTemplate:Clone()
			arrowTag:WaitForChild("arrow").ImageColor3 = color
			arrowTag.Parent = target
		end
	end
	function shortcuts.removeArrowTag(target)
		if target:FindFirstChild("arrow") then
			target.arrow:Destroy()
		end
	end
	-- team filter shared by the functions above:
	--   false -> only same team, true -> only different team, nil -> everybody;
	--   a missing team on either side always passes
	function shortcuts.checkFunctionState(localTeam, targetTeam, teamFilter)
		local passes = false
		if localTeam == targetTeam and teamFilter == false then
			return true
		elseif localTeam == nil or targetTeam == nil then
			return true
		elseif localTeam ~= targetTeam and teamFilter == true then
			return true
		else
			if teamFilter == nil then
				passes = true
			end
			return passes
		end
	end
end

return shortcuts
