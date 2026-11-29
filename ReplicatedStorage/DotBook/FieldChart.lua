local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RehearsalUI = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RehearsalUI"))

local color = Color3.fromRGB(250, 251, 249)
local color2 = Color3.fromRGB(228, 234, 234)
local color3 = Color3.fromRGB(209, 219, 219)
local color4 = Color3.fromRGB(159, 175, 176)
local color5 = Color3.fromRGB(61, 79, 80)
local color6 = Color3.fromRGB(66, 123, 171)
local color7 = Color3.fromRGB(113, 127, 130)

local count = 0

local function frame(parent, name, backgroundColor, zIndex) -- 5 equivalent calls inferred from this helper
	local frame2 = Instance.new("Frame")
	frame2.Name = name
	frame2.BorderSizePixel = 0
	frame2.BackgroundColor3 = backgroundColor
	frame2.ZIndex = zIndex
	frame2.Parent = parent
	return frame2
end

local function label(parent, name, text, p, p2, color8, textSize)
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = name
	textLabel.Text = text
	textLabel.FontFace = RehearsalUI.Bold
	textLabel.TextSize = textSize
	textLabel.TextColor3 = color8
	textLabel.BackgroundTransparency = 1
	textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	textLabel.Position = UDim2.fromScale(p, p2)
	textLabel.Size = UDim2.fromOffset(32, 16)
	textLabel.ZIndex = 4
	textLabel.Parent = parent
	return textLabel
end

local function makeDot(parent, name, markerColor, p)
	local v = p and 12 or 9
	local frame2 = Instance.new("Frame")
	frame2.Name = name
	frame2.BorderSizePixel = 0
	frame2.BackgroundColor3 = markerColor
	frame2.ZIndex = p and 9 or 8
	frame2.Parent = parent

	frame2.AnchorPoint = Vector2.new(0.5, 0.5)
	frame2.Size = UDim2.fromOffset(v, v)
	frame2.Visible = false
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(1, 0)
	uiCorner.Parent = frame2
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color5
	uiStroke.Thickness = p and 2 or 1
	uiStroke.Parent = frame2
	return frame2
end

local function placeDot(dot, p) -- 3 equivalent calls inferred from this helper
	dot.Visible = p ~= nil

	if p then
		dot.Position = UDim2.fromScale(p.X, p.Y)
	end
end

local function placeSegment(p, p2, p3, absoluteSize)
	if not p2 or not p3 or p2 == p3 or absoluteSize.X < 1 then
		p.Visible = false
		return
	end

	local vector2 = Vector2.new((p3.X - p2.X) * absoluteSize.X, (p3.Y - p2.Y) * absoluteSize.Y)
	p.Position = UDim2.fromScale((p2.X + p3.X) / 2, (p2.Y + p3.Y) / 2)
	p.Size = UDim2.new(vector2.Magnitude / absoluteSize.X, 0, 0, 2)
	p.Rotation = math.deg((math.atan2(vector2.Y, vector2.X)))
	p.Visible = true
end

return {
	new = function(parent, data, callback, callback2)
		local parent2 = frame(parent, "FieldChart", color, 1) -- inferred equivalent call
		RehearsalUI.Corner(parent2)
		parent2.Size = UDim2.fromScale(1, 1)
		parent2.ClipsDescendants = true
		parent2.Active = true
		local parent3 = frame(parent2, "FieldBounds", color, 2) -- inferred equivalent call
		parent3.AnchorPoint = Vector2.new(0.5, 0.5)
		parent3.Position = UDim2.fromScale(0.5, 0.5)
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Color = color5
		uiStroke.Thickness = 1
		uiStroke.Parent = parent3

		local v = { {}, {} }

		local function gridLine(p, p2, backgroundColor, i)
			local frame2 = Instance.new("Frame")
			frame2.Name = p and "YardGrid" or "DepthGrid"
			frame2.BorderSizePixel = 0
			frame2.BackgroundColor3 = backgroundColor
			frame2.ZIndex = 2
			frame2.Parent = parent3

			frame2.AnchorPoint = Vector2.new(0.5, 0.5)
			local position

			if p then
				position = UDim2.fromScale(p2, 0.5)
			else
				position = UDim2.fromScale(0.5, p2)
			end

			frame2.Position = position
			local size

			if p then
				size = UDim2.new(0, 1, 1, 0)
			else
				size = UDim2.new(1, 0, 0, 1)
			end

			frame2.Size = size

			if i % 4 ~= 0 then
				table.insert(v[i % 2 == 1 and 1 or 2], frame2)
			end
		end

		local depthSteps = data.depthSteps or 160 / data.aspectRatio
		local v2 = {}
		local v3 = { hs = {}, college = {} }

		for i = 1, 159 do
			local v4 = i % 4 == 0
			local v5

			if i % 8 == 0 then
				v5 = color4
			else
				v5 = if v4 then color3 else color2
			end

			gridLine(true, i / 160, v5, i)
		end

		for i = 1, math.ceil(depthSteps) - 1 do
			local v4 = 1 - i / depthSteps
			local v5 = if i % 4 == 0 then color3 else color2
			gridLine(false, v4, v5, i)
		end

		local function tick(name, p, p2, p3, p4, color8)
			local frame2 = frame(parent3, name, color8, 3) -- inferred equivalent call
			frame2.AnchorPoint = Vector2.new(0.5, 0.5)
			frame2.Position = UDim2.fromScale(p, p2)
			frame2.Size = UDim2.new(p3, 2, 0, p4)
			return frame2
		end

		for i = 5, 95, 5 do
			local v4 = i / 100
			local text = tostring((math.min(i, 100 - i)))
			local v5 = label(parent3, "FrontYardNumber", text, v4, data.frontNumberV or 0.86, color5, 13)
			local v6 = label(parent3, "BackYardNumber", text, v4, data.backNumberV or 0.14, color5, 13)
			v6.Rotation = 180

			for _, v7 in { v5, v6 } do
				v7.TextStrokeColor3 = color
				v7.TextStrokeTransparency = 0.1
			end

			table.insert(v2, { v5, v6, i })
			table.insert(v3.hs, tick("BackHash", v4, data.backHashV, 0.008, 2, color5))
			table.insert(v3.hs, tick("FrontHash", v4, data.frontHashV, 0.008, 2, color5))

			if data.collegeBackHashV and data.collegeFrontHashV then
				table.insert(v3.college, tick("CollegeBackHash", v4, data.collegeBackHashV, 0.008, 2, color5))
				table.insert(v3.college, tick("CollegeFrontHash", v4, data.collegeFrontHashV, 0.008, 2, color5))
			end

			for _, v7 in data.gackRows or {} do
				tick("Gack", v4, v7, 0.0035, 1, color4)
			end
		end

		local function edgeLabel(name, text, p, p2, textXAlignment)
			local v4 = label(parent3, name, text, p, p2 and 1 or 0, color5, 10)
			v4.AnchorPoint = Vector2.new(p, p2 and 0 or 1)
			v4.Position = UDim2.new(p, 0, p2 and 1 or 0, p2 and 1 or -1)
			v4.Size = UDim2.fromOffset(70, 15)
			v4.TextXAlignment = textXAlignment
		end
		edgeLabel("SideOne", "SIDE 1", 0, true, Enum.TextXAlignment.Left)
		edgeLabel("SideTwo", "SIDE 2", 1, true, Enum.TextXAlignment.Right)
		edgeLabel("Front", "FRONT", 0.5, true, Enum.TextXAlignment.Center)
		edgeLabel("Back", "BACK", 0.5, false, Enum.TextXAlignment.Center)
		local frame2 = frame(parent3, "PreviousPath", color7, 5) -- inferred equivalent call
		local frame3 = frame(parent3, "NextPath", color6, 6) -- inferred equivalent call

		for _, v4 in { frame2, frame3 } do
			v4.Visible = false
			v4.BackgroundTransparency = 0.3
			v4.AnchorPoint = Vector2.new(0.5, 0.5)
		end

		local dot = makeDot(parent3, "PreviousDot", data.markerColor, false)
		local dot2 = makeDot(parent3, "NextDot", data.markerColor, false)
		local dot3 = makeDot(parent3, "CurrentDot", data.markerColor, true)
		local v4 = nil
		local v5 = nil
		local v6 = nil
		local class = {}
		local v7 = nil
		function class:setHashMode(p)
			if p == v7 or not v3[p] then
				return
			end

			v7 = p

			for k, v8 in v3 do
				for _, v9 in v8 do
					v9.Visible = k == p
				end
			end
		end
		class:setHashMode("hs")
		function class:setDots(p, p2, p3)
			v4 = p
			v5 = p2
			v6 = p3
			placeDot(dot3, v4) -- inferred equivalent call
			placeDot(dot, v5) -- inferred equivalent call
			placeDot(dot2, v6) -- inferred equivalent call
			placeSegment(frame2, v5, v4, parent3.AbsoluteSize)
			placeSegment(frame3, v4, v6, parent3.AbsoluteSize)
		end

		local placeOrDragDot = Instance.new("TextButton")
		placeOrDragDot.Name = "PlaceOrDragDot"
		placeOrDragDot.BackgroundTransparency = 1
		placeOrDragDot.Text = ""
		placeOrDragDot.AutoButtonColor = false
		placeOrDragDot:SetAttribute("ButtonOutlineEnabled", false)
		placeOrDragDot.Selectable = false
		placeOrDragDot.Size = UDim2.fromScale(1, 1)
		placeOrDragDot.ZIndex = 10
		placeOrDragDot.Parent = parent3
		local v8 = 1
		local v9 = Vector2.new(0.5, 0.5)
		local v10 = Vector2.zero
		local v11 = Vector2.zero
		local x = nil

		local function positionField()
			if v10.X == 0 then
				return
			end

			local v12 = v10 * v8

			local vector2 = Vector2.new(
				math.min(0.5, math.max(1, v11.X - 16) / (2 * v12.X)),
				(math.min(0.5, math.max(1, v11.Y - 30) / (2 * v12.Y)))
			)

			v9 = Vector2.new(math.clamp(v9.X, vector2.X, 1 - vector2.X), (math.clamp(v9.Y, vector2.Y, 1 - vector2.Y)))
			local v13 = v12 / v11
			local v14 = Vector2.new(0.5, 0.5) + (Vector2.new(0.5, 0.5) - v9) * v13
			parent3.Position = UDim2.fromScale(v14.X, v14.Y)

			if v12.X == x and parent3.Size == UDim2.fromScale(v13.X, v13.Y) then
				return
			end

			parent3.Size = UDim2.fromScale(v13.X, v13.Y)
			x = v12.X
			local v15 = v12.X / 160

			for k, v16 in v do
				local visible = v15 * k >= 6.5

				for _, v17 in v16 do
					v17.Visible = visible
				end
			end

			for _, v16 in v2 do
				local visible = v12.X >= 470 or v16[3] % 10 == 0

				v16[1].Visible = visible
				v16[1].TextSize = v12.X >= 420 and 13 or 12
				v16[2].Visible = visible
				v16[2].TextSize = v12.X >= 420 and 13 or 12
			end
		end

		local function resize()
			v11 = parent2.AbsoluteSize

			if v11.X < 1 or v11.Y < 1 then
				v10 = Vector2.zero
				return
			end

			local v12 = math.max(1, (math.min(v11.X - 16, (v11.Y - 30) * data.aspectRatio)))
			v10 = Vector2.new(v12, v12 / data.aspectRatio)
			positionField()
		end

		local function transform(p, p2, p3) -- 4 equivalent calls inferred from this helper
			if v10.X == 0 then
				return
			end

			local v12 = parent2.AbsolutePosition + v11 / 2
			local v13 = v9 + (p - v12) / (v10 * v8)
			local v14 = v8
			v8 = math.clamp(v8 * p3, 1, 8)
			v9 = v13 - (p2 - v12) / (v10 * v8)
			positionField()

			if v8 ~= v14 and callback2 then
				callback2(v8)
			end
		end

		function class.zoomBy(_, p)
			local v12 = parent2.AbsolutePosition + v11 / 2
			transform(v12, v12, p) -- inferred equivalent call
		end
		function class.fit(_)
			v8 = 1
			v9 = Vector2.new(0.5, 0.5)
			positionField()

			if callback2 then
				callback2(v8)
			end
		end

		parent2:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
		parent3:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			class:setDots(v4, v5, v6)
		end)
		resize()

		local function inside(p, p2): boolean -- 3 equivalent calls inferred from this helper
			local v12 = p2 - p.AbsolutePosition
			return v12.X >= 0 and v12.Y >= 0 and v12.X < p.AbsoluteSize.X and v12.Y < p.AbsoluteSize.Y
		end

		local function pointOf(input) -- 8 equivalent calls inferred from this helper
			return Vector2.new(input.Position.X, input.Position.Y)
		end

		local function mousePoint() -- 1 equivalent call inferred from this helper
			return UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
		end

		local function placeAt(p) -- 3 equivalent calls inferred from this helper
			if inside(parent2, p) and inside(parent3, p) then -- inferred equivalent call
				local v12 = (p - parent3.AbsolutePosition) / parent3.AbsoluteSize
				callback(v12.X, v12.Y)
			end
		end

		local flag = false
		local v12 = nil
		local inputs = {}
		local v13 = {}
		local v14 = false
		local function stopGestures() -- 1 equivalent call inferred from this helper
			flag = false
			v12 = nil
			v14 = false
			table.clear(inputs)
			table.clear(v13)
		end

		local connections = {}
		local v15 = true
		local instances = {}
		local function checkVisibility()
			v15 = true

			for _, instance in instances do
				if
					instance:IsA("GuiObject") and not instance.Visible
					or instance:IsA("ScreenGui") and not instance.Enabled
				then
					v15 = false
					stopGestures() -- inferred equivalent call
					break
				end
			end
		end

		local instance = parent2

		while instance do
			if instance:IsA("GuiObject") or instance:IsA("ScreenGui") then
				table.insert(instances, instance)
				table.insert(
					connections,
					instance:GetPropertyChangedSignal(instance:IsA("ScreenGui") and "Enabled" or "Visible"):Connect(checkVisibility)
				)
			end

			instance = instance.Parent
		end

		checkVisibility()
		local function overChart(p) -- 3 equivalent calls inferred from this helper
			return v15 and not GuiService.MenuIsOpen and inside(parent2, p) -- inferred equivalent call
		end

		count += 1
		local v16 = "DotBookChartCamera" .. count
		ContextActionService:BindActionAtPriority(v16, function(_, _, p)
			if overChart(mousePoint()) or p.UserInputType == Enum.UserInputType.MouseButton2 and v12 then -- inferred equivalent call
				return Enum.ContextActionResult.Sink
			end

			return Enum.ContextActionResult.Pass
		end, false, Enum.ContextActionPriority.High.Value + 1, Enum.UserInputType.MouseWheel, Enum.UserInputType.MouseButton2)

		table.insert(connections, UserInputService.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton2 and overChart(pointOf(input)) then -- inferred equivalent call
				flag = false
				v12 = pointOf(input) -- inferred equivalent call
			end
		end))
		placeOrDragDot.InputBegan:Connect(function(input)
			if not v15 then
				return
			end

			if input.UserInputType == Enum.UserInputType.Touch then
				table.insert(inputs, input)
				v13[input] = pointOf(input) -- inferred equivalent call

				if #inputs > 1 then
					v14 = true
				end
			elseif input.UserInputType == Enum.UserInputType.MouseButton1 and not v12 then
				flag = true
				placeAt(pointOf(input)) -- inferred equivalent call
			end
		end)
		table.insert(connections, UserInputService.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseWheel then
				local v17 = pointOf(input) -- inferred equivalent call

				if overChart(v17) and input.Position.Z ~= 0 then -- inferred equivalent call
					transform(v17, v17, 1.25 ^ input.Position.Z) -- inferred equivalent call
				end
			elseif input.UserInputType == Enum.UserInputType.MouseMovement then
				local v17 = pointOf(input) -- inferred equivalent call

				if v12 then
					transform(v12, v17, 1) -- inferred equivalent call
					v12 = v17
				elseif flag then
					placeAt(v17) -- inferred equivalent call
				end
			elseif v13[input] then
				local v17 = pointOf(input) -- inferred equivalent call
				local v18

				if input == inputs[1] then
					v18 = inputs[2]
				elseif input == inputs[2] then
					v18 = inputs[1]
				end

				if v18 then
					local v19 = v13[v18]
					local v20 = v13[input]
					local v21 = math.max(8, (v20 - v19).Magnitude)
					transform((v20 + v19) / 2, (v17 + v19) / 2, math.max(8, (v17 - v19).Magnitude) / v21) -- inferred equivalent call
				end

				v13[input] = v17
			end
		end))
		table.insert(connections, UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				flag = false
			elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
				v12 = nil
			elseif v13[input] then
				if not v14 and input.UserInputState == Enum.UserInputState.End then
					placeAt(pointOf(input)) -- inferred equivalent call
				end

				v13[input] = nil
				table.remove(inputs, table.find(inputs, input))

				if #inputs == 0 then
					v14 = false
				end
			end
		end))
		table.insert(connections, UserInputService.WindowFocusReleased:Connect(stopGestures))
		parent2.Destroying:Once(function()
			ContextActionService:UnbindAction(v16)

			for _, connection in connections do
				connection:Disconnect()
			end
		end)
		function class.destroy(_)
			parent2:Destroy()
		end
		return class
	end
}