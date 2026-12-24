--[[
    [DIAGNÓSTICO ESCUDO] — El Vacío Quebrantado
    Verifica EN VIVO el cableado completo de Escudo (shield) y Compartir
    Escudo (shieldShare) por los 3 caminos del juego:
      1. Nativas de Sally (F/Q, remote "abilities" -> sally.luau)
      2. Equipadas del Arsenal V5 (botón -> _G.CastCustomLoadoutSpell
         -> SpellThiefRemote "CastStoredSpell" -> thiefAbilities)
      3. Robadas con V por la Ladrona (mismo remote que las equipadas)

    CÓMO USARLO: equipa (o roba) la habilidad, presiónala y mira el
    checklist. Cada eslabón se enciende cuando llega su evento; si la
    cadena se detiene, el veredicto dice cuál eslabón está roto y qué
    revisar. El mismo veredicto se imprime en la consola (F9).

    NOTA: shieldShare necesita un aliado vivo cerca (no EXE). Si pruebas
    sola en Studio, Compartir Escudo NO hace nada por diseño: no es un bug
    de cableado. Escudo normal (shield) sí se puede probar en solitario.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer

-- ═══════════════ ESTADO DEL DIAGNÓSTICO ═══════════════
local NOMBRES_ESLABONES = {
        "1. Botón -> cast (camino Arsenal)",
        "2. shieldHealth (servidor aceptó)",
        "3. Respuesta del servidor (remote)",
        "4. Burbuja visual (particlesStorage)",
        "5. Cooldown aplicado (HUD)",
}

local sessionActiva = false
local sessionInicio = 0
local resultados = {}
local ultimoHechizo = "?"

local function resetResultados()
        resultados = {}
        for i = 1, #NOMBRES_ESLABONES do
                resultados[i] = "⏳"
        end
end
resetResultados()

-- ═══════════════ PANEL GUI ═══════════════
local panel = Instance.new("ScreenGui")
panel.Name = "DiagnosticoEscudo"
panel.ResetOnSpawn = false
panel.DisplayOrder = 50

local marco = Instance.new("Frame")
marco.Size = UDim2.new(0, 270, 0, 178)
marco.Position = UDim2.new(0, 12, 0.55, 0)
marco.BackgroundColor3 = Color3.fromRGB(18, 23, 33)
marco.BorderSizePixel = 0
marco.Active = true
marco.Parent = panel

local esquina = Instance.new("UICorner")
esquina.CornerRadius = UDim.new(0, 10)
esquina.Parent = marco

local borde = Instance.new("UIStroke")
borde.Color = Color3.fromRGB(255, 201, 51)
borde.Thickness = 1.5
borde.Transparency = 0.25
borde.Parent = marco

local titulo = Instance.new("TextLabel")
titulo.Size = UDim2.new(1, -16, 0, 22)
titulo.Position = UDim2.new(0, 10, 0, 6)
titulo.BackgroundTransparency = 1
titulo.Text = "🛡️ Diagnóstico Escudo"
titulo.TextColor3 = Color3.fromRGB(255, 201, 51)
titulo.Font = Enum.Font.GothamBold
titulo.TextSize = 14
titulo.TextXAlignment = Enum.TextXAlignment.Left
titulo.Parent = marco

local subtitulo = Instance.new("TextLabel")
subtitulo.Size = UDim2.new(1, -16, 0, 14)
subtitulo.Position = UDim2.new(0, 10, 0, 26)
subtitulo.BackgroundTransparency = 1
subtitulo.Text = "Presiona shield / shieldShare y mira la cadena"
subtitulo.TextColor3 = Color3.fromRGB(138, 147, 166)
subtitulo.Font = Enum.Font.Gotham
subtitulo.TextSize = 11
subtitulo.TextXAlignment = Enum.TextXAlignment.Left
subtitulo.Parent = marco

local filas = {}
for i = 1, #NOMBRES_ESLABONES do
        local fila = Instance.new("TextLabel")
        fila.Size = UDim2.new(1, -16, 0, 17)
        fila.Position = UDim2.new(0, 10, 0, 42 + (i - 1) * 17)
        fila.BackgroundTransparency = 1
        fila.Text = "⏳  " .. NOMBRES_ESLABONES[i]
        fila.TextColor3 = Color3.fromRGB(240, 243, 250)
        fila.Font = Enum.Font.Gotham
        fila.TextSize = 12
        fila.TextXAlignment = Enum.TextXAlignment.Left
        fila.Parent = marco
        filas[i] = fila
end

local veredicto = Instance.new("TextLabel")
veredicto.Size = UDim2.new(1, -16, 0, 16)
veredicto.Position = UDim2.new(0, 10, 0, 130)
veredicto.BackgroundTransparency = 1
veredicto.Text = "En espera…"
veredicto.TextColor3 = Color3.fromRGB(138, 147, 166)
veredicto.Font = Enum.Font.GothamBold
veredicto.TextSize = 12
veredicto.TextXAlignment = Enum.TextXAlignment.Left
veredicto.TextWrapped = true
veredicto.Parent = marco

local nota = Instance.new("TextLabel")
nota.Size = UDim2.new(1, -16, 0, 28)
nota.Position = UDim2.new(0, 10, 0, 148)
nota.BackgroundTransparency = 1
nota.Text = "shieldShare necesita un aliado vivo cerca; en solitario no hace nada (por diseño)."
nota.TextColor3 = Color3.fromRGB(138, 147, 166)
nota.Font = Enum.Font.Gotham
nota.TextSize = 10
nota.TextXAlignment = Enum.TextXAlignment.Left
nota.TextWrapped = true
nota.Parent = marco

panel.Parent = localPlayer:WaitForChild("PlayerGui")

-- ═══════════════ RENDER ═══════════════
local function render()
        for i = 1, #NOMBRES_ESLABONES do
                filas[i].Text = resultados[i] .. "  " .. NOMBRES_ESLABONES[i]
                if resultados[i] == "✓" then
                        filas[i].TextColor3 = Color3.fromRGB(120, 255, 140)
                elseif resultados[i] == "✗" then
                        filas[i].TextColor3 = Color3.fromRGB(255, 105, 97)
                else
                        filas[i].TextColor3 = Color3.fromRGB(240, 243, 250)
                end
        end
end

local function setVeredicto(texto, esOk)
        veredicto.Text = texto
        if esOk then
                veredicto.TextColor3 = Color3.fromRGB(120, 255, 140)
        else
                veredicto.TextColor3 = Color3.fromRGB(255, 201, 51)
        end
        print("[Diagnóstico Escudo] " .. texto)
end

-- ═══════════════ SESIONES ═══════════════
local function iniciarSesion(hechizo)
        if sessionActiva and tick() - sessionInicio < 1.5 then
                return -- rebote de doble disparo del mismo paquete de eventos
        end
        sessionActiva = true
        sessionInicio = tick()
        ultimoHechizo = hechizo
        resetResultados()
        render()
        setVeredicto("Probando " .. hechizo .. "…", true)
end

local cerrarSesion -- forward: marcar() la llama para el cierre anticipado (se define abajo)

local function marcar(indice, ok)
        if not sessionActiva then
                iniciarSesion(ultimoHechizo ~= "?" and ultimoHechizo or "escudo")
        end
        if resultados[indice] ~= "✓" then
                resultados[indice] = ok and "✓" or "✗"
                render()
        end
        -- Si ya llegaron todos los eslabones, cerramos antes del timeout.
        local completos = 0
        for i = 1, #resultados do
                if resultados[i] == "✓" then
                        completos += 1
                end
        end
        if completos >= #resultados then
                cerrarSesion()
        end
end

function cerrarSesion()
        if not sessionActiva then
                return
        end
        sessionActiva = false
        local cuenta = 0
        for i = 1, #resultados do
                if resultados[i] == "✓" then
                        cuenta += 1
                end
        end
        if resultados[2] == "✓" and resultados[4] == "✓" then
                setVeredicto("✅ CABLEADO OK (" .. cuenta .. "/" .. #resultados .. "): " .. ultimoHechizo .. " funciona.", true)
        elseif resultados[2] == "✓" and resultados[4] ~= "✓" then
                setVeredicto("⛔ Escudo lógico sí, burbuja NO: falta particlesStorage.<tipo> o torso.torso en el rig.", false)
        elseif resultados[1] == "✓" then
                setVeredicto("⛔ El botón castó pero el servidor NO creó el escudo: gate/cooldown (revisa la consola del servidor).", false)
        else
                setVeredicto("⛔ No llegó ningún evento: el botón no casteó (¿cooldown activo? ¿shieldShare sin aliados cerca?).", false)
        end
end

task.spawn(function()
        while true do
                task.wait(1)
                if sessionActiva and tick() - sessionInicio > 12 then
                        for i = 1, #resultados do
                                if resultados[i] == "⏳" then
                                        resultados[i] = "✗"
                                end
                        end
                        render()
                        cerrarSesion()
                end
        end
end)

-- ═══════════════ ESLABÓN 1: envoltorio de _G.CastCustomLoadoutSpell ═══════════════
task.spawn(function()
        local intentos = 0
        while intentos < 120 do
                local original = _G.CastCustomLoadoutSpell
                if type(original) == "function" then
                        _G.CastCustomLoadoutSpell = function(spellName, inputState)
                                if spellName == "shield" or spellName == "shieldShare" then
                                        if inputState == nil or inputState == Enum.UserInputState.Begin then
                                                iniciarSesion(spellName)
                                                marcar(1, true)
                                        end
                                end
                                return original(spellName, inputState)
                        end
                        print("[Diagnóstico Escudo] Envoltorio instalado sobre _G.CastCustomLoadoutSpell.")
                        break
                end
                intentos += 1
                task.wait(0.5)
        end
end)

-- ═══════════════ ESLABÓN 3: displayPlayers.shieldHealth ═══════════════
task.spawn(function()
        while true do
                local displayFolder = ReplicatedStorage:FindFirstChild("displayPlayers")
                local miDisplay = displayFolder and displayFolder:FindFirstChild(localPlayer.Name)
                if miDisplay then
                        miDisplay.ChildAdded:Connect(function(hijo)
                                if hijo.Name == "shieldHealth" then
                                        marcar(2, true)
                                end
                        end)
                        if miDisplay:FindFirstChild("shieldHealth") then
                                marcar(2, true)
                        end
                        break
                end
                task.wait(0.5)
        end
end)

-- ═══════════════ ESLABÓN 5: cooldowns del HUD ═══════════════
task.spawn(function()
        while true do
                local displayFolder = ReplicatedStorage:FindFirstChild("displayPlayers")
                local miDisplay = displayFolder and displayFolder:FindFirstChild(localPlayer.Name)
                local carpetaCd = miDisplay and miDisplay:FindFirstChild("cooldowns")
                if carpetaCd then
                        carpetaCd.ChildAdded:Connect(function(hijo)
                                if hijo.Name == "sallyShieldCooldown" or hijo.Name == "sallyShieldShareCooldown" then
                                        marcar(5, true)
                                end
                        end)
                        break
                end
                task.wait(0.5)
        end
end)

-- ═══════════════ ESLABONES 2 y 4: remote "abilities" + burbuja en el rig ═══════════════
local function engancharPersonaje(char)
        task.spawn(function()
                local torsoCarpeta = char:WaitForChild("torso", 10)
                local torsoReal = torsoCarpeta and torsoCarpeta:FindFirstChild("torso")
                if torsoReal then
                        torsoReal.ChildAdded:Connect(function(hijo)
                                if hijo.Name == "shield" or hijo.Name == "waterShield" or hijo.Name == "fireShield" then
                                        marcar(4, true)
                                end
                        end)
                        if torsoReal:FindFirstChild("shield") or torsoReal:FindFirstChild("waterShield") or torsoReal:FindFirstChild("fireShield") then
                                marcar(4, true)
                        end
                end
        end)
end

if localPlayer.Character then
        engancharPersonaje(localPlayer.Character)
end
localPlayer.CharacterAdded:Connect(function(char)
        engancharPersonaje(char)
end)

task.spawn(function()
        while true do
                local remotesFolder = ReplicatedStorage:FindFirstChild("remotes")
                local abilitiesRemote = remotesFolder and remotesFolder:FindFirstChild("abilities")
                if abilitiesRemote then
                        abilitiesRemote.OnClientEvent:Connect(function(accion, duracion)
                                if accion == "shield" or accion == "shieldShare" then
                                        marcar(3, true)
                                        if type(duracion) == "number" then
                                                print("[Diagnóstico Escudo] Servidor respondió (" .. accion .. ", " .. duracion .. "s).")
                                        end
                                elseif accion == "deactivateShield" or accion == "deactivateShieldShare" then
                                        print("[Diagnóstico Escudo] Escudo terminado (" .. accion .. "). Ciclo completo OK.")
                                end
                        end)
                        print("[Diagnóstico Escudo] Escuchando el remote 'abilities'.")
                        break
                end
                task.wait(0.5)
        end
end)

print("[Diagnóstico Escudo] Activo. Equipa o roba shield/shieldShare y presiónalo.")
