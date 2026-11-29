--!strict
--[[
	Lightweight easy throttle for remoteEvents, functions, etc cleanly! @LocalOnex 
]]

local DEFAULT_TIMEOUT_INTERVAL = 1
 
return function(timeoutInterval: number?)
	local timeoutInterval = timeoutInterval or DEFAULT_TIMEOUT_INTERVAL
	local throttle = false
	
	return function()
		if throttle then
			return true
		end
		
		throttle = true
		task.delay(timeoutInterval, function()
			throttle = false
		end)
		return false
	end
end