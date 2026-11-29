--!strict
-- SuperForm.server.luau
-- Maneja la transformación visual a Rosa Pastel.
-- ACTUALIZADO: Tags de animación corregidos ("Super", "No music") y sincronización de T-Pose arreglada.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local CollectionService = game:GetService("CollectionService")
local ServerScriptService = game:GetService("ServerScriptService")

-- Módulos
local modules = ServerScriptService:FindFirstChild("modules")
local AmyMusicManager = require(modules:FindFirstChild("AmyMusicManager"))

-- Configuración
local REMOTE_NAME = "ToggleSuperForm"
local AMY_PRIME_USER = "AmyRose_Dm0" -- Usuario autorizado

-- NUEVO COLOR: Rosa Pastel
local AMY_SUPER_FUR_COLOR = Color3.fromRGB(255, 190, 220) 
local AMY_SUPER_EYE_COLOR = Color3.fromRGB(255, 0, 100)     -- Rosa fuerte/Rojo brillante para ojos

-- Recursos (IDs proporcionadas)
local TRANSFORM_ANIM_ID = "rbxassetid://89611855781597"
local SOUND_TRANSFORM_START = "rbxassetid://78482169223608"
local SOUND_NO_MUSIC = "rbxassetid://116656719670647"

-- Listas de partes de Amy para colorear
local AMY_FUR_PART_NAMES = {
	"head", "hair1", "hair2", "hair3", "ear1", "ear2",
	"upperArm", "middleArm", "lowerArm", "upperArm2", "middleArm2", "lowerArm2",
	"upperLeg", "middleLeg", "lowerLeg", "upperLeg2", "middleLeg2", "lowerLeg2",
	"torsoFur", "tail", "back"
}

local AMY_EYE_PART_NAMES = { "iris1", "iris2" }

local remoteEvent = ReplicatedStorage:FindFirstChild(REMOTE_NAME)
if not remoteEvent then
	remoteEvent = Instance.new("RemoteEvent")
	remoteEvent.Name = REMOTE_NAME
	remoteEvent.Parent = ReplicatedStorage
end

local VISIBLE_SEQUENCE = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(1, 1)
})
local INVISIBLE_SEQUENCE = NumberSequence.new(1)

local function processColorChange(part: BasePart, targetColor: Color3, revert: boolean)
	if revert then
		local originalColor = part:GetAttribute("OriginalColor")
		if originalColor then part.Color = originalColor end
		
		local originalMat = part:GetAttribute("OriginalMaterial")
		if originalMat then
			part.Material = Enum.Material[originalMat]
		else
			part.Material = Enum.Material.SmoothPlastic
		end
	else
		if not part:GetAttribute("OriginalColor") then
			part:SetAttribute("OriginalColor", part.Color)
		end
		if not part:GetAttribute("OriginalMaterial") then
			part:SetAttribute("OriginalMaterial", part.Material.Name)
		end
		
		part.Color = targetColor
		part.Material = Enum.Material.Neon
	end
end

-- Función local para aplicar visuales
-- Función local para aplicar visuales (MEJORADA CON EFECTOS DE PARTÍCULAS Y GLOW)
local function applySuperVisuals(character: Model, newState: boolean)
	character:SetAttribute("IsSuperForm", newState)

	local rootPart = character:FindFirstChild("HumanoidRootPart")
	
	-- 1. COLOREAR CUERPO (Lógica Original)
	if CollectionService:HasTag(character, "amy") or CollectionService:HasTag(character, "amyrosefrontier") or string.find(string.lower(character.Name), "amy") then
		for _, descendant in ipairs(character:GetDescendants()) do
			if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
				if table.find(AMY_FUR_PART_NAMES, descendant.Name) then
					processColorChange(descendant, AMY_SUPER_FUR_COLOR, not newState)
				elseif table.find(AMY_EYE_PART_NAMES, descendant.Name) then
					processColorChange(descendant, AMY_SUPER_EYE_COLOR, not newState)
				end
			end
		end
	end

	-- 2. ESPINAS SUPER (Lógica Original)
	local headFolder = character:FindFirstChild("head")
	if headFolder then
		local supSpines = headFolder:FindFirstChild("SUPSpines")
		if supSpines then
			for _, spine in ipairs(supSpines:GetChildren()) do
				if spine:IsA("BasePart") or spine:IsA("MeshPart") then
					spine.Transparency = newState and 0 or 1
					if newState then 
						spine.Material = Enum.Material.Neon 
						spine.Color = AMY_SUPER_FUR_COLOR 
					end
				end
			end
		end
		local normalSpines = headFolder:FindFirstChild("spines")
		if normalSpines then
			for _, spine in ipairs(normalSpines:GetChildren()) do
				if spine:IsA("BasePart") or spine:IsA("MeshPart") then
					spine.Transparency = newState and 1 or 0
				end
			end
		end
	end

	-- 3. EFECTOS ESPECIALES (Highlight + Partículas)
	if newState then
		-- A. Highlight (Brillo exterior e interior)
		local highlight = character:FindFirstChild("SuperGlow") or Instance.new("Highlight")
		highlight.Name = "SuperGlow"
		highlight.FillColor = AMY_SUPER_FUR_COLOR
		highlight.OutlineColor = Color3.new(1, 1, 1) -- Borde Blanco Puro
		highlight.FillTransparency = 0.5 -- Efecto de "Alma" suave
		highlight.OutlineTransparency = 0 -- Borde sólido
		highlight.Parent = character

		-- B. Partículas (Destellos ascendentes)
		if rootPart then
			local emitter = rootPart:FindFirstChild("SuperSparkles") or Instance.new("ParticleEmitter")
			emitter.Name = "SuperSparkles"
			emitter.Texture = "rbxassetid://243666070" -- Textura de brillo suave
			emitter.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), -- Blanco inicio
				ColorSequenceKeypoint.new(0.5, AMY_SUPER_FUR_COLOR), -- Rosa medio
				ColorSequenceKeypoint.new(1, AMY_SUPER_EYE_COLOR) -- Magenta final
			})
			emitter.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.5, 1.5),
				NumberSequenceKeypoint.new(1, 0)
			})
			emitter.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 1)
			})
			emitter.Lifetime = NumberRange.new(1, 1.5)
			emitter.Rate = 25
			emitter.Speed = NumberRange.new(5, 8)
			emitter.SpreadAngle = Vector2.new(360, 0) -- Hacia arriba con dispersión
			emitter.Acceleration = Vector3.new(0, 10, 0) -- Flotar hacia arriba
			emitter.LightEmission = 0.8 -- Brillo
			emitter.Parent = rootPart
			
			-- C. Luz Puntual (Iluminar entorno)
			local light = rootPart:FindFirstChild("SuperLight") or Instance.new("PointLight")
			light.Name = "SuperLight"
			light.Color = AMY_SUPER_FUR_COLOR
			light.Range = 15
			light.Brightness = 2
			light.Parent = rootPart
		end
		
		-- D. Activar partículas existentes del modelo (si tiene)
		local torsoContainer = character:FindFirstChild("torso")
		local torsoPart = torsoContainer and torsoContainer:FindFirstChild("torso")
		if torsoPart then
			local superLight = torsoPart:FindFirstChild("superLight")
			if superLight and superLight:IsA("Light") then
				superLight.Enabled = true
				superLight.Color = AMY_SUPER_FUR_COLOR
			end
			local attachmentNames = { "superAuraAttachment1", "superAuraAttachment2", "superAuraAttachment3" }
			for _, attName in ipairs(attachmentNames) do
				local attachment = torsoPart:FindFirstChild(attName)
				if attachment then
					for _, particle in ipairs(attachment:GetChildren()) do
						if particle:IsA("ParticleEmitter") then
							particle.Color = ColorSequence.new(AMY_SUPER_FUR_COLOR)
							particle.Transparency = VISIBLE_SEQUENCE
							particle.Enabled = true
						end
					end
				end
			end
		end

	else
		-- LIMPIEZA DE EFECTOS
		local highlight = character:FindFirstChild("SuperGlow")
		if highlight then highlight:Destroy() end

		if rootPart then
			local emitter = rootPart:FindFirstChild("SuperSparkles")
			if emitter then emitter:Destroy() end
			
			local light = rootPart:FindFirstChild("SuperLight")
			if light then light:Destroy() end
		end

		-- Desactivar partículas existentes del modelo
		local torsoContainer = character:FindFirstChild("torso")
		local torsoPart = torsoContainer and torsoContainer:FindFirstChild("torso")
		if torsoPart then
			local superLight = torsoPart:FindFirstChild("superLight")
			if superLight and superLight:IsA("Light") then superLight.Enabled = false end
			local attachmentNames = { "superAuraAttachment1", "superAuraAttachment2", "superAuraAttachment3" }
			for _, attName in ipairs(attachmentNames) do
				local attachment = torsoPart:FindFirstChild(attName)
				if attachment then
					for _, particle in ipairs(attachment:GetChildren()) do
						if particle:IsA("ParticleEmitter") then
							particle.Enabled = false
							particle.Transparency = INVISIBLE_SEQUENCE
						end
					end
				end
			end
		end
	end
end

local function toggleVisualsServer(player: Player)
	local character = player.Character
	if not character then return end
	
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not animator then return end
	
	-- Usar HRP para sonidos es más seguro que PrimaryPart si este es nil
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end

	local isSuper = character:GetAttribute("IsSuperForm") == true
	
	if not isSuper then
		-- TRANSICIÓN A SUPER (SECUENCIA COMPLETA)
		
		-- 1. Sonido inicial de transformación
		local startSfx = Instance.new("Sound")
		startSfx.Name = "TransformStart"
		startSfx.SoundId = SOUND_TRANSFORM_START
		startSfx.Volume = 2
		startSfx.RollOffMaxDistance = 200
		startSfx.Parent = rootPart
		startSfx:Play()
		Debris:AddItem(startSfx, 5)

		-- 2. Cargar Animación
		local anim = Instance.new("Animation")
		anim.AnimationId = TRANSFORM_ANIM_ID
		local track = animator:LoadAnimation(anim)
		track.Priority = Enum.AnimationPriority.Action4 -- Prioridad MÁXIMA para bloquear otras
		track:Play()
		
		-- Inmovilizar durante la transformación
		humanoid.WalkSpeed = 0
		humanoid.JumpPower = 0

		-- 3. Manejo de Eventos (Tags Correctos)
		local musicSilenced = false
		local transformed = false

		-- Evento "No music" (Case-Sensitive corregido)
		track:GetMarkerReachedSignal("No music"):Connect(function()
			if not musicSilenced then
				musicSilenced = true
				
				-- Detener música del mapa
				if AmyMusicManager then
					AmyMusicManager.silenceMusic()
				end
				
				-- Play silence/rise SFX (Corregido para que suene seguro)
				local silenceSfx = Instance.new("Sound")
				silenceSfx.Name = "SilenceSfx"
				silenceSfx.SoundId = SOUND_NO_MUSIC
				silenceSfx.Volume = 2.5
				silenceSfx.RollOffMaxDistance = 300
				silenceSfx.Parent = rootPart
				silenceSfx:Play()
				Debris:AddItem(silenceSfx, 6)
			end
		end)

		-- Evento "Super" (Case-Sensitive corregido)
		track:GetMarkerReachedSignal("Super"):Connect(function()
			if not transformed then
				transformed = true
				
				-- Aplicar Visuales INMEDIATAMENTE al recibir el tag
				applySuperVisuals(character, true)

                -- [NUEVO] AÑADIR TAG SUPER
                if not character:HasTag("Super") then
                    character:AddTag("Super")
                end
				
				-- Iniciar Música Real y Stats
				if AmyMusicManager then
					AmyMusicManager.triggerSuperMode(player, character)
				end
				
				-- NOTA: No restauramos WalkSpeed aquí todavía...
			end
		end)
		
		-- Restaurar movimiento al finalizar la animación
		track.Stopped:Connect(function()
			-- Seguridad: Si la animación se cortó antes del evento "Super", forzar transformación
			if not transformed then
				applySuperVisuals(character, true)
                
                -- [NUEVO] ASEGURAR TAG SUPER (FALLBACK)
                if not character:HasTag("Super") then
                    character:AddTag("Super")
                end

				if AmyMusicManager then AmyMusicManager.triggerSuperMode(player, character) end
			end
			
			-- Destruir animación para liberar al personaje
			if anim then anim:Destroy() end
			
			-- El cliente (animator/init.luau) detectará el atributo IsSuperForm y pondrá el Idle correcto.
			-- Solo aseguramos que el servidor libere las físicas.
			if humanoid.WalkSpeed == 0 then
				humanoid.WalkSpeed = 16 
			end
			if humanoid.JumpPower == 0 then
				humanoid.JumpPower = 50
			end
		end)

	else
		-- REVERTIR A NORMAL (INSTANTÁNEO)
		applySuperVisuals(character, false)
		character:SetAttribute("IsSuperForm", nil)

        -- [NUEVO] REMOVER TAG SUPER
        if character:HasTag("Super") then
            character:RemoveTag("Super")
        end
		
		-- Restaurar stats por si acaso
		humanoid.WalkSpeed = 16
		humanoid.JumpPower = 50
	end
end

remoteEvent.OnServerEvent:Connect(function(player)
	local character = player.Character
	local isAllowed = false
	
	if character and character:HasTag("amyspectr") then 
		return 
	end
	
	-- Validar permisos de administrador / creador
	if game:GetService("RunService"):IsStudio() then
		isAllowed = true
	elseif player.Name == AMY_PRIME_USER then
		isAllowed = true
	end

	-- [FIX]: Solo permitir si es el usuario autorizado Y está jugando activamente como Amy Prime
	if not isAllowed or not character or not character:GetAttribute("IsAmyPrime") then
		warn("[SECURITY] Intento de activar Super Form rechazado para: " .. player.Name .. " (Debe ser Amy Prime activa)")
		return
	end
	
	toggleVisualsServer(player)
end)