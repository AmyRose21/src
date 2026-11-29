--!strict 

local rounds = require(game.ServerScriptService.game.rounds)

return function(executor: Player)
	rounds.endRound()
end