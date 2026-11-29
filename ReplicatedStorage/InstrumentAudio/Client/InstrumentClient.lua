local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")

local InstrumentNoteRelay = require(script.Parent:WaitForChild("InstrumentNoteRelay"))
local InstrumentUI = require(script.Parent.InstrumentUI)
local PianoKeyboardLayout = require(script.Parent:WaitForChild("PianoKeyboardLayout"))
local SoundPool = require(script.Parent.SoundPool)

local InstrumentAudio = ReplicatedStorage:WaitForChild("InstrumentAudio")
local playInstrument = InstrumentAudio:WaitForChild("Remotes"):WaitForChild("PlayInstrument")
local v = {
	SnareDrum = "Snare",
	TenorDrums = "Tenor",
	BassDrum1 = "Bass",
	BassDrum2 = "Bass",
	BassDrum3 = "Bass",
	BassDrum4 = "Bass",
	BassDrum5 = "Bass",
	MarchingCymbals = "Cymbal"
}

local function safeRequire(moduleScript)
	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, moduleScript)

	if success then
		return result
	end

	warn("[InstrumentClient] Failed to require:", moduleScript:GetFullName(), result)
	return nil
end

local Drums = InstrumentAudio.SoundLibrary:FindFirstChild("Drums")
local result

if Drums and Drums:IsA("ModuleScript") then
	local success
	success, result = pcall(require, Drums)

	if not success then
		warn("[InstrumentClient] Failed to require:", Drums:GetFullName(), result)
		result = nil
	end
end

local v2 = result or {}
local FrontEnsemble = InstrumentAudio.SoundLibrary:FindFirstChild("FrontEnsemble")
local result2

if FrontEnsemble and FrontEnsemble:IsA("ModuleScript") then
	local success
	success, result2 = pcall(require, FrontEnsemble)

	if not success then
		warn("[InstrumentClient] Failed to require:", FrontEnsemble:GetFullName(), result2)
		result2 = nil
	end
end

local v3 = result2 or {}
local Winds = InstrumentAudio.SoundLibrary:FindFirstChild("Winds")
local result3

if Winds and Winds:IsA("ModuleScript") then
	local success
	success, result3 = pcall(require, Winds)

	if not success then
		warn("[InstrumentClient] Failed to require:", Winds:GetFullName(), result3)
		result3 = nil
	end
end

local v4 = result3 or {}
local Strings = InstrumentAudio.SoundLibrary:FindFirstChild("Strings")
local result4

if Strings and Strings:IsA("ModuleScript") then
	local success
	success, result4 = pcall(require, Strings)

	if not success then
		warn("[InstrumentClient] Failed to require:", Strings:GetFullName(), result4)
		result4 = nil
	end
end

local v5 = result4 or {}

local InstrumentClient = {}
InstrumentClient.__index = InstrumentClient

local v6 = Enum.ContextActionPriority.High.Value + 1000

local LocalPlayer = Players.LocalPlayer

local v7 = {}
local function findPlacedInstrumentModel(player, childName: string)
	local v8 = v7[player]

	if
		v8
		and v8.Parent == workspace
		and v8:GetAttribute("InstrumentId") == childName
		and v8:GetAttribute("OwnerUserId") == player.UserId
	then
		return v8
	end

	v7[player] = nil

	for _, model in ipairs(workspace:GetChildren()) do
		if
			model:IsA("Model")
			and model:GetAttribute("InstrumentId") == childName
			and model:GetAttribute("OwnerUserId") == player.UserId
		then
			v7[player] = model
			return model
		end
	end

	return nil
end

function InstrumentClient:UnbindNoteActions()
	ContextActionService:UnbindAction("InstrumentPianoModifiers")
	local keyCodeSet = {}

	for _, keyboard in ipairs(self.KeyboardMap) do
		if not keyboard.KeyCode or keyCodeSet[keyboard.KeyCode] then
			continue
		end

		keyCodeSet[keyboard.KeyCode] = true
		ContextActionService:UnbindAction("InstrumentKey_" .. tostring(keyboard.KeyCode))
	end
end

function InstrumentClient:TriggerKeyboardNote(p, p2: string)
	if p == Enum.KeyCode.I or p == Enum.KeyCode.O then
		if self.SpecialKeyDown[p] then
			return
		end

		self.SpecialKeyDown[p] = true
	end

	self:TriggerNote(p2)
end

function InstrumentClient:BindNoteActions()
	self:UnbindNoteActions()

	if not self:IsPitchedInstrument() then
		return
	end

	self.KeyboardIndex = PianoKeyboardLayout.Index(self.KeyboardMap)

	ContextActionService:BindActionAtPriority("InstrumentPianoModifiers", function()
		return self:IsInputActive() and Enum.ContextActionResult.Sink or Enum.ContextActionResult.Pass
	end, false, v6, Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift, Enum.KeyCode.LeftControl, Enum.KeyCode.RightControl)

	for k in pairs(self.KeyboardIndex) do
		ContextActionService:BindActionAtPriority("InstrumentKey_" .. tostring(k), function(_, p)
			if p == Enum.UserInputState.Begin then
				if self:IsInputActive() then
					local matchingKeyboardNote = self:FindMatchingKeyboardNote({ KeyCode = k })

					if matchingKeyboardNote then
						self:TriggerKeyboardNote(k, matchingKeyboardNote.NoteId)
					elseif k == Enum.KeyCode.I or k == Enum.KeyCode.O then
						self.SpecialKeyDown[k] = true
					end

					return Enum.ContextActionResult.Sink
				end

				if k == Enum.KeyCode.I or k == Enum.KeyCode.O then
					self.SpecialKeyDown[k] = true
				end

				return Enum.ContextActionResult.Pass
			end

			if p == Enum.UserInputState.End or p == Enum.UserInputState.Cancel then
				self.SpecialKeyDown[k] = nil
			end

			return self:IsInputActive() and Enum.ContextActionResult.Sink or Enum.ContextActionResult.Pass
		end, false, v6, k)
	end
end

local function getEmitterAttachment(instance)
	local part = nil

	if instance:IsA("Tool") then
		part = instance:FindFirstChild("Handle")
	elseif instance:IsA("Model") then
		part = instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart", true)
	elseif instance:IsA("BasePart") then
		part = instance
	end

	if not (part and part:IsA("BasePart")) then
		return nil
	end

	local audioEmitter = part:FindFirstChild("AudioEmitter")

	if not audioEmitter then
		audioEmitter = Instance.new("Attachment")
		audioEmitter.Name = "AudioEmitter"
		audioEmitter.Parent = part
	end

	return audioEmitter
end

local function flashPad(instance, value: number?)
	if not instance then
		return
	end

	local v8 = value or 0.08

	local highlightOverlay = instance:FindFirstChild("HighlightOverlay")

	if not highlightOverlay then
		return
	end

	local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

	if highlightStroke and highlightStroke:IsA("UIStroke") then
		highlightStroke.Transparency = 0
		task.delay(v8, function()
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

local function clearHeldNoteVisual(p)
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

local function findEquippedTool(character, childName: string)
	for _, tool in ipairs(character:GetChildren()) do
		if tool:IsA("Tool") and tool:GetAttribute("InstrumentId") == childName then
			return tool
		end
	end

	return nil
end

local function normalizeActions(actions)
	if typeof(actions) ~= "table" then
		return {}
	end

	if actions[1] ~= nil then
		return actions
	end

	local result5 = {}

	for k, item in pairs(actions) do
		if typeof(item) ~= "table" then
			continue
		end

		if item.ActionId == nil then
			item.ActionId = k
		end

		table.insert(result5, item)
	end

	table.sort(result5, function(a, b): boolean
		local keyLabel = tostring(a.KeyLabel or "")
		local keyLabel2 = tostring(b.KeyLabel or "")

		if keyLabel == keyLabel2 then
			return tostring(a.ActionId) < tostring(b.ActionId)
		end

		return keyLabel < keyLabel2
	end)

	return result5
end

local function normalizeKeyboardMap(keyboardMap)
	if typeof(keyboardMap) ~= "table" then
		return {}
	end

	if keyboardMap[1] ~= nil then
		return keyboardMap
	end

	local result5 = {}

	for k, item in pairs(keyboardMap) do
		if typeof(item) ~= "table" then
			continue
		end

		if item.NoteId == nil then
			item.NoteId = k
		end

		table.insert(result5, item)
	end

	return result5
end

local v8 = {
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

local function parseNote(value: string)
	local name, v9 = string.match(value, "^([A-G][#b]?)(%-?%d+)$")

	if not (name and v9) then
		return nil
	end

	local semitone = v8[name]

	if semitone == nil then
		return nil
	end

	return {
		Name = name,
		Octave = tonumber(v9),
		Semitone = semitone,
		Midi = (tonumber(v9) + 1) * 12 + semitone
	}
end

local function semitoneToPlaybackSpeed(p: number) -- 3 equivalent calls inferred from this helper
	return 2 ^ (p / 12)
end

function InstrumentClient.new(tool, moduleScript)
	local object = setmetatable({}, InstrumentClient)

	object.Tool = tool
	object.Config = require(moduleScript)

	object.Gui = nil
	object.Bar = nil
	object.Conns = {}

	object.Pool = SoundPool.new()
	object.Emitter = nil
	object.PlacedModel = nil

	object.ActionPads = {}
	object.NotePads = {}
	object.BankButton = nil

	object.IsKeyboardPianoPointerDown = false
	object.ActiveKeyboardPianoPointerNoteId = nil
	object.SpecialKeyDown = {}
	object.SpecialKeyPollConn = nil
	object.WindowFocused = true
	local banks

	if object.Config.Ui then
		banks = object.Config.Ui.Banks or nil
	end

	object.Banks = banks
	object.BankCycleKey = object.Config.Ui and object.Config.Ui.BankCycleKey
	local bank

	if object.Banks then
		bank = object.Banks[1] or nil
	end

	object.Bank = bank

	object.Actions = normalizeActions(object.Config.Actions)
	object.KeyboardMap = PianoKeyboardLayout.Assign(normalizeKeyboardMap(object.Config.KeyboardMap))
	object.KeyboardIndex = PianoKeyboardLayout.Index(object.KeyboardMap)

	object.InstrumentId = object.Config.InstrumentId or tool:GetAttribute("InstrumentId")
	object.PlayType = object.Config.PlayType or "ActionOneShot"
	object.InstrumentFamily = object.Config.InstrumentFamily or "Battery"
	object.SoundInfo = object.Config.Sound or {}

	return object
end

function InstrumentClient:SetPlacedModel(placedModel)
	self.PlacedModel = placedModel
	self.Emitter = nil
end

function InstrumentClient:IsEquipped(): boolean
	return self.Tool.Parent == LocalPlayer.Character
end

function InstrumentClient:IsInputActive()
	if self.WindowFocused == false or UserInputService:GetFocusedTextBox() then
		return false
	end

	local v9 = v[self.InstrumentId]

	if v9 then
		local attribute = self.Tool:GetAttribute(v9 .. "ReadyAt")
		local attribute2 = self.Tool:GetAttribute(v9 .. "Pose")

		if
			attribute2 ~= "Ready" and attribute2 ~= "OpenStance"
			or self.Tool:GetAttribute(v9 .. "Ready") ~= true
			or typeof(attribute) ~= "number"
			or workspace:GetServerTimeNow() < attribute
		then
			return false
		end
	end

	if self.PlacedModel and self.PlacedModel.Parent then
		return true
	end

	return self:IsEquipped()
end

function InstrumentClient:IsPitchedInstrument(): boolean
	return #self.KeyboardMap > 0
end

function InstrumentClient:GetLibraryTable()
	local library = self.SoundInfo.Library or "Drums"

	if library == "Drums" then
		return v2
	elseif library == "FrontEnsemble" then
		return v3
	elseif library == "Winds" then
		return v4
	elseif library == "Strings" then
		return v5
	end

	return nil
end

function InstrumentClient:GetSoundSetName()
	return self.SoundInfo.Set or self.InstrumentId
end

function InstrumentClient:GetInstrumentSoundTable()
	local libraryTable = self:GetLibraryTable()

	if libraryTable then
		return libraryTable[self:GetSoundSetName()]
	end

	return nil
end

function InstrumentClient:GetSoundKey(p: string, p2: string?)
	if self.Config.SoundMap and p2 and self.Config.SoundMap[p2] then
		return self.Config.SoundMap[p2][p] or p
	end

	local v9 = self.Config.SoundMap and self.Config.SoundMap[p]
	return type(v9) == "string" and v9 or p
end

function InstrumentClient:GetDirectSoundId(p: string, p2: string?)
	local instrumentSoundTable = self:GetInstrumentSoundTable()

	if not instrumentSoundTable then
		return nil
	end

	if p2 and instrumentSoundTable[p2] then
		return instrumentSoundTable[p2][p]
	end

	return instrumentSoundTable[p]
end

function InstrumentClient:GetDisplayLabel(p: string, p2: string?)
	if self.Config.DisplayLabels and p2 and self.Config.DisplayLabels[p2] then
		return self.Config.DisplayLabels[p2][p] or p
	end

	for _, action in ipairs(self.Actions) do
		if action.ActionId == p then
			return action.Label or p
		end
	end

	return p
end

local function findBestAnchor(p, p2, p3: string)
	local anchors = p.Anchors
	local v9 = anchors or p2

	if not v9 then
		return nil, nil
	end

	if v9[p3] then
		if anchors then
			p3 = anchors[p3]
		end

		return p3, 0
	else
		local v10 = parseNote(p3)

		if not v10 then
			return nil, nil
		end

		local v11 = nil
		local v12 = nil

		for k, v13 in pairs(v9) do
			local v14 = parseNote(k)

			if not v14 then
				continue
			end

			local v15 = v10.Midi - v14.Midi

			if not (v11 == nil or math.abs(v15) < math.abs(v11) or math.abs(v15) == math.abs(v11) and v11 < v15) then
				continue
			end

			v12 = if anchors then v13 else k
			v11 = v15
		end

		return v12, v11
	end
end

local function actionVolume(p, p2: string) -- 3 equivalent calls inferred from this helper
	if not p then
		return nil
	end

	local volumeBySoundKey = p.VolumeBySoundKey
	return volumeBySoundKey and volumeBySoundKey[p2] or p.Volume
end

local function actionPlaybackSpeed(p, p2: string) -- 2 equivalent calls inferred from this helper
	local semitonesBySoundKey = p and p.SemitonesBySoundKey

	if semitonesBySoundKey and semitonesBySoundKey[p2] then
		return semitoneToPlaybackSpeed(semitonesBySoundKey[p2]) -- inferred equivalent call
	end

	return 1
end

function InstrumentClient:PlayLocalAction(p: string, p2: string?)
	local placedModel = self.PlacedModel or self.Tool
	self.Emitter = self.Emitter or getEmitterAttachment(placedModel)

	if not self.Emitter then
		return
	end

	local soundKey = self:GetSoundKey(p, p2)
	local directSoundId = self:GetDirectSoundId(soundKey, p2)

	if not directSoundId then
		return
	end

	local v9 = self.InstrumentId .. ":sample:" .. tostring(directSoundId)
	local pool = self.Pool
	local emitter = self.Emitter
	local v10 = actionPlaybackSpeed(self.SoundInfo, soundKey) -- inferred equivalent call
	pool:Play(
		v9,
		emitter,
		directSoundId,
		v10,
		4,
		self.InstrumentFamily == "Battery" and 16 or nil,
		actionVolume(self.SoundInfo, soundKey) -- inferred equivalent call
	)
end

function InstrumentClient:PlayLocalPitched(p: string)
	local placedModel = self.PlacedModel or self.Tool
	self.Emitter = self.Emitter or getEmitterAttachment(placedModel)

	if not self.Emitter then
		return
	end

	if self.SoundInfo.SampleMode == "Anchors" then
		local bestAnchor, v9 = findBestAnchor(self.SoundInfo, self:GetInstrumentSoundTable(), p)

		if not bestAnchor or v9 == nil then
			return
		end

		local directSoundId = self:GetDirectSoundId(bestAnchor, nil)

		if not directSoundId then
			return
		end

		local v10 = self.InstrumentId .. ":sample:" .. tostring(directSoundId)
		local v11 = semitoneToPlaybackSpeed(v9) -- inferred equivalent call
		self.Pool:Play(
			v10,
			self.Emitter,
			directSoundId,
			v11,
			1,
			4,
			actionVolume(self.SoundInfo, bestAnchor), -- inferred equivalent call
			self.InstrumentId == "Vibraphone" and (self.Pedal and self.Pedal.Depth or 0) or nil
		)
	else
		local directSoundId = self:GetDirectSoundId(p, nil)

		if not directSoundId then
			return
		end

		local v9 = self.InstrumentId .. ":sample:" .. tostring(directSoundId)
		self.Pool:Play(v9, self.Emitter, directSoundId, nil, 4)
	end
end

function InstrumentClient:Trigger(p: string)
	if not (self.InstrumentId and self:IsInputActive()) then
		return
	end

	flashPad(self.ActionPads[p])

	local bank = self.Bank
	self:PlayLocalAction(p, bank)
	local v9 = v[self.InstrumentId]

	if v9 then
		local instrumentSystem = ReplicatedStorage:FindFirstChild("InstrumentSystem")
		local bindableEvent = instrumentSystem and instrumentSystem:FindFirstChild(v9 .. "HitLocal")

		if bindableEvent and bindableEvent:IsA("BindableEvent") then
			bindableEvent:Fire(self.Tool, p, bank)
		end
	end

	playInstrument:FireServer(self.InstrumentId, p, bank)
end

function InstrumentClient:TriggerNote(p: string)
	if not (self.InstrumentId and self:IsInputActive()) then
		return
	end

	flashPad(self.NotePads[p])

	self:PlayLocalPitched(p)
	playInstrument:FireServer(self.InstrumentId, p, nil, self.Pedal and self.Pedal.Depth)
end

function InstrumentClient:CycleBank()
	if not self.Banks or #self.Banks == 0 then
		return
	end

	local v9 = 1

	for i, bank in ipairs(self.Banks) do
		if bank == self.Bank then
			v9 = i
			break
		end
	end

	local v10 = v9 + 1
	local v11 = #self.Banks < v10 and 1 or v10

	self.Bank = self.Banks[v11]

	if self.BankButton then
		InstrumentUI.SetBankButtonColor(self.BankButton, self.Bank, self.BankCycleKey)
	end

	for _, action in ipairs(self.Actions) do
		local actionPad = self.ActionPads[action.ActionId]

		if not actionPad then
			continue
		end

		local displayLabel = self:GetDisplayLabel(action.ActionId, self.Bank)
		InstrumentUI.SetPadText(actionPad, string.format("%s [%s]", displayLabel, action.KeyLabel or "?"))
	end
end

function InstrumentClient:BuildPadRow()
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.Padding = UDim.new(0, 10)
	uiListLayout.Parent = self.Bar

	for _, action in ipairs(self.Actions) do
		local v9 = string.format("%s [%s]", action.Label or action.ActionId, action.KeyLabel or "?")
		local pad = InstrumentUI.MakePad(self.Bar, v9)
		self.ActionPads[action.ActionId] = pad

		pad.MouseButton1Click:Connect(function()
			self:Trigger(action.ActionId)
		end)
	end

	InstrumentUI.ResizeBarForCount(self.Bar, #self.Actions)
end

function InstrumentClient:BuildTenorGrid()
	self.Bar.Size = UDim2.new(0, 640, 0, 150)

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.Size = UDim2.new(1, -70, 1, 0)
	content.Parent = self.Bar

	local bankCol = Instance.new("Frame")
	bankCol.Name = "BankCol"
	bankCol.BackgroundTransparency = 1
	bankCol.BorderSizePixel = 0
	bankCol.AnchorPoint = Vector2.new(1, 0.5)
	bankCol.Position = UDim2.new(1, -10, 0.5, 0)
	bankCol.Size = UDim2.new(0, 52, 0, 52)
	bankCol.Parent = self.Bar

	self.BankButton = InstrumentUI.MakeBankButton(bankCol)
	InstrumentUI.SetBankButtonColor(self.BankButton, self.Bank or "Hits", self.BankCycleKey)

	self.BankButton.MouseButton1Click:Connect(function()
		if self:IsInputActive() then
			self:CycleBank()
		end
	end)

	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, 60)
	frame.Position = UDim2.new(0, 0, 0, 0)
	frame.Parent = content

	local frame2 = Instance.new("Frame")
	frame2.BackgroundTransparency = 1
	frame2.Size = UDim2.new(1, 0, 0, 60)
	frame2.Position = UDim2.new(0, 0, 0, 70)
	frame2.Parent = content

	local function rowLayout(frame3) -- 2 equivalent calls inferred from this helper
		local uiListLayout = Instance.new("UIListLayout")
		uiListLayout.FillDirection = Enum.FillDirection.Horizontal
		uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		uiListLayout.Padding = UDim.new(0, 10)
		uiListLayout.Parent = frame3
	end

	rowLayout(frame) -- inferred equivalent call
	rowLayout(frame2) -- inferred equivalent call
	local actionsByActionId = {}

	for _, action in ipairs(self.Actions) do
		actionsByActionId[action.ActionId] = action
	end

	local function addPad(frame3, p)
		local v9 = actionsByActionId[p]

		if not v9 then
			return
		end

		local displayLabel = self:GetDisplayLabel(p, self.Bank)
		local v10 = string.format("%s [%s]", displayLabel, v9.KeyLabel or "?")

		local pad = InstrumentUI.MakePad(frame3, v10)
		pad.Size = UDim2.new(0, 120, 1, 0)
		self.ActionPads[p] = pad

		pad.MouseButton1Click:Connect(function()
			self:Trigger(p)
		end)
	end

	addPad(frame, "drum2")
	addPad(frame, "drum1")
	addPad(frame2, "drum4")
	addPad(frame2, "spock1")
	addPad(frame2, "spock2")
	addPad(frame2, "drum3")
end

function InstrumentClient:BuildGrid4x2()
	self.Bar.Size = UDim2.new(0, 760, 0, 150)

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.Size = UDim2.new(1, 0, 1, 0)
	content.Parent = self.Bar

	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, 60)
	frame.Position = UDim2.new(0, 0, 0, 0)
	frame.Parent = content

	local frame2 = Instance.new("Frame")
	frame2.BackgroundTransparency = 1
	frame2.Size = UDim2.new(1, 0, 0, 60)
	frame2.Position = UDim2.new(0, 0, 0, 70)
	frame2.Parent = content

	local function rowLayout(frame3) -- 2 equivalent calls inferred from this helper
		local uiListLayout = Instance.new("UIListLayout")
		uiListLayout.FillDirection = Enum.FillDirection.Horizontal
		uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		uiListLayout.Padding = UDim.new(0, 10)
		uiListLayout.Parent = frame3
	end

	rowLayout(frame) -- inferred equivalent call
	rowLayout(frame2) -- inferred equivalent call

	local function makePad(frame3, action)
		local v9 = string.format("%s [%s]", action.Label or action.ActionId, action.KeyLabel or "?")
		local pad = InstrumentUI.MakePad(frame3, v9)
		pad.Size = UDim2.new(0, 130, 1, 0)
		self.ActionPads[action.ActionId] = pad

		pad.MouseButton1Click:Connect(function()
			self:Trigger(action.ActionId)
		end)
	end

	for i, action in ipairs(self.Actions) do
		if i <= 4 then
			makePad(frame, action)
		elseif i <= 8 then
			makePad(frame2, action)
		end
	end
end

function InstrumentClient:StartKeyboardPianoPointerNote(activeKeyboardPianoPointerNoteId: string)
	if not self:IsInputActive() then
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
	local notePad = self.NotePads[activeKeyboardPianoPointerNoteId]
	local highlightOverlay = notePad and notePad:FindFirstChild("HighlightOverlay")

	if highlightOverlay then
		local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

		if highlightStroke and highlightStroke:IsA("UIStroke") then
			highlightStroke.Transparency = 0
		end
	end

	self:TriggerNote(activeKeyboardPianoPointerNoteId)
end

function InstrumentClient:MoveKeyboardPianoPointerNote(activeKeyboardPianoPointerNoteId: string)
	if not (self.IsKeyboardPianoPointerDown and self.ActiveKeyboardPianoPointerNoteId ~= activeKeyboardPianoPointerNoteId and self:IsInputActive()) then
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

	self:TriggerNote(activeKeyboardPianoPointerNoteId)
end

function InstrumentClient:StopKeyboardPianoPointerNote()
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
end

function InstrumentClient:BuildKeyboardPiano()
	self.Bar.Size = UDim2.new(0, 1100, 0, 110)

	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.Padding = UDim.new(0, 4)
	uiListLayout.Parent = self.Bar

	for _, keyboard in ipairs(self.KeyboardMap) do
		local v9 = keyboard.KeyLabel and string.format("%s\n%s", keyboard.KeyLabel, keyboard.NoteId) or keyboard.NoteId
		local pad = InstrumentUI.MakePad(self.Bar, v9)
		pad.Size = UDim2.new(0, keyboard.IsBlack and 70 or 82, 1, 0)
		self.NotePads[keyboard.NoteId] = pad

		pad.MouseButton1Down:Connect(function()
			self:StartKeyboardPianoPointerNote(keyboard.NoteId)
		end)

		pad.MouseButton1Up:Connect(function()
			if self.ActiveKeyboardPianoPointerNoteId == keyboard.NoteId then
				self:StopKeyboardPianoPointerNote()
			end
		end)

		pad.InputEnded:Connect(function(input)
			if
				(input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
				and self.ActiveKeyboardPianoPointerNoteId == keyboard.NoteId
			then
				self:StopKeyboardPianoPointerNote()
			end
		end)

		pad.MouseEnter:Connect(function()
			if self.IsKeyboardPianoPointerDown then
				self:MoveKeyboardPianoPointerNote(keyboard.NoteId)
			end
		end)
	end
end

function InstrumentClient:BuildUI()
	for _, connection in ipairs(self.UIConns or {}) do
		connection:Disconnect()
	end

	self.UIConns = {}

	if LocalPlayer:GetAttribute("UIHidden") == true then
		return
	end

	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local instrumentAudioGui = playerGui:FindFirstChild("InstrumentAudioGui")

	if instrumentAudioGui then
		instrumentAudioGui:Destroy()
	end

	local root, bar = InstrumentUI.CreateRoot(playerGui)
	self.Gui = root
	self.Bar = bar
	InstrumentUI.Build(self)
end

function InstrumentClient:FindMatchingKeyboardNote(p)
	local modifiers, v9 = PianoKeyboardLayout.ReadModifiers(UserInputService)
	return PianoKeyboardLayout.Resolve(self.KeyboardIndex, p.KeyCode, modifiers, v9)
end

function InstrumentClient:PollSpecialPianoKeys()
	if self:IsInputActive() then
		for _, keyCode in ipairs({ Enum.KeyCode.I, Enum.KeyCode.O }) do
			local isKeyDown = UserInputService:IsKeyDown(keyCode)
			local v9 = isKeyDown
				and not self.SpecialKeyDown[keyCode]
				and self:FindMatchingKeyboardNote({ KeyCode = keyCode })

			if v9 then
				self:TriggerKeyboardNote(keyCode, v9.NoteId)
			end

			self.SpecialKeyDown[keyCode] = isKeyDown
		end
	else
		for _, v9 in ipairs({ Enum.KeyCode.I, Enum.KeyCode.O }) do
			self.SpecialKeyDown[v9] = UserInputService:IsKeyDown(v9)
		end
	end
end

function InstrumentClient:BindInput()
	table.insert(self.Conns, UserInputService.WindowFocusReleased:Connect(function()
		self.WindowFocused = false
		self:StopKeyboardPianoPointerNote()
		self.SpecialKeyDown = {}
	end))
	table.insert(self.Conns, UserInputService.WindowFocused:Connect(function()
		self.WindowFocused = true

		for _, v9 in ipairs({ Enum.KeyCode.I, Enum.KeyCode.O }) do
			self.SpecialKeyDown[v9] = UserInputService:IsKeyDown(v9)
		end
	end))

	if self:IsPitchedInstrument() then
		self:BindNoteActions()

		self.SpecialKeyPollConn = RunService.RenderStepped:Connect(function()
			self:PollSpecialPianoKeys()
		end)

		table.insert(self.Conns, UserInputService.InputBegan:Connect(function(input)
			if
				input.UserInputType ~= Enum.UserInputType.Keyboard
				or input.KeyCode ~= Enum.KeyCode.I and input.KeyCode ~= Enum.KeyCode.O
			then
				return
			end

			if not self:IsInputActive() then
				self.SpecialKeyDown[input.KeyCode] = true
				return
			end

			local matchingKeyboardNote = self:FindMatchingKeyboardNote(input)

			if matchingKeyboardNote then
				self:TriggerKeyboardNote(input.KeyCode, matchingKeyboardNote.NoteId)
			else
				self.SpecialKeyDown[input.KeyCode] = true
			end
		end))

		table.insert(self.Conns, UserInputService.InputEnded:Connect(function(input, gameProcessed)
			if input.UserInputType == Enum.UserInputType.Keyboard then
				self.SpecialKeyDown[input.KeyCode] = nil
			end

			if gameProcessed then
				return
			end

			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch and input == self.KeyboardPointerTouch
			then
				self:StopKeyboardPianoPointerNote()
			end
		end))
	else
		if self.InstrumentId ~= "DrumSet" then
			table.insert(self.Conns, UserInputService.InputBegan:Connect(function(input, gameProcessed)
				if gameProcessed or input.UserInputType ~= Enum.UserInputType.Keyboard or not self:IsInputActive() then
					return
				end

				if input.KeyCode == self.BankCycleKey then
					self:CycleBank()
					return
				end

				for _, action in ipairs(self.Actions) do
					if input.KeyCode == action.KeyCode or input.KeyCode == action.AlternateKeyCode then
						self:Trigger(action.ActionId)
						break
					end
				end
			end))
			return
		end

		local actionIds = {}
		local v9 = {}

		for _, action in ipairs(self.Actions) do
			for _, v10 in ipairs({ action.KeyCode, action.AlternateKeyCode }) do
				actionIds[v10] = action.ActionId
				table.insert(v9, v10)
			end
		end

		ContextActionService:BindActionAtPriority("DrumSetKeys", function(_, p, p2)
			if not self:IsInputActive() then
				return Enum.ContextActionResult.Pass
			end

			local GuiService = game:GetService("GuiService")

			if not GuiService.MenuIsOpen then
				if p == Enum.UserInputState.Begin then
					self:Trigger(actionIds[p2.KeyCode])
				end

				return Enum.ContextActionResult.Sink
			end

			return Enum.ContextActionResult.Pass
		end, false, v6, table.unpack(v9))
	end
end

function InstrumentClient:PrepareBatteryVoices()
	if self.InstrumentFamily ~= "Battery" or self.PlayType ~= "ActionOneShot" then
		return
	end

	self.Emitter = self.Emitter or getEmitterAttachment(self.PlacedModel or self.Tool)

	if not self.Emitter then
		return
	end

	local directSoundIdSet = {}
	local function prepareBank(p: string?)
		for _, action in ipairs(self.Actions) do
			local directSoundId = self:GetDirectSoundId(self:GetSoundKey(action.ActionId, p), p)

			if type(directSoundId) ~= "string" or directSoundId == "" or directSoundIdSet[directSoundId] then
				continue
			end

			directSoundIdSet[directSoundId] = true
			local v9 = self.InstrumentId .. ":sample:" .. directSoundId
			self.Pool:Prepare(v9, self.Emitter, directSoundId, 4, 16)
		end
	end

	if not self.Banks then
		prepareBank(nil)

		return
	end

	for _, bank in ipairs(self.Banks) do
		prepareBank(bank)
	end
end

function InstrumentClient:PreparePitchedVoices()
	if self.SoundInfo.Library ~= "FrontEnsemble" or self.PlayType ~= "PitchedOneShot" then
		return
	end

	self.Emitter = self.Emitter or getEmitterAttachment(self.PlacedModel or self.Tool)

	if not self.Emitter then
		return
	end

	local instrumentSoundTable = self:GetInstrumentSoundTable()

	if not instrumentSoundTable then
		return
	end

	SoundPool.PreloadPitchedSet(instrumentSoundTable, self.KeyboardMap)
	local set = {}

	for _, keyboard in ipairs(self.KeyboardMap) do
		local v9 = instrumentSoundTable[findBestAnchor(self.SoundInfo, instrumentSoundTable, keyboard.NoteId)]

		if type(v9) ~= "string" or v9 == "" or set[v9] then
			continue
		end

		set[v9] = true
		local v10 = self.InstrumentId .. ":sample:" .. v9
		self.Pool:Prepare(v10, self.Emitter, v9, 1, 4)
	end
end

function InstrumentClient:Start()
	local placedModel = self.PlacedModel or self.Tool
	self.Emitter = getEmitterAttachment(placedModel)

	if self.InstrumentId == "Vibraphone" then
		local VibraphonePedal = require(script.Parent:WaitForChild("VibraphonePedal"))
		self.Pedal = VibraphonePedal.new(self, v6)
	end

	self:PrepareBatteryVoices()
	self:PreparePitchedVoices()
	self:BuildUI()
	self:BindInput()
	table.insert(self.Conns, LocalPlayer:GetAttributeChangedSignal("UIHidden"):Connect(function()
		if LocalPlayer:GetAttribute("UIHidden") ~= true and not (self.Gui and self.Gui.Parent) then
			self:BuildUI()
		end
	end))
end

function InstrumentClient:Stop()
	if self.Pedal then
		self.Pedal:Destroy()
		self.Pedal = nil
	end

	if self.InstrumentId == "DrumSet" then
		ContextActionService:UnbindAction("DrumSetKeys")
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

	for _, connection in ipairs(self.UIConns or {}) do
		connection:Disconnect()
	end

	self.UIConns = {}

	for _, conn in ipairs(self.Conns) do
		conn:Disconnect()
	end

	self.Conns = {}

	self:UnbindNoteActions()

	if self.SpecialKeyPollConn then
		self.SpecialKeyPollConn:Disconnect()
		self.SpecialKeyPollConn = nil
	end

	self.SpecialKeyDown = {}

	self.ActionPads = {}
	self.NotePads = {}
	self.BankButton = nil

	self.IsKeyboardPianoPointerDown = false
	self.ActiveKeyboardPianoPointerNoteId = nil

	if self.Pool then
		self.Pool:Destroy()
	end

	self.Emitter = nil
	self.PlacedModel = nil

	if self.Gui then
		self.Gui:Destroy()
	end

	self.Gui = nil
	self.Bar = nil
end

local function getConfigModule(childName: string) -- 1 equivalent call inferred from this helper
	local moduleScript = InstrumentAudio.Configs:FindFirstChild(childName)

	if moduleScript and moduleScript:IsA("ModuleScript") then
		return moduleScript
	end

	return nil
end

local function getSoundLibrariesForConfig(module) -- 1 equivalent call inferred from this helper
	local library = (module.Sound or {}).Library or "Drums"

	if library == "FrontEnsemble" then
		return v3
	elseif library == "Winds" then
		return v4
	elseif library == "Strings" then
		return v5
	end

	return v2
end

local function isBasePartHiddenLocally(p): boolean -- 2 equivalent calls inferred from this helper
	if p then
		return p.LocalTransparencyModifier >= 1
	end

	return false
end

local function isSourceHiddenLocally(part)
	if not part then
		return false
	end

	if part:IsA("BasePart") then
		return isBasePartHiddenLocally(part) -- inferred equivalent call
	end

	if not part:IsA("Model") then
		return false
	end

	return isBasePartHiddenLocally(part.PrimaryPart or part:FindFirstChildWhichIsA("BasePart", true)) -- inferred equivalent call
end

local v9 = {}
local v10 = {}
local v11 = {}

local function remotePoolPrefix(p, p2: string) -- 2 equivalent calls inferred from this helper
	return "remote:" .. tostring(p.UserId) .. ":" .. p2 .. ":"
end

local function remotePoolKey(player, childName: string, p: string) -- 1 equivalent call inferred from this helper
	return remotePoolPrefix(player, childName) .. tostring(p) -- inferred equivalent call
end

local function cleanupRemotePlayer(p) -- 3 equivalent calls inferred from this helper
	v7[p] = nil

	if InstrumentClient._remotePool then
		InstrumentClient._remotePool:RemovePrefix("remote:" .. tostring(p.UserId) .. ":")
	end

	v9[p] = nil
end

local function bindRemotePlayer(instance)
	if instance == LocalPlayer then
		return
	end

	if v10[instance] then
		v10[instance]:Disconnect()
	end

	v10[instance] = instance.CharacterRemoving:Connect(function()
		cleanupRemotePlayer(instance) -- inferred equivalent call
	end)

	if v11[instance] then
		v11[instance]:Disconnect()
	end

	v11[instance] = instance:GetAttributeChangedSignal("RCIHiddenLocally"):Connect(function()
		if instance:GetAttribute("RCIHiddenLocally") == true then
			cleanupRemotePlayer(instance) -- inferred equivalent call
		end
	end)
end

for _, v12 in ipairs(Players:GetPlayers()) do
	bindRemotePlayer(v12)
end

Players.PlayerAdded:Connect(bindRemotePlayer)
Players.PlayerRemoving:Connect(function(player)
	cleanupRemotePlayer(player) -- inferred equivalent call
	local connection = v10[player]

	if connection then
		connection:Disconnect()
		v10[player] = nil
	end

	local connection2 = v11[player]

	if connection2 then
		connection2:Disconnect()
		v11[player] = nil
	end
end)

InstrumentNoteRelay.ConnectAudio(function(player, childName: string, p: string, p2: string?, value: number?)
	if player == LocalPlayer or player:GetAttribute("RCIHiddenLocally") == true then
		return
	end

	local v12 = v9[player]

	if v12 and v12 ~= childName and InstrumentClient._remotePool then
		InstrumentClient._remotePool:RemovePrefix(remotePoolPrefix(player, v12)) -- inferred equivalent call
	end

	v9[player] = childName
	local configModule = getConfigModule(childName) -- inferred equivalent call
	local module = configModule and require(configModule) or nil

	if not module then
		return
	end

	local part

	if module.AccessMode == "Placed" then
		part = findPlacedInstrumentModel(player, childName)
	else
		local character = player.Character

		if not character then
			return
		end

		local equippedTool = findEquippedTool(character, childName)

		if not equippedTool then
			return
		end

		part = equippedTool:FindFirstChild("Handle")

		if not (part and part:IsA("BasePart")) then
			return
		end
	end

	if not part or (player:GetAttribute("RCIHiddenLocally") == true or isSourceHiddenLocally(part)) then
		return
	end

	local emitterAttachment = getEmitterAttachment(part)

	if not emitterAttachment then
		return
	end

	if childName == "Vibraphone" and p == "Pedal" then
		if InstrumentClient._remotePool then
			InstrumentClient._remotePool:SetPedalDepth(emitterAttachment, value or 0)
		end
	else
		local soundLibrariesForConfig = getSoundLibrariesForConfig(module) -- inferred equivalent call
		local v13

		if module.Sound then
			v13 = module.Sound.Set or childName
		else
			v13 = childName
		end

		local v14 = soundLibrariesForConfig[v13]

		if not v14 then
			return
		end

		local v15 = nil
		local v16 = 1
		local v17

		if (module.Sound and module.Sound.SampleMode) == "Anchors" and module.KeyboardMap then
			local v18
			v17, v18 = findBestAnchor(module.Sound, v14, p)

			if v17 and v18 ~= nil then
				v15 = v14[v17]
				v16 = semitoneToPlaybackSpeed(v18) -- inferred equivalent call
			else
				v17 = p
			end
		else
			if module.SoundMap and p2 and module.SoundMap[p2] then
				v17 = module.SoundMap[p2][p] or p
			elseif module.SoundMap and type(module.SoundMap[p]) == "string" then
				v17 = module.SoundMap[p]
			else
				v17 = p
			end

			v16 = actionPlaybackSpeed(module.Sound, v17) -- inferred equivalent call

			if p2 and v14[p2] then
				v15 = v14[p2][v17]
			else
				v15 = v14[v17]
			end
		end

		if not v15 then
			return
		end

		local v18 = module.Sound and module.Sound.Library == "FrontEnsemble"

		if v18 and module.KeyboardMap then
			SoundPool.PreloadPitchedSet(v14, module.KeyboardMap)
		end

		InstrumentClient._remotePool = InstrumentClient._remotePool or SoundPool.new()
		local remotePool = InstrumentClient._remotePool
		local v19 = remotePoolKey(player, childName, v15) -- inferred equivalent call
		remotePool:Play(
			v19,
			emitterAttachment,
			v15,
			v16,
			v18 and 1 or 4,
			v18 and 4 or module.InstrumentFamily == "Battery" and 16 or nil,
			actionVolume(module.Sound, v17), -- inferred equivalent call
			childName == "Vibraphone" and (value or 0) or nil
		)
	end
end)

return InstrumentClient