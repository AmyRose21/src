--!nonstrict
-- ============================================================================
-- [S72 · DANTE · GOLPE DE ALAS] Imagenes fantasma (afterimages) del vuelo.
-- [S73 · RENDIMIENTO] La duena reporto lag en los demas jugadores con muchos
-- residuos. Cambios: solo se clona el CUERPO (nunca el arma, que trae mas de
-- una docena de mallas), menos imagenes y mas espaciadas, y el desvanecido se
-- actualiza 16 veces por segundo en vez de en cada fotograma.
-- Cada cliente dibuja las suyas: no se crean objetos en el servidor ni se
-- replican instancias. El servidor ya marca a Dante con el tag "flying"
-- mientras dura el vuelo (Server/game/abilities/dante.luau · wingbeatJump /
-- finishWingbeat); ese tag llega a todos los clientes y aqui se lee.
-- ============================================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local GHOST_INTERVAL = 0.14       -- segundos entre imagen e imagen (antes 0.09)
local GHOST_LIFETIME = 0.55       -- segundos hasta desaparecer (antes 0.7)
local GHOST_MAX_PER_DANTE = 5     -- imagenes vivas a la vez por Dante (antes 12)
local MIN_SPEED = 12              -- por debajo de esta velocidad no deja imagen
local START_TRANSPARENCY = 0.5
local GHOST_COLOR = Color3.fromRGB(255, 170, 255) -- magenta claro (el destello del Golpe de Alas es magenta)
local GHOST_MATERIAL = Enum.Material.Neon
local MAX_GHOST_PARTS = 18        -- tope de piezas por imagen (el cuerpo visible son ~16)
local MIN_PART_SIZE = 0.7         -- las piezas mas pequenas que esto (dedos, adornos) no se clonan
local FADE_REFRESH = 0.06         -- el desvanecido se actualiza cada este tiempo (16 veces/s)

local activeGhosts = {}    -- { { folder = Folder, startTime = number, parts = {BasePart}, character = Model } }
local lastGhostAt = {}     -- [Model] = tick de la ultima imagen
local lastFadeUpdate = 0

-- el arma (hachas, guitarra, filo) cuelga de la mano derecha: se queda fuera de las imagenes
local function insideWeapon(part: BasePart, rig: Model): boolean
	local node = part.Parent
	while node and node ~= rig do
		if node.Name == "Weapon" then
			return true
		end
		node = node.Parent
	end
	return false
end

local function spawnGhost(character: Model)
	local rig = character:FindFirstChild("DanteRig")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not rig or not root then
		return
	end
	-- el cuerpo visible es el rig; si por lo que sea no existe, se usa el personaje entero
	local source = rig:IsA("Model") and rig or character
	local folder = Instance.new("Folder")
	folder.Name = "DanteWingbeatGhost"
	local parts = {}
	local count = 0
	for _, descendant in ipairs(source:GetDescendants()) do
		if count >= MAX_GHOST_PARTS then
			break
		end
		if descendant:IsA("BasePart") and descendant.Transparency < 1 and descendant.Name ~= "HumanoidRootPart"
			and descendant.Size.Magnitude >= MIN_PART_SIZE and not insideWeapon(descendant, source) then
			local clone
			if descendant:IsA("MeshPart") then
				clone = descendant:Clone()
				clone:ClearAllChildren() -- el TextureID es una propiedad: la textura del cuerpo se conserva
			else
				clone = Instance.new("Part")
				clone.Size = descendant.Size
			end
			clone.CFrame = descendant.CFrame
			clone.Anchored = true
			clone.CanCollide = false
			clone.CanTouch = false
			clone.CanQuery = false
			clone.CastShadow = false
			clone.Color = GHOST_COLOR
			clone.Material = GHOST_MATERIAL
			clone.Transparency = START_TRANSPARENCY
			clone.Parent = folder
			table.insert(parts, clone)
			count += 1
		end
	end
	if #parts == 0 then
		folder:Destroy()
		return
	end
	folder.Parent = workspace.CurrentCamera
	table.insert(activeGhosts, { folder = folder, startTime = os.clock(), parts = parts, character = character })
end

local function countFor(character: Model)
	local n = 0
	for _, ghost in ipairs(activeGhosts) do
		if ghost.character == character then
			n += 1
		end
	end
	return n
end

RunService.Heartbeat:Connect(function()
	local now = os.clock()
	-- 1) Dante en vuelo: dejar imagenes
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		if character and character.Parent and character:HasTag("dante") and character:HasTag("flying") then
			local root = character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") and root.AssemblyLinearVelocity.Magnitude > MIN_SPEED then
				local last = lastGhostAt[character]
				if (not last or now - last >= GHOST_INTERVAL) and countFor(character) < GHOST_MAX_PER_DANTE then
					lastGhostAt[character] = now
					spawnGhost(character)
				end
			end
		end
	end
	-- 2) desvanecer y destruir (el desvanecido se reparte en el tiempo: pocas escrituras por segundo)
	if now - lastFadeUpdate < FADE_REFRESH and #activeGhosts > 0 then
		return
	end
	lastFadeUpdate = now
	for i = #activeGhosts, 1, -1 do
		local ghost = activeGhosts[i]
		local alpha = (now - ghost.startTime) / GHOST_LIFETIME
		if alpha >= 1 or not ghost.folder.Parent then
			if ghost.folder.Parent then
				ghost.folder:Destroy()
			end
			table.remove(activeGhosts, i)
		else
			local transparency = START_TRANSPARENCY + alpha * (1 - START_TRANSPARENCY)
			for _, part in ipairs(ghost.parts) do
				part.Transparency = transparency
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	if player.Character then
		lastGhostAt[player.Character] = nil
	end
end)

print("[DANTE-GHOSTS] Imagenes fantasma del Golpe de Alas (por cliente, S73 ligero) cargadas.")
