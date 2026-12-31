local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local remotes = ReplicatedStorage:WaitForChild("remotes")
local morphsRemote = remotes:WaitForChild("morphs")
local signalsFolder = ServerScriptService:WaitForChild("global"):WaitForChild("signals")
local roundEnded = signalsFolder:WaitForChild("roundEnded")

local activeStabilizers = {}

local R15_PARTS_TO_HIDE = {
	"HumanoidRootPart",
	"collision",
	"CollisionPart",
	"hitbox",
	"main",
	"UpperTorso",
	"LowerTorso",
	"Head",
	"LeftUpperArm", "LeftLowerArm", "LeftHand",
	"RightUpperArm", "RightLowerArm", "RightHand",
	"LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
	"RightUpperLeg", "RightLowerLeg", "RightFoot"
}

local SCALE_VALUES = {
	"BodyHeightScale", "BodyWidthScale", "BodyDepthScale",
	"HeadScale", "BodyTypeScale", "ProportionScale"
}

local function stopStabilizerLoop(character: Model)
	if activeStabilizers[character] then
		if activeStabilizers[character].Connected then
			activeStabilizers[character]:Disconnect()
		end
		activeStabilizers[character] = nil
	end
end

local function stabilizeRigPhysics(character: Model, player: Player?)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")

	if not humanoid or not rootPart then return end

	-- [DANTE BYPASS ANTI-R15] ============================================
	-- El cuerpo de Dante es un rig R15 COMPLETO que vive dentro del
	-- personaje (hijo "DanteRig", tag "dante", atributo DanteRigAttached).
	-- Este parche existe para destruir el AVATAR R15 del jugador
	-- (anti-caja), NO al personaje: se excluye TODO el subarbol del rig
	-- y se conserva el HipHeight que calculo morphs (pies de Dante al piso;
	-- el else por defecto pondria 1.75 y lo flotaria/hundiria).
	local danteRig = character:FindFirstChild("DanteRig")
	-- [THE KIT · S74] mismo bypass para el rig de The Kit (hijo "TheKitRig", tag
	-- "thekit", atributo TheKitRigAttached). Su rig NO es R15 pero sus partes se
	-- llaman LeftHand / RightHand / LeftFoot / RightFoot / Head: sin esta
	-- exclusion el parche las reduciria a 0.1 y las meteria en RigBuffer.
	local theKitRig = character:FindFirstChild("TheKitRig")
	local proxyRig = danteRig or theKitRig
	local isDanteChar = proxyRig ~= nil
		or character:HasTag("dante")
		or character:HasTag("thekit")
		or character:GetAttribute("DanteRigAttached") == true
		or character:GetAttribute("TheKitRigAttached") == true

	humanoid.AutomaticScalingEnabled = false
	humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
	humanoid:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false) -- Solo scripts deben activar esto

	for _, scaleName in ipairs(SCALE_VALUES) do
		local scaleObj = humanoid:FindFirstChild(scaleName)
		if scaleObj then scaleObj:Destroy() end
	end

	if isDanteChar then
		-- [DANTE] conservar el HipHeight calculado por morphs (baseline
		-- en el atributo DanteBaselineHip). No tocar JAMAS.
	elseif character:HasTag("kolossos") then
		humanoid.HipHeight = 3.0
	elseif character:HasTag("eggman") then
		humanoid.HipHeight = 2.7
	elseif character:HasTag("knuckles") then
		humanoid.HipHeight = 2.4
	elseif character:HasTag("vanilla") or character:HasTag("fiona") then
		humanoid.HipHeight = 2.5
	elseif character:HasTag("amy") or character:HasTag("amyrosefrontier") or character:HasTag("amylegacy") or character:HasTag("maria") then
		humanoid.HipHeight = 1.75 -- [CORRECCIÓN] Para que Amy toque el piso correctamente
	elseif character:HasTag("amyspectr") then
		humanoid.HipHeight = 2.10 -- Altura personalizada para amyspectr
	elseif character:HasTag("sallyspect") then
		humanoid.HipHeight = 2.10 -- Altura personalizada para sallyspect
	elseif character:HasTag("sonic") or character:HasTag("shadow") or character:HasTag("metalsonic") or character:HasTag("sonicexe") or character:HasTag("lilac") then
		humanoid.HipHeight = 1.90 -- [CORRECCIÓN] Altura correcta para los erizos
	else
		humanoid.HipHeight = 1.75
	end

	local trash = character:FindFirstChild("RigBuffer")
	if not trash then
		trash = Instance.new("Folder")
		trash.Name = "RigBuffer"
		trash.Parent = character
	end

	for _, partName in ipairs(R15_PARTS_TO_HIDE) do
		local part = character:FindFirstChild(partName, true)
		if part and part:IsA("BasePart") then
			-- [DANTE] parte del rig protegido: no se toca NUNCA
			if proxyRig and part:IsDescendantOf(proxyRig) then
				continue
			end
			if part.Name == "HumanoidRootPart" then
				part.CanCollide = true
				part.Massless = false
				part.CanTouch = true -- Necesario para detectar triggers
			elseif part.Name ~= "collision" and part.Name ~= "CollisionPart" then
				part.CanCollide = false
				part.CanTouch = false
				part.CanQuery = false
				part.Massless = true
			end

			if partName ~= "HumanoidRootPart" and
				partName ~= "UpperTorso" and
				partName ~= "Head" and
				partName ~= "collision" and
				partName ~= "CollisionPart" and
				partName ~= "hitbox" then
				part.Parent = trash
			end

			if partName ~= "HumanoidRootPart" and part.Name ~= "collision" and part.Name ~= "CollisionPart" then
				part.Size = Vector3.new(0.1, 0.1, 0.1)
			end
		end
	end

	humanoid:ChangeState(Enum.HumanoidStateType.RunningNoPhysics)
	task.wait(0.1)
	humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)

	local animate = character:FindFirstChild("Animate")
	if animate then
		animate.Enabled = false
	end

	stopStabilizerLoop(character)

	local connection
	-- [FIX RENDIMIENTO] El estabilizador solo re-refuerza transparencia: 5Hz basta
	-- (antes: ~40 busquedas recursivas FindFirstChild por frame por rig convertido).
	local stabilizeAccumulator = 0
	connection = RunService.Heartbeat:Connect(function(deltaTime)
		stabilizeAccumulator += deltaTime
		if stabilizeAccumulator < 0.2 then return end
		stabilizeAccumulator = 0

		if not character or not character.Parent or not character:FindFirstChild("Humanoid") then
			stopStabilizerLoop(character)
			return
		end

		for _, partName in ipairs(R15_PARTS_TO_HIDE) do
			local part = character:FindFirstChild(partName, true) or (trash and trash:FindFirstChild(partName, true))
			if part and part:IsA("BasePart") then
				-- [DANTE] el cuerpo visible de Dante nunca se vuelve invisible
				if proxyRig and part:IsDescendantOf(proxyRig) then
					continue
				end
				if part.Transparency ~= 1 then
					part.Transparency = 1
				end
				if part.CastShadow == true then
					part.CastShadow = false
				end

				for _, child in ipairs(part:GetChildren()) do
					if child:IsA("Decal") or child:IsA("Texture") then
						if child.Transparency ~= 1 then child.Transparency = 1 end
					end
				end
			end
		end
	end)

	activeStabilizers[character] = connection

	humanoid.Died:Connect(function()
		stopStabilizerLoop(character)
	end)

	if isDanteChar then
		print("[RigStabilizer]: Fix aplicado a " .. character.Name .. " (Movimiento libre restaurado) + BYPASS ANTI-R15 ACTIVO: rig " .. (proxyRig and proxyRig.Name or "PursuitCore") .. " protegido, HipHeight conservado).")
	else
		print("[RigStabilizer]: Fix aplicado a " .. character.Name .. " (Movimiento libre restaurado).")
	end
end

morphsRemote.OnServerEvent:Connect(function(player: Player)
	task.wait(0.3)
	local char = player.Character
	if char then
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.RigType == Enum.HumanoidRigType.R15 then
			stabilizeRigPhysics(char, player)
		end
	end
end)

roundEnded.Event:Connect(function()
	for char, _ in pairs(activeStabilizers) do
		stopStabilizerLoop(char)
	end
end)

print("[RigStabilizer]: Sistema R15 (Fix Movimiento + Anti-Caja) cargado.")