local v0 = {}
v0.setAbilities = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42)
        local l_abilitiesScreen_0 = v18:WaitForChild("abilitiesScreen")
        local l_regular_0 = l_abilitiesScreen_0:WaitForChild("regular")
        local l_abilityTemplate_0 = l_abilitiesScreen_0:WaitForChild("abilityTemplate")
        local l_mobile_0 = l_abilitiesScreen_0:WaitForChild("mobile")
        local _ = l_abilitiesScreen_0:WaitForChild("templateButton")
        local l_abilityBasics_0 = script.abilityBasics
        local l_v6_Attribute_0 = v6:GetAttribute("currentActiveDevice") -- "computer", "mobile", "xbox"
        local v49 = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
        local v50 = require(l_abilityBasics_0) -- Nivel 2: Router de personajes
        local v51 = require(script.shortcuts)
        local v52 = require(script.extras)
        local v53 = {
                "ButtonR1",
                "ButtonR2",
                "ButtonL1",
                "ButtonL2"
        }
        local v54 = nil
        v54 = v12:GetInstanceAddedSignal("morphed"):Connect(function(v55)
                if v55 == v3 then
                        local v56 = v15.findCurrentCharacter(v3, v12)
                        local l_v7_FirstChild_0 = v7:FindFirstChild(v3.Name) -- Carpeta del jugador en DisplayPlayers
                        -- [DANTE PARTE 2 · S54] Los rigs-proxy de PursuitCore (Dante) NO traen
                        -- las carpetas de los dummies del TD (arm1/arm2/head/torso): estos
                        -- 4 WaitForChild se colgaban PARA SIEMPRE con Dante y createAbility nunca
                        -- llegaba a definirse (misma clase de cuelge que S42 en playerSounds).
                        -- Solo tiene leg1/leg2 (compat S42). El resto de personajes conserva
                        -- sus esperas originales intactas.
                        local v58
                        if v56 == "dante" or v12:HasTag(v3, "dante") or v3:FindFirstChild("DanteRig") ~= nil then
                                v58 = {
                                        arm1 = nil,
                                        arm2 = nil,
                                        leg1 = v3:WaitForChild("leg1"),
                                        leg2 = v3:WaitForChild("leg2"),
                                        head = nil,
                                        torso = nil
                                }
                        else
                                v58 = {
                                        arm1 = v3:WaitForChild("arm1"),
                                        arm2 = v3:WaitForChild("arm2"),
                                        leg1 = v3:WaitForChild("leg1"),
                                        leg2 = v3:WaitForChild("leg2"),
                                        head = v3:WaitForChild("head"),
                                        torso = v3:WaitForChild("torso")
                                }
                        end
                        v54:Disconnect()
                        v54 = nil
                        if v41.Value == true then
                                v18.Visible = true -- Mostrar HUD si la ronda está activa
                        end
                        do
                                local l_l_v7_FirstChild_0_0 = l_v7_FirstChild_0
                                local function _()
                                        local v60 = nil
                                        v60 = l_l_v7_FirstChild_0_0.ChildAdded:Connect(function(v61)
                                                if v61.Name == "escaped" then
                                                        v60:Disconnect()
                                                        v60 = nil
                                                        v18.Visible = false
                                                end
                                        end)
                                end
                                if l_l_v7_FirstChild_0_0 ~= nil then
                                        local v63 = nil
                                        do
                                                local l_v63_0 = v63
                                                l_v63_0 = l_l_v7_FirstChild_0_0.ChildAdded:Connect(function(v65)
                                                        if v65.Name == "escaped" then
                                                                l_v63_0:Disconnect()
                                                                l_v63_0 = nil
                                                                v18.Visible = false
                                                        end
                                                end)
                                        end
                                else
                                        local v66 = nil
                                        do
                                                local l_v66_0 = v66
                                                l_v66_0 = v7.ChildAdded:Connect(function(v68)
                                                        if v68.Name == v3.Name then
                                                                l_v66_0:Disconnect()
                                                                l_v66_0 = nil
                                                                l_l_v7_FirstChild_0_0 = v68
                                                                local v69 = nil
                                                                do
                                                                        local l_v69_0 = v69
                                                                        l_v69_0 = l_l_v7_FirstChild_0_0.ChildAdded:Connect(function(v71)
                                                                                if v71.Name == "escaped" then
                                                                                        l_v69_0:Disconnect()
                                                                                        l_v69_0 = nil
                                                                                        v18.Visible = false
                                                                                end
                                                                        end)
                                                                end
                                                        end
                                                end)
                                        end
                                end
                                v52.setExtras(v3, v5, v6, v7, require(script), v15, v30, v51, v16, v14, v12, v13, l_abilitiesScreen_0, v24, v22)
                                v52.setMinionAttackAbility()
                                v52.setSlashBleedout()
                                v52.checkForFrameVisibility()

                                v0.createAbility = function(v72, v73, v74, v75, v76, v77, v78, v79, v80)
                                        local v81 = v7:WaitForChild(v2.Name) -- Carpeta DisplayPlayer local
                                        local _ = v81:WaitForChild("cooldowns")
                                        local l_v73_0 = v73
                                        local l_v9_StringForKeyCode_0 = v9:GetStringForKeyCode(v74)
                                        local l_l_v73_0_0 = l_v73_0
                                        local v86 = l_abilityTemplate_0:Clone() -- PC UI
                                        local l_icon_0 = v86.icon
                                        local l_charging_0 = v86.charging
                                        local l_cooldown_0 = v86.cooldown
                                        local l_currentCooldown_0 = l_cooldown_0.currentCooldown
                                        local l_bind_0 = v86.bind
                                        local l_dualBind_0 = v86.dualBind
                                        local l_abilityText_0 = v86.abilityText
                                        local l_abilityName_0 = v86.abilityName

                                        -- [SOLUCIÓN DE MÓVIL] Ahora sí cuenta correctamente los Frames en vez de ImageButtons
                                        local mobileVisibleCount = 0
                                        for _, child in ipairs(l_mobile_0:GetChildren()) do
                                                if child:IsA("Frame") and child.Name ~= "templateButton" and not child:GetAttribute("IsDummy") then
                                                        mobileVisibleCount = mobileVisibleCount + 1
                                                end
                                        end

                                        local v95 = v16.createMobileButton(v72, v75, tostring("button" .. (mobileVisibleCount + 1)), true, l_mobile_0, true, v80)
                                        local l_charging_1 = v95.charging
                                        local l_cooldown_1 = v95.cooldown
                                        local l_currentCooldown_1 = l_cooldown_1.currentCooldown
                                        local l_button_0 = v95.button
                                        local l_message_0 = l_button_0.message
                                        local v101 = nil
                                        local v102 = nil
                                        local v103 = nil
                                        local v104 = nil
                                        local v105 = nil
                                        local v106 = nil
                                        local v107 = nil
                                        local v108 = nil
                                        local v109 = nil
                                        local v110 = nil
                                        local v111 = nil

                                        local function v113()
                                                if l_v6_Attribute_0 == "computer" then
                                                        l_v73_0 = v73
                                                        l_l_v73_0_0 = l_v73_0
                                                elseif l_v6_Attribute_0 == "xbox" then
                                                        l_v73_0 = v74
                                                        if table.find(v53, (tostring(l_v73_0))) == nil then
                                                                l_l_v73_0_0 = l_v73_0
                                                        else
                                                                local v112 = "Button"
                                                                if tostring(l_v73_0) == "ButtonL1" then
                                                                        v112 = "ButtonLB"
                                                                elseif tostring(l_v73_0) == "ButtonL2" then
                                                                        v112 = "ButtonLT"
                                                                elseif tostring(l_v73_0) == "ButtonR1" then
                                                                        v112 = "ButtonRB"
                                                                elseif tostring(l_v73_0) == "ButtonR2" then
                                                                        v112 = "ButtonRT"
                                                                end
                                                                l_l_v73_0_0 = v112
                                                        end
                                                elseif l_v6_Attribute_0 == "playstation" then
                                                        l_v73_0 = l_v9_StringForKeyCode_0
                                                        l_l_v73_0_0 = l_v73_0
                                                end
                                                if l_v6_Attribute_0 == "mobile" then
                                                        l_abilitiesScreen_0.mobile.Visible = true
                                                        l_abilitiesScreen_0.regular.Visible = false
                                                else
                                                        l_abilitiesScreen_0.regular.Visible = true
                                                        l_abilitiesScreen_0.mobile.Visible = false
                                                end
                                                l_bind_0.Image = "rbxassetid://" .. v15.requestAsset("bindIcons", l_l_v73_0_0)
                                        end

                                        v101 = v6:GetAttributeChangedSignal("currentActiveDevice"):Connect(function()
                                                l_v6_Attribute_0 = v6:GetAttribute("currentActiveDevice")
                                                v113()
                                        end)
                                        v113()

                                        v86.Name = v72
                                        l_bind_0.Image = "rbxassetid://" .. v15.requestAsset("bindIcons", l_l_v73_0_0)
                                        v86.blood.Rotation = math.random(0, 360)
                                        v95.abilityName.Visible = true
                                        v95.abilityName.Text = string.upper(v72)
                                        v86.Visible = true
                                        l_abilityName_0.Text = v72
                                        v86.Parent = l_regular_0

                                        -- [PC POSITION FIX] Evita contarse a sí mismo en los index de Posición
                                        local regularVisibleCount = 0
                                        for _, child in ipairs(l_regular_0:GetChildren()) do
                                                if child:IsA("Frame") and child.Name ~= "abilityTemplate" and not child:GetAttribute("IsDummy") then
                                                        regularVisibleCount = regularVisibleCount + 1
                                                end
                                        end
                                        v86.Size = v15.requestAsset("abilityPositions", regularVisibleCount, 1)
                                        v86.Position = v15.requestAsset("abilityPositions", regularVisibleCount, 2)
                                        l_icon_0.Image = "rbxassetid://" .. v15.requestAsset("abilityIcons", v75)

                                        if v78 == true then
                                                v102 = l_abilityText_0:GetPropertyChangedSignal("Text"):Connect(function()
                                                        l_message_0.Text = l_abilityText_0.Text
                                                end)
                                        end

                                        v103 = v86:GetPropertyChangedSignal("Visible"):Connect(function()
                                                v95.Visible = v86.Visible
                                        end)
                                        v104 = l_icon_0:GetPropertyChangedSignal("ImageColor3"):Connect(function()
                                                l_button_0.ImageColor3 = l_icon_0.ImageColor3
                                        end)
                                        v105 = l_charging_0:GetPropertyChangedSignal("Visible"):Connect(function()
                                                if l_charging_0.Visible == true then
                                                        l_charging_1.Visible = true
                                                        l_charging_1.text.Text = l_charging_0.text.Text
                                                        local v114 = nil
                                                        local v115 = nil
                                                        v114 = l_charging_0.text:GetPropertyChangedSignal("Text"):Connect(function()
                                                                l_charging_1.text.Text = l_charging_0.text.Text
                                                        end)
                                                        v115 = l_charging_0:GetPropertyChangedSignal("Visible"):Connect(function()
                                                                if l_charging_0.Visible == false then
                                                                        l_charging_1.Visible = false
                                                                        v114:Disconnect()
                                                                        v114 = nil
                                                                        v115:Disconnect()
                                                                        v115 = nil
                                                                end
                                                        end)
                                                        return
                                                else
                                                        l_charging_1.Visible = false
                                                        return
                                                end
                                        end)

                                        v106 = l_cooldown_0:GetPropertyChangedSignal("Visible"):Connect(function()
                                                if l_cooldown_0.Visible == true then
                                                        l_cooldown_1.Visible = true
                                                        l_currentCooldown_1.Text = l_currentCooldown_0.Text
                                                        local v116 = nil
                                                        local v117 = nil
                                                        v116 = l_currentCooldown_0:GetPropertyChangedSignal("Text"):Connect(function()
                                                                l_currentCooldown_1.Text = l_currentCooldown_0.Text
                                                        end)
                                                        do
                                                                local l_v116_0, l_v117_0 = v116, v117
                                                                l_v117_0 = l_cooldown_0:GetPropertyChangedSignal("Visible"):Connect(function()
                                                                        if l_cooldown_0.Visible == false then
                                                                                l_cooldown_1.Visible = false
                                                                                l_v116_0:Disconnect()
                                                                                l_v116_0 = nil
                                                                                l_v117_0:Disconnect()
                                                                                l_v117_0 = nil
                                                                        end
                                                                end)
                                                        end
                                                end
                                        end)

                                        local function v124(v120, v121)
                                                if v120 == v72 and v18.Visible == true and (v121 == Enum.UserInputState.Begin or v121 == Enum.UserInputState.End) and v1.CameraSubject == v5 then
                                                        local mappedClass = v56
                                                        if mappedClass == "amyrosefrontier" or mappedClass == "maria" or mappedClass == "amyspectr" then
                                                                mappedClass = "amy"
                                                        elseif mappedClass == "sallytrue" or mappedClass == "sallyspect" then
                                                                mappedClass = "sally"
                                                        elseif mappedClass == "fiona" then
                                                                mappedClass = "rouge"
                                                        elseif mappedClass == "whisper" then
                                                                mappedClass = "silver"
                                                        elseif mappedClass == "tangle" then
                                                                mappedClass = "silver"
                                                        elseif mappedClass == "lilac" then
                                                                mappedClass = "shadow"
                                                        end
                                                        local v122 = l_abilityBasics_0:FindFirstChild(mappedClass)
                                                        if v6:GetAttribute("isDead") == false and v6:GetAttribute("isDowned") == false and (not v12:HasTag(v3, "stunned") or v79 == "stunned") and v86:GetAttribute("enabled") == true and v19.Visible == false and v20.Visible == false and (v81 ~= nil and v81:FindFirstChild("grabbed") == nil or v81 == nil or v79 == "grabbed") and (v81 ~= nil and v81:FindFirstChild("escaped") == nil or v81 == nil) then
                                                                if not v122 or not v122:FindFirstChild(v72) then
                                                                        if _G.CastCustomLoadoutSpell then
                                                                                _G.CastCustomLoadoutSpell(v72, v121)
                                                                        end
                                                                        return
                                                                end
                                                                if v77 == nil then
                                                                        -- SOLUCIÓN: Validamos que la función interna ya se haya registrado antes de llamarla
                                                                        local abilityModule = require(v122[v72])
                                                                        if abilityModule and type(abilityModule[v72]) == "function" then
                                                                                abilityModule[v72](v121)
                                                                        elseif abilityModule then
                                                                                -- [FIX SALLY] Diagnóstico: el módulo nativo cargó pero su función
                                                                                -- de activación no existe (cableado incompleto por setXVariables).
                                                                                -- Antes este fallo era silencioso y las nativas "no funcionaban".
                                                                                warn("[Abilities] Nativa sin cablear: " .. tostring(v72))
                                                                        end
                                                                elseif v77 ~= nil and v77 ~= "empty" then
                                                                        v77(v120, v121)
                                                                end
                                                        end

                                                        local l_l_bind_0_0 = l_bind_0
                                                        if l_dualBind_0.Visible == true then
                                                                l_l_bind_0_0 = l_dualBind_0
                                                        end
                                                        if v121 == Enum.UserInputState.Begin then
                                                                v111 = v13:Create(l_l_bind_0_0, v49, {
                                                                        Size = UDim2.new(0.49, 0, 0.5, 0),
                                                                        Position = UDim2.new(0.27, 0, 0.9, 0)
                                                                })
                                                        elseif v121 == Enum.UserInputState.End then
                                                                v111 = v13:Create(l_l_bind_0_0, v49, {
                                                                        Size = UDim2.new(0.32, 0, 0.33, 0),
                                                                        Position = UDim2.new(0.35, 0, 1, 0)
                                                                })
                                                        end
                                                        v111:Play()
                                                end
                                        end

                                        if v76 == true and v9.KeyboardEnabled then
                                                local v125 = nil
                                                local v126 = nil
                                                v125 = v23.Button1Down:Connect(function()
                                                        if not v9.TouchEnabled then
                                                                v124(v72, Enum.UserInputState.Begin)
                                                        end
                                                end)
                                                v126 = v23.Button1Up:Connect(function()
                                                        if not v9.TouchEnabled then
                                                                v124(v72, Enum.UserInputState.End)
                                                        end
                                                end)
                                                l_bind_0.Visible = false
                                                l_dualBind_0.Visible = true
                                                l_dualBind_0.firstBind.Image = "rbxassetid://" .. v15.requestAsset("bindIcons", v73)
                                        end

                                        v107 = v95.button.MouseButton1Down:Connect(function()
                                                v124(v72, Enum.UserInputState.Begin)
                                        end)
                                        v108 = v95.button.MouseButton1Up:Connect(function()
                                                v124(v72, Enum.UserInputState.End)
                                        end)

                                        v14:BindActionAtPriority(v72, v124, false, 2001, Enum.KeyCode[v73], Enum.KeyCode[v74])

                                        v109 = v5.Died:Connect(function()
                                                if v109 then v109:Disconnect() v109 = nil end
                                                if v86 then v86:Destroy() end
                                        end)

                                        v110 = v86.Destroying:Connect(function()
                                                v14:UnbindAction(v72)
                                                if v110 then v110:Disconnect() v110 = nil end
                                                if v95 then v95:Destroy() end
                                                v111 = nil
                                                if v102 then v102:Disconnect() v102 = nil end
                                                if v103 then v103:Disconnect() end
                                                if v104 then v104:Disconnect() v104 = nil end
                                                if v106 then v106:Disconnect() v106 = nil end
                                                if v101 then v101:Disconnect() v101 = nil end
                                        end)
                                        return {
                                                v86,
                                                v95
                                        }
                                end

                                local ReplicatedStorage = game:GetService("ReplicatedStorage")
                                local remotesFolder = ReplicatedStorage:WaitForChild("remotes")
                                local getConfigFunc = remotesFolder:WaitForChild("GetGUIConfigs", 5)

                                local cloudData = {}
                                if getConfigFunc then
                                        pcall(function()
                                                cloudData = getConfigFunc:InvokeServer() or {}
                                        end)
                                end
                                v0.cloudData = cloudData

                                local SKILL_ICONS_MAP = {
                                        speedBoost = "creamSpeedBoost",
                                        overheal = "creamOverheal",
                                        shield = "sallyShield",
                                        shieldShare = "sallyShieldShare",
                                        switchShields = "sallyShieldSwitch",
                                        punch = "knucklesPunch",
                                        block = "knucklesBlock",
                                        zapper = "eggmanZapper",
                                        jetpack = "eggmanJetpack",
                                        turret = "eggmanTurret",
                                        sensors = "rougeSensors",
                                        slide = "rougeSlide",
                                        flashbang = "rougeFlashbang",
                                        remoteTrap = "rougeRemoteTrap",
                                        grapple = "metalsonicGrapple",
                                        push = "metalsonicPush",
                                        selfDestruct = "metalSonicSelfDestruct",
                                        orb = "silverOrb",
                                        barrier = "silverBarrier",
                                        speedRadius = "silverSpeedRadius",
                                        fireTornado = "blazeFireTornado",
                                        heatWave = "blazeHeatWave",
                                        dropDash = "sonicDropDash",
                                        peelOut = "sonicPeelOut",
                                        grab = "vanillaGrab",
                                        armCannon = "tailsArmCannon",
                                        homingAttack = "shadowHomingAttack",
                                        fly = "tailsFly",
                                        ringBlade = "knucklesPunch",
                                }

                                local function createFakeMobileButton(name)
                                        local frame = Instance.new("Frame")
                                        frame.Name = name
                                        frame.Visible = false
                                        frame:SetAttribute("IsDummy", true)
                                        frame.Parent = l_mobile_0

                                        local disabled = Instance.new("Frame")
                                        disabled.Name = "disabled"
                                        disabled.Parent = frame

                                        local btn = Instance.new("TextButton")
                                        btn.Name = "button"
                                        btn.Parent = frame

                                        local msg = Instance.new("TextLabel")
                                        msg.Name = "message"
                                        msg.Parent = btn

                                        local chg = Instance.new("Frame")
                                        chg.Name = "charging"
                                        chg.Parent = frame
                                        local txt = Instance.new("TextLabel")
                                        txt.Name = "text"
                                        txt.Parent = chg

                                        local cd = Instance.new("Frame")
                                        cd.Name = "cooldown"
                                        cd.Parent = frame
                                        local cur = Instance.new("TextLabel")
                                        cur.Name = "currentCooldown"
                                        cur.Parent = cd

                                        local bld = Instance.new("ImageLabel")
                                        bld.Name = "blood"
                                        bld.Parent = frame

                                        return frame
                                end

                                v0.setupAbilitySlot = function(charName, slotKey, defaultName, keybindPC, keybindXbox, defaultIcon, isDualBind)
                                        local equipName = cloudData["Loadout_" .. charName .. "_" .. slotKey] or "Nativa"

                                        if equipName == "Nativa" then
                                                if string.find(defaultName, "dummy") then
                                                        -- Slot de relleno, creamos los dummies con la estructura segura y les ponemos la Tag IsDummy
                                                        local dummy = l_abilityTemplate_0:Clone()
                                                        dummy.Name = defaultName
                                                        dummy.Visible = false
                                                        dummy:SetAttribute("enabled", false)
                                                        dummy:SetAttribute("IsDummy", true)
                                                        dummy.Parent = l_regular_0

                                                        createFakeMobileButton(defaultName)
                                                else
                                                        -- Habilidad original, la creamos al 100%
                                                        v0.createAbility(defaultName, keybindPC, keybindXbox, defaultIcon, isDualBind or false, nil, true)
                                                end
                                        else
                                                local matchedIcon = SKILL_ICONS_MAP[equipName] or equipName
                                                if not v15.requestAsset("abilityIcons", matchedIcon) then
                                                        matchedIcon = defaultIcon
                                                end

                                                v0.createAbility(equipName, keybindPC, keybindXbox, matchedIcon, false, function(actionName, inputState)
                                                        if _G.CastCustomLoadoutSpell then
                                                                _G.CastCustomLoadoutSpell(equipName, inputState)
                                                        end
                                                end, true)

                                                if not string.find(defaultName, "dummy") then
                                                        -- Evitar INFINITE YIELDS de scripts nativos cuando la habilidad fue reemplazada
                                                        local dummy = l_abilityTemplate_0:Clone()
                                                        dummy.Name = defaultName
                                                        dummy.Visible = false
                                                        dummy:SetAttribute("enabled", false)
                                                        dummy:SetAttribute("IsDummy", true)
                                                        dummy.Parent = l_regular_0

                                                        createFakeMobileButton(defaultName)
                                                end
                                        end
                                end

                                local COOLDOWN_TO_ABILITY = {
                                        creamSpeedBoostCooldown = "speedBoost",
                                        creamOverhealCooldown = "overheal",
                                        sallyShieldCooldown = "shield",
                                        sallyShieldShareCooldown = "shieldShare",
                                        sallySwitchShieldsCooldown = "switchShields",
                                        knucklesPunchCooldown = "punch",
                                        knucklesBlockCooldown = "block",
                                        eggmanZapperCooldown = "zapper",
                                        eggmanJetpackCooldown = "jetpack",
                                        eggmanTurretCooldown = "turret",
                                        rougeSensorCooldown = "sensors",
                                        rougeSlideCooldown = "slide",
                                        rougeFlashbangCooldown = "flashbang",
                                        rougeRemoteTrapCooldown = "remoteTrap",
                                        metalsonicGrappleCooldown = "grapple",
                                        metalsonicPushCooldown = "push",
                                        metalsonicSelfDestructCooldown = "selfDestruct",
                                        silverOrbCooldown = "orb",
                                        silverBarrierCooldown = "barrier",
                                        silverSpeedRadiusCooldown = "speedRadius",
                                        blazeFireTornadoCooldown = "fireTornado",
                                        blazeHeatWaveCooldown = "heatWave",
                                        sonicDropDashCooldown = "dropDash",
                                        sonicPeelOutCooldown = "peelOut",
                                        vanillaGrabCooldown = "grab",
                                        tailsArmCannonCooldown = "armCannon",
                                        shadowHomingAttackCooldown = "homingAttack",
                                        tailsdollFlyCooldown = "fly",
                                        amyHammerAttackCooldown = "hammerAttack",
                                        amyHammerSpinCooldown = "hammerSpin",
                                        amyHammerThrowCooldown = "hammerThrow",
                                        amyBoostCooldown = "amyBoost",
                                        lilacCaosSpearCooldown = "caosSpear",
                                        lilacCaosBlastCooldown = "caosBlast",
                                        thiefSlashCounterCooldown = "slashCounter",
                                        sallyRingBladeCooldown = "ringBlade",
                                        thiefSpinSlashCooldown = "spinSlash",
                                        thiefGrandSlamCooldown = "grandSlam",
                                        -- [DANTE PARTE 2 · S54]
                                        danteQuickSwingCooldown = "quickSwing",
                                        danteWingbeatCooldown = "wingbeat"
                                }
                                local playerDisplayFolder = v7:WaitForChild(v2.Name)
                                local l_cooldowns_0 = playerDisplayFolder:WaitForChild("cooldowns")

                                l_cooldowns_0.ChildAdded:Connect(function(cooldownValue)
                                        if cooldownValue:IsA("NumberValue") then
                                                local cleanName = COOLDOWN_TO_ABILITY[cooldownValue.Name] or cooldownValue.Name

                                                local btn = l_regular_0:FindFirstChild(cleanName)
                                                if btn and btn:IsA("Frame") then
                                                        local l_icon = btn:FindFirstChild("icon")
                                                        local l_cooldown = btn:FindFirstChild("cooldown")
                                                        local l_currentCooldown = l_cooldown and l_cooldown:FindFirstChild("currentCooldown")
                                                        local l_blood = btn:FindFirstChild("blood")

                                                        if l_cooldown and l_currentCooldown and l_icon then
                                                                l_cooldown.Visible = true
                                                                l_icon.ImageColor3 = Color3.fromRGB(255, 0, 0)
                                                                if l_blood then l_blood.ImageColor3 = Color3.fromRGB(255, 0, 0) end

                                                                local tween = v13:Create(l_icon, TweenInfo.new(cooldownValue.Value, Enum.EasingStyle.Linear), {
                                                                        ImageColor3 = Color3.fromRGB(255, 255, 255)
                                                                })
                                                                tween:Play()

                                                                local changeConn = cooldownValue:GetPropertyChangedSignal("Value"):Connect(function()
                                                                        l_currentCooldown.Text = tostring(math.ceil(cooldownValue.Value))
                                                                end)

                                                                local destConn
                                                                destConn = cooldownValue.Destroying:Connect(function()
                                                                        if changeConn then changeConn:Disconnect() changeConn = nil end
                                                                        if destConn then destConn:Disconnect() destConn = nil end
                                                                        l_cooldown.Visible = false
                                                                        l_icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
                                                                        if l_blood then l_blood.ImageColor3 = Color3.fromRGB(0, 0, 0) end
                                                                end)
                                                        end
                                                end
                                        end
                                end)

                                if v56 == "sonicexe" then
                                        v0.createAbility("attack", "F", "ButtonR2", "sonicExeAttack", true, nil, true)
                                        v0.createAbility("teleport", "X", "ButtonB", "sonicExeTeleport", false, nil, true)
                                        v0.createAbility("invisibility", "E", "ButtonX", "sonicExeInvisibility", false, nil, true)
                                        v0.createAbility("chargeChoke", "Q", "ButtonY", "sonicExeChargeChoke", false, nil, true)
                                        v0.createAbility("decoy", "C", "ButtonL1", "sonicExeDecoy", false, nil, true)
                                        v0.createAbility("spindash", "R", "ButtonR1", "sonicExeSpindash", false, nil, true)

                                elseif v56 == "kolossos" then
                                        v0.createAbility("attack", "F", "ButtonR2", "sonicExeAttack", true, nil, true)
                                        v0.createAbility("grab", "X", "ButtonR1", "kolossosGrab", false, nil, true)
                                        v0.createAbility("charge", "E", "ButtonX", "kolossosCharge", false, nil, true)
                                        v0.createAbility("laugh", "Q", "ButtonY", "sonicExeLaugh", false, nil, true)
                                        v0.createAbility("block", "C", "ButtonL1", "knucklesBlock", false, nil, true, "stunned")
                                        v0.createAbility("indicator", "R", "ButtonB", "kolossosIndicator", false, nil, true)

                                elseif v56 == "tailsdoll" then
                                        v0.createAbility("attack", "F", "ButtonR2", "sonicExeAttack", true, nil, true)
                                        v0.createAbility("fly", "E", "ButtonX", "tailsDollFly", false, nil, true)
                                        v0.createAbility("indicator", "R", "ButtonB", "kolossosIndicator", false, nil, true)
                                        -- [TD-TORTURA] Slot de la risa (Q) -> Tortura Mental. Restaurar risa:
                                        -- v0.createAbility("laugh", "Q", "ButtonY", "sonicExeLaugh", false, nil, true)
                                        v0.createAbility("torture", "Q", "ButtonY", "sonicExeLaugh", false, nil, true)
                                        v0.createAbility("trap", "C", "ButtonL1", "tailsDollTrap", false, nil, true, "stunned")
                                        v0.createAbility("slash", "X", "ButtonR1", "tailsDollSlash", false, nil, true)

                                elseif v56 == "tails" then
                                        v0.createAbility("armCannon", "F", "ButtonR2", "tailsArmCannon", false, nil, true)
                                        v0.createAbility("glide", "E", "ButtonX", "tailsGlide", false, nil, true)

                                elseif v56 == "knuckles" then
                                        v0.setupAbilitySlot("knuckles", "Slot1", "punch", "F", "ButtonR2", "knucklesPunch")
                                        v0.setupAbilitySlot("knuckles", "Slot2", "block", "E", "ButtonX", "knucklesBlock")
                                        v0.setupAbilitySlot("knuckles", "Slot3", "dummy3", "Q", "ButtonB", "knucklesPunch")
                                        v0.setupAbilitySlot("knuckles", "Slot4", "dummy4", "C", "ButtonL1", "knucklesPunch")

                                elseif v56 == "eggman" then
                                        v0.setupAbilitySlot("eggman", "Slot1", "zapper", "F", "ButtonR2", "eggmanZapper")
                                        v0.setupAbilitySlot("eggman", "Slot2", "jetpack", "E", "ButtonX", "eggmanJetpack")
                                        v0.createAbility("turret", "Q", "ButtonB", "eggmanTurret", false, nil, true)

                                elseif v56 == "amylegacy" then
                                        -- [AMY LEGACY TD 1.0] GOLPE DE MARTILLO (F) + AMY SPEED (C),
                                        -- heredado de Amy por pedido de la dueña. Giro (E) retirado y
                                        -- lanzamiento (Q) sin disenar todavia. Para devolver alguno:
                                        -- volver a crear su boton aqui + su slot en dataStorage
                                        -- (amylegacyHammerSpin / Throw / ThrowLoop).
                                        v0.createAbility("hammerAttack", "F", "ButtonR2", "amyHammerAttack", false, nil, true)
                                        v0.createAbility("amyBoost", "C", "ButtonL1", "amySpeedBoost", false, nil, true)
                                elseif v56 == "amy" or v56 == "amyrosefrontier" or v56 == "amyspectr" then
                                        local actualCharKey = "amy"
                                        v0.createAbility("hammerSpin", "E", "ButtonX", "amyHammerSpin", false, nil, true)
                                        v0.createAbility("hammerAttack", "F", "ButtonR2", "amyHammerAttack", false, nil, true)
                                        v0.createAbility("hammerThrow", "Q", "ButtonB", "amyHammerThrow", false, nil, true)
                                        v0.createAbility("amyBoost", "C", "ButtonL1", "amySpeedBoost", false, nil, true)

                                elseif v56 == "cream" then
                                        v0.setupAbilitySlot("cream", "Slot1", "speedBoost", "F", "ButtonR2", "creamSpeedBoost")
                                        v0.setupAbilitySlot("cream", "Slot2", "overheal", "E", "ButtonX", "creamOverheal")
                                        v0.setupAbilitySlot("cream", "Slot3", "dummy3", "Q", "ButtonB", "creamSpeedBoost")
                                        v0.setupAbilitySlot("cream", "Slot4", "dummy4", "C", "ButtonL1", "creamSpeedBoost")

                                        -- [REEMPLAZA ESTE BLOQUE EN TU ARCHIVO CLIENT-SIDE DE ABILITIES/INIT.LUAU]
                                elseif v56 == "sally" or v56 == "sallytrue" or v56 == "sallyspect" then
                                        local actualCharKey = "sally"
                                        -- Convertimos Escudo (F), Cambio Escudo (E) y Compartir Escudo (Q) en habilidades puramente NATIVAS
                                        v0.createAbility("shield", "F", "ButtonR2", "sallyShield", false, nil, true)
                                        v0.createAbility("switchShields", "E", "ButtonB", "sallyShieldSwitch", false, nil, true)
                                        v0.createAbility("shieldShare", "Q", "ButtonR1", "sallyShieldShare", false, nil, true)

                                        -- SOLUCIÓN: Cambiamos "ButtonLB" por "ButtonL1" para corregir el bug tipográfico del juego base.
                                        v0.setupAbilitySlot(actualCharKey, "Slot3", "sensors", "C", "ButtonL1", "rougeSensors")
                                        v0.setupAbilitySlot(actualCharKey, "Slot4", "slide", "X", "ButtonX", "rougeSlide")

                                elseif v56 == "shadow" then
                                        v0.setupAbilitySlot("shadow", "Slot1", "boost", "F", "ButtonX", "shadowBoost")
                                        v0.setupAbilitySlot("shadow", "Slot2", "homingAttack", "E", "ButtonR1", "shadowHomingAttack")

                                elseif v56 == "rouge" then
                                        v0.setupAbilitySlot("rouge", "Slot1", "sensors", "F", "ButtonR2", "rougeSensors")
                                        v0.setupAbilitySlot("rouge", "Slot2", "slide", "E", "ButtonR1", "rougeSlide")
                                        v0.setupAbilitySlot("rouge", "Slot3", "flashbang", "Q", "ButtonB", "rougeFlashbang")
                                        v0.setupAbilitySlot("rouge", "Slot4", "remoteTrap", "X", "ButtonX", "rougeRemoteTrap")

                                elseif v56 == "metalsonic" then
                                        v0.setupAbilitySlot("metalsonic", "Slot1", "grapple", "F", "ButtonR2", "metalsonicGrapple")
                                        v0.setupAbilitySlot("metalsonic", "Slot2", "push", "E", "ButtonX", "metalsonicPush")
                                        v0.createAbility("selfDestruct", "Q", "ButtonB", "metalSonicSelfDestruct", false, nil, true)
                                        v0.setupAbilitySlot("metalsonic", "Slot3", "dummy3", "C", "ButtonL1", "metalsonicGrapple")
                                        v0.setupAbilitySlot("metalsonic", "Slot4", "dummy4", "X", "ButtonR1", "metalsonicGrapple")

                                elseif v56 == "sonic" then
                                        v0.setupAbilitySlot("sonic", "Slot1", "dropDash", "F", "ButtonR2", "amyDropDash")
                                        v0.setupAbilitySlot("sonic", "Slot2", "peelOut", "E", "ButtonX", "shadowBoost", false)

                                elseif v56 == "vanilla" then
                                        local equip1 = cloudData["Loadout_vanilla_Slot1"] or "Nativa"
                                        if equip1 == "Nativa" then
                                                v0.createAbility("grab", "F", "ButtonR2", "vanillaGrab", false, nil, true)
                                        else
                                                v0.setupAbilitySlot("vanilla", "Slot1", "grab", "F", "ButtonR2", "vanillaGrab")
                                        end

                                        v0.setupAbilitySlot("vanilla", "Slot2", "dummy2", "E", "ButtonX", "vanillaGrab")
                                        v0.setupAbilitySlot("vanilla", "Slot3", "dummy3", "Q", "ButtonB", "vanillaGrab")
                                        v0.setupAbilitySlot("vanilla", "Slot4", "dummy4", "C", "ButtonL1", "vanillaGrab")
                                        v0.setupAbilitySlot("vanilla", "Slot5", "dummy5", "X", "ButtonR1", "vanillaGrab")

                                elseif v56 == "fiona" then
                                -- [FIONA] Placeholder - Sistema de habilidades personalizado (sin habilidades nativas)
                                v0.setupAbilitySlot("fiona", "Slot1", "dummy1", "F", "ButtonR2", "rougeSensors")
                                v0.setupAbilitySlot("fiona", "Slot2", "dummy2", "E", "ButtonX", "rougeSlide")
                                v0.setupAbilitySlot("fiona", "Slot3", "dummy3", "Q", "ButtonB", "rougeFlashbang")
                                v0.setupAbilitySlot("fiona", "Slot4", "dummy4", "X", "ButtonR1", "rougeRemoteTrap")

                                elseif v56 == "maria" then
                                -- [MARIA] Sistema de habilidades personalizado - 4 slots (sin martillo)
                                v0.setupAbilitySlot("maria", "Slot1", "placeholder1", "F", "ButtonR2", "mariaAbility1")
                                v0.setupAbilitySlot("maria", "Slot2", "placeholder2", "E", "ButtonX", "mariaAbility2")
                                v0.setupAbilitySlot("maria", "Slot3", "placeholder3", "Q", "ButtonB", "mariaAbility3")
                                v0.setupAbilitySlot("maria", "Slot4", "placeholder4", "C", "ButtonL1", "mariaAbility4")

                                elseif v56 == "whisper" then
                                -- [WHISPER] Sistema de habilidades personalizado - 4 slots (basado en Silver)
                                v0.setupAbilitySlot("whisper", "Slot1", "placeholder1", "F", "ButtonR2", "whisperAbility1")
                                v0.setupAbilitySlot("whisper", "Slot2", "placeholder2", "E", "ButtonX", "whisperAbility2")
                                v0.setupAbilitySlot("whisper", "Slot3", "placeholder3", "Q", "ButtonB", "whisperAbility3")
                                v0.setupAbilitySlot("whisper", "Slot4", "placeholder4", "C", "ButtonL1", "whisperAbility4")

                                elseif v56 == "tangle" then
                                -- [TANGLE] Sistema de habilidades personalizado - 4 slots (basado en Silver)
                                v0.setupAbilitySlot("tangle", "Slot1", "placeholder1", "F", "ButtonR2", "tangleAbility1")
                                v0.setupAbilitySlot("tangle", "Slot2", "placeholder2", "E", "ButtonX", "tangleAbility2")
                                v0.setupAbilitySlot("tangle", "Slot3", "placeholder3", "Q", "ButtonB", "tangleAbility3")
                                v0.setupAbilitySlot("tangle", "Slot4", "placeholder4", "C", "ButtonL1", "tangleAbility4")

                                elseif v56 == "silver" then
                                        v0.setupAbilitySlot("silver", "Slot1", "speedRadius", "F", "ButtonX", "silverSpeedRadius")
                                        v0.setupAbilitySlot("silver", "Slot2", "orb", "E", "ButtonR2", "silverOrb")
                                        v0.createAbility("barrier", "Q", "ButtonR1", "silverBarrier", false, nil, true)
                                        
                                elseif v56 == "lilac" then
                                        v0.setupAbilitySlot("lilac", "Slot1", "boost", "F", "ButtonX", "shadowBoost")
                                        v0.setupAbilitySlot("lilac", "Slot2", "homingAttack", "E", "ButtonR1", "shadowHomingAttack")
                                        v0.setupAbilitySlot("lilac", "Slot3", "dummy3", "Q", "ButtonB", "shadowBoost")
                                        v0.setupAbilitySlot("lilac", "Slot4", "dummy4", "C", "ButtonL1", "shadowBoost")

                                elseif v56 == "dante" then
                                        -- [DANTE PARTE 2 · S54] Teclas del original (E = Quick Swing,
                                        -- Q = Wingbeat). Ranuras nativas: el sistema de personalizacion
                                        -- (tecla L) las rellena encima sin mas cambios.
                                        v0.setupAbilitySlot("dante", "Slot1", "quickSwing", "E", "ButtonX", "danteQuickSwing")
                                        v0.setupAbilitySlot("dante", "Slot2", "wingbeat", "Q", "ButtonB", "danteWingbeat")

                                elseif v56 == "blaze" then
                                        v0.setupAbilitySlot("blaze", "Slot1", "fireTornado", "F", "ButtonR2", "blazeFireTornado")
                                        v0.setupAbilitySlot("blaze", "Slot2", "heatWave", "E", "ButtonX", "blazeHeatWave")
                                end

                                v50.setAbilityBasics(script, v7, v6, v8, v56, v1, v3, v5, v4, v58, v15, v16, v17, v34, script, v23, v10, v9, v11, v14, v12, v13, v21, v22, v24, v18, v25, v26, v27, v28, v29, v30, v31, v32, v33, v35, v36, v37, v38, v39, v40, v41)
                        end
                end
        end)
end

return v0