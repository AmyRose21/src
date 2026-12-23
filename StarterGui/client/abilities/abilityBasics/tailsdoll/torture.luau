-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- [TD-TORTURA MENTAL] Slot custom 1 del Tails Doll (antes: risa, tecla Q).
-- El cliente solo avisa al servidor; la posición, las víctimas, la arena y
-- la vida sombra las decide 100% el servidor (others.torture).

local v0 = {}
v0.setTorture = function(v1, v2, v3, v4, v5, v6) --[[ Name: setTorture ]]
    -- v1: Character | v2: HumanoidRootPart | v3: CooldownsModule
    -- v4: CollectionService | v5: cooldowns folder | v6: AbilityRemote
    v0.torture = function(v7) --[[ Name: torture ]]
        -- upvalues: v3 (copy), v5 (copy), v0 (ref)
        if v7 == Enum.UserInputState.Begin and v3.checkForCooldowns(v5, "tailsdollTortureCooldown") == false then
            v0.callTorture()
        end
    end
    v0.callTorture = function() --[[ Name: callTorture ]]
        -- upvalues: v6 (copy), v3 (copy), v5 (copy)
        v6:FireServer("torture")
        v3.secureLocalCooldowns(v5, "tailsdollTortureCooldown")
    end
    v0.cancelTorture = function() --[[ Name: cancelTorture ]]

    end
end
return v0
