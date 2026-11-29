--!strict

local maps = {}

-- Services
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

-- Reference
local gameFolder = workspace:FindFirstChild("game")
local skyboxes = ReplicatedStorage:WaitForChild("skyboxes")
local workspaceMap = gameFolder:FindFirstChild("currentMap")
local mapsFolder = ServerStorage:FindFirstChild("maps")
local mapBillboard = gameFolder:FindFirstChild("mapList")

-- Variables
local previousMap = nil
local currentMap = nil 
local activeSkyboxInstance = nil 

local mapList = {
        [1] = {
                name = "...",
                category = "TD",
                map = mapsFolder:FindFirstChild("..."),
                skybox = skyboxes:FindFirstChild("..."),
                mapImage = "rbxassetid://18334486157",
                characterImage = "rbxassetid://17578594512",
                disabled = false
        },
        [2] = {
                name = "base",
                category = "TD",
                map = mapsFolder:FindFirstChild("base"),
                skybox = skyboxes:FindFirstChild("base"),
                mapImage = "rbxassetid://18211245527",
                characterImage = "rbxassetid://18163123074",
                disabled = false
        },
        [3] = {
                name = "hide and seek",
                category = "TD",
                map = mapsFolder:FindFirstChild("hide and seek"),
                skybox = skyboxes:FindFirstChild("hide and seek"),
                mapImage = "rbxassetid://18334236626",
                characterImage = "rbxassetid://107148736224695",
                disabled = false
        },
        [4] = {
                name = "hide and seek act 2",
                category = "TD",
                map = mapsFolder:FindFirstChild("hide and seek act 2"), 
                skybox = skyboxes:FindFirstChild("hide and seek act 2"),
                mapImage = "rbxassetid://18334236181",
                characterImage = "rbxassetid://17586570414",
                disabled = false
        },
        [5] = {
                name = "hill",
                category = "TD",
                map = mapsFolder:FindFirstChild("hill"),
                skybox = skyboxes:FindFirstChild("hill"),
                mapImage = "rbxassetid://18334453718",
                characterImage = "rbxassetid://17577884486",
                disabled = false
        },
        [6] = {
                name = "kind and fair",
                category = "TD",
                map = mapsFolder:FindFirstChild("kind and fair"),
                skybox = skyboxes:FindFirstChild("kind and fair"),
                mapImage = "rbxassetid://18334238118",
                characterImage = "rbxassetid://17578308504",
                disabled = false
        },
        [7] = {
                name = "not perfect",
                category = "TD",
                map = mapsFolder:FindFirstChild("not perfect"),
                skybox = skyboxes:FindFirstChild("not perfect"),
                mapImage = "rbxassetid://79860993591828",
                characterImage = "rbxassetid://17578234738",
                disabled = false
        },
        [8] = {
                name = "you can't run",
                category = "TD",
                map = mapsFolder:FindFirstChild("you can't run"),
                skybox = skyboxes:FindFirstChild("you can't run"),
                mapImage = "rbxassetid://81139068406608",
                characterImage = "rbxassetid://17578056629",
                disabled = false
        },
        [9] = {
                name = "test zone",
                category = "TD",
                map = mapsFolder:FindFirstChild("test zone"),
                skybox = skyboxes:FindFirstChild("test zone"),
                mapImage = "rbxassetid://0",
                characterImage = "rbxassetid://0",
                disabled = true
        },
        [10] = {
                name = "hill extermination",
                category = "TD",
                map = mapsFolder:FindFirstChild("hill extermination"),
                skybox = skyboxes:FindFirstChild("hill extermination"),
                mapImage = "rbxassetid://18334453718",
                characterImage = "rbxassetid://17577884486",
                disabled = false
        },
        [11] = {
                name = "not perfect OM",
                category = "OM",
                map = mapsFolder:FindFirstChild("not perfect OM"),
                skybox = skyboxes:FindFirstChild("not perfect OM"),
                mapImage = "rbxassetid://79860993591828",
                characterImage = "rbxassetid://17578234738",
                disabled = true
        },
        [12] = {
                name = "mystic cave",
                category = "OM",
                map = mapsFolder:FindFirstChild("mystic cave"),
                skybox = skyboxes:FindFirstChild("mystic cave"),
                mapImage = "rbxassetid://87222130345390",
                characterImage = "rbxassetid://17379343137",
                disabled = false
        },
        [13] = {
                name = "GREEN HILL",
                category = "OM",
                map = mapsFolder:FindFirstChild("GREEN HILL"),
                skybox = skyboxes:FindFirstChild("GREEN HILL"),
                mapImage = "rbxassetid://18334453718",
                characterImage = "rbxassetid://17577884486",
                disabled = false
        },
        [14] = {
                name = "GlassHouses",
                category = "OM",
                map = mapsFolder:FindFirstChild("GlassHouses"),
                skybox = skyboxes:FindFirstChild("GlassHouses"),
                mapImage = "rbxassetid://108837894952360",
                characterImage = "rbxassetid://0",
                disabled = true
        },
        [15] = {
                name = "UndergroundWar",
                category = "OM",
                map = mapsFolder:FindFirstChild("UndergroundWar"),
                skybox = skyboxes:FindFirstChild("UndergroundWar"),
                mapImage = "rbxassetid://123101580653698",
                characterImage = "rbxassetid://0",
                disabled = true
        },
        [16] = {
                name = "UltimateAssassinGrounds",
                category = "OM",
                map = mapsFolder:FindFirstChild("UltimateAssassinGrounds"),
                skybox = skyboxes:FindFirstChild("UltimateAssassinGrounds"),
                mapImage = "rbxassetid://108342436065976",
                characterImage = "rbxassetid://0",
                disabled = true
        },
        [17] = {
                name = "DeadReception",
                category = "OM",
                map = mapsFolder:FindFirstChild("DeadReception"),
                skybox = skyboxes:FindFirstChild("DeadReception"),
                mapImage = "rbxassetid://0",
                characterImage = "rbxassetid://0",
                disabled = true
        },
        [18] = {
                name = "act 9",
                category = "TD",
                map = mapsFolder:FindFirstChild("act 9"),
                skybox = skyboxes:FindFirstChild("act 9"),
                mapImage = "rbxassetid://16651005802",
                characterImage = "rbxassetid://95508289876169",
                disabled = false
        },
        -- [X CASTLE] Nuevo mapa de la duena. El modelo "x's castle" debe estar
        -- dentro de ServerStorage > maps (archivo x_castle.rbxmx). Mientras no
        -- tenga cielo propio usa el de "..." (misma ambientacion, pedido de la
        -- duena); si algun dia crea un cielo llamado "x's castle" en
        -- ReplicatedStorage > skyboxes, cambiar aqui el FindFirstChild.
        [19] = {
                name = "x's castle",
                category = "TD",
                map = mapsFolder:FindFirstChild("x's castle"),
                skybox = skyboxes:FindFirstChild("..."),
                mapImage = "rbxassetid://18334486157",
                characterImage = "rbxassetid://17578594512",
                disabled = false
        },
        -- [SERIE 1.0] Versiones 1.0 de 5 mapas clasicos, adaptadas al kit de
        -- la version actual (los rbxmx ya traen default/spawns side1-side2/
        -- exits/rings/ladders/springs/mechanics/reactors). Mientras no tengan
        -- cielo/imagenes propias usan los de su mapa base (misma ambientacion,
        -- pedido de la duena). Insertar los 5 rbxmx en ServerStorage > maps:
        -- el nombre del Folder debe ser EXACTO al campo "name" de aqui abajo
        -- (maps.get lo busca por nombre en workspace > game > currentMap).
        [20] = {
                name = "kind and fair 1.0",
                category = "TD",
                map = mapsFolder:FindFirstChild("kind and fair 1.0"),
                skybox = skyboxes:FindFirstChild("kind and fair"),
                mapImage = "rbxassetid://18334238118",
                characterImage = "rbxassetid://17578308504",
                disabled = false
        },
        [21] = {
                name = "hill 1.0",
                category = "TD",
                map = mapsFolder:FindFirstChild("hill 1.0"),
                skybox = skyboxes:FindFirstChild("hill"),
                mapImage = "rbxassetid://18334453718",
                characterImage = "rbxassetid://17577884486",
                disabled = false
        },
        [22] = {
                name = "you can't run 1.0",
                category = "TD",
                map = mapsFolder:FindFirstChild("you can't run 1.0"),
                skybox = skyboxes:FindFirstChild("you can't run"),
                mapImage = "rbxassetid://81139068406608",
                characterImage = "rbxassetid://17578056629",
                disabled = false
        },
        [23] = {
                name = "hide and seek 1.0",
                category = "TD",
                map = mapsFolder:FindFirstChild("hide and seek 1.0"),
                skybox = skyboxes:FindFirstChild("hide and seek"),
                mapImage = "rbxassetid://18334236626",
                characterImage = "rbxassetid://107148736224695",
                disabled = false
        },
        [24] = {
                name = "hide and seek act 2 1.0",
                category = "TD",
                map = mapsFolder:FindFirstChild("hide and seek act 2 1.0"),
                skybox = skyboxes:FindFirstChild("hide and seek act 2"),
                mapImage = "rbxassetid://18334236181",
                characterImage = "rbxassetid://17586570414",
                disabled = false
        },
        -- [MAPAS OM] Adaptados a TD con el kit de la version actual (default/
        -- spawns side1-side2/exits/rings/springs). Su musica y atmosferas son
        -- las ORIGINALES del mapa OM (INFO: Theme + Final80). Mientras no
        -- tengan cielo propio usan el de su mapa base. "Green HillV0.1" es la
        -- version 1.0 despejada (SIN niebla, pedido de la duena) — no confundir
        -- con "GREEN HILL" (la version 2, con lluvia). El nombre del Folder en
        -- ServerStorage > maps debe ser EXACTO al campo "name" (maps.get lo
        -- busca por nombre en workspace > game > currentMap).
        [25] = {
                name = "YCR",
                category = "OM",
                map = mapsFolder:FindFirstChild("YCR"),
                skybox = skyboxes:FindFirstChild("you can't run"),
                mapImage = "rbxassetid://75233594745286",
                characterImage = "rbxassetid://17578056629",
                disabled = false
        },
        [26] = {
                name = "Green HillV0.1",
                category = "OM",
                map = mapsFolder:FindFirstChild("Green HillV0.1"),
                skybox = skyboxes:FindFirstChild("GREEN HILL"),
                mapImage = "rbxassetid://86442225395572",
                characterImage = "rbxassetid://17577884486",
                disabled = false
        }
}

local TEST_MAP = nil--mapList[2]

function maps.get(getFromWorkspace: boolean): any
        if getFromWorkspace then
                if currentMap and currentMap.name then
                        local mapInstance = workspaceMap:FindFirstChild(currentMap.name)
                        if mapInstance then
                                return mapInstance
                        end
                end
                return nil
        end

        return currentMap, previousMap
end

function maps.getName(): string
        if currentMap and currentMap.name then
                return currentMap.name
        end
        return "N/A"
end

function maps.rollRandom(mapToPick: string?): { any }? 
        if TEST_MAP then
                return TEST_MAP
        end
        
        local mapsToRoll = {}

        for _, v in pairs(mapList) do
                if mapToPick then
                        if v.name == mapToPick and v.map ~= nil then
                                table.insert(mapsToRoll, v)
                                break
                        end
                else
                        if v.disabled or v.map == nil then
                                continue
                        end
                        table.insert(mapsToRoll, v)
                end
        end

        if #mapsToRoll == 0 then
                return nil
        end

        local chosenMap = mapsToRoll[math.random(1, #mapsToRoll)]

        if #mapsToRoll > 1 and previousMap and (previousMap.name == chosenMap.name) then
                local originalChoice = chosenMap
                repeat 
                        chosenMap = mapsToRoll[math.random(1, #mapsToRoll)] 
                until chosenMap.name ~= originalChoice.name
        end

        return chosenMap
end

function maps.addMap(mapData: any): ()
        if activeSkyboxInstance and activeSkyboxInstance.Parent then
                activeSkyboxInstance:Destroy()
                activeSkyboxInstance = nil
        end

        if mapData then
                previousMap = currentMap
                currentMap = mapData 

                local newSkybox = mapData.skybox:Clone()
                newSkybox.Parent = Lighting
                activeSkyboxInstance = newSkybox

                local newMapInstance = mapData.map:Clone()
                newMapInstance.Parent = workspaceMap
        else
                previousMap = currentMap
                currentMap = nil 

                local lobbySkyboxTemplate = skyboxes:FindFirstChild("lobby")
                if lobbySkyboxTemplate then
                        local newLobbySky = lobbySkyboxTemplate:Clone()
                        newLobbySky.Name = "lobby"
                        newLobbySky.Parent = Lighting
                        activeSkyboxInstance = newLobbySky
                end
        end
end

function maps.changeMapBillboard(mapName: string): ()
        local foundMapData = nil
        if mapName ~= "N/A" then
                for _, v in pairs(mapList) do
                        if v.name == mapName then
                                foundMapData = v
                                break
                        end
                end
        end

        if mapBillboard then
                local gui = mapBillboard:FindFirstChild("gui")
                local characterHolder = mapBillboard:FindFirstChild("character")
                local imageHolder = mapBillboard:FindFirstChild("image")
                if gui and characterHolder and imageHolder then
                        local topBar = gui:FindFirstChild("topBar")
                        local characterImagePart = characterHolder:FindFirstChild("character")
                        if topBar and characterImagePart then
                                local subtitle = topBar:FindFirstChild("subtitle")
                                if subtitle then
                                        subtitle.Text = foundMapData and foundMapData.name or "???"
                                end
                                
                                characterImagePart.Image = foundMapData and foundMapData.characterImage or "rbxassetid://0"
                        end
                        
                        imageHolder.Texture = foundMapData and foundMapData.mapImage or "rbxassetid://0"
                end
        end
end

function maps.cleanupItems(): ()
        for _, obj in ipairs(CollectionService:GetTagged("turret")) do
                obj:Destroy()
        end
        
        for _, obj in ipairs(CollectionService:GetTagged("destroyedTurret")) do
                obj:Destroy()
    end
    
    local amyHammer = workspace:FindFirstChild("pickUpHammer")
    if amyHammer then
        amyHammer:Destroy()
    end

        for _, player in pairs(Players:GetPlayers()) do
                local playerName = player.Name
                for _, obj in ipairs(CollectionService:GetTagged(playerName .. "'s sensor")) do
                        obj:Destroy()
                end
                
                for _, obj1 in ipairs(CollectionService:GetTagged(playerName .. "'s remote trap")) do
                        obj1:Destroy()
                end
                
                for _, obj2 in ipairs(CollectionService:GetTagged(playerName .. "'s projectile")) do
                        obj2:Destroy()
                end
        end
end

function maps.cleanup(): ()
        maps.cleanupItems()
        workspaceMap:ClearAllChildren()

        if activeSkyboxInstance and activeSkyboxInstance.Parent then
                activeSkyboxInstance:Destroy()
                activeSkyboxInstance = nil
        end

        previousMap = currentMap
        currentMap = nil

        local lobbySkyboxTemplate = skyboxes:FindFirstChild("lobby")
        if lobbySkyboxTemplate then
                local newLobbySky = lobbySkyboxTemplate:Clone()
                newLobbySky.Name = "lobby"
                newLobbySky.Parent = Lighting
                activeSkyboxInstance = newLobbySky
        end
        
        return true
end

maps.cleanup()

return maps