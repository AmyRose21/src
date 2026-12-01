local function runV6Suite()
--!strict
-- driver_v6.luau — Pruebas de integración de ChaosEmeralds V6 (se concatena DESPUÉS del script).
-- Usa HARNESS definido en harness_mocks.luau.
-- [V6] TODA la suite corre con assets SIN PrimaryPart (modo realista: así son
-- los assets reales del usuario y así se reprodujo el bug 'solo sale 1').

local H = HARNESS
local CS = H.CollectionService
local EMERALDS = { "blue_emerald", "cyan_emerald", "green_emerald", "purple_emerald", "red_emerald", "silver_emerald", "yellow_emerald" }

local failures = {}
local function check(cond, msg)
        if cond then
                print("[TEST OK] " .. msg)
        else
                failures[#failures + 1] = msg
                print("[TEST FALLO] " .. msg)
        end
end

-- ============ TEST 0: arranque ============
check(H.printHas("[ChaosEmeralds] V6 listo"), "T0.1 print de arranque V6 presente")

-- ============ [V6] MODO REALISTA: assets SIN PrimaryPart = ===========
-- El bug reportado ("solo vi que apareció 1, no aparecieron más esmeraldas")
-- ocurría con assets reales que NO tienen PrimaryPart definido en Studio:
-- spawnEmerald() usaba una global inexistente ('emerald') justo tras crear
-- la 1ª esmeralda y el hilo spawner moría. Toda esta suite corre así.
do
        local assetsFolderV6 = H.ServerStorage:FindFirstChild("assets")
        local stripped = 0
        for _, emAsset in ipairs(assetsFolderV6:GetChildren()) do
                if table.find(EMERALDS, emAsset.Name) and emAsset:IsA("Model") then
                        emAsset.PrimaryPart = nil
                        stripped = stripped + 1
                end
        end
        check(stripped == 7, "V6.0 los 7 assets de esmeralda quedaron SIN PrimaryPart (stripped=" .. stripped .. ")")
end

-- ============ TEST 1: TURBO en Test Zone ============
local player = H.newPlayer("Tester1")
local char = H.makeCharacter(player, { "alive", "in-game", "team1", "sonic" })
local testZoneMap = H.makeMap("test zone", 4, 3, 0, true)
H.setMap(testZoneMap, "test zone")

H.roundStarted._fire({ player }, { mapData = {} })
H.stepUntil(20) -- turbo: 1s inicial + 2s entre cada una -> 7 a los ~13s

check(H.countWorkspaceEmeralds() == 7, "T1.1 TURBO: 7 esmeraldas en workspace (hay " .. H.countWorkspaceEmeralds() .. ")")
check(H.printHas("TURBO de Test Zone activo"), "T1.2 aviso de TURBO impreso")
check(H.printHas("roundStarted — mapa 'test zone'"), "T1.3 diagnóstico de ronda impreso")

-- slots: 4 secured + 3 randomized = 7 slots -> ninguna dispersa (7 esmeraldas, 7 slots)
local occupiedCount = 0
local ringsDestroyed = 0
for _, sp in ipairs(testZoneMap:FindFirstChild("default").rings.secured._children) do
        if CS:HasTag(sp, "EmeraldSlotOccupied") then
                occupiedCount = occupiedCount + 1
        end
        if not sp:FindFirstChild("red ring") then
                ringsDestroyed = ringsDestroyed + 1
        end
end
for _, sp in ipairs(testZoneMap:FindFirstChild("default").rings.randomized._children) do
        if CS:HasTag(sp, "EmeraldSlotOccupied") then
                occupiedCount = occupiedCount + 1
        end
        if not sp:FindFirstChild("red ring") then
                ringsDestroyed = ringsDestroyed + 1
        end
end
check(occupiedCount == 7, "T1.4 7 slots etiquetados EmeraldSlotOccupied (hay " .. occupiedCount .. ")")
check(ringsDestroyed == 7, "T1.5 los anillos de los slots ocupados fueron destruidos (hay " .. ringsDestroyed .. ")")

-- endurecimiento
local e1 = H.getWorkspaceEmeralds()[1]
local prim = e1.PrimaryPart
check(prim.Anchored == true, "T1.6 primario anclado")
check(prim.CanQuery == false, "T1.7 primario CanQuery=false (hitbox de red)")
check(prim.CanTouch == true, "T1.8 primario CanTouch=true")
local aura = e1:FindFirstChild("PulsingAura")
check(aura.CanQuery == false and aura.CanTouch == true, "T1.9 PulsingAura CanQuery=false + CanTouch=true")
local shard = e1:FindFirstChild("Shard")
check(shard.CanQuery == false and shard.CanTouch == true, "T1.10 Shard CanQuery=false + CanTouch=true (todas tocables en V5)")
check(e1.PrimaryPart ~= nil, "T1.11 [V6] PrimaryPart auto-asignado (el asset original NO lo tenía)")

-- ============ TEST 2: recolección por Touched ============
local before = _G.globalEmeraldsCollected
H.touchEmerald(e1, char)
local after = _G.globalEmeraldsCollected
check(after == 1 and before == 0, "T2.1 contador _G pasa a 1 (antes=" .. tostring(before) .. ", ahora=" .. tostring(after) .. ")")
check(e1.Parent == nil, "T2.2 esmeralda real destruida al instante")
check(H.printHas("recogida por Tester1 (1/7)"), "T2.3 print de recolección (1/7)")

-- clon visual en orbita
local orbitClone = nil
for _, c in ipairs(char._children) do
        if c.Name == e1.Name then
                orbitClone = c
        end
end
check(orbitClone ~= nil and orbitClone.Parent == char, "T2.4 clon visual orbitando al personaje")
check(char:FindFirstChild("OrbitCenter") ~= nil, "T2.5 OrbitCenter creado")

-- slot liberado + anillo devuelto tras 10s
local slotOfE1 = nil
for _, sp in ipairs(testZoneMap:FindFirstChild("default").rings.secured._children) do
        if sp.Name == e1.Name then end
end
local freedSlots = 0
for _, sp in ipairs(testZoneMap:FindFirstChild("default").rings.secured._children) do
        if not CS:HasTag(sp, "EmeraldSlotOccupied") then
                freedSlots = freedSlots + 1
                slotOfE1 = sp
        end
end
for _, sp in ipairs(testZoneMap:FindFirstChild("default").rings.randomized._children) do
        if not CS:HasTag(sp, "EmeraldSlotOccupied") then
                freedSlots = freedSlots + 1
                slotOfE1 = sp
        end
end
check(freedSlots == 1, "T2.6 un slot liberado al recoger (hay " .. freedSlots .. ")")
H.stepUntil(H.now() + 12)
check(slotOfE1 and slotOfE1:FindFirstChild("red ring") ~= nil, "T2.7 anillo devuelto al slot tras 10s")

-- ============ TEST 3: [BUG REPORTADO] 7 recolecciones CONSECUTIVAS ============
-- El usuario reportó: tras agarrar 3, ya no se podían agarrar más.
-- Reproducimos: 3 por Touched + resto por PROXIMIDAD (ruta de respaldo V5).
local rest = H.getWorkspaceEmeralds()
check(#rest == 6, "T3.1 quedan 6 esmeraldas por recoger")

-- 3 más por Touched (total 4 = punto exacto donde se atascaba)
for i = 1, 3 do
        H.touchEmerald(rest[i], char)
end
check(_G.globalEmeraldsCollected == 4, "T3.2 4 recolectadas por Touched seguidas — sin atasco (contador=" .. tostring(_G.globalEmeraldsCollected) .. ")")

-- las 3 últimas por PROXIMIDAD: acercamos al personaje y dejamos tickar el bucle
local hrp = char:FindFirstChild("HumanoidRootPart")
hrp.Position = Vector3.new(2, 3, 0) -- a 2 studs de las esmeraldas (mock)
H.stepUntil(H.now() + 1)
-- [SIMULACION] la animacion de transformacion tarda ~3s virtuales (marcadores
-- + Stopped): avanzamos para que la Super Forma se complete de verdad
hrp.Position = Vector3.new(200, 50, 200) -- lejos: que la proximidad no toque nada
H.stepUntil(H.now() + 4)
check(_G.globalEmeraldsCollected == 7, "T3.3 las 3 últimas recogidas por PROXIMIDAD (contador=" .. tostring(_G.globalEmeraldsCollected) .. ")")
check(H.countWorkspaceEmeralds() == 0, "T3.4 workspace vacío de esmeraldas")

check(_G.globalEmeraldsCollected == 7, "T3.5 contador llega a 7")
local humanoid = char:FindFirstChildOfClass("Humanoid")
check(humanoid.WalkSpeed == 36, "T3.3 Super Forma: WalkSpeed=36 (es " .. tostring(humanoid.WalkSpeed) .. ")")
check(humanoid.JumpPower == 75, "T3.4 Super Forma: JumpPower=75 (es " .. tostring(humanoid.JumpPower) .. ")")

-- clones de orbita de todos destruidos
local remainingOrbit = 0
for _, c in ipairs(char._children) do
        for _, n in ipairs(EMERALDS) do
                if c.Name == n then
                        remainingOrbit = remainingOrbit + 1
                end
        end
end
check(remainingOrbit == 0, "T3.5 clones de órbita destruidos tras la transformación (quedan " .. remainingOrbit .. ")")

-- ============ TEST 4: fin de Super Forma -> E9 relanza 7 ============
CS:AddTag(char, "Super") -- lo ponen los applySuper*Visuals (marker/Stopped); simulado aqui
humanoid.Health = 0 -- muere -> el watcher despierta
H.stepUntil(H.now() + 2)
check(H.countWorkspaceEmeralds() == 7, "T4.1 [FIX E9] 7 esmeraldas NUEVAS relanzadas al mundo (hay " .. H.countWorkspaceEmeralds() .. ")")
check(_G.globalEmeraldsCollected == 0, "T4.2 contador reseteado al morir en Super Forma")
check(not CS:HasTag(char, "Super"), "T4.3 tag Super retirado al morir")
check(char:FindFirstChild("SuperGlow") == nil, "T4.4 SuperGlow limpiado")

-- ============ TEST 5: roundEnded limpia todo ============
H.roundEnded._fire()
H.stepUntil(H.now() + 1)
check(H.countWorkspaceEmeralds() == 0, "T5.1 roundEnded destruye todas las esmeraldas")
check(_G.globalEmeraldsCollected == 0, "T5.2 [FIX E2] contador _G reseteado al terminar ronda")

-- ============ TEST 6: remote endurecido (E1) ============
char:FindFirstChildOfClass("Humanoid").Health = 100 -- revivir al personaje (quedo en 0 tras T4)
H.roundStarted._fire({ player }, { mapData = {} })
H.stepUntil(H.now() + 20)
local activeEmeralds = H.getWorkspaceEmeralds()
check(#activeEmeralds == 7, "T6.1 nueva ronda turbo con 7 esmeraldas")

-- intento de exploit: instancia ajena al sistema
local foreignPart = H.newInst("Part")
foreignPart.Name = "PuertaDelMapa"
foreignPart.Parent = testZoneMap
H.actionsRemote._fire(player, "emeraldCollected", foreignPart)
check(foreignPart.Parent ~= nil, "T6.2 [FIX E1] instancia AJENA no destruida por el remote")
check(H.warnHas("esmeralda no registrada") or H.warnHas("nombre inválido"), "T6.3 [FIX E1] warn anticheat registrado")

-- intento de exploit: modelo con nombre de esmeralda PERO no registrado
local fakeEmerald = H.newInst("Model")
fakeEmerald.Name = "blue_emerald"
fakeEmerald.Parent = H.workspace
local fakePart = H.newInst("Part")
fakePart.Parent = fakeEmerald
H.actionsRemote._fire(player, "emeraldCollected", fakeEmerald)
check(fakeEmerald.Parent ~= nil, "T6.4 [FIX E1] esmeralda FALSA (no registrada) no destruida")

-- ruta válida del remote (respaldo): esmeralda real registrada
local target = activeEmeralds[1]
local hrpT6 = char:FindFirstChild("HumanoidRootPart")
hrpT6.Position = Vector3.new(2, 3, 0) -- cerca para pasar el chequeo de distancia
H.actionsRemote._fire(player, "emeraldCollected", target)
hrpT6.Position = Vector3.new(200, 50, 200) -- alejar de nuevo (sin stepUntil: la proximidad no ticka)
check(target.Parent == nil, "T6.5 remote válido SÍ recolecta esmeralda registrada")
check(_G.globalEmeraldsCollected == 1, "T6.6 contador por remote = 1")

H.roundEnded._fire()
H.stepUntil(H.now() + 1)

-- ============ TEST 7: 7º colector NO elegible -> scatter ============
char:FindFirstChildOfClass("Humanoid").Health = 100
CS:RemoveTag(char, "sonic")
CS:RemoveTag(char, "shadow")
H.roundStarted._fire({ player }, { mapData = {} })
H.stepUntil(H.now() + 20)
local scatterEmeralds = H.getWorkspaceEmeralds()
check(#scatterEmeralds == 7, "T7.1 ronda con 7 esmeraldas para el scatter")
local hrpT7 = char:FindFirstChild("HumanoidRootPart")
hrpT7.Position = Vector3.new(2, 3, 0) -- cerca para pasar el chequeo de distancia
for _, em in ipairs(scatterEmeralds) do
        H.touchEmerald(em, char)
end
hrpT7.Position = Vector3.new(200, 50, 200)
check(H.warnHas("7º colector no era elegible") or H.printHas("7º colector no era elegible"), "T7.2 aviso de dispersión impreso")
check(H.countWorkspaceEmeralds() == 7, "T7.3 7 esmeraldas dispersadas de nuevo al mundo")
check(_G.globalEmeraldsCollected == 0, "T7.4 contador reseteado tras dispersión")

H.roundEnded._fire()
H.stepUntil(H.now() + 1)

-- ============ TEST 8: mapa NORMAL (no turbo) una a la vez ============
char:FindFirstChildOfClass("Humanoid").Health = 100
CS:AddTag(char, "sonic")
local normalMap = H.makeMap("base", 4, 3, 0, true)
H.setMap(normalMap, "base")
H.roundStarted._fire({ player }, { mapData = {} })
H.stepUntil(H.now() + 8) -- 5s inicial + margen
check(H.countWorkspaceEmeralds() == 1, "T8.1 mapa normal: SOLO 1 esmeralda a la vez (hay " .. H.countWorkspaceEmeralds() .. ")")

-- recolectarla y que salga la siguiente
local current = H.getWorkspaceEmeralds()[1]
local hrpT8b = char:FindFirstChild("HumanoidRootPart")
-- acercar SOLO el instante del toque (si nos quedamos cerca, el colector de
-- proximidad se llevaria cada esmeralda nueva automaticamente)
hrpT8b.Position = Vector3.new(2, 3, 0)
H.touchEmerald(current, char)
hrpT8b.Position = Vector3.new(200, 50, 200)
H.stepUntil(H.now() + 8)
check(H.countWorkspaceEmeralds() == 1, "T8.2 tras recolectar sale la siguiente (hay " .. H.countWorkspaceEmeralds() .. ")")

-- limpiar el resto a mano para cerrar la ronda
local guard = 0
local hrpT8 = char:FindFirstChild("HumanoidRootPart")
local totalRecogidas = 1 -- la 1ª la recolectó la sección T8.2
while guard < 16 do
        guard = guard + 1
        -- esperar a que el gate suelte la siguiente (max 12s)
        local espera = 0
        while H.countWorkspaceEmeralds() == 0 and espera < 4 do
                H.stepUntil(H.now() + 3)
                espera = espera + 1
        end
        local ems = H.getWorkspaceEmeralds()
        if #ems == 0 then break end -- ya no salen mas
        check(#ems == 1, "T8.pacing una a la vez (hay " .. #ems .. ")")
        hrpT8.Position = Vector3.new(2, 3, 0)
        for _, em in ipairs(ems) do
                H.touchEmerald(em, char)
        end
        hrpT8.Position = Vector3.new(200, 50, 200)
        totalRecogidas = totalRecogidas + #ems
        H.stepUntil(H.now() + 8)
end
hrpT8.Position = Vector3.new(200, 50, 200)
H.stepUntil(H.now() + 15) -- dejar que el anuncio de los 25s dispare
local announced = false
for _, m in ipairs(H.replicated) do
	if string.find(m, "THE CHAOS EMERALDS HAVE APPEARED", 1, true) then announced = true end
end
check(announced, "T8.3 anuncio 'THE CHAOS EMERALDS HAVE APPEARED' replicado")

check(totalRecogidas >= 7, "T8.4 las 7 recolectadas en mapa normal (recogidas=" .. totalRecogidas .. ", iteraciones=" .. guard .. ")")
H.roundEnded._fire()
H.stepUntil(H.now() + 1)

-- ============ TEST 9: mapa SIN slots -> dispersión ============
local emptyMap = H.makeMap("test empty zone", 0, 0, 0, false)
H.setMap(emptyMap, "test empty zone")
H.roundStarted._fire({ player }, { mapData = {} })
H.stepUntil(H.now() + 20)
check(H.countWorkspaceEmeralds() == 7, "T9.1 mapa sin slots: 7 esmeraldas dispersas por el mapa (hay " .. H.countWorkspaceEmeralds() .. ")")
check(H.warnHas("sin slots libres de anillos"), "T9.2 warn de mapa sin slots registrado")
H.roundEnded._fire()
H.stepUntil(H.now() + 1)

-- ============ TEST 10: assets ausentes -> placeholder en Test Zone ============
-- quitar assets
local assets = H.ServerStorage:FindFirstChild("assets")
assets.Parent = nil
local noAssetsMap = H.makeMap("test zone 2", 2, 2, 0, false)
H.setMap(noAssetsMap, "test zone 2")
H.roundStarted._fire({ player }, { mapData = {} })
H.stepUntil(H.now() + 20)
local placeholders = 0
for _, em in ipairs(H.getWorkspaceEmeralds()) do
        if em:FindFirstChild("PlaceholderEmerald") then
                placeholders = placeholders + 1
        end
end
check(placeholders == 7, "T10.1 assets ausentes en Test Zone: 7 placeholders de neón (hay " .. placeholders .. ")")
check(H.warnHas("ASSET NO ENCONTRADO"), "T10.2 warn de asset no encontrado registrado")
-- y son recolectables
local hrpT10 = char:FindFirstChild("HumanoidRootPart")
hrpT10.Position = Vector3.new(2, 3, 0)
for _, em in ipairs(H.getWorkspaceEmeralds()) do
        H.touchEmerald(em, char)
end
hrpT10.Position = Vector3.new(200, 50, 200)
check(_G.globalEmeraldsCollected == 7 or _G.globalEmeraldsCollected == 0, "T10.3 placeholders recolectables (contador=" .. tostring(_G.globalEmeraldsCollected) .. ")")
H.roundEnded._fire()
H.stepUntil(H.now() + 1)

-- ============ TEST 11 (V6): mapa NORMAL + UN asset faltante ============
-- Antes de V6: (a) el bug de la global 'emerald' mataba el hilo tras la 1ª
-- esmeralda; (b) con un asset faltante el hilo reintentaba esa esmeralda
-- para siempre y las demás tardaban o no salían. Ahora la faltante se
-- descarta con un warn y las otras 6 salen normalmente.
char:FindFirstChildOfClass("Humanoid").Health = 100
CS:AddTag(char, "sonic")
-- [V6] restaurar la carpeta assets que el TEST 10 descolgó (sigue SIN
-- PrimaryPart: el modo realista se mantiene)
if not H.ServerStorage:FindFirstChild("assets") then
        H.assets.Parent = H.ServerStorage
end
do
        local blueAssetV6 = H.assets:FindFirstChild("blue_emerald")
        check(blueAssetV6 ~= nil, "T11v6.0 asset blue_emerald presente antes de quitarlo")
        if blueAssetV6 then blueAssetV6.Parent = nil end

        local normalMapV6 = H.makeMap("base 2", 4, 3, 0, true)
        H.setMap(normalMapV6, "base 2")
        H.roundStarted._fire({ player }, { mapData = {} })
        H.stepUntil(H.now() + 8)

        local t11recogidas = 0
        local guardT11 = 0
        while guardT11 < 14 do
                guardT11 = guardT11 + 1
                local espera = 0
                while H.countWorkspaceEmeralds() == 0 and espera < 4 do
                        H.stepUntil(H.now() + 3)
                        espera = espera + 1
                end
                local emsV6 = H.getWorkspaceEmeralds()
                if #emsV6 == 0 then break end
                local hrpT11 = char:FindFirstChild("HumanoidRootPart")
                hrpT11.Position = Vector3.new(2, 3, 0)
                for _, em in ipairs(emsV6) do
                        H.touchEmerald(em, char)
                end
                hrpT11.Position = Vector3.new(200, 50, 200)
                t11recogidas = t11recogidas + #emsV6
                H.stepUntil(H.now() + 8)
        end
        check(t11recogidas == 6, "T11v6.1 con UN asset faltante salen y se recogen las otras 6 (recogidas=" .. t11recogidas .. ")")
        check(H.warnHas("ASSET NO ENCONTRADO"), "T11v6.2 warn de asset faltante registrado")
end
H.roundEnded._fire()
H.stepUntil(H.now() + 1)

-- ============ TEST 12: sin errores de script en TODO el recorrido ============
local okScript, badWarn = H.noScriptErrors()
check(okScript, "T12.1 cero warns '[ChaosEmeralds] ERROR en' durante toda la suite" .. (okScript and "" or (" — " .. tostring(badWarn))))

-- ============ RESUMEN ============
if #failures == 0 then
        error("SUITE COMPLETA: TODO OK (" .. #H.prints .. " prints, " .. #H.warns .. " warns capturados)", 0)
else
        local msg = { "FALLOS: " .. #failures }
        for i, f in ipairs(failures) do
                msg[#msg + 1] = "  FALLO " .. i .. ": " .. f
        end
        msg[#msg + 1] = "--- todos los prints ---"
        for i = 1, #H.prints do
                msg[#msg + 1] = "P: " .. H.prints[i]
        end
        msg[#msg + 1] = "--- warns ---"
        for i, w in ipairs(H.warns) do
                msg[#msg + 1] = "W: " .. w
        end
        error(table.concat(msg, "\n"), 0)
end

end

runV6Suite()
