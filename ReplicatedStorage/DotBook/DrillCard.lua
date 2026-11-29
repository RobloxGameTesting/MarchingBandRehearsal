local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Field = require(script.Parent.Field)

local DrillCard = {}
DrillCard.__index = DrillCard

local color = Color3.fromRGB(249, 246, 234)
local color2 = Color3.fromRGB(37, 38, 33)
local color3 = Color3.fromRGB(147, 145, 131)
local color4 = Color3.fromRGB(234, 232, 218)
local v = { "Set", "Counts", "Side 1-Side 2", "Front-Back" }

local function box(p, p2, p3, p4, p5) -- 8 equivalent calls inferred from this helper
	p.Position = UDim2.fromOffset(p2, p3)
	p.Size = UDim2.fromOffset(p4, p5)
end

local function frame(parent, name, color5) -- 8 equivalent calls inferred from this helper
	local frame2 = Instance.new("Frame")
	frame2.Name = name
	frame2.BorderSizePixel = 0
	frame2.BackgroundColor3 = color5
	frame2.Parent = parent
	return frame2
end

local function printText(parent, name, text, textSize, p)
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = name
	textLabel.BackgroundTransparency = 1
	local font

	if p then
		font = Enum.Font.SourceSansBold
	else
		font = Enum.Font.SourceSans
	end

	textLabel.Font = font
	textLabel.TextSize = textSize
	textLabel.TextColor3 = color2
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.Text = text
	textLabel.Parent = parent
	return textLabel
end

local function printedField(parent, text, labelWidth)
	local name = text .. "Label"
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = name
	textLabel.BackgroundTransparency = 1
	textLabel.Font = Enum.Font.SourceSansBold
	textLabel.TextSize = 14
	textLabel.TextColor3 = color2
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.Text = text
	textLabel.Parent = parent

	return {
		labelWidth = labelWidth,
		label = textLabel,
		line = frame(parent, text .. "Rule", color3) -- inferred equivalent call
	}
end

function DrillCard.new(parent, onActivated)
	local object = setmetatable({}, DrillCard)
	local dotBookDrillCard = Instance.new("ScreenGui")
	dotBookDrillCard.Name = "DotBookDrillCard"
	dotBookDrillCard.ResetOnSpawn = false
	dotBookDrillCard.DisplayOrder = 41
	dotBookDrillCard.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	dotBookDrillCard.Enabled = false
	dotBookDrillCard.Parent = parent
	object.gui = dotBookDrillCard
	local frame2 = frame(dotBookDrillCard, "Shadow", color2) -- inferred equivalent call
	frame2.BackgroundTransparency = 0.76
	local parent2 = frame(dotBookDrillCard, "Paper", color) -- inferred equivalent call
	parent2.Active = true
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color3
	uiStroke.Thickness = 1
	uiStroke.Parent = parent2
	local close = Instance.new("TextButton")
	close.Name = "Close"
	close.Text = "×"
	close.TextSize = 25
	close.TextColor3 = color2
	close.Font = Enum.Font.SourceSans
	close.BackgroundTransparency = 1
	close.Parent = parent2
	close.Activated:Connect(onActivated)
	local performerLabel = Instance.new("TextLabel")
	performerLabel.Name = "PerformerLabel"
	performerLabel.BackgroundTransparency = 1
	performerLabel.Font = Enum.Font.SourceSansBold
	performerLabel.TextSize = 14
	performerLabel.TextColor3 = color2
	performerLabel.TextXAlignment = Enum.TextXAlignment.Left
	performerLabel.Text = "Performer"
	performerLabel.Parent = parent2

	local v2 = {
		labelWidth = 58,
		label = performerLabel,
		line = frame(parent2, "PerformerRule", color3) -- inferred equivalent call
	}
	local symbolLabel = Instance.new("TextLabel")
	symbolLabel.Name = "SymbolLabel"
	symbolLabel.BackgroundTransparency = 1
	symbolLabel.Font = Enum.Font.SourceSansBold
	symbolLabel.TextSize = 14
	symbolLabel.TextColor3 = color2
	symbolLabel.TextXAlignment = Enum.TextXAlignment.Left
	symbolLabel.Text = "Symbol"
	symbolLabel.Parent = parent2

	local v3 = {
		labelWidth = 44,
		label = symbolLabel,
		line = frame(parent2, "SymbolRule", color3) -- inferred equivalent call
	}
	local labelLabel = Instance.new("TextLabel")
	labelLabel.Name = "LabelLabel"
	labelLabel.BackgroundTransparency = 1
	labelLabel.Font = Enum.Font.SourceSansBold
	labelLabel.TextSize = 14
	labelLabel.TextColor3 = color2
	labelLabel.TextXAlignment = Enum.TextXAlignment.Left
	labelLabel.Text = "Label"
	labelLabel.Parent = parent2

	local v4 = {
		v2,
		v3,
		{
			labelWidth = 34,
			label = labelLabel,
			line = frame(parent2, "LabelRule", color3) -- inferred equivalent call
		}
	}
	local parent3 = frame(parent2, "Columns", color4) -- inferred equivalent call
	parent3.Active = true
	local v5 = {}

	for k, text in v do
		local name = "Column" .. k
		local textLabel = Instance.new("TextLabel")
		textLabel.Name = name
		textLabel.BackgroundTransparency = 1
		textLabel.Font = Enum.Font.SourceSansBold
		textLabel.TextSize = 13
		textLabel.TextColor3 = color2
		textLabel.TextXAlignment = Enum.TextXAlignment.Left
		textLabel.Text = text
		textLabel.Parent = parent3

		v5[k] = textLabel
	end

	local hashes = Instance.new("TextLabel")
	hashes.Name = "Hashes"
	hashes.BackgroundTransparency = 1
	hashes.Font = Enum.Font.SourceSans
	hashes.TextSize = 13
	hashes.TextColor3 = color2
	hashes.TextXAlignment = Enum.TextXAlignment.Left
	hashes.Text = ""
	hashes.Parent = parent3

	object.hashes = hashes
	object.hashes.TextXAlignment = Enum.TextXAlignment.Right
	local sets = Instance.new("ScrollingFrame")
	sets.Name = "Sets"
	sets.BackgroundTransparency = 1
	sets.BorderSizePixel = 0
	sets.ScrollBarThickness = 4
	sets.ScrollBarImageColor3 = color3
	sets.ScrollingDirection = Enum.ScrollingDirection.Y
	sets.CanvasSize = UDim2.fromOffset(0, 0)
	sets.ClipsDescendants = true
	sets.Parent = parent2
	object.body = sets
	object.rows = {}

	local absoluteSize = nil
	local v6 = nil
	local v7 = nil
	local vector2 = nil
	local v8 = nil
	local v9 = nil
	local v10 = nil
	local function move(p, p2)
		vector2 = Vector2.new(
			math.clamp(math.round(p), 4, (math.max(4, absoluteSize.X - v6 - 4))),
			(math.clamp(math.round(p2), 4, (math.max(4, absoluteSize.Y - v7 - 4))))
		)
		parent2.Position = UDim2.fromOffset(vector2.X, vector2.Y)
		frame2.Position = UDim2.fromOffset(vector2.X + 2, vector2.Y + 3)
	end
	local function layout()
		absoluteSize = dotBookDrillCard.AbsoluteSize

		if absoluteSize.X < 64 or absoluteSize.Y < 120 then
			return
		end

		local v11 = math.min(absoluteSize.X, absoluteSize.Y) < 540
			or UserInputService.PreferredInput == Enum.PreferredInput.Touch

		if v11 then
			local v12 = absoluteSize.X > absoluteSize.Y and 0.52 or 0.86
			v6 = math.min(358, (math.floor(absoluteSize.X * v12)))
			v7 = math.min(218, math.max(156, (math.floor(absoluteSize.Y * 0.49))), absoluteSize.Y - 8)
		else
			v6 = math.min(456, absoluteSize.X - 20)
			v7 = math.min(268, (math.floor(absoluteSize.Y * 0.48)))
		end

		parent2.Size = UDim2.fromOffset(v6, v7)
		frame2.Size = parent2.Size
		local v12

		if vector2 then
			v12 = vector2.X
		else
			v12 = absoluteSize.X - v6 - 14
		end

		move(v12, not vector2 and 14 or vector2.Y)
		local v13 = v11 and 8 or 12
		local v14 = v11 and 6 or 12
		local v15 = v11 and 31 or 35
		box(close, v6 - 37, 0, 36, v15) -- inferred equivalent call
		local v16 = v6 - v13 - 39 - v14 * 2
		local v17 = math.floor(v16 * 0.28)
		local v18 = v13

		for k, v19 in v4 do
			local v20

			if k == 1 then
				v20 = v16 - v17 * 2
			else
				v20 = v17
			end

			box(v19.label, v18, 0, v19.labelWidth, v15) -- inferred equivalent call
			box(v19.line, v18 + v19.labelWidth, v15 - 7, math.max(0, v20 - v19.labelWidth), 1) -- inferred equivalent call
			v18 += v20 + v14
		end

		local v19 = v6 - v13 * 2
		local v20 = v15 + 21
		box(parent3, v13, v15, v19, 21) -- inferred equivalent call
		object.bodyHeight = math.max(1, v7 - v20 - 16)
		box(sets, v13, v20, v19, object.bodyHeight) -- inferred equivalent call
		local v21 = v11 and 62 or 68
		local v22 = v21 + math.floor((v19 - v21 - 6) * 0.44)
		object.columns = {
			3,
			26,
			v21,
			v22,
			v19 - 5
		}

		for k, v23 in v5 do
			box(v23, object.columns[k], 0, object.columns[k + 1] - object.columns[k] - 2, 21) -- inferred equivalent call
		end

		local v23 = object.columns[5] - v22
		object.compactHashes = v23 < 160
		box(object.hashes, v22 + 65, 0, math.max(1, v23 - 65), 21) -- inferred equivalent call
		object.rowHeight = v6 >= 450 and 20 or v6 >= 310 and 34 or 46
		object:renderRows(true)
	end

	local inputBeganConnection = UserInputService.InputBegan:Connect(function(input)
		local userInputType = input.UserInputType

		if userInputType ~= Enum.UserInputType.MouseButton1 and userInputType ~= Enum.UserInputType.Touch then
			return
		end

		if v8 or not dotBookDrillCard.Enabled or not vector2 or GuiService.MenuIsOpen then
			return
		end

		local position = input.Position
		local absolutePosition = parent2.AbsolutePosition

		if
			position.X < absolutePosition.X
			or position.X > absolutePosition.X + v6
			or position.Y < absolutePosition.Y
			or position.Y > absolutePosition.Y + v7
		then
			return
		end

		for _, button in parent:GetGuiObjectsAtPosition(position.X, position.Y) do
			if button == parent2 or button:IsDescendantOf(parent2) then
				if button:IsA("GuiButton") then
					break
				end

				if sets.ScrollingEnabled and (button == sets or button:IsDescendantOf(sets)) then
					local v11 = sets.AbsolutePosition.X + sets.AbsoluteSize.X

					if userInputType == Enum.UserInputType.Touch or position.X >= v11 - sets.ScrollBarThickness then
						break
					end
				end

				v8 = input
				v9 = vector2
				v10 = position
				break
			elseif button.Active then
				break
			end
		end
	end)
	local inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
		if not (v8 and dotBookDrillCard.Enabled) then
			return
		end

		if
			input == v8
			or v8.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseMovement
		then
			local v11 = input.Position - v10
			move(v9.X + v11.X, v9.Y + v11.Y)
		end
	end)
	local inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
		if
			v8
			and (input == v8 or input.UserInputType == Enum.UserInputType.MouseButton1 and v8.UserInputType == Enum.UserInputType.MouseButton1)
		then
			v8 = nil
		end
	end)
	local windowFocusReleasedConnection = UserInputService.WindowFocusReleased:Connect(function()
		v8 = nil
	end)
	local preferredInputChangedConnection = UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(layout)
	dotBookDrillCard:GetPropertyChangedSignal("Enabled"):Connect(function()
		v8 = nil
	end)
	dotBookDrillCard.Destroying:Once(function()
		inputBeganConnection:Disconnect()
		inputChangedConnection:Disconnect()
		inputEndedConnection:Disconnect()
		windowFocusReleasedConnection:Disconnect()
		preferredInputChangedConnection:Disconnect()
	end)
	sets:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		object:renderRows()
	end)
	dotBookDrillCard:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	layout()
	return object
end

function DrillCard:renderRows(p)
	if not self.rowHeight then
		return
	end

	local v2 = self.sets and self.sets[1].dot and #self.sets or 0
	local v3 = v2 * self.rowHeight
	self.body.ScrollingEnabled = self.bodyHeight < v3
	self.body.CanvasSize = UDim2.fromOffset(0, v3)
	local firstRow = math.max(1, math.floor(self.body.CanvasPosition.Y / self.rowHeight) + 1)

	if not p and firstRow == self.firstRow then
		return
	end

	self.firstRow = firstRow

	if p then
		local v4 = self.hashMode == "college"
		self.hashes.Text = self.compactHashes and (v4 and "NCAA" or "HS")
			or v4 and "College hashes"
			or "High school hashes"
	end

	local v4 = math.max(0, (math.min(v2 - firstRow + 1, math.ceil(self.bodyHeight / self.rowHeight) + 1)))

	for i = 1, math.max(v4, #self.rows) do
		local v5 = self.rows[i]

		if v4 < i then
			v5.frame.Visible = false
		else
			if not v5 then
				v5 = { frame = 0, cells = 0 }
				v5.frame = frame(self.body, "SetRow", color4) -- inferred equivalent call
				v5.cells = {}

				for j = 1, 4 do
					local frame2 = v5.frame
					local name = "Cell" .. j
					local textLabel = Instance.new("TextLabel")
					textLabel.Name = name
					textLabel.BackgroundTransparency = 1
					textLabel.Font = Enum.Font.SourceSans
					textLabel.TextSize = 14
					textLabel.TextColor3 = color2
					textLabel.TextXAlignment = Enum.TextXAlignment.Left
					textLabel.Text = ""
					textLabel.Parent = frame2

					textLabel.TextWrapped = true
					v5.cells[j] = textLabel
				end

				self.rows[i] = v5
			end

			local v6 = firstRow + i - 1
			local set = self.sets[v6]
			local coordinateColumns, v7 = Field.coordinateColumns(set.dot, self.hashMode, true)
			v5.frame.Visible = true
			v5.frame.BackgroundTransparency = v6 % 2 == 0 and 0.4 or 1
			v5.frame.Position = UDim2.fromOffset(0, (v6 - 1) * self.rowHeight)
			v5.frame.Size = UDim2.new(1, -4, 0, self.rowHeight)

			for k, text in { tostring(v6), tostring(set.counts), coordinateColumns, v7 } do
				local column = self.columns[k]
				box(v5.cells[k], column, 0, self.columns[k + 1] - column - 2, self.rowHeight) -- inferred equivalent call
				v5.cells[k].Text = text
			end
		end
	end
end

function DrillCard:update(enabled, slot, sets, edit, hashMode)
	self.gui.Enabled = enabled

	if not enabled or self.slot == slot and self.sets == sets and self.edit == edit and self.hashMode == hashMode then
		return
	end

	local v2 = self.slot ~= slot
	self.slot = slot
	self.sets = sets
	self.edit = edit
	self.hashMode = hashMode

	if v2 then
		self.body.CanvasPosition = Vector2.zero
	end

	self:renderRows(true)
end

return DrillCard