local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
game:GetService("MarketplaceService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Icon = require(ReplicatedStorage:WaitForChild("TopbarPlus"):WaitForChild("Icon"))
local RehearsalUI = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RehearsalUI"))
local InstrumentSystem = ReplicatedStorage:WaitForChild("InstrumentSystem")
local SkinRemote = InstrumentSystem:WaitForChild("SkinRemote")
local InstrumentColors = require(InstrumentSystem:WaitForChild("InstrumentColors"))
local ColorGuardSystem = ReplicatedStorage:WaitForChild("ColorGuardSystem")
local GuardAppearance = require(ColorGuardSystem:WaitForChild("GuardAppearance"))
local AppearanceCommand = ColorGuardSystem:WaitForChild("AppearanceCommand")
local Shop = ReplicatedStorage:WaitForChild("Shop")
require(Shop:WaitForChild("ShopCatalog"))
local function ownsColors(): boolean -- 6 equivalent calls inferred from this helper
	return LocalPlayer:GetAttribute("OwnsInstrumentColors") == true
end

local Text = RehearsalUI.Text
local Muted = RehearsalUI.Muted

local v = Icon.new():setName("InstrumentColors"):setImage(1003599877):setImageScale(0.65):setOrder(2):setWidth(44):setCaption("Equipment colors")
local v2 = Icon.new():setName("InstrumentShop"):setImage(11385395241):setImageScale(0.65):setOrder(3):setWidth(44):setCaption("Shop")

local InstrumentCustomization = PlayerGui:WaitForChild("InstrumentCustomization")
InstrumentCustomization.Enabled = LocalPlayer:GetAttribute("UIHidden") ~= true
local Colors = InstrumentCustomization:WaitForChild("Colors")
local Close = Colors.Top.Close
local Status = Colors.Status
local Regions = Colors.Regions
local clones = { Regions.Region1, Regions.Region2, Regions.Region3 }
local region4 = Regions.Region3:Clone()
region4.Name = "Region4"
region4.Visible = false
region4.Parent = Regions
table.insert(clones, region4)
local Controls = Colors.Controls
local Brass = Controls.Brass
local BrassLabel = Controls.BrassLabel
local Silver = Controls.Silver
local SilverLabel = Controls.SilverLabel
local ColorWheel = Controls.ColorWheel
local BrightnessShade = ColorWheel.BrightnessShade
local Selector = ColorWheel.Selector
local Locked = ColorWheel.Locked
local Brightness = Controls.Brightness
local UIGradient = Brightness.UIGradient
local selector = Brightness.Selector
local locked = Brightness.Locked
local Swatch = Controls.Swatch
local ColorValue = Controls.ColorValue
local Reset = Controls.Reset
local EmptyState = Colors.EmptyState

local ShopPanel = require(Shop:WaitForChild("ShopPanel"))
local v3 = ShopPanel.Create(InstrumentCustomization)
local frame = v3.Frame
local close = v3.Close
RehearsalUI.Motion(Colors, "Left")

local tool = nil
local v4 = nil
local v5 = nil
local region2 = nil
local v6 = {}
local function fn() end
local function currentTarget() -- 6 equivalent calls inferred from this helper
	return GuardAppearance.GetPlayerTarget(LocalPlayer) or InstrumentColors.GetPlayerTarget(LocalPlayer)
end

local function canCustomize() -- 2 equivalent calls inferred from this helper
	return v5 ~= nil or ownsColors() -- inferred equivalent call
end

local function presetColor(p) -- 6 equivalent calls inferred from this helper
	if v5 then
		return GuardAppearance.GetColor(tool, region2, true)
	end

	if region2 then
		return InstrumentColors.GetRegion(v4, region2).DefaultColor
	end

	return InstrumentColors.GetPresetColor(v4, p)
end

local v7 = 0
local v8 = 0
local backgroundTransparency = 1
local v9 = nil
local v10 = nil
local lastTime = 0
local connections = {}
local function updatePicker()
	local color = Color3.fromHSV(v7, v8, backgroundTransparency)
	Selector.Position = UDim2.fromOffset(
		math.cos(v7 * 3.141592653589793 * 2) * v8 * 94 + 94,
		94 - math.sin(v7 * 3.141592653589793 * 2) * v8 * 94
	)
	BrightnessShade.BackgroundTransparency = backgroundTransparency
	UIGradient.Color = ColorSequence.new(Color3.new(0, 0, 0), Color3.fromHSV(v7, v8, 1))
	selector.Position = UDim2.fromScale(backgroundTransparency, 0.5)
	Swatch.BackgroundColor3 = color

	if not ColorValue:IsFocused() then
		ColorValue.Text = "#" .. color:ToHex():upper()
	end

	return color
end

local function readFinish()
	if not tool or v9 or v10 then
		return
	end

	local v11

	if v5 then
		v11 = GuardAppearance.GetColor(tool, region2)
	else
		v11 = tool:GetAttribute(InstrumentColors.ColorAttribute(region2))
	end

	if typeof(v11) ~= "Color3" then
		v11 = presetColor(tool:GetAttribute("SkinId")) -- inferred equivalent call
	end

	local hsv, v12, v13 = v11:ToHSV()

	if v13 > 0 then
		if v12 > 0 then
			v7 = hsv
		end

		v8 = v12
	end

	backgroundTransparency = v13
	updatePicker()
end
local function refreshAccess() -- 2 equivalent calls inferred from this helper
	local visible = canCustomize() -- inferred equivalent call
	Locked.Visible = not visible
	locked.Visible = not visible
	Selector.Visible = visible
	selector.Visible = visible

	if not visible then
		v9 = nil

		if v10 and v10.id == "Custom" then
			v10 = nil
		end
	end
end
local function refreshRegions()
	local regions = v4 and v4.Regions
	Regions.Visible = regions ~= nil
	Colors.Size = UDim2.fromOffset(300, regions and 452 or 414)
	Controls.Position = UDim2.fromOffset(0, regions and 132 or 94)

	for k, v11 in clones do
		local v12 = regions and regions[k]
		v11.Visible = v12 ~= nil

		if not v12 then
			continue
		end

		local v13 = (264 - (#regions - 1) * 4) / #regions
		v11.Position = UDim2.fromOffset((k - 1) * (v13 + 4), 0)
		v11.Size = UDim2.fromOffset(v13, 30)
		v11.Text = v12.Name
		RehearsalUI.Variant(v11, region2 == v12.Id and "Selected" or "Neutral")
	end
end
local function refreshTool()
	local v11 = currentTarget() -- inferred equivalent call

	if v11 ~= tool then
		v10 = nil
		v9 = nil

		for _, connection in connections do
			connection:Disconnect()
		end

		table.clear(connections)
		tool = v11
		v7 = 0
		v8 = 0
		backgroundTransparency = 1
		v5 = tool and GuardAppearance.GetDefinition(tool)
		v4 = v5 or tool and InstrumentColors.GetDefinition(tool:GetAttribute("InstrumentId"))
		local regions = v4 and v4.Regions
		region2 = regions and (v6[v4.Id] or regions[1].Id)

		if tool then
			local v12 = { "SkinId", "CustomColor" }

			if v5 then
				v12 = {}

				for _, region in v5.Regions do
					table.insert(v12, "GuardColor" .. region.Id)
				end
			elseif regions then
				for _, region in regions do
					if region.Id ~= "Main" then
						table.insert(v12, InstrumentColors.ColorAttribute(region.Id))
					end
				end
			end

			for _, v13 in v12 do
				table.insert(connections, tool:GetAttributeChangedSignal(v13):Connect(readFinish))
			end
		end
	end

	Controls.Visible = tool ~= nil
	EmptyState.Visible = tool == nil

	if v4 then
		Status.Text = v4.DisplayName

		local v12 = v4.HasMetalPresets and 29 or 65.5
		Brass.Position = UDim2.fromOffset(23, v12)
		BrassLabel.Position = UDim2.fromOffset(8, v12 + 37)
		BrassLabel.Text = v4.HasMetalPresets and "Brass" or "Default"
		Brass.BackgroundColor3 = presetColor("Brass") -- inferred equivalent call
		local backgroundColor

		if v5 then
			backgroundColor = Text
		else
			backgroundColor = InstrumentColors.GetPresetColor(v4, "Silver")
		end

		Silver.BackgroundColor3 = backgroundColor
		Silver.Visible = v4.HasMetalPresets == true
		SilverLabel.Visible = v4.HasMetalPresets == true
	else
		Status.Text = "Nothing equipped"
	end

	refreshRegions()
	refreshAccess() -- inferred equivalent call
	readFinish()
	fn()
end
local function queueFinish(id, color)
	if not tool or currentTarget() ~= tool or id == "Custom" and v5 == nil and not ownsColors() then -- inferred equivalent call
		return
	end

	v10 = {
		tool = tool,
		id = id,
		color = color,
		guard = v5 ~= nil,
		region = region2
	}
end
local v11 = nil
local v12 = nil
local text = nil
ColorValue.Focused:Connect(function()
	v11 = tool
	v12 = region2
	text = ColorValue.Text
	task.defer(function()
		if ColorValue:IsFocused() then
			ColorValue.CursorPosition = #ColorValue.Text + 1
			ColorValue.SelectionStart = 1
		end
	end)
end)
ColorValue.FocusLost:Connect(function()
	local v13 = ColorValue.Text:gsub("%s", ""):gsub("^#", "")

	if #v13 == 3 and v13:match("^%x%x%x$") then
		v13 = v13:gsub("(.)", "%1%1")
	end

	if v13:upper() == (text or ""):gsub("^#", ""):upper() then
		updatePicker()
	elseif not tool or tool ~= v11 or region2 ~= v12 or v5 == nil and not ownsColors() then -- inferred equivalent call
		updatePicker()
	elseif v13:match("^%x%x%x%x%x%x$") then
		v7, v8, backgroundTransparency = Color3.fromHex(v13):ToHSV()
		queueFinish("Custom", updatePicker())
	else
		ColorValue.TextColor3 = Color3.fromRGB(255, 140, 140)
		updatePicker()
		task.delay(1, function()
			ColorValue.TextColor3 = Text
		end)
	end
end)
local function sendPending()
	if not v10 then
		return
	end

	local v13 = v10
	v10 = nil

	if v13.tool == tool and currentTarget() == tool and (v13.guard or v13.id ~= "Custom" or ownsColors()) then -- inferred equivalent call
		lastTime = os.clock()

		if v13.guard then
			AppearanceCommand:FireServer(v13.tool, v13.region, v13.color)
		else
			SkinRemote:FireServer(v13.id, v13.color, v13.tool, v13.region)
		end
	end
end
RunService.Heartbeat:Connect(function()
	if os.clock() - lastTime >= 0.3 then
		sendPending()
	end
end)

for k, v13 in clones do
	v13.Activated:Connect(function()
		if not (v4 and v4.Regions) then
			return
		end

		local region = v4.Regions[k]

		if not region or region.Id == region2 then
			return
		end

		sendPending()
		v9 = nil
		region2 = region.Id
		v6[v4.Id] = region2
		Brass.BackgroundColor3 = presetColor("Default") -- inferred equivalent call
		refreshRegions()
		readFinish()
	end)
end

local function preset(id) -- 1 equivalent call inferred from this helper
	if not v4 then
		return
	end

	v9 = nil
	local v13 = if id == "Default" then v4.Default else id
	v7, v8, backgroundTransparency = presetColor(v13):ToHSV() -- inferred equivalent call
	updatePicker()
	queueFinish(id, nil)
end
Brass.Activated:Connect(function()
	preset(v4 and v4.HasMetalPresets and "Brass" or "Default") -- inferred equivalent call
end)
Silver.Activated:Connect(function()
	if not v4 then
		return
	end

	v9 = nil

	v7, v8, backgroundTransparency = presetColor("Silver"):ToHSV() -- inferred equivalent call
	updatePicker()

	if tool then
		if currentTarget() ~= tool then -- inferred equivalent call
			return
		end

		v10 = {
			tool = tool,
			id = "Silver",
			color = nil,
			guard = v5 ~= nil,
			region = region2
		}
	end
end)
Reset.Activated:Connect(function()
	if not v4 then
		return
	end

	v9 = nil
	v7, v8, backgroundTransparency = presetColor(v4.Default):ToHSV() -- inferred equivalent call
	updatePicker()

	if tool then
		if currentTarget() ~= tool then -- inferred equivalent call
			return
		end

		v10 = {
			tool = tool,
			id = "Default",
			color = nil,
			guard = v5 ~= nil,
			region = region2
		}
	end
end)

local function pick(position)
	if not (v9 and tool) or v5 == nil and not ownsColors() then -- inferred equivalent call
		return
	end

	local vector2 = Vector2.new(position.X, position.Y)

	if v9.kind == "wheel" then
		local v13 = ColorWheel.AbsoluteSize.X / 2
		local v14 = vector2 - (ColorWheel.AbsolutePosition + ColorWheel.AbsoluteSize / 2)
		v7 = -math.atan2(v14.Y, v14.X) / 6.283185307179586 % 1
		v8 = math.clamp(v14.Magnitude / v13, 0, 1)
	else
		backgroundTransparency = math.clamp(
			(vector2.X - Brightness.AbsolutePosition.X) / Brightness.AbsoluteSize.X,
			0,
			1
		)
	end

	local color = updatePicker()

	if tool then
		if not (currentTarget() == tool and canCustomize()) then -- inferred equivalent call
			return
		end

		v10 = {
			tool = tool,
			id = "Custom",
			color = color,
			guard = v5 ~= nil,
			region = region2
		}
	end
end
local function startDrag(kind, input)
	if
		not (tool and Colors.Visible)
		or v5 == nil and not ownsColors() -- inferred equivalent call
		or input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch
	then
		return
	end

	if v9 then
		return
	end

	v9 = { kind = kind, input = input }
	pick(input.Position)
end
ColorWheel.InputBegan:Connect(function(input)
	startDrag("wheel", input)
end)
Brightness.InputBegan:Connect(function(input)
	startDrag("brightness", input)
end)
UserInputService.InputChanged:Connect(function(input)
	if
		v9
		and (input == v9.input or v9.input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
	then
		pick(input.Position)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if v9 and input == v9.input then
		pick(input.Position)
		v9 = nil
	end
end)
UserInputService.WindowFocusReleased:Connect(function()
	v9 = nil
end)

local function showPanel(p, p2)
	local v13 = LocalPlayer:GetAttribute("UIHidden") and Icon.getIcon("UIToggle")

	if v13 then
		v13:deselect()
	end

	InstrumentCustomization.Enabled = true
	Colors.Visible = p == Colors
	frame.Visible = p == frame
	v9 = nil
	refreshTool()

	if p == frame then
		v3.Open(p2)
	end
end
v:bindEvent("selected", function()
	showPanel(Colors)
end)
v:bindEvent("deselected", function()
	Colors.Visible = false
	v9 = nil
end)
v2:bindEvent("selected", function(_, p)
	showPanel(frame, p == "EquipmentColors" and "Items" or nil)
end)
v2:bindEvent("deselected", function()
	frame.Visible = false
end)
Close.Activated:Connect(function()
	v:deselect()
end)
close.Activated:Connect(function()
	v2:deselect()
end)
local function openColorShop()
	if v2.isSelected then
		showPanel(frame, "Items")
	else
		v2:select("EquipmentColors")
	end
end
Locked.Activated:Connect(openColorShop)
locked.Activated:Connect(openColorShop)
LocalPlayer:GetAttributeChangedSignal("OwnsInstrumentColors"):Connect(function()
	refreshAccess() -- inferred equivalent call
	readFinish()
end)
LocalPlayer:GetAttributeChangedSignal("UIHidden"):Connect(function()
	if LocalPlayer:GetAttribute("UIHidden") then
		v:deselect()
		v2:deselect()
	end
end)
local connections2 = {}
local function onCharacter(character)
	for _, connection in connections2 do
		connection:Disconnect()
	end

	table.clear(connections2)
	table.insert(connections2, character.ChildAdded:Connect(refreshTool))
	table.insert(connections2, character.ChildRemoved:Connect(refreshTool))
	refreshTool()
end
LocalPlayer.CharacterAdded:Connect(onCharacter)
LocalPlayer.CharacterRemoving:Connect(function()
	v10 = nil
	v9 = nil

	for _, connection in connections do
		connection:Disconnect()
	end

	table.clear(connections)
	tool = nil
	v4 = nil
	v5 = nil
	region2 = nil
	refreshRegions()
	Controls.Visible = false
	EmptyState.Visible = true
end)

if LocalPlayer.Character then
	onCharacter(LocalPlayer.Character)
end

workspace.ChildAdded:Connect(function(model)
	if model:IsA("Model") then
		task.defer(refreshTool)
	end
end)
workspace.ChildRemoved:Connect(function(child)
	if child == tool then
		task.defer(refreshTool)
	end
end)
LocalPlayer:GetAttributeChangedSignal("ActivePitInstrument"):Connect(refreshTool)
fn = function()
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return
	end

	local viewportSize = currentCamera.ViewportSize
	local guiInset, v13 = GuiService:GetGuiInset()
	local v14 = viewportSize.Y - guiInset.Y - v13.Y

	local poseUI = PlayerGui:FindFirstChild("PoseUI")
	local poses = poseUI and poseUI.Enabled and poseUI:FindFirstChild("Poses")
	local v15 = not (poses and poses.Visible) and 16 or poses.AbsoluteSize.X + 16

	local v16 = math.clamp(math.min(viewportSize.X / 1340, v14 / 700), 0.8, 1.5)

	local v17 = v5 and (viewportSize.X >= 650 and 278 or 16) or v15

	if viewportSize.X <= v17 + 16 or v14 <= 24 then
		return
	end

	frame.Position = UDim2.new(0.5, 0, 0.5, (v13.Y - guiInset.Y) / 2)
	frame.ResponsiveScale.Scale = math.min(
		v16,
		(viewportSize.X - 32) / frame.Size.X.Offset,
		(v14 - 24) / frame.Size.Y.Offset
	)
	local scale = math.min(v16, (viewportSize.X - v17 - 16) / 300, (v14 - 24) / Colors.Size.Y.Offset)
	Colors.ResponsiveScale.Scale = scale
	local v18 = scale * 300
	local v19 = Colors.Size.Y.Offset * scale
	Colors.Position = UDim2.fromOffset(
		math.clamp(viewportSize.X * 0.35 - v18 / 2, v17, (math.max(v17, viewportSize.X - v18 - 16))),
		(math.clamp(viewportSize.Y * 0.45 - guiInset.Y - v19 / 2, 12, (math.max(12, v14 - v19 - 12))))
	)
end
local viewportSizeChangedConnection = nil
local function watchCamera() -- 1 equivalent call inferred from this helper
	if viewportSizeChangedConnection then
		viewportSizeChangedConnection:Disconnect()
	end

	if workspace.CurrentCamera then
		viewportSizeChangedConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fn)
	end

	fn()
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(fn)
frame:GetPropertyChangedSignal("Size"):Connect(function()
	fn()
end)
watchCamera() -- inferred equivalent call
refreshTool()