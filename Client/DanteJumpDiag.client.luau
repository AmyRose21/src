-- [DIAG TEMPORAL - SESION 39] Diagnostico del salto de Dante
-- Imprime el estado del Humanoid del proxy cada 0.5s y en cada JumpRequest.
-- [v2 S38c] Ahora imprime TAMBIEN los dos valores decisivos del FIRMA C:
--   * JumpEnabled (GetStateEnabled(Jumping)) -> false = el cooldown del TD
--     dejo muerto el estado Jumping (esa es la firma exacta del bug).
--   * stats.canJump (PlayerGui.stats) -> el gate que lee default.luau al
--     re-habilitar; OJO: el canJump del CHARACTER es OTRO atributo y no es
--     el que bloquea (confundia el diagnostico).
-- [v3 S38c] Telemetria fisica del rig: donde quedan las suelas respecto al
--   piso (flota/hundido), y si alguna parte del rig quedo con colision ON
--   (eso pega el salto al suelo, sobre todo en pendientes).
-- BORRAR este script cuando el bug este resuelto.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

local function statsCanJump()
	local pg = player:FindFirstChildOfClass("PlayerGui")
	local stats = pg and pg:FindFirstChild("stats")
	if not stats then return "sin stats" end
	return tostring(stats:GetAttribute("canJump"))
end

-- [v3 S38c] telemetria fisica del rig de Dante (el modelo visible soldado
-- al proxy): mide las suelas, el hover sobre el piso y las colisiones.
local function rigTelemetry(char)
	local rig
	for _, m in ipairs(char:GetChildren()) do
		if m:IsA("Model") and m ~= char and m:FindFirstChildOfClass("Humanoid") and m:FindFirstChild("HumanoidRootPart") then
			rig = m
			break
		end
	end
	if not rig then
		print("[JUMPDIAG] rig de Dante no encontrado (modo proxy solo)")
		return
	end
	local rhum = rig:FindFirstChildOfClass("Humanoid")
	local rhrp = rig:FindFirstChild("HumanoidRootPart")
	local soles = 0
	local colliding = {}
	for _, p in ipairs(rig:GetDescendants()) do
		if p:IsA("BasePart") then
			local bottom = (p.Position.Y - p.Size.Y * 0.5) - rhrp.Position.Y
			if bottom < soles then soles = bottom end
			if p.CanCollide then table.insert(colliding, p.Name) end
		end
	end
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { char }
	params.FilterType = Enum.RaycastFilterType.Exclude
	local hit = workspace:Raycast(rhrp.Position, Vector3.new(0, -12, 0), params)
	local hover = "aire"
	if hit then
		hover = string.format("%.2f", (rhrp.Position.Y + soles) - hit.Position.Y)
	end
	local names = ""
	for i = 1, math.min(#colliding, 6) do
		names = names .. colliding[i] .. (i < math.min(#colliding, 6) and "," or "")
	end
	print(string.format("[JUMPDIAG] rig: HipHeightPropio=%.2f | suelas %.2f bajo su HRP | suelas sobre el piso: %s (positivo=flota, negativo=hundido) | partes colisionando: %d%s",
		rhum and rhum.HipHeight or -1,
		-soles,
		hover,
		#colliding,
		#colliding > 0 and (" (" .. names .. ")") or ""))
end

local function diag(char)
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	print(string.format("[JUMPDIAG] char=%s tags=dante:%s | JumpPower=%.1f UseJumpPower=%s JumpHeight=%.2f Jump=%s State=%s Floor=%s PlatformStand=%s Sit=%s WalkSpeed=%.1f HipHeight=%.2f JumpEnabled=%s | attrs: canJump=%s stats.canJump=%s jumpPower=%s isStunned=%s isDowned=%s",
		char.Name,
		tostring(char:HasTag("dante")),
		hum.JumpPower,
		tostring(hum.UseJumpPower),
		hum.JumpHeight,
		tostring(hum.Jump),
		tostring(hum:GetState()),
		tostring(hum.FloorMaterial),
		tostring(hum.PlatformStand),
		tostring(hum.Sit),
		hum.WalkSpeed,
		hum.HipHeight,
		tostring(hum:GetStateEnabled(Enum.HumanoidStateType.Jumping)),
		tostring(char:GetAttribute("canJump")),
		statsCanJump(),
		tostring(char:GetAttribute("jumpPower")),
		tostring(char:GetAttribute("isStunned")),
		tostring(char:GetAttribute("isDowned"))))
	rigTelemetry(char)
end

local running = false
local function startDiag(char)
	running = true
	print("[JUMPDIAG] === Diagnostico iniciado para " .. char.Name .. " ===")
	diag(char)
	task.spawn(function()
		while running and char.Parent do
			task.wait(0.5)
			if not char.Parent then break end
			diag(char)
		end
	end)
	UserInputService.JumpRequest:Connect(function()
		if char.Parent then
			print("[JUMPDIAG] >>> JumpRequest recibido")
			diag(char)
			-- [v4 S38c] sonda de velocidad vertical: el discriminador fisico.
			-- Si velY se aplica y a los 150ms vuelve a ~0 con el cuerpo en el
			-- piso = algo come la velocidad (cuna fisica). Si velY nunca pasa
			-- de 0 = el salto ni se aplica (JumpPower 0 / estado bloqueado).
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if hrp then
				local v0 = hrp.AssemblyLinearVelocity.Y
				task.delay(0.15, function()
					if not char.Parent or not hrp.Parent then return end
					local v1 = hrp.AssemblyLinearVelocity.Y
					print(string.format("[JUMPDIAG] sonda velY: al pedir el salto=%.2f | 150ms despues=%.2f | sube?=%s",
						v0, v1, tostring(v1 > 8)))
				end)
			end
		end
	end)
	-- [v2 S38c] transiciones del estado de salto en vivo: si JumpRequest
	-- llega y JAMAS aparece "StateChanged -> Jumping", el estado esta
	-- deshabilitado (JumpEnabled=false en el print de arriba lo confirma).
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.StateChanged:Connect(function(_, new)
			if new == Enum.HumanoidStateType.Jumping
				or new == Enum.HumanoidStateType.Freefall
				or new == Enum.HumanoidStateType.Landed then
				print("[JUMPDIAG] StateChanged -> " .. tostring(new))
			end
		end)
	end
end

player.CharacterAdded:Connect(function(char)
	task.wait(2)
	if char:HasTag("morphed") or char:HasTag("dante") then
		startDiag(char)
	else
		-- esperar a que el morph ocurra (el tag llega despues)
		local conn
		conn = char:GetPropertyChangedSignal("Tags"):Connect(function()
			if char:HasTag("dante") then
				conn:Disconnect()
				startDiag(char)
			end
		end)
	end
end)

if player.Character then
	local char = player.Character
	if char:HasTag("dante") then
		startDiag(char)
	end
end
