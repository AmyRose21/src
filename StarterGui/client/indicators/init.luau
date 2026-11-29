-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
    setIndicators = function(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16) --[[ Line: 3 ]] --[[ Name: setIndicators ]]
        local l_template_0 = v6:WaitForChild("template")
        local l_list_0 = v6:WaitForChild("list")
        local l_Highlight_0 = Instance.new("Highlight")
        local l_detectors_0 = script.detectors
        local v21 = v7:Clone()
        local v22 = v8:Clone()
        local v23 = nil
        local v24 = nil
        local v25 = nil
        local v26 = require(script.shortcuts)
        local v27 = require(script.directionalIndicators)
        local v28 = require(l_detectors_0.downedDetector)
        local v29 = require(l_detectors_0.indicatedDetector)
        local v30 = require(l_detectors_0.morphedDetector)
        local v31 = require(l_detectors_0.redRingDetector)
        local v32 = require(l_detectors_0.sensorDetector)
        local v33 = require(l_detectors_0.exeDetector)
        local v34 = require(l_detectors_0.abilityDetector)
        local v35 = require(l_detectors_0.hitIndicator)
        local v36 = require(l_detectors_0.teamDetector)
        l_Highlight_0.FillColor = Color3.fromRGB(255, 255, 255)
        l_Highlight_0.Name = "highlight"
        l_Highlight_0.FillTransparency = 0.999
        l_Highlight_0.OutlineTransparency = 1
        if v9:HasTag(v5, "in-game") then
            v6.Visible = true
        else
            v6.Visible = false
        end
        v23 = v0:GetPropertyChangedSignal("Visible"):Connect(function() --[[ Line: 68 ]]
            -- upvalues: v0 (copy), v6 (copy)
            if v0.Visible == false then
                v6.Visible = true
            end
        end)
        v24 = v1:GetPropertyChangedSignal("Visible"):Connect(function() --[[ Line: 79 ]]
            -- upvalues: v1 (copy), v6 (copy)
            if v1.Visible == true then
                v6.Visible = false
            end
        end)
        v25 = v4.Died:Connect(function() --[[ Line: 90 ]]
            -- upvalues: v25 (ref), v9 (copy), v26 (copy)
            v25:Disconnect()
            v25 = nil
            for _, v38 in pairs(v9:GetTagged("morphed")) do
                v26.hideHighlight(v38)
                v26.removeTag(v38)
                v26.removeArrowTag(v38)
            end
        end)
		
		-- [CIRUGÍA DE INYECCIÓN: ACTIVACIÓN DE SOUL SIGHT FIXEADA]
		local soulSightModule = require(l_detectors_0:WaitForChild("soulSight"))
		if soulSightModule then
			soulSightModule.setSoulSight(v5, v15)
		end
		
        v26.setShortcuts(v5, v9, v2, l_Highlight_0, v21, v22, v10, v11, l_template_0, l_list_0)
        v34.setAbilityDetector(v26, v9, v5, v16, v13)
        v35.setHitIndicator(v26, v34, v5, v9)
        v27.setDirectionalIndicators(v3, l_list_0, v6, v12, v9)
        v28.setDownedDetector(v26, v9, v11, v5, v13, l_list_0)
        v29.setIndicatedDetector(v26, v9, v5, v13, v14)
        v30.setMorphedDetector(v26, v9, v14)
        v31.setRedRingDetector(v26, v9, v5, v13, l_list_0)
        v32.setSensorDetector(v26, v35, v9, v12, v5, v4, v15)
        v33.setExeDetector(v26, v32, v9, v5, v4)
        v36.setTeamsDetector(v5, v9, v26)
    end
}