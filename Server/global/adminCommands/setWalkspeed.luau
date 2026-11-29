--!strict
--[[
	Set the walkspeed of a player. You can make them run super super fast,
	or just make the walk really slow. This will be a lot of fun ingame!
--]] 

return function(executor: Player, walkspeedInt: string)
	warn(walkspeedInt)
	local walkspeedInt = tonumber(walkspeedInt)
	assert(typeof(walkspeedInt) == "number")
	
	local character = executor.Character
	if not character then
		return
	end
	
	local humanoid: Humanoid = character:WaitForChild("Humanoid") 
	humanoid.WalkSpeed = walkspeedInt
	-- [AC-V1.1] Autorizar la velocidad alta ante el guardián de movimiento
	-- (sin esto, un valor > 160 haría que el anticheat frene al jugador).
	local playerGuiStats = executor:FindFirstChild("PlayerGui") and executor.PlayerGui:FindFirstChild("stats")
	if playerGuiStats then
		playerGuiStats:SetAttribute("acMaxSpeed", (walkspeedInt > 72) and walkspeedInt or nil)
	end
end