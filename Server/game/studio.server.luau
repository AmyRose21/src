--!strict

-- Services
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Lightning = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

-- Reference
local dummies = ReplicatedStorage:WaitForChild("dummies")
local continueDummies = dummies:WaitForChild("continue")
local selectionDummies = dummies:WaitForChild("selection")
local gameFolder = workspace:FindFirstChild("game")
local globalFolder = ServerScriptService:FindFirstChild("global")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local isStudio = RunService:IsStudio()

-- Variables
local settingsDisplay = ReplicatedStorage:WaitForChild("settingsDisplay")
local studioSettings = globalFolder:FindFirstChild("studioSettings")
local devGameID = isStudio and game.PlaceId or 119243134069495
local disableTesting = false

-- External
Players.PlayerAdded:Connect(function(player: Player): ()
	if disableTesting then
		return
	end
	
	for _, object in ipairs(Lightning:GetChildren()) do
		if not (object.ClassName == "Atmosphere" or object.ClassName == "Sky")then
			if not object.Enabled then
				object.Enabled = true
			end
		end
	end
	
	local leakPreventionGui = ServerStorage:FindFirstChild("leakPrevention")
	if leakPreventionGui then
		if game.PlaceId == devGameID  then
			leakPreventionGui:Clone().Parent = player:WaitForChild("PlayerGui")
		end
    end
    
    --if game.PlaceId == devGameID then
    --   local devStructure = script:FindFirstChild("devStructure")
    --   if devStructure then
    --        local gameStructure = gameFolder:FindFirstChild("structure")
    --        if gameStructure then
    --            gameStructure:Destroy()
    --        end
    --        
    --        local characterInfo = gameFolder:FindFirstChild("characterInfo")
    --        local rules = gameFolder:FindFirstChild("rules")
    --        local exeList = gameFolder:FindFirstChild("exeList")
    --        local mapList = gameFolder:FindFirstChild("mapList")
    --        local credits = gameFolder:FindFirstChild("credits")
    --        local fanart = gameFolder:FindFirstChild("fanart")
    --        if characterInfo then
    --            characterInfo:PivotTo(CFrame.new(Vector3.new(22.25, 12.25, 147.037)))
    --            rules:PivotTo(CFrame.new(Vector3.new(-5.05, 9.546, -29.72)) * CFrame.Angles(0, math.rad(180), 0))
    --            exeList:PivotTo(CFrame.new(Vector3.new(16.2, 9.643, -30.714)) * CFrame.Angles(0, math.rad(180), 0))
    --            mapList:PivotTo(CFrame.new(Vector3.new(39.2, 9.643, -30.717)) * CFrame.Angles(0, math.rad(180), 0))
    --            credits:PivotTo(CFrame.new(Vector3.new(91.692, 11.834, 0.346))  * CFrame.Angles(0, math.rad(90), 0))
    --            fanart:PivotTo(CFrame.new(Vector3.new(91.716, 12.067, 47.689))  * CFrame.Angles(0, math.rad(90), 0))
    --            
    --            for i, v in characterInfo:GetChildren() do
    --                if v.Name == "gui" then
    --                    for k, o in pairs(v:GetChildren()) do
    --                        if o.Name == "static" then
    --                            continue
    --                        end
    --                        
    --                        if o.Name == "characters" then
    --                            o:ClearAllChildren()
    --                            continue
    --                        end
    --                        
    --                        o:Destroy()
    --                    end
    --                    
    --                    continue
    --                end
    --                
    --                if v.Name == "border" then
    --                    v.Transparency = 1
    --                    continue
    --                end
    --                
    --                if v.Name == "light" then
    --                    v.Enabled = false
    --                    continue
    --                end
    --                
    --                v:Destroy()
    --            end
    --        end
    --        
    --        local clonedStructure = devStructure:Clone()
    --        clonedStructure.Name = "structure"
    --        clonedStructure.Parent = gameFolder
    --   end
    --end
	
	if isStudio then
		for _, studioObject in pairs(studioSettings:GetChildren()) do
			for _, realObject in pairs(settingsDisplay:GetChildren()) do
				if (studioObject.Name == realObject.Name) and (studioObject.ClassName == realObject.ClassName) then
					local studioValue = studioObject.Value
					local realValue = realObject.Value
					local isDefault = false
					if studioObject.ClassName == "BoolValue" then
						isDefault = studioValue == false
					elseif studioObject.ClassName == "IntValue" or studioObject.ClassName == "NumberValue" then
						isDefault = studioValue == 0
					elseif studioObject.ClassName == "StringValue" then
						isDefault = studioValue == ""
					end

					if not isDefault and studioValue ~= realValue then
						realObject.Value = studioValue
					end
				end
			end
		end
	end
end)