--!strict
--@LocalOnex

local DEFAULT_DISTANCE_INTERVAL = 5

return function(player: Player, pos: Part|Vector3, interval: number?)
	local distanceInterval = interval or DEFAULT_DISTANCE_INTERVAL
	assert(typeof(distanceInterval)=='number')
	
	local character = player.Character
	if not character then
		return false
	end
	
	local hrp: Part = character:FindFirstChild("HumanoidRootPart") :: Part
	if not hrp then
		return false
	end
	
	if typeof(pos) == 'Instance' then
		pos = pos.Position
	end
	if typeof(pos) == "CFrame" then
		pos = pos.Position
	end
	
	assert(typeof(pos) == 'Vector3')
	
	if (hrp.Position - pos :: Vector3).Magnitude > distanceInterval then
		return false
	end
	
	return true
end