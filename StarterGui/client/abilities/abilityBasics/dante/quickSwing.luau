--[[
    📖 DICCIONARIO NIVEL 4: QUICK SWING (E) — SESION 54 · DANTE PARTE 2
    Port de StarterGui/CharacterMovesets/Users/Dante/Quick Swing.luau (dump
    PursuitCore nucleo.rar) + su hitbox de Client/LocalHitboxHandler.

    QUE HACE EL CLIENTE (igual que el original, con las rutas del TD):
      * pulsar E -> alterna Swing1 <-> Swing2, reproduce la animacion como
        CAPA sobre el cuerpo visible (atributo DanteAnimOverlay del rig, lo
        lee DanteAnimator) y avisa al servidor ("danteQuickSwing", n).
      * 0.1 s despues (task.delay del original) escanea la caja 4x5x6 @(0,0,-2)
        durante 15 fotogramas (Frames = 15, task.wait(0.01)) y reporta la
        primera victima valida ("danteQuickSwingHit"). El servidor valida y
        aturde (Server/game/abilities/dante.luau).
      * [S54 · ARMA-HITBOX] ademas de la caja original, el ARMA del rig
        (DanteRig.Weapon) golpea con su propia geometria: cada fotograma se
        comprueba que ninguna de sus partes pise fisicamente una hitbox valida
        del TD ("collision"/"blockHitbox" de un EXE/senuelo). Esos reportes
        llevan el tercer argumento "weapon" para que el servidor no les exija
        el cono frontal del cuerpo (el arco del hacha barre mas alla de el).
      * IFrames 0.8 + cooldown 22 los pone el servidor, como en el original.

    DICCIONARIO PursuitCore -> TD:
      Character.Stats.Variables.WingbeatReady == false -> shared.wingbeatActive == false
      Stats.Cooldowns["Quick Swing"]                 -> "danteQuickSwingCooldown"
      parte "Hurtbox" del LocalHitboxHandler         -> parte "collision"/"blockHitbox" del TD
      (ignore iframes / stunned)                      -> tags iframes/invincibility/stunned
]]

local quickSwing = {}

-- constantes del dump
local DELAY = 0.1               -- original: task.delay(0.1) antes del hitbox
local SCAN_FRAMES = 15          -- original: Frames = 15
local SCAN_WAIT = 0.01         -- original: task.wait(0.01) por frame
local HITBOX_SIZE = Vector3.new(4, 5, 6)
local HITBOX_OFFSET = CFrame.new(0, 0, -2)
local WEAPON_NAME = "Weapon"      -- [ARMA-HITBOX] DanteRig.Weapon (el hacha del rig)
local WEAPON_MAX_PARTS = 24       -- tope defensivo: el arma del rig trae pocas partes
local COOLDOWN_NAME = "danteQuickSwingCooldown"
local ACTIVE_ICON_TIME = 0.35  -- tiempo que el icono queda "active" (cosmetico)

local swing = 1                 -- original: alterna Swing1 <-> Swing2
local scanning = false
local cancelFlag = false

quickSwing.setQuickSwing = function(buttons, shared, shortcuts, cooldownsFolder, abilityRemote, character, stats, humanoid, hrp, collectionService)
        local Workspace = game:GetService("Workspace")

        -- animacion Swing1/Swing2 como CAPA (prio Action) sobre el cuerpo visible
        local function setOverlay(name)
                local rig = character:FindFirstChild("DanteRig")
                if rig and rig:IsA("Model") then
                        rig:SetAttribute("DanteAnimOverlay", name)
                end
        end

        -- victima del TD para Dante: EXE/senuelo con su parte "collision" (o
        -- "blockHitbox"). Mismas reglas que setHitbox del TD.
        local function validVictim(part)
                if part.Name ~= "collision" and part.Name ~= "blockHitbox" then
                        return nil
                end
                local model = part.Parent and part.Parent.Parent
                if model and model ~= character and model:IsA("Model")
                        and (model:HasTag("exe") or model:HasTag("decoy"))
                        and not model:HasTag("iframes") and not model:HasTag("invincibility")
                        and not model:HasTag("stunned") and not model:HasTag("dead") then
                        return model
                end
                return nil
        end

        local function findTargetInBox()
                local params = OverlapParams.new()
                params.FilterType = Enum.RaycastFilterType.Exclude
                params.FilterDescendantsInstances = { character }
                local parts = Workspace:GetPartBoundsInBox(hrp.CFrame * HITBOX_OFFSET, HITBOX_SIZE, params)
                for _, part in ipairs(parts) do
                        local model = validVictim(part)
                        if model then
                                return model
                        end
                end
                return nil
        end

        -- [S54 · ARMA-HITBOX] el arma del rig golpea con su geometria: cada
        -- fotograma (mismo recorrido que la caja, 0.1 s + 15 x 0.01 s) se mira
        -- si alguna parte del arma pisa una hitbox valida. El arma se mueve con
        -- la animacion del tajo (Motor6D del rig), asi que el golpe entra
        -- donde el hacha pasa de verdad. La propia arma queda fuera por el
        -- filtro del character (es descendiente suyo).
        local function findTargetWithWeapon()
                local rig = character:FindFirstChild("DanteRig")
                local weapon = rig and rig:FindFirstChild(WEAPON_NAME)
                if not weapon then
                        return nil
                end
                local parts = {}
                if weapon:IsA("BasePart") then
                        table.insert(parts, weapon)
                end
                for _, d in ipairs(weapon:GetDescendants()) do
                        if d:IsA("BasePart") then
                                table.insert(parts, d)
                                if #parts >= WEAPON_MAX_PARTS then
                                        break
                                end
                        end
                end
                if #parts == 0 then
                        return nil
                end
                local params = OverlapParams.new()
                params.FilterType = Enum.RaycastFilterType.Exclude
                params.FilterDescendantsInstances = { character }
                for _, weaponPart in ipairs(parts) do
                        local hits = Workspace:GetPartsInPart(weaponPart, params)
                        for _, part in ipairs(hits or {}) do
                                local model = validVictim(part)
                                if model then
                                        return model
                                end
                        end
                end
                return nil
        end

        local function scan()
                scanning = true
                task.wait(DELAY)
                for _ = 1, SCAN_FRAMES do
                        if cancelFlag or not character.Parent then break end
                        local target = findTargetInBox()
                        local viaWeapon = false
                        if not target then
                                target = findTargetWithWeapon()
                                viaWeapon = target ~= nil
                        end
                        if target then
                                if viaWeapon then
                                        abilityRemote:FireServer("danteQuickSwingHit", target, "weapon")
                                else
                                        abilityRemote:FireServer("danteQuickSwingHit", target)
                                end
                                break
                        end
                        task.wait(SCAN_WAIT)
                end
                task.wait(ACTIVE_ICON_TIME)
                buttons.quickSwing[1]:SetAttribute("active", false)
                scanning = false
        end

        quickSwing.quickSwing = function(inputState)
                if inputState ~= Enum.UserInputState.Begin then return end
                if scanning then return end
                -- original: no entra mientras Wingbeat esta en curso
                if shared.wingbeatActive then return end
                if shortcuts.checkForCooldowns(cooldownsFolder, COOLDOWN_NAME) then return end
                shortcuts.secureLocalCooldowns(cooldownsFolder, COOLDOWN_NAME)
                if swing == 1 then
                        swing = 2
                elseif swing == 2 then
                        swing = 1
                end
                quickSwing.callQuickSwing(swing)
        end

        quickSwing.callQuickSwing = function(swingNumber)
                buttons.quickSwing[1]:SetAttribute("active", true)
                cancelFlag = false
                setOverlay("swing" .. tostring(swingNumber))
                abilityRemote:FireServer("danteQuickSwing", swingNumber)
                task.spawn(scan)
        end

        -- lo llama el framework del TD (setAbilityCooldowns) al quedar downed /
        -- dead / stunned / grabbed / escaped o si el boton se deshabilita
        quickSwing.cancelQuickSwing = function()
                cancelFlag = true
                buttons.quickSwing[1]:SetAttribute("active", false)
        end
end

return quickSwing
