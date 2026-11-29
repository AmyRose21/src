-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
    setAfkStuff = function(v0, v1, v2, v3, v4, v5, v6, _, v8, v9) --[[ Line: 3 ]] --[[ Name: setAfkStuff ]]
        
        -- [FIX MEMORY LEAK] Limpieza preventiva
        v5:UnbindAction("afk")
        
        local l_afkMessage_0 = v8:WaitForChild("afkMessage")
        local v11 = nil
        local v12 = nil
        local v13 = nil
        
        -- [FIX] Limpieza al destruir la GUI (Muerte/Reinicio)
        local destroyConnection = nil
        destroyConnection = v8.Destroying:Connect(function()
            if destroyConnection then destroyConnection:Disconnect() destroyConnection = nil end
            v5:UnbindAction("afk")
        end)

        -- [NUEVO: ACTUALIZACIÓN VISUAL INICIAL]
        -- Comprobamos si el servidor nos quitó el tag "canPlay" (significa que estamos AFK guardados)
        task.spawn(function()
            -- Esperamos un poco a que el tag se replique del servidor al cliente
            task.wait(0.5)
            
            -- Si el personaje existe y NO tiene "canPlay", significa que está AFK
            if v4 and v4.Parent and not v6:HasTag(v4, "canPlay") then
                v2.ImageColor3 = Color3.fromRGB(255, 255, 0) -- Amarillo (Activo)
                l_afkMessage_0.Visible = true
            else
                v2.ImageColor3 = Color3.fromRGB(255, 255, 255) -- Blanco (Inactivo)
                l_afkMessage_0.Visible = false
            end
        end)

        local function _(v14, v15) --[[ Line: 16 ]]
            -- upvalues: v2 (copy), l_afkMessage_0 (copy)
            v2.ImageColor3 = v14
            l_afkMessage_0.Visible = v15
        end
        
        local function v19(v17, v18) --[[ Line: 23 ]]
            -- upvalues: v1 (copy), v2 (copy), v6 (copy), v4 (copy), l_afkMessage_0 (copy), v3 (copy)
            if v17 == "afk" and v18 == Enum.UserInputState.Begin then
                -- [FIX] Verificar que la GUI siga existiendo antes de actuar
                if not v2 or not v2.Parent or not l_afkMessage_0.Parent then return end

                v1.activateButton(v2)
                v1.enableButton(v2)
                
                -- Si puede jugar, lo ponemos AFK
                if v6:HasTag(v4, "canPlay") then
                    v2.ImageColor3 = Color3.fromRGB(255, 255, 0)
                    l_afkMessage_0.Visible = true
                    v3:FireServer("addAfk")
					return
				end
                
                -- Si NO puede jugar (ya está AFK), lo quitamos del AFK
                if not v6:HasTag(v4, "canPlay") then
                    v2.ImageColor3 = Color3.fromRGB(255, 255, 255)
                    l_afkMessage_0.Visible = false
                    v3:FireServer("removeAfk")
                end
            end
        end
        
        local function v20() --[[ Line: 52 ]]
            -- upvalues: v8 (copy), v0 (copy), v2 (copy), v9 (copy), v11 (ref), v19 (copy), v5 (copy)
            if v8.Visible == true then
                if v0:GetAttribute("currentActiveDevice") == "computer" then
                    v2.bind.Visible = true
                    v2.bind.Image = "rbxassetid://" .. v9.requestAsset("bindIcons", "Q")
                elseif v0:GetAttribute("currentActiveDevice") == "xbox" then
                    v2.bind.Visible = true
                    v2.bind.Image = "rbxassetid://" .. v9.requestAsset("bindIcons", "ButtonY")
                elseif v0:GetAttribute("currentActiveDevice") == "playstation" then
                    v2.bind.Visible = true
                    v2.bind.Image = "rbxassetid://" .. v9.requestAsset("bindIcons", "ButtonTriangle")
                elseif v0:GetAttribute("currentActiveDevice") == "mobile" then
                    v2.bind.Visible = false
                end
                v11 = v2.MouseButton1Click:Connect(function() --[[ Line: 85 ]]
                    v19("afk", Enum.UserInputState.Begin)
                end)
                v5:BindAction("afk", v19, false, Enum.KeyCode.Q, Enum.KeyCode.ButtonY)
                return
			end
			if v11 ~= nil then
				v11:Disconnect()
				v11 = nil
			end
			v5:UnbindAction("afk")
        end
        v12 = v8:GetPropertyChangedSignal("Visible"):Connect(v20)
        v13 = v0:GetAttributeChangedSignal("currentActiveDevice"):Connect(v20)
        v20()
    end
}