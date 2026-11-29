--!strict 

return function(executor: Player, walkspeedInt: string)
	warn(walkspeedInt)
	local walkspeedInt = tonumber(walkspeedInt)
	assert(typeof(walkspeedInt) == "number")

	game.ReplicatedStorage.settingsDisplay.ingameTimer.Value = walkspeedInt
end