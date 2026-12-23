-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
local v1 = require(script.shortcuts)

-- [NUEVO] Gestor de saltos aleatorios para Amy Prime
local lastAmyJumpIdx = 0
local AMY_PRIME_JUMPS = {
    80790788931180,
    76180153534043,
    136461900249322,
    124430463131661,
    119614050673131,
    99341266252028,
    123915290940218,
    80297251732231
}

v0.setPlayerSounds = function(v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, _, v13, v14, v15)
	-- [FIX MULTI-SOUND DEFINITIVO] Matar eventos viejos al recargar
	if _G.ActiveAudioConns then
		for _, c in ipairs(_G.ActiveAudioConns) do
			if c then c:Disconnect() end
		end
	end
	_G.ActiveAudioConns = {}

    -- [SESION 17 — PURSUITCORE] Los rigs R15 anidados (Dante) NO tienen carpetas
    -- R6 "leg1"/"leg2": el WaitForChild sin timeout se colgaba AQUI y mataba en
    -- silencio todo el cableado posterior del animator (animator/init.luau 162+:
    -- movement.setMovementAttributes = el gestor de WalkSpeed/canMove/canRun ->
    -- Dante se quedaba SIN control de velocidad y congelado si algo ponia su
    -- WalkSpeed en 0). Busca con timeout corto y sigue sin sonidos de pies para
    -- los rigs que no los tienen (los efectos de zapato solo aplican a shadow,
    -- que SI tiene leg1/leg2).
    local l_leg1_0 = v2:FindFirstChild("leg1") or v2:WaitForChild("leg1", 2)
    local l_leg2_0 = v2:FindFirstChild("leg2") or v2:WaitForChild("leg2", 2)
    local v18 = nil
    local v19 = nil
    local v20 = nil
    local v21 = nil
	local v22 = nil
	local v23 = false
    local v24 = nil
    local v25 = nil
    local v26 = nil
    local v27 = nil
    local v28 = nil
    local v29 = nil
    local v30 = nil
    local v31 = nil
    local v32 = nil
	local v33 = nil
	
	v1.setShortcuts(v14, v3, v4, v8, v9, v10, v5, v11, v15, v13)
	
    for _, v35 in pairs(v5:GetTagged("morphed")) do
        if v35 ~= v2 then
            v1.setTargetSounds(v35)
        end
	end
	
	v1.setTargetSounds(v2)
	
    v18 = v4:WaitForChild("walk")
    v19 = v4:WaitForChild("land")
    v20 = v4:WaitForChild("crawl")
    v21 = v4:WaitForChild("jump")
	v22 = v4:WaitForChild("climb")
	
    v1.updateFootstepSounds(v18, v19, v3.FloorMaterial, v2, v23)
    v1.setCharacterUniqueSounds("amy", "jump", {
        1295417556,
        0.2,
        1
	})

    v1.setCharacterUniqueSounds("amyrosefrontier", "jump", {
        1295417556,
        0.2,
        1
	})
	
    v1.setCharacterUniqueSounds("sally", "jump", {
        1295417556, 
        0.2, 
        1
	})
	
    v1.setCharacterUniqueSounds("rouge", "jump", {
        1295417556, 
        0.2, 
        1
	})
	
    v1.setCharacterUniqueSounds("kolossos", "jump", {
        4732049288, 
        0.8, 
        0.8
	})
	
    v1.setCharacterUniqueSounds("eggman", "jump", {
        1295417556, 
        0.2, 
        1
	})
	
    v1.setCharacterUniqueSounds("metalsonic", "jump", {
        8512645056, 
        0.5, 
        1
	})
	
    v1.linkAnimationFootsteps(v6.walk, v18, 100, 130)
    v1.linkAnimationFootsteps(v6.injuredWalk, v18, 100, 130)
    v1.linkAnimationFootsteps(v6.exeWalk, v18, 100, 130)
    v1.linkAnimationFootsteps(v6.run, v18, 130, 160)
    v1.linkAnimationFootsteps(v6.injuredRun, v18, 130, 160)
    v1.linkAnimationFootsteps(v6.exeRun, v18, 130, 160)
    v1.linkAnimationFootsteps(v6.sprint, v18, 130, 160)
	v1.linkAnimationFootsteps(v7.downedMove, v20, 90, 110)
	
    v24 = v5:GetInstanceAddedSignal("morphed"):Connect(function(v36)
        v1.setTargetSounds(v36)
	end)
	
    v25 = v13.OnClientEvent:Connect(function(v37, v38, v39)
        if v37 ~= v2 and v37:FindFirstChild("HumanoidRootPart") then
            local l_HumanoidRootPart_0 = v37.HumanoidRootPart
            local l_walk_0 = l_HumanoidRootPart_0:FindFirstChild("walk")
			local l_jump_0 = l_HumanoidRootPart_0:FindFirstChild("jump")
			local l_land_0 = l_HumanoidRootPart_0:FindFirstChild("land")
			
			if v39 ~= nil then
				if l_walk_0 and l_land_0 then
					v1.updateFootstepSounds(l_walk_0, l_land_0, v39, v37, v23)
				end
			end
			
            if v38 == "footstep" then
				if l_HumanoidRootPart_0:FindFirstChild("heavy") then
					if l_walk_0 then
						l_walk_0.pitch.Octave = math.random(60, 80) / 100
						l_walk_0.Volume = 0.8
						l_walk_0:Play()
					end
				else
					if l_walk_0 then
						l_walk_0.PlaybackSpeed = math.random(90, 120) / 100
						l_walk_0:Play()
					end
				end
				
                if l_HumanoidRootPart_0:FindFirstChild("cling") or l_HumanoidRootPart_0:FindFirstChild("heavy") then
					local v45 = l_HumanoidRootPart_0:FindFirstChild("cling") or l_HumanoidRootPart_0:FindFirstChild("heavy")
					if v45 then
						v45:Play()
						v45.PlaybackSpeed = math.random(90, 120) / 100
					end
                    return
				end
				
			elseif v38 == "landSound" then
				if l_land_0 then
					l_land_0:Play()
				end
				
			elseif v38 == "softLandSound" then
				if l_land_0 then
					l_land_0.Volume = 0.3
					l_land_0:Play()
					task.delay(1, function()
						v1.updateFootstepSounds(l_walk_0, l_land_0, v39, v37, v23)
					end)
				end
				
			elseif v38 == "jumpSound" then
				if l_jump_0 then
					-- [AMY PRIME JUMP REPLICATION - VOZ EXTRA]
					if v37:GetAttribute("IsAmyPrime") and not v37:GetAttribute("DivaDoll") then
						local availableJumps = {}
						for i, id in ipairs(AMY_PRIME_JUMPS) do
							if i ~= lastAmyJumpIdx then table.insert(availableJumps, i) end
						end
						local chosenIdx = availableJumps[math.random(1, #availableJumps)]
						lastAmyJumpIdx = chosenIdx
						
						local torsoFolder = v37:FindFirstChild("torso")
						local actualTorso = (torsoFolder and torsoFolder:FindFirstChild("torso")) or v37:FindFirstChild("Torso") or l_HumanoidRootPart_0
						
						local voiceSfx = Instance.new("Sound")
						voiceSfx.Name = "AmyPrimeJumpVoice"
						voiceSfx.SoundId = "rbxassetid://" .. tostring(AMY_PRIME_JUMPS[chosenIdx])
						voiceSfx.Volume = 1
						
						-- [FIX AUDIO] Enrutar al gestor de volumen de efectos (SFX)
						local sfxGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
						if sfxGroup then voiceSfx.SoundGroup = sfxGroup end
						
						voiceSfx.Parent = actualTorso
						voiceSfx:Play()
						game:GetService("Debris"):AddItem(voiceSfx, 2)
					end
					
					--[SALTO NORMAL]
					l_jump_0:Play()
				end
            end
        end
	end)
	
    v26 = v6.run.Changed:Connect(function()
        if v5:HasTag(v2, "shadow") then
            if v6.run.IsPlaying then
                v23 = true
                v18.SoundId = "rbxassetid://" .. 121349029137435
                v18.Volume = 0.2
                if l_leg1_0 and l_leg2_0 then
                        l_leg1_0.shoe.effect1.fire.Enabled = true
                        l_leg2_0.shoe.effect2.fire.Enabled = true
                end
            elseif not v6.run.IsPlaying then
                v23 = false
                v1.updateFootstepSounds(v18, v19, v3.FloorMaterial, v2, v23)
                if l_leg1_0 and l_leg2_0 then
                        l_leg1_0.shoe.effect1.fire.Enabled = false
                        l_leg2_0.shoe.effect2.fire.Enabled = false
                end
            end
        end
	end)
	
    v27 = v6.land.Changed:Connect(function()
        if v6.land.IsPlaying then
            v19:Play()
            v13:FireServer("landSound", v3.FloorMaterial)
        end
	end)
	
    v28 = v6.softLand.Changed:Connect(function()
        if v6.softLand.IsPlaying then
            v19.Volume = 0.3
            v19:Play()
            v13:FireServer("softLandSound", v3.FloorMaterial)
            task.delay(1, function()
                v1.updateFootstepSounds(v18, v19, v3.FloorMaterial, v2, v23)
            end)
        end
	end)
	
    v29 = v6.movingLand.Changed:Connect(function()
        if v6.movingLand.IsPlaying then
            v19:Play()
            v13:FireServer("landSound", v3.FloorMaterial)
        end
	end)
	
    v30 = v6.sprint.Changed:Connect(function()
        if v5:HasTag(v2, "tails") then
            if v6.sprint.IsPlaying then
                v23 = true
                v1.updateFootstepSounds(v18, v19, v3.FloorMaterial, v2, v23)
                v18.SoundId = "rbxassetid://" .. 85944927672457
                v18.PlaybackSpeed = 1.2
                v18.Volume = 0.5
                v18:Play()
                v18.Looped = true
            elseif not v6.sprint.IsPlaying then
                v18:Stop()
                v23 = false
                v18.Looped = false
                v1.updateFootstepSounds(v18, v19, v3.FloorMaterial, v2, v23)
            end
        end
	end)
	
    local localJumpDebounce = false
    v31 = v6.jump:GetPropertyChangedSignal("IsPlaying"):Connect(function()
        if v6.jump.IsPlaying then
            if localJumpDebounce then return end
            localJumpDebounce = true
            task.delay(0.3, function() localJumpDebounce = false end)

            --[AMY PRIME JUMP LOCAL - VOZ EXTRA]
            if v2:GetAttribute("IsAmyPrime") and not v2:GetAttribute("DivaDoll") then
                local availableJumps = {}
                for i, id in ipairs(AMY_PRIME_JUMPS) do
                    if i ~= lastAmyJumpIdx then table.insert(availableJumps, i) end
                end
                local chosenIdx = availableJumps[math.random(1, #availableJumps)]
                lastAmyJumpIdx = chosenIdx
                
                local torsoFolder = v2:FindFirstChild("torso")
                local actualTorso = (torsoFolder and torsoFolder:FindFirstChild("torso")) or v2:FindFirstChild("Torso") or v4
                
                local voiceSfx = Instance.new("Sound")
                voiceSfx.Name = "AmyPrimeJumpVoice"
                voiceSfx.SoundId = "rbxassetid://" .. tostring(AMY_PRIME_JUMPS[chosenIdx])
                voiceSfx.Volume = 1
                
                -- [FIX AUDIO] Enrutar al gestor de volumen de efectos (SFX)
                local sfxGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
                if sfxGroup then voiceSfx.SoundGroup = sfxGroup end
                
                voiceSfx.Parent = actualTorso
                voiceSfx:Play()
                game:GetService("Debris"):AddItem(voiceSfx, 2)
            end
            
            -- [SALTO NORMAL]
            v21:Play()
            v13:FireServer("jumpSound", v3.FloorMaterial)
        end
	end)
	
    v32 = v3:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
        v1.updateFootstepSounds(v18, v19, v3.FloorMaterial, v2, v23)
	end)
	
    v33 = v6.climb:GetMarkerReachedSignal("sound"):Connect(function()
        v22.PlaybackSpeed = math.random(90, 120) / 100
        v22:Play()
    end)
    
	--[FIX MULTI-SOUND DEFINITIVO] Guardamos en la memoria para que se limpien luego
	table.insert(_G.ActiveAudioConns, v24)
	table.insert(_G.ActiveAudioConns, v25)
	table.insert(_G.ActiveAudioConns, v26)
	table.insert(_G.ActiveAudioConns, v27)
	table.insert(_G.ActiveAudioConns, v28)
	table.insert(_G.ActiveAudioConns, v29)
	table.insert(_G.ActiveAudioConns, v30)
	table.insert(_G.ActiveAudioConns, v31)
	table.insert(_G.ActiveAudioConns, v32)
	table.insert(_G.ActiveAudioConns, v33)
end
return v0