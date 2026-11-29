local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RehearsalUI = require(ReplicatedStorage.Modules.RehearsalUI)
local PlayInstrument = ReplicatedStorage.InstrumentAudio.Remotes.PlayInstrument

local VibraphonePedal = {}
VibraphonePedal.__index = VibraphonePedal

function VibraphonePedal:Send()
	if self.LastSent == self.Depth then
		return
	end

	self.LastSent = self.Depth
	self.LastSentAt = os.clock()
	PlayInstrument:FireServer("Vibraphone", "Pedal", nil, self.Depth)
end

function VibraphonePedal:Update()
	local depth = math.round(math.max(self.KeyDepth, self.TriggerDepth, self.TouchDepth) * 100) / 100

	if self.Depth == depth then
		return
	end

	self.Depth = depth

	if self.Marker then
		self.Marker.Position = UDim2.fromScale(0.5, depth)
	end

	if self.Client.Emitter then
		self.Client.Pool:SetPedalDepth(self.Client.Emitter, depth)
	end

	local v = 0.05 - (os.clock() - self.LastSentAt)

	if depth == 0 or depth == 1 or v <= 0 then
		self:Send()
	elseif not self.Pending then
		self.Pending = task.delay(v, function()
			self.Pending = nil
			self:Send()
		end)
	end
end

function VibraphonePedal:Release()
	self.SpaceDown = false
	self.Pointer = nil
	self.KeyDepth = 0
	self.TriggerDepth = 0
	self.TouchDepth = 0
	self:Update()
end

function VibraphonePedal.new(client, p)
	local object = setmetatable({
		Client = client,
		Depth = 0,
		KeyDepth = 0,
		TriggerDepth = 0,
		TouchDepth = 0,
		LastSent = 0,
		LastSentAt = 0,
		Connections = {}
	}, VibraphonePedal)

	local function action(_, p2, data)
		local v = p2 == Enum.UserInputState.End or p2 == Enum.UserInputState.Cancel
		local v2 = client:IsInputActive() and not GuiService.MenuIsOpen

		if data.UserInputType == Enum.UserInputType.MouseWheel then
			if v2 and object.SpaceDown then
				if not v then
					object.KeyDepth = math.clamp(object.KeyDepth - data.Position.Z * 0.1, 0, 1)
				end
			else
				return Enum.ContextActionResult.Pass
			end
		elseif data.KeyCode == Enum.KeyCode.Space then
			if not (v2 or v) then
				return Enum.ContextActionResult.Pass
			end

			if v then
				object.SpaceDown = false
				object.KeyDepth = 0
			elseif p2 == Enum.UserInputState.Begin then
				object.SpaceDown = true
				object.KeyDepth = 1
			end
		else
			if data.KeyCode ~= Enum.KeyCode.ButtonL2 then
				return Enum.ContextActionResult.Pass
			end

			if v2 or v then
				object.TriggerDepth = v and 0 or math.clamp(data.Position.Z, 0, 1)

				if object.TriggerDepth < 0.025 then
					object.TriggerDepth = 0
				end
			else
				return Enum.ContextActionResult.Pass
			end
		end

		object:Update()

		if v2 then
			return Enum.ContextActionResult.Sink
		end

		return Enum.ContextActionResult.Pass
	end

	ContextActionService:BindActionAtPriority(
		"VibraphoneSustain",
		action,
		false,
		p,
		Enum.KeyCode.Space,
		Enum.KeyCode.ButtonL2,
		Enum.UserInputType.MouseWheel
	)

	for _, v in { UserInputService.WindowFocusReleased, UserInputService.TextBoxFocused, GuiService.MenuOpened } do
		table.insert(object.Connections, v:Connect(function()
			object:Release()
		end))
	end

	table.insert(object.Connections, UserInputService.GamepadDisconnected:Connect(function()
		object.TriggerDepth = 0
		object:Update()
	end))
	table.insert(object.Connections, UserInputService.InputChanged:Connect(function(input)
		if
			object.Pointer
			and (object.Pointer == input or object.Pointer.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
		then
			object:MovePointer(input)
		end
	end))
	table.insert(object.Connections, UserInputService.InputEnded:Connect(function(input)
		if
			object.Pointer == input
			or object.Pointer
			and object.Pointer.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseButton1
		then
			object.Pointer = nil
			object.TouchDepth = 0
			object:Update()
		end
	end))
	return object
end

function VibraphonePedal:MovePointer(p)
	local track = self.Track

	if not track or track.AbsoluteSize.Y <= 0 then
		return
	end

	self.TouchDepth = math.clamp((p.Position.Y - track.AbsolutePosition.Y) / track.AbsoluteSize.Y, 0, 1)
	self:Update()
end

function VibraphonePedal:BuildControl(p, position, size)
	local button = RehearsalUI.NewButton(p, "SustainPedal", "")
	button:SetAttribute("ButtonOutlineEnabled", false)
	button.Position = position
	button.Size = size
	button.Selectable = false
	local label = RehearsalUI.Label(button, "Title", "Pedal", 14, true)
	label.Size = UDim2.new(1, 0, 0, 24)
	label.TextXAlignment = Enum.TextXAlignment.Center
	local label2 = RehearsalUI.Label(button, "Shortcut", "", 11)
	label2.Position = UDim2.new(0, 0, 1, -28)
	label2.Size = UDim2.new(1, 0, 0, 28)
	label2.TextXAlignment = Enum.TextXAlignment.Center
	RehearsalUI.BindInput(label2, function(p2)
		label2.Text = p2 == "Keyboard" and "Space\n+ wheel" or p2 == "Gamepad" and "L2" or "Drag"
	end)
	local track = Instance.new("Frame")
	track.Name = "Track"
	track.AnchorPoint = Vector2.new(0.5, 0)
	track.Position = UDim2.new(0.5, 0, 0, 34)
	track.Size = UDim2.new(0, 5, 1, -72)
	track.BorderSizePixel = 0
	track.BackgroundColor3 = RehearsalUI.Muted
	track.Parent = button
	RehearsalUI.Corner(track, 3)
	local depth = Instance.new("Frame")
	depth.Name = "Depth"
	depth.AnchorPoint = Vector2.new(0.5, 0.5)
	depth.Position = UDim2.fromScale(0.5, self.Depth)
	depth.Size = UDim2.fromOffset(30, 9)
	depth.BorderSizePixel = 0
	depth.BackgroundColor3 = RehearsalUI.Text
	depth.Parent = track
	RehearsalUI.Corner(depth, 4)
	self.Track = track
	self.Marker = depth
	button.InputBegan:Connect(function(input)
		if self.Pointer or not self.Client:IsInputActive() then
			return
		end

		if
			input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1
		then
			self.Pointer = input
			self:MovePointer(input)
		end
	end)
	button.Destroying:Once(function()
		if self.Track ~= track then
			return
		end

		self.Track = nil
		self.Marker = nil
		self.Pointer = nil
		self.TouchDepth = 0
		self:Update()
	end)
end

function VibraphonePedal:Destroy()
	if self.Pending then
		task.cancel(self.Pending)
		self.Pending = nil
	end

	self:Release()
	ContextActionService:UnbindAction("VibraphoneSustain")

	for _, connection in self.Connections do
		connection:Disconnect()
	end
end

return VibraphonePedal