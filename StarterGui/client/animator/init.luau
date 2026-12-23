local module = {}
local shortcuts = require(script.shortcuts)
local movement = require(script.movement)
local playerSounds = require(script.playerSounds)
local speedBoosts = require(script.speedBoosts)
local runEffects = require(script.runEffects)
local updateAnims = require(script.updateAnimations)
local animationTables = require(script.animationTables)

local client = script.Parent
local secondary = client.secondary
local player = game.Players.LocalPlayer
local playerGui = player.PlayerGui
local camera = workspace.CurrentCamera
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local hrp = character:WaitForChild("HumanoidRootPart")
local animator = humanoid:WaitForChild("Animator")
local gui = playerGui:WaitForChild("gui")
local hud = gui:WaitForChild("hud")
local selection = hud:WaitForChild("selection")

local replicatedStorage = game:GetService("ReplicatedStorage")
local contextActionService = game:GetService("ContextActionService")
local collectionService = game:GetService("CollectionService")
local soundService = game:GetService("SoundService")
local userInputService = game:GetService("UserInputService")
local runService = game:GetService("RunService")
local tweenService = game:GetService("TweenService")
local debris = game:GetService("Debris")

local gameFolder = workspace:WaitForChild("game")
local currentMap = gameFolder:WaitForChild("currentMap")
local stats = playerGui:WaitForChild("stats")
local settingsDisplay = replicatedStorage:WaitForChild("settingsDisplay")
local gameOver = settingsDisplay:WaitForChild("gameOver")

local remotes = replicatedStorage:WaitForChild("remotes")
local localStorage = replicatedStorage:WaitForChild("localStorage")
local displayPlayers = replicatedStorage:WaitForChild("displayPlayers")
local displayStats = replicatedStorage:WaitForChild("displayStats")
local particlesStorage = localStorage:WaitForChild("particlesStorage")
local displaySettings = displayStats:WaitForChild(player.Name):WaitForChild("settings")
local headRotRemote = remotes:WaitForChild("headRotation")
local playerSoundsRemote = remotes:WaitForChild("playerSounds")

local downed = require(client.downed)
local mobileButtons = require(client.mobileButtons)
local dataStorage = require(client.dataStorage)
local headRotation = require(secondary.headRotation)

task.spawn(function()
        speedBoosts.setSpeedBoosts(character, collectionService, stats, dataStorage)

        function module.requestCurrentCharacter(char)
                local current = dataStorage.findCurrentCharacter(char, collectionService)
                return current
        end

        local morphed
        morphed = collectionService:GetInstanceAddedSignal("morphed"):Connect(function(tag)
                if tag == character then
                        morphed:Disconnect()
                        morphed = nil
                        humanoid.WalkSpeed = stats:GetAttribute("walkingSpeed")

                        -- [SESION 17 — PURSUITCORE] Piso de seguridad de velocidad (1 Hz):
                        -- si ALGO (script externo, estado heredado, InputControl copiado)
                        -- deja el WalkSpeed del proxy en 0 sin que canMove/isDowned/
                        -- isDead/isStunned lo pidan, se restaura el walkingSpeed de
                        -- stats. Solo aplica a personajes con tag "pursuitcore" (el
                        -- intro congela con canMove=false y ese atributo SI se
                        -- consulta aqui: el piso nunca pisa el congelado legitimo).
                        task.spawn(function()
                                local lastFloorWarn = 0
                                while character.Parent and humanoid.Parent do
                                        task.wait(1)
                                        if not character.Parent or not humanoid.Parent then
                                                break
                                        end
                                        if character:HasTag("pursuitcore")
                                                and humanoid.Health > 0
                                                and humanoid.WalkSpeed <= 0
                                                and stats:GetAttribute("canMove") ~= false
                                                and stats:GetAttribute("isDowned") ~= true
                                                and stats:GetAttribute("isDead") ~= true
                                                and stats:GetAttribute("isStunned") ~= true then
                                                local ws = stats:GetAttribute("walkingSpeed")
                                                humanoid.WalkSpeed = (typeof(ws) == "number" and ws > 0) and ws or 16
                                                if os.clock() - lastFloorWarn > 5 then
                                                        lastFloorWarn = os.clock()
                                                        warn("[PursuitCore] Piso de velocidad: el WalkSpeed de " ..
                                                                player.Name .. " estaba en 0 sin razon legitima -> restaurado a " ..
                                                                tostring(humanoid.WalkSpeed))
                                                end
                                        end
                                end
                        end)

                        local display = displayPlayers:WaitForChild(player.Name)
                        local currentCharacter = dataStorage.findCurrentCharacter(character, collectionService)
                        local animations = dataStorage.requestAsset("animations", currentCharacter)
                        local charAssets = dataStorage.requestAsset("characters", currentCharacter)
                        local chara2 = charAssets[2]
                        local chara3 = charAssets[3]
                        local chara4 = charAssets[4]

                        local moveCheckStepped = nil
                        local moveChecking = false
                        local speedModifier = "-"

                        animationTables.setAnimationTables(dataStorage, animations, animator)
                        local normalMainAnims = animationTables.requestAnimationTable("mainAnimations")
                        local superMainAnims = animationTables.requestAnimationTable("superAnimations")
                        local carryMainAnims = animationTables.requestAnimationTable("carryAnimations")

                        -- [NUEVO]: Animación de aterrizaje rodando (Roll Land) para todas las Amys
                        -- [AMY LEGACY TD 1.0] El roll-land 73806661393887 es para rigs
                        -- modernos: sobre el cuerpo 1.0 de Legacy se deforma mal. Legacy usa
                        -- el roll 1.0 de Sally (116317126221072) reproducido un 20% mas
                        -- rapido para que no se note que es prestado (pedido de la duena).
                        -- Ajustar la velocidad: legacyRollLandSpeed (1.2 = +20%).
                        local isLegacyRoll = collectionService:HasTag(character, "amylegacy")
                        local legacyRollLandSpeed = 1.2 -- +20% mas rapida que la original
                        if collectionService:HasTag(character, "amyspectr") or collectionService:HasTag(character, "amy") or collectionService:HasTag(character, "amyrosefrontier") or isLegacyRoll then
                                local isSpectr = collectionService:HasTag(character, "amyspectr")
                                -- Spectr usa su ID, Legacy usa el roll 1.0 de Sally, las demás usan la nueva ID 73806661393887
                                local rollId
                                if isSpectr then
                                        rollId = 70734495891506
                                elseif isLegacyRoll then
                                        rollId = 116317126221072 -- [TEMPORAL] roll 1.0 de Sally (rig 1.0)
                                else
                                        rollId = 73806661393887
                                end

                                local amyRollAnim = dataStorage.createAnimation(rollId, animator)
                                if amyRollAnim then
                                        normalMainAnims.movingLand = amyRollAnim
                                        superMainAnims.movingLand = amyRollAnim
                                        carryMainAnims.movingLand = amyRollAnim
                                end
                        end

                        local mainAnimations = normalMainAnims
                        local otherAnimations = animationTables.requestAnimationTable("otherAnimations")
                        local downedAnimations = animationTables.requestAnimationTable("downedAnimations")
                        local secondaryAnimations = animationTables.requestAnimationTable("secondaryAnimations")

                        -- ==============================================================
                        -- [SISTEMA DE BRAZOS DE SONIC] (Solo para saltos y caídas)
                        -- ==============================================================

                        local function updateAnimTable()
                                local isSuper = character:GetAttribute("IsSuperForm") == true
                                local isCarrying = collectionService:HasTag(character, "CarryingAmy")
                                local isTails = collectionService:HasTag(character, "tails")
                                local isCream = collectionService:HasTag(character, "cream")
                                local isEggman = collectionService:HasTag(character, "eggman")
                                
                                for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                                        local animId = track.Animation and track.Animation.AnimationId or ""
                                        -- [CORRECCIÓN]: Excluir las IDs del Peel Out para que no se corten en seco
                                        if not string.find(animId, "104020614200355") and not string.find(animId, "118502482099031") then
                                                track:Stop(0.1)
                                        end
                                end

                                if isCarrying then
                                        mainAnimations = carryMainAnims
        elseif isSuper and not isTails and not isCream and not isEggman then
                mainAnimations = superMainAnims
        else
                mainAnimations = normalMainAnims
        end

        updateAnims.setAnimationUpdater(dataStorage, stats, collectionService, character, humanoid, mainAnimations, chara3, chara2)
        updateAnims.updateAnimations(speedModifier, chara3, chara2, chara4)
end

                        character:GetAttributeChangedSignal("IsSuperForm"):Connect(updateAnimTable)

                        collectionService:GetInstanceAddedSignal("CarryingAmy"):Connect(function(char)
                                if char == character then updateAnimTable() end
                        end)

                        collectionService:GetInstanceRemovedSignal("CarryingAmy"):Connect(function(char)
                                if char == character then updateAnimTable() end
                        end)

                        -- ==============================================================

                        updateAnims.setAnimationUpdater(dataStorage, stats, collectionService, character, humanoid, mainAnimations, chara3, chara2)
                        playerSounds.setPlayerSounds(character, humanoid, hrp, collectionService, mainAnimations, downedAnimations, localStorage, particlesStorage, currentMap, debris, currentCharacter, playerSoundsRemote, stats, soundService)
                        shortcuts.setShortcuts(character, humanoid, stats, dataStorage, mainAnimations, tweenService, collectionService)
                        runEffects.setRunningBobble(character, humanoid, hrp, stats, displaySettings, runService, {mainAnimations.run, mainAnimations.injuredRun, mainAnimations.exeRun}, script, gameOver)
                        headRotation.updateAnimations(mainAnimations, downedAnimations)

                        if humanoid.MoveDirection.Magnitude < 0.1 then
                                mainAnimations.idle:Play(0.2)
                        else
                                updateAnims.updateAnimations(speedModifier, chara3, chara2, chara4)
                        end

                        movement.lockClimbingMovement(stats, humanoid, hrp)
                        movement.setRunningMechanic(humanoid, stats, displaySettings, contextActionService, userInputService, mobileButtons, hud)
                        movement.setMovementAttributes(stats, display, humanoid, shortcuts)
                        movement.setSpeedAttributes(stats, humanoid)

                        shortcuts.setPlayerOffset(currentCharacter)
                        runEffects.setRunningFov(humanoid, camera, {mainAnimations.sprint, mainAnimations.run, mainAnimations.injuredRun, mainAnimations.exeRun}, tweenService, gameOver, selection)

                        shortcuts.setHallucinationsAnimation(otherAnimations)
                        shortcuts.setPushedAnimator(display, hrp, otherAnimations)
                        shortcuts.setDownedAnimator(otherAnimations, downedAnimations, downed, runService, display)
                        shortcuts.setGrabbedAnimations(display, otherAnimations)
                        shortcuts.setDeathAnimations(secondaryAnimations, otherAnimations, hrp)
                        shortcuts.setAmyHammerAnimations(downedAnimations)
                        shortcuts.setStunnedAnimations(secondaryAnimations)
                        shortcuts.setPushedAnimation(hrp, otherAnimations)
                        shortcuts.setSpringBoostAnimations(hrp, secondaryAnimations)

                        function module.requestHitAnimation() return otherAnimations.hit end
                        function module.requestBleedoutAnimation() return otherAnimations.bleedout end
                        function module.requestHardBlockAnimation() return otherAnimations.hardBlock end

                        function module.playEvadeAnimation()
                                if otherAnimations.evade1.IsPlaying or otherAnimations.evade2.IsPlaying then return end
                                local chosenAnim = math.random(1, 2) == 1 and otherAnimations.evade1 or otherAnimations.evade2
                                chosenAnim.Priority = Enum.AnimationPriority.Action2 
                                chosenAnim:Play(0.1)
                        end

                        function module.requestPushedAnimation() return otherAnimations.metalPushed end

                        function module.stopAllLandingAnimations()
                                mainAnimations.land:Stop(0.2)
                                mainAnimations.softLand:Stop(0.2)
                                mainAnimations.movingLand:Stop(0.2)
                        end

                        function module.stopJumpingAnimation()
                                mainAnimations.jump:Stop(0.2)
                        end

                        local function setMoveCheck()
                                moveCheckStepped = runService.Stepped:Connect(function()
                                        if moveChecking == false then
                                                moveChecking = true
                                                local align = hrp.CFrame.LookVector:Dot(humanoid.MoveDirection)
                                                if speedModifier ~= "" and align >= -0.6 then
                                                        speedModifier = ""
                                                        updateAnims.updateAnimations(speedModifier, chara3, chara2, chara4)
                                                elseif speedModifier ~= "-" and align < -0.6 then
                                                        speedModifier = "-"
                                                        updateAnims.updateAnimations(speedModifier, chara3, chara2, chara4)
                                                end
                                                task.wait(0.1)
                                                moveChecking = false
                                        end
                                end)
                        end

                        local function whenJumping()
                                if hrp:FindFirstChild("springBoost") == nil then
                                        if not mainAnimations.jump.IsPlaying then
                                                mainAnimations.jump:Play(0.05)
                                                dataStorage.stopAnimations({mainAnimations.walk, mainAnimations.run, mainAnimations.sprint}, 0.2)
                                                module.stopAllLandingAnimations()
                                                updateAnims.updateAnimations(speedModifier, chara3, chara2, chara4)
                                        end
                                end
                        end

                        local function whenLanded()
                                if humanoid:GetState() == Enum.HumanoidStateType.Landed and humanoid.FloorMaterial ~= Enum.Material.Air then
                                        local fallVelocity = math.round(math.abs(hrp.AssemblyLinearVelocity.Y))
                                        dataStorage.stopAnimations({mainAnimations.jump, mainAnimations.fall}, 0.2)

                                        if hrp:FindFirstChild("springBoost") == nil then
                                                if fallVelocity > 85 and not collectionService:HasTag(character, "tailsdoll") then
                                                        if stats:GetAttribute("currentSpeed") <= 27 or humanoid.MoveDirection == Vector3.new(0, 0, 0) then
                                                                mainAnimations.land:Play(0.1, nil, 1.5) 
                                                        else
                                                                -- [AMY LEGACY TD 1.0] Legacy reproduce su roll de Sally
                                                                -- un 20% mas rapido (1.2); las demás Amys mantienen 1.1.
                                                                mainAnimations.movingLand:Play(0.1, nil, isLegacyRoll and legacyRollLandSpeed or 1.1) 

                                                                -- [FIX AMY ROLL-LAND] La anim moderna (73806661393887) no baja
                                                                -- el root del rig convertido: Amy rodaba a la altura de PIE y
                                                                -- al terminar el roll algo la lanzaba hacia arriba (el cuerpo
                                                                -- custom se clava en el piso y la fisica lo depenetra hacia
                                                                -- arriba). Solo amy/amyrosefrontier (las que usan esa anim):
                                                                -- Spectr usa la suya y Legacy ya baja con la de Sally. Dos
                                                                -- partes: A) bajar el HipHeight durante el roll para que el
                                                                -- cuerpo RUEDE bajo; B) guardia anti-lanzamiento que clampa a 0
                                                                -- la velocidad Y "fantasma" (saltos y trampolines reales
                                                                -- intactos: la guardia se retira sola al ver uno legitimo).
                                                                local isModernAmy = collectionService:HasTag(character, "amy") or collectionService:HasTag(character, "amyrosefrontier")
                                                                if isModernAmy and humanoid and not character:HasTag("hammerSpinning") then
                                                                        local rollHipBackup = character:GetAttribute("RollLandHip") or humanoid.HipHeight
                                                                        character:SetAttribute("RollLandHip", rollHipBackup)
                                                                        humanoid.HipHeight = math.max(rollHipBackup - 0.55, 0.8)

                                                                        local rollGuardActive = true
                                                                        local rollLaunchAllowed = false
                                                                        local rollGuardConn
                                                                        rollGuardConn = runService.PreSimulation:Connect(function()
                                                                                if not rollGuardActive or not hrp.Parent then return end
                                                                                if rollLaunchAllowed then return end
                                                                                if humanoid:GetState() == Enum.HumanoidStateType.Jumping
                                                                                        or hrp:FindFirstChild("springBoost")
                                                                                        or hrp:FindFirstChild("rollBoost") then
                                                                                        rollLaunchAllowed = true
                                                                                        return
                                                                                end
                                                                                local rollVel = hrp.AssemblyLinearVelocity
                                                                                if rollVel.Y > 12 then
                                                                                        hrp.AssemblyLinearVelocity = Vector3.new(rollVel.X, 0, rollVel.Z)
                                                                                end
                                                                        end)

                                                                        task.delay(1.2, function()
                                                                                rollGuardActive = false
                                                                                if rollGuardConn then rollGuardConn:Disconnect() end
                                                                                if character.Parent and humanoid.Parent then
                                                                                        local hipRestore = character:GetAttribute("RollLandHip")
                                                                                        if hipRestore and not character:HasTag("hammerSpinning") and not character:GetAttribute("OriginalHipHeight") then
                                                                                                tweenService:Create(humanoid, TweenInfo.new(0.15), {
                                                                                                        HipHeight = hipRestore
                                                                                                }):Play()
                                                                                        end
                                                                                        character:SetAttribute("RollLandHip", nil)
                                                                                end
                                                                        end)
                                                                end
                                                        end

                                                        local offset = stats:GetAttribute("playerOffset") - 3
                                                        stats:SetAttribute("playerOffset", offset)
                                                        task.delay(0.2, function()
                                                                if stats:GetAttribute("playerOffset") == offset then
                                                                        shortcuts.setDefaultOffset()
                                                                end
                                                        end)
                                                elseif fallVelocity > 10 or collectionService:HasTag(character, "tailsdoll") then
                                                        mainAnimations.softLand:Play(0.1) 
                                                end
                                        end
                                end
                        end

                        local function whenClimbing(speed)
                                if speed >= 1 or speed < -1 then
                                        if not collectionService:HasTag(character, "downed") then
                                                if not mainAnimations.climb.IsPlaying then
                                                        mainAnimations.climb:Play(0.2, nil, speed / 8)
                                                        dataStorage.stopAnimations({mainAnimations.idle, mainAnimations.walk, mainAnimations.run, mainAnimations.jump, mainAnimations.fall}, 0.2)
                                                else
                                                        mainAnimations.climb:AdjustSpeed(speed / 8) 
                                                end
                                        end
                                elseif speed < 1 and speed > -1 and mainAnimations.climb.IsPlaying then
                                        mainAnimations.climb:AdjustSpeed(0) 
                                end
                        end

                        mainAnimations.idle:Play(0.2)
                        setMoveCheck()

                        local moveDirectionChanged = humanoid:GetPropertyChangedSignal("MoveDirection"):Connect(function()
                                updateAnims.updateAnimations(speedModifier, chara3, chara2, chara4)
                        end)
                        local running = humanoid.Running:Connect(function()
                                updateAnims.updateAnimations(speedModifier, chara3, chara2, chara4)
                        end)
                        local currentSpeedChanged = stats:GetAttributeChangedSignal("currentSpeed"):Connect(function()
                                updateAnims.updateAnimations(speedModifier, chara3, chara2, chara4)
                        end)
                        local runningChanged = stats:GetAttributeChangedSignal("running"):Connect(function()
                                updateAnims.updateAnimations(speedModifier, chara3, chara2, chara4)
                        end)
                        local stateChanged = humanoid.StateChanged:Connect(whenLanded)
                        local jumping = humanoid.Jumping:Connect(whenJumping)
                        local climbing = humanoid.Climbing:Connect(whenClimbing)
                        local floorMaterialChanged = humanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
                                updateAnims.updateAnimations(speedModifier, chara3, chara2, chara4)
                        end)
                        local downedChanged = stats:GetAttributeChangedSignal("isDowned"):Connect(function()
                                updateAnims.updateAnimations(speedModifier, chara3, chara2, chara4)
                        end)
                        local deadChanged = stats:GetAttributeChangedSignal("isDead"):Connect(function()
                                updateAnims.updateAnimations(speedModifier, chara3, chara2, chara4)
                        end)
                end
        end)
end)

return module