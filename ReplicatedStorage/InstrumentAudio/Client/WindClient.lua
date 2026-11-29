local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RehearsalUI = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RehearsalUI"))
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")

local InstrumentAudio = ReplicatedStorage:WaitForChild("InstrumentAudio")
local Winds = require(InstrumentAudio.SoundLibrary:WaitForChild("Winds"))
local InstrumentSampleStarts = require(InstrumentAudio.Client:WaitForChild("InstrumentSampleStarts"))
local InstrumentUI = require(InstrumentAudio:WaitForChild("Client"):WaitForChild("InstrumentUI"))
local KeyboardPiano = require(InstrumentAudio:WaitForChild("Client"):WaitForChild("UIBuilders"):WaitForChild("KeyboardPiano"))
local PianoKeyboardLayout = require(InstrumentAudio.Client:WaitForChild("PianoKeyboardLayout"))

local windState = InstrumentAudio:WaitForChild("Remotes"):WaitForChild("WindState")
local WindPose = require(ReplicatedStorage:WaitForChild("InstrumentSystem"):WaitForChild("WindPose"))

local LocalPlayer = Players.LocalPlayer

local WindClient = {}
WindClient.__index = WindClient

WindClient._savedState = {}

task.defer(function()
	local windAudioCache = Instance.new("Folder")
	windAudioCache.Name = "WindAudioCache"
	windAudioCache.Parent = game:GetService("SoundService")
	local set = {}
	local v = {}

	for _, wind in pairs(Winds) do
		for _, soundId in pairs(wind) do
			if typeof(soundId) ~= "string" or set[soundId] then
				continue
			end

			set[soundId] = true
			local sound = Instance.new("Sound")
			sound.SoundId = soundId
			sound.Volume = 0
			sound.Parent = windAudioCache
			v[#v + 1] = sound
		end
	end

	local success, result = pcall(function()
		ContentProvider:PreloadAsync(v)
	end)

	if not success then
		warn("[Wind audio] Preload failed:", result)
	end
end)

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
	[0] = "C",
	[1] = "C#",
	[2] = "D",
	[3] = "D#",
	[4] = "E",
	[5] = "F",
	[6] = "F#",
	[7] = "G",
	[8] = "G#",
	[9] = "A",
	[10] = "A#",
	[11] = "B"
}

local v3 = {
	[0] = "C",
	[1] = "C#/Db",
	[2] = "D",
	[3] = "D#/Eb",
	[4] = "E",
	[5] = "F",
	[6] = "F#/Gb",
	[7] = "G",
	[8] = "G#/Ab",
	[9] = "A",
	[10] = "A#/Bb",
	[11] = "B"
}

local function isSmallScreen(): boolean
	local currentCamera = workspace.CurrentCamera

	if currentCamera then
		return currentCamera.ViewportSize.X < 900
	end

	return false
end

local function getStateKey(localPlayer, instrumentId: string) -- 2 equivalent calls inferred from this helper
	return tostring(localPlayer.UserId) .. ":" .. tostring(instrumentId)
end

local function parseNote(value: string)
	local name, v4 = string.match(value, "^([A-G][#b]?)(%-?%d+)$")

	if not (name and v4) then
		return nil
	end

	local semitone = v[name]

	if semitone == nil then
		return nil
	end

	local octave = tonumber(v4)

	return {
		Name = name,
		Octave = octave,
		Semitone = semitone,
		Midi = (octave + 1) * 12 + semitone
	}
end

local function midiToSharpNote(p: number) -- 4 equivalent calls inferred from this helper
	local v4 = p % 12
	local v5 = math.floor(p / 12) - 1
	return `{v2[v4]}{v5}`
end

local function midiToDisplayNote(p: number) -- 3 equivalent calls inferred from this helper
	local v4 = p % 12
	local v5 = math.floor(p / 12) - 1
	return `{v3[v4]}{v5}`
end

local function semitoneToPlaybackSpeed(p: number) -- 1 equivalent call inferred from this helper
	return 2 ^ (p / 12)
end

local v4 = Enum.ContextActionPriority.High.Value + 1000
local v5 = Enum.ContextActionPriority.High.Value + 500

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

local function makeCorner(parent, p: number)
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, p)
	uiCorner.Parent = parent
	return uiCorner
end

local function makeHighlightOverlay(parent, p: number)
	parent.AutoButtonColor = false
	local highlightOverlay = Instance.new("Frame")
	highlightOverlay.Name = "HighlightOverlay"
	highlightOverlay.BackgroundTransparency = 1
	highlightOverlay.BorderSizePixel = 0
	highlightOverlay.Size = UDim2.fromScale(1, 1)
	highlightOverlay.ZIndex = parent.ZIndex + 1
	highlightOverlay.Parent = parent

	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, p)
	uiCorner.Parent = highlightOverlay

	local highlightStroke = Instance.new("UIStroke")
	highlightStroke.Name = "HighlightStroke"
	highlightStroke.Thickness = 2
	highlightStroke.Color = RehearsalUI.Selected
	highlightStroke.Transparency = 1
	highlightStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	highlightStroke.Parent = highlightOverlay
end

local function flashButton(instance, value: number?)
	if not instance then
		return
	end

	local v6 = value or 0.08

	local highlightOverlay = instance:FindFirstChild("HighlightOverlay")

	if not highlightOverlay then
		return
	end

	local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

	if highlightStroke and highlightStroke:IsA("UIStroke") then
		highlightStroke.Transparency = 0
		task.delay(v6, function()
			if highlightStroke.Parent then
				highlightStroke.Transparency = 1
			end
		end)
	end
end

local function setPadHeld(instance, flag: boolean)
	if not instance then
		return
	end

	local highlightOverlay = instance:FindFirstChild("HighlightOverlay")

	if not highlightOverlay then
		return
	end

	local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

	if highlightStroke and highlightStroke:IsA("UIStroke") then
		highlightStroke.Transparency = flag and 0 or 1
	end
end

local function clearHeldKeyboardVisual(p)
	if p.ActiveKeyboardPianoPointerNoteId and p.NotePads then
		local notePad = p.NotePads[p.ActiveKeyboardPianoPointerNoteId]

		if not notePad then
			return
		end

		local highlightOverlay = notePad:FindFirstChild("HighlightOverlay")

		if not highlightOverlay then
			return
		end

		local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

		if highlightStroke then
			if not highlightStroke:IsA("UIStroke") then
				return
			end

			highlightStroke.Transparency = 1
		end
	end
end

function WindClient:SaveState()
	if not (self.Config and self.Config.InstrumentId) then
		return
	end

	local stateKey = getStateKey(LocalPlayer, self.Config.InstrumentId) -- inferred equivalent call
	WindClient._savedState[stateKey] = {
		Mode = self.Mode,
		CurrentWrittenMidi = self.CurrentWrittenMidi,
		CurrentPianoConcertMidi = self.CurrentPianoConcertMidi,
		DynamicIndex = self.DynamicIndex
	}
end

function WindClient:RestoreState()
	if not (self.Config and self.Config.InstrumentId) then
		return
	end

	local stateKey = getStateKey(LocalPlayer, self.Config.InstrumentId) -- inferred equivalent call
	local v6 = WindClient._savedState[stateKey]

	if not v6 then
		return
	end

	self.Mode = v6.Mode or self.Mode
	self.CurrentWrittenMidi = v6.CurrentWrittenMidi or self.CurrentWrittenMidi
	self.CurrentPianoConcertMidi = v6.CurrentPianoConcertMidi or self.CurrentPianoConcertMidi
	self.DynamicIndex = v6.DynamicIndex or self.DynamicIndex
end

function WindClient.new(tool, moduleScript)
	local self = setmetatable({}, WindClient)

	self.Tool = tool
	self.Config = require(moduleScript)

	self.Conns = {}
	self.UIConns = {}
	self.SustainInput = nil
	self.Gui = nil
	self.Bar = nil
	self.KeyboardMap = {}
	self.KeyboardIndex = {}
	self.BoundPianoKeys = {}
	self.KeyboardWindowFocused = true
	self.NotePads = {}

	self.Mode = self.Config.Ui and self.Config.Ui.DefaultMode or "Marching"

	self.TransposeSemitones = self.Config.Transposition and self.Config.Transposition.Semitones or 0

	local writtenDefault = self.Config.Range.WrittenDefault or "C4"
	local v6 = parseNote(writtenDefault)

	self.MarchingDefaultWrittenMidi = v6 and v6.Midi or 60
	self.CurrentWrittenMidi = self.MarchingDefaultWrittenMidi

	local v7 = parseNote(self.Config.Range.ConcertDefault or "C4")
	self.PianoDefaultConcertMidi = v7 and v7.Midi or 60
	self.CurrentPianoConcertMidi = self.PianoDefaultConcertMidi

	self.IsHolding = false
	self.IsPianoPointerDown = false

	self.ActiveEmitter = nil
	self.AnchorSounds = {}
	self.ActiveSound = nil
	self.ActiveAnchorKey = nil
	self.ActiveTween = nil
	self.ActiveVolumeTween = nil

	self.PianoKeyButtons = {}
	self.ActivePianoPointerMidi = nil

	self.IsKeyboardPianoPointerDown = false
	self.ActiveKeyboardPianoPointerNoteId = nil
	self.ActiveKeyboardPianoKeyCode = nil
	self.ActiveKeyboardPianoIsBlack = nil
	self.SpecialPianoKeyDown = {}
	self.SpecialPianoKeyPollConn = nil

	self.LockedHumanoid = nil
	self.SavedWalkSpeed = nil
	self.SavedJumpPower = nil
	self.SavedJumpHeight = nil
	self.SavedAutoRotate = nil

	self.DynamicLevels = { "pp", "p", "mf", "f", "ff" }
	self.DynamicMultipliers = {
		pp = 0.25,
		p = 0.55,
		mf = 1,
		f = 1.5,
		ff = 2
	}

	self.DynamicIndex = 3

	self:RestoreState()

	return self
end

function WindClient:RefreshDynamicsUi()
	if not (self.Gui and self.Gui.Parent) then
		return
	end

	for _, label in ipairs(self.Gui:GetDescendants()) do
		if label.Name == "DynamicLabel" and label:IsA("TextLabel") then
			label.Text = self:GetCurrentDynamicName()
		end
	end
end

function WindClient:SetDynamicIndex(value: number)
	self.DynamicIndex = math.clamp(value, 1, #self.DynamicLevels)
	self:RefreshDynamicsUi()
	self:RefreshAllAnchorVolumes()

	if self.IsHolding then
		windState:FireServer(
			"Update",
			self.Config.InstrumentId,
			self:GetActiveConcertNote(),
			self:GetCurrentDynamicName()
		)
	end
end

function WindClient:StepDynamicDown()
	self:SetDynamicIndex(self.DynamicIndex - 1)
end

function WindClient:StepDynamicUp()
	self:SetDynamicIndex(self.DynamicIndex + 1)
end

function WindClient:GetBaseVolume(p: string?)
	local sound = self.Config.Sound or {}
	local volumeBySoundKey = sound.VolumeBySoundKey
	return volumeBySoundKey and volumeBySoundKey[p] or sound.Volume or 0.7
end

function WindClient:GetCurrentDynamicName()
	return self.DynamicLevels[self.DynamicIndex] or "mf"
end

function WindClient:GetConfiguredVolume(p: string?)
	local baseVolume = self:GetBaseVolume(p)
	local currentDynamicName = self:GetCurrentDynamicName()
	return baseVolume * (self.DynamicMultipliers[currentDynamicName] or 1)
end

function WindClient:IsEquipped(): boolean
	return self.Tool.Parent == LocalPlayer.Character
end

function WindClient.GetWrittenNote(p)
	return midiToSharpNote(p.CurrentWrittenMidi) -- inferred equivalent call
end

function WindClient:GetConcertMidi()
	return self.CurrentWrittenMidi - self.TransposeSemitones
end

function WindClient:GetConcertNote()
	return midiToSharpNote(self:GetConcertMidi()) -- inferred equivalent call
end

function WindClient:GetWrittenDisplayNote()
	return midiToDisplayNote(self.CurrentWrittenMidi) -- inferred equivalent call
end

function WindClient:GetConcertDisplayNote()
	return midiToDisplayNote(self:GetConcertMidi()) -- inferred equivalent call
end

function WindClient.GetPianoConcertNote(p)
	return midiToSharpNote(p.CurrentPianoConcertMidi) -- inferred equivalent call
end

function WindClient.GetPianoConcertDisplayNote(p)
	return midiToDisplayNote(p.CurrentPianoConcertMidi) -- inferred equivalent call
end

function WindClient:GetActiveConcertMidi()
	if self.Mode == "Piano" then
		return self.CurrentPianoConcertMidi
	end

	return self:GetConcertMidi()
end

function WindClient:GetActiveConcertNote()
	return midiToSharpNote(self:GetActiveConcertMidi()) -- inferred equivalent call
end

function WindClient:GetConcertMinMidi()
	local v6 = parseNote(self.Config.Range.ConcertMin)
	return v6 and v6.Midi or 48
end

function WindClient:GetConcertMaxMidi()
	local v6 = parseNote(self.Config.Range.ConcertMax)
	return v6 and v6.Midi or 94
end

function WindClient:IsConcertMidiPlayable(p: number): boolean
	return self:GetConcertMinMidi() <= p and p <= self:GetConcertMaxMidi()
end

function WindClient:ClampWrittenMidi(value: number)
	return (math.clamp(
		value,
		self:GetConcertMinMidi() + self.TransposeSemitones,
		self:GetConcertMaxMidi() + self.TransposeSemitones
	))
end

function WindClient:GetInstrumentSoundTable()
	local set = self.Config.Sound.Set or self.Config.InstrumentId
	return Winds[set]
end

function WindClient:FindBestAnchorForConcertNote(p: string)
	local anchors = self.Config.Sound.Anchors

	if typeof(anchors) ~= "table" then
		return nil, nil
	end

	local v6 = parseNote(p)

	if not v6 then
		return nil, nil
	end

	local v7 = nil
	local v8 = nil

	for k, anchor in pairs(anchors) do
		local v9 = parseNote(k)

		if not v9 then
			continue
		end

		local v10 = v6.Midi - v9.Midi

		if not (v7 == nil or math.abs(v10) < math.abs(v7)) then
			continue
		end

		v8 = anchor
		v7 = v10
	end

	return v8, v7
end

function WindClient:EnsureEmitter()
	self.ActiveEmitter = self.ActiveEmitter or getEmitterAttachment(self.Tool)
	return self.ActiveEmitter
end

local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local PlayerPreferences = require(ReplicatedStorage2:WaitForChild("Modules"):WaitForChild("PlayerPreferences"))

function WindClient:CreateAnchorSound(p: string, soundId: string)
	local emitter = self:EnsureEmitter()

	if not emitter then
		return nil
	end

	local sound = Instance.new("Sound")
	sound.SoundGroup = PlayerPreferences.SoundGroup("Instruments")
	sound.Name = "WindAnchor_" .. tostring(p)
	sound.SoundId = soundId
	sound.Volume = self:GetConfiguredVolume(p)
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMaxDistance = 250
	sound.EmitterSize = 25
	sound.Looped = true
	local loopRegions = self.Config.Sound.LoopRegions

	if loopRegions and loopRegions[p] then
		sound.LoopRegion = loopRegions[p]
		sound.PlaybackRegionsEnabled = true
	end

	sound.PlaybackSpeed = 1
	sound.Parent = emitter

	self.AnchorSounds[p] = sound
	return sound
end

function WindClient:BuildAnchorSoundCache()
	local instrumentSoundTable = self:GetInstrumentSoundTable()

	if not instrumentSoundTable then
		return
	end

	local anchors = self.Config.Sound and self.Config.Sound.Anchors

	if typeof(anchors) ~= "table" then
		return
	end

	for _, anchorSound in pairs(self.AnchorSounds) do
		if anchorSound then
			anchorSound:Destroy()
		end
	end

	self.AnchorSounds = {}

	for _, anchor in pairs(anchors) do
		local v6 = instrumentSoundTable[anchor]

		if not v6 or self.AnchorSounds[anchor] then
			continue
		end

		self:CreateAnchorSound(anchor, v6)
	end
end

function WindClient:PreloadAnchorSounds()
	local anchorSounds = {}

	for _, anchorSound in pairs(self.AnchorSounds) do
		table.insert(anchorSounds, anchorSound)
	end

	if #anchorSounds > 0 then
		task.spawn(function()
			pcall(function()
				ContentProvider:PreloadAsync(anchorSounds)
			end)
		end)
	end
end

function WindClient:ApplyActiveSoundVolume(volume: number)
	if not self.ActiveSound then
		return
	end

	if self.ActiveVolumeTween then
		self.ActiveVolumeTween:Cancel()
		self.ActiveVolumeTween = nil
	end

	self.ActiveVolumeTween = TweenService:Create(
		self.ActiveSound,
		TweenInfo.new(0.06, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
		{ Volume = volume }
	)

	self.ActiveVolumeTween:Play()
end

function WindClient:RefreshAllAnchorVolumes()
	for k, anchorSound in pairs(self.AnchorSounds) do
		local configuredVolume = self:GetConfiguredVolume(k)

		if anchorSound == self.ActiveSound and self.IsHolding then
			self:ApplyActiveSoundVolume(configuredVolume)
		else
			anchorSound.Volume = configuredVolume
		end
	end
end

function WindClient:RefreshMarchingUi()
	if not (self.Gui and self.Gui.Parent) then
		return
	end

	local marchingFrame = self.Gui:FindFirstChild("MarchingFrame")

	if not marchingFrame then
		return
	end

	local writtenNoteLabel = marchingFrame:FindFirstChild("WrittenNoteLabel", true)
	local concertNoteLabel = marchingFrame:FindFirstChild("ConcertNoteLabel", true)

	if writtenNoteLabel and writtenNoteLabel:IsA("TextLabel") then
		writtenNoteLabel.Text = self:GetWrittenDisplayNote()
	end

	if concertNoteLabel and concertNoteLabel:IsA("TextLabel") then
		concertNoteLabel.Text = "Concert " .. self:GetConcertDisplayNote()
	end

	self:RefreshDynamicsUi()
end

function WindClient:SetPitchFromWrittenMidi(p: number)
	self.CurrentWrittenMidi = self:ClampWrittenMidi(p)
	self:RefreshMarchingUi()

	if self.IsHolding then
		self:UpdateActiveSoundPitch()
	end
end

function WindClient:StepDown()
	self:SetPitchFromWrittenMidi(self.CurrentWrittenMidi - 1)
end

function WindClient:StepUp()
	self:SetPitchFromWrittenMidi(self.CurrentWrittenMidi + 1)
end

function WindClient:SetPianoConcertMidi(currentPianoConcertMidi: number, flag: boolean?): boolean
	if not self:IsConcertMidiPlayable(currentPianoConcertMidi) then
		return false
	end

	self.CurrentPianoConcertMidi = currentPianoConcertMidi

	if self.IsHolding then
		self:UpdateActiveSoundPitch(nil, flag)
	end

	return true
end

function WindClient:StartPianoPointerNote(activePianoPointerMidi: number)
	if not self:IsConcertMidiPlayable(activePianoPointerMidi) then
		return
	end

	self.IsPianoPointerDown = true
	self.ActivePianoPointerMidi = activePianoPointerMidi
	self:SetPianoConcertMidi(activePianoPointerMidi)

	if not self.IsHolding then
		self:StartHolding()
	end

	local pianoKeyButton = self.PianoKeyButtons[activePianoPointerMidi]

	if pianoKeyButton then
		if not pianoKeyButton then
			return
		end

		local highlightOverlay = pianoKeyButton:FindFirstChild("HighlightOverlay")

		if not highlightOverlay then
			return
		end

		local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

		if highlightStroke then
			if not highlightStroke:IsA("UIStroke") then
				return
			end

			highlightStroke.Transparency = 0
		end
	end
end

function WindClient:MovePianoPointerNote(activePianoPointerMidi: number)
	if not (self.IsPianoPointerDown and self.ActivePianoPointerMidi ~= activePianoPointerMidi and self:IsConcertMidiPlayable(activePianoPointerMidi)) then
		return
	end

	local pianoKeyButton = self.PianoKeyButtons[self.ActivePianoPointerMidi]
	local highlightOverlay = pianoKeyButton and pianoKeyButton and pianoKeyButton:FindFirstChild("HighlightOverlay")

	if highlightOverlay then
		local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

		if highlightStroke and highlightStroke:IsA("UIStroke") then
			highlightStroke.Transparency = 1
		end
	end

	self.ActivePianoPointerMidi = activePianoPointerMidi
	local keyboardPointerInputType = self.KeyboardPointerInputType
	self:SetPianoConcertMidi(
		activePianoPointerMidi,
		keyboardPointerInputType == Enum.UserInputType.MouseButton1 or keyboardPointerInputType == Enum.UserInputType.Touch
	)

	if not self.IsHolding then
		self:StartHolding()
	end

	local pianoKeyButton2 = self.PianoKeyButtons[activePianoPointerMidi]

	if pianoKeyButton2 then
		if not pianoKeyButton2 then
			return
		end

		local highlightOverlay2 = pianoKeyButton2:FindFirstChild("HighlightOverlay")

		if not highlightOverlay2 then
			return
		end

		local highlightStroke = highlightOverlay2:FindFirstChild("HighlightStroke")

		if highlightStroke then
			if not highlightStroke:IsA("UIStroke") then
				return
			end

			highlightStroke.Transparency = 0
		end
	end
end

function WindClient:StopPianoPointerNote()
	local pianoKeyButton = self.PianoKeyButtons[self.ActivePianoPointerMidi]
	local highlightOverlay = pianoKeyButton and pianoKeyButton and pianoKeyButton:FindFirstChild("HighlightOverlay")

	if highlightOverlay then
		local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

		if highlightStroke and highlightStroke:IsA("UIStroke") then
			highlightStroke.Transparency = 1
		end
	end

	if self.ActiveKeyboardPianoPointerNoteId and self.NotePads then
		local notePad = self.NotePads[self.ActiveKeyboardPianoPointerNoteId]
		local highlightOverlay2 = notePad and notePad:FindFirstChild("HighlightOverlay")

		if highlightOverlay2 then
			local highlightStroke = highlightOverlay2:FindFirstChild("HighlightStroke")

			if highlightStroke and highlightStroke:IsA("UIStroke") then
				highlightStroke.Transparency = 1
			end
		end
	end

	self.IsPianoPointerDown = false
	self.IsKeyboardPianoPointerDown = false
	self.ActivePianoPointerMidi = nil
	self.ActiveKeyboardPianoPointerNoteId = nil
	self:StopHolding()
end

function WindClient:StartKeyboardPianoPointerNote(activeKeyboardPianoPointerNoteId: string)
	local v6 = parseNote(activeKeyboardPianoPointerNoteId)

	if not v6 then
		return
	end

	if self.ActiveKeyboardPianoPointerNoteId and self.NotePads then
		local notePad = self.NotePads[self.ActiveKeyboardPianoPointerNoteId]
		local highlightOverlay = notePad and notePad:FindFirstChild("HighlightOverlay")

		if highlightOverlay then
			local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

			if highlightStroke and highlightStroke:IsA("UIStroke") then
				highlightStroke.Transparency = 1
			end
		end
	end

	self.IsKeyboardPianoPointerDown = true
	self.ActiveKeyboardPianoPointerNoteId = activeKeyboardPianoPointerNoteId
	self.KeyboardPointerInputType = self.KeyboardPointerInputType or Enum.UserInputType.Keyboard
	local notePad = self.NotePads[activeKeyboardPianoPointerNoteId]
	local highlightOverlay = notePad and notePad:FindFirstChild("HighlightOverlay")

	if highlightOverlay then
		local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

		if highlightStroke and highlightStroke:IsA("UIStroke") then
			highlightStroke.Transparency = 0
		end
	end

	self:StartPianoPointerNote(v6.Midi)
end

function WindClient:MoveKeyboardPianoPointerNote(activeKeyboardPianoPointerNoteId: string)
	local v6 = parseNote(activeKeyboardPianoPointerNoteId)

	if not (v6 and self.IsKeyboardPianoPointerDown and self.ActiveKeyboardPianoPointerNoteId ~= activeKeyboardPianoPointerNoteId) then
		return
	end

	if self.ActiveKeyboardPianoPointerNoteId and self.NotePads then
		local notePad = self.NotePads[self.ActiveKeyboardPianoPointerNoteId]
		local highlightOverlay = notePad and notePad:FindFirstChild("HighlightOverlay")

		if highlightOverlay then
			local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

			if highlightStroke and highlightStroke:IsA("UIStroke") then
				highlightStroke.Transparency = 1
			end
		end
	end

	self.ActiveKeyboardPianoPointerNoteId = activeKeyboardPianoPointerNoteId
	local notePad = self.NotePads[activeKeyboardPianoPointerNoteId]
	local highlightOverlay = notePad and notePad:FindFirstChild("HighlightOverlay")

	if highlightOverlay then
		local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

		if highlightStroke and highlightStroke:IsA("UIStroke") then
			highlightStroke.Transparency = 0
		end
	end

	self:MovePianoPointerNote(v6.Midi)
end

function WindClient:StopKeyboardPianoPointerNote()
	if self.ActiveKeyboardPianoPointerNoteId and self.NotePads then
		local notePad = self.NotePads[self.ActiveKeyboardPianoPointerNoteId]
		local highlightOverlay = notePad and notePad:FindFirstChild("HighlightOverlay")

		if highlightOverlay then
			local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

			if highlightStroke and highlightStroke:IsA("UIStroke") then
				highlightStroke.Transparency = 1
			end
		end
	end

	self.IsKeyboardPianoPointerDown = false
	self.ActiveKeyboardPianoPointerNoteId = nil
	self.ActiveKeyboardPianoKeyCode = nil
	self.ActiveKeyboardPianoIsBlack = nil
	self.KeyboardPointerInputType = nil
	self:StopPianoPointerNote()
end

function WindClient:GetAnchorSound(p: string)
	local anchorSound = self.AnchorSounds[p]

	if anchorSound and anchorSound.Parent then
		return anchorSound
	end

	local instrumentSoundTable = self:GetInstrumentSoundTable()

	if not instrumentSoundTable then
		return nil
	end

	local v6 = instrumentSoundTable[p]

	if v6 then
		return self:CreateAnchorSound(p, v6)
	end

	return nil
end

function WindClient:ApplyPlaybackSpeed(instance, playbackSpeed: number)
	if self.ActiveTween then
		self.ActiveTween:Cancel()
		self.ActiveTween = nil
	end

	if not instance.IsPlaying then
		instance.PlaybackSpeed = playbackSpeed
		return
	end

	self.ActiveTween = TweenService:Create(
		instance,
		TweenInfo.new(0.01, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
		{ PlaybackSpeed = playbackSpeed }
	)

	self.ActiveTween:Play()
end

function WindClient:UpdateActiveSoundPitch(value: string?, flag: boolean?)
	local activeConcertNote = self:GetActiveConcertNote()
	local bestAnchorForConcertNote, v6 = self:FindBestAnchorForConcertNote(activeConcertNote)

	if not bestAnchorForConcertNote or v6 == nil then
		return
	end

	local anchorSound = self:GetAnchorSound(bestAnchorForConcertNote)

	if not anchorSound then
		return
	end

	local playbackSpeed = semitoneToPlaybackSpeed(v6) -- inferred equivalent call
	local v7 = flag == true and anchorSound.PlaybackRegionsEnabled

	if self.ActiveSound == anchorSound and anchorSound.IsPlaying then
		if v7 then
			if self.ActiveTween then
				self.ActiveTween:Cancel()
			end

			anchorSound.PlaybackSpeed = playbackSpeed
		else
			self:ApplyPlaybackSpeed(anchorSound, playbackSpeed)
		end
	else
		local isPlaying = v7 and self.ActiveSound and self.ActiveSound.IsPlaying

		if self.ActiveSound and self.ActiveSound ~= anchorSound then
			self.ActiveSound:Stop()
		end

		if self.ActiveTween then
			self.ActiveTween:Cancel()
		end

		if self.ActiveVolumeTween then
			self.ActiveVolumeTween:Cancel()
		end

		self.ActiveSound = anchorSound
		anchorSound.PlaybackSpeed = playbackSpeed
		anchorSound.Volume = self:GetConfiguredVolume(bestAnchorForConcertNote)
		local timePosition

		if isPlaying then
			timePosition = anchorSound.LoopRegion.Min
		else
			timePosition = InstrumentSampleStarts[anchorSound.SoundId] or 0
		end

		anchorSound.TimePosition = timePosition

		if self.IsHolding then
			anchorSound:Play()
		end
	end

	self.ActiveAnchorKey = bestAnchorForConcertNote

	if self.IsHolding then
		windState:FireServer(
			value or "Update",
			self.Config.InstrumentId,
			activeConcertNote,
			self:GetCurrentDynamicName(),
			v7
		)
	end
end

function WindClient:StartHolding()
	if not WindPose.CanPlay(self.Tool, true) or self.IsHolding or not self:IsEquipped() then
		return
	end

	self.IsHolding = true
	self:UpdateActiveSoundPitch("Start")
end

function WindClient:StopHolding()
	local isHolding = self.IsHolding
	self.IsHolding = false

	if self.ActiveTween then
		self.ActiveTween:Cancel()
		self.ActiveTween = nil
	end

	if self.ActiveVolumeTween then
		self.ActiveVolumeTween:Cancel()
		self.ActiveVolumeTween = nil
	end

	if self.ActiveSound then
		self.ActiveSound:Stop()
	end

	if isHolding then
		windState:FireServer("Stop", self.Config.InstrumentId)
	end
end

function WindClient:LockMovementForPianoMode()
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if not humanoid then
		return
	end

	if self.LockedHumanoid ~= humanoid then
		self.LockedHumanoid = humanoid
		self.SavedWalkSpeed = humanoid.WalkSpeed
		self.SavedJumpPower = humanoid.JumpPower
		self.SavedJumpHeight = humanoid.JumpHeight
		self.SavedAutoRotate = humanoid.AutoRotate
	end

	LocalPlayer:SetAttribute("InstrumentMovementLocked", true)
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0
	humanoid.JumpHeight = 0
	humanoid.AutoRotate = false
end

function WindClient:RestoreMovementAfterPianoMode()
	LocalPlayer:SetAttribute("InstrumentMovementLocked", false)
	local lockedHumanoid = self.LockedHumanoid

	if lockedHumanoid and lockedHumanoid.Parent then
		lockedHumanoid.WalkSpeed = LocalPlayer:GetAttribute("DesiredWalkSpeed") or self.SavedWalkSpeed or 16
		lockedHumanoid.JumpPower = self.SavedJumpPower or 50
		lockedHumanoid.JumpHeight = self.SavedJumpHeight or 7.2
		lockedHumanoid.AutoRotate = self.SavedAutoRotate == nil or self.SavedAutoRotate
	end

	self.LockedHumanoid = nil
	self.SavedWalkSpeed = nil
	self.SavedJumpPower = nil
	self.SavedJumpHeight = nil
	self.SavedAutoRotate = nil
end

function WindClient:SwitchToMarchingMode()
	self:StopKeyboardPianoPointerNote()
	self:UnbindPianoKeyboardActions()
	self:UnbindPianoMovementSink()
	self:RestoreMovementAfterPianoMode()
	self.Mode = "Marching"
	self.CurrentWrittenMidi = self.MarchingDefaultWrittenMidi
	self.ActivePianoPointerMidi = nil
	self.IsPianoPointerDown = false
	self.ActiveKeyboardPianoKeyCode = nil
	self.ActiveKeyboardPianoIsBlack = nil
	self:MakeMarchingUi()
end

function WindClient:SwitchToPianoMode()
	self:StopHolding()
	self.Mode = "Piano"
	self.CurrentPianoConcertMidi = self.PianoDefaultConcertMidi
	self.ActivePianoPointerMidi = nil
	self.IsPianoPointerDown = false
	self.ActiveKeyboardPianoKeyCode = nil
	self.ActiveKeyboardPianoIsBlack = nil
	self:LockMovementForPianoMode()
	self:BindPianoMovementSink()
	self:MakePianoUi()
end

function WindClient:ToggleMode()
	if self.Mode == "Marching" then
		self:SwitchToPianoMode()
	else
		self:SwitchToMarchingMode()
	end
end

function WindClient:ClearUiConnections()
	for _, uiConn in ipairs(self.UIConns) do
		uiConn:Disconnect()
	end

	table.clear(self.UIConns)
end

function WindClient:MakeBaseGui(name: string)
	self:ClearUiConnections()

	if self.Gui then
		self.Gui:Destroy()
	end

	if LocalPlayer:GetAttribute("UIHidden") == true then
		return nil
	end

	local playerGui = LocalPlayer:WaitForChild("PlayerGui")

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = name
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.Parent = playerGui

	self.Gui = screenGui
	return screenGui
end

function WindClient:MakeModeButton(p, p2: string)
	local modeButton = RehearsalUI.NewButton(p, "ModeButton", p2)
	modeButton.AutoButtonColor = false
	RehearsalUI.TopRightControl(modeButton, p2, "Backspace", "L1")
	modeButton.Activated:Connect(function()
		self:ToggleMode()
	end)
	return modeButton
end

function WindClient:MakeMarchingUi()
	local baseGui = self:MakeBaseGui("WindGui")

	if not baseGui then
		return
	end

	local marchingFrame = Instance.new("Frame")
	marchingFrame.Name = "MarchingFrame"
	marchingFrame.AnchorPoint = Vector2.new(0.5, 1)
	marchingFrame.Position = UDim2.new(0.5, 0, 1, -90)
	marchingFrame.Size = UDim2.new(1, -24, 0, 126)
	RehearsalUI.LimitWidth(marchingFrame, 360, 126)
	RehearsalUI.Panel(marchingFrame)
	marchingFrame.Parent = baseGui
	self:MakeModeButton(baseGui, "Keyboard Mode")
	local function button(p, p2, p3, p4, position, size)
		local button2 = RehearsalUI.NewButton(marchingFrame, p, p2)
		button2.Position = position
		button2.Size = size
		RehearsalUI.BindInput(button2, function(p5)
			button2.Text = RehearsalUI.Shortcut(p2, p3, p4, p5)
		end)
		button2:SetAttribute("ButtonOutlinePulseOnly", true)
		return button2
	end

	local v6 = button("DownButton", "- Pitch", "Q", "↓", UDim2.fromOffset(12, 14), UDim2.fromOffset(90, 44))
	local v7 = button("UpButton", "+ Pitch", "E", "↑", UDim2.new(1, -102, 0, 14), UDim2.fromOffset(90, 44))

	for _, v8 in ipairs({
		{ "WrittenNoteLabel", 32, 6, 36 },
		{ "ConcertNoteLabel", 13, 42, 20 }
	}) do
		local label = RehearsalUI.Label(marchingFrame, v8[1], "", v8[2], v8[1] == "WrittenNoteLabel")
		label.Position = UDim2.new(0.5, -74, 0, v8[3])
		label.Size = UDim2.fromOffset(148, v8[4])
		label.TextXAlignment = Enum.TextXAlignment.Center
	end

	local v8 = button("DynamicDownButton", "Softer", "R", "←", UDim2.fromOffset(12, 74), UDim2.fromOffset(100, 40))
	local v9 = button("DynamicUpButton", "Louder", "T", "→", UDim2.new(1, -112, 0, 74), UDim2.fromOffset(100, 40))
	local label = RehearsalUI.Label(marchingFrame, "DynamicLabel", "mf", 20, true)
	label.Position = UDim2.new(0.5, -35, 0, 74)
	label.Size = UDim2.fromOffset(70, 40)
	label.TextXAlignment = Enum.TextXAlignment.Center
	v6.Activated:Connect(function()
		self:StepDown()
	end)
	v7.Activated:Connect(function()
		self:StepUp()
	end)
	v8.Activated:Connect(function()
		self:StepDynamicDown()
	end)
	v9.Activated:Connect(function()
		self:StepDynamicUp()
	end)
	self:RefreshMarchingUi()
	self:RefreshDynamicsUi()
end

function WindClient:GetVisibleKeyboardLayout()
	return PianoKeyboardLayout.Build(self:GetConcertMinMidi(), self:GetConcertMaxMidi())
end

function WindClient:MakePianoDynamicControls(instance)
	local instrumentHeader = instance:FindFirstChild("InstrumentHeader")

	if not instrumentHeader then
		return
	end

	instrumentHeader.Visible = true
	instrumentHeader.BackgroundTransparency = 1
	instrumentHeader.Title.Visible = false
	instrumentHeader.Help.Visible = false
	local pianoDynamicControls = Instance.new("Frame")
	pianoDynamicControls.Name = "PianoDynamicControls"
	pianoDynamicControls.BackgroundTransparency = 1
	pianoDynamicControls.AnchorPoint = Vector2.new(0.5, 0)
	pianoDynamicControls.Position = UDim2.new(0.5, 0, 0, 4)
	pianoDynamicControls.Size = UDim2.fromOffset(132, 40)
	pianoDynamicControls.Parent = instrumentHeader
	local button = RehearsalUI.NewButton(pianoDynamicControls, "DynamicDownButton", "−")
	button.Size = UDim2.fromOffset(40, 40)
	local button2 = RehearsalUI.NewButton(pianoDynamicControls, "DynamicUpButton", "+")
	button2.Position = UDim2.fromOffset(92, 0)
	button2.Size = UDim2.fromOffset(40, 40)
	local label = RehearsalUI.Label(pianoDynamicControls, "DynamicLabel", self:GetCurrentDynamicName(), 18, true)
	label.Position = UDim2.fromOffset(40, 0)
	label.Size = UDim2.fromOffset(52, 40)
	label.TextXAlignment = Enum.TextXAlignment.Center
	makeHighlightOverlay(button, 4)
	makeHighlightOverlay(button2, 4)
	button.Activated:Connect(function()
		self:StepDynamicDown()
		flashButton(button)
	end)
	button2.Activated:Connect(function()
		self:StepDynamicUp()
		flashButton(button2)
	end)
	return pianoDynamicControls
end

function WindClient:MakePianoUi()
	self:ClearUiConnections()

	if self.Gui then
		self.Gui:Destroy()
	end

	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local root, bar = InstrumentUI.CreateRoot(playerGui)
	self.Gui = root
	self.Bar = bar

	self.PianoKeyButtons = {}
	self.NotePads = {}
	self.KeyboardMap = self:GetVisibleKeyboardLayout()

	self:MakeModeButton(self.Gui, "Marching Mode")
	KeyboardPiano.Build(self, InstrumentUI)
	self:MakePianoDynamicControls(self.Gui)

	for _, keyboard in ipairs(self.KeyboardMap) do
		local v6 = parseNote(keyboard.NoteId)

		if v6 and self.NotePads[keyboard.NoteId] then
			self.PianoKeyButtons[v6.Midi] = self.NotePads[keyboard.NoteId]
		end
	end

	self:BindPianoKeyboardActions()
end

function WindClient:FindMatchingKeyboardNoteForKeyCode(p)
	local modifiers, v6 = PianoKeyboardLayout.ReadModifiers(UserInputService)
	return PianoKeyboardLayout.Resolve(self.KeyboardIndex, p, modifiers, v6)
end

function WindClient:FindMatchingKeyboardNote(p)
	return self:FindMatchingKeyboardNoteForKeyCode(p.KeyCode)
end

function WindClient:IsPianoKeyboardInputActive()
	local v6

	if self.KeyboardWindowFocused == false then
		return false
	end

	v6 = self:IsEquipped()

	if v6 then
		if self.Mode == "Piano" then
			return UserInputService:GetFocusedTextBox() == nil
		end

		return false
	end

	return v6
end

function WindClient:PlayKeyboardPianoKey(activeKeyboardPianoKeyCode): boolean
	if not self:IsPianoKeyboardInputActive() then
		return false
	end

	if activeKeyboardPianoKeyCode == Enum.KeyCode.I or activeKeyboardPianoKeyCode == Enum.KeyCode.O then
		if self.SpecialPianoKeyDown[activeKeyboardPianoKeyCode] then
			return false
		end

		self.SpecialPianoKeyDown[activeKeyboardPianoKeyCode] = true
	end

	local matchingKeyboardNoteForKeyCode = self:FindMatchingKeyboardNoteForKeyCode(activeKeyboardPianoKeyCode)

	if not matchingKeyboardNoteForKeyCode then
		return false
	end

	self.ActiveKeyboardPianoKeyCode = activeKeyboardPianoKeyCode
	self.ActiveKeyboardPianoIsBlack = matchingKeyboardNoteForKeyCode.IsBlack == true
	self.KeyboardPointerInputType = Enum.UserInputType.Keyboard

	if self.IsKeyboardPianoPointerDown then
		self:MoveKeyboardPianoPointerNote(matchingKeyboardNoteForKeyCode.NoteId)
	else
		self:StartKeyboardPianoPointerNote(matchingKeyboardNoteForKeyCode.NoteId)
	end

	return true
end

function WindClient:DoesInputMatchActivePianoKey(p): boolean
	return p.KeyCode == self.ActiveKeyboardPianoKeyCode
end

function WindClient:UnbindPianoKeyboardActions()
	for k in pairs(self.BoundPianoKeys) do
		ContextActionService:UnbindAction("WindPianoKey_" .. tostring(k))
	end

	self.BoundPianoKeys = {}
	self.KeyboardIndex = {}

	if self.SpecialPianoKeyPollConn then
		self.SpecialPianoKeyPollConn:Disconnect()
		self.SpecialPianoKeyPollConn = nil
	end

	self.SpecialPianoKeyDown = {}
end

function WindClient:BindPianoMovementSink()
	ContextActionService:UnbindAction("WindPianoMovementSink")
	ContextActionService:BindActionAtPriority("WindPianoMovementSink", function()
		if UserInputService:GetFocusedTextBox() then
			return Enum.ContextActionResult.Pass
		end

		if self:IsEquipped() and self.Mode == "Piano" then
			return Enum.ContextActionResult.Sink
		end

		return Enum.ContextActionResult.Pass
	end, false, v5, Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.Up, Enum.KeyCode.Down, Enum.KeyCode.Left, Enum.KeyCode.Right, Enum.KeyCode.Space, Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift, Enum.KeyCode.LeftControl, Enum.KeyCode.RightControl)
end

function WindClient:UnbindPianoMovementSink()
	ContextActionService:UnbindAction("WindPianoMovementSink")
end

function WindClient:PollSpecialPianoKeys()
	local isPianoKeyboardInputActive = self:IsPianoKeyboardInputActive()

	for _, v6 in ipairs({ Enum.KeyCode.I, Enum.KeyCode.O }) do
		local isKeyDown = UserInputService:IsKeyDown(v6)

		if isPianoKeyboardInputActive and isKeyDown and not self.SpecialPianoKeyDown[v6] then
			self:PlayKeyboardPianoKey(v6)
		elseif not isKeyDown and self.SpecialPianoKeyDown[v6] and self.ActiveKeyboardPianoKeyCode == v6 then
			self:StopKeyboardPianoPointerNote()
		end

		self.SpecialPianoKeyDown[v6] = isKeyDown
	end
end

function WindClient:BindPianoKeyboardActions()
	self:UnbindPianoKeyboardActions()

	self.SpecialPianoKeyPollConn = RunService.RenderStepped:Connect(function()
		self:PollSpecialPianoKeys()
	end)

	self.KeyboardIndex = PianoKeyboardLayout.Index(self.KeyboardMap)

	for k in pairs(self.KeyboardIndex) do
		self.BoundPianoKeys[k] = true
		ContextActionService:BindActionAtPriority("WindPianoKey_" .. tostring(k), function(_, p, _)
			if p == Enum.UserInputState.End or p == Enum.UserInputState.Cancel then
				self.SpecialPianoKeyDown[k] = nil

				if self.ActiveKeyboardPianoKeyCode == k then
					self:StopKeyboardPianoPointerNote()
				end
			end

			if self:IsPianoKeyboardInputActive() then
				if p == Enum.UserInputState.Begin then
					self:PlayKeyboardPianoKey(k)
				end

				return Enum.ContextActionResult.Sink
			end

			if p == Enum.UserInputState.Begin and (k == Enum.KeyCode.I or k == Enum.KeyCode.O) then
				self.SpecialPianoKeyDown[k] = true
			end

			return Enum.ContextActionResult.Pass
		end, false, v4, k)
	end
end

function WindClient:BindModeToggleAction()
	ContextActionService:UnbindAction("WindToggleMode")
	ContextActionService:BindActionAtPriority("WindToggleMode", function(_, p)
		if p ~= Enum.UserInputState.Begin then
			return Enum.ContextActionResult.Sink
		end

		if UserInputService:GetFocusedTextBox() or not self:IsEquipped() then
			return Enum.ContextActionResult.Pass
		end

		self:ToggleMode()
		return Enum.ContextActionResult.Sink
	end, false, v4, Enum.KeyCode.Backspace, Enum.KeyCode.ButtonL1)
end

function WindClient:UnbindModeToggleAction()
	ContextActionService:UnbindAction("WindToggleMode")
end

function WindClient:BindInput()
	ContextActionService:BindActionAtPriority("WindGamepadSound", function(_, p, p2)
		if
			p2.KeyCode == Enum.KeyCode.ButtonR1
			and (p == Enum.UserInputState.End or p == Enum.UserInputState.Cancel)
		then
			self:StopHolding()
			return Enum.ContextActionResult.Sink
		end

		if not self:IsEquipped() or UserInputService:GetFocusedTextBox() then
			return Enum.ContextActionResult.Pass
		end

		if p ~= Enum.UserInputState.Begin then
			return Enum.ContextActionResult.Sink
		end

		local keyCode = p2.KeyCode

		if keyCode ~= Enum.KeyCode.ButtonR1 then
			local GuiService = game:GetService("GuiService")

			if GuiService.SelectedObject then
				return Enum.ContextActionResult.Pass
			end
		end

		if keyCode == Enum.KeyCode.ButtonR1 then
			self:StartHolding()
		elseif keyCode == Enum.KeyCode.DPadLeft then
			self:StepDynamicDown()
		elseif keyCode == Enum.KeyCode.DPadRight then
			self:StepDynamicUp()
		else
			local v6 = keyCode == Enum.KeyCode.DPadUp and 1 or -1

			if self.Mode == "Piano" then
				self:SetPianoConcertMidi((math.clamp(
					self.CurrentPianoConcertMidi + v6,
					self:GetConcertMinMidi(),
					self:GetConcertMaxMidi()
				)))
			else
				self:SetPitchFromWrittenMidi(self.CurrentWrittenMidi + v6)
			end
		end

		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.ButtonR1, Enum.KeyCode.DPadUp, Enum.KeyCode.DPadDown, Enum.KeyCode.DPadLeft, Enum.KeyCode.DPadRight)

	local function releaseInput()
		self.SustainInput = nil
		self:StopKeyboardPianoPointerNote()

		for _, v6 in ipairs({ Enum.KeyCode.I, Enum.KeyCode.O }) do
			self.SpecialPianoKeyDown[v6] = UserInputService:IsKeyDown(v6)
		end
	end
	table.insert(self.Conns, UserInputService.WindowFocusReleased:Connect(function()
		self.KeyboardWindowFocused = false
		releaseInput()
	end))
	table.insert(self.Conns, UserInputService.WindowFocused:Connect(function()
		self.KeyboardWindowFocused = true
		releaseInput()
	end))
	table.insert(self.Conns, UserInputService.TextBoxFocused:Connect(releaseInput))
	table.insert(self.Conns, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not self:IsEquipped() then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			if self.Mode == "Marching" and not gameProcessed then
				self.SustainInput = input
				self:StartHolding()
			end
		elseif input.UserInputType == Enum.UserInputType.Touch then
			if self.Mode == "Marching" and not gameProcessed then
				self.SustainInput = input
				self:StartHolding()
			end
		else
			if input.UserInputType ~= Enum.UserInputType.Keyboard then
				return
			end

			if UserInputService:GetFocusedTextBox() then
				if input.KeyCode == Enum.KeyCode.I or input.KeyCode == Enum.KeyCode.O then
					self.SpecialPianoKeyDown[input.KeyCode] = true
				end
			elseif self.Mode == "Piano" then
				if input.KeyCode == Enum.KeyCode.I or input.KeyCode == Enum.KeyCode.O then
					self:PlayKeyboardPianoKey(input.KeyCode)
				end
			else
				if gameProcessed then
					return
				end

				if self.Mode == "Marching" then
					if input.KeyCode == Enum.KeyCode.Q then
						self:StepDown()
					elseif input.KeyCode == Enum.KeyCode.E then
						self:StepUp()
					elseif input.KeyCode == Enum.KeyCode.R then
						self:StepDynamicDown()
					elseif input.KeyCode == Enum.KeyCode.T then
						self:StepDynamicUp()
					end
				end
			end
		end
	end))

	table.insert(self.Conns, UserInputService.InputEnded:Connect(function(input, _)
		if input.UserInputType == Enum.UserInputType.Keyboard then
			self.SpecialPianoKeyDown[input.KeyCode] = nil
		end

		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			if self.Mode == "Marching" then
				local v6

				if input == self.SustainInput then
					v6 = true
				else
					v6 = self.SustainInput

					if v6 then
						if input.UserInputType == Enum.UserInputType.MouseButton1 then
							v6 = self.SustainInput.UserInputType == Enum.UserInputType.MouseButton1
						else
							v6 = false
						end
					end
				end

				if v6 then
					self.SustainInput = nil
					self:StopHolding()
				end
			end
		elseif
			input.UserInputType == Enum.UserInputType.Keyboard
			and self.Mode == "Piano"
			and self:DoesInputMatchActivePianoKey(input)
		then
			self:StopKeyboardPianoPointerNote()
		end
	end))
end

function WindClient:Start()
	if not WindPose.CanPlay(self.Tool, true) then
		return
	end

	self:EnsureEmitter()
	self:BuildAnchorSoundCache()
	self:PreloadAnchorSounds()
	self:RefreshAllAnchorVolumes()
	self:UpdateActiveSoundPitch()

	self:BindModeToggleAction()

	if self.Mode == "Piano" then
		self:LockMovementForPianoMode()
		self:BindPianoMovementSink()
		self:MakePianoUi()
	else
		self:RestoreMovementAfterPianoMode()
		self:MakeMarchingUi()
	end

	self:BindInput()
end

function WindClient:Stop()
	self:ClearUiConnections()
	ContextActionService:UnbindAction("WindGamepadSound")
	self.SustainInput = nil
	self:SaveState()
	self:StopHolding()
	self:UnbindPianoKeyboardActions()
	self:UnbindPianoMovementSink()
	self:UnbindModeToggleAction()
	self:RestoreMovementAfterPianoMode()

	if self.ActiveKeyboardPianoPointerNoteId and self.NotePads then
		local notePad = self.NotePads[self.ActiveKeyboardPianoPointerNoteId]
		local highlightOverlay = notePad and notePad:FindFirstChild("HighlightOverlay")

		if highlightOverlay then
			local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

			if highlightStroke and highlightStroke:IsA("UIStroke") then
				highlightStroke.Transparency = 1
			end
		end
	end

	local pianoKeyButton = self.PianoKeyButtons[self.ActivePianoPointerMidi]
	local highlightOverlay = pianoKeyButton and pianoKeyButton and pianoKeyButton:FindFirstChild("HighlightOverlay")

	if highlightOverlay then
		local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

		if highlightStroke and highlightStroke:IsA("UIStroke") then
			highlightStroke.Transparency = 1
		end
	end

	for _, conn in ipairs(self.Conns) do
		conn:Disconnect()
	end

	self.Conns = {}

	self.PianoKeyButtons = {}
	self.NotePads = {}
	self.KeyboardMap = {}
	self.Bar = nil
	self.ActivePianoPointerMidi = nil
	self.IsPianoPointerDown = false
	self.IsKeyboardPianoPointerDown = false
	self.ActiveKeyboardPianoPointerNoteId = nil
	self.ActiveKeyboardPianoKeyCode = nil
	self.ActiveKeyboardPianoIsBlack = nil

	if self.ActiveTween then
		self.ActiveTween:Cancel()
		self.ActiveTween = nil
	end

	if self.ActiveVolumeTween then
		self.ActiveVolumeTween:Cancel()
		self.ActiveVolumeTween = nil
	end

	for _, anchorSound in pairs(self.AnchorSounds) do
		anchorSound:Destroy()
	end

	self.AnchorSounds = {}

	self.ActiveSound = nil
	self.ActiveAnchorKey = nil
	self.ActiveEmitter = nil

	if self.Gui then
		self.Gui:Destroy()
		self.Gui = nil
	end
end

return WindClient