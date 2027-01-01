--!strict

-- Top
local abilities = {}

-- Services
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- Reference
local isStudio = RunService:IsStudio()
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local remotes = ReplicatedStorage:WaitForChild("remotes")

-- Modules
local replication = require(serverGameFolder:FindFirstChild("replication"))
local cooldowns = require(game.ServerScriptService.modules.cooldowns)

-- Ability Modules
local tailsModule = require(script:FindFirstChild("tails"))
local knucklesModule = require(script:FindFirstChild("knuckles"))
local eggmanModule = require(script:FindFirstChild("eggman"))
local amyModule = require(script:FindFirstChild("amy"))
local creamModule = require(script:FindFirstChild("cream"))
local sallyModule = require(script:FindFirstChild("sally"))
local shadowModule = require(script:FindFirstChild("shadow"))
local rougeModule = require(script:FindFirstChild("rouge"))
local metalSonicModule = require(script:FindFirstChild("metalsonic"))
local silverModule = require(script:FindFirstChild("silver"))
local blazeModule = require(script:FindFirstChild("blaze"))
local sonicModule = require(script:WaitForChild("sonic"))
local othersModule = require(script:FindFirstChild("others"))
local vanillaModule = require(script:WaitForChild("vanilla"))
-- [DANTE PARTE 2 · S54] PursuitCore port (pcall: un fallo en el modulo nuevo no
-- puede tumbar el dispatcher de TODAS las habilidades)
local danteOk, danteModule = pcall(function()
	return require(script:FindFirstChild("dante"))
end)
-- [THE KIT · S74] PursuitCore port (mismo pcall: un fallo en el modulo nuevo
-- no puede tumbar el dispatcher de TODAS las habilidades)
local theKitOk, theKitModule = pcall(function()
	return require(script:FindFirstChild("thekit"))
end)

-- Variables
local abilitiesRemote = remotes:WaitForChild("abilities")
local abilityHandlers = {
	-- Tails
	glide = function(player, _, _)
		tailsModule.glide(player)
	end,
	
	tiredGlide = function(player, _, _)
		tailsModule.tiredGlide(player)
	end,
	
	armCannon = function(player, _, _) 
		tailsModule.useArmCannon(player)
	end,
	
	armCannonAboutToShoot = function(player, _, _) 
		tailsModule.armCannonAboutToShoot(player)
	end,
	
	cannonShoot = function(player, p3, p4) 
		tailsModule.cannonShoot(player, p3, p4) 
	end,
	
	cancelGlide = function(player, p3, _) 
		tailsModule.cancelGlide(player, p3) -- Pasamos p3
	end,
	
	cancelArmCannon = function(player, _, _) 
		tailsModule.cancelArmCannon(player)
	end,

	-- [FIX LASER REPLICA]
	syncTailsBeam = function(player, targetPos, _)
		if targetPos then
			replication.handleReplication(nil, "syncTailsBeam", player.Character, targetPos)
		end
	end,

playSpringSound = function(player, springPad, _)
		if springPad and springPad:IsA("BasePart") then
			-- 1. Efecto Visual (Humo)
			local attachment = springPad:FindFirstChild("attachment")
			if attachment then
				local smoke = attachment:FindFirstChild("smoke")
				if smoke then smoke:Emit(1) end
			end

			-- 2. Sonido (NOMBRE CORREGIDO: springSfx)
			local sound = springPad:FindFirstChild("springSfx")
			
			-- Si por alguna razón no está, lo creamos con el nombre correcto
			if not sound then
				sound = Instance.new("Sound")
				sound.Name = "springSfx"
				sound.Parent = springPad
			end

			-- Forzamos la configuración para asegurar que se oiga y sea el ID correcto
			sound.SoundId = "rbxassetid://134566795784027"
			sound.Volume = 3 
			
			-- Configuración 3D
			sound.RollOffMinDistance = 15
			sound.RollOffMaxDistance = 150
			sound.RollOffMode = Enum.RollOffMode.Linear
			
			-- Reproducir
			if sound.IsPlaying then
				sound:Stop()
			end
			sound:Play()
		end
	end,


	-- Knuckles
	punch = function(player, _, _) 
		knucklesModule.punch(player) 
	end,
	
	cancelPunch = function(player, _, _) 
		knucklesModule.cancelPunch(player) 
	end,



	-- Exes and misc abilities
	attack = function(player, _, _)
		othersModule.attack(player)
	end,
	
	playSwing = function(player, _, _)
		othersModule.playSwing(player)
	end,
	
	decoy = function(player, _, _)
		othersModule.decoy(player)
	end,
	
	playSpindashSound = function(player, p3, _)
		othersModule.playSpindashSound(player, p3)
	end,
	
	spindash = function(player, _, _)
		othersModule.spindash(player)
	end,
	
	teleport = function(player, _, _)
		othersModule.teleport(player)
	end,
	
	invisibility = function(player, _, _)
		othersModule.invisibility(player)
	end,
	
	visible = function(player, _, _)
		othersModule.visible(player)
	end,
	
	removeTeleport = function(player, p3, _)
		othersModule.removeTeleport(player, p3)
	end,
	
	slash = function(player, _, _)
		othersModule.slash(player)
	end,
	
	block = function(player, _, _) 
		othersModule.block(player) 
	end,
	
	cancelblock = function(player, _, _) 
		othersModule.cancelblock(player) 
	end,
	
	grab = function(player, _, _)
		othersModule.grab(player)
	end,
	
	charge = function(player, _, _)
		othersModule.charge(player)
	end,
	
	chargeImpact = function(player, p3, p4)
		othersModule.chargeImpact(player, p3, p4)
	end, 
	
	fly = function(player, _, _)
		othersModule.fly(player)
	end,
	
	trap = function(player, p3, _)
		othersModule.trap(player, p3)
	end,
	
	torture = function(player, _, _)
		othersModule.torture(player)
	end,
	
	chargeChoke = function(player, targetDir, _)
    othersModule.chargeChoke(player, targetDir)
    end,
    cancelChargeChoke = function(player, _, _)
     othersModule.cancelChargeChoke(player)
    end,
	
	indicator = function(player, _, _)
		othersModule.indicate(player)
	end,
	
	slashRecover = function(player, _, _)
		othersModule.slashRecover(player)
	end,
	
	-- [S69 · RISA DE KOLOSSOS RESTAURADA] el kit del cliente pide "laugh" (tecla Q) desde
	-- siempre, pero aquí solo estaba cancelLaugh: la risa nunca sonaba ni se replicaba.
	laugh = function(player, _, _)
		othersModule.laugh(player)
	end,

	cancelLaugh = function(player, _, _)
		othersModule.cancelLaugh(player)
	end,
	
	cancelFly = function(player, _, _)
		othersModule.cancelFly(player)
	end,
	
	cancelAttack = function(player, _, _)
		othersModule.cancelAttack(player)
	end,
	
	cancelSpindash = function(player, _, _)
		othersModule.cancelSpindash(player)
	end,
	
	cancelTeleport = function(player, _, _)
		othersModule.cancelTeleport(player)
	end,
	
	cancelSlash = function(player, _, _)
		othersModule.cancelSlash(player)
	end,
	
	cancelCharge = function(player, _, _)
		othersModule.cancelCharge(player)
	end,


	-- Eggman
	zapper = function(player, _, _) 
		eggmanModule.zapper(player) 
	end,
	
	shootZapper = function(player, p3, p4) 
		eggmanModule.shootZapper(player, p3, p4) 
	end,
	
	jetpack = function(player, _, _)
		eggmanModule.jetpack(player)
	end,

	useJetpack = function(player, p3, _) 
		eggmanModule.useJetpack(player, p3)
	end,
	
	turret = function(player, p3, _) 
		eggmanModule.turret(player, p3)
	end,
	
	repairTurret = function(player, p3, _)
		eggmanModule.repairTurret(player, p3) 
	end,
	
	removeTurret = function(player, p3, _) 
		eggmanModule.removeTurret(player, p3)
	end,
	
	cancelZapper = function(player, _, _) 
		eggmanModule.cancelZapper(player)
	end,



	-- Amy
	amyBoost = function(player, _, _)
		amyModule.amyBoost(player)
	end,
	
	cancelAmyBoost = function(player, _, _)
		amyModule.cancelAmyBoost(player)
	end,

	hammerSpin = function(player, _, _)
		amyModule.hammerSpin(player)
	end,
	
	hammerAttack = function(player, actionType, target)
		amyModule.hammerAttack(player, actionType, target)
	end,
	
	-- [FIX] Añadido manejador vacío para hammerThrow para evitar el error en consola
	hammerThrow = function(player, _, _)
		-- El cliente envía esto al iniciar el apuntado, pero no hay lógica de servidor necesaria aquí.
		-- Esto evita el mensaje "Unknown ability called".
	end,
	
	throwHammer = function(player, p3, _) 
		amyModule.throwHammer(player, p3)
	end,
	
	pickUpHammer = function(player, _, _) 
		amyModule.pickUpHammer(player) 
	end,
	
	roll = function(player, _, _)
		amyModule.Roll(player)
	end,
	
	cancelRoll = function(player, _, _)
		amyModule.cancelRoll(player) 
	end,
	
	cancelHammerSpin = function(player, _, _)
		amyModule.cancelHammerSpin(player)
	end,
	
	cancelHammerAttack = function(player, _, _)
		amyModule.cancelHammerAttack(player) 
	end,
	
	cancelHammerThrow = function(player, _, _) 
		amyModule.cancelHammerThrow(player) 
	end,
	
	

	-- Cream
	speedBoost = function(player, _, _) 
		creamModule.speedBoost(player) 
	end,
	
	overheal = function(player, p3, _)
		creamModule.overheal(player, p3) 
	end,
	
	cancelOverheal = function(player, _, _) 
		creamModule.cancelOverheal(player) 
	end,



	-- Sally
	shield = function(player, p3, _) 
		sallyModule.activateShield(player, p3) 
	end,
	
	shieldShare = function(player, p3, p4) 
		sallyModule.shieldShare(player, p3, p4) 
	end,

	doShieldActionEffect = function(player, _, _)
		sallyModule.doShieldActionEffect(player)
	end,
	
	playShieldSound = function(player, _, _)
		sallyModule.playShieldSound(player)
	end,
	
	slashCounter = function(player, _, _)
		local spellThief = require(script:FindFirstChild("spellThief"))
		spellThief.onAbilityCast(player, "slashCounter")
	end,


	-- Shadow
	homingAttack = function(player, _, _)
		shadowModule.homingAttack(player)
	end,
	
	homingAttackState = function(player, p3, _) 
		shadowModule.homingAttackState(player, p3)
	end,
	
	homingAttackTarget = function(player, p3, _) 
		shadowModule.homingAttackTarget(player, p3)
	end,
	
	boost = function(player, _, _)
		shadowModule.boost(player)
	end,
	
	boostState = function(player, p3, _)
		shadowModule.boostState(player, p3)
	end,
	
	boostPush = function(player, p3, _)
		shadowModule.boostPush(player, p3)
	end,
	
	cancelHomingAttack = function(player, _, _) 
		shadowModule.cancelHomingAttack(player) 
	end,
	
	cancelBoost = function(player, _, _)
		shadowModule.cancelBoost(player)
	end,



	-- Rouge
	remoteTrap = function(player, p3, _) 
		rougeModule.remoteTrap(player, p3) 
	end,
	
	sensors = function(player, p3, _) 
		rougeModule.placeSensor(player, p3)
	end,
	
	slide = function(player, _, _) 
		rougeModule.slide(player)
	end,
	
	stopSlideSound = function(player, _, _) 
		rougeModule.stopSlideSound(player) 
	end,
	
	flashbang = function(player, p3, _)
		rougeModule.flashbang(player, p3) 
	end,
	
	deactivateRemoteTrap = function(player, _, _) 
		rougeModule.deactivateRemoteTrap(player) 
	end,
	
	activateRemoteTrap = function(player, p3, _) 
		rougeModule.activateRemoteTrap(player, p3) 
	end,
	
	cancelSlide = function(player, _, _)
		rougeModule.cancelSlide(player)
	end,



	-- Metal Sonic
	equipGrapple = function(player, _, _) 
		metalSonicModule.equipGrapple(player)
	end,
	
	grapple = function(player, p3, p4)
		metalSonicModule.grapple(player, p3, p4) 
	end,
	
	push = function(player, _, _) 
		metalSonicModule.push(player)
	end,
	
	selfDestruct = function(player, _, _)
		metalSonicModule.selfDestruct(player)
	end,
	
	cancelGrapple = function(player, _, _)
		metalSonicModule.cancelGrapple(player) 
	end,



	-- Silver
	orb = function(player, _, _) 
		silverModule.startOrb(player) 
	end,
	
	throwOrb = function(player, p3, _)
		silverModule.throwOrb(player, p3)
	end,
	
	speedRadius = function(player, _, _)
		silverModule.speedRadius(player) 
	end,
	
	barrier = function(player, _, _) 
		silverModule.barrier(player)
	end,
	
	placeBarrier = function(player, p3, _) 
		silverModule.placeBarrier(player, p3)
	end,
	
	cancelOrb = function(player, _, _) 
		silverModule.cancelOrb(player) 
	end,
	
	cancelBarrier = function(player, _, _) 
		silverModule.cancelBarrier(player) 
	end,



	-- Blaze
	setHeatWaveParticles = function(player, p3, _) 
		blazeModule.setHeatWaveParticles(player, p3) 
	end,
	
	releaseHeatWave = function(player, p3, _)
		blazeModule.releaseHeatWave(player, p3) 
	end,
	
	heatWave = function(player, p3, _) 
		blazeModule.setHeatWaveParticles(player, p3) 
	end,

	heatWaveAboutToRelease = function(player, p3, _)
		blazeModule.releaseHeatWave(player, p3) 
	end,
	
	chargeFireTornado = function(player, _, _) 
		blazeModule.chargeFireTornado(player) 
	end,
	
	cancelHeatWave = function(player, _, _)
		blazeModule.cancelHeatWave(player) 
	end,
	
	cancelFireTornado = function(player, _, _)
		blazeModule.cancelFireTornado(player) 
	end,
	
	fireTornado = function(Player, ...)
		blazeModule.fireTornado(Player)
	end,

-- Minions
	minionAttack = function(player, _, _) 
		othersModule.minionAttack(player) 
	end,
	
	-- Sonic
	sonicDropDashStart = function(player, _, _)
		if sonicModule then sonicModule.dropDashStart(player) end
	end,
	sonicDropDashFade = function(player, _, _)
		if sonicModule then sonicModule.dropDashFade(player) end
	end,
	sonicDropDashEnd = function(player, _, _)
		if sonicModule then sonicModule.dropDashEnd(player) end
	end,
	
	sonicDropDashHit = function(player, target, _)
		if sonicModule then sonicModule.dropDashHit(player, target) end
	end,
	
	sonicPeelOutStart = function(player, _, _)
		if sonicModule then sonicModule.peelOutStart(player) end
	end,
	
	-- [NUEVO] Sonic Peel-Out
	sonicPeelOutPickup = function(player, target, _)
		if sonicModule then sonicModule.peelOutPickup(player, target) end
	end,
	
	sonicPeelOutDrop = function(player, _, _)
		if sonicModule then sonicModule.peelOutDrop(player) end
	end,
	
	-- [NUEVO] Handler para cuando termina la carrera
	sonicPeelOutDashEnded = function(player, _, _)
		if sonicModule then sonicModule.peelOutDashEnded(player) end
	end,
	
	sonicPeelOutEffect = function(player, state, _)
		if sonicModule then sonicModule.peelOutEffect(player, state) end
	end,
	
		vanillaGrab = function(player, _, _)
		if vanillaModule then vanillaModule.startGrab(player) end
	end,
	
	vanillaPunch = function(player, _, _)
		if vanillaModule then vanillaModule.punch(player) end
	end,

	-- Dante (PursuitCore port · S54 · Server/game/abilities/dante.luau)
	-- (las cajas las escanea el cliente como en el original; aqui se valida)
	danteQuickSwing = function(player, swingNumber, _)
		if danteOk and danteModule then danteModule.quickSwing(player, swingNumber) end
	end,
	danteQuickSwingHit = function(player, target, clientDistance)
		if danteOk and danteModule then danteModule.quickSwingHit(player, target, clientDistance) end
	end,
	danteWingbeatStart = function(player, _, _)
		if danteOk and danteModule then danteModule.wingbeatStart(player) end
	end,
	danteWingbeatJump = function(player, confirmed, reason)
		if danteOk and danteModule then danteModule.wingbeatJump(player, confirmed, reason) end
	end,
	danteWingbeatHit = function(player, target, clientDistance)
		if danteOk and danteModule then danteModule.wingbeatHit(player, target, clientDistance) end
	end,
	danteWingbeatLand = function(player, _, _)
		if danteOk and danteModule then danteModule.wingbeatLand(player) end
	end,

	-- The Kit (PursuitCore port · S74 · Server/game/abilities/thekit.luau)
	-- [S76] la bala la simula el CLIENTE: thekitFire solo valida el disparo y thekitHit
	-- valida el impacto (el servidor ya no simula el proyectil como el FastCast del original)
	thekitFire = function(player, direction, _)
		if theKitOk and theKitModule then theKitModule.fire(player, direction) end
	end,
	thekitHit = function(player, target, position)
		if theKitOk and theKitModule then theKitModule.hit(player, target, position) end
	end,
	thekitChargeUp = function(player, _, _)
		if theKitOk and theKitModule then theKitModule.chargeUp(player) end
	end,
	thekitJumpSound = function(player, kind, _)
		if theKitOk and theKitModule then theKitModule.jumpSound(player, kind) end
	end,
	-- [S76 · THE KIT] Beta Save & Load: guardar el punto (E) y cargarlo con ESPACIO al morir
	thekitSave = function(player, _, _)
		if theKitOk and theKitModule then theKitModule.save(player) end
	end,
	thekitLoad = function(player, _, _)
		if theKitOk and theKitModule then theKitModule.load(player) end
	end,
}

-- Internal
function abilities.onServerEvent(...): ()
	local params = { ... }
	local player = params[1]
	local abilityName = params[2]
	local thirdParam = params[3]
	local fourthParam = params[4]

	if isStudio then
		print(player, abilityName, params)
	end 
	
	-- Busca la función abilities.onServerEvent (Aprox línea 305) y reemplaza el bloque de Spell Thief con esto:
	-- [NUEVO] Inyectar Spell Thief (Ladrona de Hechizos)
	local spellThiefModule = script:FindFirstChild("spellThief")
	if spellThiefModule then
		local spellThief = require(spellThiefModule)
		-- Aseguramos de que la función exista antes de llamarla para evitar crasheos (nil value)
		if spellThief and type(spellThief.onAbilityCast) == "function" then
			-- [OPTIMIZACIÓN] Evitar procesos innecesarios si la ladrona no está en partida
			local thiefPresent = false
			for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
				local c = p.Character
				if c and (c:GetAttribute("IsAmyPrime") or c:GetAttribute("DivaDoll") or c:GetAttribute("IsSallyTrue") or c:HasTag("amyrosefrontier")) then
					thiefPresent = true
					break
				end
			end

			if thiefPresent then
				spellThief.onAbilityCast(player, abilityName)
			end
		end
	end
	--
	--
	
	local handler = abilityHandlers[abilityName]
	if handler then
		handler(player, thirdParam, fourthParam)
	else
		warn("[Abilities]: Unknown ability called - ", abilityName)
	end
end

-- External
-- [SEGURIDAD FIX-5] Throttle anti-spam del remote "abilities" (0.03s por
-- jugador, como el de actions): antes se podían disparar miles de abilities
-- por segundo (DoS suave + spam de sonidos y task.spawn).
local ultimoAbilityFire = {}

-- [S71 · FIX COUNTER AMY PRIME] El counter y el rebote aéreo de Amy mandan DOS
-- mensajes casi seguidos cuando el objetivo ya está dentro del radio al
-- activarse: "counterStart" / "bounceStart" (tecla F) y "counterHit" /
-- "bounceHit" en el siguiente Heartbeat (0-17 ms después), más "bounceLand"
-- en el mismo frame que "bounceHit". El throttle de 0.03 s tiraba el segundo
-- mensaje y el golpe nunca se aplicaba ("se activa pero no aturde al EXE");
-- cuando el EXE entraba al radio más tarde sí pasaba. Los mensajes de
-- impacto pasan siempre: amy.hammerAttack ya los valida por ventana de
-- tiempo + distancia, así que repetirlos no hace nada.
-- clave = habilidad, valor = tipos de acción que nunca se descartan
local NEVER_THROTTLED_ABILITIES = {
        hammerAttack = {
                counterHit = true,
                bounceHit = true,
                bounceLand = true,
        },
}

abilitiesRemote.OnServerEvent:Connect(function(player, ...)
        if not player or not player.Parent then return end

        local ahora = tick()
        local abilityName, actionType = ...
        -- [S76 · THE KIT] El aviso de impacto de la Pistola (thekitHit) viaja justo DETRAS de su
        -- disparo (a bocajarro la bala toca al EXE en el mismo frame): el throttle de 0.03 s lo
        -- tiraba y el tiro a quemarropa no hacia nada. Pasa siempre; thekit.hit lo limita aparte.
        -- (con ifs separados: el `or` de Luau no garantiza evaluar su segunda parte solo si hace
        --  falta, y NEVER_THROTTLED_ABILITIES[abilityName] es nil para casi todas las habilidades)
        local impactMessage = false
        if abilityName == "thekitHit" then
                impactMessage = true
        else
                local neverThrottled = NEVER_THROTTLED_ABILITIES[abilityName]
                if neverThrottled ~= nil then
                        impactMessage = neverThrottled[actionType] == true
                end
        end
        if not impactMessage and ultimoAbilityFire[player.UserId] and (ahora - ultimoAbilityFire[player.UserId]) < 0.03 then
                return
        end
        ultimoAbilityFire[player.UserId] = ahora

        abilities.onServerEvent(player, ...)
end)

game:GetService("Players").PlayerRemoving:Connect(function(player)
        ultimoAbilityFire[player.UserId] = nil
end)

return abilities