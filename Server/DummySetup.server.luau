--!strict
-- ServerScriptService -> DummySetup.server.luau
-- Configura los NPCs para que el juego los lea como Jugadores Reales

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- Solo ejecutamos esto en modo prueba de Studio
if not RunService:IsStudio() then return end

local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")

-- Creador de Proxy
_G.GetPlayerProxy = function(model: Model)
	if not _G.DummyProxies then _G.DummyProxies = {} end

	if not _G.DummyProxies[model] then
		_G.DummyProxies[model] = {
			Name = model.Name,
			UserId = model.Name,
			Character = model,
			Parent = game,
			PlayerGui = nil,
			IsA = function(self, class) return class == "Player" end,
			GetAttribute = function(self, attr) return model:GetAttribute(attr) end,
			SetAttribute = function(self, attr, val) model:SetAttribute(attr, val) end
		}
	end
	return _G.DummyProxies[model]
end

local function setupDummy(dummy)
	if not dummy:IsA("Model") then return end
	dummy:AddTag("in-game")
	dummy:AddTag("morphed")
	
	if dummy:GetAttribute("IsSurvivor") == true then
		dummy:AddTag("tails") -- Icono de Tails por defecto en la UI
		dummy:AddTag("alive") -- ¡Esto hará que los Exes y el CLON lo persigan!
		
		-- [AÑADIDO]: Engañamos al Peel Out dándole el atributo requerido para levantarlo
		dummy:SetAttribute("IsAmyPrime", true)
	else
		dummy:AddTag("tailsdoll")
		dummy:AddTag("exe")
	end

	-- Creamos su displayPlayer para engañar a la interfaz y el combat log
	local folder = displayPlayers:FindFirstChild(dummy.Name)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = dummy.Name

		local hp = Instance.new("NumberValue")
		hp.Name = "health"
		hp.Value = 100
		hp:SetAttribute("maxHealth", 100)
		hp:SetAttribute("temporalHealth", 0)
		hp.Parent = folder

		local blood = Instance.new("NumberValue")
		blood.Name = "blood"
		blood.Value = 0
		blood.Parent = folder

		-- Red de seguridad vital para que la UI de cliente cargue sin fallar
		local cds = Instance.new("Folder")
		cds.Name = "cooldowns"
		cds.Parent = folder

		folder.Parent = displayPlayers
	end
end



CollectionService:GetInstanceAddedSignal("Dummy"):Connect(setupDummy)
for _, dummy in ipairs(CollectionService:GetTagged("Dummy")) do
	setupDummy(dummy)
end