--!strict
--[[
    SOUL SIGHT  (client side)

    Hand-written detector started from indicators/init.luau. Depending on the
    attributes of the LOCAL character (IsAmyPrime / DivaDoll / IsSallyTrue, IsSonicPrime
    or IsShady) every OTHER player's character gets a "SoulSight" BillboardGui with a
    coloured label above its head and a "SoulSightHighlight" outline, naming the
    character's special role (Amy, Shady, Sonic, Diva Doll, True Sally) as seen from
    the local player's perspective. Characters tagged "exe" never get a label. The
    scan runs once at start and again whenever a character is tagged "morphed" or the
    "exe" tag is added to / removed from a character.

    setSoulSight(...) arguments (from the call in indicators/init.luau):
      _                   Model        the local player's character (ignored: the module reads
                                       Players.LocalPlayer.Character itself)
      _                   Instance     PlayerGui.stats (ignored)

    The --!strict directive was already in the original. The Spanish comments of the
    original were translated to English.
]]

local soulSight = {}
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

function soulSight.setSoulSight(_, _)
	local LocalPlayer = Players.LocalPlayer

	local function createTrueLabel(targetCharacter)
		local localCharacter = LocalPlayer.Character
		if not localCharacter then return end
		if targetCharacter == localCharacter then return end

		-- the EXE does not get a friendly survivor name (translated)
		if CollectionService:HasTag(targetCharacter, "exe") then return end

		local targetPlayer = Players:GetPlayerFromCharacter(targetCharacter)
		if not targetPlayer then return end

		-- we check IN REAL TIME whether the local player has the vision active (translated)
		local isSpecialAmy = localCharacter:GetAttribute("IsAmyPrime") or localCharacter:GetAttribute("DivaDoll") or localCharacter:GetAttribute("IsSallyTrue")
		local isSonic = localCharacter:GetAttribute("IsSonicPrime")
		local isShady = localCharacter:GetAttribute("IsShady")

		if not (isSpecialAmy or isSonic or isShady) then return end

		-- cleanup of previous UI (translated)
		if targetCharacter:FindFirstChild("SoulSight") then targetCharacter.SoulSight:Destroy() end
		if targetCharacter:FindFirstChild("SoulSightHighlight") then targetCharacter.SoulSightHighlight:Destroy() end

		local billboard = Instance.new("BillboardGui")
		billboard.Name = "SoulSight"
		billboard.Size = UDim2.new(0, 200, 0, 40)
		billboard.StudsOffset = Vector3.new(0, 4.5, 0)
		billboard.AlwaysOnTop = true

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, 0, 1, 0)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.FredokaOne
		label.TextSize = 16
		label.TextStrokeTransparency = 0.4

		local highlight = Instance.new("Highlight")
		highlight.Name = "SoulSightHighlight"
		highlight.FillTransparency = 0.85
		highlight.OutlineTransparency = 0.1
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop

		-- ==========================================
		--[SONIC PRIME PERSPECTIVE] (translated)
		-- ==========================================
		if isSonic then
			if targetCharacter:GetAttribute("IsAmyPrime") then
				label.Text = "❤ AMY ❤"
				label.TextColor3 = Color3.fromRGB(255, 105, 180)
				label.TextStrokeColor3 = Color3.fromRGB(150, 0, 80)
				highlight.FillColor = Color3.fromRGB(255, 105, 180)
				highlight.OutlineColor = Color3.fromRGB(255, 105, 180)
			elseif targetCharacter:GetAttribute("IsShady") then
				label.Text = "❤ SHADY (DAUGHTER) ❤"
				label.TextColor3 = Color3.fromRGB(255, 80, 80)
				label.TextStrokeColor3 = Color3.fromRGB(100, 0, 0)
				highlight.FillColor = Color3.fromRGB(255, 80, 80)
				highlight.OutlineColor = Color3.fromRGB(255, 80, 80)
			else
				return -- [FIX] IGNORE EVERYONE ELSE (translated)
			end

		-- ==========================================
		--[SHADY PERSPECTIVE] (translated)
		-- ==========================================
		elseif isShady then
			if targetCharacter:GetAttribute("IsAmyPrime") then
				label.Text = "❤ MOM (AMY) ❤"
				label.TextColor3 = Color3.fromRGB(255, 105, 180)
				label.TextStrokeColor3 = Color3.fromRGB(150, 0, 80)
				highlight.FillColor = Color3.fromRGB(255, 105, 180)
				highlight.OutlineColor = Color3.fromRGB(255, 105, 180)
			elseif targetCharacter:GetAttribute("IsSonicPrime") then
				label.Text = "✦ DAD? (SONIC) ✦"
				label.TextColor3 = Color3.fromRGB(50, 150, 255)
				label.TextStrokeColor3 = Color3.fromRGB(0, 50, 150)
				highlight.FillColor = Color3.fromRGB(50, 150, 255)
				highlight.OutlineColor = Color3.fromRGB(50, 150, 255)
			else
				return -- [FIX] IGNORE EVERYONE ELSE (translated)
			end

		-- ==========================================
		--[AMY / DIVA / SALLY PERSPECTIVE] (translated)
		-- ==========================================
		else
			if targetCharacter:GetAttribute("IsShady") then
				label.Text = "❤ SHADY (DAUGHTER) ❤"
				label.TextColor3 = Color3.fromRGB(255, 80, 80)
				label.TextStrokeColor3 = Color3.fromRGB(100, 0, 0)
				highlight.FillColor = Color3.fromRGB(255, 80, 80)
				highlight.OutlineColor = Color3.fromRGB(255, 80, 80)
			elseif targetCharacter:GetAttribute("DivaDoll") or targetCharacter:GetAttribute("IsRougePrime") or targetPlayer.Name == "wxaa_flire" then
				label.Text = "★ DIVA DOLL (ROUGE) ★"
				label.TextColor3 = Color3.fromRGB(220, 120, 255)
				label.TextStrokeColor3 = Color3.fromRGB(60, 0, 100)
				highlight.FillColor = Color3.fromRGB(220, 120, 255)
				highlight.OutlineColor = Color3.fromRGB(220, 120, 255)
			elseif targetCharacter:GetAttribute("IsSallyTrue") then
				label.Text = "✿ TRUE SALLY ✿"
				label.TextColor3 = Color3.fromRGB(100, 255, 255)
				label.TextStrokeColor3 = Color3.fromRGB(0, 80, 100)
				highlight.FillColor = Color3.fromRGB(100, 255, 255)
				highlight.OutlineColor = Color3.fromRGB(100, 255, 255)
			elseif targetPlayer.Name == "SonicTheHedgehog_Dm0" or targetCharacter:GetAttribute("IsSonicPrime") then
				label.Text = "✦ SONIC ✦"
				label.TextColor3 = Color3.fromRGB(50, 150, 255)
				label.TextStrokeColor3 = Color3.fromRGB(0, 50, 150)
				highlight.FillColor = Color3.fromRGB(50, 150, 255)
				highlight.OutlineColor = Color3.fromRGB(50, 150, 255)
			else
				return -- [FIX] IGNORE EVERYONE ELSE (it no longer says FAKER to everybody) (translated)
			end
		end

		label.Parent = billboard
		local humanoidRootPart = targetCharacter:FindFirstChild("HumanoidRootPart")
		if humanoidRootPart then
			billboard.Parent = humanoidRootPart
			highlight.Parent = targetCharacter
		end
	end

	local function scanAll()
		for _, player in ipairs(Players:GetPlayers()) do
			if player.Character then createTrueLabel(player.Character) end
		end
	end

	-- update whenever anybody (including us) receives their character (morphed) (translated)
	CollectionService:GetInstanceAddedSignal("morphed"):Connect(function(_)
		task.wait(1.5) -- give the server time to assign the character attributes (translated)
		scanAll()
	end)

	-- if somebody stops being EXE they are marked as a Survivor in the vision (translated)
	CollectionService:GetInstanceRemovedSignal("exe"):Connect(function(_)
		task.wait(0.5)
		scanAll()
	end)

	-- if somebody becomes EXE their friendly label is removed (translated)
	CollectionService:GetInstanceAddedSignal("exe"):Connect(function(newExe)
		local label = newExe:FindFirstChild("SoulSight", true)
		if label then label:Destroy() end
		local highlight = newExe:FindFirstChild("SoulSightHighlight")
		if highlight then highlight:Destroy() end
	end)

	scanAll()
end

return soulSight
