--[[
    📖 DICCIONARIO NIVEL 4: PISTOL (F, mantener) — SESION 74 · THE KIT
    Port de StarterGui/CharacterMovesets/Users/The Kit/Pistol/init.luau (dump
    PursuitCore nucleo.rar).

    QUE HACE EL CLIENTE (igual que el original, con las rutas del TD):
      * pulsar F -> empieza a disparar; soltar F -> para (en el original
        Function / FunctionEnd con Stats.Held = true).
      * cada 0.2 s (task.wait(0.2) del original) y mientras NO este cargando:
        direccion = HRP.CFrame.LookVector.Unit * 50, animacion "shoot" como
        CAPA sobre el cuerpo visible (atributo TheKitAnimOverlay del rig, lo lee
        TheKitAnimator) y avisa al servidor ("thekitFire", direccion). El
        servidor simula la bala (FastCast del original), valida el ritmo y
        aplica el efecto (Server/game/abilities/thekit.luau).
      * si hay una carga lista, ese disparo sale "grande": lo decide el servidor
        (estado compartido charged, eco "thekitChargeState" de chargeUp.luau).
      * el auto-apuntado del original (AbilityCancelFlag) no existe en el TD.

    DICCIONARIO PursuitCore -> TD:
      Stats.Variables.Firing         -> firing (local de este modulo)
      Stats.Variables.Charging       -> shared.charging (eco del servidor)
      script.FireFunc:FireServer     -> abilitiesRemote:FireServer("thekitFire", direccion)
      animmodule.LoadAnimation(script.Shoot) -> atributo TheKitAnimOverlay = "shoot" (id en
                                         dataStorage.animations.thekit.shoot)
]]

local pistol = {}

-- constantes del dump
local FIRE_INTERVAL = 0.2      -- original: task.wait(0.2) entre disparos
local DIRECTION_SCALE = 50     -- original: HumanoidRootPart.CFrame.LookVector.Unit * 50
local COOLDOWN_NAME = "thekitPistolCooldown" -- solo existe mientras carga (bloqueo de 1.1 s)
local ACTIVE_ICON_TIME = 0.35  -- tiempo que el icono queda "active" tras un disparo (cosmetico)

local firing = false
local activeIconTask = nil

pistol.setPistol = function(buttons, shared, shortcuts, cooldownsFolder, abilityRemote, character, stats, humanoid, hrp, collectionService)
        -- animacion Shoot como CAPA (prio Action) sobre el cuerpo visible
        local function setOverlay(name)
                local rig = character:FindFirstChild("TheKitRig")
                if rig and rig:IsA("Model") then
                        rig:SetAttribute("TheKitAnimOverlay", name)
                end
        end

        local function pulseActiveIcon()
                buttons.pistol[1]:SetAttribute("active", true)
                if activeIconTask then
                        task.cancel(activeIconTask)
                end
                activeIconTask = task.delay(ACTIVE_ICON_TIME, function()
                        buttons.pistol[1]:SetAttribute("active", false)
                        activeIconTask = nil
                end)
        end

        local function stopFiring()
                firing = false
                if activeIconTask then
                        task.cancel(activeIconTask)
                        activeIconTask = nil
                end
                if buttons.pistol and buttons.pistol[1] and buttons.pistol[1].Parent then
                        buttons.pistol[1]:SetAttribute("active", false)
                end
        end

        -- el bucle de disparo del original (coroutine que repite cada 0.2 s)
        local function startFiring()
                if firing then
                        return
                end
                firing = true
                task.spawn(function()
                        while firing and character.Parent do
                                -- original: if Character.Stats.Variables.Charging.Value == false
                                if not shared.charging and not shortcuts.checkForCooldowns(cooldownsFolder, COOLDOWN_NAME) then
                                        local direction = hrp.CFrame.LookVector.Unit * DIRECTION_SCALE
                                        setOverlay("shoot")
                                        pulseActiveIcon()
                                        abilityRemote:FireServer("thekitFire", direction)
                                end
                                task.wait(FIRE_INTERVAL)
                        end
                        stopFiring()
                end)
        end

        pistol.pistol = function(inputState)
                if inputState == Enum.UserInputState.Begin then
                        startFiring()
                elseif inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel then
                        stopFiring()
                end
        end

        -- lo llama el framework del TD (setAbilityCooldowns) al quedar downed /
        -- dead / stunned / grabbed / escaped o si el boton se deshabilita
        pistol.cancelPistol = function()
                stopFiring()
        end
end

return pistol
