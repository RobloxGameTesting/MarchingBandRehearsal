local RbxGui = {}

local function ScopedConnect(descendant, p, p2, p3, callback, callback2)
	local connection = nil

	local function fn()
		if game:IsAncestorOf(descendant) then
			if not connection then
				connection = p[p2]:connect(p3)

				if callback then
					callback()
				end
			end
		elseif connection then
			connection:disconnect()

			if callback2 then
				callback2()
			end
		end
	end

	local ancestryChangedConnection = descendant.AncestryChanged:connect(fn)

	fn()

	return ancestryChangedConnection
end

local function getLayerCollectorAncestor(layerCollector) -- 10 equivalent calls inferred from this helper
	while layerCollector and not layerCollector:IsA("LayerCollector") do
		layerCollector = layerCollector.Parent
	end

	return layerCollector
end

local function CreateButtons(messageDialog, list, udim, udim2)
	local v = 1
	local v2 = {}

	for _, item in ipairs(list) do
		local textButton = Instance.new("TextButton")
		textButton.Name = "Button" .. v
		textButton.Font = Enum.Font.Arial
		textButton.FontSize = Enum.FontSize.Size18
		textButton.AutoButtonColor = true
		textButton.Modal = true

		if item.Style then
			textButton.Style = item.Style
		else
			textButton.Style = Enum.ButtonStyle.RobloxButton
		end

		if item.ZIndex then
			textButton.ZIndex = item.ZIndex
		end

		textButton.Text = item.Text
		textButton.TextColor3 = Color3.new(1, 1, 1)
		textButton.MouseButton1Click:connect(item.Function)
		textButton.Parent = messageDialog
		v2[v] = textButton

		v += 1
	end

	local v3 = v - 1

	if v3 == 1 then
		messageDialog.Button1.Position = UDim2.new(0.35, 0, udim.Scale, udim.Offset)
		messageDialog.Button1.Size = UDim2.new(0.4, 0, udim2.Scale, udim2.Offset)
	elseif v3 == 2 then
		messageDialog.Button1.Position = UDim2.new(0.1, 0, udim.Scale, udim.Offset)
		messageDialog.Button1.Size = UDim2.new(4 / 15, 0, udim2.Scale, udim2.Offset)

		messageDialog.Button2.Position = UDim2.new(0.55, 0, udim.Scale, udim.Offset)
		messageDialog.Button2.Size = UDim2.new(0.35, 0, udim2.Scale, udim2.Offset)
	elseif v3 >= 3 then
		local v4 = 0.1 / v3
		local v5 = 0.9 / v3
		local v6 = 1

		while v6 <= v3 do
			v2[v6].Position = UDim2.new(v4 * v6 + (v6 - 1) * v5, 0, udim.Scale, udim.Offset)
			v2[v6].Size = UDim2.new(v5, 0, udim2.Scale, udim2.Offset)
			v6 += 1
		end
	end
end

local function setSliderPos(p, slider, sliderPosition, bar, p2)
	local v = p2 - 1
	local v2, v3 = math.modf(math.min(1, (math.max(0, (p - bar.AbsolutePosition.X) / bar.AbsoluteSize.X))) * v)

	if v3 > 0.5 then
		v2 += 1
	end

	local v4 = v2 / v

	local v5 = math.ceil(v4 * v)

	if sliderPosition.Value ~= v5 + 1 then
		sliderPosition.Value = v5 + 1
		slider.Position = UDim2.new(v4, -slider.AbsoluteSize.X / 2, slider.Position.Y.Scale, slider.Position.Y.Offset)
	end
end

local function cancelSlide(areaSoak) -- 6 equivalent calls inferred from this helper
	areaSoak.Visible = false
end

function RbxGui.CreateStyledMessageDialog(text, text2, p, p2)
	local messageDialog = Instance.new("Frame")
	messageDialog.Size = UDim2.new(0.5, 0, 0, 165)
	messageDialog.Position = UDim2.new(0.25, 0, 0.5, -72.5)
	messageDialog.Name = "MessageDialog"
	messageDialog.Active = true
	messageDialog.Style = Enum.FrameStyle.RobloxRound

	local styleImage = Instance.new("ImageLabel")
	styleImage.Name = "StyleImage"
	styleImage.BackgroundTransparency = 1
	styleImage.Position = UDim2.new(0, 5, 0, 15)

	if p == "error" or p == "Error" then
		styleImage.Size = UDim2.new(0, 71, 0, 71)
		styleImage.Image = "https://www.roblox.com/asset/?id=42565285"
	elseif p == "notify" or p == "Notify" then
		styleImage.Size = UDim2.new(0, 71, 0, 71)
		styleImage.Image = "https://www.roblox.com/asset/?id=42604978"
	else
		if p ~= "confirm" and p ~= "Confirm" then
			return RbxGui.CreateMessageDialog(text, text2, p2)
		end

		styleImage.Size = UDim2.new(0, 74, 0, 76)
		styleImage.Image = "https://www.roblox.com/asset/?id=42557901"
	end

	styleImage.Parent = messageDialog

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Text = text
	title.TextStrokeTransparency = 0
	title.BackgroundTransparency = 1
	title.TextColor3 = Color3.new(13 / 15, 13 / 15, 13 / 15)
	title.Position = UDim2.new(0, 80, 0, 0)
	title.Size = UDim2.new(1, -80, 0, 40)
	title.Font = Enum.Font.ArialBold
	title.FontSize = Enum.FontSize.Size36
	title.TextXAlignment = Enum.TextXAlignment.Center
	title.TextYAlignment = Enum.TextYAlignment.Center
	title.Parent = messageDialog

	local message = Instance.new("TextLabel")
	message.Name = "Message"
	message.Text = text2
	message.TextStrokeTransparency = 0
	message.TextColor3 = Color3.new(13 / 15, 13 / 15, 13 / 15)
	message.Position = UDim2.new(0.025, 80, 0, 45)
	message.Size = UDim2.new(0.95, -80, 0, 55)
	message.BackgroundTransparency = 1
	message.Font = Enum.Font.Arial
	message.FontSize = Enum.FontSize.Size18
	message.TextWrap = true
	message.TextXAlignment = Enum.TextXAlignment.Left
	message.TextYAlignment = Enum.TextYAlignment.Top
	message.Parent = messageDialog

	CreateButtons(messageDialog, p2, UDim.new(0, 105), UDim.new(0, 40))

	return messageDialog
end

function RbxGui.CreateMessageDialog(text, text2, p)
	local messageDialog = Instance.new("Frame")
	messageDialog.Size = UDim2.new(0.5, 0, 0.5, 0)
	messageDialog.Position = UDim2.new(0.25, 0, 0.25, 0)
	messageDialog.Name = "MessageDialog"
	messageDialog.Active = true
	messageDialog.Style = Enum.FrameStyle.RobloxRound

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Text = text
	title.BackgroundTransparency = 1
	title.TextColor3 = Color3.new(13 / 15, 13 / 15, 13 / 15)
	title.Position = UDim2.new(0, 0, 0, 0)
	title.Size = UDim2.new(1, 0, 0.15, 0)
	title.Font = Enum.Font.ArialBold
	title.FontSize = Enum.FontSize.Size36
	title.TextXAlignment = Enum.TextXAlignment.Center
	title.TextYAlignment = Enum.TextYAlignment.Center
	title.Parent = messageDialog

	local message = Instance.new("TextLabel")
	message.Name = "Message"
	message.Text = text2
	message.TextColor3 = Color3.new(13 / 15, 13 / 15, 13 / 15)
	message.Position = UDim2.new(0.025, 0, 0.175, 0)
	message.Size = UDim2.new(0.95, 0, 0.55, 0)
	message.BackgroundTransparency = 1
	message.Font = Enum.Font.Arial
	message.FontSize = Enum.FontSize.Size18
	message.TextWrap = true
	message.TextXAlignment = Enum.TextXAlignment.Left
	message.TextYAlignment = Enum.TextYAlignment.Top
	message.Parent = messageDialog

	CreateButtons(messageDialog, p, UDim.new(0.8, 0), UDim.new(0.15, 0))

	return messageDialog
end

function RbxGui.CreateScrollingDropDownMenu(callback, size, position, value)
	local zIndex2 = type(value) ~= "number" and 0 or value

	local v = nil

	local dropDownMenuFrame = Instance.new("Frame")
	dropDownMenuFrame.Name = "DropDownMenuFrame"
	dropDownMenuFrame.Size = size
	dropDownMenuFrame.Position = position
	dropDownMenuFrame.BackgroundTransparency = 1
	local v2 = {}
	v2.Frame = dropDownMenuFrame
	local currentSelectionName = Instance.new("TextButton")
	currentSelectionName.Name = "CurrentSelectionName"
	currentSelectionName.Size = UDim2.new(1, 0, 1, 0)
	currentSelectionName.BackgroundTransparency = 1
	currentSelectionName.Font = Enum.Font.SourceSansBold
	currentSelectionName.FontSize = Enum.FontSize.Size18
	currentSelectionName.TextXAlignment = Enum.TextXAlignment.Left
	currentSelectionName.TextYAlignment = Enum.TextYAlignment.Center
	currentSelectionName.TextColor3 = Color3.new(0.5, 0.5, 0.5)
	currentSelectionName.TextWrap = true
	currentSelectionName.ZIndex = zIndex2
	currentSelectionName.Style = Enum.ButtonStyle.RobloxRoundDropdownButton
	currentSelectionName.Text = "Choose One"
	currentSelectionName.Parent = dropDownMenuFrame
	v2.CurrentSelectionButton = currentSelectionName

	local dropDownIcon = Instance.new("ImageLabel")
	dropDownIcon.Name = "DropDownIcon"
	dropDownIcon.Size = UDim2.new(0, 16, 0, 12)
	dropDownIcon.Position = UDim2.new(1, -17, 0.5, -6)
	dropDownIcon.Image = "rbxasset://textures/ui/dropdown_arrow.png"
	dropDownIcon.BackgroundTransparency = 1
	dropDownIcon.ZIndex = zIndex2
	dropDownIcon.Parent = currentSelectionName

	local listMenu = nil
	local scrollingBackground = nil
	local v3 = 0
	local flag = false

	local function onEntrySelected()
		dropDownIcon.Rotation = 0
		scrollingBackground:TweenSize(
			UDim2.new(1, 0, 0, currentSelectionName.AbsoluteSize.y),
			Enum.EasingDirection.InOut,
			Enum.EasingStyle.Sine,
			0.15,
			true
		)

		listMenu.ScrollBarThickness = 0
		listMenu:TweenSize(
			UDim2.new(1, -16, 0, 24),
			Enum.EasingDirection.InOut,
			Enum.EasingStyle.Sine,
			0.15,
			true,
			function()
				if not flag then
					listMenu.Visible = false
					scrollingBackground.Visible = false
				end
			end
		)
		flag = false
	end

	currentSelectionName.MouseButton1Click:connect(function()
		if not currentSelectionName.Active or #v == 0 then
			return
		end

		if flag then
			onEntrySelected()
			return
		end

		flag = true
		dropDownIcon.Rotation = 180

		if listMenu then
			listMenu.Visible = true
		end

		if scrollingBackground then
			scrollingBackground.Visible = true
		end

		if scrollingBackground then
			scrollingBackground:TweenSize(
				UDim2.new(1, 0, 0, v3 * 24 + 8),
				Enum.EasingDirection.InOut,
				Enum.EasingStyle.Sine,
				0.15,
				true
			)
		end

		if listMenu then
			listMenu:TweenSize(
				UDim2.new(1, -16, 0, v3 * 24),
				Enum.EasingDirection.InOut,
				Enum.EasingStyle.Sine,
				0.15,
				true,
				function()
					listMenu.ScrollBarThickness = 6
				end
			)
		end
	end)

	function v2.IsOpen()
		return flag
	end

	function v2.Close()
		onEntrySelected()
	end

	function v2.Reset()
		flag = false
		dropDownIcon.Rotation = 0
		listMenu.ScrollBarThickness = 0
		listMenu.Size = UDim2.new(1, -16, 0, 24)
		listMenu.Visible = false
		scrollingBackground.Visible = false
	end

	function v2.SetVisible(visible)
		if dropDownMenuFrame then
			dropDownMenuFrame.Visible = visible
		end
	end

	function v2.UpdateZIndex(zIndex)
		currentSelectionName.ZIndex = zIndex
		dropDownIcon.ZIndex = zIndex

		if scrollingBackground then
			scrollingBackground.ZIndex = zIndex + 1
		end

		if listMenu then
			listMenu.ZIndex = zIndex + 2

			for _, child in pairs(listMenu:GetChildren()) do
				child.ZIndex = zIndex + 4
			end
		end
	end

	function v2.SetActive(active)
		currentSelectionName.Active = active
	end

	function v2.SetSelectionText(text)
		currentSelectionName.Text = text
	end

	function v2.CreateList(list)
		currentSelectionName.Text = "Choose One"

		if listMenu then
			listMenu:Destroy()
		end

		if scrollingBackground then
			scrollingBackground:Destroy()
		end

		v = list
		local count = #list
		v3 = math.min(6, count)
		local _ = v3 * 24

		listMenu = Instance.new("ScrollingFrame")
		listMenu.Name = "ListMenu"
		listMenu.Size = UDim2.new(1, -16, 0, 24)
		listMenu.Position = UDim2.new(0, 12, 0, 32)
		listMenu.CanvasSize = UDim2.new(0, 0, 0, count * 24)
		listMenu.BackgroundTransparency = 1
		listMenu.BorderSizePixel = 0
		listMenu.ZIndex = zIndex2 + 2
		listMenu.Visible = false
		listMenu.Active = true
		listMenu.BottomImage = "rbxasset://textures/ui/scroll-bottom.png"
		listMenu.MidImage = "rbxasset://textures/ui/scroll-middle.png"
		listMenu.TopImage = "rbxasset://textures/ui/scroll-top.png"
		listMenu.ScrollBarThickness = 0
		listMenu.Parent = dropDownMenuFrame

		scrollingBackground = Instance.new("TextButton")
		scrollingBackground.Name = "ScrollingBackground"
		scrollingBackground.Size = UDim2.new(1, 0, 0, currentSelectionName.AbsoluteSize.y)
		scrollingBackground.Position = UDim2.new(0, 0, 0, 28)
		scrollingBackground.BackgroundColor3 = Color3.new(1, 1, 1)
		scrollingBackground.Style = Enum.ButtonStyle.RobloxRoundDropdownButton
		scrollingBackground.ZIndex = zIndex2 + 1
		scrollingBackground.Text = ""
		scrollingBackground.Visible = false
		scrollingBackground.AutoButtonColor = false
		scrollingBackground.Parent = dropDownMenuFrame

		for i = 1, count do
			local item = list[i]
			local textButton = Instance.new("TextButton")
			textButton.Name = item
			textButton.Size = UDim2.new(1, 0, 0, 24)
			textButton.Position = UDim2.new(0, 0, 0, (i - 1) * 24)
			textButton.BackgroundTransparency = 0
			textButton.BackgroundColor3 = Color3.new(1, 1, 1)
			textButton.BorderSizePixel = 0
			textButton.Font = Enum.Font.SourceSans
			textButton.FontSize = Enum.FontSize.Size18
			textButton.TextColor3 = Color3.new(0.5, 0.5, 0.5)
			textButton.TextXAlignment = Enum.TextXAlignment.Left
			textButton.TextYAlignment = Enum.TextYAlignment.Center
			textButton.Text = item
			textButton.ZIndex = zIndex2 + 4
			textButton.AutoButtonColor = false
			textButton.Parent = listMenu

			textButton.MouseButton1Click:connect(function()
				currentSelectionName.Text = textButton.Text
				onEntrySelected()
				textButton.Font = Enum.Font.SourceSans
				textButton.TextColor3 = Color3.new(0.5, 0.5, 0.5)
				textButton.BackgroundColor3 = Color3.new(1, 1, 1)
				callback(textButton.Text)
			end)

			textButton.MouseEnter:connect(function()
				textButton.TextColor3 = Color3.new(1, 1, 1)
				textButton.BackgroundColor3 = Color3.new(0.75, 0.75, 0.75)
			end)
			textButton.MouseLeave:connect(function()
				textButton.TextColor3 = Color3.new(0.5, 0.5, 0.5)
				textButton.BackgroundColor3 = Color3.new(1, 1, 1)
			end)
		end
	end

	return v2
end

function RbxGui.CreateDropDownMenu(list, callback, p, p2, value)
	local v = type(value) ~= "number" and 0 or value

	local udim = UDim.new(0, 100)
	local udim2 = UDim.new(0, 32)

	local dropDownMenu = Instance.new("Frame")
	local color = Color3.new(1, 1, 1)

	if p2 then
		color = Color3.new(0.5, 0.5, 0.5)
	end

	dropDownMenu.Name = "DropDownMenu"
	dropDownMenu.BackgroundTransparency = 1
	dropDownMenu.Size = UDim2.new(udim, udim2)

	local dropDownMenuButton = Instance.new("TextButton")
	dropDownMenuButton.Name = "DropDownMenuButton"
	dropDownMenuButton.TextWrap = true
	dropDownMenuButton.TextColor3 = color
	dropDownMenuButton.Text = "Choose One"
	dropDownMenuButton.Font = Enum.Font.ArialBold
	dropDownMenuButton.FontSize = Enum.FontSize.Size18
	dropDownMenuButton.TextXAlignment = Enum.TextXAlignment.Left
	dropDownMenuButton.TextYAlignment = Enum.TextYAlignment.Center
	dropDownMenuButton.BackgroundTransparency = 1
	dropDownMenuButton.AutoButtonColor = true

	if p2 then
		dropDownMenuButton.Style = Enum.ButtonStyle.RobloxRoundDropdownButton
	else
		dropDownMenuButton.Style = Enum.ButtonStyle.RobloxButton
	end

	dropDownMenuButton.Size = UDim2.new(1, 0, 1, 0)
	dropDownMenuButton.Parent = dropDownMenu
	dropDownMenuButton.ZIndex = v + 2

	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.Active = false

	if p2 then
		icon.Image = "rbxasset://textures/ui/dropdown_arrow.png"
		icon.Size = UDim2.new(0, 16, 0, 12)
		icon.Position = UDim2.new(1, -17, 0.5, -6)
	else
		icon.Image = "https://www.roblox.com/asset/?id=45732894"
		icon.Size = UDim2.new(0, 11, 0, 6)
		icon.Position = UDim2.new(1, -11, 0.5, -2)
	end

	icon.BackgroundTransparency = 1
	icon.Parent = dropDownMenuButton
	icon.ZIndex = v + 2

	local count = #list
	local v2 = #list
	local flag

	if v2 > 6 then
		v2 = 6
		flag = true
	else
		flag = false
	end

	local list2 = Instance.new("TextButton")
	list2.Name = "List"
	list2.Text = ""
	list2.BackgroundTransparency = 1

	if p2 then
		list2.Style = Enum.ButtonStyle.RobloxRoundDropdownButton
	else
		list2.Style = Enum.ButtonStyle.RobloxButton
	end

	list2.Visible = false
	list2.Active = true
	list2.Position = UDim2.new(0, 0, 0, 0)
	list2.Size = UDim2.new(1, 0, (v2 + 1) * 0.8, 0)
	list2.Parent = dropDownMenu
	list2.ZIndex = v + 2

	local choiceButton = Instance.new("TextButton")
	choiceButton.Name = "ChoiceButton"
	choiceButton.BackgroundTransparency = 1
	choiceButton.BorderSizePixel = 0
	choiceButton.Text = "ReplaceMe"
	choiceButton.TextColor3 = color
	choiceButton.TextXAlignment = Enum.TextXAlignment.Left
	choiceButton.TextYAlignment = Enum.TextYAlignment.Center
	choiceButton.BackgroundColor3 = Color3.new(1, 1, 1)
	choiceButton.Font = Enum.Font.Arial
	choiceButton.FontSize = Enum.FontSize.Size18

	if flag then
		choiceButton.Size = UDim2.new(1, -13, 0.8 / ((v2 + 1) * 0.8), 0)
	else
		choiceButton.Size = UDim2.new(1, 0, 0.8 / ((v2 + 1) * 0.8), 0)
	end

	choiceButton.TextWrap = true
	choiceButton.ZIndex = v + 2

	local areaSoak = Instance.new("TextButton")
	areaSoak.Name = "AreaSoak"
	areaSoak.Text = ""
	areaSoak.BackgroundTransparency = 1
	areaSoak.Active = true
	areaSoak.Size = UDim2.new(1, 0, 1, 0)
	areaSoak.Visible = false
	areaSoak.ZIndex = v + 3

	local visible = false

	local scrollUpButton = nil
	local scrollDownButton = nil
	local count2 = 0

	local function fn(zIndex)
		list2.ZIndex = zIndex + 1

		if scrollUpButton then
			scrollUpButton.ZIndex = zIndex + 3
		end

		if scrollDownButton then
			scrollDownButton.ZIndex = zIndex + 3
		end

		local children = list2:GetChildren()

		if children then
			for _, child in ipairs(children) do
				if child.Name == "ChoiceButton" then
					child.ZIndex = zIndex + 2
				elseif child.Name == "ClickCaptureButton" then
					child.ZIndex = zIndex
				end
			end
		end
	end

	local v3 = 1
	local function fn2()
		if scrollUpButton then
			scrollUpButton.Active = v3 > 1
		end

		if scrollDownButton then
			scrollDownButton.Active = v3 + v2 <= count
		end

		local children = list2:GetChildren()

		if not children then
			return
		end

		local v4 = 1

		for _, child in ipairs(children) do
			if child.Name ~= "ChoiceButton" then
				continue
			end

			if v4 < v3 or v3 + v2 <= v4 then
				child.Visible = false
			else
				child.Position = UDim2.new(0, 0, (v4 - v3 + 1) * 0.8 / ((v2 + 1) * 0.8), 0)
				child.Visible = true
			end

			child.TextColor3 = color
			child.BackgroundTransparency = 1

			v4 += 1
		end
	end
	local function fn3() -- 1 equivalent call inferred from this helper
		visible = not visible

		areaSoak.Visible = not areaSoak.Visible
		dropDownMenuButton.Visible = not visible
		list2.Visible = visible

		if visible then
			fn(v + 4)
		else
			fn(v + 2)
		end

		if flag then
			fn2()
		end
	end
	list2.MouseButton1Click:connect(fn3)

	local function fn4(text)
		local v4 = false
		local children = list2:GetChildren()
		local v5 = 1

		if children then
			for _, child in ipairs(children) do
				if child.Name ~= "ChoiceButton" then
					continue
				end

				if child.Text == text then
					child.Font = Enum.Font.ArialBold
					v4 = true
					v3 = v5

					if p2 then
						child.TextColor3 = Color3.new(90 / 255, 142 / 255, 233 / 255)
					end
				else
					child.Font = Enum.Font.Arial

					if p2 then
						child.TextColor3 = color
					end
				end

				v5 += 1
			end
		end

		if text then
			if not v4 then
				error("Invalid Selection Update -- " .. text)
			end

			local v6 = v3 + v2

			if count + 1 < v6 then
				v3 = count - v2 + 1
			end

			dropDownMenuButton.Text = text
		else
			dropDownMenuButton.Text = "Choose One"
			v3 = 1
		end
	end

	local function scrollDown(): boolean -- 2 equivalent calls inferred from this helper
		if v3 + v2 <= count then
			v3 += 1
			fn2()
			return true
		end

		return false
	end

	local function scrollUp(): boolean -- 2 equivalent calls inferred from this helper
		if v3 > 1 then
			v3 -= 1
			fn2()
			return true
		end

		return false
	end

	if flag then
		scrollUpButton = Instance.new("ImageButton")
		scrollUpButton.Name = "ScrollUpButton"
		scrollUpButton.BackgroundTransparency = 1
		scrollUpButton.Image = "rbxasset://textures/ui/scrollbuttonUp.png"
		scrollUpButton.Size = UDim2.new(0, 17, 0, 17)
		scrollUpButton.Position = UDim2.new(1, -11, 0.8 / ((v2 + 1) * 0.8), 0)
		scrollUpButton.MouseButton1Click:connect(function()
			count2 += 1
		end)
		scrollUpButton.MouseLeave:connect(function()
			count2 += 1
		end)
		scrollUpButton.MouseButton1Down:connect(function()
			count2 += 1
			scrollUp() -- inferred equivalent call
			local v4 = count2
			wait(0.5)

			while v4 == count2 do
				if scrollUp() == false then -- inferred equivalent call
					break
				end

				wait(0.1)
			end
		end)

		scrollUpButton.Parent = list2

		scrollDownButton = Instance.new("ImageButton")
		scrollDownButton.Name = "ScrollDownButton"
		scrollDownButton.BackgroundTransparency = 1
		scrollDownButton.Image = "rbxasset://textures/ui/scrollbuttonDown.png"
		scrollDownButton.Size = UDim2.new(0, 17, 0, 17)
		scrollDownButton.Position = UDim2.new(1, -11, 1, -11)
		scrollDownButton.Parent = list2
		scrollDownButton.MouseButton1Click:connect(function()
			count2 += 1
		end)
		scrollDownButton.MouseLeave:connect(function()
			count2 += 1
		end)
		scrollDownButton.MouseButton1Down:connect(function()
			count2 += 1
			scrollDown() -- inferred equivalent call
			local v4 = count2
			wait(0.5)

			while v4 == count2 do
				if scrollDown() == false then -- inferred equivalent call
					break
				end

				wait(0.1)
			end
		end)

		local scrollBar = Instance.new("ImageLabel")
		scrollBar.Name = "ScrollBar"
		scrollBar.Image = "rbxasset://textures/ui/scrollbar.png"
		scrollBar.BackgroundTransparency = 1
		scrollBar.Size = UDim2.new(0, 18, v2 * 0.8 / ((v2 + 1) * 0.8), -32)
		scrollBar.Position = UDim2.new(1, -11, 0.8 / ((v2 + 1) * 0.8), 19)
		scrollBar.Parent = list2
	end

	for _, item in ipairs(list) do
		local clone = choiceButton:clone()

		if p then
			clone.RobloxLocked = true
		end

		clone.Text = item
		clone.Parent = list2

		if p2 then
			clone.TextColor3 = color
		end

		clone.MouseButton1Click:connect(function()
			if not p2 then
				clone.TextColor3 = Color3.new(1, 1, 1)
			end

			clone.BackgroundTransparency = 1

			fn4(item)
			callback(item)
			fn3() -- inferred equivalent call
		end)
		clone.MouseEnter:connect(function()
			if not p2 then
				clone.TextColor3 = Color3.new(0, 0, 0)
			end

			clone.BackgroundTransparency = 0
		end)

		clone.MouseLeave:connect(function()
			if not p2 then
				clone.TextColor3 = Color3.new(1, 1, 1)
			end

			clone.BackgroundTransparency = 1
		end)
	end

	fn2()

	dropDownMenu.AncestryChanged:connect(function(_, p3)
		if p3 == nil then
			areaSoak.Parent = nil
			return
		end

		areaSoak.Parent = getLayerCollectorAncestor(dropDownMenu) -- inferred equivalent call
	end)

	dropDownMenuButton.MouseButton1Click:connect(fn3)
	areaSoak.MouseButton1Click:connect(fn3)
	return dropDownMenu, fn4
end

function RbxGui:CreatePropertyDropDownMenu(p, object)
	local enumItems = object:GetEnumItems()
	local names = {}
	local enumItemsByName = {}

	for i, enumItem in ipairs(enumItems) do
		names[i] = enumItem.Name
		enumItemsByName[enumItem.Name] = enumItem
	end

	local dropDownMenu, v = RbxGui.CreateDropDownMenu(names, function(p2)
		self[p] = enumItemsByName[p2]
	end)

	local function fn(p2)
		if p2 == p then
			v(self[p].Name)
		end
	end
	local function fn2()
		v(self[p].Name)
	end

	local connection = nil

	local v2 = "Changed"
	local v3 = nil
	local function fn3()
		if game:IsAncestorOf(dropDownMenu) then
			if not connection then
				connection = self[v2]:connect(fn)

				if fn2 then
					fn2()
				end
			end
		elseif connection then
			connection:disconnect()

			if v3 then
				v3()
			end
		end
	end

	dropDownMenu.AncestryChanged:connect(fn3)

	fn3()

	return dropDownMenu
end

function RbxGui.GetFontHeight(p, p2)
	if p == nil or p2 == nil then
		error("Font and FontSize must be non-nil")
	end

	local v = tonumber(p2.Name:match("%d+"))

	if p == Enum.Font.Legacy then
		return (math.ceil(v * 1.5))
	end

	return v
end

local function layoutGuiObjectsHelper(wrapperFrame, list, data)
	local y = wrapperFrame.AbsoluteSize.Y
	local v = wrapperFrame.AbsoluteSize.Y

	for _, guiObject in ipairs(list) do
		if guiObject:IsA("TextLabel") or guiObject:IsA("TextButton") then
			local isA = guiObject:IsA("TextLabel")
			local v2

			if isA then
				v2 = v - data.TextLabelPositionPadY
			else
				v2 = v - data.TextButtonPositionPadY
			end

			guiObject.Position = UDim2.new(guiObject.Position.X.Scale, guiObject.Position.X.Offset, 0, y - v2)
			guiObject.Size = UDim2.new(guiObject.Size.X.Scale, guiObject.Size.X.Offset, 0, v2)

			if guiObject.TextFits and guiObject.TextBounds.Y < v2 then
				guiObject.Visible = true

				if isA then
					guiObject.Size = UDim2.new(
						guiObject.Size.X.Scale,
						guiObject.Size.X.Offset,
						0,
						guiObject.TextBounds.Y + data.TextLabelSizePadY
					)
				else
					guiObject.Size = UDim2.new(
						guiObject.Size.X.Scale,
						guiObject.Size.X.Offset,
						0,
						guiObject.TextBounds.Y + data.TextButtonSizePadY
					)
				end

				while not guiObject.TextFits do
					guiObject.Size = UDim2.new(
						guiObject.Size.X.Scale,
						guiObject.Size.X.Offset,
						0,
						guiObject.AbsoluteSize.Y + 1
					)
				end

				local v3 = v2 - guiObject.AbsoluteSize.Y

				if isA then
					v = v3 - data.TextLabelPositionPadY
				else
					v = v3 - data.TextButtonPositionPadY
				end
			else
				guiObject.Visible = false
				v = -1
			end
		else
			guiObject.Position = UDim2.new(guiObject.Position.X.Scale, guiObject.Position.X.Offset, 0, y - v)
			v -= guiObject.AbsoluteSize.Y
			guiObject.Visible = v >= 0
		end
	end
end

function RbxGui.LayoutGuiObjects(guiObject, list, options)
	if not guiObject:IsA("GuiObject") then
		error("Frame must be a GuiObject")
	end

	for _, guiObject2 in ipairs(list) do
		if not guiObject2:IsA("GuiObject") then
			error("All elements that are layed out must be of type GuiObject")
		end
	end

	local v = options or {}

	if not v.TextLabelSizePadY then
		v.TextLabelSizePadY = 0
	end

	if not v.TextLabelPositionPadY then
		v.TextLabelPositionPadY = 0
	end

	if not v.TextButtonSizePadY then
		v.TextButtonSizePadY = 12
	end

	if not v.TextButtonPositionPadY then
		v.TextButtonPositionPadY = 2
	end

	local wrapperFrame = Instance.new("Frame")
	wrapperFrame.Name = "WrapperFrame"
	wrapperFrame.BackgroundTransparency = 1
	wrapperFrame.Size = UDim2.new(1, 0, 1, 0)
	wrapperFrame.Parent = guiObject

	for _, item in ipairs(list) do
		item.Parent = wrapperFrame
	end

	local function fn() -- 1 equivalent call inferred from this helper
		wait()
		layoutGuiObjectsHelper(wrapperFrame, list, v)
	end

	guiObject.Changed:connect(function(p)
		if p == "AbsoluteSize" then
			fn() -- inferred equivalent call
		end
	end)
	guiObject.AncestryChanged:connect(fn)

	layoutGuiObjectsHelper(wrapperFrame, list, v)
end

function RbxGui.CreateSlider(p, value, position)
	local sliderGui = Instance.new("Frame")
	sliderGui.Size = UDim2.new(1, 0, 1, 0)
	sliderGui.BackgroundTransparency = 1
	sliderGui.Name = "SliderGui"

	local sliderSteps = Instance.new("IntValue")
	sliderSteps.Name = "SliderSteps"
	sliderSteps.Value = p
	sliderSteps.Parent = sliderGui

	local areaSoak = Instance.new("TextButton")
	areaSoak.Name = "AreaSoak"
	areaSoak.Text = ""
	areaSoak.BackgroundTransparency = 1
	areaSoak.Active = false
	areaSoak.Size = UDim2.new(1, 0, 1, 0)
	areaSoak.Visible = false
	areaSoak.ZIndex = 4

	sliderGui.AncestryChanged:connect(function(_, p2)
		if p2 == nil then
			areaSoak.Parent = nil
			return
		end

		areaSoak.Parent = getLayerCollectorAncestor(sliderGui) -- inferred equivalent call
	end)

	local sliderPosition = Instance.new("IntValue")
	sliderPosition.Name = "SliderPosition"
	sliderPosition.Value = 0
	sliderPosition.Parent = sliderGui

	math.random(1, 100)

	local bar = Instance.new("TextButton")
	bar.Text = ""
	bar.AutoButtonColor = false
	bar.Name = "Bar"
	bar.BackgroundColor3 = Color3.new(0, 0, 0)

	if type(value) == "number" then
		bar.Size = UDim2.new(0, value, 0, 5)
	else
		bar.Size = UDim2.new(0, 200, 0, 5)
	end

	bar.BorderColor3 = Color3.new(95 / 255, 95 / 255, 95 / 255)
	bar.ZIndex = 2
	bar.Parent = sliderGui

	if
		position.X
		and position.X.Scale
		and position.X.Offset
		and position.Y
		and position.Y.Scale
		and position.Y.Offset
	then
		bar.Position = position
	end

	local slider = Instance.new("ImageButton")
	slider.Name = "Slider"
	slider.BackgroundTransparency = 1
	slider.Image = "rbxasset://textures/ui/Slider.png"
	slider.Position = UDim2.new(0, 0, 0.5, -10)
	slider.Size = UDim2.new(0, 20, 0, 20)
	slider.ZIndex = 3
	slider.Parent = bar

	local mouseMovedConnection = nil

	areaSoak.MouseLeave:connect(function()
		if areaSoak.Visible then
			cancelSlide(areaSoak) -- inferred equivalent call
		end
	end)
	areaSoak.MouseButton1Up:connect(function()
		if areaSoak.Visible then
			cancelSlide(areaSoak) -- inferred equivalent call
		end
	end)

	slider.MouseButton1Down:connect(function()
		areaSoak.Visible = true

		if mouseMovedConnection then
			mouseMovedConnection:disconnect()
		end

		mouseMovedConnection = areaSoak.MouseMoved:connect(function(p2, _)
			setSliderPos(p2, slider, sliderPosition, bar, p)
		end)
	end)

	slider.MouseButton1Up:connect(function()
		cancelSlide(areaSoak) -- inferred equivalent call
	end)

	sliderPosition.Changed:connect(function(_)
		sliderPosition.Value = math.min(p, (math.max(1, sliderPosition.Value)))
		local v = (sliderPosition.Value - 1) / (p - 1)
		slider.Position = UDim2.new(v, -slider.AbsoluteSize.X / 2, slider.Position.Y.Scale, slider.Position.Y.Offset)
	end)

	bar.MouseButton1Down:connect(function(p2, _)
		setSliderPos(p2, slider, sliderPosition, bar, p)
	end)

	return sliderGui, sliderPosition, sliderSteps
end

function RbxGui.CreateSliderNew(p, value, position)
	local sliderGui = Instance.new("Frame")
	sliderGui.Size = UDim2.new(1, 0, 1, 0)
	sliderGui.BackgroundTransparency = 1
	sliderGui.Name = "SliderGui"

	local sliderSteps = Instance.new("IntValue")
	sliderSteps.Name = "SliderSteps"
	sliderSteps.Value = p
	sliderSteps.Parent = sliderGui

	local areaSoak = Instance.new("TextButton")
	areaSoak.Name = "AreaSoak"
	areaSoak.Text = ""
	areaSoak.BackgroundTransparency = 1
	areaSoak.Active = false
	areaSoak.Size = UDim2.new(1, 0, 1, 0)
	areaSoak.Visible = false
	areaSoak.ZIndex = 6

	sliderGui.AncestryChanged:connect(function(_, p2)
		if p2 == nil then
			areaSoak.Parent = nil
			return
		end

		areaSoak.Parent = getLayerCollectorAncestor(sliderGui) -- inferred equivalent call
	end)

	local sliderPosition = Instance.new("IntValue")
	sliderPosition.Name = "SliderPosition"
	sliderPosition.Value = 0
	sliderPosition.Parent = sliderGui

	math.random(1, 100)

	local bar = Instance.new("ImageButton")
	bar.BackgroundTransparency = 1
	bar.Image = "rbxasset://textures/ui/Slider-BKG-Center.png"
	bar.Name = "Bar"
	local v = 200

	if type(value) == "number" then
		bar.Size = UDim2.new(0, value - 8, 0, 7)
		v = value - 8
	else
		bar.Size = UDim2.new(0, 200, 0, 7)
	end

	bar.ZIndex = 3
	bar.Parent = sliderGui

	if
		position.X
		and position.X.Scale
		and position.X.Offset
		and position.Y
		and position.Y.Scale
		and position.Y.Offset
	then
		bar.Position = position
	end

	local barLeft = bar:clone()
	barLeft.Name = "BarLeft"
	barLeft.Image = "rbxasset://textures/ui/Slider-BKG-Left-Cap.png"
	barLeft.Size = UDim2.new(0, 4, 0, 7)
	barLeft.Position = UDim2.new(position.X.Scale, position.X.Offset - 4, position.Y.Scale, position.Y.Offset)
	barLeft.Parent = sliderGui
	barLeft.ZIndex = 3

	local barRight = barLeft:clone()
	barRight.Name = "BarRight"
	barRight.Image = "rbxasset://textures/ui/Slider-BKG-Right-Cap.png"
	barRight.Position = UDim2.new(position.X.Scale, position.X.Offset + v, position.Y.Scale, position.Y.Offset)
	barRight.Parent = sliderGui

	local fillLeft = barLeft:clone()
	fillLeft.Name = "FillLeft"
	fillLeft.Image = "rbxasset://textures/ui/Slider-Fill-Left-Cap.png"
	fillLeft.Parent = sliderGui
	fillLeft.ZIndex = 4

	local fill = fillLeft:clone()
	fill.Name = "Fill"
	fill.Image = "rbxasset://textures/ui/Slider-Fill-Center.png"
	fill.Parent = bar
	fill.ZIndex = 4
	fill.Position = UDim2.new(0, 0, 0, 0)
	fill.Size = UDim2.new(0.5, 0, 1, 0)

	local slider = Instance.new("ImageButton")
	slider.Name = "Slider"
	slider.BackgroundTransparency = 1
	slider.Image = "rbxasset://textures/ui/slider_new_tab.png"
	slider.Position = UDim2.new(0, 0, 0.5, -14)
	slider.Size = UDim2.new(0, 28, 0, 28)
	slider.ZIndex = 5
	slider.Parent = bar

	local mouseMovedConnection = nil

	areaSoak.MouseLeave:connect(function()
		if areaSoak.Visible then
			cancelSlide(areaSoak) -- inferred equivalent call
		end
	end)
	areaSoak.MouseButton1Up:connect(function()
		if areaSoak.Visible then
			cancelSlide(areaSoak) -- inferred equivalent call
		end
	end)

	slider.MouseButton1Down:connect(function()
		areaSoak.Visible = true

		if mouseMovedConnection then
			mouseMovedConnection:disconnect()
		end

		mouseMovedConnection = areaSoak.MouseMoved:connect(function(p2, _)
			setSliderPos(p2, slider, sliderPosition, bar, p)
		end)
	end)

	slider.MouseButton1Up:connect(function()
		cancelSlide(areaSoak) -- inferred equivalent call
	end)

	sliderPosition.Changed:connect(function(_)
		sliderPosition.Value = math.min(p, (math.max(1, sliderPosition.Value)))
		local v2 = (sliderPosition.Value - 1) / (p - 1)
		slider.Position = UDim2.new(v2, -slider.AbsoluteSize.X / 2, slider.Position.Y.Scale, slider.Position.Y.Offset)
		fill.Size = UDim2.new(v2, 0, 1, 0)
	end)

	bar.MouseButton1Down:connect(function(p2, _)
		setSliderPos(p2, slider, sliderPosition, bar, p)
	end)

	fill.MouseButton1Down:connect(function(p2, _)
		setSliderPos(p2, slider, sliderPosition, bar, p)
	end)

	fillLeft.MouseButton1Down:connect(function(p2, _)
		setSliderPos(p2, slider, sliderPosition, bar, p)
	end)

	return sliderGui, sliderPosition, sliderSteps
end

function RbxGui.CreateTrueScrollingFrame()
	local scrollingFrame = Instance.new("Frame")
	scrollingFrame.Name = "ScrollingFrame"
	scrollingFrame.Active = true
	scrollingFrame.Size = UDim2.new(1, 0, 1, 0)
	scrollingFrame.ClipsDescendants = true

	local controlFrame = Instance.new("Frame")
	controlFrame.Name = "ControlFrame"
	controlFrame.BackgroundTransparency = 1
	controlFrame.Size = UDim2.new(0, 18, 1, 0)
	controlFrame.Position = UDim2.new(1, -20, 0, 0)
	controlFrame.Parent = scrollingFrame

	local scrollBottom = Instance.new("BoolValue")
	scrollBottom.Value = false
	scrollBottom.Name = "ScrollBottom"
	scrollBottom.Parent = controlFrame

	local scrollUp = Instance.new("BoolValue")
	scrollUp.Value = false
	scrollUp.Name = "scrollUp"
	scrollUp.Parent = controlFrame

	local scrollUpButton = Instance.new("TextButton")
	scrollUpButton.Name = "ScrollUpButton"
	scrollUpButton.Text = ""
	scrollUpButton.AutoButtonColor = false
	scrollUpButton.BackgroundColor3 = Color3.new(0, 0, 0)
	scrollUpButton.BorderColor3 = Color3.new(1, 1, 1)
	scrollUpButton.BackgroundTransparency = 0.5
	scrollUpButton.Size = UDim2.new(0, 18, 0, 18)
	scrollUpButton.ZIndex = 2
	scrollUpButton.Parent = controlFrame
	local y = nil
	local v = nil
	local flag = false
	local mouseMovedConnection = nil
	local mouseButton1UpConnection = nil
	local v2 = {}

	for i = 1, 6 do
		local frame = Instance.new("Frame")
		frame.BorderColor3 = Color3.new(1, 1, 1)
		frame.Name = "tri" .. tostring(i)
		frame.ZIndex = 3
		frame.BackgroundTransparency = 0.5
		frame.Size = UDim2.new(0, 12 - (i - 1) * 2, 0, 0)
		frame.Position = UDim2.new(0, i - 1 + 3, 0.5, 2 - (i - 1))
		frame.Parent = scrollUpButton
	end

	scrollUpButton.MouseEnter:connect(function()
		scrollUpButton.BackgroundTransparency = 0.1
		local children = scrollUpButton:GetChildren()

		for i = 1, #children do
			children[i].BackgroundTransparency = 0.1
		end
	end)
	scrollUpButton.MouseLeave:connect(function()
		scrollUpButton.BackgroundTransparency = 0.5
		local children = scrollUpButton:GetChildren()

		for i = 1, #children do
			children[i].BackgroundTransparency = 0.5
		end
	end)

	local scrollDownButton = scrollUpButton:clone()
	scrollDownButton.Name = "ScrollDownButton"
	scrollDownButton.Position = UDim2.new(0, 0, 1, -18)
	local children = scrollDownButton:GetChildren()

	for i = 1, #children do
		children[i].Position = UDim2.new(0, i - 1 + 3, 0.5, i - 1 + -2)
	end

	scrollDownButton.MouseEnter:connect(function()
		scrollDownButton.BackgroundTransparency = 0.1
		local children2 = scrollDownButton:GetChildren()

		for i = 1, #children2 do
			children2[i].BackgroundTransparency = 0.1
		end
	end)
	scrollDownButton.MouseLeave:connect(function()
		scrollDownButton.BackgroundTransparency = 0.5
		local children2 = scrollDownButton:GetChildren()

		for i = 1, #children2 do
			children2[i].BackgroundTransparency = 0.5
		end
	end)
	scrollDownButton.Parent = controlFrame

	local scrollTrack = Instance.new("Frame")
	scrollTrack.Name = "ScrollTrack"
	scrollTrack.BackgroundTransparency = 1
	scrollTrack.Size = UDim2.new(0, 18, 1, -38)
	scrollTrack.Position = UDim2.new(0, 0, 0, 19)
	scrollTrack.Parent = controlFrame

	local scrollBar = Instance.new("TextButton")
	scrollBar.BackgroundColor3 = Color3.new(0, 0, 0)
	scrollBar.BorderColor3 = Color3.new(1, 1, 1)
	scrollBar.BackgroundTransparency = 0.5
	scrollBar.AutoButtonColor = false
	scrollBar.Text = ""
	scrollBar.Active = true
	scrollBar.Name = "ScrollBar"
	scrollBar.ZIndex = 2
	scrollBar.BackgroundTransparency = 0.5
	scrollBar.Size = UDim2.new(0, 18, 0.1, 0)
	scrollBar.Position = UDim2.new(0, 0, 0, 0)
	scrollBar.Parent = scrollTrack

	local scrollNub = Instance.new("Frame")
	scrollNub.Name = "ScrollNub"
	scrollNub.BorderColor3 = Color3.new(1, 1, 1)
	scrollNub.Size = UDim2.new(0, 10, 0, 0)
	scrollNub.Position = UDim2.new(0.5, -5, 0.5, 0)
	scrollNub.ZIndex = 2
	scrollNub.BackgroundTransparency = 0.5
	scrollNub.Parent = scrollBar

	local clone = scrollNub:clone()
	clone.Position = UDim2.new(0.5, -5, 0.5, -2)
	clone.Parent = scrollBar

	local clone2 = scrollNub:clone()
	clone2.Position = UDim2.new(0.5, -5, 0.5, 2)
	clone2.Parent = scrollBar

	scrollBar.MouseEnter:connect(function()
		scrollBar.BackgroundTransparency = 0.1
		scrollNub.BackgroundTransparency = 0.1
		clone.BackgroundTransparency = 0.1
		clone2.BackgroundTransparency = 0.1
	end)
	scrollBar.MouseLeave:connect(function()
		scrollBar.BackgroundTransparency = 0.5
		scrollNub.BackgroundTransparency = 0.5
		clone.BackgroundTransparency = 0.5
		clone2.BackgroundTransparency = 0.5
	end)

	local mouseDrag = Instance.new("ImageButton")
	mouseDrag.Active = false
	mouseDrag.Size = UDim2.new(1.5, 0, 1.5, 0)
	mouseDrag.AutoButtonColor = false
	mouseDrag.BackgroundTransparency = 1
	mouseDrag.Name = "mouseDrag"
	mouseDrag.Position = UDim2.new(-0.25, 0, -0.25, 0)
	mouseDrag.ZIndex = 10

	local function positionScrollBar(_, p, p2): boolean
		local position = scrollBar.Position

		if p < scrollTrack.AbsolutePosition.y then
			scrollBar.Position = UDim2.new(scrollBar.Position.X.Scale, scrollBar.Position.X.Offset, 0, 0)
			return position ~= scrollBar.Position
		end

		local v3 = scrollBar.AbsoluteSize.Y / scrollTrack.AbsoluteSize.Y

		if scrollTrack.AbsolutePosition.y + scrollTrack.AbsoluteSize.y < p then
			scrollBar.Position = UDim2.new(scrollBar.Position.X.Scale, scrollBar.Position.X.Offset, 1 - v3, 0)
			return position ~= scrollBar.Position
		end

		local v4 = (p - scrollTrack.AbsolutePosition.y - p2) / scrollTrack.AbsoluteSize.y

		if v4 + v3 > 1 then
			v4 = 1 - v3
			scrollBottom.Value = true
			scrollUp.Value = false
		elseif v4 <= 0 then
			scrollUp.Value = true
			scrollBottom.Value = false
			v4 = 0
		else
			scrollUp.Value = false
			scrollBottom.Value = false
		end

		scrollBar.Position = UDim2.new(scrollBar.Position.X.Scale, scrollBar.Position.X.Offset, v4, 0)

		return position ~= scrollBar.Position
	end

	local function drillDownSetHighLow(guiObject)
		if
			not (guiObject and guiObject:IsA("GuiObject"))
			or guiObject == controlFrame
			or guiObject:IsDescendantOf(controlFrame)
		then
			return
		end

		if not guiObject.Visible then
			return
		end

		if y and y > guiObject.AbsolutePosition.Y then
			y = guiObject.AbsolutePosition.Y
		elseif not y then
			y = guiObject.AbsolutePosition.Y
		end

		if v and v < guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y then
			v = guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y
		elseif not v then
			v = guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y
		end

		local children2 = guiObject:GetChildren()

		for i = 1, #children2 do
			drillDownSetHighLow(children2[i])
		end
	end

	local function resetHighLow() -- 2 equivalent calls inferred from this helper
		local children2 = scrollingFrame:GetChildren()

		for i = 1, #children2 do
			drillDownSetHighLow(children2[i])
		end
	end

	local function recalculate()
		flag = true
		local v3

		if not (scrollBar.Position.Y.Scale > 0) then
			v3 = 0
		elseif not scrollBar.Visible then
			v3 = 0
		else
			v3 = scrollBar.Position.Y.Scale / ((scrollTrack.AbsoluteSize.Y - scrollBar.AbsoluteSize.Y) / scrollTrack.AbsoluteSize.Y)
		end

		local v4 = v3 > 0.99 and 1 or v3
		local v5 = (scrollingFrame.AbsoluteSize.Y - (v - y)) * v4

		local children2 = scrollingFrame:GetChildren()

		for i = 1, #children2 do
			if children2[i] ~= controlFrame then
				children2[i].Position = UDim2.new(
					children2[i].Position.X.Scale,
					children2[i].Position.X.Offset,
					0,
					math.ceil(children2[i].AbsolutePosition.Y) - math.ceil(y) + v5
				)
			end
		end

		y = nil
		v = nil
		resetHighLow() -- inferred equivalent call
		flag = false
	end

	local function setSliderSizeAndPosition()
		if not (v and y) then
			return
		end

		local v3 = math.abs(v - y)

		if v3 == 0 then
			scrollBar.Visible = false
			scrollDownButton.Visible = false
			scrollUpButton.Visible = false

			if mouseMovedConnection then
				mouseMovedConnection:disconnect()
				mouseMovedConnection = nil
			end

			if mouseButton1UpConnection then
				mouseButton1UpConnection:disconnect()
				mouseButton1UpConnection = nil
			end
		else
			local v4 = scrollingFrame.AbsoluteSize.Y / v3

			if v4 >= 1 then
				scrollBar.Visible = false
				scrollDownButton.Visible = false
				scrollUpButton.Visible = false
				recalculate()
			else
				scrollBar.Visible = true
				scrollDownButton.Visible = true
				scrollUpButton.Visible = true

				scrollBar.Size = UDim2.new(scrollBar.Size.X.Scale, scrollBar.Size.X.Offset, v4, 0)
			end

			local v5 = (scrollingFrame.AbsolutePosition.Y - y) / v3
			scrollBar.Position = UDim2.new(
				scrollBar.Position.X.Scale,
				scrollBar.Position.X.Offset,
				v5,
				-scrollBar.AbsoluteSize.X / 2
			)

			if scrollBar.AbsolutePosition.y < scrollTrack.AbsolutePosition.y then
				scrollBar.Position = UDim2.new(scrollBar.Position.X.Scale, scrollBar.Position.X.Offset, 0, 0)
			end

			if scrollBar.AbsolutePosition.y + scrollBar.AbsoluteSize.Y > scrollTrack.AbsolutePosition.y + scrollTrack.AbsoluteSize.y then
				local v6 = scrollBar.AbsoluteSize.Y / scrollTrack.AbsoluteSize.Y
				scrollBar.Position = UDim2.new(scrollBar.Position.X.Scale, scrollBar.Position.X.Offset, 1 - v6, 0)
			end
		end
	end

	local flag2 = false
	local function doScrollUp() -- 2 equivalent calls inferred from this helper
		if flag2 then
			return
		end

		flag2 = true

		if positionScrollBar(0, scrollBar.AbsolutePosition.Y - 7, 0) then
			recalculate()
		end

		flag2 = false
	end

	local flag3 = false
	local function doScrollDown() -- 2 equivalent calls inferred from this helper
		if flag3 then
			return
		end

		flag3 = true

		if positionScrollBar(0, scrollBar.AbsolutePosition.Y + 7, 0) then
			recalculate()
		end

		flag3 = false
	end

	local function scrollUp2(p)
		if scrollUpButton.Active then
			scrollStamp = tick()
			local scrollStamp2 = scrollStamp
			local mouseButton1UpConnection2 = nil
			mouseButton1UpConnection2 = mouseDrag.MouseButton1Up:connect(function()
				scrollStamp = tick()
				mouseDrag.Parent = nil
				mouseButton1UpConnection2:disconnect()
			end)
			mouseDrag.Parent = getLayerCollectorAncestor(scrollBar) -- inferred equivalent call
			doScrollUp() -- inferred equivalent call
			wait(0.2)
			local lastTime = tick()
			local v3 = 0.1

			while scrollStamp == scrollStamp2 do
				doScrollUp() -- inferred equivalent call

				if p and scrollBar.AbsolutePosition.y < p or not scrollUpButton.Active then
					break
				end

				v3 = tick() - lastTime > 5 and 0 or tick() - lastTime > 2 and 0.06 or v3

				wait(v3)
			end
		end
	end

	local function scrollDown(p)
		if scrollDownButton.Active then
			scrollStamp = tick()
			local scrollStamp2 = scrollStamp
			local mouseButton1UpConnection2 = nil
			mouseButton1UpConnection2 = mouseDrag.MouseButton1Up:connect(function()
				scrollStamp = tick()
				mouseDrag.Parent = nil
				mouseButton1UpConnection2:disconnect()
			end)
			mouseDrag.Parent = getLayerCollectorAncestor(scrollBar) -- inferred equivalent call
			doScrollDown() -- inferred equivalent call
			wait(0.2)
			local lastTime = tick()
			local v3 = 0.1

			while scrollStamp == scrollStamp2 do
				doScrollDown() -- inferred equivalent call

				if p and p < scrollBar.AbsolutePosition.y + scrollBar.AbsoluteSize.x or not scrollDownButton.Active then
					break
				end

				v3 = tick() - lastTime > 5 and 0 or tick() - lastTime > 2 and 0.06 or v3

				wait(v3)
			end
		end
	end

	scrollBar.MouseButton1Down:connect(function(_, p)
		if scrollBar.Active then
			scrollStamp = tick()
			local v3 = p - scrollBar.AbsolutePosition.y

			if mouseMovedConnection then
				mouseMovedConnection:disconnect()
				mouseMovedConnection = nil
			end

			if mouseButton1UpConnection then
				mouseButton1UpConnection:disconnect()
				mouseButton1UpConnection = nil
			end

			local flag4 = false
			mouseMovedConnection = mouseDrag.MouseMoved:connect(function(p2, p3)
				if flag4 then
					return
				end

				flag4 = true

				if positionScrollBar(p2, p3, v3) then
					recalculate()
				end

				flag4 = false
			end)
			mouseButton1UpConnection = mouseDrag.MouseButton1Up:connect(function()
				scrollStamp = tick()
				mouseDrag.Parent = nil
				mouseMovedConnection:disconnect()
				mouseMovedConnection = nil
				mouseButton1UpConnection:disconnect()
				drag = nil
			end)
			mouseDrag.Parent = getLayerCollectorAncestor(scrollBar) -- inferred equivalent call
		end
	end)

	scrollUpButton.MouseButton1Down:connect(function()
		scrollUp2()
	end)
	scrollUpButton.MouseButton1Up:connect(function()
		scrollStamp = tick()
	end)

	scrollDownButton.MouseButton1Up:connect(function()
		scrollStamp = tick()
	end)
	scrollDownButton.MouseButton1Down:connect(function()
		scrollDown()
	end)

	scrollBar.MouseButton1Up:connect(function()
		scrollStamp = tick()
	end)

	local function heightCheck(p)
		if v then
			local v3 = p.AbsolutePosition.Y + p.AbsoluteSize.Y

			if v < v3 then
				v = p.AbsolutePosition.Y + p.AbsoluteSize.Y
			elseif not v then
				v = p.AbsolutePosition.Y + p.AbsoluteSize.Y
			end
		elseif not v then
			v = p.AbsolutePosition.Y + p.AbsoluteSize.Y
		end

		setSliderSizeAndPosition()
	end

	local function highLowRecheck() -- 4 equivalent calls inferred from this helper
		local v3 = y
		local v4 = v
		y = nil
		v = nil
		resetHighLow() -- inferred equivalent call

		if y ~= v3 or v ~= v4 then
			setSliderSizeAndPosition()
		end
	end

	local function descendantChanged(guiObject, p) -- 1 equivalent call inferred from this helper
		if flag or not guiObject.Visible then
			return
		end

		if p == "Size" or p == "Position" then
			wait()
			highLowRecheck() -- inferred equivalent call
		end
	end

	scrollingFrame.DescendantAdded:connect(function(guiObject)
		if not guiObject:IsA("GuiObject") then
			return
		end

		if guiObject.Visible then
			wait()
			highLowRecheck() -- inferred equivalent call
		end

		v2[guiObject] = guiObject.Changed:connect(function(p)
			descendantChanged(guiObject, p) -- inferred equivalent call
		end)
	end)

	scrollingFrame.DescendantRemoving:connect(function(guiObject)
		if not guiObject:IsA("GuiObject") then
			return
		end

		if v2[guiObject] then
			v2[guiObject]:disconnect()
			v2[guiObject] = nil
		end

		wait()
		highLowRecheck() -- inferred equivalent call
	end)

	scrollingFrame.Changed:connect(function(p)
		if p == "AbsoluteSize" then
			if not (v and y) then
				return
			end

			highLowRecheck() -- inferred equivalent call
			setSliderSizeAndPosition()
		end
	end)

	return scrollingFrame, controlFrame
end

function RbxGui.CreateScrollingFrame(list, p)
	local scrollingFrame = Instance.new("Frame")
	scrollingFrame.Name = "ScrollingFrame"
	scrollingFrame.BackgroundTransparency = 1
	scrollingFrame.Size = UDim2.new(1, 0, 1, 0)

	local scrollUpButton = Instance.new("ImageButton")
	scrollUpButton.Name = "ScrollUpButton"
	scrollUpButton.BackgroundTransparency = 1
	scrollUpButton.Image = "rbxasset://textures/ui/scrollbuttonUp.png"
	scrollUpButton.Size = UDim2.new(0, 17, 0, 17)

	local scrollDownButton = Instance.new("ImageButton")
	scrollDownButton.Name = "ScrollDownButton"
	scrollDownButton.BackgroundTransparency = 1
	scrollDownButton.Image = "rbxasset://textures/ui/scrollbuttonDown.png"
	scrollDownButton.Size = UDim2.new(0, 17, 0, 17)

	local scrollBar = Instance.new("ImageButton")
	scrollBar.Name = "ScrollBar"
	scrollBar.Image = "rbxasset://textures/ui/scrollbar.png"
	scrollBar.BackgroundTransparency = 1
	scrollBar.Size = UDim2.new(0, 18, 0, 150)

	local v = 0

	local scrollDrag = Instance.new("ImageButton")
	scrollDrag.Image = "https://www.roblox.com/asset/?id=61367186"
	scrollDrag.Size = UDim2.new(1, 0, 0, 16)
	scrollDrag.BackgroundTransparency = 1
	scrollDrag.Name = "ScrollDrag"
	scrollDrag.Active = true
	scrollDrag.Parent = scrollBar

	local mouseDrag = Instance.new("ImageButton")
	mouseDrag.Active = false
	mouseDrag.Size = UDim2.new(1.5, 0, 1.5, 0)
	mouseDrag.AutoButtonColor = false
	mouseDrag.BackgroundTransparency = 1
	mouseDrag.Name = "mouseDrag"
	mouseDrag.Position = UDim2.new(-0.25, 0, -0.25, 0)
	mouseDrag.ZIndex = 10

	local v2 = not (p and tostring(p)) and "simple" or p

	local v3 = 1
	local v4 = 0
	local count = 0

	local function fn()
		count = 0
		local v5 = {}

		if list then
			for _, item in ipairs(list) do
				if item.Parent == scrollingFrame then
					table.insert(v5, item)
				end
			end
		else
			local children = scrollingFrame:GetChildren()

			if children then
				for _, guiObject in ipairs(children) do
					if guiObject:IsA("GuiObject") then
						table.insert(v5, guiObject)
					end
				end
			end
		end

		if #v5 == 0 then
			scrollUpButton.Active = false
			scrollDownButton.Active = false
			scrollDrag.Active = false
			v3 = 1
		else
			if v3 > #v5 then
				v3 = #v5
			end

			if v3 < 1 then
				v3 = 1
			end

			local y = scrollingFrame.AbsoluteSize.Y
			local y2 = scrollingFrame.AbsoluteSize.Y

			local x = scrollingFrame.AbsoluteSize.X

			local _ = #v5

			local v6 = v3
			local total = 0
			local v7 = 0
			local v8 = 0
			local count2 = 0

			while v6 <= #v5 and total < y do
				v7 += v5[v6].AbsoluteSize.X

				if x <= v7 then
					total += v8

					v7 = v5[v6].AbsoluteSize.X
					v8 = 0
				end

				if v8 < v5[v6].AbsoluteSize.Y then
					v8 = v5[v6].AbsoluteSize.Y
				end

				v6 += 1
			end

			local v9 = total + v8

			local v10 = v3 - 1
			local v11 = 0
			local v12 = 0

			while v9 + v11 < y and v10 >= 1 do
				v12 += v5[v10].AbsoluteSize.X
				count2 += 1

				if x <= v12 then
					v4 = count2 - 1
					count2 = 0
					v12 = v5[v10].AbsoluteSize.X

					if not (v9 + v11 <= y) then
						break
					end

					v9 += v11

					if v3 <= v4 then
						v3 = 1
						break
					end

					v3 -= v4
					v11 = 0
				end

				if v11 < v5[v10].AbsoluteSize.Y then
					v11 = v5[v10].AbsoluteSize.Y
				end

				v10 -= 1
			end

			if v10 == 0 and v9 + v11 <= y then
				v3 = 1
			end

			local total2 = 0

			local count3 = 0
			local flag = true
			local v13 = 0
			local v14, v15

			if v5[1] then
				v14 = math.ceil(math.floor((math.fmod(y, v5[1].AbsoluteSize.X))) / 2)
				v15 = math.ceil(math.floor((math.fmod(x, v5[1].AbsoluteSize.Y))) / 2)
			else
				v15 = 0
			end

			for i, v16 in ipairs(v5) do
				if i < v3 then
					v16.Visible = false
				elseif y2 < 0 then
					v16.Visible = false
				else
					if flag then
						count3 += 1
					end

					if x <= total2 + v16.AbsoluteSize.X then
						if flag then
							v4 = count3 - 1
							flag = false
						end

						y2 -= v16.AbsoluteSize.Y
						total2 = 0
					end

					v16.Position = UDim2.new(v16.Position.X.Scale, total2 + v15, 0, y - y2 + v14)
					total2 += v16.AbsoluteSize.X
					v16.Visible = y2 - v16.AbsoluteSize.Y >= 0

					if v16.Visible then
						count += 1
					end

					v13 = v16.AbsoluteSize
				end
			end

			scrollUpButton.Active = v3 > 1

			if v13 == 0 then
				scrollDownButton.Active = false
			else
				scrollDownButton.Active = y2 - v13.Y < 0
			end

			local v16 = #v5
			scrollDrag.Active = count < v16
			scrollDrag.Visible = scrollDrag.Active
		end
	end

	local function fn2()
		local v5 = {}
		count = 0

		if list then
			for _, item in ipairs(list) do
				if item.Parent == scrollingFrame then
					table.insert(v5, item)
				end
			end
		else
			local children = scrollingFrame:GetChildren()

			if children then
				for _, guiObject in ipairs(children) do
					if guiObject:IsA("GuiObject") then
						table.insert(v5, guiObject)
					end
				end
			end
		end

		if #v5 == 0 then
			scrollUpButton.Active = false
			scrollDownButton.Active = false
			scrollDrag.Active = false
			v3 = 1
		else
			if v3 > #v5 then
				v3 = #v5
			end

			local y = scrollingFrame.AbsoluteSize.Y
			local y2 = scrollingFrame.AbsoluteSize.Y

			local count2 = #v5
			local total = 0

			while total < y and count2 >= 1 do
				if v3 <= count2 then
					total += v5[count2].AbsoluteSize.Y
				else
					if not (total + v5[count2].AbsoluteSize.Y <= y) then
						break
					end

					total += v5[count2].AbsoluteSize.Y

					if v3 <= 1 then
						v3 = 1
						break
					end

					v3 -= 1
				end

				count2 -= 1
			end

			for i, v6 in ipairs(v5) do
				if i < v3 then
					v6.Visible = false
				elseif y2 < 0 then
					v6.Visible = false
				else
					v6.Position = UDim2.new(v6.Position.X.Scale, v6.Position.X.Offset, 0, y - y2)
					y2 -= v6.AbsoluteSize.Y

					if y2 >= 0 then
						v6.Visible = true
						count += 1
					else
						v6.Visible = false
					end
				end
			end

			scrollUpButton.Active = v3 > 1
			scrollDownButton.Active = y2 < 0
			local v6 = #v5
			scrollDrag.Active = count < v6
			scrollDrag.Visible = scrollDrag.Active
		end
	end

	local function fn3()
		local count2 = 0
		local children = scrollingFrame:GetChildren()

		if children then
			for _, guiObject in ipairs(children) do
				if guiObject:IsA("GuiObject") then
					count2 += 1
				end
			end
		end

		if not scrollDrag.Parent then
			return
		end

		local v5 = scrollDrag.Parent.AbsoluteSize.y * (1 / (count2 - count + 1))
		local v6 = v5 < 16 and 16 or v5
		scrollDrag.Size = UDim2.new(scrollDrag.Size.X.Scale, scrollDrag.Size.X.Offset, scrollDrag.Size.Y.Scale, v6)

		local v7 = (v3 - 1) / (count2 - count)

		local v8 = v7 > 1 and 1 or v7 < 0 and 0 or v7

		local v9 = v8 == 0 and 0 or v8 * scrollBar.AbsoluteSize.y - v8 * scrollDrag.AbsoluteSize.y

		scrollDrag.Position = UDim2.new(
			scrollDrag.Position.X.Scale,
			scrollDrag.Position.X.Offset,
			scrollDrag.Position.Y.Scale,
			v9
		)
	end

	local flag = false
	local function fn4()
		if flag then
			return
		end

		flag = true
		wait()
		local success = nil
		local result = nil

		if v2 == "grid" then
			success, result = pcall(function()
				fn()
			end)
		elseif v2 == "simple" then
			success, result = pcall(function()
				fn2()
			end)
		end

		if not success then
			print(result)
		end

		fn3()
		flag = false
	end

	local function fn5() -- 2 equivalent calls inferred from this helper
		v3 -= v4

		if v3 < 1 then
			v3 = 1
		end

		fn4(nil)
	end

	local function fn6(p2)
		if scrollUpButton.Active then
			v = tick()
			local v5 = v
			local mouseButton1UpConnection = nil
			mouseButton1UpConnection = mouseDrag.MouseButton1Up:connect(function()
				v = tick()
				mouseDrag.Parent = nil
				mouseButton1UpConnection:disconnect()
			end)
			mouseDrag.Parent = getLayerCollectorAncestor(scrollBar) -- inferred equivalent call
			fn5() -- inferred equivalent call
			wait(0.2)
			local lastTime = tick()
			local v6 = 0.1

			while v == v5 do
				fn5() -- inferred equivalent call

				if p2 and scrollDrag.AbsolutePosition.y < p2 or not scrollUpButton.Active then
					break
				end

				v6 = tick() - lastTime > 5 and 0 or tick() - lastTime > 2 and 0.06 or v6

				wait(v6)
			end
		end
	end

	local function fn7() -- 2 equivalent calls inferred from this helper
		v3 += v4
		fn4(nil)
	end

	local function fn8(p2)
		if scrollDownButton.Active then
			v = tick()
			local v5 = v
			local mouseButton1UpConnection = nil
			mouseButton1UpConnection = mouseDrag.MouseButton1Up:connect(function()
				v = tick()
				mouseDrag.Parent = nil
				mouseButton1UpConnection:disconnect()
			end)
			mouseDrag.Parent = getLayerCollectorAncestor(scrollBar) -- inferred equivalent call
			fn7() -- inferred equivalent call
			wait(0.2)
			local lastTime = tick()
			local v6 = 0.1

			while v == v5 do
				fn7() -- inferred equivalent call

				if
					p2 and p2 < scrollDrag.AbsolutePosition.y + scrollDrag.AbsoluteSize.x
					or not scrollDownButton.Active
				then
					break
				end

				v6 = tick() - lastTime > 5 and 0 or tick() - lastTime > 2 and 0.06 or v6

				wait(v6)
			end
		end
	end

	scrollDrag.MouseButton1Down:connect(function(_, p2)
		if scrollDrag.Active then
			v = tick()
			local v5 = p2 - scrollDrag.AbsolutePosition.y

			local mouseButton1UpConnection = nil
			local mouseMovedConnection = mouseDrag.MouseMoved:connect(function(_, p3)
				local y = scrollBar.AbsolutePosition.y
				local y2 = scrollBar.AbsoluteSize.y

				local y3 = scrollDrag.AbsoluteSize.y
				local v6 = y + y2 - y3
				p3 -= v5
				p3 = p3 < y and y or v6 < p3 and v6 or p3
				local v7 = p3 - y

				local count2 = 0
				local children = scrollingFrame:GetChildren()

				if children then
					for _, guiObject in ipairs(children) do
						if guiObject:IsA("GuiObject") then
							count2 += 1
						end
					end
				end

				local v8 = v7 / (y2 - y3)
				local v9 = v4
				local v10 = math.floor(v8 * (count2 - (count - 1)) + 0.5) + v9

				if v10 < v3 then
					v9 = -v9
				end

				v3 = v10 < 1 and 1 or v10
				fn4(nil)
			end)
			mouseButton1UpConnection = mouseDrag.MouseButton1Up:connect(function()
				v = tick()
				mouseDrag.Parent = nil
				mouseMovedConnection:disconnect()
				mouseMovedConnection = nil
				mouseButton1UpConnection:disconnect()
				drag = nil
			end)
			mouseDrag.Parent = getLayerCollectorAncestor(scrollBar) -- inferred equivalent call
		end
	end)

	scrollUpButton.MouseButton1Down:connect(function()
		fn6()
	end)
	scrollUpButton.MouseButton1Up:connect(function()
		v = tick()
	end)

	scrollDownButton.MouseButton1Up:connect(function()
		v = tick()
	end)
	scrollDownButton.MouseButton1Down:connect(function()
		fn8()
	end)

	scrollBar.MouseButton1Up:connect(function()
		v = tick()
	end)
	scrollBar.MouseButton1Down:connect(function(_, p2)
		if scrollDrag.AbsoluteSize.y + scrollDrag.AbsolutePosition.y < p2 then
			fn8(p2)
		elseif p2 < scrollDrag.AbsolutePosition.y then
			fn6(p2)
		end
	end)

	scrollingFrame.ChildAdded:connect(function()
		fn4(nil)
	end)

	scrollingFrame.ChildRemoved:connect(function()
		fn4(nil)
	end)

	scrollingFrame.Changed:connect(function(p2)
		if p2 == "AbsoluteSize" then
			fn4(nil)
		end
	end)
	scrollingFrame.AncestryChanged:connect(function()
		fn4(nil)
	end)

	return scrollingFrame, scrollUpButton, scrollDownButton, fn4, scrollBar
end

local function binaryGrow(p, p2, fn)
	if p2 < p then
		return p
	end

	local v = p

	while p <= p2 do
		local v2 = p + math.floor((p2 - p) / 2)

		if fn(v2) and (v == nil or v < v2) then
			p = v2 + 1
			v = v2
		else
			p2 = v2 - 1
		end
	end

	return v
end

local function binaryShrink(p, p2, fn)
	if p2 < p then
		return p
	end

	local v = p2

	while p <= p2 do
		local v2 = p + math.floor((p2 - p) / 2)

		if fn(v2) and (v == nil or v2 < v) then
			p2 = v2 - 1
			v = v2
		else
			p = v2 + 1
		end
	end

	return v
end

local function getGuiOwner(parent)
	while parent ~= nil do
		if parent:IsA("ScreenGui") or parent:IsA("BillboardGui") then
			return parent
		end

		parent = parent.Parent
	end

	return nil
end

function RbxGui:AutoTruncateTextObject()
	local text = self.Text

	local clone = self:Clone()
	clone.Name = "Full" .. self.Name
	clone.BorderSizePixel = 0
	clone.BackgroundTransparency = 0
	clone.Text = text
	clone.TextXAlignment = Enum.TextXAlignment.Center
	clone.Position = UDim2.new(0, -3, 0, 0)
	clone.Size = UDim2.new(0, 100, 1, 0)
	clone.Visible = false
	clone.Parent = self

	local text2 = nil
	local mouseEnterConnection = nil
	local mouseLeaveConnection = nil

	local function fn()
		if getGuiOwner(self) == nil then
			return
		end

		self.Text = text

		if self.TextFits then
			if mouseEnterConnection then
				mouseEnterConnection:disconnect()
				mouseEnterConnection = nil
			end

			if mouseLeaveConnection then
				mouseLeaveConnection:disconnect()
				mouseLeaveConnection = nil
			end
		else
			local v = string.len(text)
			self.Text = text .. "~"

			local v2 = binaryGrow(0, v, function(p)
				if p == 0 then
					self.Text = "~"
				else
					self.Text = string.sub(text, 1, p) .. "~"
				end

				return self.TextFits
			end)

			text2 = string.sub(text, 1, v2) .. "~"
			self.Text = text2

			if not clone.TextFits then
				clone.Size = UDim2.new(0, 10000, 1, 0)
			end

			local v3 = binaryShrink(self.AbsoluteSize.X, clone.AbsoluteSize.X, function(p)
				clone.Size = UDim2.new(0, p, 1, 0)
				return clone.TextFits
			end)

			clone.Size = UDim2.new(0, v3 + 6, 1, 0)

			if mouseEnterConnection == nil then
				mouseEnterConnection = self.MouseEnter:connect(function()
					clone.ZIndex = self.ZIndex + 1
					clone.Visible = true
				end)
			end

			if mouseLeaveConnection == nil then
				mouseLeaveConnection = self.MouseLeave:connect(function()
					clone.Visible = false
				end)
			end
		end
	end
	self.AncestryChanged:connect(fn)
	self.Changed:connect(function(p)
		if p == "AbsoluteSize" then
			fn()
		end
	end)

	fn()

	local function changeText(p)
		text = p
		clone.Text = text
		fn()
	end

	return self, changeText
end

local function TransitionTutorialPages(state, state2, transitionFrame, currentTutorialPage)
	if state then
		state.Visible = false

		if transitionFrame.Visible == false then
			transitionFrame.Size = state.Size
			transitionFrame.Position = state.Position
		end
	elseif transitionFrame.Visible == false then
		transitionFrame.Size = UDim2.new(0, 50, 0, 50)
		transitionFrame.Position = UDim2.new(0.5, -25, 0.5, -25)
	end

	transitionFrame.Visible = true
	currentTutorialPage.Value = nil
	local v, v2

	if state2 then
		state2.Visible = true

		v = state2.Size
		v2 = state2.Position

		state2.Visible = false
	else
		v = UDim2.new(0, 50, 0, 50)
		v2 = UDim2.new(0.5, -25, 0.5, -25)
	end

	transitionFrame:TweenSizeAndPosition(
		v,
		v2,
		Enum.EasingDirection.InOut,
		Enum.EasingStyle.Quad,
		0.3,
		true,
		function(p)
			if p == Enum.TweenStatus.Completed then
				transitionFrame.Visible = false

				if state2 then
					state2.Visible = true
					currentTutorialPage.Value = state2
				end
			end
		end
	)
end

function RbxGui.CreateTutorial(p, p2, p3)
	local frame = Instance.new("Frame")
	frame.Name = "Tutorial-" .. p
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(0.6, 0, 0.6, 0)
	frame.Position = UDim2.new(0.2, 0, 0.2, 0)

	local transitionFrame = Instance.new("Frame")
	transitionFrame.Name = "TransitionFrame"
	transitionFrame.Style = Enum.FrameStyle.RobloxRound
	transitionFrame.Size = UDim2.new(0.6, 0, 0.6, 0)
	transitionFrame.Position = UDim2.new(0.2, 0, 0.2, 0)
	transitionFrame.Visible = false
	transitionFrame.Parent = frame

	local currentTutorialPage = Instance.new("ObjectValue")
	currentTutorialPage.Name = "CurrentTutorialPage"
	currentTutorialPage.Value = nil
	currentTutorialPage.Parent = frame

	local buttons = Instance.new("BoolValue")
	buttons.Name = "Buttons"
	buttons.Value = p3
	buttons.Parent = frame

	local pages = Instance.new("Frame")
	pages.Name = "Pages"
	pages.BackgroundTransparency = 1
	pages.Size = UDim2.new(1, 0, 1, 0)
	pages.Parent = frame

	local function getVisiblePageAndHideOthers()
		local visiblePageAndHideOthers = nil
		local children = pages:GetChildren()

		if not children then
			return visiblePageAndHideOthers
		end

		for _, child in ipairs(children) do
			if not child.Visible then
				continue
			end

			if visiblePageAndHideOthers then
				child.Visible = false
			else
				visiblePageAndHideOthers = child
			end
		end

		return visiblePageAndHideOthers
	end

	return frame, function(p4)
		if p4 or UserSettings().GameSettings:GetTutorialState(p2) == false then
			print("Showing tutorial-", p2)
			local visiblePageAndHideOthers = getVisiblePageAndHideOthers()

			local tutorialPage1 = pages:FindFirstChild("TutorialPage1")

			if tutorialPage1 then
				TransitionTutorialPages(visiblePageAndHideOthers, tutorialPage1, transitionFrame, currentTutorialPage)
			else
				error("Could not find TutorialPage1")
			end
		end
	end, function()
		local visiblePageAndHideOthers = getVisiblePageAndHideOthers()

		if visiblePageAndHideOthers then
			TransitionTutorialPages(visiblePageAndHideOthers, nil, transitionFrame, currentTutorialPage)
		end

		UserSettings().GameSettings:SetTutorialState(p2, true)
	end, function(p4)
		local child = pages:FindFirstChild("TutorialPage" .. p4)
		TransitionTutorialPages(getVisiblePageAndHideOthers(), child, transitionFrame, currentTutorialPage)
	end
end

local function CreateBasicTutorialPage(text, handleResize, callback, p)
	local tutorialPage = Instance.new("Frame")
	tutorialPage.Name = "TutorialPage"
	tutorialPage.Style = Enum.FrameStyle.RobloxRound
	tutorialPage.Size = UDim2.new(0.6, 0, 0.6, 0)
	tutorialPage.Position = UDim2.new(0.2, 0, 0.2, 0)
	tutorialPage.Visible = false

	local header = Instance.new("TextLabel")
	header.Name = "Header"
	header.Text = text
	header.BackgroundTransparency = 1
	header.FontSize = Enum.FontSize.Size24
	header.Font = Enum.Font.ArialBold
	header.TextColor3 = Color3.new(1, 1, 1)
	header.TextXAlignment = Enum.TextXAlignment.Center
	header.TextWrap = true
	header.Size = UDim2.new(1, -55, 0, 22)
	header.Position = UDim2.new(0, 0, 0, 0)
	header.Parent = tutorialPage

	local skipButton = Instance.new("ImageButton")
	skipButton.Name = "SkipButton"
	skipButton.AutoButtonColor = false
	skipButton.BackgroundTransparency = 1
	skipButton.Image = "rbxasset://textures/ui/closeButton.png"
	skipButton.MouseButton1Click:connect(function()
		callback()
	end)
	skipButton.MouseEnter:connect(function()
		skipButton.Image = "rbxasset://textures/ui/closeButton_dn.png"
	end)
	skipButton.MouseLeave:connect(function()
		skipButton.Image = "rbxasset://textures/ui/closeButton.png"
	end)
	skipButton.Size = UDim2.new(0, 25, 0, 25)
	skipButton.Position = UDim2.new(1, -25, 0, 0)
	skipButton.Parent = tutorialPage

	if p then
		local doneButton = Instance.new("TextButton")
		doneButton.Name = "DoneButton"
		doneButton.Style = Enum.ButtonStyle.RobloxButtonDefault
		doneButton.Text = "Done"
		doneButton.TextColor3 = Color3.new(1, 1, 1)
		doneButton.Font = Enum.Font.ArialBold
		doneButton.FontSize = Enum.FontSize.Size18
		doneButton.Size = UDim2.new(0, 100, 0, 50)
		doneButton.Position = UDim2.new(0.5, -50, 1, -50)

		if callback then
			doneButton.MouseButton1Click:connect(function()
				callback()
			end)
		end

		doneButton.Parent = tutorialPage
	end

	local contentFrame = Instance.new("Frame")
	contentFrame.Name = "ContentFrame"
	contentFrame.BackgroundTransparency = 1
	contentFrame.Position = UDim2.new(0, 0, 0, 25)
	contentFrame.Parent = tutorialPage

	local nextButton = Instance.new("TextButton")
	nextButton.Name = "NextButton"
	nextButton.Text = "Next"
	nextButton.TextColor3 = Color3.new(1, 1, 1)
	nextButton.Font = Enum.Font.Arial
	nextButton.FontSize = Enum.FontSize.Size18
	nextButton.Style = Enum.ButtonStyle.RobloxButtonDefault
	nextButton.Size = UDim2.new(0, 80, 0, 32)
	nextButton.Position = UDim2.new(0.5, 5, 1, -32)
	nextButton.Active = false
	nextButton.Visible = false
	nextButton.Parent = tutorialPage

	local prevButton = Instance.new("TextButton")
	prevButton.Name = "PrevButton"
	prevButton.Text = "Previous"
	prevButton.TextColor3 = Color3.new(1, 1, 1)
	prevButton.Font = Enum.Font.Arial
	prevButton.FontSize = Enum.FontSize.Size18
	prevButton.Style = Enum.ButtonStyle.RobloxButton
	prevButton.Size = UDim2.new(0, 80, 0, 32)
	prevButton.Position = UDim2.new(0.5, -85, 1, -32)
	prevButton.Active = false
	prevButton.Visible = false
	prevButton.Parent = tutorialPage

	if p then
		contentFrame.Size = UDim2.new(1, 0, 1, -75)
	else
		contentFrame.Size = UDim2.new(1, 0, 1, -22)
	end

	local changedConnection = nil

	local function basicHandleResize() -- 3 equivalent calls inferred from this helper
		if tutorialPage.Visible and tutorialPage.Parent then
			handleResize(200, (math.min(tutorialPage.Parent.AbsoluteSize.X, tutorialPage.Parent.AbsoluteSize.Y)))
		end
	end

	tutorialPage.Changed:connect(function(p2)
		if p2 == "Parent" then
			if changedConnection ~= nil then
				changedConnection:disconnect()
				changedConnection = nil
			end

			if tutorialPage.Parent and tutorialPage.Parent:IsA("GuiObject") then
				changedConnection = tutorialPage.Parent.Changed:connect(function(p3)
					if p3 == "AbsoluteSize" then
						wait()
						basicHandleResize() -- inferred equivalent call
					end
				end)
				basicHandleResize() -- inferred equivalent call
			end
		end

		if p2 == "Visible" then
			basicHandleResize() -- inferred equivalent call
		end
	end)

	return tutorialPage, contentFrame
end

function RbxGui.CreateTextTutorialPage(p, text, p2)
	local v = nil

	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.Text = text
	textLabel.TextWrap = true
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.TextYAlignment = Enum.TextYAlignment.Center
	textLabel.Font = Enum.Font.Arial
	textLabel.FontSize = Enum.FontSize.Size14
	textLabel.Size = UDim2.new(1, 0, 1, 0)

	local function handleResize(p3, p4)
		size = binaryShrink(p3, p4, function(p5)
			v.Size = UDim2.new(0, p5, 0, p5)
			return textLabel.TextFits
		end)

		v.Size = UDim2.new(0, size, 0, size)
		v.Position = UDim2.new(0.5, -size / 2, 0.5, -size / 2)
	end

	local v2, parent = CreateBasicTutorialPage(p, handleResize, p2)
	v = v2
	textLabel.Parent = parent

	return v
end

function RbxGui.CreateImageTutorialPage(text, image, p, p2, p3, p4)
	local v = nil

	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = image
	imageLabel.Size = UDim2.new(0, p, 0, p2)
	imageLabel.Position = UDim2.new(0.5, -p / 2, 0.5, -p2 / 2)

	local function handleResize(p5, p6)
		size = binaryShrink(p5, p6, function(p7): boolean
			return p <= p7 and p2 <= p7
		end)

		local size2 = size

		if p <= size2 then
			local size = size

			if p2 <= size then
				imageLabel.Size = UDim2.new(0, p, 0, p2)
				imageLabel.Position = UDim2.new(0.5, -p / 2, 0.5, -p2 / 2)
			elseif p2 < p then
				imageLabel.Size = UDim2.new(1, 0, p2 / p, 0)
				imageLabel.Position = UDim2.new(0, 0, 0.5 - p2 / p / 2, 0)
			else
				imageLabel.Size = UDim2.new(p / p2, 0, 1, 0)
				imageLabel.Position = UDim2.new(0.5 - p / p2 / 2, 0, 0, 0)
			end
		elseif p2 < p then
			imageLabel.Size = UDim2.new(1, 0, p2 / p, 0)
			imageLabel.Position = UDim2.new(0, 0, 0.5 - p2 / p / 2, 0)
		else
			imageLabel.Size = UDim2.new(p / p2, 0, 1, 0)
			imageLabel.Position = UDim2.new(0.5 - p / p2 / 2, 0, 0, 0)
		end

		size += 50
		v.Size = UDim2.new(0, size, 0, size)
		v.Position = UDim2.new(0.5, -size / 2, 0.5, -size / 2)
	end

	local v2, parent = CreateBasicTutorialPage(text, handleResize, p3, p4)
	v = v2
	imageLabel.Parent = parent

	return v
end

function RbxGui.AddTutorialPage(data, state)
	local transitionFrame = data.TransitionFrame
	local currentTutorialPage = data.CurrentTutorialPage

	if not data.Buttons.Value then
		state.NextButton.Parent = nil
		state.PrevButton.Parent = nil
	end

	local children = data.Pages:GetChildren()

	if children and #children > 0 then
		state.Name = "TutorialPage" .. #children + 1
		local guiObject = children[#children]

		if not guiObject:IsA("GuiObject") then
			error("All elements under Pages must be GuiObjects")
		end

		if data.Buttons.Value then
			if guiObject.NextButton.Active then
				error("NextButton already Active on previousPage, please only add pages with RbxGui.AddTutorialPage function")
			end

			guiObject.NextButton.MouseButton1Click:connect(function()
				TransitionTutorialPages(guiObject, state, transitionFrame, currentTutorialPage)
			end)
			guiObject.NextButton.Active = true
			guiObject.NextButton.Visible = true

			if state.PrevButton.Active then
				error("PrevButton already Active on tutorialPage, please only add pages with RbxGui.AddTutorialPage function")
			end

			state.PrevButton.MouseButton1Click:connect(function()
				TransitionTutorialPages(state, guiObject, transitionFrame, currentTutorialPage)
			end)
			state.PrevButton.Active = true
			state.PrevButton.Visible = true
		end

		state.Parent = data.Pages
	else
		state.Name = "TutorialPage1"
		state.Parent = data.Pages
	end
end

function RbxGui.CreateSetPanel(value, callback, callback2, size, position, p, p2)
	if not value then
		error("CreateSetPanel: userIdsForSets (first arg) is nil, should be a table of number ids")
	end

	if type(value) ~= "table" and type(value) ~= "userdata" then
		error("CreateSetPanel: userIdsForSets (first arg) is of type " .. type(value) .. ", should be of type table or userdata")
	end

	if not callback then
		error("CreateSetPanel: objectSelected (second arg) is nil, should be a callback function!")
	end

	if type(callback) ~= "function" then
		error("CreateSetPanel: objectSelected (second arg) is of type " .. type(callback) .. ", should be of type function!")
	end

	if callback2 and type(callback2) ~= "function" then
		error("CreateSetPanel: dialogClosed (third arg) is of type " .. type(callback2) .. ", should be of type function!")
	end

	if p == nil then
		p = false
	end

	local v = 1
	local v2 = {}
	local v3 = {}
	local contents = nil
	local parent = nil

	local v4 = "NegX"
	local v5 = "None"
	local v6 = nil

	local v7 = { ["CurrentCategory"] = nil, Category = {} }
	local collectionsBySetId = {}

	local v8 = nil

	local ContentProvider = game:GetService("ContentProvider")
	local baseUrl = ContentProvider.BaseUrl:lower()
	local v9 = string.gsub(baseUrl, "www", "assetgame")
	local v10, v11

	if p2 then
		v10 = v9 .. "Game/Tools/ThumbnailAsset.ashx?fmt=png&wd=420&ht=420&assetversionid="
		v11 = v9 .. "Game/Tools/ThumbnailAsset.ashx?fmt=png&wd=75&ht=75&assetversionid="
	else
		v10 = v9 .. "Game/Tools/ThumbnailAsset.ashx?fmt=png&wd=420&ht=420&aid="
		v11 = v9 .. "Game/Tools/ThumbnailAsset.ashx?fmt=png&wd=75&ht=75&aid="
	end

	local function drillDownSetZIndex(instance, zIndex)
		local children = instance:GetChildren()

		for i = 1, #children do
			if children[i]:IsA("GuiObject") then
				children[i].ZIndex = zIndex
			end

			drillDownSetZIndex(children[i], zIndex)
		end
	end

	local v12 = {
		"Block",
		"Vertical Ramp",
		"Corner Wedge",
		"Inverse Corner Wedge",
		"Horizontal Ramp",
		"Auto-Wedge"
	}
	local v13 = {}
	local v14 = nil

	for i = 1, #v12 do
		v13[v12[i]] = i - 1
	end

	v13[v12[#v12]] = 6

	local function createWaterGui()
		local waterFrame = Instance.new("Frame")
		waterFrame.Name = "WaterFrame"
		waterFrame.Style = Enum.FrameStyle.RobloxSquare
		waterFrame.Size = UDim2.new(0, 150, 0, 110)
		waterFrame.Visible = false

		local waterForceLabel = Instance.new("TextLabel")
		waterForceLabel.Name = "WaterForceLabel"
		waterForceLabel.BackgroundTransparency = 1
		waterForceLabel.Size = UDim2.new(1, 0, 0, 12)
		waterForceLabel.Font = Enum.Font.ArialBold
		waterForceLabel.FontSize = Enum.FontSize.Size12
		waterForceLabel.TextColor3 = Color3.new(1, 1, 1)
		waterForceLabel.TextXAlignment = Enum.TextXAlignment.Left
		waterForceLabel.Text = "Water Force"
		waterForceLabel.Parent = waterFrame

		local waterForceDirectionLabel = waterForceLabel:Clone()
		waterForceDirectionLabel.Name = "WaterForceDirectionLabel"
		waterForceDirectionLabel.Text = "Water Force Direction"
		waterForceDirectionLabel.Position = UDim2.new(0, 0, 0, 50)
		waterForceDirectionLabel.Parent = waterFrame

		local waterTypeChangedEvent = Instance.new("BindableEvent", waterFrame)
		waterTypeChangedEvent.Name = "WaterTypeChangedEvent"

		local function fn(p3)
			v4 = p3
			waterTypeChangedEvent:Fire({ v5, v4 })
		end
		local function fn2(p3)
			v5 = p3
			waterTypeChangedEvent:Fire({ v5, v4 })
		end

		local dropDownMenu, v15 = RbxGui.CreateDropDownMenu({
			"NegX",
			"X",
			"NegY",
			"Y",
			"NegZ",
			"Z"
		}, fn)
		dropDownMenu.Size = UDim2.new(1, 0, 0, 25)
		dropDownMenu.Position = UDim2.new(0, 0, 1, 3)
		v15("NegX")
		dropDownMenu.Parent = waterForceDirectionLabel
		local dropDownMenu2, v16 = RbxGui.CreateDropDownMenu({
			"None",
			"Small",
			"Medium",
			"Strong",
			"Max"
		}, fn2)
		v16("None")
		dropDownMenu2.Size = UDim2.new(1, 0, 0, 25)
		dropDownMenu2.Position = UDim2.new(0, 0, 1, 3)
		dropDownMenu2.Parent = waterForceLabel

		return waterFrame, waterTypeChangedEvent
	end

	local function createSetGui()
		local setGui = Instance.new("ScreenGui")
		setGui.Name = "SetGui"

		local setPanel = Instance.new("Frame")
		setPanel.Name = "SetPanel"
		setPanel.Active = true
		setPanel.BackgroundTransparency = 1

		if position then
			setPanel.Position = position
		else
			setPanel.Position = UDim2.new(0.2, 29, 0.1, 24)
		end

		if size then
			setPanel.Size = size
		else
			setPanel.Size = UDim2.new(0.6, -58, 0.64, 0)
		end

		setPanel.Style = Enum.FrameStyle.RobloxRound
		setPanel.ZIndex = 6
		setPanel.Parent = setGui

		local itemPreview = Instance.new("Frame")
		itemPreview.Name = "ItemPreview"
		itemPreview.BackgroundTransparency = 1
		itemPreview.Position = UDim2.new(0.8, 5, 0.085, 0)
		itemPreview.Size = UDim2.new(0.21, 0, 0.9, 0)
		itemPreview.ZIndex = 6
		itemPreview.Parent = setPanel

		local textPanel = Instance.new("Frame")
		textPanel.Name = "TextPanel"
		textPanel.BackgroundTransparency = 1
		textPanel.Position = UDim2.new(0, 0, 0.45, 0)
		textPanel.Size = UDim2.new(1, 0, 0.55, 0)
		textPanel.ZIndex = 6
		textPanel.Parent = itemPreview

		local rolloverText = Instance.new("TextLabel")
		rolloverText.Name = "RolloverText"
		rolloverText.BackgroundTransparency = 1
		rolloverText.Size = UDim2.new(1, 0, 0, 48)
		rolloverText.ZIndex = 6
		rolloverText.Font = Enum.Font.ArialBold
		rolloverText.FontSize = Enum.FontSize.Size24
		rolloverText.Text = ""
		rolloverText.TextColor3 = Color3.new(1, 1, 1)
		rolloverText.TextWrap = true
		rolloverText.TextXAlignment = Enum.TextXAlignment.Left
		rolloverText.TextYAlignment = Enum.TextYAlignment.Top
		rolloverText.Parent = textPanel

		local largePreview = Instance.new("ImageLabel")
		largePreview.Name = "LargePreview"
		largePreview.BackgroundTransparency = 1
		largePreview.Image = ""
		largePreview.Size = UDim2.new(1, 0, 0, 170)
		largePreview.ZIndex = 6
		largePreview.Parent = itemPreview

		local sets = Instance.new("Frame")
		sets.Name = "Sets"
		sets.BackgroundTransparency = 1
		sets.Position = UDim2.new(0, 0, 0, 5)
		sets.Size = UDim2.new(0.23, 0, 1, -5)
		sets.ZIndex = 6
		sets.Parent = setPanel

		local line = Instance.new("Frame")
		line.Name = "Line"
		line.BackgroundColor3 = Color3.new(1, 1, 1)
		line.BackgroundTransparency = 0.7
		line.BorderSizePixel = 0
		line.Position = UDim2.new(1, -3, 0.06, 0)
		line.Size = UDim2.new(0, 3, 0.9, 0)
		line.ZIndex = 6
		line.Parent = sets

		local setsLists, v15 = RbxGui.CreateTrueScrollingFrame()
		setsLists.Size = UDim2.new(1, -6, 0.94, 0)
		setsLists.Position = UDim2.new(0, 0, 0.06, 0)
		setsLists.BackgroundTransparency = 1
		setsLists.Name = "SetsLists"
		setsLists.ZIndex = 6
		setsLists.Parent = sets
		drillDownSetZIndex(v15, 7)

		local setsHeader = Instance.new("TextLabel")
		setsHeader.Name = "SetsHeader"
		setsHeader.BackgroundTransparency = 1
		setsHeader.Size = UDim2.new(0, 47, 0, 24)
		setsHeader.ZIndex = 6
		setsHeader.Font = Enum.Font.ArialBold
		setsHeader.FontSize = Enum.FontSize.Size24
		setsHeader.Text = "Sets"
		setsHeader.TextColor3 = Color3.new(1, 1, 1)
		setsHeader.TextXAlignment = Enum.TextXAlignment.Left
		setsHeader.TextYAlignment = Enum.TextYAlignment.Top
		setsHeader.Parent = sets

		local cancelButton = Instance.new("TextButton")
		cancelButton.Name = "CancelButton"
		cancelButton.Position = UDim2.new(1, -32, 0, -2)
		cancelButton.Size = UDim2.new(0, 34, 0, 34)
		cancelButton.Style = Enum.ButtonStyle.RobloxButtonDefault
		cancelButton.ZIndex = 6
		cancelButton.Text = ""
		cancelButton.Modal = true
		cancelButton.Parent = setPanel

		local cancelImage = Instance.new("ImageLabel")
		cancelImage.Name = "CancelImage"
		cancelImage.BackgroundTransparency = 1
		cancelImage.Image = "https://www.roblox.com/asset/?id=54135717"
		cancelImage.Position = UDim2.new(0, -2, 0, -2)
		cancelImage.Size = UDim2.new(0, 16, 0, 16)
		cancelImage.ZIndex = 6
		cancelImage.Parent = cancelButton

		return setGui
	end

	local function createSetButton(text)
		local textButton = Instance.new("TextButton")

		if text then
			textButton.Text = text
		else
			textButton.Text = ""
		end

		textButton.AutoButtonColor = false
		textButton.BackgroundTransparency = 1
		textButton.BackgroundColor3 = Color3.new(1, 1, 1)
		textButton.BorderSizePixel = 0
		textButton.Size = UDim2.new(1, -5, 0, 18)
		textButton.ZIndex = 6
		textButton.Visible = false
		textButton.Font = Enum.Font.Arial
		textButton.FontSize = Enum.FontSize.Size18
		textButton.TextColor3 = Color3.new(1, 1, 1)
		textButton.TextXAlignment = Enum.TextXAlignment.Left

		return textButton
	end

	local function buildSetButton(name, categoryId, _, _, _) -- 1 equivalent call inferred from this helper
		local setButton = createSetButton(name)
		setButton.Text = name
		setButton.Name = "SetButton"
		setButton.Visible = true

		local setId = Instance.new("IntValue")
		setId.Name = "SetId"
		setId.Value = categoryId
		setId.Parent = setButton

		local setName = Instance.new("StringValue")
		setName.Name = "SetName"
		setName.Value = name
		setName.Parent = setButton

		return setButton
	end

	local function processCategory(list)
		local count = 0
		local result = {}

		for i = 1, #list do
			if p or list[i].Name ~= "Beta" then
				local v15 = i - count
				local name = list[i].Name
				local categoryId = list[i].CategoryId
				local _imageAssetId = list[i].ImageAssetId
				local _ = i - count
				local _ = #list
				result[v15] = buildSetButton(name, categoryId) -- inferred equivalent call
			else
				count += 1
			end
		end

		return result
	end

	local function handleResize()
		wait()

		local itemPreview = parent.SetPanel.ItemPreview

		itemPreview.LargePreview.Size = UDim2.new(1, 0, 0, itemPreview.AbsoluteSize.X)
		itemPreview.LargePreview.Position = UDim2.new(0.5, -itemPreview.LargePreview.AbsoluteSize.X / 2, 0, 0)
		itemPreview.TextPanel.Position = UDim2.new(0, 0, 0, itemPreview.LargePreview.AbsoluteSize.Y)
		itemPreview.TextPanel.Size = UDim2.new(
			1,
			0,
			0,
			itemPreview.AbsoluteSize.Y - itemPreview.LargePreview.AbsoluteSize.Y
		)
	end

	local function makeInsertAssetButton()
		local insertAssetButtonExample = Instance.new("Frame")
		insertAssetButtonExample.Name = "InsertAssetButtonExample"
		insertAssetButtonExample.Position = UDim2.new(0, 128, 0, 64)
		insertAssetButtonExample.Size = UDim2.new(0, 64, 0, 64)
		insertAssetButtonExample.BackgroundTransparency = 1
		insertAssetButtonExample.ZIndex = 6
		insertAssetButtonExample.Visible = false

		local assetId = Instance.new("IntValue")
		assetId.Name = "AssetId"
		assetId.Value = 0
		assetId.Parent = insertAssetButtonExample

		local assetName = Instance.new("StringValue")
		assetName.Name = "AssetName"
		assetName.Value = ""
		assetName.Parent = insertAssetButtonExample

		local button = Instance.new("TextButton")
		button.Name = "Button"
		button.Text = ""
		button.Style = Enum.ButtonStyle.RobloxButton
		button.Position = UDim2.new(0.025, 0, 0.025, 0)
		button.Size = UDim2.new(0.95, 0, 0.95, 0)
		button.ZIndex = 6
		button.Parent = insertAssetButtonExample

		local buttonImage = Instance.new("ImageLabel")
		buttonImage.Name = "ButtonImage"
		buttonImage.Image = ""
		buttonImage.Position = UDim2.new(0, -7, 0, -7)
		buttonImage.Size = UDim2.new(1, 14, 1, 14)
		buttonImage.BackgroundTransparency = 1
		buttonImage.ZIndex = 7
		buttonImage.Parent = button

		local configIcon = buttonImage:clone()
		configIcon.Name = "ConfigIcon"
		configIcon.Visible = false
		configIcon.Position = UDim2.new(1, -23, 1, -24)
		configIcon.Size = UDim2.new(0, 16, 0, 16)
		configIcon.Image = ""
		configIcon.ZIndex = 6
		configIcon.Parent = insertAssetButtonExample

		return insertAssetButtonExample
	end

	local function showLargePreview(insertAssetButton)
		if insertAssetButton:FindFirstChild("AssetId") then
			delay(0, function()
				local ContentProvider2 = game:GetService("ContentProvider")
				ContentProvider2:Preload(v10 .. tostring(insertAssetButton.AssetId.Value))
				parent.SetPanel.ItemPreview.LargePreview.Image = v10 .. tostring(insertAssetButton.AssetId.Value)
			end)
		end

		if insertAssetButton:FindFirstChild("AssetName") then
			parent.SetPanel.ItemPreview.TextPanel.RolloverText.Text = insertAssetButton.AssetName.Value
		end
	end

	local function selectTerrainShape(p3) -- 1 equivalent call inferred from this helper
		if v14 then
			callback(tostring(v14.AssetName.Value), tonumber(v14.AssetId.Value), p3)
		end
	end

	local function createTerrainTypeButton(text, terrainDropDown)
		local textButton = Instance.new("TextButton")
		textButton.Name = text .. "Button"
		textButton.Font = Enum.Font.ArialBold
		textButton.FontSize = Enum.FontSize.Size14
		textButton.BorderSizePixel = 0
		textButton.TextColor3 = Color3.new(1, 1, 1)
		textButton.Text = text
		textButton.TextXAlignment = Enum.TextXAlignment.Left
		textButton.BackgroundTransparency = 1
		textButton.ZIndex = terrainDropDown.ZIndex + 1
		textButton.Size = UDim2.new(0, terrainDropDown.Size.X.Offset - 2, 0, 16)
		textButton.Position = UDim2.new(0, 1, 0, 0)

		textButton.MouseEnter:connect(function()
			textButton.BackgroundTransparency = 0
			textButton.TextColor3 = Color3.new(0, 0, 0)
		end)

		textButton.MouseLeave:connect(function()
			textButton.BackgroundTransparency = 1
			textButton.TextColor3 = Color3.new(1, 1, 1)
		end)

		textButton.MouseButton1Click:connect(function()
			textButton.BackgroundTransparency = 1
			textButton.TextColor3 = Color3.new(1, 1, 1)

			if textButton.Parent and textButton.Parent:IsA("GuiObject") then
				textButton.Parent.Visible = false
			end

			selectTerrainShape(v13[textButton.Text]) -- inferred equivalent call
		end)

		return textButton
	end

	local function createTerrainDropDownMenu(zIndex)
		local terrainDropDown = Instance.new("Frame")
		terrainDropDown.Name = "TerrainDropDown"
		terrainDropDown.BackgroundColor3 = Color3.new(0, 0, 0)
		terrainDropDown.BorderColor3 = Color3.new(1, 0, 0)
		terrainDropDown.Size = UDim2.new(0, 200, 0, 0)
		terrainDropDown.Visible = false
		terrainDropDown.ZIndex = zIndex
		terrainDropDown.Parent = parent

		for i = 1, #v12 do
			local terrainTypeButton = createTerrainTypeButton(v12[i], terrainDropDown)
			terrainTypeButton.Position = UDim2.new(0, 1, 0, (i - 1) * terrainTypeButton.Size.Y.Offset)
			terrainTypeButton.Parent = terrainDropDown
			terrainDropDown.Size = UDim2.new(0, 200, 0, terrainDropDown.Size.Y.Offset + terrainTypeButton.Size.Y.Offset)
		end

		terrainDropDown.MouseLeave:connect(function()
			terrainDropDown.Visible = false
		end)
	end

	local function createDropDownMenuButton(insertAssetButton)
		local dropDownButton = Instance.new("ImageButton")
		dropDownButton.Name = "DropDownButton"
		dropDownButton.Image = "https://www.roblox.com/asset/?id=67581509"
		dropDownButton.BackgroundTransparency = 1
		dropDownButton.Size = UDim2.new(0, 16, 0, 16)
		dropDownButton.Position = UDim2.new(1, -24, 0, 6)
		dropDownButton.ZIndex = insertAssetButton.ZIndex + 2
		dropDownButton.Parent = insertAssetButton

		if not parent:FindFirstChild("TerrainDropDown") then
			createTerrainDropDownMenu(8)
		end

		dropDownButton.MouseButton1Click:connect(function()
			parent.TerrainDropDown.Visible = true
			parent.TerrainDropDown.Position = UDim2.new(
				0,
				insertAssetButton.AbsolutePosition.X,
				0,
				insertAssetButton.AbsolutePosition.Y
			)
			v14 = insertAssetButton
		end)
	end

	local function buildInsertButton()
		local insertAssetButton = makeInsertAssetButton()
		insertAssetButton.Name = "InsertAssetButton"
		insertAssetButton.Visible = true

		if v7.Category[v7.CurrentCategory].SetName == "High Scalability" then
			createDropDownMenuButton(insertAssetButton)
		end

		local v15 = nil
		return insertAssetButton, (insertAssetButton.MouseEnter:connect(function()
			v15 = insertAssetButton
			delay(0.1, function()
				if v15 == insertAssetButton then
					showLargePreview(insertAssetButton)
				end
			end)
		end))
	end

	local function realignButtonGrid(p3)
		local count = 0
		local count2 = 0

		for i = 1, #v2 do
			v2[i].Position = UDim2.new(0, count * 64, 0, count2 * 64)
			count += 1

			if not (p3 <= count) then
				continue
			end

			count2 += 1
			count = 0
		end
	end

	local function setInsertButtonImageBehavior(object, p3, name, p4)
		if not p3 then
			object.Visible = false

			return
		end

		object.AssetName.Value = name
		object.AssetId.Value = p4

		if v11 .. p4 ~= object.Button.ButtonImage.Image then
			delay(0, function()
				local ContentProvider2 = game:GetService("ContentProvider")
				ContentProvider2:Preload(v11 .. p4)

				if object:findFirstChild("Button") then
					object.Button.ButtonImage.Image = v11 .. p4
				end
			end)
		end

		table.insert(v3, object.Button.MouseButton1Click:connect(function()
			local visible

			if name == "Water" then
				visible = v7.Category[v7.CurrentCategory].SetName == "High Scalability"
			else
				visible = false
			end

			v6.Visible = visible

			if visible then
				callback(name, tonumber(p4), nil)
			else
				callback(name, (tonumber(p4)))
			end
		end))

		object.Visible = true
	end

	local function loadSectionOfItems(p3, rows, columns)
		local v15 = rows * columns

		if v > #contents then
			return
		end

		local v16 = v

		for _ = 1, v15 + 1 do
			if v >= #contents + 1 then
				break
			end

			local v17 = v2
			local v18 = v
			local insertButton, v19 = buildInsertButton()
			v17[v18] = insertButton
			table.insert(v3, v19)
			v2[v].Parent = p3.SetPanel.ItemsFrame
			v += 1
		end

		realignButtonGrid(columns)

		for i = v16, v do
			if not (v2[i] and contents[i]) then
				break
			end

			if contents[i].Name == "Water" and v7.Category[v7.CurrentCategory].SetName == "High Scalability" then
				v2[i]:FindFirstChild("DropDownButton", true):Destroy()
			end

			local v17

			if p2 then
				v17 = contents[i].AssetVersionId
			else
				v17 = contents[i].AssetId
			end

			setInsertButtonImageBehavior(v2[i], true, contents[i].Name, v17)
		end
	end

	local function setSetIndex()
		v7.Category[v7.CurrentCategory].Index = 0

		rows = 7
		columns = math.floor(parent.SetPanel.ItemsFrame.AbsoluteSize.X / 64)

		contents = v7.Category[v7.CurrentCategory].Contents

		if contents then
			for i = 1, #v2 do
				v2[i]:remove()
			end

			for i = 1, #v3 do
				if v3[i] then
					v3[i]:disconnect()
				end
			end

			v3 = {}
			v2 = {}

			v = 1
			loadSectionOfItems(parent, rows, columns)
		end
	end

	local function selectSet(button, setName, setId, _)
		if button and v7.Category[v7.CurrentCategory] ~= nil then
			if button ~= v7.Category[v7.CurrentCategory].Button then
				v7.Category[v7.CurrentCategory].Button = button

				if collectionsBySetId[setId] == nil then
					local InsertService = game:GetService("InsertService")
					collectionsBySetId[setId] = InsertService:GetCollection(setId)
				end

				v7.Category[v7.CurrentCategory].Contents = collectionsBySetId[setId]

				v7.Category[v7.CurrentCategory].SetName = setName
				v7.Category[v7.CurrentCategory].SetId = setId
			end

			setSetIndex()
		end
	end

	local function selectCategoryPage(currentCategory, _)
		if currentCategory ~= v7.CurrentCategory then
			if v7.CurrentCategory then
				for _, v15 in pairs(v7.CurrentCategory) do
					v15.Visible = false
				end
			end

			v7.CurrentCategory = currentCategory

			if v7.Category[v7.CurrentCategory] == nil then
				v7.Category[v7.CurrentCategory] = {}

				if #currentCategory > 0 then
					selectSet(currentCategory[1], currentCategory[1].SetName.Value, currentCategory[1].SetId.Value, 0)
				end
			else
				v7.Category[v7.CurrentCategory].Button = nil
				selectSet(
					v7.Category[v7.CurrentCategory].ButtonFrame,
					v7.Category[v7.CurrentCategory].SetName,
					v7.Category[v7.CurrentCategory].SetId,
					v7.Category[v7.CurrentCategory].Index
				)
			end
		end
	end

	local function selectCategory(currentCategory) -- 1 equivalent call inferred from this helper
		selectCategoryPage(currentCategory, 0)
	end

	local function resetAllSetButtonSelection()
		local children = parent.SetPanel.Sets.SetsLists:GetChildren()

		for i = 1, #children do
			if not children[i]:IsA("TextButton") then
				continue
			end

			children[i].Selected = false
			children[i].BackgroundTransparency = 1
			children[i].TextColor3 = Color3.new(1, 1, 1)
			children[i].BackgroundColor3 = Color3.new(1, 1, 1)
		end
	end

	local function populateSetsFrame()
		local count = 0

		for i = 1, #v8 do
			local button = v8[i]
			button.Visible = true
			button.Position = UDim2.new(0, 5, 0, count * button.Size.Y.Offset)
			button.Parent = parent.SetPanel.Sets.SetsLists

			if i == 1 then
				button.Selected = true
				button.BackgroundColor3 = Color3.new(0, 0.8, 0)
				button.TextColor3 = Color3.new(0, 0, 0)
				button.BackgroundTransparency = 0
			end

			button.MouseEnter:connect(function()
				if not button.Selected then
					button.BackgroundTransparency = 0
					button.TextColor3 = Color3.new(0, 0, 0)
				end
			end)
			button.MouseLeave:connect(function()
				if not button.Selected then
					button.BackgroundTransparency = 1
					button.TextColor3 = Color3.new(1, 1, 1)
				end
			end)
			button.MouseButton1Click:connect(function()
				resetAllSetButtonSelection()
				button.Selected = not button.Selected
				button.BackgroundColor3 = Color3.new(0, 0.8, 0)
				button.TextColor3 = Color3.new(0, 0, 0)
				button.BackgroundTransparency = 0
				selectSet(button, button.Text, v8[i].SetId.Value, 0)
			end)

			count += 1
		end

		local children = parent.SetPanel.Sets.SetsLists:GetChildren()

		if children then
			for i = 1, #children do
				if children[i]:IsA("TextButton") then
					selectSet(children[i], children[i].Text, v8[i].SetId.Value, 0)
					selectCategory(v8) -- inferred equivalent call
					return
				end
			end
		end
	end

	parent = createSetGui()
	local waterGui, v15 = createWaterGui()
	v6 = waterGui
	v6.Position = UDim2.new(0, 55, 0, 0)
	v6.Parent = parent
	parent.Changed:connect(function(p3)
		if p3 == "AbsoluteSize" then
			handleResize()
			setSetIndex()
		end
	end)

	local itemsFrame, v16 = RbxGui.CreateTrueScrollingFrame()
	itemsFrame.Size = UDim2.new(0.54, 0, 0.85, 0)
	itemsFrame.Position = UDim2.new(0.24, 0, 0.085, 0)
	itemsFrame.Name = "ItemsFrame"
	itemsFrame.ZIndex = 6
	itemsFrame.Parent = parent.SetPanel
	itemsFrame.BackgroundTransparency = 1

	drillDownSetZIndex(v16, 7)

	v16.Parent = parent.SetPanel
	v16.Position = UDim2.new(0.76, 5, 0, 0)

	local flag = false
	v16.ScrollBottom.Changed:connect(function(_)
		if v16.ScrollBottom.Value == true then
			if flag then
				return
			end

			flag = true
			loadSectionOfItems(parent, rows, columns)
			flag = false
		end
	end)

	local v17 = {}

	for i = 1, #value do
		local InsertService = game:GetService("InsertService")
		local userSets = InsertService:GetUserSets(value[i])

		if not (userSets and #userSets > 2) then
			continue
		end

		for j = 3, #userSets do
			if userSets[j].Name == "High Scalability" then
				table.insert(v17, 1, userSets[j])
			else
				table.insert(v17, userSets[j])
			end
		end
	end

	if v17 then
		v8 = processCategory(v17)
	end

	rows = math.floor(parent.SetPanel.ItemsFrame.AbsoluteSize.Y / 64)
	columns = math.floor(parent.SetPanel.ItemsFrame.AbsoluteSize.X / 64)

	populateSetsFrame()

	parent.SetPanel.CancelButton.MouseButton1Click:connect(function()
		parent.SetPanel.Visible = false

		if callback2 then
			callback2()
		end
	end)

	return parent, function(p3)
		if p3 then
			parent.SetPanel.Visible = true
		else
			parent.SetPanel.Visible = false
		end
	end, function()
		if parent and parent:FindFirstChild("SetPanel") then
			return parent.SetPanel.Visible
		end

		return false
	end, v15
end

function RbxGui.CreateTerrainMaterialSelector(size, position)
	local terrainMaterialSelectionChanged = Instance.new("BindableEvent")
	terrainMaterialSelectionChanged.Name = "TerrainMaterialSelectionChanged"

	local v = nil

	local terrainMaterialSelector = Instance.new("Frame")
	terrainMaterialSelector.Name = "TerrainMaterialSelector"

	if size then
		terrainMaterialSelector.Size = size
	else
		terrainMaterialSelector.Size = UDim2.new(0, 245, 0, 230)
	end

	if position then
		terrainMaterialSelector.Position = position
	end

	terrainMaterialSelector.BorderSizePixel = 0
	terrainMaterialSelector.BackgroundColor3 = Color3.new(0, 0, 0)
	terrainMaterialSelector.Active = true

	terrainMaterialSelectionChanged.Parent = terrainMaterialSelector

	local v2 = {}
	local v3 = {
		"Grass",
		"Sand",
		"Brick",
		"Granite",
		"Asphalt",
		"Iron",
		"Aluminum",
		"Gold",
		"Plank",
		"Log",
		"Gravel",
		"Cinder Block",
		"Stone Wall",
		"Concrete",
		"Plastic (red)",
		"Plastic (blue)"
	}

	table.insert(v3, "Water")

	local v4 = 1

	function getEnumFromName(p)
		if p == "Grass" then
			return 1
		elseif p == "Sand" then
			return 2
		elseif p == "Erase" then
			return 0
		elseif p == "Brick" then
			return 3
		elseif p == "Granite" then
			return 4
		elseif p == "Asphalt" then
			return 5
		elseif p == "Iron" then
			return 6
		elseif p == "Aluminum" then
			return 7
		elseif p == "Gold" then
			return 8
		elseif p == "Plank" then
			return 9
		elseif p == "Log" then
			return 10
		elseif p == "Gravel" then
			return 11
		elseif p == "Cinder Block" then
			return 12
		elseif p == "Stone Wall" then
			return 13
		elseif p == "Concrete" then
			return 14
		elseif p == "Plastic (red)" then
			return 15
		elseif p == "Plastic (blue)" then
			return 16
		elseif p == "Water" then
			return 17
		end
	end

	function getNameFromEnum(p)
		if p == Enum.CellMaterial.Grass or p == 1 then
			return "Grass"
		end

		if p == Enum.CellMaterial.Sand or p == 2 then
			return "Sand"
		end

		if p == Enum.CellMaterial.Empty or p == 0 then
			return "Erase"
		end

		if p == Enum.CellMaterial.Brick or p == 3 then
			return "Brick"
		end

		if p == Enum.CellMaterial.Granite or p == 4 then
			return "Granite"
		end

		if p == Enum.CellMaterial.Asphalt or p == 5 then
			return "Asphalt"
		end

		if p == Enum.CellMaterial.Iron or p == 6 then
			return "Iron"
		end

		if p == Enum.CellMaterial.Aluminum or p == 7 then
			return "Aluminum"
		end

		if p == Enum.CellMaterial.Gold or p == 8 then
			return "Gold"
		end

		if p == Enum.CellMaterial.WoodPlank or p == 9 then
			return "Plank"
		end

		if p == Enum.CellMaterial.WoodLog or p == 10 then
			return "Log"
		end

		if p == Enum.CellMaterial.Gravel or p == 11 then
			return "Gravel"
		end

		if p == Enum.CellMaterial.CinderBlock or p == 12 then
			return "Cinder Block"
		end

		if p == Enum.CellMaterial.MossyStone or p == 13 then
			return "Stone Wall"
		end

		if p == Enum.CellMaterial.Cement or p == 14 then
			return "Concrete"
		end

		if p == Enum.CellMaterial.RedPlastic or p == 15 then
			return "Plastic (red)"
		end

		if p == Enum.CellMaterial.BluePlastic or p == 16 then
			return "Plastic (blue)"
		end

		if p == Enum.CellMaterial.Water or p == 17 then
			return "Water"
		end
	end

	local function updateMaterialChoice(p) -- 1 equivalent call inferred from this helper
		v4 = getEnumFromName(p)
		terrainMaterialSelectionChanged:Fire(v4)
	end

	for _, v5 in pairs(v3) do
		v2[v5] = {}

		if v5 == "Grass" then
			v2.Grass.Regular = "https://www.roblox.com/asset/?id=56563112"
		elseif v5 == "Sand" then
			v2.Sand.Regular = "https://www.roblox.com/asset/?id=62356652"
		elseif v5 == "Brick" then
			v2.Brick.Regular = "https://www.roblox.com/asset/?id=65961537"
		elseif v5 == "Granite" then
			v2.Granite.Regular = "https://www.roblox.com/asset/?id=67532153"
		elseif v5 == "Asphalt" then
			v2.Asphalt.Regular = "https://www.roblox.com/asset/?id=67532038"
		elseif v5 == "Iron" then
			v2.Iron.Regular = "https://www.roblox.com/asset/?id=67532093"
		elseif v5 == "Aluminum" then
			v2.Aluminum.Regular = "https://www.roblox.com/asset/?id=67531995"
		elseif v5 == "Gold" then
			v2.Gold.Regular = "https://www.roblox.com/asset/?id=67532118"
		elseif v5 == "Plastic (red)" then
			v2["Plastic (red)"].Regular = "https://www.roblox.com/asset/?id=67531848"
		elseif v5 == "Plastic (blue)" then
			v2["Plastic (blue)"].Regular = "https://www.roblox.com/asset/?id=67531924"
		elseif v5 == "Plank" then
			v2.Plank.Regular = "https://www.roblox.com/asset/?id=67532015"
		elseif v5 == "Log" then
			v2.Log.Regular = "https://www.roblox.com/asset/?id=67532051"
		elseif v5 == "Gravel" then
			v2.Gravel.Regular = "https://www.roblox.com/asset/?id=67532206"
		elseif v5 == "Cinder Block" then
			v2["Cinder Block"].Regular = "https://www.roblox.com/asset/?id=67532103"
		elseif v5 == "Stone Wall" then
			v2["Stone Wall"].Regular = "https://www.roblox.com/asset/?id=67531804"
		elseif v5 == "Concrete" then
			v2.Concrete.Regular = "https://www.roblox.com/asset/?id=67532059"
		elseif v5 == "Water" then
			v2.Water.Regular = "https://www.roblox.com/asset/?id=81407474"
		else
			v2[v5].Regular = "https://www.roblox.com/asset/?id=66887593"
		end
	end

	local scrollingFrame, v5, v6, v7 = RbxGui.CreateScrollingFrame(nil, "grid")
	scrollingFrame.Size = UDim2.new(0.85, 0, 1, 0)
	scrollingFrame.Position = UDim2.new(0, 0, 0, 0)
	scrollingFrame.Parent = terrainMaterialSelector

	v5.Parent = terrainMaterialSelector
	v5.Visible = true
	v5.Position = UDim2.new(1, -19, 0, 0)

	v6.Parent = terrainMaterialSelector
	v6.Visible = true
	v6.Position = UDim2.new(1, -19, 1, -17)

	local function goToNewMaterial(p, p2) -- 4 equivalent calls inferred from this helper
		updateMaterialChoice(p2) -- inferred equivalent call
		p.BackgroundTransparency = 0
		v.BackgroundTransparency = 1
		v = p
	end

	local function createMaterialButton(p)
		local textButton = Instance.new("TextButton")
		textButton.Text = ""
		textButton.Size = UDim2.new(0, 32, 0, 32)
		textButton.BackgroundColor3 = Color3.new(1, 1, 1)
		textButton.BorderSizePixel = 0
		textButton.BackgroundTransparency = 1
		textButton.AutoButtonColor = false
		textButton.Name = tostring(p)

		local imageButton = Instance.new("ImageButton")
		imageButton.AutoButtonColor = false
		imageButton.BackgroundTransparency = 1
		imageButton.Size = UDim2.new(0, 30, 0, 30)
		imageButton.Position = UDim2.new(0, 1, 0, 1)
		imageButton.Name = tostring(p)
		imageButton.Parent = textButton
		imageButton.Image = v2[p].Regular

		local enumType = Instance.new("NumberValue")
		enumType.Name = "EnumType"
		enumType.Parent = textButton
		enumType.Value = 0

		imageButton.MouseEnter:connect(function()
			textButton.BackgroundTransparency = 0
		end)
		imageButton.MouseLeave:connect(function()
			if v ~= textButton then
				textButton.BackgroundTransparency = 1
			end
		end)
		imageButton.MouseButton1Click:connect(function()
			if v ~= textButton then
				goToNewMaterial(textButton, tostring(p)) -- inferred equivalent call
			end
		end)

		return textButton
	end

	for i = 1, #v3 do
		local materialButton = createMaterialButton(v3[i])

		if v3[i] == "Grass" then
			v = materialButton
			materialButton.BackgroundTransparency = 0
		end

		materialButton.Parent = scrollingFrame
	end

	local function fn(p)
		if not (p and v4 ~= p) then
			return
		end

		local nameFromEnum = getNameFromEnum(p)
		local children = scrollingFrame:GetChildren()

		for i = 1, #children do
			if children[i].Name == "Plastic (blue)" and nameFromEnum == "Plastic (blue)" then
				goToNewMaterial(children[i], "Plastic (blue)") -- inferred equivalent call
				break
			elseif children[i].Name == "Plastic (red)" and nameFromEnum == "Plastic (red)" then
				goToNewMaterial(children[i], "Plastic (red)") -- inferred equivalent call
				break
			elseif string.find(children[i].Name, nameFromEnum) then
				goToNewMaterial(children[i], nameFromEnum) -- inferred equivalent call
				break
			end
		end
	end

	terrainMaterialSelector.Changed:connect(function(p)
		if p == "AbsoluteSize" then
			v7()
		end
	end)

	v7()
	return terrainMaterialSelector, terrainMaterialSelectionChanged, fn
end

function RbxGui.CreateLoadingFrame(text, size, position)
	local ContentProvider = game:GetService("ContentProvider")
	ContentProvider:Preload("https://www.roblox.com/asset/?id=35238053")

	local loadingFrame = Instance.new("Frame")
	loadingFrame.Name = "LoadingFrame"
	loadingFrame.Style = Enum.FrameStyle.RobloxRound

	if size then
		loadingFrame.Size = size
	else
		loadingFrame.Size = UDim2.new(0, 300, 0, 160)
	end

	if position then
		loadingFrame.Position = position
	else
		loadingFrame.Position = UDim2.new(0.5, -150, 0.5, -80)
	end

	local loadingBar = Instance.new("Frame")
	loadingBar.Name = "LoadingBar"
	loadingBar.BackgroundColor3 = Color3.new(0, 0, 0)
	loadingBar.BorderColor3 = Color3.new(79 / 255, 79 / 255, 79 / 255)
	loadingBar.Position = UDim2.new(0, 0, 0, 41)
	loadingBar.Size = UDim2.new(1, 0, 0, 30)
	loadingBar.Parent = loadingFrame

	local loadingGreenBar = Instance.new("ImageLabel")
	loadingGreenBar.Name = "LoadingGreenBar"
	loadingGreenBar.Image = "https://www.roblox.com/asset/?id=35238053"
	loadingGreenBar.Position = UDim2.new(0, 0, 0, 0)
	loadingGreenBar.Size = UDim2.new(0, 0, 1, 0)
	loadingGreenBar.Visible = false
	loadingGreenBar.Parent = loadingBar

	local loadingPercent = Instance.new("TextLabel")
	loadingPercent.Name = "LoadingPercent"
	loadingPercent.BackgroundTransparency = 1
	loadingPercent.Position = UDim2.new(0, 0, 1, 0)
	loadingPercent.Size = UDim2.new(1, 0, 0, 14)
	loadingPercent.Font = Enum.Font.Arial
	loadingPercent.Text = "0%"
	loadingPercent.FontSize = Enum.FontSize.Size14
	loadingPercent.TextColor3 = Color3.new(1, 1, 1)
	loadingPercent.Parent = loadingBar

	local cancelButton = Instance.new("TextButton")
	cancelButton.Name = "CancelButton"
	cancelButton.Position = UDim2.new(0.5, -60, 1, -40)
	cancelButton.Size = UDim2.new(0, 120, 0, 40)
	cancelButton.Font = Enum.Font.Arial
	cancelButton.FontSize = Enum.FontSize.Size18
	cancelButton.TextColor3 = Color3.new(1, 1, 1)
	cancelButton.Text = "Cancel"
	cancelButton.Style = Enum.ButtonStyle.RobloxButton
	cancelButton.Parent = loadingFrame

	local loadingName = Instance.new("TextLabel")
	loadingName.Name = "loadingName"
	loadingName.BackgroundTransparency = 1
	loadingName.Size = UDim2.new(1, 0, 0, 18)
	loadingName.Position = UDim2.new(0, 0, 0, 2)
	loadingName.Font = Enum.Font.Arial
	loadingName.Text = text
	loadingName.TextColor3 = Color3.new(1, 1, 1)
	loadingName.TextStrokeTransparency = 1
	loadingName.FontSize = Enum.FontSize.Size18
	loadingName.Parent = loadingFrame

	local cancelButtonClicked = Instance.new("BindableEvent")
	cancelButtonClicked.Name = "CancelButtonClicked"
	cancelButtonClicked.Parent = cancelButton
	cancelButton.MouseButton1Click:connect(function()
		cancelButtonClicked:Fire()
	end)

	loadingGreenBar.Changed:connect(function(p)
		if p == "Size" then
			loadingPercent.Text = tostring((math.ceil(loadingGreenBar.Size.X.Scale * 100))) .. "%"
		end
	end)
	return loadingFrame, function(value, p, p2)
		if value and type(value) ~= "number" then
			error("updateLoadingGuiPercent expects number as argument, got", type(value), "instead")
		end

		local udim

		if value < 0 then
			udim = UDim2.new(0, 0, 1, 0)
		elseif value > 1 then
			udim = UDim2.new(1, 0, 1, 0)
		else
			udim = UDim2.new(value, 0, 1, 0)
		end

		if p then
			if not p2 then
				error("updateLoadingGuiPercent is set to tween new percentage, but got no tween time length! Please pass this in as third argument")
			end

			if udim.X.Scale > 0 then
				loadingGreenBar.Visible = true
				loadingGreenBar:TweenSize(udim, Enum.EasingDirection.Out, Enum.EasingStyle.Quad, p2, true)
			else
				loadingGreenBar:TweenSize(udim, Enum.EasingDirection.Out, Enum.EasingStyle.Quad, p2, true, function()
					if udim.X.Scale < 0 then
						loadingGreenBar.Visible = false
					end
				end)
			end
		else
			loadingGreenBar.Size = udim
			loadingGreenBar.Visible = udim.X.Scale > 0
		end
	end, cancelButtonClicked
end

function RbxGui.CreatePluginFrame(p, size, position, p2, layerCollector)
	local function createMenuButton(size2, position2, text, size14, name, frame)
		local textButton = Instance.new("TextButton", frame)
		textButton.AutoButtonColor = false
		textButton.Name = name
		textButton.BackgroundTransparency = 1
		textButton.Position = position2
		textButton.Size = size2
		textButton.Font = Enum.Font.ArialBold
		textButton.FontSize = size14
		textButton.Text = text
		textButton.TextColor3 = Color3.new(1, 1, 1)
		textButton.BorderSizePixel = 0
		textButton.BackgroundColor3 = Color3.new(20 / 255, 20 / 255, 20 / 255)

		textButton.MouseEnter:connect(function()
			if textButton.Selected then
				return
			end

			textButton.BackgroundTransparency = 0
		end)
		textButton.MouseLeave:connect(function()
			if textButton.Selected then
				return
			end

			textButton.BackgroundTransparency = 1
		end)

		return textButton
	end

	local frame = Instance.new("Frame", layerCollector)
	frame.Name = tostring(p) .. "DragBar"
	frame.BackgroundColor3 = Color3.new(39 / 255, 39 / 255, 39 / 255)
	frame.BorderColor3 = Color3.new(0, 0, 0)

	if size then
		frame.Size = UDim2.new(size.X.Scale, size.X.Offset, 0, 20) + UDim2.new(0, 20, 0, 0)
	else
		frame.Size = UDim2.new(0, 183, 0, 20)
	end

	if position then
		frame.Position = position
	end

	frame.Active = true
	frame.Draggable = true

	frame.MouseEnter:connect(function()
		frame.BackgroundColor3 = Color3.new(49 / 255, 49 / 255, 49 / 255)
	end)
	frame.MouseLeave:connect(function()
		frame.BackgroundColor3 = Color3.new(39 / 255, 39 / 255, 39 / 255)
	end)

	local barNameLabel = Instance.new("TextLabel", frame)
	barNameLabel.Name = "BarNameLabel"
	barNameLabel.Text = " " .. tostring(p)
	barNameLabel.TextColor3 = Color3.new(1, 1, 1)
	barNameLabel.TextStrokeTransparency = 0
	barNameLabel.Size = UDim2.new(1, 0, 1, 0)
	barNameLabel.Font = Enum.Font.ArialBold
	barNameLabel.FontSize = Enum.FontSize.Size18
	barNameLabel.TextXAlignment = Enum.TextXAlignment.Left
	barNameLabel.BackgroundTransparency = 1

	local menuButton = createMenuButton(
		UDim2.new(0, 15, 0, 17),
		UDim2.new(1, -16, 0.5, -8),
		"X",
		Enum.FontSize.Size14,
		"CloseButton",
		frame
	)
	local closeEvent = Instance.new("BindableEvent")
	closeEvent.Name = "CloseEvent"
	closeEvent.Parent = menuButton
	menuButton.MouseButton1Click:connect(function()
		closeEvent:Fire()
		menuButton.BackgroundTransparency = 1
	end)

	local menuButton2 = createMenuButton(
		UDim2.new(0, 15, 0, 17),
		UDim2.new(1, -51, 0.5, -8),
		"?",
		Enum.FontSize.Size14,
		"HelpButton",
		frame
	)
	local helpFrame = Instance.new("Frame", frame)
	helpFrame.Name = "HelpFrame"
	helpFrame.BackgroundColor3 = Color3.new(0, 0, 0)
	helpFrame.Size = UDim2.new(0, 300, 0, 552)
	helpFrame.Position = UDim2.new(1, 5, 0, 0)
	helpFrame.Active = true
	helpFrame.BorderSizePixel = 0
	helpFrame.Visible = false

	menuButton2.MouseButton1Click:connect(function()
		helpFrame.Visible = not helpFrame.Visible

		if helpFrame.Visible then
			menuButton2.Selected = true
			menuButton2.BackgroundTransparency = 0
			local layerCollectorAncestor = getLayerCollectorAncestor(helpFrame) -- inferred equivalent call

			if not layerCollectorAncestor then
				helpFrame.Position = UDim2.new(1, 5, 0, 0)
			elseif helpFrame.AbsolutePosition.X + helpFrame.AbsoluteSize.X > layerCollectorAncestor.AbsoluteSize.X then
				helpFrame.Position = UDim2.new(0, -5 - helpFrame.AbsoluteSize.X, 0, 0)
			else
				helpFrame.Position = UDim2.new(1, 5, 0, 0)
			end
		else
			menuButton2.Selected = false
			menuButton2.BackgroundTransparency = 1
		end
	end)

	local menuButton3 = createMenuButton(
		UDim2.new(0, 16, 0, 17),
		UDim2.new(1, -34, 0.5, -8),
		"-",
		Enum.FontSize.Size14,
		"MinimizeButton",
		frame
	)
	menuButton3.TextYAlignment = Enum.TextYAlignment.Top

	local minimizeFrame = Instance.new("Frame", frame)
	minimizeFrame.Name = "MinimizeFrame"
	minimizeFrame.BackgroundColor3 = Color3.new(73 / 255, 73 / 255, 73 / 255)
	minimizeFrame.BorderColor3 = Color3.new(0, 0, 0)
	minimizeFrame.Position = UDim2.new(0, 0, 1, 0)

	if size then
		minimizeFrame.Size = UDim2.new(size.X.Scale, size.X.Offset, 0, 50) + UDim2.new(0, 20, 0, 0)
	else
		minimizeFrame.Size = UDim2.new(0, 183, 0, 50)
	end

	minimizeFrame.Visible = false

	local minimizeButton = Instance.new("TextButton", minimizeFrame)
	minimizeButton.Position = UDim2.new(0.5, -50, 0.5, -20)
	minimizeButton.Name = "MinimizeButton"
	minimizeButton.Size = UDim2.new(0, 100, 0, 40)
	minimizeButton.Style = Enum.ButtonStyle.RobloxButton
	minimizeButton.Font = Enum.Font.ArialBold
	minimizeButton.FontSize = Enum.FontSize.Size18
	minimizeButton.TextColor3 = Color3.new(1, 1, 1)
	minimizeButton.Text = "Show"

	local separatingLine = Instance.new("Frame", frame)
	separatingLine.Name = "SeparatingLine"
	separatingLine.BackgroundColor3 = Color3.new(115 / 255, 115 / 255, 115 / 255)
	separatingLine.BorderSizePixel = 0
	separatingLine.Position = UDim2.new(1, -18, 0.5, -7)
	separatingLine.Size = UDim2.new(0, 1, 0, 14)

	local clone = separatingLine:clone()
	clone.Position = UDim2.new(1, -35, 0.5, -7)
	clone.Parent = frame

	local widgetContainer = Instance.new("Frame", frame)
	widgetContainer.Name = "WidgetContainer"
	widgetContainer.BackgroundTransparency = 1
	widgetContainer.Position = UDim2.new(0, 0, 1, 0)
	widgetContainer.BorderColor3 = Color3.new(0, 0, 0)

	if not p2 then
		widgetContainer.BackgroundTransparency = 0
		widgetContainer.BackgroundColor3 = Color3.new(72 / 255, 72 / 255, 72 / 255)
	end

	if size then
		if p2 then
			widgetContainer.Size = size
		else
			widgetContainer.Size = UDim2.new(0, frame.AbsoluteSize.X, size.Y.Scale, size.Y.Offset)
		end
	elseif p2 then
		widgetContainer.Size = UDim2.new(0, 163, 0, 400)
	else
		widgetContainer.Size = UDim2.new(0, frame.AbsoluteSize.X, 0, 400)
	end

	if position then
		widgetContainer.Position = position + UDim2.new(0, 0, 0, 20)
	end

	local v, v2, verticalDragger

	if p2 then
		local v3
		v, v3 = RbxGui.CreateTrueScrollingFrame()
		v2 = v3
		v.Size = UDim2.new(1, 0, 1, 0)
		v.BackgroundColor3 = Color3.new(72 / 255, 72 / 255, 72 / 255)
		v.BorderColor3 = Color3.new(0, 0, 0)
		v.Active = true
		v.Parent = widgetContainer
		v2.Parent = frame
		v2.BackgroundColor3 = Color3.new(72 / 255, 72 / 255, 72 / 255)
		v2.BorderSizePixel = 0
		v2.BackgroundTransparency = 0
		v2.Position = UDim2.new(1, -21, 1, 1)

		if size then
			v2.Size = UDim2.new(0, 21, size.Y.Scale, size.Y.Offset)
		else
			v2.Size = UDim2.new(0, 21, 0, 400)
		end

		local scrollDownButton = v2:FindFirstChild("ScrollDownButton")
		scrollDownButton.Position = UDim2.new(0, 0, 1, -20)

		local fakeLine = Instance.new("Frame", v2)
		fakeLine.Name = "FakeLine"
		fakeLine.BorderSizePixel = 0
		fakeLine.BackgroundColor3 = Color3.new(0, 0, 0)
		fakeLine.Size = UDim2.new(0, 1, 1, 1)
		fakeLine.Position = UDim2.new(1, 0, 0, 0)

		verticalDragger = Instance.new("TextButton", widgetContainer)
		verticalDragger.ZIndex = 2
		verticalDragger.AutoButtonColor = false
		verticalDragger.Name = "VerticalDragger"
		verticalDragger.BackgroundColor3 = Color3.new(50 / 255, 50 / 255, 50 / 255)
		verticalDragger.BorderColor3 = Color3.new(0, 0, 0)
		verticalDragger.Size = UDim2.new(1, 20, 0, 20)
		verticalDragger.Position = UDim2.new(0, 0, 1, 0)
		verticalDragger.Active = true
		verticalDragger.Text = ""

		local scrubFrame = Instance.new("Frame", verticalDragger)
		scrubFrame.Name = "ScrubFrame"
		scrubFrame.BackgroundColor3 = Color3.new(1, 1, 1)
		scrubFrame.BorderSizePixel = 0
		scrubFrame.Position = UDim2.new(0.5, -5, 0.5, 0)
		scrubFrame.Size = UDim2.new(0, 10, 0, 1)
		scrubFrame.ZIndex = 5
		local clone2 = scrubFrame:clone()
		clone2.Position = UDim2.new(0.5, -5, 0.5, -2)
		clone2.Parent = verticalDragger
		local clone3 = scrubFrame:clone()
		clone3.Position = UDim2.new(0.5, -5, 0.5, 2)
		clone3.Parent = verticalDragger

		while layerCollector and not layerCollector:IsA("LayerCollector") do
			layerCollector = layerCollector.Parent
		end

		local areaSoak = Instance.new("TextButton", layerCollector)
		areaSoak.Name = "AreaSoak"
		areaSoak.Size = UDim2.new(1, 0, 1, 0)
		areaSoak.BackgroundTransparency = 1
		areaSoak.BorderSizePixel = 0
		areaSoak.Text = ""
		areaSoak.ZIndex = 10
		areaSoak.Visible = false
		areaSoak.Active = true

		local v4 = false
		local v5 = nil
		verticalDragger.MouseEnter:connect(function()
			verticalDragger.BackgroundColor3 = Color3.new(60 / 255, 60 / 255, 60 / 255)
		end)
		verticalDragger.MouseLeave:connect(function()
			verticalDragger.BackgroundColor3 = Color3.new(50 / 255, 50 / 255, 50 / 255)
		end)
		verticalDragger.MouseButton1Down:connect(function(_, p3)
			v4 = true
			areaSoak.Visible = true
			v5 = p3
		end)
		areaSoak.MouseButton1Up:connect(function()
			v4 = false
			areaSoak.Visible = false
		end)
		areaSoak.MouseMoved:connect(function(_, p3)
			if not v4 then
				return
			end

			local v6 = p3 - v5

			if not v2.ScrollDownButton.Visible and v6 > 0 then
				return
			end

			if widgetContainer.Size.Y.Offset + v6 < 150 then
				widgetContainer.Size = UDim2.new(
					widgetContainer.Size.X.Scale,
					widgetContainer.Size.X.Offset,
					widgetContainer.Size.Y.Scale,
					150
				)
				v2.Size = UDim2.new(0, 21, 0, 150)
			else
				v5 = p3

				if widgetContainer.Size.Y.Offset + v6 >= 0 then
					widgetContainer.Size = UDim2.new(
						widgetContainer.Size.X.Scale,
						widgetContainer.Size.X.Offset,
						widgetContainer.Size.Y.Scale,
						widgetContainer.Size.Y.Offset + v6
					)
					v2.Size = UDim2.new(0, 21, 0, v2.Size.Y.Offset + v6)
				end
			end
		end)
	else
		v = nil
		verticalDragger = nil
		v2 = nil
	end

	local function switchMinimize() -- 2 equivalent calls inferred from this helper
		minimizeFrame.Visible = not minimizeFrame.Visible

		if p2 then
			v.Visible = not v.Visible
			verticalDragger.Visible = not verticalDragger.Visible
			v2.Visible = not v2.Visible
		else
			widgetContainer.Visible = not widgetContainer.Visible
		end

		if minimizeFrame.Visible then
			menuButton3.Text = "+"
		else
			menuButton3.Text = "-"
		end
	end

	minimizeButton.MouseButton1Click:connect(function()
		switchMinimize() -- inferred equivalent call
	end)

	menuButton3.MouseButton1Click:connect(function()
		switchMinimize() -- inferred equivalent call
	end)

	if p2 then
		return frame, v, helpFrame, closeEvent
	end

	return frame, widgetContainer, helpFrame, closeEvent
end

function RbxGui.Help(p)
	if p == "CreatePropertyDropDownMenu" or p == RbxGui.CreatePropertyDropDownMenu then
		return "Function CreatePropertyDropDownMenu.  Arguments: (instance, propertyName, enumType).  Side effect: returns a container with a drop-down-box that is linked to the 'property' field of 'instance' which is of type 'enumType'"
	end

	if p == "CreateDropDownMenu" or p == RbxGui.CreateDropDownMenu then
		return "Function CreateDropDownMenu.  Arguments: (items, onItemSelected).  Side effect: Returns 2 results, a container to the gui object and a 'updateSelection' function for external updating.  The container is a drop-down-box created around a list of items"
	end

	if p == "CreateMessageDialog" or p == RbxGui.CreateMessageDialog then
		return "Function CreateMessageDialog.  Arguments: (title, message, buttons). Side effect: Returns a gui object of a message box with 'title' and 'message' as passed in.  'buttons' input is an array of Tables contains a 'Text' and 'Function' field for the text/callback of each button"
	end

	if p == "CreateStyledMessageDialog" or p == RbxGui.CreateStyledMessageDialog then
		return "Function CreateStyledMessageDialog.  Arguments: (title, message, style, buttons). Side effect: Returns a gui object of a message box with 'title' and 'message' as passed in.  'buttons' input is an array of Tables contains a 'Text' and 'Function' field for the text/callback of each button, 'style' is a string, either Error, Notify or Confirm"
	end

	if p == "GetFontHeight" or p == RbxGui.GetFontHeight then
		return "Function GetFontHeight.  Arguments: (font, fontSize). Side effect: returns the size in pixels of the given font + fontSize"
	end

	if p ~= "LayoutGuiObjects" then
		local _ = p == RbxGui.LayoutGuiObjects
	end

	if p == "CreateScrollingFrame" or p == RbxGui.CreateScrollingFrame then
		return "Function CreateScrollingFrame.  Arguments: (orderList, style) Side effect: returns 4 objects, (scrollFrame, scrollUpButton, scrollDownButton, recalculateFunction).  'scrollFrame' can be filled with GuiObjects.  It will lay them out and allow scrollUpButton/scrollDownButton to interact with them.  Orderlist is optional (and specifies the order to layout the children.  Without orderlist, it uses the children order. style is also optional, and allows for a 'grid' styling if style is passed 'grid' as a string.  recalculateFunction can be called when a relayout is needed (when orderList changes)"
	end

	if p == "CreateTrueScrollingFrame" or p == RbxGui.CreateTrueScrollingFrame then
		return "Function CreateTrueScrollingFrame.  Arguments: (nil) Side effect: returns 2 objects, (scrollFrame, controlFrame).  'scrollFrame' can be filled with GuiObjects, and they will be clipped if not inside the frame's bounds. controlFrame has children scrollup and scrolldown, as well as a slider.  controlFrame can be parented to any guiobject and it will readjust itself to fit."
	end

	if p == "AutoTruncateTextObject" or p == RbxGui.AutoTruncateTextObject then
		return "Function AutoTruncateTextObject.  Arguments: (textLabel) Side effect: returns 2 objects, (textLabel, changeText).  The 'textLabel' input is modified to automatically truncate text (with ellipsis), if it gets too small to fit.  'changeText' is a function that can be used to change the text, it takes 1 string as an argument"
	end

	if p == "CreateSlider" or p == RbxGui.CreateSlider then
		return "Function CreateSlider.  Arguments: (steps, width, position) Side effect: returns 2 objects, (sliderGui, sliderPosition).  The 'steps' argument specifies how many different positions the slider can hold along the bar.  'width' specifies in pixels how wide the bar should be (modifiable afterwards if desired). 'position' argument should be a UDim2 for slider positioning. 'sliderPosition' is an IntValue whose current .Value specifies the specific step the slider is currently on."
	end

	if p == "CreateSliderNew" or p == RbxGui.CreateSliderNew then
		return "Function CreateSliderNew.  Arguments: (steps, width, position) Side effect: returns 2 objects, (sliderGui, sliderPosition).  The 'steps' argument specifies how many different positions the slider can hold along the bar.  'width' specifies in pixels how wide the bar should be (modifiable afterwards if desired). 'position' argument should be a UDim2 for slider positioning. 'sliderPosition' is an IntValue whose current .Value specifies the specific step the slider is currently on."
	end

	if p == "CreateLoadingFrame" or p == RbxGui.CreateLoadingFrame then
		return "Function CreateLoadingFrame.  Arguments: (name, size, position) Side effect: Creates a gui that can be manipulated to show progress for a particular action.  Name appears above the loading bar, and size and position are udim2 values (both size and position are optional arguments).  Returns 3 arguments, the first being the gui created. The second being updateLoadingGuiPercent, which is a bindable function.  This function takes one argument (two optionally), which should be a number between 0 and 1, representing the percentage the loading gui should be at.  The second argument to this function is a boolean value that if set to true will tween the current percentage value to the new percentage value, therefore our third argument is how long this tween should take. Our third returned argument is a BindableEvent, that when fired means that someone clicked the cancel button on the dialog."
	end

	if p == "CreateTerrainMaterialSelector" or p == RbxGui.CreateTerrainMaterialSelector then
		return "Function CreateTerrainMaterialSelector.  Arguments: (size, position) Side effect: Size and position are UDim2 values that specifies the selector's size and position.  Both size and position are optional arguments. This method returns 3 objects (terrainSelectorGui, terrainSelected, forceTerrainSelection).  terrainSelectorGui is just the gui object that we generate with this function, parent it as you like. TerrainSelected is a BindableEvent that is fired whenever a new terrain type is selected in the gui.  ForceTerrainSelection is a function that takes an argument of Enum.CellMaterial and will force the gui to show that material as currently selected."
	end
end

return RbxGui