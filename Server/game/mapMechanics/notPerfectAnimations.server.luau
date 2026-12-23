--!strict

-- Services
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

-- Reference
local gameFolder = ServerScriptService:FindFirstChild("game")
local globalFolder = ServerScriptService:FindFirstChild("global")
local signals = globalFolder:FindFirstChild("signals")

-- Modules
local rounds = require(gameFolder:FindFirstChild("rounds"))
local maps = require(gameFolder:FindFirstChild("maps"))

-- Signals
local roundStarted = signals:FindFirstChild("roundStarted")
local roundEnded = signals:FindFirstChild("roundEnded")

-- Variables
local pinballTweenInfo = TweenInfo.new(2.05, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local connections = {}

-- External
roundStarted.Event:Connect(function(players, mapData)
	if maps.getName() ~= "not perfect" then
		return
	end
	
	local mapInWorkspace = maps.get(true)
	if not mapInWorkspace then
		return
	end
	
	local mapMechanics = mapInWorkspace:FindFirstChild("mechanics")
	if not mapMechanics then
		return
	end
	
	local layout = mapInWorkspace:FindFirstChild("layout")
	if not layout then
		return
	end
	
	local mainStage = layout:FindFirstChild("mainStage")
	if not mainStage then
		return
	end
	
	local mainStageDeco = mainStage:FindFirstChild("decoration")
	if not mainStageDeco then
		return
	end
	
	local decoHearts = mainStageDeco:FindFirstChild("hearts")
	if not decoHearts then
		return
	end
	
	-- hearts decoration handler
	--[Busca donde decían task.wait(0.0075) o 0.007 do.  Aplica este freno universal optimizador:]
	connections["hearts"] = coroutine.wrap(function()
		while task.wait(0.06) do  
	if ReplicatedStorage:GetAttribute("TimeStopped") then continue end -- [FIX THE WORLD]
	for _, child in pairs(decoHearts:GetChildren()) do
				if child:IsA("Model") then
					local shape = child:FindFirstChild("shape")
					if shape then
						-- Aumentamos sutilmente el Ángulo del Cframe como una solución paliativa si es mucho más suave su wait. 
						shape.CFrame = shape.CFrame * CFrame.Angles(0, math.rad(6), 0)
					end
				end
			end
		end
	end)()
	
	local decoGoals = mainStageDeco:FindFirstChild("goals")
	if not decoGoals then
		return
	end
	
	-- goals decoration handler
	connections["goals"] = coroutine.wrap(function()
		while task.wait(0.5) do
	if ReplicatedStorage:GetAttribute("TimeStopped") then continue end -- [FIX THE WORLD]
	for _, child in pairs(decoGoals:GetChildren()) do
				if child:IsA("Model") then
					local ball = child:FindFirstChild("ball")
					if ball then
						local sign = child:FindFirstChild("sign")
						local signGui = sign and sign:WaitForChild("gui")
						if ball.Color == Color3.fromRGB(255, 0, 0) then
							ball.Color = Color3.fromRGB(13, 0, 188) 
							signGui.Enabled = true
						else
							ball.Color = Color3.fromRGB(255, 0, 0)
							signGui.Enabled = false
						end
					end	
				end
			end
		end
	end)()
	
	local decoShapes = mainStageDeco:FindFirstChild("shapes")
	if not decoShapes then
		return
	end

	-- shapes decoration handler
	connections["shapes"] = coroutine.wrap(function()
	while task.wait(0.0075) do
	if ReplicatedStorage:GetAttribute("TimeStopped") then continue end -- [FIX THE WORLD]
	for _, child in pairs(decoShapes:GetChildren()) do
				if child:IsA("Model") then
					local shape = child:FindFirstChild("shape")
					if shape then
						shape.CFrame = shape.CFrame * CFrame.Angles(0, math.rad(2), 0)
					end
				end
			end
		end
	end)()
	
	local pinballs = mapMechanics and mapMechanics:FindFirstChild("pinballs")
	local pinballGoals = mapMechanics and mapMechanics:FindFirstChild("pinballGoals")
	
	-- pinballs decoration handler
	connections["pinballs"] = coroutine.wrap(function()
		for _, pinball in ipairs(pinballs:GetChildren()) do
			local foundPinballHitbox
			for _, v in pairs(pinballGoals:GetChildren()) do
				if string.find(v.Name, pinball.Name) then
					foundPinballHitbox = v
					break
				end
			end
			
			if foundPinballHitbox then
				task.spawn(function() 
					local originalPosition = pinball.PrimaryPart.CFrame
					while task.wait(2.5) do  
						if rounds.inProgress() then 
							local success, response = pcall(function()
								local targetCFrame
								if pinball and pinball.PrimaryPart then
									if (pinball.PrimaryPart.CFrame.Position - foundPinballHitbox.Position).Magnitude < 5 then
										targetCFrame = originalPosition
									else
										targetCFrame = foundPinballHitbox.CFrame
									end

									local tween = TweenService:Create(pinball.PrimaryPart, pinballTweenInfo, {
										CFrame = targetCFrame
									})

									tween:Play()
									tween.Completed:Wait()
								end
							end)
						end 
					end
				end)
			end
		end
	end)()
end)

roundEnded.Event:Connect(function()
	for coroutineName, coroutineThread in pairs(connections) do
		coroutine.close(coroutineThread)
	end
end)