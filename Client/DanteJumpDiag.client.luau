-- [DIAG TEMPORAL - SESION 39] Diagnostico del salto de Dante
-- Imprime el estado del Humanoid del proxy cada 0.5s y en cada JumpRequest.
-- BORRAR este script cuando el bug este resuelto.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

local function diag(char)
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	print(string.format("[JUMPDIAG] char=%s tags=dante:%s | JumpPower=%.1f UseJumpPower=%s JumpHeight=%.2f Jump=%s State=%s Floor=%s PlatformStand=%s Sit=%s WalkSpeed=%.1f HipHeight=%.2f | attrs: canJump=%s jumpPower=%s isStunned=%s isDowned=%s",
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
		tostring(char:GetAttribute("canJump")),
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