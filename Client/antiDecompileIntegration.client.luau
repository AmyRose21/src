local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local localPlayer = Players.LocalPlayer

-- pls save me
if RunService:IsStudio() then
	script:Destroy()
	return
end

-- safety measures
task.spawn(function()
	while wait(0.033) do
		script.Name = tostring(Random.new():NextNumber(1, 9999999999999))
	end
end)

coroutine.wrap(function()
    local function monitorScript(scriptToMonitor)
        scriptToMonitor.Destroying:Connect(function()
            localPlayer:Kick("protected script removed")
        end)

        if scriptToMonitor:GetAttribute("Disabled") ~= nil then
            scriptToMonitor:GetPropertyChangedSignal("Enabled"):Connect(function()
                if not scriptToMonitor.Enabled then
                    localPlayer:Kick("protected script disabled")
                end
            end)
        end
    end
    
    monitorScript(script.Parent.antiDex)
end)()

-- method 1
RunService.PreRender:Connect(function()
	if game:FindService("UGCValidationService") then
		while true do
			local HumanoidDescription = Instance.new("HumanoidDescription")
			HumanoidDescription.FaceAccessory = "0"

			GuiService:CloseInspectMenu()
			GuiService:InspectPlayerFromHumanoidDescription(HumanoidDescription, utf8.char(8203):rep(100000))
		end
	end
end) 