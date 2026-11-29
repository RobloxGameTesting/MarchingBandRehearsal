local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local TagStyle = require(script.Parent:WaitForChild("TagStyle"))

local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local Dropdown = {}
Dropdown.__index = Dropdown

function Dropdown.new(button, p)
	local object = setmetatable({}, Dropdown)
	object._Button = button
	object._Label = button:FindFirstChild("Label")
	object._Chevron = button:FindFirstChild("Chevron")
	object._Options = button:WaitForChild("Options")
	object._Template = object._Options:WaitForChild("Template")
	object._Default = p or button:GetAttribute("Placeholder") or "Select"
	object._Selected = nil
	object._Opened = false
	object._Entries = {}
	object._Rows = {}
	object._refTextColor = object._Label and object._Label.TextColor3 or Color3.fromRGB(245, 245, 245)
	object._ChangedBind = Instance.new("BindableEvent")
	object.Changed = object._ChangedBind.Event

	object._Template.Visible = false
	object._Options.Visible = false
	object._Options.AutomaticCanvasSize = Enum.AutomaticSize.None

	object._Connections = {
		button.Activated:Connect(function()
			object:Show(not object._Opened)
		end),
		UserInputService.InputBegan:Connect(function(input)
			if
				not object._Opened
				or input.UserInputType ~= Enum.UserInputType.MouseButton1
				and input.UserInputType ~= Enum.UserInputType.Touch
			then
				return
			end

			for _, v in PlayerGui:GetGuiObjectsAtPosition(input.Position.X, input.Position.Y) do
				if v == button or v:IsDescendantOf(button) then
					return
				end
			end

			object:Show(false)
		end)
	}

	object:_updateLabel()
	return object
end

function Dropdown:_rowHeight()
	local v = self._Template.Size.Y.Offset

	if not (v > 0) then
		v = self._Button.AbsoluteSize.Y
	end

	return (math.max(v, UserInputService.TouchEnabled and 40 or 28))
end

function Dropdown:_place(p)
	local uiPadding = self._Button:FindFirstChildOfClass("UIPadding")
	local v, v2, v3, v4

	if uiPadding then
		v = uiPadding.PaddingLeft.Scale
		v2 = uiPadding.PaddingRight.Scale
		v3 = uiPadding.PaddingTop.Scale
		v4 = uiPadding.PaddingBottom.Scale
	else
		v = 0
		v2 = 0
		v3 = 0
		v4 = 0
	end

	local v5 = 1 - v - v2
	local v6 = 1 - v3 - v4
	local options = self._Options

	if self._Button:GetAttribute("OpenUp") then
		options.AnchorPoint = Vector2.new(0, 1)
		options.Position = UDim2.new(-v / v5, 0, -v3 / v6, -4)
	else
		options.AnchorPoint = Vector2.zero
		options.Position = UDim2.new(-v / v5, 0, v4 / v6 + 1, 4)
	end

	return UDim2.new(1 / v5, 0, 0, p)
end

function Dropdown:_refreshRows()
	local rowHeight = self:_rowHeight()

	for k, row in self._Rows do
		row.Size = UDim2.new(1, 0, 0, rowHeight)
		row.BackgroundTransparency = (k == self._Selected or k.Key == self:GetKey()) and 0.85 or 1
	end
end

function Dropdown:SetOptions(entries)
	for _, row in self._Rows do
		row:Destroy()
	end

	table.clear(self._Rows)
	self._Entries = entries

	for i, entry in ipairs(entries) do
		local clone = self._Template:Clone()
		clone.Name = entry.Key == "" and "NoOption" or entry.Key
		clone.LayoutOrder = i
		clone.BackgroundColor3 = Color3.new(1, 1, 1)
		clone.Visible = true
		local label = clone:FindFirstChild("Label")

		if label then
			label.Active = false
			label.TextColor3 = entry.TextColor or self._refTextColor
			TagStyle.Apply(label, entry.TagKey, "", entry.TagKey and "" or TagStyle.Escape(entry.DisplayText))
		end

		clone.MouseEnter:Connect(function()
			clone.BackgroundTransparency = 0.9
		end)
		clone.MouseLeave:Connect(function()
			self:_refreshRows()
		end)
		clone.Activated:Connect(function()
			self:Select(entry)
			self:Show(false)
		end)
		clone.Parent = self._Options
		self._Rows[entry] = clone
	end

	self:_refreshRows()
end

function Dropdown:_updateLabel()
	self._Button:SetAttribute("SelectedKey", self:GetKey())

	if not self._Label then
		return
	end

	local selected = self._Selected
	TagStyle.Apply(
		self._Label,
		selected and selected.TagKey,
		"",
		selected and selected.TagKey and "" or TagStyle.Escape(selected and selected.DisplayText or self._Default)
	)
	self._Label.TextColor3 = selected and selected.TextColor or self._refTextColor
end

function Dropdown:Show(opened)
	if opened == self._Opened then
		return
	end

	self._Opened = opened
	local options = self._Options

	if self._Chevron then
		TweenService:Create(self._Chevron, tweenInfo, {
			Rotation = opened and 180 or 0
		}):Play()
	end

	if opened then
		self:_refreshRows()
		local rowHeight = self:_rowHeight()
		local v = #self._Entries * rowHeight
		options.CanvasSize = UDim2.fromOffset(0, v)
		options.CanvasPosition = Vector2.zero
		local v2 = math.min(v, rowHeight * 5)

		if self._Button:GetAttribute("OpenUp") then
			v2 = math.min(v2, (math.max(rowHeight, self._Button.AbsolutePosition.Y - 4)))
		end

		local place = self:_place(v2)
		options.Size = UDim2.new(place.X.Scale, 0, 0, 0)
		options.Visible = true
		TweenService:Create(options, tweenInfo, { Size = place }):Play()
	else
		local tween = TweenService:Create(options, tweenInfo, {
			Size = UDim2.new(options.Size.X.Scale, 0, 0, 0)
		})
		tween.Completed:Once(function()
			if not self._Opened then
				options.Visible = false
			end
		end)
		tween:Play()
	end
end

function Dropdown:Select(selected)
	self._Selected = selected
	self:_updateLabel()

	if selected then
		self._ChangedBind:Fire(selected.Key)
	end
end

function Dropdown:SetByKey(displayText)
	if displayText == nil or displayText == "" then
		self._Selected = nil
	else
		local v = nil

		for _, entry in ipairs(self._Entries) do
			if entry.Key == displayText then
				v = entry
				break
			end
		end

		self._Selected = v or { Key = displayText, DisplayText = displayText }
	end

	self:_updateLabel()
end

function Dropdown:GetKey()
	return self._Selected and self._Selected.Key or ""
end

function Dropdown:Close()
	self:Show(false)
end

function Dropdown:Destroy()
	for _, connection in ipairs(self._Connections) do
		connection:Disconnect()
	end

	self._ChangedBind:Destroy()
end

return Dropdown