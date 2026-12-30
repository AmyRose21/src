--!strict

-- Services
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

-- Reference
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local assetsFolder = ServerStorage:FindFirstChild("assets")
local globalFolder = ServerScriptService:FindFirstChild("global")
local studioSettings= globalFolder:FindFirstChild("studioSettings")
local signalsFolder = globalFolder:FindFirstChild("signals")
local isStudio = RunService:IsStudio()

-- Modules
local rounds = require(serverGameFolder:FindFirstChild("rounds"))
local maps = require(serverGameFolder:FindFirstChild("maps"))

-- Signals
local roundStarted = signalsFolder:FindFirstChild("roundStarted")
local roundEnded = signalsFolder:FindFirstChild("roundEnded")

-- External
roundStarted.Event:Connect(function(players: { Player }, mapInfo: any): ()
	local mapName = maps.getName()
	if mapName == "kind and fair" then
		local mapData = mapInfo and mapInfo.mapData
		local currentMap = maps.get(true)
		if not currentMap then
			return
		end

		local mapLayout = currentMap:FindFirstChild("layout")
		if not mapLayout then
			return
		end

		local mapFireworks = mapLayout:FindFirstChild("fireworks")
		if not mapFireworks then
			return
		end
	
		local fireworkEffect = assetsFolder:FindFirstChild("fireworkEffect")
		if not fireworkEffect then
			return
		end

		-- [S69 · FUGA] Este bucle era infinito: cada ronda en este mapa dejaba una
		-- corrutina viva para siempre y TODAS las antiguas volvian a disparar los
		-- fuegos artificiales al llegar a 80 s, sobre un mapa ya destruido (errores
		-- al parentar el efecto clonado). Ahora la corrutina termina en cuanto el
		-- mapa deja de estar en el Workspace (maps.cleanup lo destruye al acabar la
		-- ronda); durante la ronda nada cambia.
		coroutine.wrap(function()
			while mapFireworks:IsDescendantOf(workspace) do
				local currentTime = rounds.getTime()
				if currentTime == 80 then
					for _, firework in pairs(mapFireworks:GetChildren()) do
						if firework.Name == "firework" then
							task.delay(math.random(0, 20), function()
								if not firework.Parent then return end -- [S69] la ronda acabo antes de que salte
								local fire = firework:FindFirstChild("fire")
								local template = firework:FindFirstChild("template")
								local explosion = firework:FindFirstChild("explosion")
								local fireworkStarted = firework:FindFirstChild("fireworkStarted")
								local pop = firework:FindFirstChild("pop")
								
								local clonedEffect = fireworkEffect:Clone()
								clonedEffect.Parent = firework
								
								if fireworkStarted then
									fireworkStarted:Play()
								end

								if fire then
									fire.Enabled = true
								end

								if template then 
									template.Enabled = true
								end

								local tweenInfo = TweenInfo.new(2.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
								local targetPosition = firework.Position + Vector3.new(0, 100, 0)
								local tween = TweenService:Create(firework, tweenInfo, { Position = targetPosition })

								task.spawn(function()
									if pop then
										for i = 1, 3 do
											pop:Play()
											task.wait(0.2)
										end
									end
								end)

								tween:Play()

								task.wait(2.5)

								if explosion then 
									explosion:Play()
								end
								
								if fire then
									fire.Enabled = false
								end

								if template then 
									template.Enabled = false
								end
								
								clonedEffect:Emit(80)
								firework.Transparency = 1

								task.wait(2)
								firework:Destroy()
							end)
						end
					end
				end
				task.wait(1)
			end
		end)()
	end
end)