-- === BEGIN AmyMusicOverride.server.luau ===
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local remotes = ReplicatedStorage:FindFirstChild("remotes")
if not remotes then
	remotes = Instance.new("Folder")
	remotes.Name = "remotes"
	remotes.Parent = ReplicatedStorage
end

local overrideRemote = remotes:FindFirstChild("AmyMusicOverride")
if not overrideRemote then
	overrideRemote = Instance.new("RemoteEvent")
	overrideRemote.Name = "AmyMusicOverride"
	overrideRemote.Parent = remotes
end

local activeOverrideSound = nil
local skipStart = 0
local skipTo = 0
local skipConnection = nil

overrideRemote.OnServerEvent:Connect(function(player, action, config)
	if player.Name ~= "AmyRose_Dm0" and not RunService:IsStudio() then return end

	if action == "Play" then
		if activeOverrideSound then activeOverrideSound:Destroy() end
		if skipConnection then skipConnection:Disconnect() skipConnection = nil end

		ReplicatedStorage:SetAttribute("GlobalMusicOverride", true)

		activeOverrideSound = Instance.new("Sound")
		activeOverrideSound.Name = "AmyPrimeCustomOverride"
		activeOverrideSound.SoundId = "rbxassetid://" .. tostring(config.id)
		activeOverrideSound.Volume = config.volume or 2
		activeOverrideSound.PlaybackSpeed = config.speed or 1
		activeOverrideSound.Looped = true

		local pitchShift = Instance.new("PitchShiftSoundEffect")
		pitchShift.Name = "PitchCorrection"
		pitchShift.Octave = config.pitch or 1
		pitchShift.Parent = activeOverrideSound

		activeOverrideSound.Parent = SoundService
		activeOverrideSound:Play()

		if config.timePos and config.timePos > 0 then
			activeOverrideSound.TimePosition = config.timePos
		end

		skipStart = config.skipStart or 0
		skipTo = config.skipTo or 0

		if skipStart > 0 and skipTo > 0 then
			skipConnection = RunService.Heartbeat:Connect(function()
				if activeOverrideSound and activeOverrideSound.Parent then
					if activeOverrideSound.TimePosition >= skipStart and activeOverrideSound.TimePosition < skipTo then
						activeOverrideSound.TimePosition = skipTo
					end
				else
					if skipConnection then skipConnection:Disconnect() skipConnection = nil end
				end
			end)
		end

	elseif action == "Stop" then
		ReplicatedStorage:SetAttribute("GlobalMusicOverride", false)
		if activeOverrideSound then
			activeOverrideSound:Destroy()
			activeOverrideSound = nil
		end
		if skipConnection then
			skipConnection:Disconnect()
			skipConnection = nil
		end

	elseif action == "UpdateLMSConfigs" then
		local jsonString = HttpService:JSONEncode(config)
		ReplicatedStorage:SetAttribute("CustomLMSConfigs", jsonString)
		print("[AmyMusicOverride] LMS Custom Configs Actualizados en ReplicatedStorage.")
	end
end)

print("[AmyMusicOverride] Servidor Global de Música Iniciado con Auto-Timer.")
-- === END AmyMusicOverride.server.luau ===