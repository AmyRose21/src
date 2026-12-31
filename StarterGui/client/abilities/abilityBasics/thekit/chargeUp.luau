--[[
    📖 DICCIONARIO NIVEL 4: CHARGE UP (Q) — SESION 74 · THE KIT
    Port de StarterGui/CharacterMovesets/Users/The Kit/Charge Up/init.luau (dump
    PursuitCore nucleo.rar).

    QUE HACE EL CLIENTE (igual que el original, con las rutas del TD):
      * pulsar Q -> "thekitChargeUp" al servidor. El servidor manda la carga
        (o la CANCELA si ya estaba cargada: cd 3) y responde con el eco
        "thekitChargeState": "charging" (1 s) -> "charged" -> "none".
      * en el original el Function del cliente solo pone su cooldown a 1.1;
        aqui ademas se pide la pose de carga (animacion Shoot a velocidad 0,
        primer fotograma) como CAPA sostenida del cuerpo visible (atributo
        TheKitAnimOverride = "shootCharge", lo lee TheKitAnimator) en cuanto
        se pulsa, y el eco del servidor la confirma o la suelta.
      * esfera amarilla del arma, sonidos Charge / ChargeLoop y cooldowns los
        pone el SERVIDOR sobre el rig (se replican solos).

    DICCIONARIO PursuitCore -> TD:
      Stats.Cooldowns["Charge Up"]        -> cooldowns "thekitChargeUpCooldown" (1.1 / 20 / 3)
      animmodule.LoadAnimation(script.Shoot) a velocidad 0 -> TheKitAnimOverride = "shootCharge"
      Stats.Variables.Charging / Charged  -> shared.charging / shared.charged (eco del servidor)
]]

local chargeUp = {}

local COOLDOWN_NAME = "thekitChargeUpCooldown"

chargeUp.setChargeUp = function(buttons, shared, shortcuts, cooldownsFolder, abilityRemote, character, stats, humanoid, hrp, collectionService)
        -- pose de carga como CAPA sostenida (prio Action2) sobre el cuerpo visible
        local function setOverride(name)
                local rig = character:FindFirstChild("TheKitRig")
                if rig and rig:IsA("Model") then
                        rig:SetAttribute("TheKitAnimOverride", name)
                end
        end

        local function setIconActive(active)
                if buttons.chargeUp and buttons.chargeUp[1] and buttons.chargeUp[1].Parent then
                        buttons.chargeUp[1]:SetAttribute("active", active)
                end
        end

        -- estado de la carga que manda el servidor (abilitiesRemote:FireClient)
        function chargeUp.onChargeState(value)
                if value == "charging" then
                        shared.charging = true
                        shared.charged = false
                        setOverride("shootCharge")
                        setIconActive(true)
                elseif value == "charged" then
                        shared.charging = false
                        shared.charged = true
                        setOverride("shootCharge") -- la pose se mantiene mientras la carga este lista (original)
                        setIconActive(true)
                else
                        shared.charging = false
                        shared.charged = false
                        setOverride(nil)
                        setIconActive(false)
                end
        end

        chargeUp.chargeUp = function(inputState)
                if inputState ~= Enum.UserInputState.Begin then
                        return
                end
                -- original: solo entra con el cooldown listo (Q con la carga hecha = cancelar)
                if shortcuts.checkForCooldowns(cooldownsFolder, COOLDOWN_NAME) then
                        return
                end
                shortcuts.secureLocalCooldowns(cooldownsFolder, COOLDOWN_NAME)
                -- optimista: la pose de carga empieza ya; el servidor confirma con el eco
                -- (si estaba cargada, el eco "none" la suelta en cuanto llega)
                if not shared.charged then
                        shared.charging = true
                        setOverride("shootCharge")
                        setIconActive(true)
                end
                abilityRemote:FireServer("thekitChargeUp")
        end

        -- lo llama el framework del TD (setAbilityCooldowns) al quedar downed /
        -- dead / stunned / grabbed / escaped o si el boton se deshabilita
        -- (el servidor suelta la carga por su cuenta al morir; un stun NO la
        -- cancela, como en el original, asi que aqui solo se quita lo visual
        -- mientras dure el estado que corto la habilidad)
        chargeUp.cancelChargeUp = function()
                setIconActive(false)
        end
end

return chargeUp
