local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")
local RehearsalUI = require(script.Parent:WaitForChild("RehearsalUI"))
local PlayerPreferences = require(script.Parent:WaitForChild("PlayerPreferences"))
local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

return function(parent)
	local localPlayer = Players.LocalPlayer
	local updateRehearsalPreference = ReplicatedStorage:WaitForChild("UpdateRehearsalPreference")
	local frame = parent:WaitForChild("Frame")
	local caption = frame:WaitForChild("Caption")
	local options = frame:WaitForChild("Options")
	local uiPadding = frame:WaitForChild("UIPadding")
	local udim = UDim.new(1, 0)
	local preferences = RehearsalUI.Kit("Scroll")
	preferences.Name = "Preferences"
	preferences.Position = UDim2.new(uiPadding.PaddingLeft, uiPadding.PaddingTop)
	preferences.Size = UDim2.new(
		udim - uiPadding.PaddingLeft - uiPadding.PaddingRight,
		udim - uiPadding.PaddingTop - uiPadding.PaddingBottom
	)
	preferences.AutomaticCanvasSize = Enum.AutomaticSize.Y
	preferences.CanvasSize = UDim2.new()
	preferences.ScrollingDirection = Enum.ScrollingDirection.Y
	preferences.ScrollBarThickness = 3
	preferences.BackgroundTransparency = 1
	preferences.Visible = false
	preferences.Parent = parent
	local uiListLayout = preferences:FindFirstChildOfClass("UIListLayout")
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder

	local function caption2(value, layoutOrder) -- 2 equivalent calls inferred from this helper
		local clone = caption:Clone()
		clone.Name = value .. "Caption"
		clone.Text = string.upper(value)
		clone.LayoutOrder = layoutOrder
		clone.Parent = preferences
		return clone
	end

	local clone2 = caption2("View", 1) -- inferred equivalent call
	local clone3 = caption2("Audio", 3) -- inferred equivalent call
	local audio = Instance.new("Frame")
	audio.Name = "Audio"
	audio.BackgroundTransparency = 1
	audio.LayoutOrder = 4
	audio.Parent = preferences
	local uiListLayout2 = options:WaitForChild("UIListLayout")
	local uiGridLayout = Instance.new("UIGridLayout")
	uiGridLayout.SortOrder = uiListLayout2.SortOrder
	uiGridLayout.HorizontalAlignment = uiListLayout2.HorizontalAlignment
	uiGridLayout.VerticalAlignment = uiListLayout2.VerticalAlignment
	uiGridLayout.Parent = audio

	local v = {
		FieldOfView = options:WaitForChild("Gacks"),
		Instruments = options.Gacks,
		SpeakerMusic = options:WaitForChild("Hashes"),
		Metronome = options:WaitForChild("Sidelines")
	}

	local v2 = {}
	local v3 = {}
	local v4 = nil
	local count = 0
	local function card(instance, name, text, layoutOrder, parent2)
		local clone = instance:Clone()
		clone.Name = name
		clone.Label.Text = text
		clone.Label.TextColor3 = RehearsalUI.Text
		clone.LayoutOrder = layoutOrder
		clone.BackgroundTransparency = 0.9
		clone.Line.BackgroundTransparency = 0
		clone.Parent = parent2
		local toggle = clone.Toggle
		toggle:SetAttribute("Toggled", nil)
		toggle.Selectable = true
		toggle.MouseEnter:Connect(function()
			TweenService:Create(clone, tweenInfo, { BackgroundTransparency = 0.85 }):Play()
		end)
		toggle.MouseLeave:Connect(function()
			TweenService:Create(clone, tweenInfo, { BackgroundTransparency = 0.9 }):Play()
		end)
		return clone, toggle
	end

	local localFieldOfViews = {}
	local v5 = {}
	local set = {}
	local v6 = nil
	local v7 = nil
	local v8 = nil
	local position = nil
	local function updateFov() -- 2 equivalent calls inferred from this helper
		local currentCamera = workspace.CurrentCamera

		if currentCamera and currentCamera.CameraType ~= Enum.CameraType.Scriptable then
			currentCamera.FieldOfView = localFieldOfViews.FieldOfView or PlayerPreferences.Options.FieldOfView.Default
		end
	end
	local cameraTypeChangedConnection = nil
	local function bindCamera() -- 1 equivalent call inferred from this helper
		if cameraTypeChangedConnection then
			cameraTypeChangedConnection:Disconnect()
		end

		local currentCamera = workspace.CurrentCamera

		if currentCamera then
			cameraTypeChangedConnection = currentCamera:GetPropertyChangedSignal("CameraType"):Connect(updateFov)
		end

		updateFov() -- inferred equivalent call
	end
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera)

	local function apply(p, localFieldOfView) -- 4 equivalent calls inferred from this helper
		localFieldOfViews[p] = localFieldOfView

		if p == "FieldOfView" then
			localPlayer:SetAttribute("LocalFieldOfView", localFieldOfView)
			updateFov() -- inferred equivalent call
		else
			local soundGroup = PlayerPreferences.SoundGroup(p)
			soundGroup.Volume = localFieldOfView / 100
		end

		if v5[p] then
			v5[p](localFieldOfView)
		end
	end

	local function move(x)
		local v9 = v2[v6]

		if not v9 or v9.AbsoluteSize.X <= 0 then
			return
		end

		local option = PlayerPreferences.Options[v6]
		local v10 = math.clamp((x - v9.AbsolutePosition.X) / v9.AbsoluteSize.X, 0, 1)
		apply(v6, math.round(option.Min + (option.Max - option.Min) * v10)) -- inferred equivalent call
	end
	local function finish() -- 4 equivalent calls inferred from this helper
		if not v6 then
			return
		end

		if localFieldOfViews[v6] ~= v8 then
			set[v6] = true
			updateRehearsalPreference:FireServer(v6, localFieldOfViews[v6])
		end

		v6 = nil
		v7 = nil
		position = nil
		preferences.ScrollingEnabled = true
	end

	for k, v9 in PlayerPreferences.Order do
		local option = PlayerPreferences.Options[v9]
		local function loadValue() -- 1 equivalent call inferred from this helper
			if not set[v9] and v6 ~= v9 then
				apply( -- inferred equivalent call
					v9,
					PlayerPreferences.Normalize(v9, localPlayer:GetAttribute("Preference_" .. v9)) or option.Default
				)
			end
		end
		localPlayer:GetAttributeChangedSignal("Preference_" .. v9):Connect(loadValue)
		local v10 = option.Category == "Audio"
		local v11 = v[v9]
		local label = option.Label
		local parent2 = if v10 then audio else preferences
		local parent3, slider = card(v11, v9, label, not v10 and 2 or k, parent2)

		if v10 then
			count += 1
		else
			v4 = parent3
		end

		local label2 = parent3.Label
		local x = label2.Position.X
		local x2 = parent3.Check.Position.X
		label2.Position = UDim2.new(x, UDim.new(0.29, 0))
		label2.Size = UDim2.new(x2 - x, label2.Size.Y)
		local value = label2:Clone()
		value.Name = "Value"
		value.AnchorPoint = Vector2.new(1, 0.5)
		value.TextXAlignment = Enum.TextXAlignment.Right
		value.Position = UDim2.new(x2, UDim.new(0.74, 0))
		value.Size = UDim2.new(0, 35, 0.36, 0)
		value.Parent = parent3
		slider.Name = "Slider"
		v3[k] = slider
		local track = Instance.new("Frame")
		track.Name = "Track"
		track.BorderSizePixel = 0
		track.BackgroundColor3 = label2.TextColor3
		track.BackgroundTransparency = 0.65
		track.AnchorPoint = Vector2.new(0, 0.5)
		track.Position = UDim2.new(x, value.Position.Y)
		track.Size = UDim2.new(x2 - x - UDim.new(0, value.Size.X.Offset + 6), UDim.new(0, 3))
		track.Parent = slider
		RehearsalUI.Corner(track, 2)
		v2[v9] = track
		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.BackgroundColor3 = label2.TextColor3
		fill.BorderSizePixel = 0
		fill.Parent = track
		RehearsalUI.Corner(fill, 2)
		local thumb = parent3.Check
		thumb.Mark:Destroy()
		thumb.Name = "Thumb"
		thumb.AnchorPoint = Vector2.new(0.5, 0.5)
		thumb.SizeConstraint = Enum.SizeConstraint.RelativeXY
		thumb.Size = UDim2.fromOffset(9, 11)
		thumb.BackgroundColor3 = label2.TextColor3
		thumb.BackgroundTransparency = 0.15
		thumb.Parent = track
		v5[v9] = function(p)
			local v12 = (p - option.Min) / (option.Max - option.Min)
			fill.Size = UDim2.fromScale(v12, 1)
			thumb.Position = UDim2.fromScale(v12, 0.5)
			value.Text = tostring(p) .. option.Unit
		end

		loadValue() -- inferred equivalent call
		slider.InputBegan:Connect(function(input)
			if
				v6
				or not localPlayer:GetAttribute("PreferencesReady")
				or input.UserInputType ~= Enum.UserInputType.Touch
				and input.UserInputType ~= Enum.UserInputType.MouseButton1
			then
				return
			end

			local v12 = v9
			local v13 = localFieldOfViews[v9]
			v6 = v12
			v7 = input
			v8 = v13

			if input.UserInputType == Enum.UserInputType.Touch then
				position = input.Position
				return
			end

			preferences.ScrollingEnabled = false
			move(input.Position.X)
		end)
		slider.SelectionGained:Connect(function()
			ContextActionService:BindActionAtPriority("AdjustRehearsalSlider", function(_, p, p2)
				if p ~= Enum.UserInputState.Begin or not localPlayer:GetAttribute("PreferencesReady") then
					return Enum.ContextActionResult.Sink
				end

				local v12 = p2.KeyCode == Enum.KeyCode.Left or p2.KeyCode == Enum.KeyCode.DPadLeft
				local normalized = PlayerPreferences.Normalize(v9, localFieldOfViews[v9] + (v12 and -1 or 1))

				if normalized ~= localFieldOfViews[v9] then
					apply(v9, normalized) -- inferred equivalent call
					set[v9] = true
					updateRehearsalPreference:FireServer(v9, normalized)
				end

				return Enum.ContextActionResult.Sink
			end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Left, Enum.KeyCode.Right, Enum.KeyCode.DPadLeft, Enum.KeyCode.DPadRight)
		end)
		slider.SelectionLost:Connect(function()
			ContextActionService:UnbindAction("AdjustRehearsalSlider")
		end)
	end

	local v9, toggle = card(v.FieldOfView, "ResetDefaults", "Reset FOV & volumes", 5, preferences)
	local label = v9.Label
	label.Size = UDim2.new(v9.Check.Position.X - label.Position.X, label.Size.Y + label.Size.Y)
	v9.Check:Destroy()
	RehearsalUI.BindButtonFeedback(toggle)
	table.insert(v3, toggle)
	local preferences2 = parent.Parent:WaitForChild("Tabs"):WaitForChild("Preferences")
	preferences2.NextSelectionRight = v3[1]

	for k, v10 in v3 do
		v10.NextSelectionUp = v3[k - 1] or preferences2
		v10.NextSelectionDown = v3[k + 1]
	end

	toggle.NextSelectionLeft = preferences2

	local function resize()
		local x = preferences.AbsoluteSize.X

		if x <= 0 or options.AbsoluteSize.Y <= 0 then
			return
		end

		local y = math.floor(caption.AbsoluteSize.Y)
		local udim2 = UDim2.new(caption.Size.X, UDim.new(0, y))
		clone2.Size = udim2
		clone3.Size = udim2
		local v10 = options.Position.Y - caption.Position.Y - caption.Size.Y
		local v11 = math.round(v10.Scale * preferences.AbsoluteSize.Y + v10.Offset)
		local v12 = math.max(UserInputService.TouchEnabled and 44 or 28, (math.round(options.AbsoluteSize.Y)))
		uiListLayout.Padding = UDim.new(0, v11)
		local v13 = v.Instruments.Size.X
		local padding = uiListLayout2.Padding

		local v14 = UserInputService.TouchEnabled and 122 or 94
		local fillDirectionMaxCells

		if x * v13.Scale + v13.Offset < v14 then
			local v15 = x * padding.Scale + padding.Offset
			fillDirectionMaxCells = v14 * 2 + v15 <= x and 2 or 1

			if fillDirectionMaxCells == 2 then
				v13 = UDim.new((1 - padding.Scale) / 2, -padding.Offset / 2)
			else
				v13 = udim
			end
		else
			fillDirectionMaxCells = 3
		end

		local udim3 = UDim2.new(v13, UDim.new(0, v12))
		v4.Size = udim3
		uiGridLayout.CellSize = udim3
		uiGridLayout.CellPadding = UDim2.new(padding, UDim.new(0, v11))
		uiGridLayout.FillDirectionMaxCells = fillDirectionMaxCells
		local v15 = math.ceil(count / fillDirectionMaxCells)
		audio.Size = UDim2.new(1, 0, 0, v12 * v15 + v11 * (v15 - 1))
		v9.Size = udim3
	end
	preferences:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	options:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()

	toggle.Activated:Connect(function()
		if not localPlayer:GetAttribute("PreferencesReady") then
			return
		end

		v6 = nil
		v7 = nil
		position = nil
		preferences.ScrollingEnabled = true

		for _, v10 in PlayerPreferences.Order do
			local default = PlayerPreferences.Options[v10].Default

			if not (localFieldOfViews[v10] ~= default or localPlayer:GetAttribute("Preference_" .. v10) ~= default) then
				continue
			end

			apply(v10, default) -- inferred equivalent call
			set[v10] = true
			updateRehearsalPreference:FireServer(v10, default)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if
			v6
			and (input == v7 or v7.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
		then
			if position then
				local v10 = input.Position - position

				if math.max(math.abs(v10.X), (math.abs(v10.Y))) < 6 then
					return
				end

				if math.abs(v10.Y) > math.abs(v10.X) then
					finish() -- inferred equivalent call
					return
				end

				position = nil
				preferences.ScrollingEnabled = false
			end

			move(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input == v7 then
			if position and input.UserInputState == Enum.UserInputState.End then
				move(input.Position.X)
			end

			finish() -- inferred equivalent call
		end
	end)
	UserInputService.WindowFocusReleased:Connect(finish)
	preferences:GetPropertyChangedSignal("Visible"):Connect(function()
		if not preferences.Visible then
			finish() -- inferred equivalent call
		end
	end)
	local parent2 = parent.Parent.Parent
	parent2:GetPropertyChangedSignal("Visible"):Connect(function()
		if not parent2.Visible then
			finish() -- inferred equivalent call
		end
	end)
	bindCamera() -- inferred equivalent call
	return preferences
end