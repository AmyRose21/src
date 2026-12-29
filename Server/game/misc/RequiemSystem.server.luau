local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")

local gameFolder = ServerScriptService:WaitForChild("game")
local stunning = require(gameFolder:WaitForChild("stunning"))
-- [S60] motor compartido de los stands (contraataque de GER)
local StandPowers = require(gameFolder:WaitForChild("misc"):WaitForChild("StandPowers"))

local globalFolder = ServerScriptService:WaitForChild("global")
local signalsFolder = globalFolder:WaitForChild("signals")
local roundEnded = signalsFolder:WaitForChild("roundEnded")
local roundStarted = signalsFolder:WaitForChild("roundStarted")

local remotes = ReplicatedStorage:WaitForChild("remotes")
local requiemRemote = remotes:FindFirstChild("RequiemAction")
if not requiemRemote then
	requiemRemote = Instance.new("RemoteEvent")
	requiemRemote.Name = "RequiemAction"
	requiemRemote.Parent = remotes
end

local REVERT_TIME = 4.5
local HISTORY_TICK_RATE = 0.1
local MAX_SNAPSHOTS = math.floor(REVERT_TIME / HISTORY_TICK_RATE)
local AUTO_DEFENSE_RANGE = 25

local exeHistory = {}
local requiemActive = false
local protectedPlayer: Player? = nil
local amyPrimePlayer: Player? = nil

local AGGRESSIVE_TAGS = {
	"canHit", "charging", "spindash", "slashing",
	"flying", "pushing", "grabbing", "canGrab", "canGrabPunch",
	"ChargeChokeActive", "chokeGrabbing" -- [AÑADIDO] Soportar bloqueo contra el agarre aéreo
}

-- [NUEVO] Limpieza absoluta de historiales al iniciar o terminar rondas para evitar tirones a supervivientes
roundEnded.Event:Connect(function()
	exeHistory = {}
end)

roundStarted.Event:Connect(function()
	exeHistory = {}
end)

RunService.Heartbeat:Connect(function()
	local now = tick()
	if not _G.LastRtzTick then _G.LastRtzTick = 0 end
	local recordHistory = (now - _G.LastRtzTick >= HISTORY_TICK_RATE)
	if recordHistory then _G.LastRtzTick = now end

	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		if char and (char:HasTag("exe") or char:HasTag("minion")) then
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if not hrp or char:HasTag("dead") or char:HasTag("stunned") then continue end

			if recordHistory then
				if not exeHistory[player] then exeHistory[player] = {} end
				table.insert(exeHistory[player], 1, hrp.CFrame)
				if #exeHistory[player] > MAX_SNAPSHOTS then
					table.remove(exeHistory[player], #exeHistory[player])
				end
			end

			if requiemActive and amyPrimePlayer then
				local targetToProtect = (protectedPlayer and protectedPlayer.Character) or amyPrimePlayer.Character
				if targetToProtect and targetToProtect:FindFirstChild("HumanoidRootPart") then
					local protHrp = targetToProtect.HumanoidRootPart
					local dist = (hrp.Position - protHrp.Position).Magnitude
					if dist <= AUTO_DEFENSE_RANGE then
						local isAggressive = false
						for _, tag in ipairs(AGGRESSIVE_TAGS) do
							if char:HasTag(tag) then isAggressive = true break end
						end

						-- Detección infalible por físicas
						if hrp and (hrp:FindFirstChild("spindashBoost") or hrp:FindFirstChild("chargeBoost") or hrp:FindFirstChild("slashBoost") or hrp:FindFirstChild("pushBoost") or hrp:FindFirstChild("attackBoost")) then
							isAggressive = true
						end

						if isAggressive then
							ExecuteReturnToZero(player)
						end
					end
				end
			end
		end
	end
end)

function ExecuteReturnToZero(targetExePlayer: Player)
	local char = targetExePlayer.Character
	-- [REGRA DE SEGURIDAD] Si el personaje ya no es EXE o minion, abortar inmediatamente
	if not char or (not char:HasTag("exe") and not char:HasTag("minion")) then return end

	local history = exeHistory[targetExePlayer]
	if not history or #history == 0 then return end

	local hrp = char:FindFirstChild("HumanoidRootPart")
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	if not hrp then return end

	local oldestCFrame = history[#history]
	hrp.Anchored = true -- Anclar instantáneamente

	if humanoid then
		humanoid.Jump = false
		humanoid.Sit = false
	end

	for _, obj in ipairs(char:GetDescendants()) do
		if obj:IsA("LinearVelocity") or obj:IsA("BodyVelocity") or obj:IsA("VectorForce") or obj:IsA("AlignOrientation") or obj:IsA("BodyGyro") or obj:IsA("BodyForce") then
			obj:Destroy()
		end
	end

	if char:HasTag("invisible") then
		require(gameFolder:WaitForChild("others")).visible(targetExePlayer)
		if char:HasTag("canHit") then char:RemoveTag("canHit") end
	end

	for _, tag in ipairs(AGGRESSIVE_TAGS) do
		if char:HasTag(tag) then char:RemoveTag(tag) end
	end

	for _, decoy in ipairs(CollectionService:GetTagged(targetExePlayer.Name .. "'s decoy")) do
		decoy:Destroy()
	end

	for _, trap in ipairs(CollectionService:GetTagged("trap")) do
		trap:Destroy()
	end

	for _, rTrap in ipairs(CollectionService:GetTagged(targetExePlayer.Name .. "'s remote trap")) do
		rTrap:Destroy()
	end

	requiemRemote:FireAllClients("PlayRewind", targetExePlayer)
	char:PivotTo(oldestCFrame)
	-- [AC-V1] Gracia para el guardián de movimiento (rebobinado de Requiem).
	do local g = char; if g then g:AddTag("acTpGrace"); task.delay(2.5, function() if g and g.Parent then g:RemoveTag("acTpGrace") end end) end end
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero

	task.delay(1, function()
		if hrp and hrp.Parent then
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
			hrp.Anchored = false
		end
		if targetExePlayer then
			-- [S60] el contraataque ahora hace dano (el que iba a infligir el
			-- ataque del EXE, minimo 15) y el stun atraviesa el anti-aturdimiento
			-- y los i-frames reales del EXE (clave "Requiem").
			local sourceChar = amyPrimePlayer and amyPrimePlayer.Character or nil
			StandPowers.requiemStun(targetExePlayer, sourceChar, StandPowers.counterDamage(char), 6)
		end
	end)

	exeHistory[targetExePlayer] = nil -- Eliminar por completo el registro para liberar memoria limpia
end

requiemRemote.OnServerEvent:Connect(function(player, action, targetArg)
	local char = player.Character
	if not char or not char:GetAttribute("IsAmyPrime") then return end
	amyPrimePlayer = player

	if action == "TogglePassive" then
		if sparedPlayer and sparedPlayer ~= player then return end
		requiemActive = not requiemActive
		
		-- [AÑADIDO] Aplicar / Remover invencibilidad al objetivo protegido
		local targetToProtect = (protectedPlayer and protectedPlayer.Character) or char
		if targetToProtect then
			if requiemActive then
				targetToProtect:AddTag("invincibility")
				targetToProtect:AddTag("iframes")
			else
				targetToProtect:RemoveTag("invincibility")
				targetToProtect:RemoveTag("iframes")
			end
		end

		requiemRemote:FireClient(player, "UpdateStatus", requiemActive, protectedPlayer)
	elseif action == "ManualRequiem" then
		for exePlayer, _ in pairs(exeHistory) do
			if exePlayer and exePlayer.Character then
				ExecuteReturnToZero(exePlayer)
			end
		end
		-- [S60 · GER completo] con la opcion del panel, el disparo manual
		-- rebobina ademas la partida entera (posiciones, barras, cooldowns,
		-- stuns, proyectiles) los segundos elegidos.
		if StandPowers.getOption("GerFullManual") then
			StandPowers.rewind(StandPowers.getOption("RewindSeconds"))
		end
	elseif action == "SetProtected" then
		if requiemActive then return end
		if targetArg == "Revoke" then
			protectedPlayer = nil
		else
			protectedPlayer = targetArg
		end
		requiemRemote:FireClient(player, "UpdateStatus", requiemActive, protectedPlayer)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	exeHistory[player] = nil
	if protectedPlayer == player then protectedPlayer = nil end
end)