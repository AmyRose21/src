--[[
    ABILITY BASICS · per-character router  (client side)

    setAbilityBasics(...) is called once per morphed character by abilities/init with the
    whole framework context. It
      1. resolves the character variant to its base kit module (maria -> amy, fiona -> rouge, ...),
      2. initialises the shared helpers (shortcuts.setShortcuts) with the same arguments
         for every kit,
      3. calls that kit's setter (setSonicExeVariables, setKolossosVariables, ...) with the
         positional arguments the kit expects. The order of every call below is part of
         the kit contract and must not change.
    Dante (a PursuitCore proxy rig) has its own branch at the top.

    setAbilityBasics(...) arguments (verified at runtime, not from the old dictionary):
      pos  name                    type          meaning
       1   abilitiesScript         ModuleScript  the abilities script (abilities/init); handed to the kits
       2   displayPlayers          Folder        ReplicatedStorage.displayPlayers
       3   stats                   Folder        PlayerGui.stats
       4   _                       ModuleScript  abilities/init again (unused here)
       5   characterClass          string        kit name, e.g. "sonicexe", "kolossos", "amy"
       6   currentCamera           Camera        Workspace.CurrentCamera
       7   character               Model         the local player's character
       8   humanoid                Humanoid
       9   humanoidRootPart        Part          HumanoidRootPart
      10   bodyParts                table        { arm1, arm2, leg1, leg2, head, torso } folders of the character
      11   dataStorage              table         client data module
      12   mobileButtons            table         mobileButtons module
      13   clientReplication        ModuleScript  secondary/clientReplication folder
      14   enviroment               table         enviroment module
      15   frameworkScript          ModuleScript  abilities/init (require(frameworkScript.shortcuts))
      16   mouse                    Mouse
      17   debris                   Debris
      18   userInputService         UserInputService
      19   runService               RunService
      20   contextActionService     ContextActionService
      21   collectionService        CollectionService
      22   tweenService             TweenService
      23   hud                      Folder         hud (cancelText)
      24   secondaryHud             Folder         hud.secondaryHud
      25   abilitiesRemote          RemoteEvent   remotes.abilities
      26   abilitiesGui             ScreenGui     hud.abilities
      27   hitRegRemote             RemoteEvent   remotes.hitReg
      28   actionsRemote            RemoteEvent   remotes.actions
      29   abilityCooldownsRemote   RemoteEvent   remotes.abilityCooldowns
      30   localStorage             Folder        PlayerGui.localStorage
      31   camera                   table         camera module
      32   animator                 table         animator module
      33   regularSoundEffects      Folder        sound effects
      34   enviromentSoundEffects   Folder        environment sound effects
      35   screenEffects            table         screenEffects module
      36   currentSound             Folder        current sound folder
      37   particlesStorage         Folder        particle storage
      38   currentMap               Folder        hud.currentMap
      39   lighting                 Lighting
      40   crosshair                table         crosshair module
      41   playerGui                PlayerGui
      42   debugMode               BoolValue     settingsDisplay.debugMode
]]
return {
	-- see the header for the meaning of every positional argument
	setAbilityBasics = function(	abilitiesScript, displayPlayers, stats, _, characterClass, currentCamera, character, humanoid, humanoidRootPart, bodyParts, dataStorage, mobileButtons, clientReplication, enviroment, frameworkScript, mouse, debris, userInputService, runService, contextActionService, collectionService, tweenService, hud, secondaryHud, abilitiesRemote, abilitiesGui, hitRegRemote, actionsRemote, abilityCooldownsRemote, localStorage, camera, animator, regularSoundEffects, enviromentSoundEffects, screenEffects, currentSound, particlesStorage, currentMap, lighting, crosshair, playerGui, debugMode) -- debugMode = settingsDisplay.debugMode (BoolValue)
		-- [DANTE] PursuitCore's proxy rigs do not carry the TD dummy folders (bodyParts.torso is nil,
		-- so the torso wait below would hang forever and his abilities would never be wired).
		-- He gets his own branch with the SAME setShortcuts call (it ignores torso.torso) and his
		-- own abilityBasics/dante module.
		if characterClass == "dante" then
			local danteShortcuts = require(frameworkScript.shortcuts)
			danteShortcuts.setShortcuts(currentCamera, stats, character, humanoid, humanoidRootPart, nil, debris, tweenService, userInputService, collectionService, runService, contextActionService, hud, dataStorage, hitRegRemote, abilityCooldownsRemote, abilitiesRemote)
			-- pos.10 = script.dante (the module resolves its children from its own `script`,
			-- but the contract stays explicit in case it is reused)
			require(script.dante).setDanteVariables(abilitiesGui, displayPlayers, character, stats, humanoid, humanoidRootPart, abilitiesRemote, dataStorage, danteShortcuts, script.dante, collectionService)
			return
		end
		-- [THE KIT · S74] the same class of PursuitCore proxy rig (no TD dummy folders): own
		-- branch with the same setShortcuts call and his own abilityBasics/thekit module.
		if characterClass == "thekit" then
			local theKitShortcuts = require(frameworkScript.shortcuts)
			theKitShortcuts.setShortcuts(currentCamera, stats, character, humanoid, humanoidRootPart, nil, debris, tweenService, userInputService, collectionService, runService, contextActionService, hud, dataStorage, hitRegRemote, abilityCooldownsRemote, abilitiesRemote)
			-- pos.10 = script.thekit (the module resolves its children from its own `script`, FIX 1 of S54)
			require(script.thekit).setTheKitVariables(abilitiesGui, displayPlayers, character, stats, humanoid, humanoidRootPart, abilitiesRemote, dataStorage, theKitShortcuts, script.thekit, collectionService)
			return
		end

		-- the real torso part, used to attach effects
		local torso = bodyParts.torso:WaitForChild("torso")

		-- Resolve the variant to its base class so the require below cannot fail
		-- [SALLY SPECTER FIX] every variant the dispatch below routes to a kit MUST be remapped
		-- here as well: "sallyspect" (an independent character that runs Sally's kit) was missing,
		-- so the require below asked for script.sallyspect, which does not exist, and the whole
		-- wiring stopped with "sallyspect is not a valid member of ModuleScript" -> the kit never
		-- initialised and every native ability answered "[Abilities] Nativa sin cablear".
		local baseClass = characterClass
		if baseClass == "amyrosefrontier" or baseClass == "amyspectr" then
			baseClass = "amy" -- legacy Amy (TD 1.0): has its own minimal native module (F punch only)
		elseif baseClass == "sallytrue" or baseClass == "sallyspect" then
			baseClass = "sally"
		elseif baseClass == "fiona" then
			baseClass = "rouge" -- Fiona uses Rouge's animation system
		elseif baseClass == "maria" then
			baseClass = "amy" -- Maria uses Amy's animation system
		elseif baseClass == "whisper" then
			baseClass = "silver" -- Whisper uses Silver's animation system
		elseif baseClass == "tangle" then
			baseClass = "silver" -- Tangle uses Silver's animation system
		elseif baseClass == "lilac" then
			baseClass = "shadow" -- Lilac uses Shadow's ability system
		end

		-- shared helpers + the kit module
		local shortcuts = require(frameworkScript.shortcuts)
		local kit = require(script[baseClass])

		-- hitbox connection container handed to the abilities
		local hitboxes = {
			mainHitbox = nil,
			secondaryHitbox = nil
		}

		-- initialise the common shortcuts (same arguments for every kit)
		shortcuts.setShortcuts(currentCamera, stats, character, humanoid, humanoidRootPart, torso, debris, tweenService, userInputService, collectionService, runService, contextActionService, hud, dataStorage, hitRegRemote, abilityCooldownsRemote, abilitiesRemote)

		-- route to the kit; every setter receives its own positional subset in its own order
		if characterClass == "sonicexe" then
			kit.setSonicExeVariables(camera, mobileButtons, screenEffects, enviroment, currentCamera, abilitiesGui, abilitiesScript, shortcuts, dataStorage, hitRegRemote, actionsRemote, abilitiesRemote, hitboxes, character, humanoidRootPart, humanoid, bodyParts, torso, mouse, debris, userInputService, tweenService, contextActionService, collectionService, runService, displayPlayers, animator, stats, secondaryHud, enviromentSoundEffects, currentSound, lighting, localStorage, playerGui)
			return
		elseif characterClass == "kolossos" then
			kit.setKolossosVariables(mobileButtons, screenEffects, enviroment, currentCamera, abilitiesGui, shortcuts, dataStorage, hitRegRemote, actionsRemote, abilitiesRemote, hitboxes, character, humanoidRootPart, humanoid, bodyParts, torso, mouse, debris, userInputService, tweenService, contextActionService, collectionService, runService, displayPlayers, animator, stats, secondaryHud, enviromentSoundEffects, currentSound, lighting, particlesStorage, clientReplication)
			return
		elseif characterClass == "tailsdoll" then
			kit.setTailsDollVariables(currentCamera, stats, character, humanoid, humanoidRootPart, bodyParts, torso, collectionService, runService, tweenService, abilitiesGui, displayPlayers, dataStorage, screenEffects, enviromentSoundEffects, currentSound, shortcuts, animator, abilitiesRemote, hitboxes, secondaryHud, debris)
			return
		elseif characterClass == "tails" then
			kit.setTailsVariables(currentCamera, mobileButtons, abilitiesGui, shortcuts, dataStorage, clientReplication, abilitiesRemote, character, bodyParts.arm1, humanoid, humanoidRootPart, mouse, torso, userInputService, tweenService, debris, contextActionService, collectionService, runService, hitRegRemote, camera, secondaryHud, displayPlayers, stats, regularSoundEffects, currentMap, crosshair, localStorage, abilitiesScript)
			return
		elseif characterClass == "knuckles" then
			kit.setKnucklesVariables(abilitiesGui, shortcuts, character, dataStorage, abilitiesRemote, hitboxes, bodyParts.arm1, bodyParts.torso, torso, collectionService, displayPlayers)
			return
		elseif characterClass == "eggman" then
			kit.setEggmanVariables(currentCamera, abilitiesScript, mouse, stats, abilitiesGui, shortcuts, dataStorage, mobileButtons, abilitiesRemote, character, torso, humanoid, humanoidRootPart, hitboxes, bodyParts.torso, userInputService, runService, contextActionService, tweenService, collectionService, debris, displayPlayers, abilitiesRemote, secondaryHud, localStorage, clientReplication, currentMap, camera, crosshair)
			return
		elseif characterClass == "amylegacy" then
			-- [AMY LEGACY TD 1.0] minimal native wiring: ONLY the hammer punch (F), like Amy in
			-- TD 1.0. Same argument positions as setAmyVariables (the inner module maps them the
			-- same way, see its dictionary). Spin / throw / boost removed.
			kit.setLegacyVariables(currentCamera, mouse, abilitiesScript, abilitiesGui, mobileButtons, shortcuts, dataStorage, screenEffects, abilitiesRemote, stats, character, humanoid, humanoidRootPart, hitboxes, bodyParts.arm1, bodyParts.torso, torso, displayPlayers, camera, debris, runService, contextActionService, userInputService, collectionService, secondaryHud, currentMap, particlesStorage, crosshair)
			return
		elseif characterClass == "amy" or characterClass == "amyrosefrontier" or characterClass == "amyspectr" then
			kit.setAmyVariables(currentCamera, mouse, abilitiesScript, abilitiesGui, mobileButtons, shortcuts, dataStorage, screenEffects, abilitiesRemote, stats, character, humanoid, humanoidRootPart, hitboxes, bodyParts.arm1, bodyParts.torso, torso, displayPlayers, camera, debris, runService, contextActionService, userInputService, collectionService, secondaryHud, currentMap, particlesStorage, crosshair)
			return
		elseif characterClass == "cream" then
			kit.setCreamVariables(particlesStorage, abilitiesGui, shortcuts, dataStorage, abilitiesRemote, currentCamera, character, humanoid, humanoidRootPart, torso, tweenService, debris, runService, collectionService, localStorage, displayPlayers, stats)
			return
		elseif characterClass == "sally" then
			kit.setSallyVariables(abilitiesGui, shortcuts, dataStorage, abilitiesRemote, bodyParts, currentCamera, character, humanoid, humanoidRootPart, torso, runService, collectionService, localStorage, displayPlayers, debugMode)
			return
		elseif characterClass == "sallytrue" or characterClass == "sallyspect" then
			kit.setSallyVariables(abilitiesGui, shortcuts, dataStorage, abilitiesRemote, bodyParts, currentCamera, character, humanoid, humanoidRootPart, torso, runService, collectionService, localStorage, displayPlayers, debugMode)
			return
		elseif characterClass == "shadow" or characterClass == "lilac" then
			kit.setShadowVariables(mouse, stats, abilitiesGui, mobileButtons, camera, shortcuts, dataStorage, abilitiesRemote, currentCamera, debris, userInputService, runService, contextActionService, collectionService, tweenService, character, humanoidRootPart, humanoid, hitboxes, bodyParts, torso, displayPlayers, particlesStorage, secondaryHud, localStorage, regularSoundEffects, clientReplication)
			return
		elseif characterClass == "rouge" then
			kit.setRougeVariables(abilitiesScript, debris, character, humanoid, abilitiesGui, shortcuts, dataStorage, abilitiesRemote, humanoidRootPart, torso, displayPlayers, stats, contextActionService, collectionService, secondaryHud, regularSoundEffects, currentMap)
			return
		elseif characterClass == "fiona" then
			-- [FIONA] placeholder - no native ability setup (custom system)
			return
		elseif characterClass == "maria" then
			-- [MARIA] placeholder - no native ability setup (custom system)
			return
		elseif characterClass == "whisper" then
			-- [WHISPER] placeholder - no native ability setup (custom system)
			return
		elseif characterClass == "tangle" then
			-- [TANGLE] placeholder - no native ability setup (custom system)
			return
		elseif characterClass == "metalsonic" then
			kit.setMetalSonicVariables(stats, hitboxes, bodyParts, currentCamera, mouse, abilitiesRemote, hitRegRemote, tweenService, collectionService, userInputService, contextActionService, debris, character, humanoidRootPart, humanoid, abilitiesGui, crosshair, dataStorage, shortcuts, camera, mobileButtons, displayPlayers, currentMap, clientReplication, secondaryHud, abilitiesScript)
			return
		elseif characterClass == "sonic" then
			-- exactly the variables Sonic needs (clean and safe)
			kit.setSonicVariables(character, humanoidRootPart, humanoid, abilitiesGui, abilitiesRemote, shortcuts, dataStorage, debris, stats, displayPlayers)
			return
		elseif characterClass == "vanilla" then
			-- abilitiesGui = abilities HUD, currentCamera = displayPlayers, dataStorage = data, shortcuts = shortcuts,
			-- userInputService = UserInputService, mobileButtons = mobileButtons, abilitiesRemote = ability remote,
			-- character = character, humanoidRootPart = HRP, humanoid = humanoid, stats = stats, bodyParts = body parts
			kit.setVanillaVariables(abilitiesGui, displayPlayers, dataStorage, shortcuts, userInputService, mobileButtons, abilitiesRemote, character, humanoidRootPart, humanoid, stats, bodyParts)
			return
		elseif characterClass == "silver" then
			kit.setSilverVariables(currentCamera, character, humanoidRootPart, humanoid, stats, mouse, displayPlayers, runService, userInputService, contextActionService, collectionService, abilitiesGui, abilitiesRemote, dataStorage, mobileButtons, crosshair, clientReplication, shortcuts, camera, secondaryHud, currentMap, localStorage)
			return
		else
			if characterClass == "blaze" then
				kit.setBlazeVariables(mouse, currentCamera, character, humanoid, humanoidRootPart, stats, contextActionService, userInputService, tweenService, runService, debris, collectionService, displayPlayers, abilitiesGui, abilitiesRemote, dataStorage, shortcuts, hitboxes, screenEffects, mobileButtons, camera, secondaryHud, hitRegRemote, clientReplication, localStorage)
			end
			return
		end
	end
}
