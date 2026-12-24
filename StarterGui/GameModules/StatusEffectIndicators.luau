--!strict
-- [PURSUITCORE ADAPTADO — SESION 19] GameModules.StatusEffectIndicators =========
-- ADAPTACION del StatusEffectIndicators original de PursuitCore (work/nucleo/
-- StarterGui/GameModules/StatusEffectIndicators/init.luau) al equivalente TD.
--
-- QUE HACE EL ORIGINAL: AddStatusEffectIndicator(player, name, icon, duration)
--   clona un template "Status" dentro de PlayerGui.GameGUI.StatusEffects con
--   icono + nombre + duracion, y lo borra con Debris al expirar. RemoveStatusEffect
--   lo destruye por nombre.
--   Dante lo usa en Quick Swing: ("Invulnerable", icono, 1.2) y Wingbeat:
--   "Invulnerable" mientras dura el vuelo.
--
-- ADAPTACION TD (equivalente): no existe GameGUI en TD — la GUI propia del
-- juego ya informa estados (barras, heridas, aturdimiento) por sus sistemas.
-- Este modulo se mantiene con la MISMA firma y escribe en la consola del
-- servidor SOLO en Studio (diagnostico visible, cero costo en runtime real):
-- el moveset nunca se entera de la diferencia y jamas tira error.
--   * WaitForChild("PlayerGui") se respeta (nunca hang: pcall + FindFirstChild).
--   * Si el usuario algun dia copia el GameGUI original, el modulo usa el
--     StatusEffects REAL si lo encuentra (si-falta, nunca lo crea).
-- ============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local StatusEffectIndicators = {}

local function statusEffectsFolder(player: any): Instance?
	if not player or not player.Parent then
		return nil
	end
	local playerGui = player:FindFirstChild("PlayerGui")
	if not playerGui then
		return nil
	end
	local gameGui = playerGui:FindFirstChild("GameGUI")
	if not gameGui then
		return nil
	end
	local statusEffects = gameGui:FindFirstChild("StatusEffects")
	if not statusEffects or not statusEffects:IsA("Instance") then
		return nil
	end
	return statusEffects
end

function StatusEffectIndicators.AddStatusEffectIndicator(player: any, effectName: any, icon: any, duration: any): any
	if type(effectName) ~= "string" or effectName == "" then
		return nil
	end
	if not player or typeof(player) ~= "Instance" or not player:IsA("Player") then
		return nil
	end

	local statusEffects = statusEffectsFolder(player)
	if statusEffects then
		-- GameGUI real presente (el usuario copio el original): replicar el
		-- comportamiento del modulo original con lo que haya — sin template
		-- Status no hay GUI que clonar, solo el registro del hijo con el nombre.
		if statusEffects:FindFirstChild(effectName) and (effectName == "Tartshare" or effectName == "Statue" or effectName == "Stun") then
			return nil
		end
		local marker = Instance.new("Folder")
		marker.Name = effectName
		marker:SetAttribute("Icon", type(icon) == "string" and icon or nil)
		marker:SetAttribute("StartDur", duration)
		marker.Parent = statusEffects
		if type(duration) == "number" and duration > 0 then
			game:GetService("Debris"):AddItem(marker, duration)
		end
		return marker
	end

	-- TD puro (sin GameGUI): diagnostico solo en Studio (cero ruido en juego)
	if RunService:IsStudio() then
		local durText = type(duration) == "number" and tostring(duration) or "∞"
		print("[PursuitCore] Estado " .. effectName .. " (" .. durText .. "s) sobre " .. player.Name)
	end
	return nil
end

function StatusEffectIndicators.RemoveStatusEffect(player: any, effectName: any)
	if type(effectName) ~= "string" then
		return
	end
	if not player or typeof(player) ~= "Instance" or not player:IsA("Player") then
		return
	end
	local statusEffects = statusEffectsFolder(player)
	if not statusEffects then
		return
	end
	local existing = statusEffects:FindFirstChild(effectName)
	if existing then
		existing:Destroy()
	end
end

return StatusEffectIndicators
