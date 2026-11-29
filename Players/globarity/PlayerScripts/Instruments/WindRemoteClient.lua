local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerPreferences = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("PlayerPreferences"))
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

local InstrumentAudio = ReplicatedStorage2:WaitForChild("InstrumentAudio")
local windState = InstrumentAudio:WaitForChild("Remotes"):WaitForChild("WindState")
local Winds = require(InstrumentAudio.SoundLibrary:WaitForChild("Winds"))
local InstrumentSampleStarts = require(InstrumentAudio.Client:WaitForChild("InstrumentSampleStarts"))

local v = {
	C = 0,
	["C#"] = 1,
	Db = 1,
	D = 2,
	["D#"] = 3,
	Eb = 3,
	E = 4,
	F = 5,
	["F#"] = 6,
	Gb = 6,
	G = 7,
	["G#"] = 8,
	Ab = 8,
	A = 9,
	["A#"] = 10,
	Bb = 10,
	B = 11
}

local v2 = {
	pp = 0.25,
	p = 0.55,
	mf = 1,
	f = 1.5,
	ff = 2
}

local function parseNote(value: string)
	local name, v3 = string.match(value, "^([A-G][#b]?)(%-?%d+)$")

	if not (name and v3) then
		return nil
	end

	local semitone = v[name]

	if semitone == nil then
		return nil
	end

	local octave = tonumber(v3)

	return {
		Name = name,
		Octave = octave,
		Semitone = semitone,
		Midi = (octave + 1) * 12 + semitone
	}
end

local function semitoneToPlaybackSpeed(p: number) -- 1 equivalent call inferred from this helper
	return 2 ^ (p / 12)
end

local function getEmitterAttachment(tool)
	local handle = tool:FindFirstChild("Handle")

	if not (handle and handle:IsA("BasePart")) then
		return nil
	end

	local audioEmitter = handle:FindFirstChild("AudioEmitter")

	if not audioEmitter then
		audioEmitter = Instance.new("Attachment")
		audioEmitter.Name = "AudioEmitter"
		audioEmitter.Parent = handle
	end

	return audioEmitter
end

local function isBasePartHiddenLocally(handle): boolean -- 1 equivalent call inferred from this helper
	if handle then
		return handle.LocalTransparencyModifier >= 1
	end

	return false
end

local function isRemoteWindHiddenLocally(player, p: string)
	local character = player.Character

	if not character then
		return false
	end

	for _, tool in ipairs(character:GetChildren()) do
		if not (tool:IsA("Tool") and tool:GetAttribute("InstrumentId") == p) then
			continue
		end

		local handle = tool:FindFirstChild("Handle")

		if handle and handle:IsA("BasePart") then
			return isBasePartHiddenLocally(handle) -- inferred equivalent call
		end
	end

	return false
end

local v3 = {}

local function getRemoteWindKey(p, p2: string) -- 2 equivalent calls inferred from this helper
	return tostring(p.UserId) .. ":" .. tostring(p2)
end

local function getRemoteEmitterForPlayer(player, p: string)
	local character = player.Character

	if not character then
		return nil
	end

	for _, tool in ipairs(character:GetChildren()) do
		if tool:IsA("Tool") and tool:GetAttribute("InstrumentId") == p then
			return getEmitterAttachment(tool)
		end
	end

	return nil
end

local function getRemoteWindState(p, p2: string)
	local remoteWindKey = getRemoteWindKey(p, p2) -- inferred equivalent call
	local v4 = v3[remoteWindKey]

	if v4 then
		return v4
	end

	local v5 = {
		Sounds = {},
		ActiveSound = nil,
		ActiveAnchorKey = nil,
		ActiveTween = nil,
		ActiveVolumeTween = nil
	}

	v3[remoteWindKey] = v5
	return v5
end

local function getWindConfig(childName: string)
	local moduleScript = InstrumentAudio.Configs:FindFirstChild(childName)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)

	if success then
		return result
	end

	warn("[WindRemoteClient] Failed to require config:", childName, result)
	return nil
end

local function getWindSoundTable(windConfig) -- 1 equivalent call inferred from this helper
	local set = windConfig.Sound and windConfig.Sound.Set or windConfig.InstrumentId
	return Winds[set]
end

local function findBestAnchorFromWindConfig(windConfig, p: string)
	local anchors = windConfig.Sound and windConfig.Sound.Anchors

	if typeof(anchors) ~= "table" then
		return nil, nil
	end

	local v4 = parseNote(p)

	if not v4 then
		return nil, nil
	end

	local v5 = nil
	local v6 = nil

	for k, anchor in pairs(anchors) do
		local v7 = parseNote(k)

		if not v7 then
			continue
		end

		local v8 = v4.Midi - v7.Midi

		if not (v5 == nil or math.abs(v8) < math.abs(v5)) then
			continue
		end

		v6 = anchor
		v5 = v8
	end

	return v6, v5
end

local function getRemoteConfiguredVolume(p, value: string?, p2: string) -- 2 equivalent calls inferred from this helper
	local sound = p.Sound or {}
	local volumeBySoundKey = sound.VolumeBySoundKey
	return (volumeBySoundKey and volumeBySoundKey[p2] or sound.Volume or 0.7) * (v2[value or "mf"] or 1)
end

local function clearRemoteWindAudio(state)
	if state.ActiveTween then
		state.ActiveTween:Cancel()
	end

	if state.ActiveVolumeTween then
		state.ActiveVolumeTween:Cancel()
	end

	for _, sound in pairs(state.Sounds) do
		sound:Destroy()
	end

	table.clear(state.Sounds)
	state.Emitter = nil
	state.ActiveSound = nil
	state.ActiveAnchorKey = nil
	state.ActiveTween = nil
	state.ActiveVolumeTween = nil
	state.TargetVolume = nil
	state.TargetSpeed = nil
end

local function getOrCreateRemoteAnchorSound(p, p2: string, bestAnchorFromWindConfig: string, soundId: string, windConfig, value: string?)
	local remoteEmitterForPlayer = getRemoteEmitterForPlayer(p, p2)

	if not remoteEmitterForPlayer then
		return nil
	end

	local remoteWindState = getRemoteWindState(p, p2)
	local sound = remoteWindState.Sounds[bestAnchorFromWindConfig]

	if remoteWindState.Emitter ~= remoteEmitterForPlayer or sound and sound.Parent ~= remoteEmitterForPlayer then
		clearRemoteWindAudio(remoteWindState)
		remoteWindState.Emitter = remoteEmitterForPlayer
		sound = nil
	end

	if sound and sound.Parent then
		return sound
	end

	local sound2 = Instance.new("Sound")
	sound2.SoundGroup = PlayerPreferences.SoundGroup("Instruments")
	sound2.Name = "RemoteWindAnchor_" .. tostring(bestAnchorFromWindConfig)
	sound2.SoundId = soundId
	sound2.Volume = getRemoteConfiguredVolume(windConfig, value, bestAnchorFromWindConfig) -- inferred equivalent call
	sound2.RollOffMode = Enum.RollOffMode.InverseTapered
	sound2.RollOffMaxDistance = 250
	sound2.EmitterSize = 25
	sound2.Looped = true
	local loopRegions = windConfig.Sound.LoopRegions

	if loopRegions and loopRegions[bestAnchorFromWindConfig] then
		sound2.LoopRegion = loopRegions[bestAnchorFromWindConfig]
		sound2.PlaybackRegionsEnabled = true
	end

	sound2.PlaybackSpeed = 1
	sound2.Parent = remoteEmitterForPlayer

	remoteWindState.Sounds[bestAnchorFromWindConfig] = sound2
	return sound2
end

local function applyRemoteActiveVolume(remoteWindState, remoteAnchorSound, remoteConfiguredVolume: number)
	if remoteWindState.TargetVolume == remoteConfiguredVolume then
		return
	end

	remoteWindState.TargetVolume = remoteConfiguredVolume

	if remoteWindState.ActiveVolumeTween then
		remoteWindState.ActiveVolumeTween:Cancel()
		remoteWindState.ActiveVolumeTween = nil
	end

	remoteWindState.ActiveVolumeTween = TweenService:Create(
		remoteAnchorSound,
		TweenInfo.new(0.06, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
		{ Volume = remoteConfiguredVolume }
	)

	remoteWindState.ActiveVolumeTween:Play()
end

local function stopRemoteWind(p, p2: string)
	local v4 = v3[getRemoteWindKey(p, p2)] -- inferred equivalent call

	if not v4 then
		return
	end

	if v4.ActiveTween then
		v4.ActiveTween:Cancel()
		v4.ActiveTween = nil
	end

	if v4.ActiveVolumeTween then
		v4.ActiveVolumeTween:Cancel()
		v4.ActiveVolumeTween = nil
	end

	v4.TargetVolume = nil
	v4.TargetSpeed = nil

	if v4.ActiveSound then
		v4.ActiveSound:Stop()
	end
end

local function destroyRemoteWindStateByKey(p: string) -- 1 equivalent call inferred from this helper
	local v4 = v3[p]

	if not v4 then
		return
	end

	clearRemoteWindAudio(v4)
	v3[p] = nil
end

local function destroyRemoteWindStatesForPlayer(p)
	local v4 = tostring(p.UserId) .. ":"
	local v5 = {}

	for k in pairs(v3) do
		if string.sub(k, 1, #v4) == v4 then
			table.insert(v5, k)
		end
	end

	for _, v6 in ipairs(v5) do
		destroyRemoteWindStateByKey(v6) -- inferred equivalent call
	end
end

local function updateRemoteWind(p, p2: string, value: string, value2: string?, flag: boolean?)
	if isRemoteWindHiddenLocally(p, p2) then
		stopRemoteWind(p, p2)
		return
	end

	local windConfig = getWindConfig(p2)

	if not windConfig then
		return
	end

	local windSoundTable = getWindSoundTable(windConfig) -- inferred equivalent call

	if not windSoundTable then
		return
	end

	local bestAnchorFromWindConfig, v4 = findBestAnchorFromWindConfig(windConfig, value)

	if not bestAnchorFromWindConfig or v4 == nil then
		return
	end

	local soundId = windSoundTable[bestAnchorFromWindConfig]

	if not soundId then
		return
	end

	local remoteWindState = getRemoteWindState(p, p2)
	local remoteAnchorSound = getOrCreateRemoteAnchorSound(p, p2, bestAnchorFromWindConfig, soundId, windConfig, value2)

	if not remoteAnchorSound then
		return
	end

	local remoteConfiguredVolume = getRemoteConfiguredVolume(windConfig, value2, bestAnchorFromWindConfig) -- inferred equivalent call
	local v5 = semitoneToPlaybackSpeed(v4) -- inferred equivalent call
	local v6 = flag == true and remoteAnchorSound.PlaybackRegionsEnabled

	if remoteWindState.ActiveSound == remoteAnchorSound then
		remoteWindState.ActiveAnchorKey = bestAnchorFromWindConfig

		if remoteAnchorSound.IsPlaying then
			applyRemoteActiveVolume(remoteWindState, remoteAnchorSound, remoteConfiguredVolume)

			if remoteWindState.TargetSpeed ~= v5 then
				remoteWindState.TargetSpeed = v5

				if remoteWindState.ActiveTween then
					remoteWindState.ActiveTween:Cancel()
					remoteWindState.ActiveTween = nil
				end

				if v6 then
					remoteAnchorSound.PlaybackSpeed = v5
				else
					remoteWindState.ActiveTween = TweenService:Create(
						remoteAnchorSound,
						TweenInfo.new(0.01, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
						{ PlaybackSpeed = v5 }
					)

					remoteWindState.ActiveTween:Play()
				end
			end
		else
			if remoteWindState.ActiveTween then
				remoteWindState.ActiveTween:Cancel()
				remoteWindState.ActiveTween = nil
			end

			if remoteWindState.ActiveVolumeTween then
				remoteWindState.ActiveVolumeTween:Cancel()
				remoteWindState.ActiveVolumeTween = nil
			end

			remoteWindState.TargetVolume = remoteConfiguredVolume
			remoteWindState.TargetSpeed = v5
			remoteAnchorSound.Volume = remoteConfiguredVolume
			remoteAnchorSound.PlaybackSpeed = v5
			remoteAnchorSound.TimePosition = InstrumentSampleStarts[soundId] or 0
			remoteAnchorSound:Play()
		end
	else
		local isPlaying = v6 and remoteWindState.ActiveSound and remoteWindState.ActiveSound.IsPlaying

		if remoteWindState.ActiveSound and remoteWindState.ActiveSound.IsPlaying then
			remoteWindState.ActiveSound:Stop()
		end

		if remoteWindState.ActiveTween then
			remoteWindState.ActiveTween:Cancel()
			remoteWindState.ActiveTween = nil
		end

		if remoteWindState.ActiveVolumeTween then
			remoteWindState.ActiveVolumeTween:Cancel()
			remoteWindState.ActiveVolumeTween = nil
		end

		remoteWindState.TargetVolume = remoteConfiguredVolume
		remoteWindState.TargetSpeed = v5
		remoteWindState.ActiveSound = remoteAnchorSound
		remoteWindState.ActiveAnchorKey = bestAnchorFromWindConfig
		local activeSound = remoteWindState.ActiveSound
		local timePosition

		if isPlaying then
			timePosition = remoteAnchorSound.LoopRegion.Min
		else
			timePosition = InstrumentSampleStarts[soundId] or 0
		end

		activeSound.TimePosition = timePosition
		remoteWindState.ActiveSound.PlaybackSpeed = v5
		remoteWindState.ActiveSound.Volume = remoteConfiguredVolume
		remoteWindState.ActiveSound:Play()
	end
end

local v4 = {}

local function bindRemotePlayer(p) -- 1 equivalent call inferred from this helper
	if p == LocalPlayer then
		return
	end

	local connection = v4[p]

	if connection then
		connection:Disconnect()
	end

	v4[p] = p.CharacterRemoving:Connect(function()
		destroyRemoteWindStatesForPlayer(p)
	end)
end

for _, v5 in ipairs(Players:GetPlayers()) do
	bindRemotePlayer(v5) -- inferred equivalent call
end

Players.PlayerAdded:Connect(bindRemotePlayer)
Players.PlayerRemoving:Connect(function(player)
	destroyRemoteWindStatesForPlayer(player)
	local connection = v4[player]

	if connection then
		connection:Disconnect()
		v4[player] = nil
	end
end)

windState.OnClientEvent:Connect(function(p, p2, p3, value, p4, p5)
	if p == LocalPlayer then
		return
	end

	if isRemoteWindHiddenLocally(p, p3) then
		stopRemoteWind(p, p3)
	elseif p2 == "Stop" then
		stopRemoteWind(p, p3)
	elseif p2 == "Start" or p2 == "Update" then
		if typeof(value) ~= "string" then
			return
		end

		updateRemoteWind(p, p3, value, p4, p2 == "Update" and p5 == true)
	end
end)