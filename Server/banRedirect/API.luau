--!strict

--[[
	5/16/2025
	@wyatt
]]--

local HttpService = game:GetService("HttpService")

local API = {}

function API:GetAsync(url: string): any?
	for i = 1, 3 do
		local success, response = pcall(function()
			return HttpService:GetAsync(url, false)
		end)
		
		if not success then
			warn(`[{script.Name}] [{i}]: {response}`)
		else
			local s, r = pcall(function()
				return HttpService:JSONDecode(response)
			end)
			
			if not s then
				warn(`[{script.Name}] [{i}]: {r}`)
			else
				return r
			end
		end
		
		task.wait(1)
	end
	
	return nil
end

function API:GetStatus(universeId: number): { [string]: any }?
	local url = `https://games.roproxy.com/v1/games/multiget-playability-status?universeIds={universeId}`
	local data = API:GetAsync(url)

	if typeof(data) == "table" and #data > 0 then
		return data[1]
	end

	return nil
end

return API