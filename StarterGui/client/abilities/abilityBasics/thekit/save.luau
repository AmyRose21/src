--[[
    📖 DICCIONARIO NIVEL 4: SAVE (E) — HABILIDAD BETA "SAVE & LOAD" · SESION 76 · THE KIT

    Habilidad nueva pedida por la dueña (no viene del dump: en PursuitCore solo
    existe su descripcion). El "archivo" lo crea el SERVIDOR
    (Server/game/abilities/thekit.luau, thekit.save): una marca amarilla en el
    punto donde The Kit estaba cuando pulso E.

    COMO FUNCIONA ([S77] reglas nuevas de la duena):
      * pulsar E (vivo, en partida, sin enfriamiento) -> "thekitSave" al servidor:
        guarda el punto. Volver a pulsar MUEVE el save (solo hay uno); cuesta 1 s de
        enfriamiento y solo se puede mover cada 5 s. El save dura hasta morir.
      * cuando The Kit esta solo (LMS) solo puede CARGAR 3 veces; agotadas, el servidor
        marca al jugador con TheKitSaveExhausted y el boton muestra la X (bloqueado).
      * si The Kit muere con un save, la pantalla de muerte dice "PRESIONA
        ESPACIO PARA CONTINUAR" (TheKitPassives) durante 10 s: vuelve al punto
        guardado con la vida al maximo (i-frames y +30 % de velocidad 2.5 s, 4 s sin
        poder ser rastreado) y el save se consume SIN enfriamiento. Sin pulsar la
        tecla, o sin save: muerte normal.

    DICCIONARIO -> TD:
      cooldown de la habilidad               -> cooldowns "thekitSaveCooldown" (lo crea el
                                               servidor al GUARDAR, 1 s)
      "hay un save listo"                    -> atributo TheKitSaveReady del personaje (el icono
                                               del boton queda "active" mientras dure)
      cancelSave()                           -> exigido por el framework (setAbilityCooldowns):
                                               aqui no hay nada que cancelar
]]

local save = {}

local COOLDOWN_NAME = "thekitSaveCooldown" -- [S77] 1 s tras cada guardado
local READY_ATTR = "TheKitSaveReady"
local EXHAUSTED_ATTR = "TheKitSaveExhausted" -- [S77] atributo del JUGADOR: LMS agotado -> la X del boton

save.setSave = function(buttons, shared, shortcuts, cooldownsFolder, abilityRemote, character, stats, humanoid, hrp, collectionService)
	local function setIconActive(active)
		local button = buttons.save and buttons.save[1]
		if button and button.Parent then
			button:SetAttribute("active", active)
		end
	end

	-- [S77] LMS agotado (3 cargas): la habilidad queda bloqueada con la X, igual que
	-- "compartir escudo" de Sally cuando esta sola (misma marca del framework: la imagen
	-- "disabled" del boton + atributo enabled = false)
	local localPlayer = game:GetService("Players").LocalPlayer
	local function setBlocked(blocked)
		for _, button in ipairs({ buttons.save[1], buttons.save[2] }) do
			if button and button.Parent then
				local disabled = button:FindFirstChild("disabled")
				if disabled then
					disabled.Visible = blocked
				end
				button:SetAttribute("enabled", not blocked)
			end
		end
	end
	local function refreshBlocked()
		setBlocked(localPlayer:GetAttribute(EXHAUSTED_ATTR) == true)
	end
	refreshBlocked()
	localPlayer:GetAttributeChangedSignal(EXHAUSTED_ATTR):Connect(refreshBlocked)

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
		refreshBlocked()
	end
end

return save
