local module = {}

function module.setHealthbars(gamemode, topDonors, gradients, character, playersService, displayStats, debrisService, userInputService, collectionService, runService, tweenService, healthbarsHud, displayPlayers, animator, dataStorage, regularSoundEffects, actionsRemote, abilityCooldownsRemote, clientScreenEffects, debugMode, settings, spectateHud, enviroment, colorCorrection) --[[ Line: 3 ]] --[[ Name: setHealthbars ]]

	--connections
	local hudVisible = nil

	local playerAdded = nil

	--submodules
	local healthbarShortcutsSubmodule = require(script.healthbarShortcuts)

	local chaseSubmodule = require(script.chase)

	local shortcutsSubmodule = require(script.shortcuts)

	--set all submodules
	shortcutsSubmodule.setShortcuts(character, gamemode, playersService, displayStats, runService, tweenService, collectionService, userInputService, healthbarsHud, dataStorage, abilityCooldownsRemote)

	healthbarShortcutsSubmodule.setHealthbarVariables(topDonors, gradients, healthbarsHud, regularSoundEffects, character, debrisService, playersService, runService, tweenService, collectionService, userInputService, animator, chaseSubmodule, dataStorage, shortcutsSubmodule, abilityCooldownsRemote, debugMode, settings, displayPlayers, clientScreenEffects, enviroment, colorCorrection)

	chaseSubmodule.setChaseStateVariables(character, actionsRemote, tweenService, runService, collectionService, healthbarsHud, clientScreenEffects)

	chaseSubmodule.setChaseStates()

	--sets healthbar by name to default style
	function module.setDefaultHealthbars(name)

		--player in healthbar is gone
		if healthbarsHud:FindFirstChild("player")== nil then

			--clone a new player template
			local template= healthbarsHud.playerTemplate:Clone()

			--make this the new player
			template.Name= "player"

			template.Parent= healthbarsHud
		end

		--go through all display players
		for _, child in pairs(displayPlayers:GetChildren()) do

			--player name does not match the name provided
			if child.Name~= name then

				healthbarShortcutsSubmodule.setNewHealthbar(child)

			else

				healthbarShortcutsSubmodule.setNewHealthbar(child, name)
			end
		end
		
		-- [FIX] Crear barras de evasión en healthbars existentes
		task.spawn(function()
			task.wait(0.5) -- Esperar a que las healthbars se creen
			
			-- Buscar en la lista de healthbars
			for _, healthbarFrame in healthbarsHud.list:GetChildren() do
				if healthbarFrame:IsA("Frame") then
					healthbarShortcutsSubmodule.createEvasionBarForExistingHealthbar(healthbarFrame)
				end
			end
			
			-- Buscar en la healthbar del jugador local
			local playerHealthbar = healthbarsHud:FindFirstChild("player")
			if playerHealthbar then
				healthbarShortcutsSubmodule.createEvasionBarForExistingHealthbar(playerHealthbar)
			end
		end)
	end

	--clears the player and other players healthbar
	function module.clearHealthbars()

		--clear out the other healthbars in the list
		for _, child in pairs(healthbarsHud.list:GetChildren()) do

			if child.ClassName== "Frame" then

				child:Destroy()
			end
		end

		--destroy the player's healthbar
		if healthbarsHud:FindFirstChild("player") then

			healthbarsHud.player:Destroy()
		end
	end

	--hud visibility connection
	hudVisible= healthbarsHud:GetPropertyChangedSignal("Visible"):Connect(function()

		--healthbars hud became visible
		if healthbarsHud.Visible== true then

			--spectating hud is not visible
			if spectateHud.Visible~= true then

				--set default healthbars
				module.setDefaultHealthbars(character.Name)
			end

			--display player added connection
			playerAdded= displayPlayers.ChildAdded:Connect(function(c)

				healthbarShortcutsSubmodule.setNewHealthbar(c)
			end)

		else

			module.clearHealthbars()

			--delete connections if not already done
			if playerAdded~= nil then

				playerAdded:Disconnect()

				playerAdded= nil
			end
		end
	end)
end

return module