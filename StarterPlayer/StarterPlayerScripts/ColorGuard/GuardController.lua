local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local ColorGuardSystem = ReplicatedStorage:WaitForChild("ColorGuardSystem")
local Config = require(ColorGuardSystem:WaitForChild("Config"))
local Command = ColorGuardSystem:WaitForChild("Command")
local RehearsalUI = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RehearsalUI"))

local Control = ColorGuardSystem:FindFirstChild("Control")
local v = Control == nil

if not Control then
	Control = Instance.new("BindableEvent")
	Control.Name = "Control"
	Control.Parent = ColorGuardSystem
end

local colorGuardUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("ColorGuardUI")
colorGuardUI.Enabled = false
local moves = colorGuardUI:WaitForChild("Moves")
local responsiveScale = moves:WaitForChild("ResponsiveScale")
local moveList = moves:WaitForChild("MoveList")
local speed = moves:WaitForChild("Speed")
local label = speed:WaitForChild("Label")
local value = speed:WaitForChild("Value")
local hint = speed:WaitForChild("Hint")
local slower = speed:WaitForChild("Slower")
local faster = speed:WaitForChild("Faster")
local slider = speed:WaitForChild("Slider")
local track = slider:WaitForChild("Track")
local knob = slider:WaitForChild("Knob")
local fill = track:WaitForChild("Fill")
local moveToggle = colorGuardUI:WaitForChild("MoveToggle")
local move = colorGuardUI:WaitForChild("Templates"):WaitForChild("Move")

for _, button in moveList:GetChildren() do
	if button:IsA("GuiButton") then
		button:Destroy()
	end
end

slider.SelectionImageObject = slider:WaitForChild("SelectionImage")
slower.NextSelectionRight = slider
slider.NextSelectionLeft = slower
slider.NextSelectionRight = faster
faster.NextSelectionLeft = slider
moves.Visible = false
moveToggle.Visible = false
RehearsalUI.Motion(moves, "Left")

local v2 = nil
local v3 = nil
local v4 = nil
local v5 = nil
local connections = {}
local connections2 = {}
local connections3 = {}
local v6 = {}
local v7 = nil
local v8 = nil
local v9 = nil
local lastTime = 0
local v10 = nil
local count = 0
local v11 = false
local v12 = false
local v13 = RehearsalUI.InputKind()
local diedConnection = nil
local v14 = true

local function disconnectAll(connections4) -- 3 equivalent calls inferred from this helper
	for _, connection in connections4 do
		connection:Disconnect()
	end

	table.clear(connections4)
end

local function canControl() -- 20 equivalent calls inferred from this helper
	local v15 = v14 and v2 and v3

	if not v15 then
		return v15
	end

	if v4 == LocalPlayer.Character and v2.Parent == v4 then
		v15 = v5

		if v15 then
			if v5.Health > 0 then
				return v5.RigType == Enum.HumanoidRigType.R6
			end

			return false
		end
	else
		return false
	end

	return v15
end

local function selectedMove() -- 17 equivalent calls inferred from this helper
	if canControl() then -- inferred equivalent call
		return Config.FindMove(v3, v2:GetAttribute("GuardMove") or "Ready") or v3.Moves[1]
	end

	return nil
end

local function clearGuiFocus(ancestor) -- 3 equivalent calls inferred from this helper
	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(ancestor) then
		GuiService.SelectedObject = nil
	end
end

local function resize()
	local absoluteSize = colorGuardUI.AbsoluteSize
	v12 = absoluteSize.X < 600 or absoluteSize.Y < 500 or v13 == "Touch"
	local scale = math.clamp(math.min(absoluteSize.X / 1340, absoluteSize.Y / 700), 0.8, 1.5)
	local v15 = v12 and 100 or 64
	local v16 = math.clamp(math.floor(((absoluteSize.Y - v15 - 8) / scale - 128) / 40), 1, (math.clamp(#v6, 1, 6)))
	local v17 = v16 * 40 + 128
	responsiveScale.Scale = scale
	moveList.Size = UDim2.new(1, 0, 0, v16 * 40 + 4)
	moves.Size = UDim2.fromOffset(math.min(250, (absoluteSize.X - 16) / scale), v17)

	moves.Position = UDim2.fromOffset(8, (math.max(v15, (math.floor((absoluteSize.Y - v17 * scale) / 2)))))
	moves.Visible = v3 ~= nil and (not v12 or v11)
	moveToggle.Visible = v3 ~= nil and v12
	moveToggle.Text = v11 and "Close moves" or "Guard moves"

	if not moves.Visible then
		clearGuiFocus(moves) -- inferred equivalent call
		v9 = nil
	end
end

local function refreshSpeed()
	local v15 = Config.SupportsSpeed(selectedMove()) -- inferred equivalent call
	local v16 = v7 or v2 and Config.NormalizeSpeed(v2:GetAttribute("GuardSpeed")) or 1
	local v17 = (v16 - Config.SpeedMin) / (Config.SpeedMax - Config.SpeedMin)
	label.Text = v15 and "Speed" or "Speed (spins / tosses)"
	value.Text = string.format("%.2f×", v16)
	label.TextColor3 = v15 and RehearsalUI.Text or RehearsalUI.Muted
	value.TextColor3 = v15 and RehearsalUI.Text or RehearsalUI.Muted
	fill.Size = UDim2.new(v17, 0, 1, 0)
	fill.BackgroundTransparency = v15 and 0 or 0.6
	knob.Position = UDim2.new(v17, 0, 0.5, 0)
	knob.BackgroundTransparency = v15 and 0 or 0.6

	for _, v18 in { slower, slider, faster } do
		v18.Active = v15
		v18.Selectable = v15
		v18:SetAttribute("ButtonOutlineEnabled", v15 and v18 ~= slider)
		v18.TextColor3 = v15 and RehearsalUI.Text or RehearsalUI.Muted

		if v15 or GuiService.SelectedObject ~= v18 then
			continue
		end

		GuiService.SelectedObject = nil
	end
end

local function scrollToSelection() -- 2 equivalent calls inferred from this helper
	count += 1
	local v15 = count
	task.defer(function()
		RunService.RenderStepped:Wait()

		if not v14 or v15 ~= count or not (colorGuardUI.Enabled and moves.Visible) then
			return
		end

		local v16 = selectedMove() -- inferred equivalent call

		if not v16 then
			return
		end

		for _, v17 in v6 do
			local button = v17.button

			if v17.move.Id == v16.Id and button.Visible then
				local v18 = button.AbsolutePosition.Y - moveList.AbsolutePosition.Y
				local v19 = v18 + button.AbsoluteSize.Y
				local v20 = v18 < 0 and v18 or moveList.AbsoluteSize.Y < v19 and v19 - moveList.AbsoluteSize.Y or 0
				local v21 = math.max(0, moveList.AbsoluteCanvasSize.Y - moveList.AbsoluteSize.Y)
				moveList.CanvasPosition = Vector2.new(0, (math.clamp(moveList.CanvasPosition.Y + v20, 0, v21)))
				break
			end
		end
	end)
end

local function refresh()
	if not canControl() then -- inferred equivalent call
		colorGuardUI.Enabled = false
		return
	end

	colorGuardUI.Enabled = LocalPlayer:GetAttribute("UIHidden") ~= true

	if not colorGuardUI.Enabled then
		clearGuiFocus(colorGuardUI) -- inferred equivalent call
	end

	local v15 = selectedMove() -- inferred equivalent call

	for _, v16 in v6 do
		v16.button.Text = RehearsalUI.Shortcut(v16.move.Name, v16.move.Key, nil, v13)
		RehearsalUI.SetSelected(v16.button, v15 ~= nil and v16.move.Id == v15.Id)
	end

	refreshSpeed()
	hint.Text = v13 == "Keyboard" and "Key / Q / E: select | Click: play / stop"
		or v13 == "Gamepad" and "LB / RB: select | RT: play / stop"
		or "Select a move | Tap field: play / stop"

	resize()
	scrollToSelection() -- inferred equivalent call
end

local function send(p, value2): boolean
	if not canControl() or GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() then -- inferred equivalent call
		return false
	end

	if p == "Select" then
		if type(value2) ~= "string" or not Config.FindMove(v3, value2) then
			return false
		end

		v7 = nil
		v8 = nil
		v9 = nil
		v10 = nil
		Command:FireServer(v2, "Select", value2)
	elseif p == "Play" then
		local v15 = selectedMove() -- inferred equivalent call

		if not v15 or v15.Kind == "Pose" then
			return false
		end

		local guardPlaying = v2:GetAttribute("GuardPlaying") == true

		if guardPlaying and v15.Kind == "Once" then
			return false
		end

		Command:FireServer(v2, guardPlaying and "Stop" or "Play")
	elseif p == "Speed" then
		if
			not Config.SupportsSpeed(selectedMove()) -- inferred equivalent call
			or type(value2) ~= "number"
			or value2 ~= value2
			or math.abs(value2) == 1e999
		then
			return false
		end

		v7 = Config.NormalizeSpeed(value2)
		v8 = v7
		refreshSpeed()
	elseif p == "Stop" then
		Command:FireServer(v2, "Stop")
	else
		return false
	end

	return true
end

local function cycle(p)
	if not canControl() or #v3.Moves == 0 then -- inferred equivalent call
		return
	end

	local v15 = selectedMove() -- inferred equivalent call
	local v16 = nil

	for k, move2 in v3.Moves do
		if v15 and move2.Id == v15.Id then
			v16 = k
			break
		end
	end

	local v17 = v16 and (v16 - 1 + p) % #v3.Moves + 1 or p > 0 and 1 or #v3.Moves
	local id = v3.Moves[v17].Id

	if canControl() and not GuiService.MenuIsOpen then -- inferred equivalent call
		if UserInputService:GetFocusedTextBox() then
			return
		end

		if type(id) == "string" then
			if not Config.FindMove(v3, id) then
				return
			end

			v7 = nil
			v8 = nil
			v9 = nil
			v10 = nil
			Command:FireServer(v2, "Select", id)
		end
	end
end

local function clearTool()
	disconnectAll(connections) -- inferred equivalent call
	clearGuiFocus(colorGuardUI) -- inferred equivalent call
	count += 1
	v2 = nil
	v3 = nil
	colorGuardUI.Enabled = false
	v11 = false

	for _, v15 in v6 do
		v15.button:Destroy()
	end

	table.clear(v6)
	v7 = nil
	v8 = nil
	v9 = nil
	v10 = nil
	moveList.CanvasPosition = Vector2.zero
end

local function bindTool(tool)
	if not tool:IsA("Tool") or tool.Parent ~= v4 or tool == v2 then
		return
	end

	local v15 = Config.Get(tool)

	if not v15 or (not v5 or v5.Health <= 0 or v5.RigType ~= Enum.HumanoidRigType.R6) then
		return
	end

	clearTool()
	v2 = tool
	v3 = v15

	for k, move2 in v15.Moves do
		local clone = move:Clone()
		clone.Name = move2.Id
		clone.Text = move2.Name
		clone.Parent = moveList
		clone.LayoutOrder = k
		clone.TextWrapped = true
		table.insert(v6, { button = clone, move = move2 })
		clone.Activated:Connect(function()
			local id = move2.Id
			local v16

			if
				canControl() -- inferred equivalent call
				and not (GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox())
				and type(id) == "string"
				and Config.FindMove(v3, id)
			then
				v7 = nil
				v8 = nil
				v9 = nil
				v10 = nil
				Command:FireServer(v2, "Select", id)
				v16 = true
			else
				v16 = false
			end

			if v16 and v12 then
				v11 = false
				resize()
			end
		end)
	end

	for _, v16 in { "GuardMove", "GuardPlaying" } do
		table.insert(connections, tool:GetAttributeChangedSignal(v16):Connect(refresh))
	end

	table.insert(connections, tool.AncestryChanged:Connect(function()
		if tool == v2 and tool.Parent ~= v4 then
			clearTool()
		end
	end))
	table.insert(connections, tool:GetAttributeChangedSignal("GuardSpeed"):Connect(function()
		local speed2 = Config.NormalizeSpeed(tool:GetAttribute("GuardSpeed"))

		if not v9 and v8 == nil and (not v7 or math.abs(speed2 - v7) < 0.001) then
			v7 = nil
		end

		refreshSpeed()
	end))
	refresh()
end

local function clearCharacter() -- 3 equivalent calls inferred from this helper
	clearTool()
	disconnectAll(connections2) -- inferred equivalent call

	if diedConnection then
		diedConnection:Disconnect()
		diedConnection = nil
	end

	v4 = nil
	v5 = nil
end

local function bindHumanoid(humanoid)
	if diedConnection then
		diedConnection:Disconnect()
	end

	v5 = humanoid
	diedConnection = humanoid.Died:Connect(clearTool)

	for _, child in v4:GetChildren() do
		bindTool(child)
	end
end

local function bindCharacter(character)
	clearCharacter() -- inferred equivalent call
	v4 = character
	table.insert(connections2, character.ChildAdded:Connect(function(humanoid)
		if humanoid:IsA("Humanoid") then
			bindHumanoid(humanoid)
		else
			bindTool(humanoid)
		end
	end))
	table.insert(connections2, character.ChildRemoved:Connect(function(child)
		if child == v2 then
			clearTool()
		end

		if child == v5 then
			clearTool()

			if diedConnection then
				diedConnection:Disconnect()
				diedConnection = nil
			end

			v5 = nil
		end
	end))
	local humanoid = character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		bindHumanoid(humanoid)
	end
end

moveToggle.Activated:Connect(function()
	v11 = not v11
	resize()
	scrollToSelection() -- inferred equivalent call
end)
local function pointSpeed(position)
	if canControl() and Config.SupportsSpeed(selectedMove()) then -- inferred equivalent call
		local v15 = math.clamp((position.X - slider.AbsolutePosition.X) / math.max(1, slider.AbsoluteSize.X), 0, 1)
		local v16 = Config.SpeedMin + v15 * (Config.SpeedMax - Config.SpeedMin)

		if canControl() and not GuiService.MenuIsOpen then -- inferred equivalent call
			if UserInputService:GetFocusedTextBox() then
				return
			end

			if Config.SupportsSpeed(selectedMove()) and type(v16) == "number" and v16 == v16 then -- inferred equivalent call
				if math.abs(v16) == 1e999 then
					return
				end

				v7 = Config.NormalizeSpeed(v16)
				v8 = v7
				refreshSpeed()
			end
		end
	end
end
slider.InputBegan:Connect(function(input)
	if not Config.SupportsSpeed(selectedMove()) then -- inferred equivalent call
		return
	end

	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		v9 = input
		pointSpeed(input.Position)
	end
end)
slower.Activated:Connect(function()
	local v15 = (v7 or Config.NormalizeSpeed(v2 and v2:GetAttribute("GuardSpeed"))) - Config.SpeedStep

	if canControl() and not GuiService.MenuIsOpen then -- inferred equivalent call
		if UserInputService:GetFocusedTextBox() then
			return
		end

		if Config.SupportsSpeed(selectedMove()) and type(v15) == "number" and v15 == v15 then -- inferred equivalent call
			if math.abs(v15) == 1e999 then
				return
			end

			v7 = Config.NormalizeSpeed(v15)
			v8 = v7
			refreshSpeed()
		end
	end
end)
faster.Activated:Connect(function()
	local v15 = (v7 or Config.NormalizeSpeed(v2 and v2:GetAttribute("GuardSpeed"))) + Config.SpeedStep

	if canControl() and not GuiService.MenuIsOpen then -- inferred equivalent call
		if UserInputService:GetFocusedTextBox() then
			return
		end

		if Config.SupportsSpeed(selectedMove()) and type(v15) == "number" and v15 == v15 then -- inferred equivalent call
			if math.abs(v15) == 1e999 then
				return
			end

			v7 = Config.NormalizeSpeed(v15)
			v8 = v7
			refreshSpeed()
		end
	end
end)
table.insert(connections3, UserInputService.InputChanged:Connect(function(input)
	if
		v9
		and (input == v9 or v9.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
	then
		pointSpeed(input.Position)
	end
end))
table.insert(connections3, UserInputService.InputEnded:Connect(function(input)
	if input == v9 then
		pointSpeed(input.Position)
		v9 = nil
	end
end))
table.insert(connections3, UserInputService.WindowFocusReleased:Connect(function()
	v9 = nil
end))

table.insert(connections3, RunService.Heartbeat:Connect(function()
	if v8 == nil or os.clock() - lastTime < 0.125 then
		return
	end

	local v15 = v8
	v8 = nil

	if canControl() and Config.SupportsSpeed(selectedMove()) and v15 ~= v10 then -- inferred equivalent call
		lastTime = os.clock()
		v10 = v15
		Command:FireServer(v2, "Speed", v15)
	end
end))
table.insert(connections3, UserInputService.TouchTapInWorld:Connect(function(_, p)
	if not (p or v9) and canControl() and not GuiService.MenuIsOpen then -- inferred equivalent call
		if UserInputService:GetFocusedTextBox() then
			return
		end

		local v15 = selectedMove() -- inferred equivalent call

		if v15 then
			if v15.Kind == "Pose" then
				return
			end

			local guardPlaying = v2:GetAttribute("GuardPlaying") == true

			if guardPlaying and v15.Kind == "Once" then
				return
			end

			Command:FireServer(v2, guardPlaying and "Stop" or "Play")
		end
	end
end))

if Control:IsA("BindableEvent") then
	table.insert(connections3, Control.Event:Connect(send))
end

table.insert(connections3, colorGuardUI:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize))
table.insert(connections3, LocalPlayer:GetAttributeChangedSignal("UIHidden"):Connect(refresh))
RehearsalUI.BindInput(colorGuardUI, function(p)
	v13 = p
	refresh()
end)

table.insert(connections3, UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if canControl() and GuiService.SelectedObject == slider and not GuiService.MenuIsOpen then -- inferred equivalent call
		if input.KeyCode == Enum.KeyCode.Left or input.KeyCode == Enum.KeyCode.DPadLeft then
			local v15 = (v7 or Config.NormalizeSpeed(v2:GetAttribute("GuardSpeed"))) - Config.SpeedStep

			if not canControl() or GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() then -- inferred equivalent call
				return
			end

			if not (Config.SupportsSpeed(selectedMove()) and type(v15) == "number" and v15 == v15) then -- inferred equivalent call
				return
			end

			if math.abs(v15) == 1e999 then
				return
			end

			v7 = Config.NormalizeSpeed(v15)
			v8 = v7
			refreshSpeed()

			return
		elseif input.KeyCode == Enum.KeyCode.Right or input.KeyCode == Enum.KeyCode.DPadRight then
			local v15 = (v7 or Config.NormalizeSpeed(v2:GetAttribute("GuardSpeed"))) + Config.SpeedStep

			if not canControl() or GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() then -- inferred equivalent call
				return
			end

			if not (Config.SupportsSpeed(selectedMove()) and type(v15) == "number" and v15 == v15) then -- inferred equivalent call
				return
			end

			if math.abs(v15) == 1e999 then
				return
			end

			v7 = Config.NormalizeSpeed(v15)
			v8 = v7
			refreshSpeed()

			return
		end
	end

	if
		not gameProcessed
		and canControl() -- inferred equivalent call
		and not (GuiService.MenuIsOpen or GuiService.SelectedObject or UserInputService:GetFocusedTextBox() or v9)
	then
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			if canControl() and not GuiService.MenuIsOpen then -- inferred equivalent call
				if UserInputService:GetFocusedTextBox() then
					return
				end

				local v15 = selectedMove() -- inferred equivalent call

				if v15 then
					if v15.Kind == "Pose" then
						return
					end

					local guardPlaying = v2:GetAttribute("GuardPlaying") == true

					if guardPlaying and v15.Kind == "Once" then
						return
					end

					Command:FireServer(v2, guardPlaying and "Stop" or "Play")
				end
			end
		elseif input.UserInputType == Enum.UserInputType.Keyboard then
			if input.KeyCode == Enum.KeyCode.Q then
				cycle(-1)
				return
			end

			if input.KeyCode == Enum.KeyCode.E then
				cycle(1)
				return
			end

			for _, move2 in v3.Moves do
				if input.KeyCode.Name == move2.Key then
					local id = move2.Id

					if not canControl() or GuiService.MenuIsOpen then -- inferred equivalent call
						break
					end

					if UserInputService:GetFocusedTextBox() then
						return
					end

					if type(id) ~= "string" then
						break
					end

					if not Config.FindMove(v3, id) then
						return
					end

					v7 = nil
					v8 = nil
					v9 = nil
					v10 = nil
					Command:FireServer(v2, "Select", id)

					return
				end
			end
		end
	end
end))

ContextActionService:BindAction("ColorGuardControls", function(_, p, p2)
	if
		not canControl() -- inferred equivalent call
		or GuiService.MenuIsOpen
		or GuiService.SelectedObject
		or UserInputService:GetFocusedTextBox()
	then
		return Enum.ContextActionResult.Pass
	end

	if p ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Sink
	end

	if p2.KeyCode == Enum.KeyCode.ButtonL1 then
		cycle(-1)
	elseif p2.KeyCode == Enum.KeyCode.ButtonR1 then
		cycle(1)
	elseif
		p2.KeyCode == Enum.KeyCode.ButtonR2
		and canControl() -- inferred equivalent call
		and not (GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox())
	then
		local v15 = selectedMove() -- inferred equivalent call

		if v15 and v15.Kind ~= "Pose" then
			local guardPlaying = v2:GetAttribute("GuardPlaying") == true

			if not guardPlaying or v15.Kind ~= "Once" then
				Command:FireServer(v2, guardPlaying and "Stop" or "Play")
			end
		end
	end

	return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.ButtonL1, Enum.KeyCode.ButtonR1, Enum.KeyCode.ButtonR2)

table.insert(connections3, LocalPlayer.CharacterAdded:Connect(bindCharacter))
table.insert(connections3, LocalPlayer.CharacterRemoving:Connect(function(character)
	if v4 == character then
		clearCharacter() -- inferred equivalent call
	end
end))

if LocalPlayer.Character then
	bindCharacter(LocalPlayer.Character)
end

script.Destroying:Once(function()
	v14 = false
	clearCharacter() -- inferred equivalent call
	disconnectAll(connections3) -- inferred equivalent call
	ContextActionService:UnbindAction("ColorGuardControls")
	colorGuardUI:Destroy()

	if v and Control.Parent then
		Control:Destroy()
	end
end)