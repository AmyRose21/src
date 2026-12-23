--!strict
-- SuperGhostEffect.client.luau [MULTIJUGADOR OPTIMIZADO]
-- Todos los jugadores ven los fantasmas rosas de los demás.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- CONFIGURACIÓN VISUAL
local GHOST_INTERVAL = 0.12 
local GHOST_LIFETIME = 0.4   
local MIN_SPEED = 18         
local GHOST_COLOR = Color3.fromRGB(255, 190, 220) -- Rosa Pastel
local GHOST_MATERIAL = Enum.Material.Neon
local START_TRANSPARENCY = 0.5

type GhostData = {
	Folder: Folder,
	StartTime: number,
	Parts: {BasePart}
}

local activeGhosts: {GhostData} = {}
local lastGhostTimes: {[Player]: number} = {}

-- Función para crear fantasma de CUALQUIER personaje
local function createGhostFor(char: Model)
	local ghostFolder = Instance.new("Folder")
	ghostFolder.Name = "Ghost_" .. char.Name
	
	local ghostParts: {BasePart} = {}
	
	for _, descendant in ipairs(char:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
			-- Solo clonamos piezas visuales importantes para evitar LAG
			if descendant.Transparency < 1 and descendant.Name ~= "HumanoidRootPart" and descendant.Size.Magnitude > 1 then
				local clone: any
				if descendant:IsA("MeshPart") then
					clone = descendant:Clone()
					clone:ClearAllChildren()
				else
					clone = Instance.new("Part")
					clone.Size = descendant.Size
				end
				
				clone.CFrame = descendant.CFrame
				clone.Anchored = true
				clone.CanCollide = false
				clone.CanTouch = false
				clone.CanQuery = false
				clone.Color = GHOST_COLOR
				clone.Material = GHOST_MATERIAL
				clone.Transparency = START_TRANSPARENCY
				clone.Parent = ghostFolder
				table.insert(ghostParts, clone)
			end
		end
	end
	
	ghostFolder.Parent = workspace.CurrentCamera
	
	table.insert(activeGhosts, {
		Folder = ghostFolder,
		StartTime = tick(),
		Parts = ghostParts
	})
end

-- Bucle de actualización único
RunService.RenderStepped:Connect(function()
	local currentTime = tick()
	
	-- 1. Rastrear a todos los jugadores
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		if char and char.Parent then
			local root = char:FindFirstChild("HumanoidRootPart") :: BasePart
			if root and char:GetAttribute("IsSuperForm") == true then
				local speed = root.AssemblyLinearVelocity.Magnitude
				if speed > MIN_SPEED then
					local lastTime = lastGhostTimes[player] or 0
					if currentTime - lastTime >= GHOST_INTERVAL then
						lastGhostTimes[player] = currentTime
						createGhostFor(char)
					end
				end
			end
		end
	end
	
	-- 2. Desvanecer fantasmas existentes
	for i = #activeGhosts, 1, -1 do
		local data = activeGhosts[i]
		local elapsed = currentTime - data.StartTime
		local alpha = elapsed / GHOST_LIFETIME
		
		if alpha >= 1 then
			data.Folder:Destroy()
			table.remove(activeGhosts, i)
		else
			local newTrans = START_TRANSPARENCY + (alpha * (1 - START_TRANSPARENCY))
			for _, part in ipairs(data.Parts) do
				part.Transparency = newTrans
			end
		end
	end
end)

-- Limpieza al salir
Players.PlayerRemoving:Connect(function(player)
	lastGhostTimes[player] = nil
end)