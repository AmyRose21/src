--Created by StarWars
local Airstrike = {}

local Jet = require(script.Jet)

function Airstrike:Spawn(player, location)
	local NewJet = Jet.new(player, location)
	NewJet:Fly()
end

return Airstrike