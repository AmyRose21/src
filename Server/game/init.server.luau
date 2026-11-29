--!native

-- Services
local RunService = game:GetService("RunService")

-- Reference
local isStudio = RunService:IsStudio()

-- Variables
local startTick = os.clock()

-- External
for _, module in ipairs(script:GetDescendants()) do
	if module:IsA("ModuleScript") then
		task.spawn(function()
			local success, response = pcall(function()
				require(module)
			end)
			
			if not success then
				warn("[Server-" .. module.Name .. "]: " .. response)
			end
		end)
	end
end

-- Internal
local endTick = os.clock()
local initializationDuration = endTick - startTick

warn(string.format("[Server]: initialized in %.3f seconds.", initializationDuration))