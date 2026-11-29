local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local v = {
	["C#"] = "Db",
	["D#"] = "Eb",
	["F#"] = "Gb",
	["G#"] = "Ab",
	["A#"] = "Bb"
}

local v2 = {}
local v3 = {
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
local KeyboardPiano = {}

for k, v4 in pairs(v) do
	v2[v4] = k
end

local function parseNote(value: string)
	local name, v4 = string.match(value, "^([A-G][#b]?)(%-?%d+)$")

	if not (name and v4) then
		return nil
	end

	local semitone = v3[name]

	if semitone == nil then
		return nil
	end

	local octave = tonumber(v4)

	if octave then
		return {
			Name = name,
			Octave = octave,
			Semitone = semitone,
			Midi = (octave + 1) * 12 + semitone
		}
	end

	return nil
end

local function getEnharmonicDisplay(noteId: string) -- 1 equivalent call inferred from this helper
	local v4 = parseNote(noteId)

	if not v4 then
		return noteId
	end

	local v5 = v2[v4.Name] or v4.Name
	local v6 = v[v5]

	if v6 then
		return v5 .. v4.Octave .. "\n" .. v6 .. v4.Octave
	end

	return noteId
end

local function sortKeyboardMap(p)
	local clone = table.clone(p)

	table.sort(clone, function(a, b): boolean
		local v4 = parseNote(a.NoteId)
		local v5 = parseNote(b.NoteId)

		if v4 and v5 then
			return v4.Midi < v5.Midi
		end

		return tostring(a.NoteId) < tostring(b.NoteId)
	end)

	return clone
end

local function getViewportWidth() -- 1 equivalent call inferred from this helper
	local currentCamera = workspace.CurrentCamera

	return if currentCamera then currentCamera.ViewportSize.X else 1200
end

local function setKeyHeldVisual(instance, flag: boolean)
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

local function rectContains(absolutePosition: Vector2, absoluteSize: Vector2, vector2: Vector2): boolean -- 3 equivalent calls inferred from this helper
	return vector2.X >= absolutePosition.X
		and vector2.X <= absolutePosition.X + absoluteSize.X
		and vector2.Y >= absolutePosition.Y
		and vector2.Y <= absolutePosition.Y + absoluteSize.Y
end

local function isPointerPressInput(input): boolean -- 1 equivalent call inferred from this helper
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function setOnlyHeldVisual(object, activeKeyboardPianoPointerNoteId: string?) -- 2 equivalent calls inferred from this helper
	if not object.NotePads then
		return
	end

	local activeKeyboardPianoPointerNoteId2 = object.ActiveKeyboardPianoPointerNoteId

	if activeKeyboardPianoPointerNoteId2 and activeKeyboardPianoPointerNoteId2 ~= activeKeyboardPianoPointerNoteId then
		local notePad = object.NotePads[activeKeyboardPianoPointerNoteId2]
		local highlightOverlay = notePad and notePad:FindFirstChild("HighlightOverlay")

		if highlightOverlay then
			local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

			if highlightStroke and highlightStroke:IsA("UIStroke") then
				highlightStroke.Transparency = 1
			end
		end
	end

	if activeKeyboardPianoPointerNoteId then
		local notePad = object.NotePads[activeKeyboardPianoPointerNoteId]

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

			highlightStroke.Transparency = 0
		end
	end
end

local function pointerStart(object, activeKeyboardPianoPointerNoteId: string, input)
	object.IsKeyboardPianoPointerDown = true
	object.KeyboardPointerInputType = input and input.UserInputType or Enum.UserInputType.MouseButton1

	if input and input.UserInputType == Enum.UserInputType.Touch then
		object.KeyboardPointerTouch = input
	else
		object.KeyboardPointerTouch = nil
	end

	if object.ActiveKeyboardPianoPointerNoteId == activeKeyboardPianoPointerNoteId then
		setOnlyHeldVisual(object, activeKeyboardPianoPointerNoteId) -- inferred equivalent call
	else
		if object.NotePads then
			local activeKeyboardPianoPointerNoteId2 = object.ActiveKeyboardPianoPointerNoteId

			if
				activeKeyboardPianoPointerNoteId2
				and activeKeyboardPianoPointerNoteId2 ~= activeKeyboardPianoPointerNoteId
			then
				local notePad = object.NotePads[activeKeyboardPianoPointerNoteId2]
				local highlightOverlay = notePad and notePad:FindFirstChild("HighlightOverlay")

				if highlightOverlay then
					local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

					if highlightStroke and highlightStroke:IsA("UIStroke") then
						highlightStroke.Transparency = 1
					end
				end
			end

			if activeKeyboardPianoPointerNoteId then
				local notePad = object.NotePads[activeKeyboardPianoPointerNoteId]
				local highlightOverlay = notePad and notePad:FindFirstChild("HighlightOverlay")

				if highlightOverlay then
					local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

					if highlightStroke and highlightStroke:IsA("UIStroke") then
						highlightStroke.Transparency = 0
					end
				end
			end
		end

		if object.StartKeyboardPianoPointerNote then
			object:StartKeyboardPianoPointerNote(activeKeyboardPianoPointerNoteId)
			return
		end

		object.ActiveKeyboardPianoPointerNoteId = activeKeyboardPianoPointerNoteId
		object:TriggerNote(activeKeyboardPianoPointerNoteId)
	end
end

local function pointerMove(object, activeKeyboardPianoPointerNoteId: string) -- 2 equivalent calls inferred from this helper
	if not (object.IsKeyboardPianoPointerDown and object.ActiveKeyboardPianoPointerNoteId ~= activeKeyboardPianoPointerNoteId) then
		return
	end

	if object.NotePads then
		local activeKeyboardPianoPointerNoteId2 = object.ActiveKeyboardPianoPointerNoteId

		if
			activeKeyboardPianoPointerNoteId2
			and activeKeyboardPianoPointerNoteId2 ~= activeKeyboardPianoPointerNoteId
		then
			local notePad = object.NotePads[activeKeyboardPianoPointerNoteId2]
			local highlightOverlay = notePad and notePad:FindFirstChild("HighlightOverlay")

			if highlightOverlay then
				local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

				if highlightStroke and highlightStroke:IsA("UIStroke") then
					highlightStroke.Transparency = 1
				end
			end
		end

		if activeKeyboardPianoPointerNoteId then
			local notePad = object.NotePads[activeKeyboardPianoPointerNoteId]
			local highlightOverlay = notePad and notePad:FindFirstChild("HighlightOverlay")

			if highlightOverlay then
				local highlightStroke = highlightOverlay:FindFirstChild("HighlightStroke")

				if highlightStroke and highlightStroke:IsA("UIStroke") then
					highlightStroke.Transparency = 0
				end
			end
		end
	end

	if object.MoveKeyboardPianoPointerNote then
		object:MoveKeyboardPianoPointerNote(activeKeyboardPianoPointerNoteId)
		return
	end

	object.ActiveKeyboardPianoPointerNoteId = activeKeyboardPianoPointerNoteId
	object:TriggerNote(activeKeyboardPianoPointerNoteId)
end

local function pointerStop(object) -- 3 equivalent calls inferred from this helper
	if not object.IsKeyboardPianoPointerDown then
		return
	end

	setOnlyHeldVisual(object) -- inferred equivalent call

	if object.StopKeyboardPianoPointerNote then
		object:StopKeyboardPianoPointerNote()
	end

	object.IsKeyboardPianoPointerDown = false
	object.ActiveKeyboardPianoPointerNoteId = nil
	object.KeyboardPointerTouch = nil
	object.KeyboardPointerInputType = nil
	object.KeyboardHoverCandidate = nil
	object.KeyboardHoverCandidateFrames = 0
end

local function shouldUsePitMode(object): boolean -- 1 equivalent call inferred from this helper
	return ((object.Config or object.InstrumentConfig or {}).InstrumentFamily or object.InstrumentFamily) == "FrontEnsemble"
end

local function isMouseActuallyHeld()
	return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
end

function KeyboardPiano:Build(data)
	local bar = self.Bar
	bar:SetAttribute("Keyboard", true)
	bar.BackgroundColor3 = Color3.new(0, 0, 0)
	bar.BackgroundTransparency = 0.5

	local uiPadding = bar:FindFirstChildOfClass("UIPadding")

	if uiPadding then
		uiPadding:Destroy()
	end

	local keyboardMap = self.KeyboardMap
	local clone = table.clone(keyboardMap)

	table.sort(clone, function(a, b): boolean
		local v4 = parseNote(a.NoteId)
		local v5 = parseNote(b.NoteId)

		if v4 and v5 then
			return v4.Midi < v5.Midi
		end

		return tostring(a.NoteId) < tostring(b.NoteId)
	end)
	local v4 = shouldUsePitMode(self) -- inferred equivalent call
	local v5 = {}

	for _, v6 in ipairs(clone) do
		if not v6.IsBlack then
			table.insert(v5, v6)
		end
	end

	local v6 = self.Pedal and 0 or 18
	local v7 = #v5 * 33 + v6 * 2

	local v8 = self.Pedal and 76 or 0
	local v9 = v7 + 24 + v8
	bar:SetAttribute("KeyboardNaturalWidth", v9)

	local function availableWidth() -- 2 equivalent calls inferred from this helper
		local v10 = self.Gui and data.KeyboardInset(self.Gui, v9) or 0
		return (math.max(240, getViewportWidth() - 24 - v10)) -- inferred equivalent call
	end

	bar.Size = UDim2.new(0, math.min(v9, availableWidth()), 0, 184) -- inferred equivalent call

	local keyboardContent = bar:FindFirstChild("KeyboardContent")

	if keyboardContent then
		keyboardContent:Destroy()
	end

	local keyboardScroll = Instance.new("ScrollingFrame")
	keyboardScroll.Name = "KeyboardScroll"
	keyboardScroll.BackgroundTransparency = 1
	keyboardScroll.BorderSizePixel = 0
	keyboardScroll.Position = UDim2.fromOffset(v8 + 12, 8)
	keyboardScroll.Size = UDim2.new(1, -24 - v8, 1, -16)
	keyboardScroll.CanvasSize = UDim2.fromOffset(v7, 0)
	keyboardScroll.ScrollingDirection = Enum.ScrollingDirection.X
	keyboardScroll.ScrollBarThickness = 8
	keyboardScroll.Parent = bar

	if self.Pedal then
		local udim = UDim2.fromOffset(12, keyboardScroll.Position.Y.Offset + 10)
		self.Pedal:BuildControl(bar, udim, UDim2.fromOffset(64, 150))
	end

	local function resize()
		bar.Size = UDim2.fromOffset(math.min(v9, availableWidth()), 184) -- inferred equivalent call
	end

	if self.Gui then
		self.Gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	end

	local keyboardContent2 = Instance.new("Frame")
	keyboardContent2.Name = "KeyboardContent"
	keyboardContent2.BackgroundTransparency = 1
	keyboardContent2.BorderSizePixel = 0
	keyboardContent2.Size = UDim2.new(0, v7, 1, -8)
	keyboardContent2.Position = UDim2.fromOffset(0, 0)
	keyboardContent2.Parent = keyboardScroll

	self.IsKeyboardPianoPointerDown = false
	self.ActiveKeyboardPianoPointerNoteId = nil
	self.NotePads = {}
	self.KeyboardPointerTouch = nil
	self.KeyboardPointerInputType = nil
	self.KeyboardHoverCandidate = nil
	self.KeyboardHoverCandidateFrames = 0

	local v10 = {}
	local v11 = {}
	local v12 = {}

	local function registerKey(noteId: string, p, isBlack: boolean)
		self.NotePads[noteId] = p

		v10[noteId] = { NoteId = noteId, IsBlack = isBlack, Key = p }

		if isBlack then
			table.insert(v12, { NoteId = noteId, Key = p })
		else
			table.insert(v11, { NoteId = noteId, Key = p })
		end

		p.InputBegan:Connect(function(input)
			if isPointerPressInput(input) then -- inferred equivalent call
				pointerStart(self, noteId, input)
			end
		end)
		p.Activated:Connect(function(p2)
			if p2 and p2.UserInputType.Name:match("^Gamepad") then
				if self.TriggerNote then
					self:TriggerNote(noteId)
					return
				end

				local v13 = self.SetPianoConcertMidi and parseNote(noteId)

				if v13 then
					self:SetPianoConcertMidi(v13.Midi)
				end
			end
		end)
	end

	local function showBinding(instance, data2)
		instance:SetAttribute("NoteId", data2.NoteId)
		instance:SetAttribute("RequiresControl", data2.RequiresControl == true)
		instance:SetAttribute("RequiresShift", data2.RequiresShift == true)
		local noteLabel = data2.IsBlack and instance:FindFirstChild("NoteLabel")

		if noteLabel then
			noteLabel.Size = UDim2.new(1, 0, 0, 32)
			noteLabel.Position = UDim2.new(0, 0, 1, -36)
		end

		local keyLabel = data2.RequiresControl and instance:FindFirstChild("KeyLabel")

		if keyLabel then
			local v13 = data2.KeyLabel:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
			keyLabel.RichText = true
			keyLabel.Text = "<u>" .. v13 .. "</u>"
		end
	end

	local count = 0

	for _, v13 in ipairs(clone) do
		if v13.IsBlack then
			continue
		end

		count += 1
		local v14 = v6 + (count - 1) * 33

		local whiteKey = data.MakeWhiteKey(keyboardContent2, v13.KeyLabel, v13.NoteId)
		whiteKey.Size = UDim2.new(0, 33, 0, 150)
		whiteKey.Position = UDim2.new(0, v14, 0, 10)
		whiteKey.ZIndex = 1
		showBinding(whiteKey, v13)

		registerKey(v13.NoteId, whiteKey, false)
	end

	local count2 = 0

	for _, v13 in ipairs(clone) do
		if v13.IsBlack then
			local v14 = v6 + count2 * 33 - 9
			local enharmonicDisplay = getEnharmonicDisplay(v13.NoteId) -- inferred equivalent call

			local blackKey = data.MakeBlackKey(keyboardContent2, v13.KeyLabel, enharmonicDisplay)
			blackKey.Size = UDim2.new(0, 19, 0, 92)
			blackKey.Position = UDim2.new(0, v14, 0, 10)
			blackKey.ZIndex = 5
			showBinding(blackKey, v13)

			registerKey(v13.NoteId, blackKey, true)
		else
			count2 += 1
		end
	end

	local function getGuiPointerPosition(p)
		if p then
			return Vector2.new(p.Position.X, p.Position.Y)
		end

		local mouseLocation = UserInputService:GetMouseLocation()
		local guiInset = GuiService:GetGuiInset()
		return Vector2.new(mouseLocation.X - guiInset.X, mouseLocation.Y - guiInset.Y)
	end

	local function pointInsideContent(vector2: Vector2) -- 3 equivalent calls inferred from this helper
		return rectContains(keyboardScroll.AbsolutePosition, keyboardScroll.AbsoluteSize, vector2) -- inferred equivalent call
	end

	local function getCurrentKeyRect(p: string)
		local v13 = v10[p]

		if v13 and v13.Key then
			return v13.Key.AbsolutePosition, v13.Key.AbsoluteSize
		end

		return nil, nil
	end

	local function findWhiteAtPoint(vector2: Vector2)
		for _, v13 in ipairs(v11) do
			if rectContains(v13.Key.AbsolutePosition, v13.Key.AbsoluteSize, vector2) then -- inferred equivalent call
				return v13.NoteId
			end
		end

		return nil
	end

	local function findBlackAtPoint(vector2: Vector2)
		for _, v13 in ipairs(v12) do
			if rectContains(v13.Key.AbsolutePosition, v13.Key.AbsoluteSize, vector2) then -- inferred equivalent call
				return v13.NoteId
			end
		end

		return nil
	end

	local function resolvePitNoteAtPoint(vector2: Vector2)
		if not pointInsideContent(vector2) then -- inferred equivalent call
			return nil
		end

		return findBlackAtPoint(vector2) or findWhiteAtPoint(vector2) or nil
	end

	local function resolveWindNoteAtPoint(guiPointerPosition: Vector2) -- 1 equivalent call inferred from this helper
		if pointInsideContent(guiPointerPosition) then -- inferred equivalent call
			return findBlackAtPoint(guiPointerPosition) or findWhiteAtPoint(guiPointerPosition)
		end

		return nil
	end

	local function applyPitSmoothResolution(activeKeyboardPianoPointerNoteId: string?) -- 1 equivalent call inferred from this helper
		if not (activeKeyboardPianoPointerNoteId and activeKeyboardPianoPointerNoteId ~= self.ActiveKeyboardPianoPointerNoteId) then
			return
		end

		pointerMove(self, activeKeyboardPianoPointerNoteId) -- inferred equivalent call
	end

	local function applyWindSmoothResolution(activeKeyboardPianoPointerNoteId: string?) -- 1 equivalent call inferred from this helper
		if
			activeKeyboardPianoPointerNoteId
			and activeKeyboardPianoPointerNoteId ~= self.ActiveKeyboardPianoPointerNoteId
		then
			pointerMove(self, activeKeyboardPianoPointerNoteId) -- inferred equivalent call
		end
	end

	local function shouldContinueDragging() -- 1 equivalent call inferred from this helper
		if not self.IsKeyboardPianoPointerDown then
			return false
		end

		if self.KeyboardPointerInputType == Enum.UserInputType.Keyboard then
			return true
		end

		if self.KeyboardPointerInputType == Enum.UserInputType.Touch then
			return self.KeyboardPointerTouch ~= nil
		end

		return isMouseActuallyHeld()
	end

	local function updateDraggedNote(p)
		if shouldContinueDragging() then -- inferred equivalent call
			if self.KeyboardPointerInputType == Enum.UserInputType.Keyboard then
				return
			end

			local guiPointerPosition = getGuiPointerPosition(p or self.KeyboardPointerTouch)

			if not guiPointerPosition then
				return
			end

			if v4 then
				local v13 = pointInsideContent(guiPointerPosition) -- inferred equivalent call
				local v14

				if v13 then
					v14 = findBlackAtPoint(guiPointerPosition) or findWhiteAtPoint(guiPointerPosition) or nil
				end

				if v14 then
					applyPitSmoothResolution(v14) -- inferred equivalent call
				end
			else
				applyWindSmoothResolution(resolveWindNoteAtPoint(guiPointerPosition)) -- inferred equivalent call
			end
		elseif self.IsKeyboardPianoPointerDown then
			pointerStop(self) -- inferred equivalent call
		end
	end

	self.UIConns = self.UIConns or {}
	local uiConns = self.UIConns

	if uiConns then
		table.insert(uiConns, UserInputService.InputChanged:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.Touch and self.KeyboardPointerTouch == input
				or input.UserInputType == Enum.UserInputType.MouseMovement
				and self.KeyboardPointerInputType == Enum.UserInputType.MouseButton1
			then
				updateDraggedNote(input)
			end
		end))

		table.insert(uiConns, UserInputService.InputEnded:Connect(function(input, _)
			if input.UserInputType == Enum.UserInputType.Touch and self.KeyboardPointerTouch == input then
				self.KeyboardPointerTouch = nil
			end

			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				and self.KeyboardPointerInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
				and self.KeyboardPointerTouch == nil
				and self.KeyboardPointerInputType == Enum.UserInputType.Touch
			then
				pointerStop(self) -- inferred equivalent call
			end
		end))

		table.insert(uiConns, UserInputService.WindowFocusReleased:Connect(function()
			pointerStop(self) -- inferred equivalent call
		end))

		table.insert(uiConns, RunService.RenderStepped:Connect(function()
			updateDraggedNote()
		end))
	end
end

return KeyboardPiano