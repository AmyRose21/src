--!strict

--[[
	5/16/2025
	@wyatt
]]--

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local ServerScriptService = game:GetService("ServerScriptService")
local HttpService = game:GetService("HttpService")

local API = require(script.API)
local FirebaseService = require(ServerScriptService:WaitForChild("FirebaseService"))

type Game = {
	Place: number,
	Universe: number
}

local Firebase = FirebaseService:GetFirebase("BanRedirect")
local rng = Random.new()

local function check(gameData: Game): boolean?
	local status = API:GetStatus(gameData.Universe)
	if not status then
		return
	end
	
	return status.isPlayable
end

local function teleport(placeId: number, players: { Instance }, options: Instance?)
	local retries = 5
	local success = nil
	local response = nil

	for i = 1, retries do
		local s, r = pcall(function()
			return TeleportService:TeleportAsync(placeId, players, options)
		end)

		success = s
		response = r

		if success then
			break
		end

		task.wait(1)
	end

	if not success then
		warn(`[{script.Name}]: {response}`)
	end

	return success, response
end

game:BindToClose(function()
	local status = API:GetStatus(game.GameId)
	if not status then
		return
	end
	
	if status.playabilityStatus ~= "GameUnapproved" or status.isPlayable then
		return
	end
	
	local gamesData = Firebase:GetAsync("Games")
	if not gamesData then
		return
	end

	local Games = HttpService:JSONDecode(gamesData)
	if not Games then
		return
	end
	
	--[[
	
	Data is set by a discord bot that sets different data tables in the firebase
	
	]]--

	local games = {}
	for _, gameData: Game in ipairs(Games) do
		if not check(gameData) then
			continue
		end
		
		table.insert(games, gameData)
	end
	
	if #games < 1 then
		return
	end
	
	local chosen = games[rng:NextInteger(1, #games)]
	local players = Players:GetPlayers()
	if #players < 1 then
		return
	end
	
	teleport(chosen.Place, players)
end)