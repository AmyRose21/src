--!strict

-- Top
local player = {}

-- Services
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

-- Modules
local mapsModule = require(ServerScriptService.game:FindFirstChild("maps"))

-- Reference
local gameFolder = workspace:FindFirstChild("game")
local box = gameFolder:FindFirstChild("box")

-- Variables
local boxSpawn = box:FindFirstChild("spawn")

-- Internal
function player.get(p: Player): (Player?, Instance?)
	if not p or not p.Parent then
		return nil, nil
	end
	
	return p, p.Parent
end

function player.teleportTo(p: Player, location: CFrame): ()
	if not p then
		return
	end

	local character = p.Character
	if not character then
		return
	end

	character:PivotTo(location)
	-- [AC-V1] Gracia para el guardián de movimiento (spawn del servidor).
	do local g = character; if g then g:AddTag("acTpGrace"); task.delay(2.5, function() if g and g.Parent then g:RemoveTag("acTpGrace") end end) end end
end

function player.teleportToBlackBox(p: Player): ()
	if not p then
		return
	end

	local character = p.Character
	if not character then
		return
	end
	
	if boxSpawn:IsA("Part") then
		character:PivotTo(boxSpawn.CFrame)
		-- [AC-V1] Gracia para el guardián de movimiento (spawn del servidor).
		do local g = character; if g then g:AddTag("acTpGrace"); task.delay(2.5, function() if g and g.Parent then g:RemoveTag("acTpGrace") end end) end end
	end
end

function player.teleportRandomLocation(p: Player, isExe: boolean?): boolean
	if not p or not p.Parent then
		return false
	end
	
	local character = p.Character
	if not character then
		return false
	end
	
	local currentMap = mapsModule.get(true)
	if not currentMap then
		return false
	end
	
	local default = currentMap:FindFirstChild("default")
	if not default then
		return false
	end
	
	local spawns = default:FindFirstChild("spawns")
	if not spawns then
		return false
	end
	
	-- [FIX FINAL ESCAPE] Fallbacks de lado: side2 -> side1 -> cualquier contenedor
	-- de spawns. Antes, si faltaba el lado pedido el TP fallaba EN SILENCIO y el
	-- jugador se quedaba clavado donde estaba (caja negra o mapa ya destruido).
	local playerSide = (isExe and spawns:FindFirstChild("side2")) or spawns:FindFirstChild("side1")
	if not playerSide then
		playerSide = spawns:FindFirstChildOfClass("Folder") or spawns:FindFirstChildOfClass("Model")
	end
	if not playerSide then
		return false
	end
	
	local sideChildren = playerSide:GetChildren()
	if not sideChildren or #sideChildren == 0 then
		return false
	end

	local chosenSpawn = sideChildren[math.random(1, #sideChildren)]
	if chosenSpawn then
		local ok = pcall(function()
			character:PivotTo(chosenSpawn.CFrame + Vector3.new(0, 5, 0))
			-- [AC-V1] Gracia para el guardián de movimiento (spawn del servidor).
			do local g = character; if g then g:AddTag("acTpGrace"); task.delay(2.5, function() if g and g.Parent then g:RemoveTag("acTpGrace") end end) end end
		end)
		return ok
	end
	return false
end


-- [NUEVO] Sistema Anti-Caída (Frame-Perfect & Dinámico)
local RunService = game:GetService("RunService")

-- [FIX FINAL ESCAPE] Cooldown de rescate por jugador: sin esto, el Heartbeat
-- re-teletransportaba al jugador CADA FRAME mientras su cliente cargaba la
-- zona nueva (el famoso 'TP infinito'), y ademas peleaba contra el ancla de
-- la transición de zona.
local rescueCooldowns = {}

Players.PlayerRemoving:Connect(function(p)
	rescueCooldowns[p] = nil
end)

RunService.Heartbeat:Connect(function()
	-- Leemos el límite de muerte real de Roblox y le sumamos 50 studs de margen 
	-- (O usamos un límite fijo de -100 si el mapa es muy profundo).
	local deathZoneY = math.max(workspace.FallenPartsDestroyHeight + 50, -100)

	for _, p in ipairs(Players:GetPlayers()) do
		local char = p.Character
		if char and char.PrimaryPart then
			local hum = char:FindFirstChild("Humanoid")
			
			-- Si está vivo y cruza la zona de muerte o margen límite
			if hum and hum.Health > 0 and char.PrimaryPart.Position.Y < deathZoneY then
				-- [FIX FINAL ESCAPE] Anclado = transición de zona en curso: NO tocar
				if char.PrimaryPart.Anchored then
					continue
				end

				-- [FIX FINAL ESCAPE] Máximo un rescate cada 1.5s (anti bucle de TP)
				if rescueCooldowns[p] and rescueCooldowns[p] > os.clock() then
					continue
				end
				rescueCooldowns[p] = os.clock() + 1.5

				-- Frenado en seco absoluto (Elimina toda inercia de la caída)
				char.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
				char.PrimaryPart.AssemblyAngularVelocity = Vector3.zero
				
				if char:HasTag("in-game") then
					local isExe = char:HasTag("exe")
					-- [FIX FINAL ESCAPE] Si el TP al mapa falla, a la caja negra
					-- (antes: seguía cayendo y el Heartbeat lo spameaba sin fin).
					if not player.teleportRandomLocation(p, isExe) then
						player.teleportToBlackBox(p)
					end
				else
					-- Si cae desde el lobby o la caja de selección
					player.teleportToBlackBox(p)
				end
			end
		end
	end
end)

return player