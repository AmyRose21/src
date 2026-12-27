-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

-- [SESION 36] ARRANQUE A PRUEBA DE CARRERAS DE REPLICA ========================
-- POR QUE NO APARECIAN LOS BOTONES (icono/tecla) EN TD: este script hacia
-- TRES lecturas DIRECTAS (sin espera) en el PRIMER frame del clon del
-- Backpack, y el clon arranca a la vez que el morph server-side replica:
--   1) line 7  player.PlayerGui.GameGUI     -> si GameGUI aun no replico:
--      "GameGUI is not a valid member of PlayerGui" -> SCRIPT MUERTO -> 0 botones.
--   2) line 69 char.Stats.Cooldowns          -> si Stats aun no replico:
--      "attempt to index nil" -> MUERE el for de botones -> 0 botones.
--   3) line 88 script.ServerRemote            -> si falta el RemoteEvent en
--      la copia de Studio -> MUERE el for -> 0 botones.
-- Las TRES esperan AHORA (WaitForChild con timeout generoso y aviso en
-- consola si algo falta), y ServerRemote se RESUELVE con FindFirstChild
-- (si no existe, el gating propio del InputControl sigue: simplemente no
-- habra eco del server, que ya nadie escucha en TD — ver pursuitHost S36).
-- Rollback: devolver s36_previo.txt (copia en el zip de la sesion).
-- ============================================================================
player = game.Players.LocalPlayer
char = player.Character
gui = player.PlayerGui:WaitForChild("GameGUI", 30) -- [S36] antes: index directo (carrera)
if not gui then
    warn("[PursuitCore] InputControl: GameGUI no aparecio en 30 s (¿falta en PlayerGui?) — abortando sin error.")
    return
end
task.wait(1)
-- [S36] re-leer el character TRAS la espera (pudo cambiar por respawn) y
-- esperar Stats (carrera #2): sin esto el for de botones muere en char.Stats.
char = player.Character or char
local statsOk = false
if char then
    statsOk = (char:WaitForChild("Stats", 30) ~= nil)
end
if not statsOk then
    warn("[PursuitCore] InputControl: Stats del personaje no aparecio en 30 s — el InputControl seguira (los cooldowns locales no contaran).")
end
-- [S11 + S26] PursuitTeam bridge + sin cooldown de salto propio
	teammovesets = game.ReplicatedStorage.CharacterMovesets:FindFirstChild(char:GetAttribute("PursuitTeam") or char.Parent.Name)
tweenservice = game:GetService("TweenService")
ConsoleControls = {
    ["Enum.KeyCode.Q"] = Enum.KeyCode.ButtonR1,
    ["Enum.KeyCode.E"] = Enum.KeyCode.ButtonL1,
    ["Enum.KeyCode.R"] = Enum.KeyCode.ButtonY,
    ["Enum.KeyCode.F"] = Enum.KeyCode.ButtonR2,
    ["Enum.KeyCode.Space"] = Enum.KeyCode.ButtonA
}
ConsoleIcons = {
    ["Enum.KeyCode.ButtonY"] = "rbxassetid://139550923306439",
    ["Enum.KeyCode.ButtonL1"] = "rbxassetid://128980838145707",
    ["Enum.KeyCode.ButtonR1"] = "rbxassetid://121626244853529",
    ["Enum.KeyCode.ButtonR2"] = "rbxassetid://135917716785901",
    ["Enum.KeyCode.ButtonA"] = "rbxassetid://125143673756250"
}

if teammovesets then
    deb = false
    char.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
    char.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)

    local Value

    if teammovesets.Name == "Users" or teammovesets.Name == "Zombies" then
        Value = player.PlayerGui.LobbyGUI.SelectedUser.Value

        if teammovesets.Name == "Users" then
            gui.AbilityFrame.ExtraControls.Visible = true
        end
    else
        Value = player.PlayerGui.LobbyGUI.SelectedTermi.Value
    end

    if teammovesets.Name ~= "Zombies" or teammovesets:FindFirstChild(Value) then
        moveset = require(teammovesets:FindFirstChild(Value))
    else
        moveset = require(teammovesets.General)
    end

    uis = game:GetService("UserInputService")

    for _, v1 in pairs(moveset) do
        local v2 = false
        local clone = gui.AbilityFrame.Ability:Clone()

        clone.Parent = gui.AbilityFrame
        clone.Visible = true
        clone.Name = v1.Stats.Name
        clone.AbilityName.Text = v1.Stats.Name
        clone.Keybind.Text = v1.Stats.Keybind.Name
        clone.Icon.Image = v1.Stats.Icon
        clone.LayoutOrder = v1.Stats.LayoutOrder

        if player.PlayerGui.LobbyGUI.Device.Value == "Console" then
            clone.Keybind.XboxIcon.Visible = true
            clone.Keybind.XboxIcon.Image = ConsoleIcons[tostring(ConsoleControls[tostring(v1.Stats.Keybind)])]
        end

        -- [S36] carrera #2 arreglada: char.Stats puede no haber replicado
        -- todavia (statsProvider corre server-side en el morph). Sin esto,
        -- "attempt to index nil with 'Cooldowns'" mataba el for y CERO
        -- botones aparecian. Esperamos; si tampoco esta, el boton se crea
        -- igual (sin conteo de cooldown en vivo, pero visible y usable).
        local v4 = nil
        do
            local statsFolder = char:FindFirstChild("Stats")
            if statsFolder then
                local cds = statsFolder:FindFirstChild("Cooldowns") or statsFolder:WaitForChild("Cooldowns", 10)
                if cds then
                    v4 = cds:FindFirstChild(v1.Stats.Name) or cds:WaitForChild(v1.Stats.Name, 10)
                end
            end
        end
        if not v4 then
            warn("[PursuitCore] InputControl: Stats.Cooldowns de '" .. tostring(v1.Stats.Name) .. "' no aparecio — boton visible sin conteo.")
        end

        if v4 then
        v4.Changed:Connect(function() -- line: 73
            -- upvalues: clone (copy), v4 (copy)
            if not (v4.Value > 0) then
                clone.Text = ""
                clone.Icon.ImageColor3 = Color3.new(1, 1, 1)

                return
            end

            clone.Text = if v4.Value <= 5 then math.ceil(v4.Value * 10) / 10 else math.ceil(v4.Value)
            clone.Icon.ImageColor3 = Color3.new(0.5, 0.5, 0.5)
        end)
        end

        local n1 = 0
        local n2 = 0
        local v7 = false

        -- [S36] carrera #3 arreglada: script.ServerRemote solo si existe (el
        -- original se perdio con el dump; la guia S11 decia crearlo vacio —
        -- si la copia de Studio no lo tiene, esto ya no mata el for).
        local serverRemote = script:FindFirstChild("ServerRemote")
        local serverRemoteConn = nil
        if serverRemote and serverRemote:IsA("RemoteEvent") then
        serverRemote.OnClientEvent:Connect(function(p1) -- line: 98
            -- upvalues: v1 (copy)
            if p1.Stats.Name ~= v1.Stats.Name then
                return
            end

            local v8 = if v1.Stats.Debounce then v1.Stats.Debounce else 0.2

            task.wait(v8)
            deb = false
        end)
        end -- [S36] cierra 'if serverRemote' (OnClientEvent solo si existe)

        local function ActivateMove(p2) -- line: 109
            -- upvalues: v2 (ref), clone (copy), v1 (copy), v4 (copy), n1 (ref), n2 (ref), v7 (ref)
            -- [S36] v4 puede no existir (Stats sin replicar): sin Cooldown
            -- provisto, tratamos el move como LISTO (sin conteo, no bloqueado
            -- para siempre) — antes 'v4.Value' con v4 nil mataba el input.
            if clone.Visible ~= true or not (v4 == nil or v4.Value <= 0) or not (char.Stats.StunTime.Value <= 0) or os.clock() - n2 < 0.01 then
                return
            end

            if deb == false and v7 == false and v2 == false then
                deb = true
                clone.click:Play()
                clone.Icon.Size = UDim2.new(0.65, 0, 0.65, 0)
                clone.Icon.Rotation = 5 * math.random(-1, 1)
                tweenservice:Create(clone.Icon, TweenInfo.new(0.15, Enum.EasingStyle.Back), {
                    Rotation = 0,
                    Size = UDim2.new(1, 0, 1, 0)
                }):Play()
                clone.Splatter.Size = UDim2.new(1.35, 0, 1.35, 0)
                tweenservice:Create(clone.Splatter, TweenInfo.new(0.15, Enum.EasingStyle.Back), {
                    Size = UDim2.new(1, 0, 1, 0)
                }):Play()
                v2 = true

                if (not v1.Stats.Held or v1.Stats.Held and v1.Stats.Held == false) and v1.Stats.Keybind.Name ~= "Space" and v1.Stats.Name ~= "Pistol" then
                    v7 = true
                end

                n2 = os.clock()

                if not p2 or p2 ~= true then
                    v1.Function(game.Players.LocalPlayer)
                    script.ServerRemote:FireServer(v1)
                end

                n1 += 1

                if n1 >= 2 then
                    player:Kick("ability overuse most likely from lag detected please rejoin thx")
                end

                local Debounce

                if v1.Stats.Debounce then
                    Debounce = v1.Stats.Debounce

                    if Debounce <= 0 then
                        deb = false
                    end
                else
                    Debounce = 0.2
                end

                if not v1.Stats.Held or v1.Stats.Held == false then
                end

                task.delay(Debounce, function() -- line: 159
                    -- upvalues: v2 (ref)
                    v2 = false
                end)
                coroutine.resume(coroutine.create(function() -- line: 172
                    -- upvalues: v4 (copy), v7 (ref)
                    local n3 = 0

                    repeat
                        task.wait(0.1)
                        n3 += 0.1
                    until (v4 == nil or v4.Value > 0) or n3 >= 1 -- [S36] v4 nil-safe

                    v7 = false
                end))
                n1 -= 1
            end
        end

        local v9 = false

        clone.Activated:Connect(function() -- line: 189
            -- upvalues: v1 (copy), ActivateMove (copy), v9 (ref)
            if player.Character.Humanoid.Health > 0 then
                if not v1.Stats.Held or v1.Stats.Held ~= true then
                    if deb == false then
                        ActivateMove()
                    end
                elseif v9 == true then
                    v9 = false
                    v1.FunctionEnd(game.Players.LocalPlayer)
                    script.ServerRemote:FireServer(v1, "holdend")
                elseif v9 == false then
                    v9 = true
                    ActivateMove()
                end
            end
        end)
        uis.InputBegan:Connect(function(p3, p4) -- line: 209
            -- upvalues: v1 (copy), ActivateMove (copy)
            if p4 ~= false or not (player.Character.Humanoid.Health > 0) or deb ~= false then
                return
            end

            local v10 = if p3.UserInputType == Enum.UserInputType.MouseButton1 or p3.KeyCode == Enum.KeyCode.ButtonR2 then v1.Stats.Mouse1 == true and v1.Stats.Keybind ~= Enum.KeyCode.Space or p3.KeyCode == v1.Stats.Keybind or ConsoleControls[tostring(v1.Stats.Keybind)] == p3.KeyCode else p3.KeyCode == v1.Stats.Keybind or ConsoleControls[tostring(v1.Stats.Keybind)] == p3.KeyCode

            if v10 == true then
                ActivateMove()
            end
        end)
        uis.InputEnded:Connect(function(p5, _) -- line: 231
            -- upvalues: v1 (copy)
            if not v1.Stats.Held or v1.Stats.Held ~= true then
                return
            end

            local v11 = if p5.UserInputType == Enum.UserInputType.MouseButton1 or p5.KeyCode == Enum.KeyCode.ButtonR2 then v1.Stats.Mouse1 ~= true and p5.KeyCode ~= v1.Stats.Keybind and ConsoleControls[tostring(v1.Stats.Keybind)] ~= p5.KeyCode else p5.KeyCode ~= v1.Stats.Keybind and ConsoleControls[tostring(v1.Stats.Keybind)] ~= p5.KeyCode

            if v11 == false then
                v1.FunctionEnd(game.Players.LocalPlayer)
                script.ServerRemote:FireServer(v1, "holdend")
            end
        end)
        char.Humanoid:GetPropertyChangedSignal("Jump"):Connect(function() -- line: 252
            -- upvalues: v1 (copy), ActivateMove (copy)
            if char.Humanoid.Jump == true and v1.Stats.Keybind == Enum.KeyCode.Space then
                ActivateMove()
            end
        end)
    end
end

uis.InputBegan:Connect(function(p7, p8) -- line: 263
    if p8 == false and player.Character.Humanoid.Health > 0 and (p7.KeyCode == Enum.KeyCode.G or p7.KeyCode == Enum.KeyCode.ButtonB) and player.Character.Stats.Carry.Value ~= nil then
        script.ServerRemote:FireServer("DropCarrying")
    end
end)
player.PlayerGui.GameGUI.AbilityFrame.ExtraControls.Drop.MouseButton1Click:Connect(function() -- line: 271
    if player.Character.Stats.Carry.Value ~= nil then
        script.ServerRemote:FireServer("DropCarrying")
    end
end)
-- [SESION 26] BLOQUE DE COOLDOWN DE SALTO ELIMINADO =========================
-- WHY: este bloque apagaba el estado Jumping 1.5 s tras cada salto (y tras
-- cada salto MUERTO), compitiendo con el SetJumpCooldown del TD (1.8 s)
-- sobre el MISMO Humanoid: dos escritores = carrera = salto intermitente.
-- Dante usa SOLO el salto nativo del TD (keepJumpActive S22 ya lo incluye
-- via tag pursuitcore). Abilities Q/E/F, barra, carry/drop, downed: intactos.
-- Rollback: devolver s26_bloque_eliminado.txt. Archivo canonico en git:
-- ReplicatedStorage/CharacterMovesets/InputControl/init.client.luau
-- ===========================================================================
char.Humanoid.AttributeChanged:Connect(function(p10) -- line: 296
    if p10 ~= "Downed" or char.Humanoid:GetAttribute("Downed") ~= true or not (char.Humanoid:GetAttribute("Downs") > 0) then
        return
    end

    char.Humanoid:GetAttribute("TempHealth")

    local LinearVelocity, Attachment

    coroutine.resume(coroutine.create(function() -- line: 301
        -- upvalues: LinearVelocity (ref), Attachment (ref)
        repeat
            task.wait()
        until char.HumanoidRootPart:FindFirstChildOfClass("BodyVelocity") == nil

        Attachment = Instance.new("Attachment", char.HumanoidRootPart)
        LinearVelocity = Instance.new("LinearVelocity", char.HumanoidRootPart)
        LinearVelocity.Attachment0 = Attachment
        LinearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
        LinearVelocity.MaxAxesForce = Vector3.new(5E+05, 0, 5E+05)
        LinearVelocity.Name = "DyingBV"
    end))

    repeat
        local TempHealth = char.Humanoid:GetAttribute("TempHealth")

        if LinearVelocity ~= nil then
            local v12 = char.HumanoidRootPart.CFrame.LookVector * char.Humanoid.MoveDirection.Magnitude * 2

            LinearVelocity.VectorVelocity = v12
        end

        task.wait()
    until TempHealth <= 0 or char.Humanoid:GetAttribute("Downed") == false

    if LinearVelocity ~= nil then
        LinearVelocity:Destroy()
        Attachment:Destroy()
    end
end)
char.Head:WaitForChild("UsernameLabel", 1e999).Enabled = false
