-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setOverheal = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16) --[[ Line: 3 ]] --[[ Name: setOverheal ]]
    -- upvalues: v0 (copy)
    local v17 = require(script.healLoop)
    v17.setHealLoop(v1, v2, v3, v4, v6, v7, v8, v9, v10, v11, v13.overheal[1], v15)
    
    local l_Value_0 = v16.Value
    local v19 = nil
    local v20 = nil
    local v21 = nil
    local v22 = nil
    local v23 = nil
    
v0.overheal = function(v24)
        if v24 == Enum.UserInputState.Begin then
            -- [FIX] Verificación de que no esté ya activa para evitar atascos visuales
            if v15.checkForCooldowns(v10, "creamOverhealCooldown") == false and v13.overheal[1]:GetAttribute("active") == false then
                v0.callOverheal()
            end
        end
    end
    
    v0.callOverheal = function()
	v12.heal:Play(0.2)
	v13.overheal[1]:SetAttribute("active", true)
	v15.secureLocalCooldowns(v10, "creamOverhealCooldown")
	v14:FireServer("overheal", nil)
	v5:SetAttribute("canJump", false)
	
	-- [AÑADIDO] Seguro contra desincronización y fallos de replicación rápida del servidor
	local currentHealSession = tick()
	v0.latestHealSession = currentHealSession
	task.delay(7.5, function()
		if v0.latestHealSession == currentHealSession and v13.overheal[1]:GetAttribute("active") == true then
			v0.cancelOverheal()
		end
	end)
end
    
    v0.cancelOverheal = function() --[[ Line: 59 ]] --[[ Name: cancelOverheal ]]
        -- upvalues: v12 (copy), v13 (copy), v14 (copy), v5 (copy)
        -- [FIX] Solo cancelamos si visualmente está activa
        if v13.overheal[1]:GetAttribute("active") == true then
            v12.heal:Stop(0.2)
            v13.overheal[1]:SetAttribute("active", false)
            
            -- [FIX CRÍTICO] ELIMINADO: v14:FireServer("cancelOverheal")
            -- El servidor maneja sus propios cooldowns. Enviar esto causaba que 
            -- el cooldown se reseteara a 15s al ser golpeado.
            
            v5:SetAttribute("canJump", true)
        end
    end
    
    local function v25() --[[ Line: 77 ]] --[[ Name: checkForSoloState ]]
        -- upvalues: v6 (copy), v2 (copy), v13 (copy)
        
        -- [FIX] ELIMINADA LA RESTRICCIÓN DE SOLO
        -- Antes, esto desactivaba el botón si #alive == 1.
        -- Ahora siempre lo dejamos habilitado para permitir el "Instant Self-Heal".
        
        if v6:HasTag(v2, "alive") then
            v13.overheal[1].disabled.Visible = false
            v13.overheal[2].disabled.Visible = false
            v13.overheal[1]:SetAttribute("enabled", true)
        end
    end
    
    v19 = v6:GetInstanceRemovedSignal("healing"):Connect(function(v26) --[[ Line: 106 ]]
        -- upvalues: v2 (copy), v0 (ref)
        if v26 == v2 then
            v0.cancelOverheal()
        end
    end)
    
    v20 = v16:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 116 ]]
        -- upvalues: l_Value_0 (ref), v16 (copy), v0 (ref)
        if l_Value_0 - v16.Value >= 5 then
            v0.cancelOverheal()
        end
        l_Value_0 = v16.Value
    end)
    
    -- Mantenemos las conexiones por si en el futuro quieres cambiar iconos/texto según el estado
    v21 = v6:GetInstanceAddedSignal("alive"):Connect(v25)
    v22 = v6:GetInstanceRemovedSignal("alive"):Connect(v25)
    v23 = v6:GetInstanceRemovedSignal("downed"):Connect(v25)
    v25()
end
return v0