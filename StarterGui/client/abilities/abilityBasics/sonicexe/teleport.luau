--[[
    SONIC.EXE · TELEPORT ("TRICKERY")  (client side)

    Pressing the teleport key starts a local wind-up: the slot shows "TRICKERY", the
    EXE's walking / running speed attributes are lowered, a preparation sound plays on
    the root part and the server is told with FireServer("teleport") (it does the actual
    teleport). After TRICKERY_WINDUP seconds everything is restored locally. The ability
    cannot be used while invisible.

    setTeleport(...) arguments (verified at runtime, not from the old dictionary):
      character            Model         local player's character
      torso                Part          bodyParts.torso.torso (not used here)
      humanoid             Humanoid      character.Humanoid
      humanoidRootPart     Part          character.HumanoidRootPart (not used here)
      userInputService     UserInputService (not used here)
      collectionService    CollectionService (not used here)
      contextActionService ContextActionService (not used here)
      stats                Folder        PlayerGui.stats (walkingSpeed / runningSpeed attributes)
      cooldowns            Folder        displayPlayers.<player>.cooldowns (local cooldown values)
      animations           table         ability animation tracks (not used here)
      slots                table         { teleport = { regularSlot, mobileSlot }, ... }
      abilitiesRemote      RemoteEvent   remotes.abilities (FireServer "teleport")
      abilitiesScript      ModuleScript  the abilities module itself (not used here)
      dataStorage          module        client dataStorage (not used here)
      shortcuts            module        abilities/shortcuts (checkForCooldowns / secureLocalCooldowns)
      secondaryHud         Folder        hud.secondaryHud (not used here)
      localStorage         Folder        PlayerGui.localStorage (not used here)
      playerGui            PlayerGui     (not used here)
      attackModule         module        sonicexe/attack (not used here)
]]
local teleport = {}

-- service lookups kept from the original; nothing in this module reads them any more
local _runService = game:GetService("RunService")
local _players = game:GetService("Players")

function teleport.setTeleport(character, torso, humanoid, humanoidRootPart, userInputService, collectionService, contextActionService, stats, cooldowns, animations, slots, abilitiesRemote, abilitiesScript, dataStorage, shortcuts, secondaryHud, localStorage, playerGui, attackModule)
	local isTrickeryActive = false
	local TRICKERY_WINDUP = 1.8

	function teleport.teleport(inputState)
		if inputState == Enum.UserInputState.Begin then
			-- never while invisible
			if character:HasTag("invisible") then return end

			if shortcuts.checkForCooldowns(cooldowns, "sonicExeTeleportCooldown") == false and not isTrickeryActive then
				teleport.callTeleport()
			end
		end
	end

	function teleport.callTeleport()
		isTrickeryActive = true
		shortcuts.secureLocalCooldowns(cooldowns, "sonicExeTeleportCooldown")
		slots.teleport[1]:SetAttribute("active", true)
		slots.teleport[1].abilityText.Text = "TRICKERY"

		-- tell the server
		abilitiesRemote:FireServer("teleport")

		-- slow the EXE down while the teleport is prepared
		stats:SetAttribute("walkingSpeed", 6)
		stats:SetAttribute("runningSpeed", 8)

		-- local preparation sound on the root part
		local hrp = character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart
		if hrp then
			local prepSound = Instance.new("Sound")
			prepSound.SoundId = "rbxassetid://88631266198268"
			prepSound.Volume = 3
			prepSound.Parent = hrp
			prepSound:Play()
			game:GetService("Debris"):AddItem(prepSound, TRICKERY_WINDUP)
		end

		-- restore everything once the wind-up is over
		task.delay(TRICKERY_WINDUP, function()
			isTrickeryActive = false

			-- Sonic.exe's normal speeds
			stats:SetAttribute("walkingSpeed", 16)
			stats:SetAttribute("runningSpeed", 45)

			slots.teleport[1]:SetAttribute("active", false)
			slots.teleport[1].abilityText.Text = ""
		end)
	end

	humanoid.Died:Connect(function()
		isTrickeryActive = false
	end)
end

return teleport
