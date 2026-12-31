--!nonstrict
-- ============================================================================
-- [S72 · DANTE · GOLPE DE ALAS] Imagenes fantasma (afterimages) del vuelo.
-- Cada cliente dibuja las suyas: no se crean objetos en el servidor ni se
-- replican instancias. El servidor ya marca a Dante con el tag "flying"
-- mientras dura el vuelo (Server/game/abilities/dante.luau · wingbeatJump /
-- finishWingbeat); ese tag llega a todos los clientes y aqui se lee.
--
-- Que hace: mientras un personaje con los tags "dante" + "flying" se mueve,
-- deja una copia translucida de su cuerpo visible (DanteRig) cada
-- GHOST_INTERVAL segundos; cada copia se desvanece en GHOST_LIFETIME y se
-- destruye. Tope de copias vivas por Dante para proteger el rendimiento.
-- ============================================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local GHOST_INTERVAL = 0.09        -- segundos entre imagen e imagen (vuelo ~80 studs/s -> una cada ~7 studs)
local GHOST_LIFETIME = 0.7         -- segundos hasta desaparecer
local GHOST_MAX_PER_DANTE = 12     -- imagenes vivas a la vez por Dante
local MIN_SPEED = 12               -- por debajo de esta velocidad no deja imagen
local START_TRANSPARENCY = 0.45
local GHOST_COLOR = Color3.fromRGB(255, 170, 255) -- magenta claro (el destello del Golpe de Alas es magenta)
local GHOST_MATERIAL = Enum.Material.Neon
local MAX_GHOST_PARTS = 40         -- tope defensivo de piezas por imagen

local activeGhosts = {}    -- { { folder = Folder, startTime = number, parts = {BasePart} } }
local lastGhostAt = {}     -- [Model] = tick de la ultima imagen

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
		if descendant:IsA("BasePart") and descendant.Transparency < 1 and descendant.Name ~= "HumanoidRootPart" then
			local clone
			if descendant:IsA("MeshPart") then
				clone = descendant:Clone()
				clone:ClearAllChildren() -- el TextureID es una propiedad: la textura del cuerpo se conserva
			else
				clone = Instance.new("Part")
				clone.Size = descendant.Size
			end
			-- la cara (Decal/Texture) viaja con la cabeza para que el fantasma no quede sin rostro
			for _, child in ipairs(descendant:GetChildren()) do
				if child:IsA("Decal") or child:IsA("Texture") then
					local face = child:Clone()
					face.Parent = clone
				end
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
	-- 2) desvanecer y destruir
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

print("[DANTE-GHOSTS] Imagenes fantasma del Golpe de Alas (por cliente) cargadas.")
