-- ============================================================================
-- [THE KIT · S74] TheKitPassives — pasivas + guardian del rig (CLIENTE) ======
-- ============================================================================
-- LocalScript en StarterGui > client (misma carpeta que TheKitAnimator). Hace
-- en el cliente cuatro cosas que el servidor NO puede hacer:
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
--  3. FRAGILE — GUI DE MUERTE (port del mismo script): al llegar a 0 de vida
--     clona el ScreenGui KitDeath del rig al PlayerGui ("GAME OVER - You
--     cannot retry"), reproduce su sonido a los 0.25 s y desvanece los textos
--     a los 5 s (4 s de fundido). El rig no puede ser derribado (revives.luau).
--  4. CUERPO SIN COLISION: el morph mete el cuerpo en el grupo fantasma
--     (a prueba del motor). Si el grupo no se pudo registrar, el atributo
--     TheKitBodyGhost no llega y este script hace el barrido de respaldo por
--     frame (CanCollide = false en las partes del rig, menos la hitbox).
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
local BUILD = "S74"
local PREFIX = "[THEKIT-PASSIVES]"
local RIG_CHILD = "TheKitRig"
local TAG = "thekit"
local RIG_WAIT_SECONDS = 45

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
	local function sweep()
		if not rig.Parent then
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
		if not rig.Parent then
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
				hrp.AssemblyLinearVelocity = Vector3.new(velocity.X, humanoid.JumpPower, velocity.Z)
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
					print(PREFIX .. " rig de The Kit encontrado y protegido (Humanoid del rig neutralizado en el cliente, doble salto y GUI de muerte activos) · " .. BUILD)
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
