local v0 = {}
local amyBoostModule = require(script.Parent:WaitForChild("amyBoost"))
local function debugLog(msg)
	warn("[HAMMER THROW DEBUG]: " .. tostring(msg))
end

local isAimingThrow = false

v0.updateAbilityTable = function(newTable)
end

v0.setHammerThrow = function(v1, v2, v3, v4, v5, v6, v7, _, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26)
	local clientFolder = game:GetService("Players").LocalPlayer.PlayerGui:WaitForChild("client")
	v26 = require(clientFolder:WaitForChild("dataStorage"))
	v25 = require(clientFolder:WaitForChild("secondary"):WaitForChild("crosshair"))
	v24 = workspace:WaitForChild("game"):WaitForChild("currentMap")
	local l_abilitiesScreen_0 = v4:WaitForChild("abilitiesScreen")
	local v28 = v17.createMobileButton("switchThrow", "tailsCannonSwitch", "button4", false, nil, true)
	local l_Image_0 = v21.hammerThrow[1].bind.Image
	local l_actionText_0 = v23:WaitForChild("actionText")
	local l_hintText_0 = v23:WaitForChild("hintText")
	local v32 = nil
	local v33 = nil
	local v34 = nil
	local v35 = nil
	local v36 = nil
	local v37 = nil
	local v38 = nil

	-- [FIX ALMA] Variables para guardar la referencia del botón de recoger y su función
	local pickUpHammerBtn = nil
	local pickUpHammerFunc = nil

	v0.updateAbilityTable = function(newTable)
		v21 = newTable
	end

	local function v41()
		for _, v40 in pairs(v11:GetTagged(v5.Name .. "'s projectile")) do
			if v40:FindFirstChildOfClass("Highlight") then
				v40:FindFirstChildOfClass("Highlight"):Destroy()
			end
		end
	end

	local function handleAimingUI(isActive)
		if isActive then
			v21.hammerThrow[1]:SetAttribute("active", true)
			v13:SetAttribute("enableHeadRotation", false)
			v13:SetAttribute("canRun", false)
			v13:SetAttribute("canJump", false)
			task.delay(0.5, function()
				local isAmySpectr = (game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:HasTag("amyspectr")) or false
				local stillPlaying = isAmySpectr and isAimingThrow or v22.hammerThrowLoop.IsPlaying
				if stillPlaying then
					if v21.hammerThrow[2] then
						v21.hammerThrow[2].button.message.Text = "CANCEL"
					end
					if v13:GetAttribute("currentActiveDevice") == "computer" then
						v21.hammerThrow[1].bind.Image = "rbxassetid://" .. v26.requestAsset("bindIcons", "click")
					elseif v13:GetAttribute("currentActiveDevice") == "xbox" then
						v21.hammerThrow[1].bind.Image = "rbxassetid://" .. v26.requestAsset("bindIcons", "ButtonRT")
					elseif v13:GetAttribute("currentActiveDevice") == "playstation" then
						v21.hammerThrow[1].bind.Image = "rbxassetid://" .. v26.requestAsset("bindIcons", "ButtonR2")
					end

					if v28.Parent == nil then
						v28 = v17.createMobileButton("switchThrow", "tailsCannonSwitch", "button4", false, nil, true)
					end
					v28.button.message.Text = "SWITCH"

					if v33 then v33:Disconnect() end
					v33 = v28.button.MouseButton1Click:Connect(function()
						if v23.Parent:FindFirstChild("crosshair") == nil then
							v25.createCrosshair("hammerThrowCrosshair")
							l_hintText_0.Text = "TAP TO SHOOT (AT CROSSHAIR)"
						else
							v25.destroyAllCrosshairs()
							l_hintText_0.Text = "TAP TO SHOOT"
						end
					end)

					if v13:GetAttribute("currentActiveDevice") == "computer" then
						l_actionText_0.Visible = true
						l_actionText_0.bind.Image = "rbxassetid://" .. v26.requestAsset("bindIcons", "Q")
					elseif v13:GetAttribute("currentActiveDevice") == "xbox" or v13:GetAttribute("currentActiveDevice") == "playstation" then
						l_actionText_0.Visible = true
						if v13:GetAttribute("currentActiveDevice") == "xbox" then
							l_actionText_0.bind.Image = "rbxassetid://" .. v26.requestAsset("bindIcons", "ButtonB")
						elseif v13:GetAttribute("currentActiveDevice") == "playstation" then
							l_actionText_0.bind.Image = "rbxassetid://" .. v26.requestAsset("bindIcons", "ButtonCircle")
						end
					elseif v13:GetAttribute("currentActiveDevice") == "mobile" then
						l_hintText_0.Visible = true
						v28.Visible = true
						if v23.Parent:FindFirstChild("crosshair") == nil then
							l_hintText_0.Text = "TAP TO THROW HAMMER"
						else
							l_hintText_0.Text = "TAP TO THROW HAMMER (AT CROSSHAIR)"
						end
					end

					if v13:GetAttribute("currentActiveDevice") == "mobile" then
						v16.activateShiftLock()
					elseif v13:GetAttribute("currentActiveDevice") == "xbox" or v13:GetAttribute("currentActiveDevice") == "playstation" then
						v16.activateShiftLock()
					elseif v13:GetAttribute("currentActiveDevice") == "computer" then
						v16.activateLookAtMouse()
					end

					if v13:GetAttribute("currentActiveDevice") == "computer" then
						if v35 then v35:Disconnect() end
						v35 = v2.Button1Down:Connect(function()
							v0.throwBind("throw", Enum.UserInputState.Begin)
						end)
					elseif v13:GetAttribute("currentActiveDevice") == "xbox" or v13:GetAttribute("currentActiveDevice") == "playstation" then
						v10:BindActionAtPriority("throw", v0.throwBind, false, 2002, Enum.KeyCode.ButtonR2)
					elseif v13:GetAttribute("currentActiveDevice") == "mobile" then
						if v35 then v35:Disconnect() end
						v35 = v12.TouchTapInWorld:Connect(function(v59, v60)
							if v18.verifyTap(v59, v60) ~= nil then
								v0.throwBind("throw", Enum.UserInputState.Begin, v59)
							end
						end)
					end
				end
			end)
		else
			-- REVIERTE RESTRICCIONES Y OCULTA UI --
			if v21.hammerThrow[1] then v21.hammerThrow[1]:SetAttribute("active", false) end
			if v13 then v13:SetAttribute("enableHeadRotation", true) end
			if v21.hammerThrow[2] then v21.hammerThrow[2].button.message.Text = "" end
			if l_actionText_0 then l_actionText_0.Visible = false end
			if l_hintText_0 then l_hintText_0.Visible = false end
			if v28 then v28.Visible = false end
			if v16 then 
				v16.deactivateLookAtMouse()
				v16.deactivateShiftLock()
			end
			v18.disconnectStuff({
				v35, v33
			})
			v35 = nil
			v33 = nil
			if v13 then
				v13:SetAttribute("canRun", true)
				v13:SetAttribute("canJump", true)
			end
		end
	end

	v0.hammerThrow = function(v42)
		if v42 == Enum.UserInputState.Begin and v21.hammerAttack[1]:GetAttribute("active") == false and v21.hammerSpin[1]:GetAttribute("active") == false then
			local isAmySpectr = (game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:HasTag("amyspectr")) or false
			local isPlaying = isAmySpectr and isAimingThrow or v22.hammerThrowLoop.IsPlaying

			if v7.FloorMaterial ~= Enum.Material.Air and not isPlaying and v18.checkForCooldowns(v15, "amyHammerThrowCooldown") == false then
				v0.callHammerThrow()
				v18.secureLocalCooldowns(v15, "amyHammerThrowCooldown")
				v19:FireServer("hammerThrow")
				return
			elseif isPlaying then
				v0.cancelHammerThrow()
			end
		end
	end

	v0.callHammerThrow = function()
		local isAmySpectr = (game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:HasTag("amyspectr")) or false
		if isAmySpectr then
			isAimingThrow = true
			v22.hammerThrow:Play(0.1)
			local function onFreeze()
				if isAimingThrow then
					v22.hammerThrow:AdjustSpeed(0)
				end
			end
			if v0.spectrFreezeConn then v0.spectrFreezeConn:Disconnect() end
			if v0.spectrFreezeConn2 then v0.spectrFreezeConn2:Disconnect() end
			v0.spectrFreezeConn = v22.hammerThrow:GetMarkerReachedSignal("freeze"):Connect(onFreeze)
			v0.spectrFreezeConn2 = v22.hammerThrow:GetMarkerReachedSignal("Freeze"):Connect(onFreeze)
			handleAimingUI(true)
		else
			v22.hammerThrowLoop:Play(0.25)
		end
	end
	v0.cancelHammerThrow = function()
		v10:UnbindAction("throw")
		if v21.hammerThrow[1] then v21.hammerThrow[1].bind.Image = l_Image_0 end
		v25.destroyAllCrosshairs()
		local isAmySpectr = (game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:HasTag("amyspectr")) or false
		if isAmySpectr then
			isAimingThrow = false
			if v0.spectrFreezeConn then v0.spectrFreezeConn:Disconnect() v0.spectrFreezeConn = nil end
			if v0.spectrFreezeConn2 then v0.spectrFreezeConn2:Disconnect() v0.spectrFreezeConn2 = nil end
			v22.hammerThrow:Stop(0.2)
		else
			v22.hammerThrowLoop:Stop(0.2, nil, 0.8)
		end
		handleAimingUI(false) -- Restaura movilidad en ambos
		v19:FireServer("cancelHammerThrow")
	end
	v0.throwBind = function(v43, v44, v45)
		if v43 == "throw" and v44 == Enum.UserInputState.Begin then
			handleAimingUI(false) -- Restaura movilidad inmediatamente al lanzar
			local isAmySpectr = (game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:HasTag("amyspectr")) or false
			if isAmySpectr then
				isAimingThrow = false
				if v0.spectrFreezeConn then v0.spectrFreezeConn:Disconnect() v0.spectrFreezeConn = nil end
				if v0.spectrFreezeConn2 then v0.spectrFreezeConn2:Disconnect() v0.spectrFreezeConn2 = nil end
			else
				v22.hammerThrowLoop:Stop(0.2)
				if not isAmySpectr then v22.hammerThrow:Stop() end
			end

			v10:UnbindAction("throw")

			local v46 = nil
			local v47 = v18.requestRaycastParams(v24)
			v46 = if v45 ~= nil and v13:GetAttribute("currentActiveDevice") == "mobile" then workspace.CurrentCamera:ViewportPointToRay(v45.X, v45.Y) else v2.UnitRay
			local v48 = v46.Direction * 200
			local v49 = Ray.new(v46.Origin, v48)
			local v50 = workspace:Raycast(v46.Origin, v48, v47)
			local l_Parent_0 = v23.Parent
			local l_CurrentCamera_0 = workspace.CurrentCamera
			if l_Parent_0:FindFirstChild("crosshair") then
				local l_crosshair_0 = l_Parent_0.crosshair
				local l_AbsolutePosition_0 = l_crosshair_0.AbsolutePosition
				local v55 = l_crosshair_0.AbsoluteSize.X / 2
				local v56 = l_crosshair_0.AbsoluteSize.Y / 2
				local v57 = l_CurrentCamera_0:ScreenPointToRay(l_AbsolutePosition_0.X + v55, l_AbsolutePosition_0.Y + v56)
				local v58 = Ray.new(v57.Origin, v57.Direction * 200)
				v46 = v57
				v48 = v46.Direction * 200
				v49 = v58
				v50 = workspace:Raycast(v46.Origin, v48, v47)
			end
			if v50 ~= nil then
				v19:FireServer("throwHammer", v50.Position)
			else
				v19:FireServer("throwHammer", v49.Direction * 200)
			end

			if isAmySpectr then
				v22.hammerThrow:AdjustSpeed(1)
			else
				v22.hammerThrow:Play(0.2)
			end

		end
	end

	v34 = v22.hammerThrowLoop.Changed:Connect(function()
		local isAmySpectr = (game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:HasTag("amyspectr")) or false
		if not isAmySpectr then
			if v22.hammerThrowLoop.IsPlaying then
				handleAimingUI(true)
			else
				v0.cancelHammerThrow()
			end
		end
	end)

	v32 = v11:GetInstanceAddedSignal(v5.Name .. "'s projectile"):Connect(function(v61)
		if #v11:GetTagged(v5.Name .. "'s projectile") == 1 then
			local v62 = require(v3).createAbility("pickUpHammer", "F", "ButtonX", "amyPickUpHammer", false, "empty", true, nil, nil)
			local v63 = require(v3).createAbility("hammerLost", "F", "ButtonX", "amyHammerAttack", false, "empty", true, false, false)
			local l_Highlight_0 = Instance.new("Highlight")
			local v65 = nil
			local v66 = nil
			local v67 = nil
			local v68 = false
			local v69 = nil
			v63[1].Visible = false
			v63[1].icon.ImageColor3 = Color3.fromRGB(150, 150, 150)
			v63[1]:SetAttribute("enabled", false)
			v63[1].disabled.Visible = true
			v63[1].abilityName.Visible = false
			v63[1].bind.Visible = false
			v63[1].bindBackground.Visible = false
			v63[1].blood.ImageColor3 = Color3.fromRGB(255, 0, 0)
			v63[2].disabled.Visible = true
			v63[2].button.ImageColor3 = Color3.fromRGB(150, 150, 150)
			v63[2].abilityName.Visible = false
			v63[2].blood.ImageColor3 = Color3.fromRGB(255, 0, 0)
			l_Highlight_0.OutlineColor = Color3.fromRGB(255, 170, 255)
			l_Highlight_0.FillColor = Color3.fromRGB(255, 0, 255)
			l_Highlight_0.FillTransparency = 0.3
			l_Highlight_0.Parent = v61

			-- [FIX ALMA] Guardamos las referencias para poder re-enlazarlas al revivir
			pickUpHammerBtn = v62
			pickUpHammerFunc = function(v70, v71)
				if v70 == "pickUpHammer" and v71 == Enum.UserInputState.Begin then
					if v62[1].Visible == true then
						v19:FireServer("pickUpHammer")
					else
						local char = game.Players.LocalPlayer.Character
						if char and (char:GetAttribute("IsAmyPrime") or char:GetAttribute("IsSuperForm")) then
							v19:FireServer("pickUpHammer")
						end
					end
				end
			end
			v69 = pickUpHammerFunc

			v10:BindActionAtPriority("pickUpHammer", v69, false, 2001, Enum.KeyCode.F, Enum.KeyCode.ButtonX)
			do
				local l_v65_0, l_v66_0, l_v67_0, l_v68_0, l_v69_0 = v65, v66, v67, v68, v69
				l_v65_0 = v62[2].button.MouseButton1Click:Connect(function()
					if l_v69_0 ~= nil then
						l_v69_0("pickUpHammer", Enum.UserInputState.Begin)
						return
					else
						return
					end
				end)
				l_v66_0 = v9.Stepped:Connect(function()
					if l_v68_0 == false then
						l_v68_0 = true
						if v61.PrimaryPart ~= nil then
							local isSuper = false
							local char = game.Players.LocalPlayer.Character
							if char and (char:GetAttribute("IsAmyPrime") or char:GetAttribute("IsSuperForm")) then
								isSuper = true
							end
							if isSuper or math.round((v6.Position - v61.PrimaryPart.Position).Magnitude) <= 8 then
								v62[1].Visible = true
							else
								v62[1].Visible = false
							end
						else
							l_v66_0:Disconnect()
							l_v66_0 = nil
							v63[1].Visible = true
						end
						task.wait(0.1)
						l_v68_0 = false
					end
				end)
				l_v67_0 = v61.Destroying:Connect(function()
					v18.disconnectStuff({
						l_v67_0,
						l_v66_0,
						l_v65_0
					})
					l_v69_0 = nil
				end)
			end
		end
	end)

	v36 = v19.OnClientEvent:Connect(function(v77)
		if v77 == "clearAbilities" then
			debugLog("ESTADO: clearAbilities (Martillo lanzado)")
			l_abilitiesScreen_0.regular:ClearAllChildren()
			l_abilitiesScreen_0.mobile:ClearAllChildren()
			task.wait()
			if amyBoostModule and amyBoostModule.resetState then
				amyBoostModule.resetState()
			end
			local thiefCloudData = require(v3).cloudData or {}
			require(v3).setupAbilitySlot("amy", "Slot2", "roll", "E", "ButtonR2", "amyRoll")
			local customQ = thiefCloudData["Loadout_amy_Slot3"] or "Nativa"
			if customQ ~= "Nativa" then
				require(v3).setupAbilitySlot("amy", "Slot3", "dummyQ", "Q", "ButtonB", "amyHammerThrow")
			end
			local customC = thiefCloudData["Loadout_amy_Slot4"] or "Nativa"
			if customC == "Nativa" then
				require(v3).createAbility("amyBoost", "C", "ButtonL1", "amySpeedBoost", false, function(action, state)
					if amyBoostModule then amyBoostModule.amyBoost(state) end
				end, true)
			else
				require(v3).setupAbilitySlot("amy", "Slot4", "dummyC", "C", "ButtonL1", "amySpeedBoost")
			end
			v20 = {}
			v21 = {}
			local function registerActiveSlot(name)
				if l_abilitiesScreen_0.regular:FindFirstChild(name) then
					v21[name] = {
						l_abilitiesScreen_0.regular:WaitForChild(name),
						l_abilitiesScreen_0.mobile:WaitForChild(name)
					}
				end
			end
			registerActiveSlot("roll")
			registerActiveSlot("amyBoost")
			registerActiveSlot("dummyQ")
			registerActiveSlot("dummyC")
			if v21.roll then require(script.Parent.roll).updateAbilityTable(v21) end
			if amyBoostModule then amyBoostModule.updateAbilityTable(v21) end
			v0.updateAbilityTable(v21)
			return
		elseif v77 == "resetAbilities" then
			debugLog("ESTADO: resetAbilities (Martillo recogido)")
			l_abilitiesScreen_0.regular:ClearAllChildren()
			l_abilitiesScreen_0.mobile:ClearAllChildren()
			task.wait()
			if amyBoostModule and amyBoostModule.resetState then
				amyBoostModule.resetState()
			end
			require(v3).createAbility("hammerAttack", "F", "ButtonR2", "amyHammerAttack", false, nil, true)
			require(v3).createAbility("hammerSpin", "E", "ButtonX", "amyHammerSpin", false, nil, true)
			require(v3).createAbility("hammerThrow", "Q", "ButtonB", "amyHammerThrow", false, nil, true)
			require(v3).createAbility("amyBoost", "C", "ButtonL1", "amySpeedBoost", false, function(action, state)
				if amyBoostModule then amyBoostModule.amyBoost(state) end
			end, true)
			v20 = {
				{ "hammerAttack", "amyHammerAttackCooldown" },
				{ "hammerSpin", "amyHammerSpinCooldown" },
				{ "hammerThrow", "amyHammerThrowCooldown" },
				{ "amyBoost", "amyBoostCooldown" }
			}
			v21 = require(script.Parent).updateAbilitiesTable()
			if not v21.amyBoost then
				v21.amyBoost = {
					l_abilitiesScreen_0.regular:WaitForChild("amyBoost"),
					l_abilitiesScreen_0.mobile:WaitForChild("amyBoost")
				}
			end
			require(script.Parent.hammerAttack).updateAbilityTable(v21)
			require(script.Parent.hammerSpin).updateAbilityTable(v21)
			require(script.Parent.roll).updateAbilityTable(v21)
			if amyBoostModule then amyBoostModule.updateAbilityTable(v21) end
			v0.updateAbilityTable(v21)
			v18.setAbilityCooldowns(v14, v15, v21, v20, script.Parent, nil)
		end
	end)

	-- [FIX ALMA] Ya no desconectamos v36 y v32 al morir, para evitar el bug de UI rota y martillos infinitos.
	-- Y añadimos el bloque elseif para re-enlazar la tecla al revivir.
	v37 = v13:GetAttributeChangedSignal("isDead"):Connect(function()
		if v13:GetAttribute("isDead") == true then
			v41()
			v10:UnbindAction("throw")
			v10:UnbindAction("pickUpHammer")
		elseif v13:GetAttribute("isDead") == false then
			-- Si Amy revivió por el Alma, esperamos un poco y reactivamos la tecla para recoger el martillo
			task.wait(1.5)
			if #v11:GetTagged(v5.Name .. "'s projectile") > 0 then
				if pickUpHammerBtn and pickUpHammerBtn[1] and pickUpHammerBtn[1].Parent and pickUpHammerFunc then
					v10:BindActionAtPriority("pickUpHammer", pickUpHammerFunc, false, 2001, Enum.KeyCode.F, Enum.KeyCode.ButtonX)
				end
			end
		end
	end)

	v38 = v7.Died:Connect(function()
		v41()
		v10:UnbindAction("throw")
		v10:UnbindAction("pickUpHammer")
	end)
end
return v0