-- ============================================================================
-- [THE KIT · S74 / S75] TheKitPassives — pasivas + guardian del rig (CLIENTE) ===
-- ============================================================================
-- LocalScript en StarterGui > client (misma carpeta que TheKitAnimator). Hace
-- en el cliente cinco cosas que el servidor NO puede hacer:
--
--  1. HUMANOID DEL RIG NEUTRALIZADO EN EL CLIENTE (S44 de Dante). El rig de
--     The Kit trae su propio Humanoid; el morph lo pone en Physics en el
--     SERVIDOR, pero el ensamblaje (proxy + rig soldados) lo simula el
--     CLIENTE. Si el Humanoid del rig queda en Running en el cliente, su
--     fuerza de mantenerse de pie ancla en Y el ensamblaje entero y MATA EL
--     SALTO del proxy (salto pedido, estado Jumping, velY = 0). Aqui se le
--     desactivan los estados de apoyo/salto y se le fuerza Physics en el lado
--     que manda, con un guardia que lo re-fuerza si sale.
--  2. DOBLE SALTO — pasiva LEGENDARY CAPE (port de KitPassivesClient del rig,
--     fuente original en Workspace/characters/thekit/KitPassivesClient):
--     JumpRequest en el aire sin haberlo usado -> animacion de doble salto
--     (Animation del rig, capa "doubleJump" del TheKitAnimator) + impulso de
--     salto. El original hace Humanoid:ChangeState(Jumping); en el TD el
--     cooldown de salto del juego (default.luau) desactiva ese estado justo
--     despues del primer salto, asi que el impulso se aplica por velocidad
--     (AssemblyLinearVelocity.Y = JumpPower, la tecnica del rescate S44) y el
--     ChangeState se intenta encima por si el estado esta habilitado.
--     Sonidos Jump / DoubleJump del rig (HRP): el original los ponia el
--     SERVIDOR por RemoteEvent; aqui se piden por el remote "abilities"
--     ("thekitJumpSound") para que los oigan todos.
--     [S75] BUFF: el doble salto sube un 20 % MAS ALTO (velocidad de salida x
--     raiz(1.2); la altura va con el cuadrado de la velocidad).
--  3. FRAGILE — GUI DE MUERTE (port del mismo script): al llegar a 0 de vida
--     clona el ScreenGui KitDeath del rig al PlayerGui ("GAME OVER - You
--     cannot retry"), reproduce su sonido a los 0.25 s y desvanece los textos
--     a los 5 s (4 s de fundido). El rig no puede ser derribado (revives.luau).
--  4. CUERPO SIN COLISION: el morph mete el cuerpo en el grupo fantasma
--     (a prueba del motor). Si el grupo no se pudo registrar, el atributo
--     TheKitBodyGhost no llega y este script hace el barrido de respaldo por
--     frame (CanCollide = false en las partes del rig, menos la hitbox).
--  5. SENTIDO (S75, pasiva nueva anti-campeo): un asesino a 60 studs o menos
--     se dibuja con CONTORNO ROJO solo si The Kit no lo tiene a la vista
--     (detras de una pared, o invisible). Es un Highlight de este cliente (como
--     el SoulSight de indicators): solo lo ve el jugador de The Kit. En cuanto
--     el asesino queda a la vista, el contorno desaparece.
--
-- La EXPLOSION AL MORIR (cuerpo en pedazos, S75) la hace el SERVIDOR:
-- Server/game/abilities/thekit.luau (explodeKitRig).
--
-- Todo se engancha al tag "thekit" del personaje local y encuentra el hijo
-- "TheKitRig" sin pegar nada dentro del rig (leccion S47 de Dante).
-- ============================================================================

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local BUILD = "S75"
local PREFIX = "[THEKIT-PASSIVES]"
local RIG_CHILD = "TheKitRig"
local TAG = "thekit"
local RIG_WAIT_SECONDS = 45
-- [S75] Doble salto un 20 % MAS ALTO. La altura crece con el cuadrado de la
-- velocidad de salida, asi que para un +20 % de ALTURA la velocidad se multiplica
-- por raiz(1.20) = 1.095 (multiplicarla por 1.2 daria un +44 % de altura).
local DOUBLE_JUMP_HEIGHT_BONUS = 0.20
local DOUBLE_JUMP_VELOCITY_FACTOR = math.sqrt(1 + DOUBLE_JUMP_HEIGHT_BONUS)
-- [S75] SENTIDO (anti-campeo): The Kit ve el CONTORNO ROJO de un asesino cercano
-- SOLO cuando no lo tiene a la vista: esta detras de una pared o es invisible.
local SENSE_RANGE = 60 -- studs desde The Kit hasta el asesino (edita aqui)
local SENSE_INTERVAL = 0.15 -- segundos entre escaneos
local SENSE_COLOR = Color3.fromRGB(255, 0, 0)
local SENSE_HIGHLIGHT_NAME = "KitSenseHighlight"

-- estados del Humanoid del rig que un titere no necesita (S44 de Dante)
local RIG_PUPPET_DISABLE = {
	Enum.HumanoidStateType.Running,
	Enum.HumanoidStateType.RunningNoPhysics,
	Enum.HumanoidStateType.StrafingNoPhysics,
	Enum.HumanoidStateType.GettingUp,
	Enum.HumanoidStateType.Jumping,
	Enum.HumanoidStateType.Freefall,
	Enum.HumanoidStateType.Landed,
	Enum.HumanoidStateType.Seated,
	Enum.HumanoidStateType.Swimming,
}

-- ---------------------------------------------------------------------------
-- 1. HUMANOID DEL RIG NEUTRALIZADO EN EL CLIENTE
-- ---------------------------------------------------------------------------
local function neutralizeRigHumanoid(rigHumanoid)
	pcall(function()
		for _, rigState in ipairs(RIG_PUPPET_DISABLE) do
			rigHumanoid:SetStateEnabled(rigState, false)
		end
		rigHumanoid:ChangeState(Enum.HumanoidStateType.Physics)
	end)
end

local function watchRigHumanoid(rig, rigHumanoid)
	neutralizeRigHumanoid(rigHumanoid)
	local lastAlert = 0
	rigHumanoid.StateChanged:Connect(function(_, newState)
		if newState ~= Enum.HumanoidStateType.Physics and rigHumanoid.Parent then
			neutralizeRigHumanoid(rigHumanoid)
			if os.clock() - lastAlert > 5 then
				lastAlert = os.clock()
				warn(PREFIX .. " el Humanoid del rig salio de Physics -> " .. tostring(newState) .. " (re-neutralizado en el cliente).")
			end
		end
	end)
end

-- ---------------------------------------------------------------------------
-- 4. CUERPO SIN COLISION (respaldo si no hay grupo fantasma)
-- ---------------------------------------------------------------------------
local function watchRigCollision(character, rig)
	local ghostGroup = character:GetAttribute("TheKitBodyGhost")
	if type(ghostGroup) == "string" and #ghostGroup > 0 then
		return -- grupo fantasma activo: el motor no puede re-activar la colision
	end
	warn(PREFIX .. " el cuerpo no llego en el grupo fantasma: barrido de respaldo por frame (CanCollide = false en el rig).")
	-- la hitbox "collision" nunca entra al barrido (debe seguir sin colision fisica
	-- pero consultable); el resto del rig se mantiene sin colision
	-- [S75] el barrido solo vale mientras el rig ES el cuerpo del personaje: si sale
	-- de el (restos de la explosion al morir, o el juego lo retira) se suelta
	local function sweep()
		if not rig.Parent or rig.Parent ~= character then
			return
		end
		for _, part in ipairs(rig:GetDescendants()) do
			if part:IsA("BasePart") and part.Name ~= "collision" and part.CanCollide then
				part.CanCollide = false
			end
		end
	end
	local connection
	connection = RunService.Stepped:Connect(function()
		if not rig.Parent or rig.Parent ~= character then
			connection:Disconnect()
			return
		end
		sweep()
	end)
end

-- ---------------------------------------------------------------------------
-- 2. DOBLE SALTO (Legendary Cape)
-- ---------------------------------------------------------------------------
local function setupDoubleJump(character, humanoid, hrp, rig)
	local usedDoubleJump = false     -- original: v1
	local canDoubleJump = true       -- original: v3
	local requestDebounce = false    -- original: v4
	local doubleJumpSoundSent = false
	local abilitiesRemote = ReplicatedStorage:FindFirstChild("remotes")
		and ReplicatedStorage.remotes:FindFirstChild("abilities")

	local function requestSound(kind)
		if abilitiesRemote then
			abilitiesRemote:FireServer("thekitJumpSound", kind)
		end
	end

	local function playDoubleJumpAnimation()
		-- original: track:Play(0) sobre la Animation del KitPassivesClient del rig;
		-- aqui es la capa "doubleJump" del TheKitAnimator (misma id, mismo rig)
		rig:SetAttribute("TheKitAnimOverlay", "doubleJump")
	end

	UserInputService.JumpRequest:Connect(function()
		if requestDebounce then
			return
		end
		requestDebounce = true
		task.delay(0.1, function()
			requestDebounce = false
		end)
		if humanoid.FloorMaterial == Enum.Material.Air then
			if not usedDoubleJump and canDoubleJump then
				usedDoubleJump = true
				doubleJumpSoundSent = false
				playDoubleJumpAnimation()
				-- original: Parent.Humanoid:ChangeState(Jumping). En el TD ese estado
				-- puede estar desactivado por el cooldown de salto del juego: el
				-- impulso se garantiza por velocidad (tecnica del rescate S44).
				pcall(function()
					humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
				end)
				local velocity = hrp.AssemblyLinearVelocity
				-- [S75] buff: la misma altura del salto + 20 % (velocidad x raiz(1.2))
				local jumpVelocity = humanoid.JumpPower
				if typeof(jumpVelocity) ~= "number" or jumpVelocity <= 0 then
					jumpVelocity = 60
				end
				hrp.AssemblyLinearVelocity = Vector3.new(velocity.X, jumpVelocity * DOUBLE_JUMP_VELOCITY_FACTOR, velocity.Z)
				-- si el estado Jumping no entro (desactivado), el StateChanged de abajo
				-- no salta: se pide el sonido igual
				task.delay(0.05, function()
					if not doubleJumpSoundSent then
						doubleJumpSoundSent = true
						requestSound("DoubleJump")
					end
				end)
			end
		else
			usedDoubleJump = false
			canDoubleJump = false
			task.delay(0.1, function()
				canDoubleJump = true
			end)
		end
	end)

	humanoid.StateChanged:Connect(function(_, newState)
		if newState == Enum.HumanoidStateType.Landed then
			usedDoubleJump = false
		elseif newState == Enum.HumanoidStateType.Jumping then
			doubleJumpSoundSent = true
			if not usedDoubleJump then
				requestSound("Jump")
			else
				requestSound("DoubleJump")
			end
		end
	end)
end

-- ---------------------------------------------------------------------------
-- 3. FRAGILE — GUI DE MUERTE (KitDeath del rig)
-- ---------------------------------------------------------------------------
local function findKitDeath(rig)
	local passives = rig:FindFirstChild("KitPassivesClient") or rig:FindFirstChild("KitPassivesClient_Original")
	return passives and passives:FindFirstChild("KitDeath")
end

local function showDeathGui(rig)
	local source = findKitDeath(rig)
	if not source then
		return
	end
	-- original: clon al PlayerGui, sonido a los 0.25 s, textos se apagan a los 5 s en 4 s
	local clone = source:Clone()
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	if not playerGui then
		return
	end
	clone.Parent = playerGui
	task.delay(0.25, function()
		local sound = clone:FindFirstChild("Sound")
		if clone.Parent and sound and sound:IsA("Sound") then
			sound:Play()
		end
	end)
	task.delay(5, function()
		local frame = clone:FindFirstChild("Frame")
		if not clone.Parent or not frame then
			return
		end
		for _, name in ipairs({ "T1", "T2", "T3" }) do
			local label = frame:FindFirstChild(name)
			if label and label:IsA("TextLabel") then
				TweenService:Create(label, TweenInfo.new(4), { TextTransparency = 1 }):Play()
			end
		end
	end)
end

local function setupDeathGui(rig)
	if not findKitDeath(rig) then
		warn(PREFIX .. " el rig no trae KitPassivesClient.KitDeath: no se mostrara la pantalla 'GAME OVER' propia de The Kit.")
		return
	end
	local displayPlayers = ReplicatedStorage:FindFirstChild("displayPlayers")
	if not displayPlayers then
		return
	end
	local function watch(displayFolder)
		local health = displayFolder:FindFirstChild("health")
		if not health then
			return
		end
		local shown = false
		health:GetPropertyChangedSignal("Value"):Connect(function()
			if health.Value > 0 then
				shown = false -- nueva ronda / vida nueva: la pantalla puede volver a salir
				return
			end
			if shown then
				return
			end
			local character = LocalPlayer.Character
			if not character or not character:HasTag(TAG) then
				return
			end
			shown = true
			showDeathGui(rig)
		end)
	end
	local displayFolder = displayPlayers:FindFirstChild(LocalPlayer.Name)
	if displayFolder then
		watch(displayFolder)
		return
	end
	local connection
	connection = displayPlayers.ChildAdded:Connect(function(child)
		if child.Name == LocalPlayer.Name then
			connection:Disconnect()
			watch(child)
		end
	end)
end

-- ---------------------------------------------------------------------------
-- 5. SENTIDO (S75, pasiva nueva anti-campeo): contorno rojo del asesino
--    cercano SOLO si esta detras de una pared o es invisible. Es un Highlight
--    creado en ESTE cliente (como el SoulSight de indicators): solo el jugador
--    de The Kit lo ve. Mismo dibujo que el sensor de Rouge (lineado rojo), pero
--    sin etiqueta ni flecha, y desaparece en cuanto el asesino queda a la vista.
-- ---------------------------------------------------------------------------
local function setupSense(character, humanoid, hrp)
	local shown = {} -- [Model del asesino] = Highlight que ESTE modulo puso
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.RespectCanCollide = true -- solo lo que es pared de verdad bloquea el rayo
	rayParams.IgnoreWater = true

	local function isInvisible(target)
		if target:HasTag("invisible") then
			return true
		end
		-- sin el tag: invisible si TODAS sus piezas de cuerpo estan al 90 % o mas transparentes
		-- (la raiz invisible, la hitbox y las partes de agarre no son cuerpo y no cuentan)
		local utility = { humanoidrootpart = true, collision = true, hitbox = true, blockhitbox = true, grabpart = true }
		local checked = 0
		for _, descendant in ipairs(target:GetDescendants()) do
			if descendant:IsA("BasePart") then -- incluye MeshPart
				local name = string.lower(descendant.Name)
				if not utility[name] then
					checked += 1
					if descendant.Transparency < 0.9 then
						return false -- hay una pieza visible
					end
				end
			end
		end
		return checked > 0
	end

	local function isOccluded(target, targetRoot, origin)
		local exclude = { character, target }
		for _, other in ipairs(Players:GetPlayers()) do
			if other.Character then
				table.insert(exclude, other.Character)
			end
		end
		for _, other in ipairs(CollectionService:GetTagged("exe")) do
			if other ~= target then
				table.insert(exclude, other)
			end
		end
		rayParams.FilterDescendantsInstances = exclude
		-- varios puntos del cuerpo: si UNO se ve, el asesino esta a la vista
		local head = target:FindFirstChild("Head") or target:FindFirstChild("head")
		local points = {
			targetRoot.Position,
			targetRoot.Position + Vector3.new(0, 1.5, 0),
			targetRoot.Position - Vector3.new(0, 1, 0),
		}
		if head and head:IsA("BasePart") then
			table.insert(points, head.Position)
		end
		local checked = 0
		for _, point in ipairs(points) do
			local delta = point - origin
			if delta.Magnitude < 0.05 then
				continue -- punto de muestra encima de The Kit: no dice nada
			end
			checked += 1
			local result = workspace:Raycast(origin, delta, rayParams)
			if not result then
				return false -- rayo limpio: se le ve
			end
			if result.Instance and result.Instance:IsDescendantOf(target) then
				return false
			end
		end
		if checked == 0 then
			return false -- sin muestras utiles (esta encima): se le considera a la vista
		end
		return true -- todos los rayos chocan con algo que no es el
	end

	local function showOutline(target)
		local highlight = shown[target]
		if highlight and highlight.Parent then
			return
		end
		highlight = Instance.new("Highlight")
		highlight.Name = SENSE_HIGHLIGHT_NAME
		highlight.FillColor = SENSE_COLOR
		highlight.OutlineColor = SENSE_COLOR
		highlight.FillTransparency = 1
		highlight.OutlineTransparency = 0
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.Parent = target
		shown[target] = highlight
	end

	local function hideOutline(target)
		local highlight = shown[target]
		if highlight then
			if highlight.Parent then
				highlight:Destroy()
			end
			shown[target] = nil
		end
	end

	task.spawn(function()
		local warned = false
		while character.Parent and character == LocalPlayer.Character and not character:HasTag("dead") do
			local head = character:FindFirstChild("Head")
			local origin = (head and head:IsA("BasePart") and head.Position or hrp.Position) + Vector3.new(0, 0.5, 0)
			local sensed = {}
			for _, target in ipairs(CollectionService:GetTagged("exe")) do
				if target ~= character and target:IsA("Model") and target.Parent and not target:HasTag("dead") then
					local targetRoot = target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart
					if targetRoot and targetRoot:IsA("BasePart") and (targetRoot.Position - origin).Magnitude <= SENSE_RANGE then
						sensed[target] = true
						local ok, hidden = pcall(function()
							return isInvisible(target) or isOccluded(target, targetRoot, origin)
						end)
						if ok and hidden then
							showOutline(target)
						else
							hideOutline(target)
							if not ok and not warned then
								warned = true
								warn(PREFIX .. " sentido: fallo al comprobar un asesino: " .. tostring(hidden))
							end
						end
					end
				end
			end
			for target in pairs(shown) do
				if not sensed[target] then
					hideOutline(target)
				end
			end
			task.wait(SENSE_INTERVAL)
		end
		for target in pairs(shown) do
			hideOutline(target)
		end
	end)
end

-- ---------------------------------------------------------------------------
-- Enganche: tag "thekit" sobre el personaje local -> esperar el TheKitRig
-- ---------------------------------------------------------------------------
local function bindCharacter(character)
	if character ~= LocalPlayer.Character then
		return
	end
	local deadline = os.clock() + RIG_WAIT_SECONDS
	local function poll()
		while character.Parent and character == LocalPlayer.Character do
			local rig = character:FindFirstChild(RIG_CHILD)
			if rig and rig:IsA("Model") then
				local rigHumanoid = rig:FindFirstChildOfClass("Humanoid")
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				local hrp = character:FindFirstChild("HumanoidRootPart")
				if rigHumanoid and humanoid and hrp then
					watchRigHumanoid(rig, rigHumanoid)
					watchRigCollision(character, rig)
					setupDoubleJump(character, humanoid, hrp, rig)
					setupDeathGui(rig)
					setupSense(character, humanoid, hrp)
					print(PREFIX .. " rig de The Kit encontrado y protegido (Humanoid del rig neutralizado en el cliente, doble salto +20 % de altura, sentido anti-campeo y GUI de muerte activos) · " .. BUILD)
					return
				end
			end
			if os.clock() > deadline then
				warn(PREFIX .. " el personaje es thekit pero no trae hijo '" .. RIG_CHILD .. "' tras " .. RIG_WAIT_SECONDS .. " s (el morph no adjunto el cuerpo).")
				return
			end
			task.wait(0.1)
		end
	end
	task.spawn(poll)
end

print(PREFIX .. " TheKitPassives " .. BUILD .. " cargado (StarterGui > client > TheKitPassives): esperando el rig de The Kit.")
LocalPlayer.CharacterAdded:Connect(function(character)
	task.defer(function()
		if character:HasTag(TAG) then
			bindCharacter(character)
		end
	end)
end)
CollectionService:GetInstanceAddedSignal(TAG):Connect(function(instance)
	if instance == LocalPlayer.Character then
		bindCharacter(instance)
	end
end)
if LocalPlayer.Character and LocalPlayer.Character:HasTag(TAG) then
	bindCharacter(LocalPlayer.Character)
end
