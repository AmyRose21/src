--[[
    ANIMATOR · PLAYER SOUNDS · SHORTCUTS  (client side)

    Helpers that create and update the movement sounds of a character. playerSounds/init.luau
    calls setShortcuts first; every other function of the module is defined inside it (they only
    exist after that call) and closes over the objects passed to it.

    setShortcuts(...) arguments (from the real call site in playerSounds/init.luau):
      stats                Instance     PlayerGui.stats (attribute "muteFootstepSounds")
      humanoid             Humanoid     FloorMaterial (sent with every FireServer)
      humanoidRootPart     Part         the local character's HumanoidRootPart; sounds created in
                                       any other parent get RollOffMinDistance = 15
      localStorage         Instance     ReplicatedStorage.localStorage ("footsteps" templates)
      _                    Instance     localStorage.particlesStorage (not used here)
      currentMap           Instance     workspace.game.currentMap (parent of the footstep decals)
      collectionService    CollectionService
      _                    Debris       (not used here)
      soundService         SoundService  its "soundEffects" SoundGroup receives every created sound
      playerSoundsRemote   RemoteEvent   remotes.playerSounds (FireServer "footstep", floorMaterial)

    Other exported functions (called from playerSounds/init.luau unless noted):
      requestTable(tableName)        the "footstepSounds" or "jumpSounds" data table
      createSound(name, volume, octave, playbackSpeed, soundId, parent)
      setTargetSounds(targetCharacter)
      updateFootstepSounds(walkSound, landSound, floorMaterial, _, walkSoundOverridden)
      removeRootSounds(rootPart)
      getRotationBetween(fromVector, toVector)
      setCharacterUniqueSounds(characterTag, soundName, soundProperties)   soundProperties = { id, volume, speed }
      linkAnimationFootsteps(animationTrack, footstepSound, minPitch, maxPitch)   pitch range, in /100
      createFootstep(footstepName, groundHit, color, transparency)        not called by any module
]]
local shortcuts = {}
function shortcuts.setShortcuts(stats, humanoid, humanoidRootPart, localStorage, _, currentMap, collectionService, _, soundService, playerSoundsRemote)
	function shortcuts.requestTable(tableName)
		-- footstepSounds: per material group { { materials }, { walk sound id, walk volume },
		-- { land sound id, land volume } }
		return ({
			footstepSounds = {
				{
					{ "Grass", "LeafyGrass" },
					{ "rbxassetid://131293837026312", 0.2 },
					{ "rbxassetid://8871078725", 3 }
				},
				{
					{ "Ground" },
					{ "rbxassetid://549000724", 8 },
					{ "rbxassetid://8871078725", 3 }
				},
				{
					{ "Sand", "Snow" },
					{ "rbxassetid://98556994809595", 1.5 },
					{ "rbxassetid://8871078725", 2 }
				},
				{
					{ "Plastic", "SmoothPlastic" },
					{ "rbxassetid://772157562", 0.2 },
					{ "rbxassetid://7483914685", 1.5 }
				},
				{
					{ "Cobblestone", "Slate", "Pavement", "Basalt", "Brick" },
					{ "rbxassetid://5761648082", 0.3 },
					{ "rbxassetid://6214472296", 3 }
				},
				{
					{ "Marble", "Concrete" },
					{ "rbxassetid://7483861341", 0.3 },
					{ "rbxassetid://6214472296", 3 }
				},
				{
					{ "Metal" },
					{ "rbxassetid://379482691", 0.7 },
					{ "rbxassetid://6465820937", 1 }
				},
				{
					{ "CorrodedMetal" },
					{ "rbxassetid://85406315701143", 0.3 },
					{ "rbxassetid://6465820937", 1 }
				},
				{
					{ "DiamondPlate" },
					{ "rbxassetid://348649563", 0.6 },
					{ "rbxassetid://7483914750", 3 }
				},
				{
					{ "WoodPlanks" },
					{ "rbxassetid://2812419402", 2 },
					{ "rbxassetid://7483914685", 3 }
				},
				{
					{ "Wood" },
					{ "rbxassetid://1612936942", 0.3 },
					{ "rbxassetid://7483914685", 3 }
				},
				{
					{ "Ice", "Glass" },
					{ "rbxassetid://94536404584760", 1 },
					{ "rbxassetid://9117950896", 4 }
				}
			},
			jumpSounds = {
				type1 = { "rbxassetid://151681170", 1.2 },
				type2 = { "rbxassetid://1295417556", 0.7 },
				type3 = { "rbxassetid://4849582573", 1.4 }
			}
		})[tableName]
	end
	function shortcuts.createSound(name, volume, octave, playbackSpeed, soundId, parent)
		if parent:FindFirstChild(name) == nil then
			local sound = Instance.new("Sound")
			local pitchShift = Instance.new("PitchShiftSoundEffect")
			sound.Name = name
			sound.Volume = volume
			sound.PlaybackSpeed = playbackSpeed
			sound.SoundId = soundId
			sound.SoundGroup = soundService.soundEffects
			sound.Parent = parent
			pitchShift.Name = "pitch"
			pitchShift.Octave = octave or 1
			pitchShift.Parent = sound
			-- sounds of the other characters are only heard up close
			if parent ~= humanoidRootPart then
				sound.RollOffMinDistance = 15
			end
			return sound
		else
			return
		end
	end
	function shortcuts.setTargetSounds(targetCharacter)
		local targetRootPart = targetCharacter:WaitForChild("HumanoidRootPart")
		if targetRootPart:FindFirstChild("walk") == nil then
			shortcuts.removeRootSounds(targetRootPart)
			shortcuts.createSound("walk", 0.4, 1, 1, "rbxassetid://" .. 7483861341, targetRootPart)
			shortcuts.createSound("land", 1, 1, 1, "rbxassetid://" .. 6214472296, targetRootPart)
			shortcuts.createSound("crawl", 3, 1, 1, "rbxassetid://" .. 9113702211, targetRootPart)
			shortcuts.createSound("jump", 0.4, 1, 1, "rbxassetid://" .. 4732049288, targetRootPart)
			shortcuts.createSound("softSound", 1, 1, 1, "rbxassetid://" .. 9113486175, targetRootPart)
			shortcuts.createSound("hardSound", 0.8, 1, 1, "rbxassetid://" .. 9113493156, targetRootPart)
			shortcuts.createSound("climb", 1, 1, 1, "rbxassetid://" .. 6214569720, targetRootPart)

			if collectionService:HasTag(targetCharacter, "metalsonic") then
				shortcuts.createSound("cling", 0.15, 1, 1, "rbxassetid://" .. 8086631549, targetRootPart)
				return
			elseif collectionService:HasTag(targetCharacter, "kolossos") then
				shortcuts.createSound("heavy", 0.25, 1, 1, "rbxassetid://" .. 76634052345508, targetRootPart)
			end
		end
	end
	function shortcuts.updateFootstepSounds(walkSound, landSound, floorMaterial, _, walkSoundOverridden)
		if walkSound ~= nil and landSound ~= nil then
			local footstepSounds = shortcuts.requestTable("footstepSounds")
			for _, materialGroup in pairs(footstepSounds) do
				for _, materialName in pairs(materialGroup[1]) do
					-- kept from the original: the land sound is compared with the volume entry [2] of the group
					if tostring(floorMaterial) == "Enum.Material." .. materialName and landSound.SoundId ~= materialGroup[3][2] then
						if walkSoundOverridden == false then
							walkSound.SoundId = materialGroup[2][1]
							walkSound.Volume = materialGroup[2][2]
						end
						landSound.SoundId = materialGroup[3][1]
						landSound.Volume = materialGroup[3][2]
					end
				end
			end
		end
	end
	function shortcuts.removeRootSounds(rootPart)
		for _, child in pairs(rootPart:GetChildren()) do
			if child.ClassName == "Sound" then
				child:Destroy()
			end
		end
	end
	function shortcuts.getRotationBetween(fromVector, toVector)
		local _ = fromVector:Dot(toVector)
		local crossProduct = fromVector:Cross(toVector)
		return CFrame.Angles(crossProduct.X, crossProduct.Y, crossProduct.Z)
	end
	function shortcuts.setCharacterUniqueSounds(characterTag, soundName, soundProperties)
		local characterTagAddedConnection = nil
		-- never called (dead in the original): the loop and the connection below repeat its body
		local function _(taggedCharacter)
			local taggedSound = taggedCharacter:WaitForChild("HumanoidRootPart"):WaitForChild(soundName)
			taggedSound.SoundId = "rbxassetid://" .. soundProperties[1]
			taggedSound.Volume = soundProperties[2]
			taggedSound.PlaybackSpeed = soundProperties[3]
		end
		for _, taggedCharacter in pairs(collectionService:GetTagged(characterTag)) do
			local taggedSound = taggedCharacter:WaitForChild("HumanoidRootPart"):WaitForChild(soundName)
			taggedSound.SoundId = "rbxassetid://" .. soundProperties[1]
			taggedSound.Volume = soundProperties[2]
			taggedSound.PlaybackSpeed = soundProperties[3]
		end
		characterTagAddedConnection = collectionService:GetInstanceAddedSignal(characterTag):Connect(function(addedCharacter)
			local addedSound = addedCharacter:WaitForChild("HumanoidRootPart"):WaitForChild(soundName)
			addedSound.SoundId = "rbxassetid://" .. soundProperties[1]
			addedSound.Volume = soundProperties[2]
			addedSound.PlaybackSpeed = soundProperties[3]
		end)
	end
	function shortcuts.linkAnimationFootsteps(animationTrack, footstepSound, minPitch, maxPitch)
		local pitchShift = footstepSound:WaitForChild("pitch")
		local footstepMarkerConnection = nil
		footstepMarkerConnection = animationTrack:GetMarkerReachedSignal("footstep"):Connect(function()
			if stats:GetAttribute("muteFootstepSounds") ~= true then
				if footstepSound.Name == "walk" and humanoidRootPart:FindFirstChild("heavy") then
					pitchShift.Octave = math.random(60, 80) / 100
					footstepSound.Volume = 0.8
				end
				footstepSound.PlaybackSpeed = math.random(minPitch, maxPitch) / 100
				footstepSound:Play()
				playerSoundsRemote:FireServer("footstep", humanoid.FloorMaterial)
			end
			if humanoidRootPart:FindFirstChild("cling") or humanoidRootPart:FindFirstChild("heavy") then
				local footstepEffectSound = humanoidRootPart:FindFirstChild("cling") or humanoidRootPart:FindFirstChild("heavy")
				if stats:GetAttribute("muteFootstepSounds") ~= true then
					footstepEffectSound:Play()
					footstepEffectSound.PlaybackSpeed = math.random(minPitch, maxPitch) / 100
				end
			end
		end)
	end
	function shortcuts.createFootstep(footstepName, groundHit, color, transparency)
		local footstep = localStorage:WaitForChild("footsteps")[footstepName]:Clone()
		local rotation = shortcuts.getRotationBetween(footstep.CFrame.UpVector, groundHit.Normal)
		local groundColor = groundHit.Instance.Color
		footstep.footstep.Color3 = color or Color3.new(groundColor.R * 0.7, groundColor.G * 0.7, groundColor.B * 0.7)
		footstep.footstep.Transparency = transparency or 0
		footstep.Parent = currentMap
		footstep.CFrame = footstep.CFrame * rotation
		footstep.CFrame = CFrame.new(groundHit.Position) * CFrame.Angles(0, math.rad(humanoidRootPart.Orientation.Y + 180), 0)
		footstep.Position = footstep.Position + Vector3.new(0, 0.05000000074505806, 0, 0)
	end
end
return shortcuts
