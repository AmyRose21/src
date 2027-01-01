--[[
    📖 DICCIONARIO NIVEL 4: SAVE (E) — HABILIDAD BETA "SAVE & LOAD" · SESION 76 · THE KIT

    Habilidad nueva pedida por la dueña (no viene del dump: en PursuitCore solo
    existe su descripcion). El "archivo" lo crea el SERVIDOR
    (Server/game/abilities/thekit.luau, thekit.save): una marca amarilla en el
    punto donde The Kit estaba cuando pulso E.

    COMO FUNCIONA:
      * pulsar E (vivo, en partida, sin enfriamiento) -> "thekitSave" al servidor:
        guarda el punto. Volver a pulsar MUEVE el save (solo hay uno).
      * si The Kit muere con un save, la pantalla de muerte dice "PRESIONA
        ESPACIO PARA CONTINUAR" (TheKitPassives): vuelve al punto guardado con
        la vida al maximo, el save se consume y la habilidad entra en
        enfriamiento (thekitSaveCooldown, 30 s). Sin save: muerte normal.

    DICCIONARIO -> TD:
      cooldown de la habilidad               -> cooldowns "thekitSaveCooldown" (lo crea el
                                               servidor al CARGAR, 30 s)
      "hay un save listo"                    -> atributo TheKitSaveReady del personaje (el icono
                                               del boton queda "active" mientras dure)
      cancelSave()                           -> exigido por el framework (setAbilityCooldowns):
                                               aqui no hay nada que cancelar
]]

local save = {}

local COOLDOWN_NAME = "thekitSaveCooldown"
local READY_ATTR = "TheKitSaveReady"

save.setSave = function(buttons, shared, shortcuts, cooldownsFolder, abilityRemote, character, stats, humanoid, hrp, collectionService)
	local function setIconActive(active)
		local button = buttons.save and buttons.save[1]
		if button and button.Parent then
			button:SetAttribute("active", active)
		end
	end

	-- el icono se ilumina mientras hay un save listo (lo marca el servidor)
	setIconActive(character:GetAttribute(READY_ATTR) == true)
	character:GetAttributeChangedSignal(READY_ATTR):Connect(function()
		setIconActive(character:GetAttribute(READY_ATTR) == true)
	end)

	save.save = function(inputState)
		if inputState ~= Enum.UserInputState.Begin then
			return
		end
		-- con el enfriamiento en curso no guarda (el servidor lo comprueba igual)
		if shortcuts.checkForCooldowns(cooldownsFolder, COOLDOWN_NAME) then
			return
		end
		shortcuts.secureLocalCooldowns(cooldownsFolder, COOLDOWN_NAME)
		abilityRemote:FireServer("thekitSave")
	end

	-- lo llama el framework del TD (setAbilityCooldowns) al quedar downed / dead /
	-- stunned / grabbed / escaped o si el boton se deshabilita. El save del servidor
	-- no se toca (se usa justo al morir): la luz del icono solo vuelve a mirar al servidor.
	save.cancelSave = function()
		setIconActive(character:GetAttribute(READY_ATTR) == true)
	end
end

return save
