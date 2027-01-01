--[[
    📖 DICCIONARIO NIVEL 4: PISTOL (F, mantener) — SESION 74 · THE KIT (S76: punteria y balas)
    Port de StarterGui/CharacterMovesets/Users/The Kit/Pistol/init.luau (dump
    PursuitCore nucleo.rar).

    QUE HACE EL CLIENTE (igual que el original, con las rutas del TD):
      * pulsar F -> empieza a disparar; soltar F -> para (en el original
        Function / FunctionEnd con Stats.Held = true).
      * cada 0.2 s (task.wait(0.2) del original) y mientras NO este cargando:
        animacion "shoot" como CAPA sobre el cuerpo visible (atributo
        TheKitAnimOverlay del rig, lo lee TheKitAnimator) y un disparo.
      * si hay una carga lista, ese disparo sale "grande" (bala grande, velocidad
        150): lo decide el servidor (estado compartido charged, eco
        "thekitChargeState" de chargeUp.luau).

    [S76 · CAMBIOS PEDIDOS POR LA DUENA]
      * PUNTERIA LIBRE: la bala sale hacia DONDE MIRA LA CAMARA (diagonal, de
        frente, hacia abajo...), ya no hacia el frente del cuerpo. Cerca de los
        limites de inclinacion de la camara (mirando casi del todo hacia arriba o
        hacia abajo) la bala NO sale: solo hasta AIM_MAX_PITCH_DEG.
      * SHIFTLOCK REAL SOLO AL DISPARAR: con el bloqueo de la camara de la OM
        activo (cursor en el centro), mientras dispara el cuerpo gira con la
        camara (mira hacia donde apunta). Al soltar F, todo vuelve a como era.
      * BALAS DESDE EL CUERPO DE THE KIT (CLIENTE): en el original la bala nace
        en el servidor (FastCast) desde la raiz del personaje. En el TD eso se veia
        con desfase (al caminar salia por detras del cuerpo). Ahora la bala la
        lanza y dibuja ESTE cliente desde el ARMA del rig que el ve
        (TheKitPellet), detecta el impacto en la hitbox del asesino y se lo avisa
        al servidor ("thekitHit"); el servidor solo valida ("thekitFire" + impacto:
        ritmo, distancia, linea de vision) y aplica el dano / aturdimiento.
        Los demas jugadores ven la bala por "thekitShotVisual" (TheKitPassives).

    DICCIONARIO PursuitCore -> TD:
      Stats.Variables.Firing         -> firing (local de este modulo)
      Stats.Variables.Charging       -> shared.charging (eco del servidor)
      script.FireFunc:FireServer     -> abilitiesRemote:FireServer("thekitFire", direccion)
                                        + FireServer("thekitHit", modelo, posicion) en el impacto
      fastcast (servidor)            -> TheKitPellet (cliente) + thekit.hit (servidor)
      animmodule.LoadAnimation(script.Shoot) -> atributo TheKitAnimOverlay = "shoot" (id en
                                         dataStorage.animations.thekit.shoot)
]]

local pistol = {}

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

-- constantes del dump
local FIRE_INTERVAL = 0.2      -- original: task.wait(0.2) entre disparos
local SPEED_NORMAL = 300       -- original: v4 = 300
local SPEED_CHARGED = 150      -- original: v4 = 150 con la carga
local COOLDOWN_NAME = "thekitPistolCooldown" -- solo existe mientras carga (bloqueo de 1.1 s)
local ACTIVE_ICON_TIME = 0.35  -- tiempo que el icono queda "active" tras un disparo (cosmetico)

-- [S76] constantes de la punteria
local AIM_MAX_PITCH_DEG = 70   -- mas inclinado que esto (camara casi del todo arriba/abajo): no dispara
local HIT_RADIUS = 7.5         -- original: hitboxmodule.createRadius(pos, 5, Terminators); [S77] area de impacto +50 %
local AIM_POINT_DISTANCE = 120 -- studs del punto de la camara al que apunta el arma (pared si la hay antes)
local MUZZLE_AHEAD = 1.5       -- studs que la bala adelanta al arma al nacer (no atraviesa el brazo)
local HITBOX_PARTS = { collision = true, blockHitbox = true }
local PELLET_MODULE = "TheKitPellet" -- ModuleScript en StarterGui > client

local firing = false
local activeIconTask = nil

pistol.setPistol = function(buttons, shared, shortcuts, cooldownsFolder, abilityRemote, character, stats, humanoid, hrp, collectionService)
	-- animacion Shoot como CAPA (prio Action) sobre el cuerpo visible
	local function setOverlay(name)
		local rig = character:FindFirstChild("TheKitRig")
		if rig and rig:IsA("Model") then
			rig:SetAttribute("TheKitAnimOverlay", name)
		end
	end

	local function pulseActiveIcon()
		buttons.pistol[1]:SetAttribute("active", true)
		if activeIconTask then
			task.cancel(activeIconTask)
		end
		activeIconTask = task.delay(ACTIVE_ICON_TIME, function()
			activeIconTask = nil
			if buttons.pistol and buttons.pistol[1] and buttons.pistol[1].Parent then
				buttons.pistol[1]:SetAttribute("active", false)
			end
		end)
	end

	-- boca del arma del rig que ESTE cliente ve (donde nace la bala)
	local function getMuzzle()
		local rig = character:FindFirstChild("TheKitRig")
		local weapon = rig and rig:FindFirstChild("Weapon")
		if weapon and weapon:IsA("BasePart") then
			return weapon.Position
		end
		return hrp.Position + Vector3.new(0, 1, 0) -- respaldo: el cuerpo
	end

	-- modelos que pueden recibir la bala (asesinos y señuelos)
	local function getTargets()
		local targets = {}
		for _, modelName in ipairs({ "exe", "decoy" }) do
			for _, model in ipairs(collectionService:GetTagged(modelName)) do
				if model:IsA("Model") and model ~= character then
					table.insert(targets, model)
				end
			end
		end
		return targets
	end

	-- ¿toco la bala la hitbox de un objetivo? -> modelo y posicion del impacto
	local function findHitAt(position)
		local targets = getTargets()
		if #targets == 0 then
			return nil
		end
		local overlapParams = OverlapParams.new()
		overlapParams.FilterType = Enum.RaycastFilterType.Include
		overlapParams.FilterDescendantsInstances = targets
		local parts = Workspace:GetPartBoundsInRadius(position, HIT_RADIUS, overlapParams)
		for _, part in ipairs(parts) do
			if part:IsA("BasePart") and HITBOX_PARTS[part.Name] then
				local node = part.Parent
				while node and not node:IsA("Model") do
					node = node.Parent
				end
				if node and (node:HasTag("exe") or node:HasTag("decoy")) then
					return node, position
				end
			end
		end
		return nil
	end

	-- [S76] shiftlock real mientras dispara: el cuerpo mira hacia donde apunta la camara
	local aiming = false
	local function setAiming(value)
		if aiming == value then
			return
		end
		aiming = value
		character:SetAttribute("TheKitAiming", value and true or nil)
	end

	local function rotateToCamera()
		if not aiming then
			return
		end
		local look = Workspace.CurrentCamera.CFrame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z)
		if flat.Magnitude < 0.05 then
			return -- camara casi vertical: se conserva el ultimo giro
		end
		flat = flat.Unit
		local position = hrp.Position
		hrp.CFrame = CFrame.lookAt(position, position + flat)
	end
	-- (RenderStepped:Connect, no BindToRenderStep: el modulo se cablea de nuevo en cada personaje y
	-- volver a registrar el mismo nombre daria error. El costo es nulo mientras no se apunta.)
	local aimConnection = RunService.RenderStepped:Connect(rotateToCamera)
	character.Destroying:Connect(function()
		aimConnection:Disconnect()
	end)

	-- impacto de la bala local: se avisa al servidor (thekit.hit valida y aplica el efecto)
	local function reportHit(position)
		local model = findHitAt(position)
		if model then
			abilityRemote:FireServer("thekitHit", model, position)
			return true -- termina la bala
		end
		return false
	end

	-- un disparo: direccion de la camara + bala local + aviso al servidor
	local function shoot(pellet)
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local look = camera.CFrame.LookVector
		-- limite de inclinacion: cerca del tope de la camara la bala no sale
		local pitch = math.deg(math.asin(math.clamp(look.Y, -1, 1)))
		if math.abs(pitch) > AIM_MAX_PITCH_DEG then
			return
		end
		-- con el bloqueo de la OM activo (cursor en el centro) el cuerpo sigue la camara
		setAiming(UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter)

		local charged = shared.charged == true
		setOverlay("shoot")
		pulseActiveIcon()
		abilityRemote:FireServer("thekitFire", look) -- el servidor valida el disparo

		-- la bala nace en el ARMA y converge con el punto de la pantalla al que apunta la camara
		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		local ignore = { character }
		for _, other in ipairs(Players:GetPlayers()) do
			if other.Character then
				table.insert(ignore, other.Character)
			end
		end
		for _, modelName in ipairs({ "decoy", "morphed" }) do
			for _, model in ipairs(collectionService:GetTagged(modelName)) do
				table.insert(ignore, model)
			end
		end
		rayParams.FilterDescendantsInstances = ignore
		rayParams.RespectCanCollide = true
		local aimPoint = camera.CFrame.Position + look * AIM_POINT_DISTANCE
		local wall = Workspace:Raycast(camera.CFrame.Position, look * AIM_POINT_DISTANCE, rayParams)
		if wall then
			aimPoint = wall.Position
		end
		local origin = getMuzzle() + look * MUZZLE_AHEAD
		local delta = aimPoint - origin
		if delta.Magnitude < 1 then
			delta = look
		end
		pellet.spawn(origin, delta.Unit, charged and SPEED_CHARGED or SPEED_NORMAL, charged, reportHit)
	end

	local function stopFiring()
		firing = false
		setAiming(false)
		if activeIconTask then
			task.cancel(activeIconTask)
			activeIconTask = nil
		end
		if buttons.pistol and buttons.pistol[1] and buttons.pistol[1].Parent then
			buttons.pistol[1]:SetAttribute("active", false)
		end
	end

	-- el bucle de disparo del original (coroutine que repite cada 0.2 s)
	local function startFiring()
		if firing then
			return
		end
		local pellet = script.Parent.Parent.Parent.Parent:FindFirstChild(PELLET_MODULE)
		pellet = pellet and require(pellet)
		if not pellet then
			warn("[THEKIT-ABILITIES] Falta el modulo " .. PELLET_MODULE .. " (StarterGui > client): la Pistola no puede dibujar sus balas.")
			return
		end
		firing = true
		task.spawn(function()
			while firing and character.Parent do
				-- original: if Character.Stats.Variables.Charging.Value == false
				if not shared.charging and not shortcuts.checkForCooldowns(cooldownsFolder, COOLDOWN_NAME) then
					shoot(pellet)
				end
				task.wait(FIRE_INTERVAL)
			end
			stopFiring()
		end)
	end

	pistol.pistol = function(inputState)
		if inputState == Enum.UserInputState.Begin then
			startFiring()
		elseif inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel then
			stopFiring()
		end
	end

	-- lo llama el framework del TD (setAbilityCooldowns) al quedar downed /
	-- dead / stunned / grabbed / escaped o si el boton se deshabilita
	pistol.cancelPistol = function()
		stopFiring()
	end

	humanoid.Died:Connect(function()
		stopFiring()
	end)
end

return pistol
