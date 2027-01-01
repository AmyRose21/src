--@gameripper665
--[[
    dataStorage.Lua
    This module creates a data table and handeles the data inside of it
    It also has the data for ui elements.
]]

-- ============================================================================
-- [DANTE S41 v3 - MARCADOR DE VERSION] No borres este bloque.
-- Version minima requerida para que DANTE aparezca en la seleccion de
-- personajes. Si en la consola del cliente NO aparece el print
-- "[DANTE] dataStorage S41 v3 activo..." al entrar a una partida, este
-- archivo NO es la version nueva (pegado fallido / truncado / viejo).
-- ============================================================================
local DANTE_DATASTORAGE_VERSION = "S41-v5 (S58)"

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local dataStorage = {}
local dataTable = {
        characters = {
                names = { 
                        "sonicexe", "kolossos", "tailsdoll", 
                        "tails", "knuckles", "eggman", 
                        "amy", "cream", "sally", 
                        "shadow", "rouge", "metalsonic",
                        "silver", "blaze", "sonic", "amylegacy", "amyrosefrontier", "vanilla", "fiona", "maria", "whisper",     
                        "tangle", "amyspectr", "sallyspect", "lilac",
                        "dante", -- [DANTE PARTE 1] personaje nativo R15
                        "thekit" -- [THE KIT · S74] personaje proxy-rig de PursuitCore (User-class)
                }, 

                survivors = {
                        "tails", "knuckles", "eggman",
                        "amy", "cream", "sally",
                        "shadow", "rouge", "metalsonic",
                        "silver", "blaze", "sonic", "vanilla", "fiona", "maria", "whisper", "tangle", "lilac", "sallyspect", "amylegacy",
                        "dante", -- [DANTE PARTE 1] superviviente (User-class de PursuitCore)
                        "thekit" -- [THE KIT · S74] superviviente (User-class de PursuitCore)
                }, 

                exes = {
                        "sonicexe", "kolossos", "tailsdoll"
                }, 

                sonicexe = { -0.2, 10, 6, 30 }, 

                kolossos = { 0.2, 13, 7, 30 },

                tailsdoll = { 0, 18, 7, 30 },

                tails = { -0.3, 20, 6, 30 },

                knuckles = { -0.2, 23, 6, 35 },

                eggman = { 0.3, 25, 6, 27 },

                amy = { -0.2, 21, 6, 22 },

                cream = { -0.9, 19, 6, 22 },

                sally = { -0.2, 22, 6, 25 },

                sallytrue = { -0.2, 22, 6, 25 },

                shadow = { -0.2, 19, 6, 10 },

                rouge = { -0.2, 22, 6, 30 },

                metalsonic = { -0.2, 22, 6, 25 },

                silver = { -0.2, 22, 6, 10 },

                blaze = { -0.2, 21, 6, 25 },

                sonic = { -0.2, 22, 6, 30 }, -- [Offset, WalkSpeed, Jump, RunSpeed]

                vanilla = { -0.2, 20, 6, 23 }, -- [Offset, WalkSpeed, Jump, RunSpeed] < AÑADIDO (Ligeramente más lenta que Sonic)

                fiona = { -0.2, 22, 6, 30 }, -- [Offset, WalkSpeed, Jump, RunSpeed] < Usa stats de Rouge

                maria = { -0.2, 21, 6, 22 }, -- [Offset, WalkSpeed, Jump, RunSpeed] < Usa stats de Amy

                whisper = { -0.2, 22, 6, 10 }, -- [Offset, WalkSpeed, Jump, RunSpeed] < Usa stats de Silver

                tangle = { -0.2, 22, 6, 10 }, -- [Offset, WalkSpeed, Jump, RunSpeed] < Usa stats de Silver

                amyspectr = { -0.2, 26, 21, 22 }, -- {Offset Cámara, Divisor Correr, Divisor Caminar, Divisor Sprint}

                sallyspect = { -0.2, 25, 20, 25 },
                
        lilac = { -0.2, 19, 6, 10 }, -- [Offset, WalkSpeed, Jump, RunSpeed] < Usa stats de Shadow

                amylegacy = { -0.2, 34, 16, 50 }, 

                amyrosefrontier = { -0.2, 21, 6, 22 },

                dante = { -0.2, 16, 6, 30 }, -- [DANTE PARTE 1] [Offset, WalkSpeed, Jump, RunSpeed] — spec PursuitCore: WalkSpeed 16 / RunSpeed 30 (estandar TD)

                thekit = { -0.2, 16, 6, 30 }, -- [THE KIT · S74] [Offset, WalkSpeed, Jump, RunSpeed] — ficha de PursuitCore: Walkspeed 16 / Runspeed 30
        }, 

        mobileButtons = {
                button1 = { UDim2.new(0.08, 0, 0.173, 0), UDim2.new(0.787, 0, 0.672, 0) },

                button2 = { UDim2.new(0.068, 0, 0.119, 0), UDim2.new(0.861, 0, 0.587, 0) },

                button3 = { UDim2.new(0.068, 0, 0.119, 0), UDim2.new(0.929, 0, 0.632, 0) },

                button4 = { UDim2.new(0.068, 0, 0.119, 0), UDim2.new(0.917, 0, 0.512, 0) },

                button5 = { UDim2.new(0.08, 0, 0.173, 0), UDim2.new(0.787, 0, 0.672, 0) },

                button6 = { UDim2.new(0.08, 0, 0.173, 0), UDim2.new(0.787, 0, 0.672, 0) },

                runButton = { UDim2.new(0.075, 0, 0.12, 0), UDim2.new(0.797, 0, 0.85, 0) },

                pingButton = { UDim2.new(0.063, 0, 0.089, 0), UDim2.new(0.73, 0, 0.89, 0) },

                reviveButton = { UDim2.new(0.18, 0, 0.19, 0), UDim2.new(0.62, 0, 0.75, 0) },

                pickUpHammerButton = { UDim2.new(0.099, 0, 0.173, 0), UDim2.new(0.676, 0, 0.593, 0) },

                cancelButton = { UDim2.new(0.068, 0, 0.119, 0), UDim2.new(0.778, 0, 0.528, 0) }
        },

        crosshairs = {
                cannonCrosshair = { 11673735739, UDim2.new(0.46, 0, 0.43, 0), UDim2.new(0.052, 0, 0.07, 0) },

                hammerThrowCrosshair = { 749187664, UDim2.new(0.474, 0, 0.33, 0), UDim2.new(0.052, 0, 0.07, 0) }, 

                orbCrosshair = { 749187664, UDim2.new(0.474, 0, 0.38, 0), UDim2.new(0.052, 0, 0.07, 0) }
        }, 

        deviceIcons = {
                computer = 12684119225, 
                xbox = 12134033862, 
                playstation = 15038957040, 
                mobile = 7158049199
        }, 

        mobileButtonIcons = { runButton = 9341634922, mainMenu = 11700320743, secondaryMenu = 11700320633 }, 

        abilityPositions = {
                { UDim2.new(0.082, 0, 0.137, 0), UDim2.new(0.8, 0, 0.65, 0) },

                { UDim2.new(0.082, 0, 0.137, 0), UDim2.new(0.73, 0, 0.75, 0) },

                { UDim2.new(0.082, 0, 0.137, 0), UDim2.new(0.87, 0, 0.75, 0) },

                { UDim2.new(0.082, 0, 0.137, 0), UDim2.new(0.73, 0, 0.55, 0) },

                { UDim2.new(0.082, 0, 0.137, 0), UDim2.new(0.87, 0, 0.55, 0) },

                { UDim2.new(0.082, 0, 0.137, 0), UDim2.new(0.8, 0, 0.45, 0) },

                { UDim2.new(0.082, 0, 0.137, 0), UDim2.new(0.83, 0, 0.55, 0) }
        },


        healthbarTextures = {
                healthTexture = "rbxassetid://" .. 18553506074, 
                bloodTexture = "rbxassetid://" .. 18553451084, 
                bleedingTexture = "rbxassetid://" .. 10675092693, 
                shieldTexture = "rbxassetid://" .. 18554710455, 
                staticTexture = {
                        "rbxassetid://" .. 18555099783, 
                        "rbxassetid://" .. 18555099572, 
                        "rbxassetid://" .. 18555099378, 
                        "rbxassetid://" .. 18555099194
                }
        }, 

        speedsBoosts = {
                defaultWalkSpeed = { 10, nil },

                defaultRunningSpeed = { 30, nil },

                sallyTrueRunningSpeed = {
                        33.5, -- Velocidad calculada
                        "sallytrue" -- El tag del personaje
                },

                sonicExeRunningSpeed = { 45, "sonicexe" },

                kolossosRunningSpeed = { 41, "kolossos" },

                tailsdollRunningSpeed = { 43, "tailsdoll" },

                exeMinionRunningSpeed = { 39, "exe" },

                shotRunningSpeed = { 34, "shot" },

                ringBoostedRunningSpeed = { 37, "hallucinating" },

                creamBoostedRunningSpeed = { 52, "speedBoostEnabled" },

                boostedRunningSpeed = { 38, "boostedSpeedEnabled" },

                -- [NUEVO] SPELL THIEF VELOCIDADES
                thiefSpeedPhase1 = { 52, "thiefSpeedPhase1" },
                thiefSpeedPhase2 = { 38, "thiefSpeedPhase2" },

                eggmanJetpackRunningSpeed = { 104, "eggmanJetpackBoost" }, -- [NUEVO] ¡Velocidad absurda para Eggman!

                glideRunningSpeed = { 42, "gliding" },

                speedRadiusBoostRunningSpeed = { 38, "speedRadiusBoost" },

                speedRadiusRunningSpeed = { 35, "speedRadius" },

                chargedHeatWaveRunningSpeed = { 36, "heatWaveCharged" },

                shieldBoostedRunningSpeed = { 40, "shieldBoost" },

                revivedRunningSpeed = { 53, "revivedBoost" },

                invisibleRunningSpeed = { 87, "invisible" },

                bleedoutRunningSpeed = { 20, "slashBleedout" },

                blockingRunningSpeed = { 22, "blocking" },

                chargingCannonRunningSpeed = { 23, "chargingCannon" },

                teammateBoost = { 38, "teammateBoost" },

                underwaterRunningSpeed = { 22, nil },

                amyDropDashRunningSpeed = { 65, "dropDashing" },
                
                ringBladeRunningSpeed = { 175, "ringBlade" },

                -- [DANTE · S58] Pasiva de velocidad de Dante con el sistema de speedBoosts
                -- (no se toca el WalkSpeed): +5% al correr (31.5) y +10% en Last Man
                -- Standing (33). Los tags los pone Server/game/abilities/dante.luau y
                -- estan registrados en animator/movement.luau (buffTags).
                dantePassiveRunningSpeed = { 31.5, "dantePassive" },
                dantePassiveLMSRunningSpeed = { 33, "dantePassiveLMS" }
        },

        characterIcons = {
                sonicexe = { 73545495297148, 73545495297148, 73545495297148, 73545495297148 },

                kolossos = { 120373039490193, 120373039490193, 120373039490193, 120373039490193 },

                tailsdoll = { 107188137114260, 107188137114260, 107188137114260, 107188137114260 },

                tails = { 135443303437470, 129767711526628, 98115320402128, 91287380448137 },

                knuckles = { 125998695368388, 136140445235394, 93839510913151, 114739594021785 },

                eggman = { 80963954050847, 90892332446541, 113322426589465, 91361089551772 },

                amy = { 96663607263210, 104403443600670, 134980833028385, 90712541285728 },

                cream = { 121164836394814, 84081469216424, 109961984064920, 116892520272187 },

                sally = { 132270169506652, 89776928421990, 77436716531210, 119693913286935 },

                sallytrue = { 132270169506652, 89776928421990, 77436716531210, 119693913286935 },

                shadow = { 121038768819549, 131889283690852, 96069652556611, 84771875865624 },

                rouge = { 82794520043674, 134233749151546, 89819260418960, 85024559191569 },

                metalsonic = { 127363649331196, 103149866224226, 96017637302930, 122193025023102 },

                silver = { 74279188611645, 99611763913265, 97569818504823, 88733769710538 },

                blaze = { 98174839233292, 75151168249720, 83956185452902, 125270754137520 },

                sonic = { 73545495297148, 73545495297148, 73545495297148, 73545495297148 },

                vanilla = { 121164836394814, 84081469216424, 109961984064920, 116892520272187 },

                fiona = { 82794520043674, 134233749151546, 89819260418960, 85024559191569 }, -- Usa iconos de Rouge (placeholder)

                maria = { 96663607263210, 104403443600670, 134980833028385, 90712541285728 }, -- Usa iconos de Amy (placeholder)

                whisper = { 74279188611645, 99611763913265, 97569818504823, 88733769710538 }, -- Usa iconos de Silver (placeholder)

                tangle = { 74279188611645, 99611763913265, 97569818504823, 88733769710538 }, -- Usa iconos de Silver (placeholder)

                amylegacy = { 96663607263210, 104403443600670, 134980833028385, 90712541285728 },

                amyrosefrontier = { 96663607263210, 104403443600670, 134980833028385, 90712541285728 },

                amyspectr = { 96663607263210, 104403443600670, 134980833028385, 90712541285728 }, -- Usa iconos de Amy (placeholder)

                sallyspect = { 132270169506652, 89776928421990, 77436716531210, 119693913286935 }, 
                
        lilac = { 121038768819549, 131889283690852, 96069652556611, 84771875865624 }, -- Usa iconos de Shadow (placeholder)

                dante = { 84006223734377, 84006223734377, 84006223734377, 139801292171740 }, -- [DANTE] retrato de PursuitCore (4 = en persecucion); tamaño en characterIconStats

                -- [THE KIT · S74] retrato e icono de peligro ORIGINALES de PursuitCore (atributos
                -- CharacterIcon / DangerIcon del modelo). Si no se ven (asset privado), sube los tuyos.
                thekit = { 75987375243384, 75987375243384, 75987375243384, 88018298308517 },
        }, 

        characterIconStats = {
                tails = { UDim2.new(0.366, 0, 1.626, 0), UDim2.new(-0.12, 0, -0.646, 0) },

                knuckles = { UDim2.new(0.402, 0, 1.651, 0), UDim2.new(-0.125, 0, -0.672, 0) },

                eggman = { UDim2.new(0.532, 0, 1.885, 0), UDim2.new(-0.187, 0, -0.949, 0) },

                amy = { UDim2.new(0.384, 0, 1.736, 0), UDim2.new(-0.13, 0, -0.782, 0) },

                cream = { UDim2.new(0.392, 0, 1.788, 0), UDim2.new(-0.14, 0, -0.85, 0) },

                sally = { UDim2.new(0.395, 0, 1.771, 0), UDim2.new(-0.125, 0, -0.756, 0) },

                sallytrue = { UDim2.new(0.395, 0, 1.771, 0), UDim2.new(-0.125, 0, -0.756, 0) },

                shadow = { UDim2.new(0.452, 0, 2.199, 0), UDim2.new(-0.14, 0, -1.097, 0) },

                rouge = { UDim2.new(0.381, 0, 1.8, 0), UDim2.new(-0.11, 0, -0.8, 0) },

                metalsonic = { UDim2.new(0.408, 0, 1.916, 0), UDim2.new(-0.12, 0, -0.958, 0) },

                silver = { UDim2.new(0.453, 0, 1.987, 0), UDim2.new(-0.17, 0, -0.976, 0) },

                blaze = { UDim2.new(0.432, 0, 1.95, 0), UDim2.new(-0.13, 0, -0.949, 0) },

                sonic = { UDim2.new(0.384, 0, 1.736, 0), UDim2.new(-0.13, 0, -0.782, 0) },

                vanilla = { UDim2.new(0.392, 0, 1.788, 0), UDim2.new(-0.14, 0, -0.85, 0) },

                fiona = { UDim2.new(0.381, 0, 1.8, 0), UDim2.new(-0.11, 0, -0.8, 0) }, -- Usa stats de Rouge (placeholder)

                maria = { UDim2.new(0.384, 0, 1.736, 0), UDim2.new(-0.13, 0, -0.782, 0) }, -- Usa stats de Amy (placeholder)

                whisper = { UDim2.new(0.453, 0, 1.987, 0), UDim2.new(-0.17, 0, -0.976, 0) }, -- Usa stats de Silver (placeholder)

                tangle = { UDim2.new(0.453, 0, 1.987, 0), UDim2.new(-0.17, 0, -0.976, 0) }, -- Usa stats de Silver (placeholder)

                amylegacy = { UDim2.new(0.384, 0, 1.736, 0), UDim2.new(-0.13, 0, -0.782, 0) },

                amyrosefrontier = { UDim2.new(0.384, 0, 1.736, 0), UDim2.new(-0.13, 0, -0.782, 0) },

                amyspectr = { UDim2.new(0.384, 0, 1.736, 0), UDim2.new(-0.13, 0, -0.782, 0) }, -- Usa stats de Amy (placeholder)

                sallyspect = { UDim2.new(0.395, 0, 1.771, 0), UDim2.new(-0.125, 0, -0.756, 0) },
                
                lilac = { UDim2.new(0.452, 0, 2.199, 0), UDim2.new(-0.14, 0, -1.097, 0) },

                -- [DANTE · S72/S73] retrato propio (imagen cuadrada y opaca): cuadrado de 1.15 x alto de la
                -- barra (al 66 % del tamano que tenia con los stats de Amy). S73: bajado para que abarque
                -- la barra de arriba a abajo (el marco incluye la zona del nombre por encima de la barra;
                -- con la posicion de Amy quedaba cortado por el borde superior de la pantalla).
                dante = { UDim2.new(0.364, 0, 1.26, 0), UDim2.new(-0.195, 0, -0.065, 0) },

                -- [THE KIT · S74] mismo retrato cuadrado que Dante (ajusta aqui si el retrato se ve grande/corto)
                thekit = { UDim2.new(0.364, 0, 1.26, 0), UDim2.new(-0.195, 0, -0.065, 0) },
        },

        gameOverIconStats = {
                sonicexe = { UDim2.new(0.087, 0, 2.915, 0), UDim2.new(-0.073, 0, -1.748, 0) },

                kolossos = { UDim2.new(0.083, 0, 3.015, 0), UDim2.new(-0.07, 0, -1.818, 0) },

                tailsdoll = { UDim2.new(0.083, 0, 2.779, 0), UDim2.new(-0.073, 0, -1.818, 0) },

                tails = { UDim2.new(0.075, 0, 2.564, 0), UDim2.new(-0.073, 0, -1.397, 0) },

                knuckles = { UDim2.new(0.079, 0, 2.577, 0), UDim2.new(-0.075, 0, -1.4, 0) },

                eggman = { UDim2.new(0.096, 0, 2.97, 0), UDim2.new(-0.085, 0, -1.806, 0) },

                amy = { UDim2.new(0.077, 0, 2.754, 0), UDim2.new(-0.075, 0, -1.543, 0) },

                cream = { UDim2.new(0.083, 0, 2.745, 0), UDim2.new(-0.081, 0, -1.545, 0) },

                sally = { UDim2.new(0.081, 0, 2.754, 0), UDim2.new(-0.076, 0, -1.255, 0) },

                sallytrue = { UDim2.new(0.081, 0, 2.754, 0), UDim2.new(-0.076, 0, -1.255, 0) },

                shadow = { UDim2.new(0.092, 0, 3.123, 0), UDim2.new(-0.078, 0, -1.926, 0) },

                rouge = { UDim2.new(0.082, 0, 2.556, 0), UDim2.new(-0.079, 0, -1.363, 0) },

                metalsonic = { UDim2.new(0.082, 0, 2.775, 0), UDim2.new(-0.074, 0, -1.578, 0) },

                silver = { UDim2.new(0.087, 0, 3.122, 0), UDim2.new(-0.083, 0, -1.952, 0) },

                blaze = { UDim2.new(0.085, 0, 3.012, 0), UDim2.new(-0.074, 0, -1.663, 0) },

                amylegacy = { UDim2.new(0.077, 0, 2.754, 0), UDim2.new(-0.075, 0, -1.543, 0) },

                amyrosefrontier = { UDim2.new(0.077, 0, 2.754, 0), UDim2.new(-0.075, 0, -1.543, 0) },

                fiona = { UDim2.new(0.082, 0, 2.556, 0), UDim2.new(-0.079, 0, -1.363, 0) }, -- Mismos stats que Rouge (placeholder)

                whisper = { UDim2.new(0.087, 0, 3.122, 0), UDim2.new(-0.083, 0, -1.952, 0) }, -- Usa stats de Silver (placeholder)

                tangle = { UDim2.new(0.087, 0, 3.122, 0), UDim2.new(-0.083, 0, -1.952, 0) }, -- Usa stats de Silver (placeholder)

                amyspectr = { UDim2.new(0.077, 0, 2.754, 0), UDim2.new(-0.075, 0, -1.543, 0) }, -- Usa stats de Amy (placeholder)

                sallyspect = { UDim2.new(0.081, 0, 2.754, 0), UDim2.new(-0.076, 0, -1.255, 0) },
                
        lilac = { UDim2.new(0.092, 0, 3.123, 0), UDim2.new(-0.078, 0, -1.926, 0) },

                -- [DANTE · S72] mismo retrato al 66 % (vease characterIconStats)
                dante = { UDim2.new(0.051, 0, 1.82, 0), UDim2.new(-0.062, 0, -1.076, 0) },

                -- [THE KIT · S74] mismo retrato que Dante
                thekit = { UDim2.new(0.051, 0, 1.82, 0), UDim2.new(-0.062, 0, -1.076, 0) },
        },


        playerListIconStats = {
                sonicexe = { UDim2.new(0.21, 0, 2.25, 0), UDim2.new(-0.2, 0, -1.066, 0) },

                kolossos = { UDim2.new(0.218, 0, 2.25, 0), UDim2.new(-0.2, 0, -1.066, 0) },

                tailsdoll = { UDim2.new(0.213, 0, 2.535, 0), UDim2.new(-0.2, 0, -1.351, 0) },

                tails = { UDim2.new(0.19, 0, 2.236, 0), UDim2.new(-0.203, 0, -1.052, 0) },

                knuckles = { UDim2.new(0.2, 0, 2.302, 0), UDim2.new(-0.208, 0, -1.086, 0) },

                eggman = { UDim2.new(0.25, 0, 2.269, 0), UDim2.new(-0.234, 0, -1.2, 0) },

                amy = { UDim2.new(0.19, 0, 2.216, 0), UDim2.new(-0.208, 0, -1.032, 0) },

                cream = { UDim2.new(0.19, 0, 2.216, 0), UDim2.new(-0.211, 0, -1.097, 0) },

                sally = { UDim2.new(0.192, 0, 2.1, 0), UDim2.new(-0.2, 0, -0.893, 0) },

                sallytrue = { UDim2.new(0.192, 0, 2.1, 0), UDim2.new(-0.2, 0, -0.893, 0) },

                shadow = { UDim2.new(0.235, 0, 2.45, 0), UDim2.new(-0.215, 0, -1.415, 0) },

                rouge = { UDim2.new(0.19, 0, 2.086, 0), UDim2.new(-0.205, 0, -0.95, 0) },

                metalsonic = { UDim2.new(0.207, 0, 2.216, 0), UDim2.new(-0.196, 0, -1.031, 0) },

                silver = { UDim2.new(0.242, 0, 2.281, 0), UDim2.new(-0.225, 0, -1.034, 0) },

                blaze = { UDim2.new(0.21, 0, 2.57, 0), UDim2.new(-0.19, 0, -1.3, 0) },

                vanilla = { UDim2.new(0.19, 0, 2.216, 0), UDim2.new(-0.211, 0, -1.097, 0) }, -- < AÑADIDO

                fiona = { UDim2.new(0.19, 0, 2.086, 0), UDim2.new(-0.205, 0, -0.95, 0) }, -- Usa stats de Rouge (placeholder)

                whisper = { UDim2.new(0.242, 0, 2.281, 0), UDim2.new(-0.225, 0, -1.034, 0) }, -- Usa stats de Silver (placeholder)

                tangle = { UDim2.new(0.242, 0, 2.281, 0), UDim2.new(-0.225, 0, -1.034, 0) }, -- Usa stats de Silver (placeholder)

                amyspectr = { UDim2.new(0.19, 0, 2.216, 0), UDim2.new(-0.208, 0, -1.032, 0) }, -- Usa stats de Amy (placeholder)

                sallyspect = { UDim2.new(0.192, 0, 2.1, 0), UDim2.new(-0.2, 0, -0.893, 0) }, 
                
        lilac = { UDim2.new(0.235, 0, 2.45, 0), UDim2.new(-0.215, 0, -1.415, 0) },

                amylegacy = { UDim2.new(0.19, 0, 2.216, 0), UDim2.new(-0.208, 0, -1.032, 0) },

                amyrosefrontier = { UDim2.new(0.19, 0, 2.216, 0), UDim2.new(-0.208, 0, -1.032, 0) },

                -- [DANTE · S72] lista de jugadores / aliados: cuadrado de 1.25 x alto de la fila (antes 2.216)
                dante = { UDim2.new(0.107, 0, 1.25, 0), UDim2.new(-0.166, 0, -0.549, 0) },

                -- [THE KIT · S74] mismo retrato que Dante
                thekit = { UDim2.new(0.107, 0, 1.25, 0), UDim2.new(-0.166, 0, -0.549, 0) },
        }, 

        bindIcons = {
                A = 131525865843912, 
                D = 123799767492718, 
                F = 6739129672, 
                E = 6752410106, 
                Q = 8247310362, 
                X = 8185176875, 
                C = 7711380035, 
                R = 7396666952, 

                click = 8141424168, 
                space = 7112740735, 
                one = 18596566172, 
                two = 18596605975, 
                three = 18596565869, 

                ButtonX = 3202649519, 
                ButtonB = 3202649268, 
                ButtonY = 3202649863, 
                ButtonA = 3202648971, 
                ButtonRB = 2295308077, 
                ButtonRT = 429501338, 
                ButtonLB = 429501340, 
                ButtonLT = 429501325, 

                DpadUp = 13352968794, 
                DpadRight = 13352970498, 
                DpadLeft = 13352966960, 
                DpadDown = 13352965240, 

                ButtonCross = 92374498057553, 
                ButtonSquare = 119203530816452, 
                ButtonTriangle = 82442394387195, 
                ButtonCircle = 107227619173148, 

                ButtonL1 = 111608151375077, 
                ButtonL2 = 122131601144216, 
                ButtonR1 = 87750964514073, 
                ButtonR2 = 113919498971493
        }, 

        soundtracks = {
                lobby = { 140612541652710, 1.5, 1 },

                hill = { 129188728643915, 1.5, 1 },

                hill_selection = { 126758567600676, 1.5, 1 },

                hill_escape = { 82848770606650, 2.6, 1 },

                ["you can't run"] = { 95268819904587, 1.8, 1 },

                ["you can't run_selection"] = { 100050995900663, 0.8, 1 },

                ["you can't run_escape"] = { 78255489504353, 1.5, 1 },

                ["hide and seek"] = { 91571948463363, 2, 1 },

                ["hide and seek_selection"] = { 129992571820211, 1.9, 1 },

                ["hide and seek_escape"] = { 78489641063753, 1.5, 1 },

                ["hide and seek act 2"] = { 115808535439088, 1.5, 1 },

                ["hide and seek act 2_selection"] = { 97725391030336, 1.7, 1 },

                ["hide and seek act 2_escape"] = { 103112110071764, 2, 1 },

                ["..."] = { 116193799372945, 2.33, 1 },

                ["..._selection"] = { 135669409865611, 1.5, 1 },

                ["..._escape"] = { 138396289501603, 1.8, 1 },

                -- [X CASTLE] Musica copiada de "..." (pedido de la duena: igual por
                -- ahora). Cuando tenga musica propia, cambiar solo el ID de cada linea.
                ["x's castle"] = { 116193799372945, 2.33, 1 },

                ["x's castle_selection"] = { 135669409865611, 1.5, 1 },

                ["x's castle_escape"] = { 138396289501603, 1.8, 1 },

                -- [SERIE 1.0] Musica = la de su mapa base (misma experiencia
                -- sonora que la version actual, pedido de la duena). Cuando
                -- tengan musica propia, cambiar solo el ID de cada linea.
                ["kind and fair 1.0"] = { 75766876675717, 2.5, 1 },

                ["kind and fair 1.0_selection"] = { 84174937856798, 1.6, 1 },

                ["kind and fair 1.0_escape"] = { 139435224820175, 2.3, 1 },

                ["hill 1.0"] = { 129188728643915, 1.5, 1 },

                ["hill 1.0_selection"] = { 126758567600676, 1.5, 1 },

                ["hill 1.0_escape"] = { 82848770606650, 2.6, 1 },

                ["you can't run 1.0"] = { 95268819904587, 1.8, 1 },

                ["you can't run 1.0_selection"] = { 100050995900663, 0.8, 1 },

                ["you can't run 1.0_escape"] = { 78255489504353, 1.5, 1 },

                ["hide and seek 1.0"] = { 91571948463363, 2, 1 },

                ["hide and seek 1.0_selection"] = { 129992571820211, 1.9, 1 },

                ["hide and seek 1.0_escape"] = { 78489641063753, 1.5, 1 },

                ["hide and seek act 2 1.0"] = { 115808535439088, 1.5, 1 },

                ["hide and seek act 2 1.0_selection"] = { 97725391030336, 1.7, 1 },

                ["hide and seek act 2 1.0_escape"] = { 103112110071764, 2, 1 },

                -- [MAPAS OM: YCR + Green HillV0.1] Musica ORIGINAL de cada mapa
                -- OM (sacada de su ModuleScript INFO: Theme y Final80). La de
                -- seleccion se toma prestada de su mapa base mientras no tengan
                -- propia. Formato: { ID, VOLUMEN, VELOCIDAD }.
                -- YCR (You Can't Run OM): Theme vol 0.5 / Final80 vol 1.75.
                ["YCR"] = { 104635517725559, 0.5, 1 },

                ["YCR_selection"] = { 100050995900663, 0.8, 1 },

                ["YCR_escape"] = { 108706253001796, 1.75, 1 },

                -- Green HillV0.1 (la version despejada): Theme vol 1.5 /
                -- Final80 vol 3.5 (asi de fuerte era en el OM original; si
                -- suena demasiado, baja el 3.5 a gusto).
                ["Green HillV0.1"] = { 99830489409590, 1.5, 1 },

                ["Green HillV0.1_selection"] = { 126758567600676, 1.5, 1 },

                ["Green HillV0.1_escape"] = { 77776116790677, 3.5, 1 },

                ["kind and fair"] = { 75766876675717, 2.5, 1 },

                ["kind and fair_selection"] = { 84174937856798, 1.6, 1 },

                ["kind and fair_escape"] = { 139435224820175, 2.3, 1 },

                base = { 131934565798200, 1.8, 1 },

                base_selection = { 99226202770815, 1.5, 1 },

                base_escape = { 114187123765924, 2, 1 },

                ["not perfect"] = { 106437005078441, 1.5, 1.1 },

                ["not perfect_selection"] = { 75643480947409, 1.5, 1 },

                ["not perfect_escape"] = { 137069057074623, 2.5, 1 },

                ["mystic cave"] = { 115808535439088, 1.5, 1 },

                ["mystic cave_selection"] = { 97725391030336, 1.7, 1 },

                ["mystic cave_escape"] = { 103112110071764, 2, 1 },

                ["not perfect OM"] = { 106437005078441, 1.5, 1.1 },

                ["not perfect OM_selection"] = { 75643480947409, 1.5, 1 },

                ["not perfect OM_escape"] = { 72438993257123, 2.5, 1 },

                ["act 9"] = { 75240578357659, 1.5, 1.1 },

                ["act 9_selection"] = { 139127911117050, 1.5, 1 },

                ["act 9_escape"] = { 107736428480238, 2.5, 1 },

                ["test zone"] = { 74721761835744, 1, 1 },

                ["test zone_selection"] = { 72030887255886, 1, 1 },

                ["test zone_escape"] = { 104167031666705, 2, 1 },

                lab = { 105552973951745, 2.5, 1 },

                ["stage collapse"] = { 117794073361910, 1.5, 1.0 },

                ["not perfect stage 2"] = { 116215412831656, 1.5, 0.9 },

                ["GlassHouses"] = { 71812095856604, 1.5, 1 }, -- Cambia el '0' por el ID de la música normal

                ["GlassHouses_selection"] = { 135669409865611, 1.5, 1 }, -- Cambia el '0' por el ID de selección

                ["GlassHouses_escape"] = { 72438993257123, 1.5, 1 }, -- Cambia el '0' por el ID de escape

                ["UndergroundWar"] = { 119134137752747, 1.5, 1 }, -- Cambia el '0' por el ID de la música normal

                ["UndergroundWar_selection"] = { 97725391030336, 1.5, 1 }, -- Cambia el '0' por el ID de selección

                ["UndergroundWar_escape"] = { 78255489504353, 1.5, 1 }, -- Cambia el '0' por el ID de escape

                ["DeadReception"] = { 70594913072446, 1.5, 1 }, -- Cambia el '0' por el ID de la música normal

                ["DeadReception_selection"] = { 97725391030336, 1.5, 1 }, -- Cambia el '0' por el ID de selección

                ["DeadReception_escape"] = { 72438993257123, 1.5, 1 }, -- Cambia el '0' por el ID de escape

                ["UltimateAssassinGrounds"] = { 96202206630646, 1.5, 1 }, -- Cambia el '0' por el ID de la música normal

                ["UltimateAssassinGrounds_selection"] = { 97725391030336, 1.5, 1 }, -- Cambia el '0' por el ID de selección

                ["UltimateAssassinGrounds_escape"] = { 114187123765924, 1.5, 1 }, -- Cambia el '0' por el ID de escape

                continue = { 80818355941329, 1.5, 1 },

                downed = { 135623864015941, 1, 1 },

                hallucinating = { 5505890439, 1.5, 1 },

                solo_selection = { 75153286266580, 2.5, 1 },

                solo = { 94651939998463, 3, 1 },

                ["kind and fair_blackout"] = { 129696995888857, 0.8, 1 },

                ["..._2"] = { 71578944018239, 1, 1 },

                grabbed = { 115920536990693, 1.2, 1 },

                grabbed_stage_2 = { 104760602896098, 1.2, 1 },

                grabbed_stage_3 = { 124205044764808, 1.2, 1 },

                teamVsTeam = { 116817389910910, 2, 1 },

                teamVsTeam_ending = { 89785582679038, 2, 1 },

                doubleTrouble = { 72434190574364, 1.5, 1 },

                doubleTrouble_ending = { 139134187829731, 2, 1 },

                worst_ending = { 75391857158568, 2.3, 1 },

                solo_ending = { 109016828132057, 2.5, 1 },

                duo_ending = { 77496647539783, 2.5, 1 },

                standard_ending = { 120239993713209, 2.3, 1 },

                good_ending = { 121114998909205, 2.5, 1 },

                exe_left_ending = { 80126452873930, 2.3, 1 }
        },

        abilityAnimations = {
                -- sonic.exe
                sonicExeAttack = 90539283267631, 
                sonicExeLaugh = 115823399223215, 
                sonicExeTeleport = 130390977008468, 
                sonicExeSpindash = 79108798189399, 
                sonicExeChargeChoke = 134938414345603, -- Animación del dash (puedes usar la carga de Kolossos o Spindash)

                -- kolossos
                kolossosCharge = 81458745545807, 
                kolossosBlock = 111029729162534, 
                kolossosBlockUsed = 132911637384969, 
                kolossosChargeHit = 133270546840690, 
                kolossosStop = 105994719842552, 
                kolossosGrab = 91632398701157, 
                kolossosGrabbing = 80849537624624, 
                kolossosEggmanGrabbing = 108031449998911, 
                kolossosGrabbingPunch = 99056015532433, 
                kolossosEggmanGrabPunch = 140087349879804, 
                kolossosGrabPunch = 99056015532433, 

                -- tails doll
                tailsDollFly = 134938414345603, 
                tailsDollSlash = 122980986344285, 

                -- tails
                tailsGlide = 113104655422871, 
                tailsGlideUpwards = 113104655422871, 
                tailsCannonIdle = 106158960548975, 
                tailsCannonCharge = 122870960036349, 
                tailsCannonShoot = 113687437929231, 
                tailsCannonAim = 106158960548975, 

                -- knuckles
                knucklesPunch = 140148655270929, 
                knucklesBlock = 80573903590301,
                knucklesBlockUsed = 80350488309660,

                -- eggman
                eggmanJetpackCharge = 90869204522496, 
                eggmanJetpack = 101004718470090, 
                eggmanPlaceTurret = 97260524210034, 
                eggmanRepair = 130063784388949, 
                eggmanRepairing = 72765375084044, 

                -- amy
                amyHammerAttack = 127944515252372, 
                amyHammerSpin = 70713268759202, 
                amyHammerThrowLoop = 131010471105788, 
                amyHammerThrow = 85222892560224, 
                amyRoll = 73806661393887, 
                amyDropDash = 79108798189399,

                -- amyspectr
                amySpectrHammerAttack = 128611446098516,
                amySpectrHammerSpin = 83947392262225,
                amySpectrHammerThrow = 74447843858399,
                amySpectrHammerThrowLoop = 74447843858399,

                -- amylegacy (TD 1.0): animaciones propias de Legacy. La
                -- intercepcion de requestAsset las aplica solas cuando el
                -- personaje tiene el tag "amylegacy" (con 0 se usa la de Amy).
                amylegacyHammerAttack = 116435160993543,  -- "hammer attack animation 1.0" (el golpe, tecla F) - YA PEGADO POR LA DUENA
                amylegacyHammerSpin = 0,       -- opcional: giro (E)
                amylegacyHammerThrow = 0,      -- opcional: lanzamiento (Q) - sin disenar todavia
                amylegacyHammerThrowLoop = 0,  -- opcional: "amy hammer loop 1.0"
                amylegacyRoll = 116317126221072, -- [TEMPORAL] roll 1.0 de Sally (rig 1.0, pedido de la duena): el rodar-al-caer (roll-land) de Legacy ya NO usa la de Amy; la de Sally se activa desde animator/init.luau al 120% (speed 1.2). Reserva por si algun dia se cablea la habilidad E de rodar.

                -- cream
                creamHeal = 121571036902187, 
                creamBoosted = 87795442297503, 

                -- sally
                sallyShield = 74899918533887, 


                -- sallyspect
                sallyspectShield = 11112672063,
                sallyspectShieldShare = 13400930988,
                sallyspectShieldSwitch = 116253929575289,

                -- shadow
                shadowBoost = 106413763763934, 
                shadowBoostLanding = 78598967364238, 
                shadowBoostLanded = 123297577549073, 

                -- rouge
                rougeSensor = 93806040396901, 
                rougeSlide = 74724798968535, 
                rougeSlideUp = 135149933212002, 
                rougeFlashbang = 110061769731337, 

                -- metal
                metalsonicPush = 115727097178990, 
                metalSonicGrapple = 116227798428553, 
                metalSonicGrappleIdle = 100358500084731,

                -- silver
                silverHoldingOrb = 123526414423579, 
                silverOrbThrow = 88320792199107, 
                silverBarrier = 91470690464447, 
                silverSpeedRadius = 131388352179374, 

                -- blaze
                blazeFireTornado = 94528330514080, 
                blazeFireTornadoCharge = 81850814149562, 
                blazeHeatWave = 125567366086887, 

                -- vanilla (Usando IDs de Kolossos)
                vanillaGrab = 91632398701157, 
                vanillaGrabbing = 80849537624624, 
                vanillaGrabPunch = 99056015532433,

        }, 

        abilityIcons = {
                -- ui
                run = 9341634922, 
                downed = 11213118676, 
                revive = 11216125120, 
                ping = 15039423524, 

                -- sonic.exe
                sonicExeAttack = 11112471440, 
                sonicExeInvisibility = 11112493182, 
                sonicExeDecoy = 11112534867, 
                sonicExeLaugh = 11112559480, 
                sonicExeTeleport = 17245160535, 
                sonicExeSpindash = 18426815197, 
                sonicExeChargeChoke = 17182868725, 

                -- kolossos
                kolossosGrab = 11112462748, 
                kolossosCharge = 17182868725, 
                kolossosIndicator = 13336455957, 

                -- tails doll
                tailsDollSlash = 139866730925693, 
                tailsDollFly = 101446657645120, 
                tailsDollTrap = 105434158233011, 

                -- tails
                tailsGlide = 11112378242, 
                tailsFly = 14984825857, 
                tailsArmCannon = 11112394959, 
                tailsArmCannonShoot = 11120880672, 
                tailsCannonSwitch = 17080258398, 

                -- knuckles
                knucklesPunch = 11112471440, 
                knucklesBlock = 12896808037, 

                -- eggman
                eggmanTurret = 118050132382870, 
                eggmanJetpack = 12896623703, 
                eggmanZapper = 110764033166108, 

                -- amy
                amyHammerAttack = 11147432403, 
                amyHammerSpin = 97309815504329, 
                amyHammerThrow = 11112324255, 
                amyPickUpHammer = 11352989500, 
                amyRoll = 12332311481, 
                amyDropDash = 18426815197,
                amySpeedBoost = 96952901349037,

                -- cream
                creamSpeedBoost = 11112625709, 
                creamOverheal = 13841100489, 

                -- sally
                sallyShield = 11112672063, 
                sallyShieldShare = 13400930988, 
                sallyShieldSwitch = 116253929575289, 
                slashCounter = 11112462748,
                ringBlade = 11112462748,

                -- shadow
                shadowHomingAttack = 18520250528, 
                shadowBoost = 18520324476, 

                -- rouge
                rougeSlide = 11133717709, 
                rougeSensors = 11131994651, 
                rougeFlashbang = 16652740464, 
                rougeRemoteTrap = 119392146848682, 

                -- metal sonic
                metalsonicGrapple = 18207109514, 
                metalsonicPush = 18207109317, 
                metalSonicSelfDestruct = 95555584993626, 

                -- silver
                silverSpeedRadius = 18927463215, 
                silverOrb = 18927463351, 
                silverBarrier = 18927463663, 

                -- blaze
                blazeFireTornado = 18927463561, 
                blazeHeatWave = 134171392550921, 
                blazeHeatWaveCharged = 18927463439,

                -- sonic
                sonicDropDash = 18426815197, -- Mismo icono que Amy DropDash
                sonicPeelOut = 18520324476,   -- Mismo icono que Shadow Boost (temporal)

                -- vanilla
                vanillaGrab = 11112462748,
                
                -- dante (port PursuitCore · S54): iconos ORIGINALES de su juego. Si no se
                -- ven (asset privado), sube los tuyos y cambia la id.
                danteQuickSwing = 93128054651045,
                danteWingbeat = 13456497554,

                -- thekit (port PursuitCore · S74): iconos ORIGINALES de su juego (Stats.Icon de cada
                -- movimiento). Si no se ven (asset privado), sube los tuyos y cambia la id.
                thekitPistol = 103358458453990,
                thekitChargeUp = 140710221632095,
                -- [S76 · SAVE & LOAD] icono PROVISIONAL de la habilidad beta (PursuitCore no lo trae):
                -- se reutiliza el de creamHeal. Cambia aqui el id cuando tengas el icono propio.
                thekitSave = 121571036902187
                
                
        }, 

        animations = {
                sonicexe = {
                        idle = { 85980732166306, 86638609114707, 86638609114707 },

                        walk = { 126134340631632, 87315063525940, 87315063525940 },

                        run = { 81711487756050, 71046272982797, 71046272982797, 71046272982797 },

                        jump = { 97746915978877 },

                        fall = { 122287469023726 },

                        land = { 123297577549073 },

                        grabbed = { 104708347226899 },

                        downed = { 119684536606642, 78205648058242 },

                        dead = { 122818531758448 },

                        stunned = { 80350488309660 },

                        hallucinating = { 75783412643676 }
                },

                kolossos = {
                        idle = { 71771493090359, 114271207374648, 114271207374648 },

                        walk = { 99289213385465, 87315063525940, 87315063525940 },

                        run = { 126133735882024, 92592178067931, 92592178067931, 92592178067931 },

                        jump = { 77072708526177 },

                        fall = { 104358955716236 },

                        land = { 123297577549073 },

                        grabbed = { 104708347226899 },

                        downed = { 119684536606642, 78205648058242 },

                        dead = { 122818531758448 },

                        stunned = { 80350488309660 },

                        hallucinating = { 75783412643676 }
                },

                tailsdoll = {
                        idle = { 80822543527802, 80822543527802, 80822543527802 },

                        walk = { 138688021494399, 87315063525940, 87315063525940 },

                        run = { 70557785245018, 92592178067931, 92592178067931, 92592178067931 },

                        jump = { 86753306166236 },

                        fall = { 84456014155585 },

                        land = { 123297577549073 },

                        grabbed = { 104708347226899 },

                        downed = { 119684536606642, 78205648058242 },

                        dead = { 122818531758448 },

                        stunned = { 80350488309660 },

                        hallucinating = { 75783412643676 }
                },

                tails = {
                        idle = { 81219909550348, 99775459012525, 99775459012525 },

                        walk = { 102048608368286, 130942455984310, 130942455984310 },

                        run = { 133858504619732, 128013124992093, 133858504619732, 133858504619732 },

                        jump = { 104725488341298 },

                        fall = { 128080596905385 },

                        land = { 123297577549073 },

                        grabbed = { 104708347226899 },

                        downed = { 108050501438907, 131381951106971 },

                        dead = { 103130952337261 },

                        stunned = { 80350488309660 },

                        hallucinating = { 85108531548148 }
                },

                knuckles = {
                        idle = { 103647744244151, 71605040152626, 71605040152626 },

                        walk = { 117521920765624, 107238353818398, 107238353818398 },

                        run = { 101308935415599, 119732985772914, 101308935415599, 101308935415599 },

                        jump = { 130411869114245 },

                        fall = { 135773513465179 },

                        land = { 123297577549073 },

                        grabbed = { 104708347226899 },

                        downed = { 124926767263072, 136016014995959 },

                        dead = { 130379625341846 },

                        stunned = { 80350488309660 },

                        hallucinating = { 118554929563436 }
                },

                eggman = {
                        idle = { 103818332083517, 102879745872432, 102879745872432 },

                        walk = { 122995264653576, 82310159437053, 82310159437053 },

                        run = { 137119901251160, 88425891841310, 111472575818267, 111472575818267 },

                        jump = { 103857736454957 },

                        fall = { 86677471767554 },

                        land = { 123297577549073 },

                        grabbed = { 104708347226899 },

                        downed = { 102255168612297, 131802488193928 },

                        dead = { 89040741256517 },

                        stunned = { 80350488309660 },

                        hallucinating = { 131345060719523 }
                },

                amy = {
                        idle = { 130476282411836, 73823119795187, 73823119795187 },

                        walk = { 89262667362785, 111502073662135, 111502073662135 },

                        run = { 85448396764693, 118502482099031, 78045595863015, 78045595863015 },

                        jump = { 73683682758139 },

                        fall = { 114909988641593 },

                        land = { 123297577549073 },

                        grabbed = { 104708347226899 },

                        downed = { 78104687161726, 79823457469161 },

                        dead = { 70406970438051 },

                        stunned = { 80350488309660 },

                        hallucinating = { 114083895386686 }
                },

                amyrosefrontier = {
                        idle = { 139051309245837, 73823119795187, 73823119795187 },
                        walk = { 89262667362785, 111502073662135, 111502073662135 },
                        run = { 85448396764693, 118502482099031, 78045595863015, 78045595863015 },
                        jump = { 73683682758139 },
                        fall = { 114909988641593 },
                        land = { 123297577549073 },
                        grabbed = { 104708347226899 },
                        downed = { 78104687161726, 79823457469161 },
                        dead = { 70406970438051 },
                        stunned = { 80350488309660 },
                        hallucinating = { 114083895386686 }
                },

                amylegacy = {
                        idle = { 135565026197496, 138400791995835, 138400791995835 },
                        walk = { 111720614641041, 87417569634344, 87417569634344 },
                        run = { 73393923243039, 73393923243039, 73393923243039, 73393923243039 },
                        jump = { 83080260480596 },
                        fall = { 100019119833218 },
                        land = { 120758060946711 },
                        grabbed = { 94317797427654 },
                        downed = { 132635737592692, 128074886908093 },
                        dead = { 83980282651617 },
                        stunned = { 113419423220115 },
                        hallucinating = { 103351340107329 }
                },


                cream = {
                        idle = { 110408641573119, 128701159687545, 128701159687545 },

                        walk = { 100759390987340, 124365434447055, 124365434447055 },

                        run = { 140588412196330, 119282156576894, 140588412196330, 140588412196330 },

                        jump = { 129437103335218 },

                        fall = { 95417681498895 },

                        land = { 123297577549073 },

                        grabbed = { 104708347226899 },

                        downed = { 132510495516287, 85994466030626 },

                        dead = { 122158111358370 },

                        stunned = { 80350488309660 },

                        hallucinating = { 114206780068877 }
                },

                sally = {
                        idle = { 79095019630776, 91535667433920, 91535667433920 },

                        walk = { 115533275588410, 138492172170236, 138492172170236 },

                        run = { 129980416317508, 71210655698694, 78045595863015, 78045595863015 },

                        jump = { 130868787962520 },

                        fall = { 115721045410859 },

                        land = { 123297577549073 },

                        grabbed = { 104708347226899 },

                        downed = { 122229589314966, 111596491916611 },

                        dead = { 82617371557710 },

                        stunned = { 80350488309660 },

                        hallucinating = { 102617145921780 }
                },

                sallytrue = { -- Cambiamos el nombre aquí
                        idle = { 120094886923410, 99894313188821, 99894313188821 },

                        walk = { 78527385747852, 92804535837042, 92804535837042 },

                        run = { 94514140443585, 119233918954947, 94514140443585, 126310802777082 },

                        jump = { 115720418997594 },

                        fall = { 93819232753453 },

                        land = { 123297577549073 },

                        grabbed = { 104708347226899 },

                        downed = { 98003178888057, 128050428299416 },

                        dead = { 121190356050757 },

                        stunned = { 85605443533088 },

                        hallucinating = { 102617145921780 }
                },

                shadow = {
                        idle = { 92875311342475, 112190757019864, 112190757019864 },

                        walk = { 100895375989016, 100114927168030, 100114927168030 },

                        run = { 124934608695783, 136861975614262, 124934608695783, 124934608695783 },

                        jump = { 129579871523008 },

                        fall = { 122992932327563 },

                        land = { 123297577549073 },

                        grabbed = { 104708347226899 },

                        downed = { 86815684711058, 88035470243321 },

                        dead = { 72383022116866 },

                        stunned = { 80350488309660 },

                        hallucinating = { 78895429326685 } 
                }, 
                
                lilac = {
                        idle = { 92875311342475, 112190757019864, 112190757019864 },

                        walk = { 100895375989016, 100114927168030, 100114927168030 },

                        run = { 124934608695783, 136861975614262, 124934608695783, 124934608695783 },

                        jump = { 129579871523008 },

                        fall = { 122992932327563 },

                        land = { 123297577549073 },

                        grabbed = { 104708347226899 },

                        downed = { 86815684711058, 88035470243321 },

                        dead = { 72383022116866 },

                        stunned = { 80350488309660 },

                        hallucinating = { 78895429326685 }
                },
                
                rouge = {
                        idle = { 139051309245837, 73823119795187, 73823119795187 },

                        walk = { 105730545931155, 80954993795477, 80954993795477 },

                        run = { 99282279415250, 128585854459958, 99282279415250, 99282279415250 },

                        jump = { 94071938191004 },

                        fall = { 116028242208501 },

                        land = { 123297577549073 },

                        grabbed = { 104708347226899 },

                        downed = { 106368685627977, 79823457469161 },

                        dead = { 83802470033976 },

                        stunned = { 80350488309660 },

                        hallucinating = { 116028340054297 }
                },

                metalsonic = {
                        idle = { 76765107804852, 109265708207309, 109265708207309 },

                        walk = { 115991171749368, 112526220938686, 112526220938686 },

                        run = { 84698309676825, 101194924208108, 84698309676825, 84698309676825 },

                        jump = { 98017108185758 },

                        fall = { 81096649011953 },

                        land = { 123297577549073 },

                        grabbed = { 104708347226899 },

                        downed = { 81752700268099, 103269175623786 },

                        dead = { 129244255841304 },

                        stunned = { 80350488309660 },

                        hallucinating = { 103455954811396 }
                },

                sonic = {
                        idle = { 92850634613286, 107677383745510, 107677383745510 },
                        walk = { 115991171749368, 90988324277721, 90988324277721 },
                        run = { 136766999330568, 118502482099031, 136766999330568, 136766999330568 },
                        jump = { 97746915978877 },
                        fall = { 79522709113905 },
                        land = { 123297577549073 },
                        grabbed = { 104708347226899 },
                        downed = { 114730362445294, 113336835053649 },
                        dead = { 122818531758448 },
                        stunned = { 80350488309660 },
                        hallucinating = { 133086519780109 }
                },

                tangle = {
                        idle = { 95386280953266, 107677383745510, 107677383745510 },
                        walk = { 85761215973608, 90988324277721, 90988324277721 },
                        run = { 115974576843562, 115974576843562, 136766999330568, 136766999330568 },
                        jump = { 125385884370636 },
                        fall = { 79522709113905 },
                        land = { 123297577549073 },
                        grabbed = { 104708347226899 },
                        downed = { 114730362445294, 113336835053649 },
                        dead = { 122818531758448 },
                        stunned = { 80350488309660 },
                        hallucinating = { 133086519780109 }
                }, -- Usa animaciones de Silver

                vanilla = {
                        idle = { 96404580048955, 128701159687545, 128701159687545 },
                        walk = { 95915158916960, 124365434447055, 124365434447055 },
                        run = { 140588412196330, 118502482099031, 140588412196330, 140588412196330 },
                        jump = { 129437103335218 },
                        fall = { 95417681498895 },
                        land = { 123297577549073 },
                        grabbed = { 104708347226899 },
                        downed = { 132510495516287, 85994466030626 },
                        dead = { 122158111358370 },
                        stunned = { 80350488309660 },
                        hallucinating = { 114206780068877 }
                },

                fiona = {
                        idle = { 139051309245837, 73823119795187, 73823119795187 },
                        walk = { 105730545931155, 80954993795477, 80954993795477 },
                        run = { 99282279415250, 128585854459958, 99282279415250, 99282279415250 },
                        jump = { 94071938191004 },
                        fall = { 116028242208501 },
                        land = { 123297577549073 },
                        grabbed = { 104708347226899 },
                        downed = { 106368685627977, 79823457469161 },
                        dead = { 83802470033976 },
                        stunned = { 80350488309660 },
                        hallucinating = { 116028340054297 }
                }, -- Usa animaciones de Rouge

                silver = {
                        idle = { 92850634613286, 107677383745510, 107677383745510 },

                        walk = { 115991171749368, 90988324277721, 90988324277721 },

                        run = { 136766999330568, 138118473705001, 136766999330568, 136766999330568 },

                        jump = { 135972982901841 },

                        fall = { 79522709113905 },

                        land = { 123297577549073 },

                        grabbed = { 104708347226899 },

                        downed = { 114730362445294, 113336835053649 },

                        dead = { 122818531758448 },

                        stunned = { 80350488309660 },

                        hallucinating = { 133086519780109 }
                },

                maria = {
                        idle = { 130476282411836, 73823119795187, 73823119795187 },
                        walk = { 89262667362785, 111502073662135, 111502073662135 },
                        run = { 85448396764693, 118502482099031, 78045595863015, 78045595863015 },
                        jump = { 73683682758139 },
                        fall = { 114909988641593 },
                        land = { 123297577549073 },
                        grabbed = { 104708347226899 },
                        downed = { 78104687161726, 79823457469161 },
                        dead = { 70406970438051 },
                        stunned = { 80350488309660 },
                        hallucinating = { 114083895386686 }
                }, -- Usa animaciones de Amy

                whisper = {
                        idle = { 92850634613286, 107677383745510, 107677383745510 },
                        walk = { 115991171749368, 90988324277721, 90988324277721 },
                        run = { 136766999330568, 138118473705001, 136766999330568, 136766999330568 },
                        jump = { 135972982901841 },
                        fall = { 79522709113905 },
                        land = { 123297577549073 },
                        grabbed = { 104708347226899 },
                        downed = { 114730362445294, 113336835053649 },
                        dead = { 122818531758448 },
                        stunned = { 80350488309660 },
                        hallucinating = { 133086519780109 }
                }, -- Usa animaciones de Silver

                blaze = {
                        idle = { 118825862248131, 76713887740821, 76713887740821 }, 

                        walk = { 76127183023655, 110639255248627, 110639255248627 }, 

                        run = { 133024356098051, 104889519131541, 133024356098051, 133024356098051 }, 

                        jump = { 134973226602050 }, 

                        fall = { 113044840529035 }, 

                        land = { 123297577549073 }, 

                        grabbed = { 104708347226899 }, 

                        downed = { 81110831866649, 125005484388957 }, 

                        dead = { 73698117625064 }, 

                        stunned = { 80350488309660 }, 

                        hallucinating = { 112449643856160 }
                },

                amyspectr = {
                        idle = { 110003444272492, 110003444272492, 110003444272492 },
                        walk = { 128709465690664, 128709465690664, 128709465690664 },
                        run = { 91071185105287, 91071185105287, 91071185105287, 91071185105287 },
                        jump = { 71110204637233 },
                        fall = { 94327793908039 },
                        land = { 105436313969781 },
                        grabbed = { 104708347226899 },
                        downed = { 81354066558583, 128595366709511 },
                        dead = { 70406970438051 },
                        stunned = { 119841400362774 },
                        hallucinating = { 114083895386686 }
                },

                sallyspect = {
                        idle = { 87982564497240, 94506108427731, 110003444272492 },
                        walk = { 132413232569933, 105930707711683, 105930707711683 },
                        run = { 74874960636243, 77307550782521, 121927139273545, 121927139273545 },
                        jump = { 107446885314340 },
                        fall = { 106251228251363 },
                        land = { 135384554292151 },
                        grabbed = { 104708347226899 },
                        downed = { 111488527784875, 131720553361143 },
                        dead = { 119860625469763 },
                        stunned = { 120901300892348 },
                        hallucinating = { 121608455022003 }
                },

                dante = {
                        idle = { 114242084724321, 114242084724321, 114242084724321 },
                        walk = { 119704731157430, 119704731157430, 119704731157430 },
                        run = { 73157125998404, 73157125998404, 73157125998404, 73157125998404 },
                        jump = { 103691164485421 },
                        fall = { 130153371373870 },
                        land = { 0 }, -- generico del juego (la spec de Dante no trae land)
                        grabbed = { 104708347226899 }, -- generico del juego
                        downed = { 140045885855455, 71615767369070 }, -- downed + crawl (Dante arrastrandose)
                        dead = { 90560338106849 },
                        stunned = { 114242084724321 }, -- generico del juego
                        hallucinating = { 75783412643676 }, -- generico del juego
                        -- [S54 · PARTE 2] ANIMACIONES DE LAS HABILIDADES: el cuerpo visible las
                        -- reproduce el DanteAnimator externo. Publica en Roblox las
                        -- KeyframeSequences de ServerStorage.RBX_ANIMSAVES.dante y pon aqui
                        -- la id de cada una. 0 = aun sin publicar: la habilidad funciona
                        -- igual y el cuerpo usa la animacion hermana (nunca pose T).
                        swing1 = { 125614243837947 },          -- Quick Swing golpe 1 (secuencia "swing1")
                        swing2 = { 102831718121320 },          -- Quick Swing golpe 2 (secuencia "swing2")
                        wingbeatPrepare = { 82676677816660 }, -- Wingbeat punteria (secuencia "wingbeatprepare")
                        wingbeatLeap = { 73677989351581 },    -- Wingbeat salto (secuencia "wingbeatleap")
                        wingbeatHit = { 83182412049801 },     -- Wingbeat impacto (secuencia "wingbeathit")
                        -- [S46] SprintJump: al saltar corriendo, el DanteAnimate del rig usa
                        -- la animacion "jump" de esta misma entrada. Si subes una
                        -- animacion propia de salto-corriendo, añade aqui la clave:
                        -- sprintJump = { ID }, (el rig la toma solo, sin tocar mas nada).
                },

                -- [THE KIT · S74 / S75] Animaciones del rig de The Kit. El cuerpo visible las
                -- reproduce TheKitAnimator (StarterGui > client); el animador GENERICO del TD
                -- tambien las carga en el avatar invisible, y por eso el formato es el de Dante:
                -- idle / walk llevan la misma id 3 VECES y run 4 VECES (posiciones fijas que lee
                -- animator/animationTables.luau: [2] = herido / sprint, [3]-[4] = exe). Con una
                -- sola id esas pistas quedan nil y el flujo del cliente se corta en
                -- playerSounds ANTES de cablear el correr (S75: bug "The Kit no corre").
                -- ids S75: re-subidas por la duena (Kit_*). Las que faltan siguen siendo las del
                -- juego de origen: si no cargan, re-sube y cambia la id.
                thekit = {
                        idle = { 122813350321556, 122813350321556, 122813350321556 }, -- Kit idle
                        walk = { 135425408702982, 135425408702982, 135425408702982 }, -- Kit walk
                        run = { 105155644800429, 105155644800429, 105155644800429, 105155644800429 }, -- Kit run
                        jump = { 107256595159518 }, -- Kit jump
                        fall = { 116696852855395 }, -- Kit_Fall
                        land = { 0 }, -- generico del juego (el rig no trae land)
                        grabbed = { 104708347226899 }, -- generico del juego
                        downed = { 103616339976030, 113559099172074 }, -- downed + crawl (cajones "downed" y "crawl" del rig)
                        dead = { 109515885039822 }, -- cajon "die" del rig
                        stunned = { 122813350321556 }, -- el original no trae aturdido: usa la de parada
                        hallucinating = { 75783412643676 }, -- generico del juego
                        -- HABILIDADES / PASIVAS (las reproduce TheKitAnimator):
                        shoot = { 83796216166224 }, -- animacion "shoot" de la Pistola (id de la duena, S75)
                        doubleJump = { 130191317098822 } -- pasiva Legendary Cape: "Kit_DoubleJump" (id de la duena, S75)
                }
        },

        -- DimensionSpect removed - amyspectr and sallyspect are now independent characters
}

function dataStorage.updateMobileButtonsData(hud: any)
        local button1 = hud:WaitForChild("button1")
        local button2 = hud:WaitForChild("button2")
        local button3 = hud:WaitForChild("button3")
        local button4 = hud:WaitForChild("button4")
        local button5 = hud:WaitForChild("button5")
        local button6 = hud:WaitForChild("button6")

        local runButton = hud:WaitForChild("runButton")
        local pingButton = hud:WaitForChild("pingButton")
        local downedButton = hud:WaitForChild("downedButton")
        local reviveButton = hud:WaitForChild("reviveButton")

        dataTable.mobileButtons = {
                button1 = { button1.Size, button1.Position }, 

                button2 = { button2.Size, button2.Position }, 

                button3 = { button3.Size, button3.Position },

                button4 = { button4.Size,  button4.Position }, 

                button5 = { button5.Size,  button5.Position }, 

                button6 = { button6.Size,  button6.Position }, 

                runButton = { runButton.Size,  runButton.Position }, 

                pingButton = { pingButton.Size,  pingButton.Position }, 

                downedButton = { downedButton.Size, downedButton.Position }, 

                reviveButton = { reviveButton.Size,  reviveButton.Position }, 

                pickUpHammerButton = { button2.Size, button2.Position }, 

                cancelButton = { button3.Size, button3.Position }
        }
end

function dataStorage.requestAsset(category: string, key1: string?, key2: number?, key3: number?)
        local targetStorage = dataTable
        if not targetStorage or not category then
                return nil
        end

        -- [INTERCEPCIÓN SALLY SPECT (personaje independiente)]
        if LocalPlayer then
                local char = LocalPlayer.Character
                if char and char:HasTag("sallyspect") then
                        -- Interceptar animaciones de habilidad para sallyspect (personaje independiente)
                        if category == "abilityAnimations" and key1 then
                                local spectKey = "sallyspect" .. key1:sub(4)
                                local spectAnim = targetStorage.abilityAnimations[spectKey]
                                if spectAnim and spectAnim ~= 0 then
                                        return spectAnim
                                end
                        end
                end

                -- [sallyspect skin interception removed - sallyspect is now an independent character]

                -- [AMY SPECTR] Interceptar animaciones de habilidad (personaje independiente)
                if category == "abilityAnimations" and key1 then
                        local char = LocalPlayer.Character
                        if char and char:HasTag("amyspectr") then
                                local spectrKey = "amyspectr" .. key1:sub(4)
                                local spectrAnim = targetStorage.abilityAnimations[spectrKey]
                                if spectrAnim and spectrAnim ~= 0 then
                                        return spectrAnim
                                end
                        end
                end
                -- [AMY LEGACY TD 1.0] Interceptar animaciones de habilidad: si el rig
                -- es amylegacy y existe amylegacyXxx (distinta de 0), usa la suya.
                if category == "abilityAnimations" and key1 then
                        local char = LocalPlayer.Character
                        if char and char:HasTag("amylegacy") then
                                local legacyKey = "amylegacy" .. key1:sub(4)
                                local legacyAnim = targetStorage.abilityAnimations[legacyKey]
                                if legacyAnim and legacyAnim ~= 0 then
                                        return legacyAnim
                                end
                        end
                end
        end
        -- [FIN INTERCEPCIONES]

        local result = targetStorage[category]
        if not result then
                return nil
        end

        if not key1 then
                return result
        end

        result = result[key1]
        if not result then
                return nil
        end

        if not key2 then
                return result
        end

        result = result[key2]
        if not result then
                return nil
        end

        if not key3 then
                return result
        end

        result = result[key3]
        return result
end

function dataStorage.findCurrentCharacter(tagName, tagService)
        local characterNames = dataStorage.requestAsset("characters", "names")
        local foundCharacter = nil

        for _, characterName in pairs(characterNames) do
                if tagService:HasTag(tagName, characterName) then
                        foundCharacter = characterName
                end
        end

        return foundCharacter
end

function dataStorage.createAnimation(animationId, animationLoader)
        if animationId == nil then
                return
        end

        local animationInstance = Instance.new("Animation")
        animationInstance.AnimationId = "rbxassetid://" .. animationId

        local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local humanoid = character:FindFirstChild("Humanoid")
        local animator = humanoid:FindFirstChild("Animator")
        if animationLoader == nil then
                return animator:LoadAnimation(animationInstance)
        end      

        return animationLoader:LoadAnimation(animationInstance)
end

function dataStorage.stopAnimations(animationList, fadeTime)
        for _, animationTrack in pairs(animationList) do
                animationTrack:Stop(fadeTime)
        end
end

-- ============================================================================
-- [DANTE S41 v3] Auto-reporte de version: se imprime UNA vez al cargar el
-- modulo (consola del cliente, F9). Sirve para verificar en 2 segundos si
-- este archivo nuevo esta aplicado de verdad en Studio.
-- ============================================================================
do
        local survivorsList = dataTable.characters and dataTable.characters.survivors
        local namesList = dataTable.characters and dataTable.characters.names
        local danteOk = survivorsList and table.find(survivorsList, "dante") ~= nil
        print(
                "[DANTE] dataStorage "
                        .. DANTE_DATASTORAGE_VERSION
                        .. " activo - dante en seleccion: "
                        .. (danteOk and ("SI (" .. tostring(#survivorsList) .. " supervivientes)") or "NO (ARCHIVO VIEJO - volver a pegar)")
        )
        if not danteOk then
                warn(
                        "[DANTE] ESTE dataStorage es una version ANTIGUA: falta 'dante' en characters.survivors."
                                .. " Vuelve a pegar la version S41 completa de StarterGui/client/dataStorage.luau en Studio."
                )
        end
        if namesList and not table.find(namesList, "dante") then
                warn("[DANTE] characters.names tampoco tiene 'dante' (version antigua del archivo).")
        end
        -- [S54 · PARTE 2] partes de habilidades presentes (solo informacion)
        local animsDante = dataTable.animations and dataTable.animations.dante
        local pending = {}
        for _, key in ipairs({ "swing1", "swing2", "wingbeatPrepare", "wingbeatLeap", "wingbeatHit" }) do
                local arr = animsDante and animsDante[key]
                if type(arr) == "table" and tonumber(arr[1]) and arr[1] > 0 then
                        table.insert(pending, key .. "=ok")
                else
                        table.insert(pending, key .. "=SIN PUBLICAR")
                end
        end
        print("[DANTE] animaciones de habilidades (S54): " .. table.concat(pending, ", ") .. " — publica las de RBX_ANIMSAVES.dante y pon sus ids en animations.dante.")

        -- [THE KIT · S74] mismo chequeo para The Kit
        local theKitOk = survivorsList and table.find(survivorsList, "thekit") ~= nil
        print("[THE KIT] dataStorage activo - thekit en seleccion: " .. (theKitOk and "SI" or "NO (ARCHIVO VIEJO - volver a pegar)"))
        if not theKitOk then
                warn("[THE KIT] ESTE dataStorage es una version ANTIGUA: falta 'thekit' en characters.survivors. Vuelve a pegar la version S74 de StarterGui/client/dataStorage.luau en Studio.")
        end
        local animsKit = dataTable.animations and dataTable.animations.thekit
        local pendingKit = {}
        for _, key in ipairs({ "shoot", "doubleJump" }) do
                local arr = animsKit and animsKit[key]
                if type(arr) == "table" and tonumber(arr[1]) and arr[1] > 0 then
                        table.insert(pendingKit, key .. "=ok")
                else
                        table.insert(pendingKit, key .. "=SIN PUBLICAR")
                end
        end
        print("[THE KIT] animaciones de habilidades: " .. table.concat(pendingKit, ", "))
        -- [S75] FORMA PARA EL ANIMADOR GENERICO: animationTables.lua lee idle[2]/[3], walk[2]/[3] y
        -- run[2]/[3]/[4]. Con una sola id esas pistas quedan nil y el flujo del cliente se corta
        -- en playerSounds ANTES de cablear el correr (fue el bug "The Kit no corre").
        local shapeOk, shapeMsg = true, {}
        for _, entry in ipairs({ { "idle", 3 }, { "walk", 3 }, { "run", 4 } }) do
                local arr = animsKit and animsKit[entry[1]]
                local count = type(arr) == "table" and #arr or 0
                if count < entry[2] then
                        shapeOk = false
                        table.insert(shapeMsg, entry[1] .. "=" .. count .. "/" .. entry[2])
                end
        end
        if shapeOk then
                print("[THE KIT] animaciones con el formato del animador generico (idle/walk x3, run x4): ok")
        else
                warn("[THE KIT] ANIMACIONES INCOMPLETAS (" .. table.concat(shapeMsg, ", ") .. "): repite la id de idle/walk 3 veces y la de run 4 veces en animations.thekit, o The Kit NO PODRA CORRER.")
        end
end

return dataStorage