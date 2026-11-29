local RehearsalUI = {}
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
RehearsalUI.Text = Color3.fromRGB(245, 245, 245)
RehearsalUI.Muted = Color3.fromRGB(190, 194, 192)
RehearsalUI.Accent = Color3.fromRGB(235, 65, 65)
RehearsalUI.Selected = Color3.fromRGB(255, 255, 255)
RehearsalUI.Success = Color3.fromRGB(0, 255, 119)
RehearsalUI.Surface = Color3.new(0, 0, 0)
RehearsalUI.Font = Font.new("rbxasset://fonts/families/Nunito.json")
RehearsalUI.Bold = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold)
RehearsalUI.Positive = Color3.fromRGB(0, 255, 119)
RehearsalUI.Subtle = Color3.fromRGB(180, 180, 180)
RehearsalUI.Danger = Color3.fromRGB(235, 65, 65)

RehearsalUI.Radius = 4
RehearsalUI.Gap = 4
RehearsalUI.Pad = 12
RehearsalUI.HeaderHeight = 40
RehearsalUI.ControlHeight = 36

local v = {
	Neutral = { RehearsalUI.Surface, 0.5, RehearsalUI.Text },
	Positive = { RehearsalUI.Positive, 0.2, Color3.new(0, 0, 0) },
	Subtle = { RehearsalUI.Subtle, 0.2, Color3.new(0, 0, 0) },
	Danger = { RehearsalUI.Danger, 0.2, RehearsalUI.Text },
	Selected = { RehearsalUI.Text, 0.1, Color3.new(0, 0, 0) }
}

function RehearsalUI:Variant(variant)
	local v2 = v[variant]
	self.BackgroundColor3 = v2[1]
	self.BackgroundTransparency = v2[2]

	if self:IsA("TextButton") or self:IsA("TextLabel") then
		self.TextColor3 = v2[3]
	end

	local label = self:FindFirstChild("Label")

	if label and label:IsA("TextLabel") then
		label.TextColor3 = v2[3]
	end

	local icon = self:FindFirstChild("Icon")

	if icon and icon:IsA("ImageLabel") then
		icon.ImageColor3 = v2[3]
	end

	self:SetAttribute("Variant", variant)
end

function RehearsalUI.Kit(childName)
	return ReplicatedStorage:WaitForChild("UIKit"):WaitForChild(childName):Clone()
end

function RehearsalUI:AutoScale(options)
	local v2 = options or {}
	local responsiveScale = self:FindFirstChild("ResponsiveScale") or Instance.new("UIScale")
	responsiveScale.Name = "ResponsiveScale"
	responsiveScale.Parent = self
	local layerCollector = self:FindFirstAncestorWhichIsA("LayerCollector")
	local margin = v2.Margin or 12
	local v3 = false
	local function refresh()
		if v3 or not layerCollector then
			return
		end

		local absoluteSize = layerCollector.AbsoluteSize

		if absoluteSize.X < 50 or absoluteSize.Y < 50 then
			return
		end

		local size = self.Size
		local scale = math.clamp(math.min(absoluteSize.X / 1340, absoluteSize.Y / 700), v2.Min or 0.8, v2.Max or 1.5)

		if size.X.Offset > 0 then
			scale = math.min(scale, (absoluteSize.X - margin * 2 - (v2.ReserveX or 0)) / size.X.Offset)
		end

		v3 = true

		if v2.FillHeight then
			self.Size = UDim2.new(size.X.Scale, size.X.Offset, 0, (absoluteSize.Y - margin * 2) / scale)
		elseif size.Y.Offset > 0 then
			scale = math.min(scale, (absoluteSize.Y - margin * 2) / size.Y.Offset)
		end

		responsiveScale.Scale = scale
		v3 = false
	end

	if layerCollector then
		local absoluteSizeChangedConnection = layerCollector:GetPropertyChangedSignal("AbsoluteSize"):Connect(refresh)
		local sizeChangedConnection = self:GetPropertyChangedSignal("Size"):Connect(refresh)
		self.Destroying:Once(function()
			absoluteSizeChangedConnection:Disconnect()
			sizeChangedConnection:Disconnect()
		end)
	end

	refresh()
	return refresh
end

function RehearsalUI.Corner(parent, value)
	local uiCorner = parent:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, value or 4)
	uiCorner.Parent = parent
end

function RehearsalUI:Panel(_)
	self.BackgroundColor3 = RehearsalUI.Surface
	self.BackgroundTransparency = 0.5
	self.BorderSizePixel = 0
	RehearsalUI.Corner(self)
end

function RehearsalUI:Type(value, p)
	self.FontFace = p and RehearsalUI.Bold or RehearsalUI.Font
	self.TextSize = value or 15
	self.TextColor3 = RehearsalUI.Text
	self.TextStrokeTransparency = 1
end

local object = setmetatable({}, { __mode = "k" })

function RehearsalUI:BindButtonFeedback()
	if not self:IsA("GuiButton") then
		return
	end

	self.AutoButtonColor = false

	if object[self] or self.Name == "InputBlocker" then
		return
	end

	local interactionOutline = self:FindFirstChild("InteractionOutline") or Instance.new("UIStroke")
	interactionOutline.Name = "InteractionOutline"
	interactionOutline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	interactionOutline.Thickness = 1
	interactionOutline.Color = RehearsalUI.Selected
	interactionOutline.Enabled = false
	interactionOutline.Parent = self

	local v2 = { hovered = false, pulse = 0, presses = {}, alive = true }
	object[self] = v2
	function v2.refresh()
		local customButtonFeedback = self:GetAttribute("CustomButtonFeedback")
			or self:FindFirstChild("HighlightOverlay") ~= nil
		local selectionOutline = self:FindFirstChild("SelectionOutline")
		local enabled = not customButtonFeedback
			and not (selectionOutline and selectionOutline.Enabled)
			and self.Visible

		if enabled then
			if self:GetAttribute("ButtonOutlineEnabled") == false then
				enabled = false
			elseif v2.pulse > os.clock() then
				enabled = true
			elseif self:GetAttribute("ButtonOutlinePulseOnly") == true then
				enabled = false
			else
				enabled = v2.hovered or next(v2.presses) ~= nil
			end
		end

		interactionOutline.Enabled = enabled
	end
	function v2.clear()
		v2.hovered = false
		v2.pulse = 0

		for k, press in pairs(v2.presses) do
			press:Disconnect()
			v2.presses[k] = nil
		end

		v2.refresh()
	end

	self.MouseEnter:Connect(function()
		v2.hovered = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
		v2.refresh()
	end)
	self.MouseLeave:Connect(function()
		v2.hovered = false
		v2.refresh()
	end)
	self.InputBegan:Connect(function(input)
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch
			or v2.presses[input]
		then
			return
		end

		v2.presses[input] = input:GetPropertyChangedSignal("UserInputState"):Connect(function()
			if
				input.UserInputState == Enum.UserInputState.End
				or input.UserInputState == Enum.UserInputState.Cancel
			then
				local press = v2.presses[input]

				if press then
					press:Disconnect()
				end

				v2.presses[input] = nil
				v2.refresh()
			end
		end)
		v2.refresh()
	end)
	self.Activated:Connect(function()
		v2.pulse = os.clock() + 0.12
		v2.refresh()
		task.delay(0.13, function()
			if v2.alive then
				v2.refresh()
			end
		end)
	end)
	self:GetPropertyChangedSignal("AutoButtonColor"):Connect(function()
		self.AutoButtonColor = false
	end)
	self:GetPropertyChangedSignal("Visible"):Connect(v2.clear)
	self:GetAttributeChangedSignal("CustomButtonFeedback"):Connect(v2.refresh)
	self:GetAttributeChangedSignal("ButtonOutlineEnabled"):Connect(v2.refresh)
	self:GetAttributeChangedSignal("ButtonOutlinePulseOnly"):Connect(v2.refresh)
	local function childChanged(p)
		if p.Name == "HighlightOverlay" or p.Name == "SelectionOutline" then
			v2.refresh()
		end
	end
	self.ChildAdded:Connect(childChanged)
	self.ChildRemoved:Connect(childChanged)
	self.Destroying:Once(function()
		v2.alive = false
		v2.clear()
		object[self] = nil
	end)
end

UserInputService.WindowFocusReleased:Connect(function()
	for _, v2 in pairs(object) do
		v2.clear()
	end
end)

function RehearsalUI:Button(p)
	RehearsalUI.Panel(self, p and 0.2 or 0.35)
	RehearsalUI.Type(self, 15, true)
	RehearsalUI.BindButtonFeedback(self)
	self.Selectable = true

	if p then
		RehearsalUI.Variant(self, "Positive")
	end
end

function RehearsalUI.SetSelected(parent, enabled)
	local selectionOutline = parent:FindFirstChild("SelectionOutline")

	if not selectionOutline then
		selectionOutline = Instance.new("UIStroke")
		selectionOutline.Name = "SelectionOutline"
		selectionOutline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		selectionOutline.Thickness = 2
		selectionOutline.Color = RehearsalUI.Selected
		selectionOutline.Parent = parent
	end

	selectionOutline.Enabled = enabled
	local v2 = object[parent]

	if v2 then
		v2.refresh()
	end
end

function RehearsalUI.Label(parent, name, text, p, p2)
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = name
	textLabel.Text = text
	textLabel.BackgroundTransparency = 1
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	RehearsalUI.Type(textLabel, p, p2)
	textLabel.Parent = parent
	return textLabel
end

function RehearsalUI.NewButton(parent, name, text, p)
	local textButton = Instance.new("TextButton")
	textButton.Name = name
	textButton.Text = text
	RehearsalUI.Button(textButton, p)
	textButton.Parent = parent
	return textButton
end

function RehearsalUI.LimitWidth(parent, p, value)
	local uiSizeConstraint = Instance.new("UISizeConstraint")
	uiSizeConstraint.MaxSize = Vector2.new(p, value or 10000)
	uiSizeConstraint.Parent = parent
end

function RehearsalUI.InputKind(): string
	local preferredInput = UserInputService.PreferredInput

	if preferredInput == Enum.PreferredInput.Gamepad or preferredInput == Enum.PreferredInput.MicroGamepad then
		return "Gamepad"
	end

	if preferredInput == Enum.PreferredInput.Touch then
		return "Touch"
	end

	return "Keyboard"
end

function RehearsalUI.Shortcut(p, p2, p3, p4)
	local v2 = p4 or RehearsalUI.InputKind()

	if v2 == "Keyboard" and p2 then
		p3 = p2
	elseif v2 ~= "Gamepad" then
		p3 = false
	end

	return p3 and p3 ~= "" and p .. " [" .. p3 .. "]" or p
end

function RehearsalUI.BindInput(instance, callback)
	local function refresh() -- 1 equivalent call inferred from this helper
		callback(RehearsalUI.InputKind())
	end
	local preferredInputChangedConnection = UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(refresh)
	instance.Destroying:Once(function()
		preferredInputChangedConnection:Disconnect()
	end)
	refresh() -- inferred equivalent call
end

function RehearsalUI:TopRightControl(value, p, p2)
	self:SetAttribute("ButtonOutlineEnabled", false)
	self.AnchorPoint = Vector2.new(1, 0)
	self.TextWrapped = true
	local currentCamera = workspace.CurrentCamera
	local function refresh()
		local inputKind = RehearsalUI.InputKind()
		local x = currentCamera and currentCamera.ViewportSize.X or 1024
		local v2

		if x < 600 then
			v2 = inputKind == "Touch"
		else
			v2 = false
		end

		self.Size = UDim2.fromOffset(v2 and 78 or 230, 36)
		self.Position = UDim2.new(1, -20, 0, (x < 388 or x < 600 and not v2) and 66 or 20)
		self.TextSize = v2 and 13 or 15
		local v3 = inputKind == "Keyboard" and p

		if not v3 then
			v3 = inputKind == "Gamepad" and p2
		end

		local text = v3 and v3 ~= "" and value .. " [" .. v3 .. "]" or value
		text = v2 and value:gsub(" ", "\n") or text
		self.Text = text
	end
	RehearsalUI.BindInput(self, refresh)

	if currentCamera then
		local viewportSizeChangedConnection = currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(refresh)
		self.Destroying:Once(function()
			viewportSizeChangedConnection:Disconnect()
		end)
	end
end

function RehearsalUI:Motion(p, callback)
	local TweenService = game:GetService("TweenService")
	local tweenInfo = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local tweenInfo2 = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	local position = self.Position
	local v2 = nil
	local v3 = false
	local v4 = false
	local v5 = self.Visible
	local function offscreen()
		if p == "Top" then
			return self.Position - UDim2.fromOffset(0, self.AbsolutePosition.Y + self.AbsoluteSize.Y + 48)
		elseif p == "Right" then
			return position + UDim2.fromOffset(self.AbsoluteSize.X + 48, 0)
		elseif p == "Left" then
			return position + UDim2.fromOffset(-(self.AbsoluteSize.X + self.AbsolutePosition.X + 48), 0)
		end

		local layerCollector = self:FindFirstAncestorWhichIsA("LayerCollector")
		return position + UDim2.fromOffset(
			0,
			(not layerCollector and 1080 or layerCollector.AbsoluteSize.Y) - self.AbsolutePosition.Y + 48
		)
	end

	local function play(tweenInfo3, position2)
		if v2 then
			v2:Cancel()
		end

		v3 = true
		local tween = TweenService:Create(self, tweenInfo3, { Position = position2 })
		v2 = tween
		tween.Completed:Once(function(p2)
			if v2 ~= tween then
				return
			end

			v3 = false

			if v4 and p2 == Enum.PlaybackState.Completed then
				v4 = false
				self.Visible = false
				self.Position = position

				if callback then
					callback()
				end
			end
		end)
		tween:Play()
	end

	local function setOpen(visible)
		if v5 == visible then
			return
		end

		v5 = visible

		if not v3 then
			position = self.Position
		end

		if v5 then
			if not v4 then
				self.Position = offscreen()
			end

			v4 = false
			self.Visible = true
			play(tweenInfo, position)
		else
			v4 = true
			self.Visible = true
			play(tweenInfo2, offscreen())
		end
	end
	self:GetPropertyChangedSignal("Visible"):Connect(function()
		if not v4 then
			setOpen(self.Visible)
		end
	end)
	return setOpen
end

return RehearsalUI