-- [DIAG TEMPORAL - SESION 39] Diagnostico del salto de Dante
-- Imprime el estado del Humanoid del proxy cada 0.5s y en cada JumpRequest.
-- [v2 S38c] Ahora imprime TAMBIEN los dos valores decisivos del FIRMA C:
--   * JumpEnabled (GetStateEnabled(Jumping)) -> false = el cooldown del TD
--     dejo muerto el estado Jumping (esa es la firma exacta del bug).
--   * stats.canJump (PlayerGui.stats) -> el gate que lee default.luau al
--     re-habilitar; OJO: el canJump del CHARACTER es OTRO atributo y no es
--     el que bloquea (confundia el diagnostico).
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
