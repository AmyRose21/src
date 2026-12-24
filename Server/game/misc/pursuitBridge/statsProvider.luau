--!strict
-- [PUENTE PURSUITCORE] statsProvider =========================================
-- Builds the "Stats" folder that every copied PursuitCore system expects on
-- the character (per Sesion 10 design), following the ORIGINAL CharModule
-- provisioning order, plus the TD <==> PursuitCore tag bridges.
--
-- Stats layout on player.Character (the proxy):
--   Stats/
--     Cooldowns/<MoveName>            NumberValue (seconds left, 0 = ready)
--     StunTime                        NumberValue
--     IFrames                         NumberValue
--     Sprinting                       BoolValue
--     CanSprintToggle                 BoolValue
--     DamageSpeed                     NumberValue
--     Carry                           ObjectValue (nil = not carrying)
--     TotalDamage                     NumberValue (DamageModule appends)
--     Variables/
--       InSpectator                   BoolValue (shared variable, original game has it)
--       ...one value per move "Stats.Variables" list
--
-- Moveset source: ReplicatedStorage.CharacterMovesets.Users.<Dante> children
-- (the user copies them from their PursuitCore dump/Studio). If absent, the
-- provider degrades gracefully (no cooldown values, moves simply absent).
--
-- BRIDGES (both directions, debounced):
--   TD tag "stunned" added  -> Stats.StunTime > 0   (copied movesets pause)
--   Stats.StunTime written  -> TD stun via stunning.ApplyStun (once per write)
--   TD tag "iframes"        -> Stats.IFrames = 7
-- ============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local statsProvider = {}

local function getStunningModule(): any
	local gameFolder = ServerScriptService:FindFirstChild("game")
	if not gameFolder then
		return nil
	end
	local stunning = gameFolder:FindFirstChild("stunning")
	if not stunning then
		return nil
	end
	local ok, module = pcall(function()
		return require(stunning)
	end)
	if ok then
		return module
	end
	return nil
end

-- Iterate the moveset ModuleScripts of a character and provision Stats.
-- We NEVER require them here (requiring would run their server branches);
-- we only read their .Stats fields is impossible without requiring, so the
-- Cooldowns are provisioned with the move NAME only (one NumberValue per
-- child ModuleScript of the character folder, like CharModule did with
-- v5.Stats.Name = script.Name).
local function provisionFromMovesets(statsFolder: Instance, teamFolderName: string, charDisplayName: string)
	local movesetsRoot = ReplicatedStorage:FindFirstChild("CharacterMovesets")
	if not movesetsRoot then
		return
	end
	local teamFolder = movesetsRoot:FindFirstChild(teamFolderName)
	if not teamFolder then
		return
	end
	local charFolder = teamFolder:FindFirstChild(charDisplayName)
	if not charFolder then
		return
	end
	local cooldowns = statsFolder:FindFirstChild("Cooldowns")
	if not cooldowns then
		return
	end
	for _, child in ipairs(charFolder:GetChildren()) do
		if child:IsA("ModuleScript") and child.Name ~= "init" then
			if not cooldowns:FindFirstChild(child.Name) then
				local nv = Instance.new("NumberValue")
				nv.Name = child.Name -- same convention as CharModule (Stats.Name = script.Name)
				nv.Value = 0
				nv.Parent = cooldowns
			end
		end
	end

	-- [SESION 19] Variables por moveset (fuente de verdad: el propio moveset)
	-- Los movesets reales declaran Stats.Variables = { {name, type, default} } y el
	-- juego original creaba cada valor en Stats.Variables (Dante: Wingbeat ->
	-- WingbeatJump/WingbeatReady, leidas por el InputControl y el moveset mismo).
	-- pcall contiene cualquier excepcion futura: solo se perderian las variables
	-- de ese moveset, nunca el attach.
	local variables = statsFolder:FindFirstChild("Variables")
	if not variables then
		variables = Instance.new("Folder")
		variables.Name = "Variables"
		variables.Parent = statsFolder
	end
	for _, child in ipairs(charFolder:GetChildren()) do
		if child:IsA("ModuleScript") and child.Name ~= "init" then
			local ok, moveset = pcall(function()
				return require(child)
			end)
			if ok and type(moveset) == "table" and type(moveset.Stats) == "table"
				and type(moveset.Stats.Variables) == "table" then
				for _, variableSpec in ipairs(moveset.Stats.Variables) do
					if type(variableSpec) == "table" and type(variableSpec[1]) == "string" then
						local varName = variableSpec[1]
						local varType = variableSpec[2]
						local default = variableSpec[3]
						if not variables:FindFirstChild(varName) then
							local inst: Instance
							if varType == "Bool" then
								inst = Instance.new("BoolValue")
								;(inst :: any).Value = default == true
							elseif varType == "Number" then
								inst = Instance.new("NumberValue")
								;(inst :: any).Value = type(default) == "number" and default or 0
							else
								inst = Instance.new("StringValue")
								;(inst :: any).Value = type(default) == "string" and default or ""
							end
							inst.Name = varName
							inst.Parent = variables
						end
					end
				end
			end
		end
	end
end

function statsProvider.attach(player: Player, teamFolderName: string, charDisplayName: string)
	local character = player.Character
	if not character then
		return
	end

	-- idempotent: refresh if it already exists (re-morph after respawn)
	local stats = character:FindFirstChild("Stats")
	if not stats then
		stats = Instance.new("Folder")
		stats.Name = "Stats"
		stats.Parent = character
	end

	local cooldowns = stats:FindFirstChild("Cooldowns")
	if not cooldowns then
		cooldowns = Instance.new("Folder")
		cooldowns.Name = "Cooldowns"
		cooldowns.Parent = stats
	end

	local variables = stats:FindFirstChild("Variables")
	if not variables then
		variables = Instance.new("Folder")
		variables.Name = "Variables"
		variables.Parent = stats
	end

	if not stats:FindFirstChild("StunTime") then
		local nv = Instance.new("NumberValue")
		nv.Name = "StunTime"
		nv.Parent = stats
	end
	if not stats:FindFirstChild("IFrames") then
		local nv = Instance.new("NumberValue")
		nv.Name = "IFrames"
		nv.Parent = stats
	end
	if not stats:FindFirstChild("Sprinting") then
		local bv = Instance.new("BoolValue")
		bv.Name = "Sprinting"
		bv.Parent = stats
	end
	if not stats:FindFirstChild("CanSprintToggle") then
		local bv = Instance.new("BoolValue")
		bv.Name = "CanSprintToggle"
		bv.Value = true
		bv.Parent = stats
	end
	if not stats:FindFirstChild("DamageSpeed") then
		local nv = Instance.new("NumberValue")
		nv.Name = "DamageSpeed"
		nv.Value = 1
		nv.Parent = stats
	end
	if not stats:FindFirstChild("Carry") then
		local ov = Instance.new("ObjectValue")
		ov.Name = "Carry"
		ov.Parent = stats
	end
	if not stats:FindFirstChild("TotalDamage") then
		local nv = Instance.new("NumberValue")
		nv.Name = "TotalDamage"
		nv.Parent = stats
	end
	-- shared variable the original game's server code created (used by movesets)
	if not variables:FindFirstChild("InSpectator") then
		local bv = Instance.new("BoolValue")
		bv.Name = "InSpectator"
		bv.Parent = variables
	end

	provisionFromMovesets(stats, teamFolderName, charDisplayName)

	-- Humanoid attributes the copied DamageModule multiplies with (nil would
	-- crash arithmetic inside it: DamageMult is multiplied on every .Damage).
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		if humanoid:GetAttribute("DamageMult") == nil then
			humanoid:SetAttribute("DamageMult", 1)
		end
		if humanoid:GetAttribute("DamageAdd") == nil then
			humanoid:SetAttribute("DamageAdd", 0)
		end
		if humanoid:GetAttribute("Downs") == nil then
			humanoid:SetAttribute("Downs", 1) -- 1 = still has a down (see faceBridge)
		end
		if humanoid:GetAttribute("Downed") == nil then
			humanoid:SetAttribute("Downed", false)
		end
		if humanoid:GetAttribute("InChase") == nil then
			humanoid:SetAttribute("InChase", false)
		end
	end

	statsProvider.attachTagBridges(player, character)
end

-- TD tags <-> Stats values. Debounced so a bridge reaction never re-triggers
-- itself (stunAppliedByBridge guard).
function statsProvider.attachTagBridges(player: Player, character: Model)
	local stats = character:FindFirstChild("Stats")
	if not stats then
		return
	end
	local stunTime = stats:FindFirstChild("StunTime")
	local iFrames = stats:FindFirstChild("IFrames")
	if not stunTime or not iFrames then
		return
	end

	local stun = getStunningModule()

	-- TD stun -> PursuitCore Stats.StunTime (copied movesets check StunTime)
	local tagConn = character:GetInstanceAddedSignal("stunned"):Connect(function(inst: Instance)
		if inst ~= character or stunTime.Value > 0 then
			return
		end
		stunTime.Value = 3 -- visible "you are stunned" window for pursuit logic
	end)
	local tagRemovedConn = character:GetInstanceRemovedSignal("stunned"):Connect(function(inst: Instance)
		if inst ~= character then
			return
		end
		stunTime.Value = 0
	end)

	-- PursuitCore Stats.StunTime -> TD stun (once per write, 0.25s debounce)
	local stunGuard = 0
	local stunConn = stunTime.Changed:Connect(function(newValue: number)
		if newValue <= 0 then
			return
		end
		if os.clock() - stunGuard < 0.25 then
			return
		end
		stunGuard = os.clock()
		if stun and stun.ApplyStun and character.Parent then
			pcall(function()
				stun.ApplyStun(character, newValue, nil, nil, nil)
			end)
		end
	end)

	-- TD iframes -> Stats.IFrames (read-only mirror of TD protection)
	local iframeConn = character:GetInstanceAddedSignal("iframes"):Connect(function(inst: Instance)
		if inst == character then
			iFrames.Value = 7
		end
	end)
	local iframeRemovedConn = character:GetInstanceRemovedSignal("iframes"):Connect(function(inst: Instance)
		if inst == character then
			iFrames.Value = 0
		end
	end)

	-- cleanup when the character goes away
	local ancestryConn = character.AncestryChanged:Connect(function()
		if not character.Parent then
			for _, conn in ipairs({ tagConn, tagRemovedConn, stunConn, iframeConn, iframeRemovedConn, ancestryConn }) do
				pcall(function()
					(conn :: any):Disconnect()
				end)
			end
		end
	end)
end

return statsProvider
