local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RehearsalUI = require(ReplicatedStorage.Modules.RehearsalUI)
local UserInputService = game:GetService("UserInputService")

local Panel = {}
Panel.__index = Panel

local function clearFrame(parent, name) -- 2 equivalent calls inferred from this helper
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Parent = parent
	return frame
end

local function atom(parent, p, name) -- 14 equivalent calls inferred from this helper
	local kit = RehearsalUI.Kit(p)
	kit.Name = name
	kit.Parent = parent
	return kit
end

local function button(parent, p, name, text, callback) -- 18 equivalent calls inferred from this helper
	local kit = atom(parent, p, name) -- inferred equivalent call
	kit.Text = text
	RehearsalUI.BindButtonFeedback(kit)
	kit.Activated:Connect(function()
		if kit.Interactable then
			callback()
		end
	end)
	return kit
end

local function enable(instance, buttonOutlineEnabled) -- 9 equivalent calls inferred from this helper
	instance.Interactable = buttonOutlineEnabled
	instance.Selectable = buttonOutlineEnabled
	instance.TextTransparency = buttonOutlineEnabled and 0 or 0.55
	instance:SetAttribute("ButtonOutlineEnabled", buttonOutlineEnabled)
end

local function box(p, p2, p3, p4, p5)
	p.Position = UDim2.fromOffset(math.round(p2), (math.round(p3)))
	p.Size = UDim2.fromOffset(math.round(p4), (math.round(p5)))
end

function Panel.new(parent, data)
	local object = setmetatable({}, Panel)
	local dotBookGui = Instance.new("ScreenGui")
	dotBookGui.Name = "DotBookGui"
	dotBookGui.ResetOnSpawn = false
	dotBookGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	dotBookGui.Parent = parent
	object.gui = dotBookGui
	local parent2 = clearFrame(dotBookGui, "Book") -- inferred equivalent call
	parent2.AnchorPoint = Vector2.new(0.5, 0.5)
	parent2.Position = UDim2.fromScale(0.5, 0.5)
	parent2.Visible = false
	parent2.Active = true
	local parent3 = atom(parent2, "Header", "Header") -- inferred equivalent call
	parent3.Icon.Visible = false
	parent3.Title.Position = UDim2.fromOffset(12, 0)
	parent3.Title.Text = "Dot book"
	parent3.Close.Activated:Connect(data.close)
	RehearsalUI.BindButtonFeedback(parent3.Close)
	local function fn()
		data.zoomBy(2 / 3)
	end

	local v = button(parent3, "Button", "ZoomOut", "−", fn) -- inferred equivalent call
	local v2 = button(parent3, "Button", "FitChart", "Fit", data.fitChart) -- inferred equivalent call
	local function fn2()
		data.zoomBy(1.5)
	end

	local v3 = button(parent3, "Button", "ZoomIn", "+", fn2) -- inferred equivalent call
	local kit = atom(parent3, "Caption", "GridHint") -- inferred equivalent call
	kit.TextXAlignment = Enum.TextXAlignment.Right
	local function updateGestureHint() -- 1 equivalent call inferred from this helper
		kit.Text = UserInputService.PreferredInput == Enum.PreferredInput.Touch
			and "Pinch to zoom - Two fingers to pan"
			or "Scroll to zoom - Right-drag to pan"
	end
	local preferredInputChangedConnection = UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(updateGestureHint)
	dotBookGui.Destroying:Once(function()
		preferredInputChangedConnection:Disconnect()
	end)
	updateGestureHint() -- inferred equivalent call
	local controls = Instance.new("ScrollingFrame")
	controls.Name = "Controls"
	controls.BackgroundTransparency = 1
	controls.BorderSizePixel = 0
	controls.ScrollBarThickness = 2
	controls.ScrollingDirection = Enum.ScrollingDirection.Y
	controls.Parent = parent2
	local parent4 = atom(controls, "Tile", "Sheet") -- inferred equivalent call
	local kit2 = atom(parent4, "Caption", "SheetLabel") -- inferred equivalent call
	kit2.Text = "Drill sheet"
	local v4 = {}

	for i = 1, 5 do
		local name = "Sheet" .. i
		local text = tostring(i)
		local function fn3()
			data.switchSlot(i)
		end

		v4[i] = button(parent4, "Tab", name, text, fn3) -- inferred equivalent call
	end

	local v5 = button(parent4, "ButtonPositive", "Save", "Save", data.saveSheet) -- inferred equivalent call
	local v6 = button(controls, "Button", "ViewDrillSheet", "View as Drill Sheet", data.viewDrillSheet) -- inferred equivalent call
	v6.InteractionOutline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	local flag = false
	local v7 = nil
	local function fn3()
		if flag then
			flag = false
			data.clearSheet()
		else
			flag = true
			v7.Text = "Confirm"
			RehearsalUI.Variant(v7, "Danger")
		end
	end

	v7 = button(parent4, "Button", "ClearAll", "Clear All", fn3) -- inferred equivalent call

	local function fn4()
		if object.state.hasConflict then
			data.useSaved()
		else
			data.retryLoad()
		end
	end

	local v8 = button(parent4, "ButtonSubtle", "Recover", "Retry", fn4) -- inferred equivalent call
	local parent5 = atom(controls, "Tile", "Sets") -- inferred equivalent call
	local kit3 = atom(parent5, "Label", "SetNumber") -- inferred equivalent call

	local function fn5()
		data.select(-1)
	end

	local v9 = button(parent5, "Button", "Previous", "‹", fn5) -- inferred equivalent call

	local function fn6()
		data.select(1)
	end

	local v10 = button(parent5, "Button", "Next", "›", fn6) -- inferred equivalent call
	local kit4 = atom(parent5, "Caption", "CountsLabel") -- inferred equivalent call
	kit4.Text = "Counts"
	local kit5 = atom(parent5, "TextField", "Counts") -- inferred equivalent call
	kit5.ClearTextOnFocus = true
	kit5.MultiLine = false
	kit5.PlaceholderText = "1-128"
	local currentSet = nil
	local text2 = nil
	kit5.Focused:Connect(function()
		currentSet = object.state.currentSet
		text2 = tostring(currentSet.counts)
	end)
	local function readCounts() -- 1 equivalent call inferred from this helper
		if not currentSet then
			return
		end

		local text = kit5.Text

		if text == "" then
			text2 = ""
		elseif text:match("^%d+$") and data.setCounts(currentSet, (tonumber(text))) then
			text2 = text
		else
			kit5.Text = text2
		end
	end
	kit5:GetPropertyChangedSignal("Text"):Connect(readCounts)
	kit5.FocusLost:Connect(function()
		readCounts() -- inferred equivalent call
		currentSet = nil

		if object.state then
			kit5.Text = tostring(object.state.currentSet.counts)
		end
	end)
	local kit6 = atom(parent5, "Caption", "HashesLabel") -- inferred equivalent call
	kit6.Text = "Hashes"
	local v11 = button(parent5, "Button", "HashMode", "High school", data.toggleHashes) -- inferred equivalent call
	local v12 = button(parent5, "Button", "AddSet", "+ Set", data.add) -- inferred equivalent call
	local v13 = button(parent5, "Button", "RemoveSet", "Remove", data.remove) -- inferred equivalent call
	local v14 = button(controls, "Button", "PlaceDots", "Manually place dots", data.placeDots) -- inferred equivalent call
	v14.InteractionOutline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	local parent6 = atom(controls, "Tile", "Nudge") -- inferred equivalent call
	local kit7 = atom(parent6, "Caption", "NudgeLabel") -- inferred equivalent call
	kit7.Text = "Step size"
	local v15 = button(parent6, "Button", "StepSize", "0.1 step", data.toggleStepSize) -- inferred equivalent call
	local v16 = {}

	for k, v17 in {
		{ "←", -1, 0 },
		{ "→", 1, 0 },
		{ "↑", 0, 1 },
		{ "↓", 0, -1 }
	} do
		local name = "Nudge" .. k
		local text = v17[1]
		local function fn7()
			data.nudge(v17[2], v17[3])
		end

		v16[k] = button(parent6, "Button", name, text, fn7) -- inferred equivalent call
	end

	object.chartHost = clearFrame(parent2, "ChartHost") -- inferred equivalent call
	local parent7 = atom(parent2, "Tile", "CoordinateRow") -- inferred equivalent call
	local kit8 = atom(parent7, "Caption", "Coordinate") -- inferred equivalent call
	kit8.TextWrapped = true
	kit8.Position = UDim2.fromOffset(8, 0)
	kit8.Size = UDim2.new(1, -16, 1, 0)
	local v17 = button(parent2, "ButtonPositive", "ToggleDots", "View Dots", data.toggleDots) -- inferred equivalent call
	local v18 = button(dotBookGui, "Button", "FinishPlacement", "Done", data.finishPlacement) -- inferred equivalent call
	v18.AnchorPoint = Vector2.new(0.5, 1)
	v18.Position = UDim2.new(0.5, 0, 1, -74)
	v18.Size = UDim2.fromOffset(84, 36)
	v18.Visible = false
	local function layout()
		local absoluteSize = dotBookGui.AbsoluteSize

		if absoluteSize.X < 100 or absoluteSize.Y < 100 then
			return
		end

		local v19

		if absoluteSize.X < 540 then
			v19 = absoluteSize.Y > absoluteSize.X
		else
			v19 = false
		end

		local v20 = math.min(752, (math.floor(absoluteSize.X * (v19 and 0.93 or 0.78))))

		local v21 = math.min(math.floor(absoluteSize.Y * (v19 and 0.77 or 0.81)), v19 and 470 or 354)
		local v22

		if v19 then
			v22 = v20
		else
			v22 = math.clamp(math.floor(v20 * 0.25), 158, 186)
		end

		local v23

		if v19 then
			v23 = v20
		else
			v23 = v20 - v22 - 4
		end

		local v24

		if v19 then
			v24 = math.min(math.floor(v20 / 1.9) + 20, (math.floor(v21 * 0.44)))
		else
			v24 = v21 - 80
		end

		parent2.Size = UDim2.fromOffset(v20, v21)
		local parent8 = parent3
		parent8.Position = UDim2.fromOffset(0, 0)
		parent8.Size = UDim2.fromOffset(math.round(v20), 34)

		parent3.Close.Size = UDim2.fromOffset(34, 34)
		local v25 = v20 - 156
		local v26 = v
		v26.Position = UDim2.fromOffset(math.round(v25), 2)
		v26.Size = UDim2.fromOffset(32, 30)

		local v27 = v2
		local v28 = v25 + 36
		v27.Position = UDim2.fromOffset(math.round(v28), 2)
		v27.Size = UDim2.fromOffset(46, 30)

		local v29 = v3
		local v30 = v25 + 86
		v29.Position = UDim2.fromOffset(math.round(v30), 2)
		v29.Size = UDim2.fromOffset(32, 30)

		parent3.Title.Size = UDim2.fromOffset(76, 34)
		kit.Visible = v25 >= 305
		local v31 = kit
		local v32 = math.max(1, v25 - 95)
		v31.Position = UDim2.fromOffset(87, 0)
		v31.Size = UDim2.fromOffset(math.round(v32), 34)

		local v49 = v19 and 0 or v22 + 4
		local chartHost = object.chartHost
		chartHost.Position = UDim2.fromOffset(math.round(v49), 38)
		chartHost.Size = UDim2.fromOffset(math.round(v23), (math.round(v24)))

		local parent9 = parent7
		local v51 = v24 + 42
		local v52 = v23 - 96 - 4
		parent9.Position = UDim2.fromOffset(math.round(v49), (math.round(v51)))
		parent9.Size = UDim2.fromOffset(math.round(v52), 34)

		local v53 = v17
		local v54 = v49 + v23 - 96
		local v55 = v24 + 42
		v53.Position = UDim2.fromOffset(math.round(v54), (math.round(v55)))
		v53.Size = UDim2.fromOffset(96, 34)

		local v56 = not v19 and 38 or v24 + 80
		local parent10 = controls
		local v58 = v21 - v56
		parent10.Position = UDim2.fromOffset(0, (math.round(v56)))
		parent10.Size = UDim2.fromOffset(math.round(v22), (math.round(v58)))

		local v59 = v22 - 3
		local v60 = v59 - 12
		local parent11 = parent4
		parent11.Position = UDim2.fromOffset(0, 0)
		parent11.Size = UDim2.fromOffset(math.round(v59), 91)

		local v62 = kit2
		v62.Position = UDim2.fromOffset(6, 1)
		v62.Size = UDim2.fromOffset(math.round(v60), 19)

		local v63 = (v60 - 16) / 5

		for k, v64 in v4 do
			local v65 = 6 + (k - 1) * (v63 + 4)
			v64.Position = UDim2.fromOffset(math.round(v65), 22)
			v64.Size = UDim2.fromOffset(math.round(v63), 28)
		end

		local v64 = (v60 - 4) / 2
		local v65 = v5
		v65.Position = UDim2.fromOffset(6, 54)
		v65.Size = UDim2.fromOffset(math.round(v64), 31)

		local v66 = v7
		local v67 = v64 + 6 + 4
		v66.Position = UDim2.fromOffset(math.round(v67), 54)
		v66.Size = UDim2.fromOffset(math.round(v64), 31)

		local v68 = v8
		local v69 = v64 + 6 + 4
		v68.Position = UDim2.fromOffset(math.round(v69), 54)
		v68.Size = UDim2.fromOffset(math.round(v64), 31)

		local v70 = v6
		v70.Position = UDim2.fromOffset(0, 95)
		v70.Size = UDim2.fromOffset(math.round(v59), 30)

		local parent12 = parent5
		parent12.Position = UDim2.fromOffset(0, 129)
		parent12.Size = UDim2.fromOffset(math.round(v59), 127)

		local v72 = kit3
		local v73 = v59 - 82
		v72.Position = UDim2.fromOffset(6, 3)
		v72.Size = UDim2.fromOffset(math.round(v73), 26)

		local v74 = v9
		local v75 = v59 - 70
		v74.Position = UDim2.fromOffset(math.round(v75), 3)
		v74.Size = UDim2.fromOffset(30, 26)

		local v76 = v10
		local v77 = v59 - 36
		v76.Position = UDim2.fromOffset(math.round(v77), 3)
		v76.Size = UDim2.fromOffset(30, 26)

		local v78 = kit4
		v78.Position = UDim2.fromOffset(6, 33)
		v78.Size = UDim2.fromOffset(46, 26)

		local v79 = kit5
		local v80 = v59 - 61
		v79.Position = UDim2.fromOffset(55, 33)
		v79.Size = UDim2.fromOffset(math.round(v80), 26)

		local v81 = kit6
		v81.Position = UDim2.fromOffset(6, 63)
		v81.Size = UDim2.fromOffset(46, 26)

		local v82 = v11
		local v83 = v59 - 61
		v82.Position = UDim2.fromOffset(55, 63)
		v82.Size = UDim2.fromOffset(math.round(v83), 26)

		local v84 = v12
		v84.Position = UDim2.fromOffset(6, 93)
		v84.Size = UDim2.fromOffset(math.round(v64), 28)

		local v85 = v13
		local v86 = v64 + 10
		v85.Position = UDim2.fromOffset(math.round(v86), 93)
		v85.Size = UDim2.fromOffset(math.round(v64), 28)

		local v87 = v14
		v87.Position = UDim2.fromOffset(0, 260)
		v87.Size = UDim2.fromOffset(math.round(v59), 30)

		local parent13 = parent6
		parent13.Position = UDim2.fromOffset(0, 294)
		parent13.Size = UDim2.fromOffset(math.round(v59), 56)

		local v89 = kit7
		local v90 = v60 - 71
		v89.Position = UDim2.fromOffset(6, 1)
		v89.Size = UDim2.fromOffset(math.round(v90), 19)

		local v91 = v15
		local v92 = v59 - 71
		v91.Position = UDim2.fromOffset(math.round(v92), 1)
		v91.Size = UDim2.fromOffset(65, 19)

		for k, v93 in v16 do
			local v94 = (v60 - 12) / 4
			local v95 = 6 + (k - 1) * (v94 + 4)
			v93.Position = UDim2.fromOffset(math.round(v95), 22)
			v93.Size = UDim2.fromOffset(math.round(v94), 28)
		end

		controls.CanvasSize = UDim2.fromOffset(0, 350)
	end
	dotBookGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	layout()
	function object:update(state)
		self.state = state
		parent2.Visible = state.editorOpen
		dotBookGui.DisplayOrder = state.editorOpen and 10001 or 40
		v18.Visible = state.placing
		v15.Text = state.stepSize == 1 and "1 step" or "0.1 step"
		v17.Text = state.dotsVisible and "Stop Viewing" or "View Dots"
		RehearsalUI.Variant(v17, state.dotsVisible and "Subtle" or "Positive")

		for k, v19 in v4 do
			local v20 = state.slots[k].sets[1].dot ~= nil
			RehearsalUI.Variant(v19, k == state.slot and "Selected" or v20 and "Subtle" or "Neutral")
		end

		v8.Visible = state.hasConflict or state.canRetryLoad or false
		local text = (not state.saveStatus or state.saveStatus == "") and "Empty" or state.saveStatus

		if not v8.Visible then
			text = "Drill sheet - " .. text
		end

		kit2.Text = text
		flag = false
		v7.Text = "Clear All"
		RehearsalUI.Variant(v7, "Neutral")
		v7.Visible = not v8.Visible
		enable(v7, state.canClear == true) -- inferred equivalent call
		v8.Text = state.hasConflict and "Load saved" or "Retry load"
		v5.Text = state.hasConflict and "Save mine" or "Save"
		enable(v5, state.canSave == true) -- inferred equivalent call
		kit3.Text = string.format("Set %d / %d", state.index, state.total)
		local textEditable = state.editorOpen

		if textEditable then
			textEditable = state.index > 1 and state.hasDot
		end

		if currentSet and (not textEditable or currentSet ~= state.currentSet) then
			currentSet = nil
			kit5:ReleaseFocus()
		end

		kit5.TextEditable = textEditable
		enable(kit5, textEditable) -- inferred equivalent call

		if not currentSet then
			kit5.Text = tostring(state.currentSet.counts)
		end

		v11.Text = state.hashMode == "college" and "College" or "High school"
		v13.Text = state.total == 1 and "Clear" or "Remove"
		enable(v9, state.index > 1) -- inferred equivalent call
		enable(v10, state.index < state.total) -- inferred equivalent call
		enable(v12, state.hasDot and state.canAdd ~= false) -- inferred equivalent call
		enable(v14, state.canAdd) -- inferred equivalent call
		enable(v13, state.total > 1 or state.hasDot) -- inferred equivalent call

		for _, v19 in v16 do
			enable(v19, state.hasDot) -- inferred equivalent call
		end

		kit8.Text = state.coordinates or "Tap the field to place your dot"
	end
	return object
end

function Panel:destroy()
	self.state = nil
	self.gui:Destroy()
end
return Panel