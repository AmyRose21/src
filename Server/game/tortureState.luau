-- [TD-TORTURA MENTAL] =========================================================
-- Estado compartido del subconsciente del Tails Doll.
-- Cuando un jugador es arrastrado a la dimensión, su vida real se CONGELA
-- (los demás no ven moverse su barra) y el daño se redirige a una VIDA
-- SOMBRA que vive en esta tabla. Al terminar el efecto, la sesión copia la
-- vida sombra de vuelta a la vida real (others.luau lo hace).
-- Los puntos de daño que redirigen aquí: hitReg (M1 + slash + bleedout),
-- stunning (ApplyStun / ApplyDamage) y la trampa del doll (others.trap).
-- ==============================================================================
local TortureState = {}

local shadows: {[any]: any} = {}

function TortureState.registerShadow(player: Player, shadow: table)
	if player and shadow then
		shadows[player] = shadow
	end
end

function TortureState.unregisterShadow(player: Player)
	if player then
		shadows[player] = nil
	end
end

function TortureState.getShadow(player: Player): any
	if not player then
		return nil
	end
	return shadows[player]
end

function TortureState.hasShadow(player: Player): boolean
	return shadows[player] ~= nil
end

-- Aplica daño a la vida sombra respetando las capas estándar del juego:
-- evasión -> escudo -> vida temporal -> vida.
-- Devuelve true si la vida sombra llegó a 0 (el flujo del doll se encarga
-- de reflejar el downed inmediatamente en la realidad).
function TortureState.damageShadow(player: Player, amount: number): boolean
	local shadow = shadows[player]
	if not shadow or type(amount) ~= "number" or amount <= 0 then
		return false
	end

	if (shadow.evasion or 0) > 0 then
		local absorbed = math.min(shadow.evasion, amount)
		shadow.evasion -= absorbed
		amount -= absorbed
	end

	if amount > 0 and (shadow.shield or 0) > 0 then
		local absorbed = math.min(shadow.shield, amount)
		shadow.shield -= absorbed
		amount -= absorbed
	end

	if amount > 0 and (shadow.temporal or 0) > 0 then
		local absorbed = math.min(shadow.temporal, amount)
		shadow.temporal -= absorbed
		amount -= absorbed
	end

	if amount > 0 then
		shadow.health = math.max(0, (shadow.health or 0) - amount)
	end

	if type(shadow.updateBar) == "function" then
		pcall(shadow.updateBar, shadow)
	end

	if (shadow.health or 0) <= 0 and not shadow.downedFired then
		shadow.downedFired = true
		local onDowned = shadow.onDowned
		if type(onDowned) == "function" then
			pcall(onDowned)
		end
		return true
	end

	return (shadow.health or 0) <= 0
end

return TortureState
