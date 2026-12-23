--!strict
--@localonex

local Players = game:GetService("Players")
local module = {}

local Airstrike = require(script.Airstrike)

-- this is the permission level of the script, you don't want people with a lower execution level
-- to execute this script, or even see it for that matter
module.permissionLevel = 99

-- execute the command
function module.callback(player: Player, number: number)
	assert(typeof(player) == "Instance")
	assert(typeof(number) == 'number')
	
	local char = player.Character
	if not char then
		return false, "Failed to get character"
	end
	
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return false, "Failed to get hrp"
	end
	
	if number == 0 then
		number = 15
	end
	 
	task.spawn(function()
		for i = 1, number do -- YES
			local location = hrp.Position + Vector3.new(math.random(-200, 200), math.random(-50, 50), math.random(-200, 200))
			task.spawn(function()
				Airstrike:Spawn(player, location)
			end)
			wait(0.1)
		end
	end)
	
	return true, nil
end

return module