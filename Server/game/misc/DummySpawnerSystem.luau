-- [[ SERVER MODULE - UBICACIÓN: ServerScriptService/game/DummySpawnerSystem.luau ]]
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local PathfindingService = game:GetService("PathfindingService")
local Debris = game:GetService("Debris")

local remotes = ReplicatedStorage:WaitForChild("remotes")
local gameFolder = game:GetService("ServerScriptService"):FindFirstChild("game")
local stunning = require(gameFolder:FindFirstChild("stunning"))
local soundEffects = require(gameFolder:FindFirstChild("soundEffects"))
local guiModule = require(gameFolder:FindFirstChild("gui"))
local dataStorage = require(gameFolder:FindFirstChild("dataStorage"))

-- Diccionario de Animaciones propio para no depender del Client/LocalPlayer
local DUMMY_ANIMS = {
	sonicexe = { idle = 85980732166306, walk = 126134340631632, run = 81711487756050, jump = 97746915978877, fall = 122287469023726, attack = 90539283267631 },
	kolossos = { idle = 71771493090359, walk = 99289213385465, run = 126133735882024, jump = 77072708526177, fall = 104358955716236, attack = 90539283267631 },
	tailsdoll= { idle = 80822543527802, walk = 138688021494399, run = 70557785245018, jump = 86753306166236, fall = 84456014155585, attack = 90539283267631 },
	amy      = { idle = 130476282411836, walk = 89262667362785, run = 85448396764693, jump = 73683682758139, fall = 114909988641593, attack = 127944515252372 },
	shadow   = { idle = 92875311342475, walk = 100895375989016, run = 124934608695783, jump = 129579871523008, fall = 122992932327563, attack = 106413763763934 },
	sonic    = { idle = 92850634613286, walk = 115991171749368, run = 136766999330568, jump = 97746915978877, fall = 79522709113905, attack = 79108798189399 },
	rouge    = { idle = 139051309245837, walk = 105730545931155, run = 99282279415250, jump = 94071938191004, fall = 116028242208501, attack = 74724798968535 },
	sally    = { idle = 79095019630776,  walk = 115533275588410, run = 129980416317508, jump = 130868787962520, fall = 115721045410859, attack = 111029729162534 },
	default  = { idle = 92850634613286, walk = 115991171749368, run = 136766999330568, jump = 97746915978877, fall = 79522709113905, attack = 90539283267631 }
}

local spawnerRemote = remotes:FindFirstChild("DummySpawnerRemote")
if not spawnerRemote then
	spawnerRemote = Instance.new("RemoteEvent")
	spawnerRemote.Name = "DummySpawnerRemote"
	spawnerRemote.Parent = remotes
end

local function isAdmin(player: Player)
	if RunService:IsStudio() then return true end
	local level = player:GetAttribute("RankLevel") or 0
	return level >= 6 
end

local function getCharactersFolder()
	return ServerStorage:FindFirstChild("characters") or workspace:FindFirstChild("characters")
end

local function getNearestSurvivor(dummy)
	local hrp = dummy:FindFirstChild("HumanoidRootPart")
	if not hrp then return nil end
	local nearest = nil
	local minDist = 99999
	for _, survivor in ipairs(CollectionService:GetTagged("alive")) do
		if survivor ~= dummy and not survivor:HasTag("exe") and not survivor:HasTag("dead") then
			local sHrp = survivor:FindFirstChild("HumanoidRootPart")
			if sHrp then
				local dist = (sHrp.Position - hrp.Position).Magnitude
				if dist < minDist then
					minDist = dist
					nearest = survivor
				end
			end
		end
	end
	return nearest
end

-- ===================================================
-- INTELIGENCIA CAZADORA AVANZADA (Pathfinding AI)
-- ===================================================
local function startChaserAI(dummy, charName)
	local hum = dummy:FindFirstChildOfClass("Humanoid")
	local hrp = dummy:FindFirstChild("HumanoidRootPart")
	local animator = hum and (hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum))
	if not hum or not hrp or not animator then return end

	local animData = DUMMY_ANIMS[charName] or DUMMY_ANIMS.default
	local runTrack = animator:LoadAnimation(dataStorage.createAnimation(animData.run, animator))
	local idleTrack = animator:LoadAnimation(dataStorage.createAnimation(animData.idle, animator))
	local jumpTrack = animator:LoadAnimation(dataStorage.createAnimation(animData.jump, animator))
	local fallTrack = animator:LoadAnimation(dataStorage.createAnimation(animData.fall, animator))
	local attackTrack = animator:LoadAnimation(dataStorage.createAnimation(animData.attack, animator))

	runTrack.Priority = Enum.AnimationPriority.Movement
	idleTrack.Priority = Enum.AnimationPriority.Idle
	jumpTrack.Priority = Enum.AnimationPriority.Action
	fallTrack.Priority = Enum.AnimationPriority.Action

	local pathParams = {
		AgentRadius = 3,
		AgentHeight = 6,
		AgentCanJump = true,
		AgentCanClimb = true,
		WaypointSpacing = 4,
		Costs = { Water = 20, Danger = math.huge }
	}
	local path = PathfindingService:CreatePath(pathParams)
	local waypoints = {}
	local currentWaypointIndex = 1
	local lastPathTime = 0
	local isAttacking = false
	local attackCooldown = 0
	local stuckTimer = 0
	local jumpCooldown = 0

	-- Habilitar detección de resortes (springs) nativos
	hrp.Touched:Connect(function(hit)
		if hum.Health <= 0 then return end
		if hit.Name == "hitbox" and hit.Parent and hit.Parent:FindFirstChild("pad") then
			if dummy:GetAttribute("SpringCooldown") then return end
			dummy:SetAttribute("SpringCooldown", true)
			task.delay(1, function() if dummy then dummy:SetAttribute("SpringCooldown", nil) end end)

			local springVel = Instance.new("LinearVelocity")
			springVel.Name = "springBoost"
			local attachment = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
			springVel.Attachment0 = attachment
			springVel.VelocityConstraintMode = Enum.VelocityConstraintMode.Line
			springVel.LineDirection = Vector3.new(0, 1, 0)
			springVel.LineVelocity = 80
			springVel.MaxForce = 100000
			springVel.Parent = hrp
			Debris:AddItem(springVel, 0.8)

			-- Sonido del trampolín
			local sfx = Instance.new("Sound", hrp)
			sfx.SoundId = "rbxassetid://134566795784027"
			sfx.Volume = 2
			sfx:Play()
			Debris:AddItem(sfx, 2)
		end
	end)

	task.spawn(function()
		while dummy and dummy.Parent and hum.Health > 0 and dummy:GetAttribute("AISetting") == "CAZADOR" do
			local dt = task.wait(0.1)
			if dummy:HasTag("stunned") or dummy:HasTag("dead") then 
				hum:Move(Vector3.zero)
				idleTrack:Play(0.2)
				runTrack:Stop(0.2)
				continue 
			end

			if attackCooldown > 0 then attackCooldown -= dt end
			if jumpCooldown > 0 then jumpCooldown -= dt end

			local pos = hrp.Position
			local nearest = getNearestSurvivor(dummy)

			-- Control de animaciones de físicas de caídas/movimiento
			local state = hum:GetState()
			local velocity = Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z)
			if not isAttacking then
				if state == Enum.HumanoidStateType.Freefall then
					if not fallTrack.IsPlaying then fallTrack:Play(0.1) end
					jumpTrack:Stop(0.1); runTrack:Stop(0.1); idleTrack:Stop(0.1)
				elseif state == Enum.HumanoidStateType.Jumping then
					if not jumpTrack.IsPlaying then jumpTrack:Play(0.1) end
					fallTrack:Stop(0.1); runTrack:Stop(0.1); idleTrack:Stop(0.1)
				else
					jumpTrack:Stop(0.1); fallTrack:Stop(0.1)
					if velocity.Magnitude > 2 then
						if not runTrack.IsPlaying then runTrack:Play(0.1) end
						idleTrack:Stop(0.1)
					else
						if not idleTrack.IsPlaying then idleTrack:Play(0.1) end
						runTrack:Stop(0.1)
					end
				end
			end

			-- Destrabar IA (Si corre contra una pared y se frena)
			if velocity.Magnitude < 2 and hum.MoveDirection.Magnitude > 0 then
				stuckTimer += dt
				if stuckTimer > 0.4 and jumpCooldown <= 0 then
					hum.Jump = true
					jumpCooldown = 1.0
				end
				if stuckTimer > 1.2 then
					-- Forzar retroceso lateral para desatorarse
					hum:MoveTo(pos + (hrp.CFrame.RightVector * (math.random() > 0.5 and 12 or -12)) - (hrp.CFrame.LookVector * 5))
					stuckTimer = 0
					lastPathTime = 0
				end
			else
				stuckTimer = 0
			end

			if nearest then
				local targetHrp = nearest:FindFirstChild("HumanoidRootPart")
				if targetHrp then
					local dist = (targetHrp.Position - pos).Magnitude

					-- 1. ATAQUE CUERPO A CUERPO (Si está a rango de golpe)
					if dist <= 12 and attackCooldown <= 0 and not isAttacking then
						isAttacking = true
						hum:Move(Vector3.zero)
						hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(targetHrp.Position.X, hrp.Position.Y, targetHrp.Position.Z))
						runTrack:Stop(0.1)
						idleTrack:Stop(0.1)
						attackTrack:Play(0.1)

						-- Sincronizar impacto nativo de golpe de EXE
						task.delay(0.25, function()
							if not dummy or not dummy.Parent or hum.Health <= 0 then return end
							local swingSfx = Instance.new("Sound", hrp)
							swingSfx.SoundId = "rbxassetid://9113225979"
							swingSfx.Volume = 2
							swingSfx:Play()
							Debris:AddItem(swingSfx, 1.5)

							-- Embestida de golpe hacia adelante
							local lunge = Instance.new("LinearVelocity", hrp)
							lunge.Attachment0 = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
							lunge.MaxAxesForce = Vector3.new(20000, 0, 20000)
							lunge.VectorVelocity = hrp.CFrame.LookVector * 45
							Debris:AddItem(lunge, 0.2)

							local currentDist = (targetHrp.Position - hrp.Position).Magnitude
							if currentDist <= 14 then
								local targetPlayer = Players:GetPlayerFromCharacter(nearest)
								if targetPlayer and not nearest:HasTag("invincibility") and not nearest:HasTag("iframes") then

									if nearest:HasTag("blocking") then
										nearest:RemoveTag("blocking") -- Detona tu counter!
									else
										local display = displayPlayers:FindFirstChild(targetPlayer.Name)
										if display then
											local hpObj = display:FindFirstChild("health")
											if hpObj then hpObj.Value = math.max(0, hpObj.Value - 15) end
										end
										stunning.ApplyStun(targetPlayer, 1.2, dummy, {
											vector = hrp.CFrame.LookVector * 30 + Vector3.new(0, 10, 0),
											duration = 0.35
										})
										soundEffects.playSound(targetPlayer, "stun")
									end
								end
							end
						end)

						task.delay(0.8, function()
							isAttacking = false
							attackCooldown = 1.5 -- Tiempo de espera antes de volver a golpear
						end)
					end

					if isAttacking then continue end

					-- 2. MOVIMIENTO Y NAVEGACIÓN (Pathfinding a tiempo real)
					if tick() - lastPathTime > 0.5 then
						lastPathTime = tick()
						local success = pcall(function()
							path:ComputeAsync(pos, targetHrp.Position)
						end)
						if success and path.Status == Enum.PathStatus.Success then
							waypoints = path:GetWaypoints()
							currentWaypointIndex = 2
						else
							-- Fallback de seguimiento directo si falla el cálculo
							hum:MoveTo(targetHrp.Position)
							waypoints = nil
						end
					end

					if waypoints and currentWaypointIndex <= #waypoints then
						local wp = waypoints[currentWaypointIndex]
						local yDiff = wp.Position.Y - pos.Y

						if wp.Action == Enum.PathWaypointAction.Jump and jumpCooldown <= 0 then
							hum.Jump = true
							jumpCooldown = 1.0
						elseif yDiff > 2.5 and jumpCooldown <= 0 then
							hum.Jump = true
							jumpCooldown = 1.2
						end

						hum:MoveTo(wp.Position)
						if (pos - wp.Position).Magnitude < 4 then
							currentWaypointIndex += 1
						end
					elseif not waypoints then
						hum:MoveTo(targetHrp.Position)
					end
				end
			else
				hum:Move(Vector3.zero)
			end
		end

		-- Limpieza de hilos y animaciones al morir o cambiar estado de IA
		runTrack:Stop(0.2)
		idleTrack:Stop(0.2)
		jumpTrack:Stop(0.2)
		fallTrack:Stop(0.2)
	end)
end

-- ===================================================
-- INTELIGENCIA REACTIVA (Solo ataca de cerca, quieto)
-- ===================================================
local function runDummyReactiveAI(dummy, charName)
	-- Reutiliza tu bucle original runDummyAttackAI + runDummyDamageAI
	dummy:SetAttribute("IsAttacking", true)
	local function runDummyAttackLoop()
		local hum = dummy:FindFirstChildOfClass("Humanoid")
		local animator = hum and (hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum))
		local hrp = dummy:FindFirstChild("HumanoidRootPart")
		if not hum or not animator or not hrp then return end

		local animData = DUMMY_ANIMS[charName] or DUMMY_ANIMS.default
		local attackAnimId = animData.attack
		local animInstance = Instance.new("Animation")
		animInstance.AnimationId = "rbxassetid://" .. tostring(attackAnimId)
		local attackTrack = animator:LoadAnimation(animInstance)
		attackTrack.Priority = Enum.AnimationPriority.Action3

		task.spawn(function()
			while dummy and dummy.Parent and hum.Health > 0 and dummy:GetAttribute("AISetting") == "REACTIVO" do
				task.wait(math.random(25, 40) / 10)
				if not dummy or not dummy.Parent or hum.Health <= 0 or dummy:GetAttribute("AISetting") ~= "REACTIVO" then break end
				if dummy:HasTag("stunned") or dummy:HasTag("dead") then continue end

				attackTrack:Play(0.1)

				local sfx = Instance.new("Sound", hrp)
				sfx.SoundId = "rbxassetid://9113225979"
				sfx.Volume = 1.5
				sfx:Play()
				Debris:AddItem(sfx, 1.5)

				dummy:AddTag("canHit")
				if charName == "tailsdoll" then dummy:AddTag("slashing") end

				task.wait(0.6)

				if dummy and dummy.Parent then
					dummy:RemoveTag("canHit")
					dummy:RemoveTag("slashing")
				end
			end
		end)
	end

	local function runDummyDamageLoop()
		local hrp = dummy:FindFirstChild("HumanoidRootPart")
		local hum = dummy:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum then return end
		local overlapParams = OverlapParams.new()
		overlapParams.FilterType = Enum.RaycastFilterType.Exclude
		overlapParams.FilterDescendantsInstances = {dummy}

		task.spawn(function()
			while dummy and dummy.Parent and hum.Health > 0 and dummy:GetAttribute("AISetting") == "REACTIVO" do
				task.wait(0.05)
				if not dummy:HasTag("canHit") then continue end
				if dummy:HasTag("stunned") or dummy:HasTag("dead") then continue end

				local parts = workspace:GetPartBoundsInRadius(hrp.Position, 8, overlapParams)
				for _, part in ipairs(parts) do
					local playerModel = part.Parent
					if playerModel and playerModel:IsA("Model") and not playerModel:HasTag("exe") and not playerModel:HasTag("decoy") then
						local targetPlayer = Players:GetPlayerFromCharacter(playerModel)
						if targetPlayer and not playerModel:HasTag("invincibility") and not playerModel:HasTag("iframes") then
							if playerModel:HasTag("blocking") then
								playerModel:RemoveTag("blocking")
								dummy:RemoveTag("canHit")
								dummy:RemoveTag("slashing")
								break
							else
								local display = ReplicatedStorage:WaitForChild("displayPlayers"):FindFirstChild(targetPlayer.Name)
								if display then
									local hpObj = display:FindFirstChild("health")
									if hpObj then hpObj.Value = math.max(0, hpObj.Value - 15) end
								end
								stunning.ApplyStun(targetPlayer, 1.2, dummy, {
									vector = (playerModel.PrimaryPart.Position - hrp.Position).Unit * 30 + Vector3.new(0, 10, 0),
									duration = 0.35
								})
								dummy:RemoveTag("canHit")
								dummy:RemoveTag("slashing")
								break
							end
						end
					end
				end
			end
		end)
	end

	runDummyAttackLoop()
	runDummyDamageLoop()
end

-- ==========================================
-- EVENTO DE INVOCACIÓN Y SETUP DEL DUMMY
-- ==========================================
spawnerRemote.OnServerEvent:Connect(function(player, action, data)
	if not isAdmin(player) then return end

	if action == "Spawn" then
		local charsFolder = getCharactersFolder()
		if not charsFolder then return end

		local template = charsFolder:FindFirstChild(data.Character)
		if not template then return end

		local dummyClone = template:Clone()
		dummyClone.Name = "Dummy_" .. string.upper(data.Character) .. "_" .. tostring(math.random(100, 999))
		dummyClone:SetAttribute("IsSurvivor", data.IsSurvivor)
		dummyClone:SetAttribute("IsStatic", data.IsStatic)
		dummyClone:SetAttribute("AISetting", data.AISetting) -- "QUIETO", "REACTIVO", "CAZADOR"

		-- Forzar que la IA cazadora sea física y no estática
		if data.AISetting == "CAZADOR" then
			dummyClone:SetAttribute("IsStatic", false)
			data.IsStatic = false
		end

		-- Agregar Tags esenciales para daños y counters
		dummyClone:AddTag("Dummy")
		dummyClone:AddTag("decoy") -- El tag Decoy permite el registro de los hits del counter
		dummyClone:AddTag(data.Character)

		-- Inyectar Humanoid si no existe
		local hum = dummyClone:FindFirstChildOfClass("Humanoid")
		if not hum then
			hum = Instance.new("Humanoid")
			hum.Name = "Humanoid"
			hum.RigType = Enum.HumanoidRigType.R6
			hum.Parent = dummyClone
		end

		-- Inyectar Animator si no existe
		local animator = hum:FindFirstChildOfClass("Animator")
		if not animator then
			animator = Instance.new("Animator")
			animator.Name = "Animator"
			animator.Parent = hum
		end

		local hrp = dummyClone:FindFirstChild("HumanoidRootPart")
		if hrp then
			dummyClone.PrimaryPart = hrp
		end

		-- ESTABILIZACIÓN FÍSICA Y ALTURA
		if hum then
			hum.MaxHealth = data.IsSurvivor and 100 or 800
			hum.Health = hum.MaxHealth
			hum.WalkSpeed = 41 -- Velocidad de carrera del EXE

			hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
			hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
			hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)

			local charName = data.Character
			if charName == "kolossos" then hum.HipHeight = 3.0
			elseif charName == "eggman" then hum.HipHeight = 2.7
			elseif charName == "knuckles" then hum.HipHeight = 2.4
			elseif charName == "vanilla" or charName == "fiona" then hum.HipHeight = 2.5
			elseif charName == "amy" or charName == "amyrosefrontier" or charName == "amylegacy" or charName == "maria" then hum.HipHeight = 1.75
			elseif charName == "amyspectr" or charName == "sallyspect" then hum.HipHeight = 2.10
			elseif charName == "sonic" or charName == "shadow" or charName == "metalsonic" or charName == "sonicexe" or charName == "lilac" then hum.HipHeight = 1.90
			else hum.HipHeight = 1.75 end
		end

		if hrp then
			hrp.CFrame = CFrame.new(data.Position + Vector3.new(0, hum.HipHeight + 1, 0))
			hrp.Anchored = false 

			if data.IsStatic then
				task.delay(0.5, function()
					if hrp and hrp.Parent then
						hrp.Anchored = true
					end
				end)
			end
		end

		dummyClone:AddTag("ActiveTestDummy")
		dummyClone.Parent = workspace

		-- Iniciar Comportamiento de IA según la opción elegida
		if data.AISetting == "CAZADOR" then
			startChaserAI(dummyClone, data.Character)
		elseif data.AISetting == "REACTIVO" then
			playIdle(dummyClone, data.Character)
			runDummyReactiveAI(dummyClone, data.Character)
		else
			playIdle(dummyClone, data.Character)
		end

		if hrp then
			local p = Instance.new("ParticleEmitter")
			p.Texture = "rbxassetid://243098098"
			p.Color = ColorSequence.new(data.IsSurvivor and Color3.fromRGB(0, 255, 200) or Color3.fromRGB(255, 0, 50))
			p.Size = NumberSequence.new(1, 0)
			p.Rate = 100
			p.Lifetime = NumberRange.new(0.5)
			p.Parent = hrp
			p:Emit(40)
			Debris:AddItem(p, 0.6)
		end

	elseif action == "Clear" then
		for _, dummy in ipairs(CollectionService:GetTagged("ActiveTestDummy")) do
			dummy:Destroy()
		end

		local displayPlayers = ReplicatedStorage:FindFirstChild("displayPlayers")
		if displayPlayers then
			for _, child in ipairs(displayPlayers:GetChildren()) do
				if string.find(child.Name, "Dummy_") then
					child:Destroy()
				end
			end
		end
	end
end)

return {}