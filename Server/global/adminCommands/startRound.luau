--!strict 

local rounds = require(game.ServerScriptService.game.rounds)
return function(executor: Player)
	game.ReplicatedStorage.settingsDisplay.intermission.Value = 0 
end