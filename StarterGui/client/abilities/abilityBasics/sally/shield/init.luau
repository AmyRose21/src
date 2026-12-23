-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setShield = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16) --[[ Line: 3 ]] --[[ Name: setShield ]]
    -- upvalues: v0 (copy)
    local v17 = nil
    require(script.shieldShareLoop).setShieldShareLoop(v1, v2, v4, v5, v6, v7, v8, v9, v10, v11, v12.shield[1], v15)
	v0.shield = function(v18)
		if v18 == Enum.UserInputState.Begin and v15.checkForCooldowns(v10, "sallyShieldCooldown") == false then
			v0.callShield()

			-- CAMBIO: Solo activar enfriamiento local si NO es sallytrue
			if not v1:HasTag("sallytrue") then
				v15.secureLocalCooldowns(v10, "sallyShieldCooldown")
			end
		end
	end
    v0.callShield = function(v19) --[[ Line: 27 ]] --[[ Name: callShield ]]
        -- upvalues: v16 (copy), v12 (copy), v14 (copy), v13 (copy), v15 (copy), v3 (copy)
        local v20 = v16.requestShieldType()
        local v21 = nil
        local v22 = nil
        if v19 ~= nil then
            v12.shieldShare[1]:SetAttribute("active", true)
            v14:FireServer("shieldShare", v19, v20)
        else
            v12.shield[1]:SetAttribute("active", true)
            v14:FireServer("shield", v20)
        end
        v21 = v13.shield.Stopped:Connect(function() --[[ Line: 56 ]]
            -- upvalues: v15 (ref), v21 (ref), v22 (ref)
            v15.disconnectStuff({
                v21,
                v22
            })
        end)
        v22 = v13.shield:GetMarkerReachedSignal("pressed"):Connect(function() --[[ Line: 63 ]]
            -- upvalues: v3 (ref), v14 (ref), v15 (ref), v22 (ref)
            v3.devicePressed:Play()
            v14:FireServer("playShieldSound")
            v15.disconnectStuff({
                v22
            })
        end)
        v13.shield:Play(0.1)
    end
    v0.cancelShield = function() --[[ Line: 80 ]]
        -- upvalues: v14 (copy)
        v14:FireServer("cancelShield")
    end
    v17 = v14.OnClientEvent:Connect(function(v23, v24)
	if v23 == "shield" or v23 == "shieldShare" then
		v12[v23][1]:SetAttribute("charging", true)
		v12[v23][1].charging.Visible = true
		v24 = v24 + 1
		for _ = v24, 0, -1 do
			if v24 > 0 and v12[v23][1].charging.Visible == true then
				v24 = v24 - 1
				v12[v23][1].charging.text.Text = v24
				task.wait(1)
			end
		end
		-- [AÑADIDO] Ocultar indicador y limpiar atributo al finalizar el conteo
		v12[v23][1].charging.Visible = false
		v12[v23][1]:SetAttribute("charging", false)
		return
	elseif v23 == "deactivateShield" then
		v12.shield[1]:SetAttribute("active", false)
		v12.shield[1]:SetAttribute("charging", false)
		-- [AÑADIDO] Asegurar limpieza visual al desactivarse
		if v12.shield[1]:FindFirstChild("charging") then
			v12.shield[1].charging.Visible = false
		end
		return
	else
		if v23 == "deactivateShieldShare" then
			v12.shieldShare[1]:SetAttribute("active", false)
			v12.shieldShare[1]:SetAttribute("charging", false)
			-- [AÑADIDO] Asegurar limpieza visual al desactivarse
			if v12.shieldShare[1]:FindFirstChild("charging") then
				v12.shieldShare[1].charging.Visible = false
			end
		end
		return
	end
end)
end
return v0