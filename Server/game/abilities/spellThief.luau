-- [FILE: ServerScriptService/game/spellThief.luau]
local spellThief = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Debris = game:GetService("Debris")

local remotes = ReplicatedStorage:WaitForChild("remotes")
local thiefRemote = remotes:FindFirstChild("SpellThiefRemote")
if not thiefRemote then
        thiefRemote = Instance.new("RemoteEvent")
        thiefRemote.Name = "SpellThiefRemote"
        thiefRemote.Parent = remotes
end

local thiefHelpers = require(script.Parent:WaitForChild("thiefHelpers"))
local thiefAbilities = require(script.Parent:WaitForChild("thiefAbilities"))

-- [SEGURIDAD P0] Gate de ladrona + anti-flood para CastStoredSpell.
local RunService = game:GetService("RunService")
local lastCastAt = {}

local SPELL_MAP = {
        ["sonicDropDashStart"] = "dropDash",
        ["sonicPeelOutStart"] = "peelOut",
        ["placeBarrier"] = "barrier",
        ["throwOrb"] = "orb",
        ["equipGrapple"] = "grapple",
        ["amyBoost"] = "speedBoost",
        ["glide"] = "fly"
}

local SPELL_ICONS = {
        ["speedBoost"] = 11112625709,
        ["overheal"] = 13841100489,
        ["slide"] = 11133717709,
        ["dropDash"] = 18426815197,
        ["peelOut"] = 18520324476,
        ["fireTornado"] = 18927463561,
        ["heatWave"] = 134171392550921,
        ["armCannon"] = 11112394959,
        ["homingAttack"] = 18520250528,
        ["punch"] = 11112471440,
        ["block"] = 12896808037,
        ["shield"] = 11112672063,
        ["shieldShare"] = 13400930988,
        ["barrier"] = 18927463663,
        ["speedRadius"] = 18927463215,
        ["flashbang"] = 16652740464,
        ["sensors"] = 11131994651,
        ["remoteTrap"] = 119392146848682,
        ["grapple"] = 18207109514,
        ["orb"] = 18927463351,
        ["zapper"] = 110764033166108,
        ["hammerThrow"] = 11112324255,
        ["fly"] = 101446657645120,
        ["push"] = 18207109317,
        ["selfDestruct"] = 95555584993626,
        ["boost"] = 18520324476,
        ["caosSpear"] = 18927463351,
        ["caosBlast"] = 95555584993626,
        ["spinSlash"] = 18426815197,
        ["ringBlade"] = 11112462748,
        ["grandSlam"] = 11112471440
}

local KEEP_SPELL_PHASES = {
        ["homingAttackStart"] = true,
        ["armCannonCharge"] = true,
        ["armCannonReady"] = true,
        ["armCannonAboutToShoot"] = true,
        ["syncThiefBeam"] = true,
        ["homingAttackHit"] = true,
        ["armCannonHit"] = true,
        ["flyStart"] = true,
        ["grappleEquip"] = true,
        ["spinSlashHit"] = true,
        ["boost"] = true,
        ["grandSlamHit"] = true,
        ["grandSlamPrep"] = true,
        ["grandSlamMiss"] = true,
}

local SPELL_COOLDOWN_MAP = {
        speedBoost = {"creamSpeedBoostCooldown", 28}, overheal = {"creamOverhealCooldown", 15},
        slide = {"rougeSlideCooldown", 13}, fireTornado = {"blazeFireTornadoCooldown", 23},
        heatWave = {"blazeHeatWaveCooldown", 24}, homingAttack = {"shadowHomingAttackCooldown", 25},
        punch = {"knucklesPunchCooldown", 17}, block = {"knucklesBlockCooldown", 21},
        shield = {"sallyShieldCooldown", 25}, shieldShare = {"sallyShieldShareCooldown", 25},
        barrier = {"silverBarrierCooldown", 29}, speedRadius = {"silverSpeedRadiusCooldown", 25},
        flashbang = {"rougeFlashbangCooldown", 23}, sensors = {"rougeSensorCooldown", 0.7},
        remoteTrap = {"rougeRemoteTrapCooldown", 20}, grapple = {"metalsonicGrappleCooldown", 20},
        push = {"metalsonicPushCooldown", 27}, selfDestruct = {"metalsonicSelfDestructCooldown", 30},
        orb = {"silverOrbCooldown", 25}, fly = {"tailsdollFlyCooldown", 15},
        grab = {"vanillaGrabCooldown", 20}, armCannon = {"tailsArmCannonCooldown", 22},
        dropDash = {"sonicDropDashCooldown", 22}, peelOut = {"sonicPeelOutCooldown", 30},
        caosSpear = {"lilacCaosSpearCooldown", 12}, caosBlast = {"lilacCaosBlastCooldown", 35},
        slashCounter = {"thiefSlashCounterCooldown", 20}, ringBlade = {"sallyRingBladeCooldown", 18},
        spinSlash = {"thiefSpinSlashCooldown", 22}, grandSlam = {"thiefGrandSlamCooldown", 28},
}

local PHASE_TO_SPELL = {
        armCannonCharge = "armCannon", armCannonReady = "armCannon", armCannonAboutToShoot = "armCannon",
        armCannonShoot = "armCannon", armCannonCancel = "armCannon", armCannonEnd = "armCannon", syncThiefBeam = "armCannon",
        armCannonHit = "armCannon", homingAttackStart = "homingAttack", homingAttack = "homingAttack",
        homingAttackHit = "homingAttack", flyStart = "fly", flyEnd = "fly", grappleEquip = "grapple",
        grappleShoot = "grapple", grappleCancel = "grapple", boost = "boost", boostLand = "boost",
        heatWave = "heatWave", fireTornado = "fireTornado", peelOutStart = "peelOut", peelOutDashEnded = "peelOut",
        peelOutDrop = "peelOut", peelOutPickup = "peelOut", dropDashStart = "dropDash", dropDashEnd = "dropDash",
        dropDashHit = "dropDash", caosSpear = "caosSpear", caosBlast = "caosBlast", slashCounter = "slashCounter",
        ringBlade = "ringBlade", spinSlashHit = "spinSlash", grandSlamPrep = "grandSlam", grandSlamHit = "grandSlam",
        grandSlamMiss = "grandSlam",
}

local function executeStolenSpell(player: Player, spellName: string, targetPos: Vector3?, extraArg: any?)
        local character = player.Character
        if not character then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        local abilityFunc = thiefAbilities[spellName]
        if abilityFunc then
                abilityFunc(player, character, hrp, targetPos, extraArg)
        else
                warn("[SpellThief] Fase de habilidad no implementada: " .. tostring(spellName))
        end
end

thiefRemote.OnServerEvent:Connect(function(player, action, arg1, arg2, arg3)
        if action == "ApplyCustomCooldown" then
                local spellName = arg1
                local cdData = SPELL_COOLDOWN_MAP[spellName]
                if cdData then
                        local cooldownsModule = require(game:GetService("ServerScriptService").modules.cooldowns)
                        cooldownsModule.createCooldown(player, cdData[1], cdData[2])
                end
                return
        end

        if action == "CastStoredSpell" then
                -- [SEGURIDAD P0] Solo la Ladrona real (Amy Prime / DivaDoll / SallyTrue
                -- / Frontier) puede ejecutar hechizos robados. Antes: cualquier jugador
                -- podía disparar las 22 fases (fly, boost, fireTornado, homingAttack...)
                -- sin ser ladrona y sin validación del servidor.
                local casterChar = player.Character

                -- [ARSENAL V3 · PROHIBICIÓN EXE] Ningún personaje del bando EXE (tag
                -- "exe") puede castear hechizos de este remote: TODO el pool thief es
                -- de superviviente (curación, iframes, bloqueo, escapes) y en un EXE
                -- de 800 de vida sería muy roto. Tapa también el agujero cruzado de
                -- tener una custom equipada en un superviviente y morfarse de EXE.
                if casterChar and casterChar:HasTag("exe") then
                        return
                end

                local esLadrona = casterChar and (casterChar:GetAttribute("IsAmyPrime") or casterChar:GetAttribute("DivaDoll")
                        or casterChar:GetAttribute("IsSallyTrue") or casterChar:HasTag("amyrosefrontier"))

                -- [FIX SALLY/LOADOUT] El gate del P0 bloqueaba también las habilidades
                -- personalizadas de los loadouts (viajan por este mismo remote con
                -- phase = nombre del hechizo). Se permiten 3 casos:
                --   1) La ladrona real (como siempre).
                --   2) Cualquier jugador cuyo loadout EQUIPADO (atributo espejo
                --      "Loadout_<personaje>_<slot>", mantenido por DevGUIConfigStore)
                --      contenga exactamente el hechizo que está casteando.
                --   3) Sally (normal/true/spect) con sus 2 defaults de ranura
                --      (sensors/slide), parte de su kit base desde siempre.
                -- Los hechizos ROBADOS (sin phase) siguen siendo solo de ladronas.
                local spellParaGate = arg2
                local esHabilidadEquipada = false
                local esDefaultSally = false
                if not esLadrona and type(spellParaGate) == "string" then
                        for key, value in pairs(player:GetAttributes()) do
                                if string.sub(key, 1, 8) == "Loadout_" and value == spellParaGate then
                                        esHabilidadEquipada = true
                                        break
                                end
                        end
                        if not esHabilidadEquipada and casterChar
                                and (casterChar:HasTag("sally") or casterChar:HasTag("sallytrue") or casterChar:HasTag("sallyspect")) then
                                esDefaultSally = (spellParaGate == "sensors" or spellParaGate == "slide")
                        end
                end
                if not RunService:IsStudio() and not esLadrona and not esHabilidadEquipada and not esDefaultSally then
                        return
                end

                -- [SEGURIDAD P0] Anti-flood ligero por jugador (0.05s entre casts).
                local ahoraCast = os.clock()
                if lastCastAt[player.UserId] and (ahoraCast - lastCastAt[player.UserId]) < 0.05 then return end
                lastCastAt[player.UserId] = ahoraCast

                local targetPos = arg1
                local phase = arg2
                local extraArg = arg3
                local storedSpell = player:GetAttribute("StoredSpell")
                local spellCharges = player:GetAttribute("SpellCharges") or 1

                if not storedSpell and not phase then return end
                local spellToExecute = phase or storedSpell
                if not spellToExecute then return end

                executeStolenSpell(player, spellToExecute, targetPos, extraArg)

                local isDeletingStolenSpell = false
                if not phase then
                        isDeletingStolenSpell = true
                elseif storedSpell then
                        if PHASE_TO_SPELL[phase] == storedSpell then
                                isDeletingStolenSpell = true
                        end
                end

                if isDeletingStolenSpell and not KEEP_SPELL_PHASES[spellToExecute] then
                        if storedSpell == "sensors" and spellToExecute == "sensors" then
                                spellCharges = spellCharges - 1
                                if spellCharges > 0 then
                                        player:SetAttribute("SpellCharges", spellCharges)
                                        thiefRemote:FireClient(player, "UpdateCharges", spellCharges)
                                        return
                                end
                        end

                        player:SetAttribute("StoredSpell", nil)
                        player:SetAttribute("SpellCharges", nil)

                        if storedSpell ~= "fireTornado" and storedSpell ~= "block" and spellToExecute ~= "armCannonCancel" then
                                thiefHelpers.triggerWheeeeePassive(player, player.Character)
                        end
                end
        elseif action == "DebugGiveSpell" then
                local isAllowed = false
                if game:GetService("RunService"):IsStudio() then
                        isAllowed = true
                else
                        local char = player.Character
                        if char and (char:GetAttribute("IsAmyPrime") == true or char:GetAttribute("DivaDoll") == true or char:GetAttribute("IsSallyTrue") == true) and ReplicatedStorage:GetAttribute("LMSActive") == true then
                                isAllowed = true
                        end
                end

                if not isAllowed then return end
                local spellName = arg1

                if spellName == "sensors" then
                        local charges = player:GetAttribute("SpellCharges") or 0
                        if player:GetAttribute("StoredSpell") == "sensors" then
                                charges = math.min(10, charges + 1)
                        else
                                charges = 1
                        end
                        player:SetAttribute("SpellCharges", charges)
                        player:SetAttribute("StoredSpell", spellName)
                        thiefRemote:FireClient(player, "Collected", spellName, 18520250528, charges)
                else
                        player:SetAttribute("SpellCharges", 1)
                        player:SetAttribute("StoredSpell", spellName)
                        thiefRemote:FireClient(player, "Collected", spellName, 18520250528)
                end
                warn("🛠️ [SPELL PANEL] Hechizo otorgado a " .. player.Name .. ": " .. spellName)
        end
end)

local function spawnSpellShard(abilityName: string, iconAssetId: number, spawnCFrame: CFrame, casterPlayer: Player?)
        local orb = Instance.new("Part")
        orb.Name = "SpellShard_" .. abilityName
        orb.Shape = Enum.PartType.Ball
        orb.Size = Vector3.new(2.5, 2.5, 2.5)
        orb.Material = Enum.Material.Neon
        orb.Color = Color3.fromRGB(0, 255, 255)
        orb.Transparency = 0.6
        orb.CanCollide = false
        orb.Anchored = true
        orb.CFrame = spawnCFrame * CFrame.new(0, 1.5, 0)

        if casterPlayer then
                orb:SetAttribute("CasterUserId", casterPlayer.UserId)
        end
        orb.Parent = workspace

        local sparkles = Instance.new("ParticleEmitter")
        sparkles.Texture = "rbxassetid://243098098"
        sparkles.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
        sparkles.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.8), NumberSequenceKeypoint.new(1, 0)})
        sparkles.Rate = 10
        sparkles.Speed = NumberRange.new(1, 3)
        sparkles.Lifetime = NumberRange.new(0.5, 1.5)
        sparkles.Parent = orb

        local billboard = Instance.new("BillboardGui")
        billboard.Size = UDim2.new(1.8, 0, 1.8, 0)
        billboard.AlwaysOnTop = true
        billboard.LightInfluence = 0
        billboard.Parent = orb

        local icon = Instance.new("ImageLabel")
        icon.Size = UDim2.new(1, 0, 1, 0)
        icon.BackgroundTransparency = 1
        icon.Image = "rbxassetid://" .. tostring(iconAssetId)
        icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
        icon.Parent = billboard

        local TweenService = game:GetService("TweenService")
        local tweenInfo = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
        TweenService:Create(orb, tweenInfo, { CFrame = orb.CFrame * CFrame.new(0, 1, 0) }):Play()

        local debounce = false
        orb.Touched:Connect(function(hit)
                if debounce then return end
                local character = hit:FindFirstAncestorOfClass("Model")
                if character then
                        if character:GetAttribute("IsAmyPrime") or character:GetAttribute("DivaDoll") or character:GetAttribute("IsSallyTrue") or character:HasTag("amyrosefrontier") then
                                local collector = Players:GetPlayerFromCharacter(character)
                                if collector then
                                        local casterId = orb:GetAttribute("CasterUserId")
                                        if casterId and casterId == collector.UserId then
                                                return
                                        end
                                        debounce = true
                                        thiefHelpers.playGlobalSound(character.PrimaryPart, "rbxassetid://6007425121", 1.5)

                                        local currentCharges = collector:GetAttribute("SpellCharges") or 0
                                        if collector:GetAttribute("StoredSpell") == abilityName and abilityName == "sensors" then
                                                collector:SetAttribute("SpellCharges", math.min(10, currentCharges + 1))
                                        else
                                                collector:SetAttribute("SpellCharges", 1)
                                                collector:SetAttribute("StoredSpell", abilityName)
                                        end

                                        thiefRemote:FireClient(collector, "Collected", abilityName, iconAssetId, collector:GetAttribute("SpellCharges"))
                                end
                                orb:Destroy()
                        end
                end
        end)
        Debris:AddItem(orb, 40)
end

function spellThief.onAbilityCast(player: Player, abilityName: string)
        local finalAbilityName = SPELL_MAP[abilityName] or abilityName
        if not SPELL_ICONS[finalAbilityName] then return end

        if not player.Character or not player.Character.PrimaryPart then return end
        local char = player.Character

        local isThief = char:GetAttribute("IsAmyPrime") or char:GetAttribute("DivaDoll") or char:GetAttribute("IsSallyTrue") or char:HasTag("amyrosefrontier")
        if isThief then
                local otherThiefExists = false
                for _, p in ipairs(Players:GetPlayers()) do
                        if p ~= player and p.Character then
                                local c = p.Character
                                if c:GetAttribute("IsAmyPrime") or c:GetAttribute("DivaDoll") or c:GetAttribute("IsSallyTrue") or c:HasTag("amyrosefrontier") then
                                        otherThiefExists = true
                                        break
                                end
                        end
                end
                if not otherThiefExists then return end
        end

        spawnSpellShard(finalAbilityName, SPELL_ICONS[finalAbilityName], char.PrimaryPart.CFrame, player)
end

-- [SEGURIDAD P0] Limpieza del registro anti-flood.
Players.PlayerRemoving:Connect(function(p)
        lastCastAt[p.UserId] = nil
end)

return spellThief