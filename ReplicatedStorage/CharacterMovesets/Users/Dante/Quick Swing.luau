--!nonstrict
-- [PURSUITCORE ADAPTADO — SESION 35] Users/Dante/Quick Swing ==================
-- Fuente: dump del juego original (nucleo.rar, UniversalSynSaveInstance),
-- StarterGui/CharacterMovesets/Users/Dante/Quick Swing.luau (90 lineas).
-- Adaptado a NUESTRA version propia de pursuitcore (TD + puente):
--
-- QUE HACE EL ORIGINAL:
--   * E (Keybind): golpe frontal con la HEROSBLADE. Alterna Swing1/Swing2
--     (hijos Sound dentro de Character.Weapon) y reproduce anim + sonidos.
--   * Solo ejecuta si WingbeatReady == false (no en pleno vuelo del
--     Wingbeat): si esta VOLANDO, NO ATACA (protege al vuelo).
--   * Al golpear: IFrames 0.8 (mini-invulnerabilidad), indicador
--     "Invulnerable" 1.2 s, cooldown 22 s, hitbox 4x5x6 @ offset (0,0,-2)
--     rango 15, stun escalado por UserStacks (1 - 0.1*(stacks-1)) o 2 si
--     vas solo contra el terminator, knockback 25, puntos XP.
--   * Si la victima esta en workspace.Players.Zombies: cooldown /= 2.
--
-- ADAPTACION (misma logica, rutas TD):
--   * Cooldowns/Variables/UserStacks: ya provisionados por statsProvider y
--     pursuitHost (SESION 19); el ticker de cooldowns/IFrames llega en la
--     SESION 35 (pursuitHost) — antes el 22 quedaba clavado para siempre.
--   * #game.Teams.Users:GetPlayers() <= 1: el host crea el Team Users
--     (AutoAssignable=false) pero NADIE lo asigna en TD, asi que ese conteo
--     siempre daba 0 y el stun doble nunca disparaba. Equivalente TD:
--     contar los SUPERVIVIENTES vivos del servidor (tags "survivor"/"alive"
--     sin "dead"/"downed"); si queda 1 (LMS real), stun doble como en el
--     original.
--   * v1.Parent.Parent == workspace.Players.Zombies: en TD las victimas
--     validas son exe/minion (killer-side); "Zombies" no existe como contenedor
--     de jugadores. Equivalente: la victima tiene tag "minion" o "exe"
--     (cualquier no-EXE copiado/zombie cuenta para la MITAD del cooldown,
--     fiel al espíritu del original: golpear al bando enemigo de apoyo).
--   * El hitbox module adaptado devuelve la parte cuya .Parent es el MODELO
--     victima (Hurtbox del rig); Stats del proxy se resuelve con
--     resolveStatsContainer del DamageModule adaptado.
--   * datamanager.AwardPointsAndXP: stub no-op (Server/ProfileFolder).
-- ============================================================================

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
statusmodule = require(game.ReplicatedStorage.GameModules.StatusEffectIndicators)

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

swing = 1

-- [SESION 35] Conteo equivalente al "#game.Teams.Users:GetPlayers() <= 1"
-- del original: en TD no hay Team Users activo; un User de PursuitCore va
-- "solo" cuando queda UN unico superviviente vivo (situacion LMS). Fiel al
-- original: en esa situacion el stun se DOBLA.
local function soloSurvivor(): boolean
	if runservice:IsServer() ~= true then
		return false
	end
	local alive = 0
	for _, plr in ipairs(game.Players:GetPlayers()) do
		local char = plr.Character
		if char and char.Parent
			and (char:HasTag("survivor") or char:HasTag("alive"))
			and not char:HasTag("dead") and not char:HasTag("downed") then
			alive += 1
		end
	end
	return alive <= 1
end

-- [SESION 35] La victima es "zombi" a efectos del cooldown reducido:
-- en TD el bando enemigo del usuario es el killer side (exe/minion).
-- El original rebajaba el cooldown a la MITAD al golpear a un Zombie.
local function victimIsKillerSide(victimModel: any): boolean
	return typeof(victimModel) == "Instance"
		and victimModel:IsA("Model")
		and (victimModel:HasTag("exe") or victimModel:HasTag("minion"))
end

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 1,
        Icon = "rbxassetid://93128054651045",
        LayoutOrder = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.E
    },
    Function = function(p1) -- Function | line: 28
        local Character = p1.Character
        local UserStacks = game.ReplicatedStorage.GameData.UserStacks

        if swing == 1 then
            swing = 2
        elseif swing == 2 then
            swing = 1
        end

        if runservice:IsServer() == true then
            if Character.Stats.Variables:FindFirstChild("WingbeatReady").Value == false then
                Character.Stats.IFrames.Value = 0.8
                statusmodule.AddStatusEffectIndicator(p1, "Invulnerable", "rbxassetid://11322093465", 1.2)
                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 22
                task.delay(0.1, function() -- line: 44
                    -- upvalues: p1 (copy), Character (copy), UserStacks (copy)
                    for _, child in pairs(Character.Weapon:GetChildren()) do
                        if child:IsA("Sound") and child.Name == "Swing" .. swing then
                            child:Play()
                        end
                    end

                    coroutine.resume(coroutine.create(function() -- line: 53
                        -- upvalues: Character (copy)
                        Character.Weapon:FindFirstChild("UpperFire", true).Enabled = true
                        Character.Weapon:FindFirstChild("UpperTrail", true).Enabled = true
                        task.wait(0.2)
                        Character.Weapon:FindFirstChild("UpperFire", true).Enabled = false
                        Character.Weapon:FindFirstChild("UpperTrail", true).Enabled = false
                    end))

                    local v1 = hitboxmodule.createHitbox(p1, Vector3.new(4, 5, 6), CFrame.new((Vector3.new(0, 0, -2))), 15)

                    if not v1 then
                        return
                    end

                    for _, child in pairs(Character.Weapon:GetChildren()) do
                        if child:IsA("Sound") and child.Name == "Hit" then
                            child:Play()
                        end
                    end

                    -- [SESION 35] stun escalado por stacks (original) o doble
                    -- en LMS-equivalente (antes: #Teams.Users<=1, via TD real)
                    local v2 = 1 - 0.1 * (UserStacks:FindFirstChild("Dante").Value - 1)

                    if soloSurvivor() then
                        v2 = 2
                    end

                    -- [SESION 35] cooldown a la MITAD al golpear al bando
                    -- enemigo (antes: v1.Parent.Parent == workspace.Players.Zombies)
                    if victimIsKillerSide(v1.Parent) then
                        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value /= 2
                    end

                    damagemodule.Stun(v1.Parent, v2, 25, p1.Character.HumanoidRootPart.Position, p1)
                    datamanager.AwardPointsAndXP(p1, "Dante", 5, 15, "Stunned the terminator")
                end)
            end
        elseif Character.Stats.Variables:FindFirstChild("WingbeatReady").Value == false then
            animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Swing" .. swing)):Play()
        end
    end
}
