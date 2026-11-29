local InstrumentUI = {}

local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RehearsalUI = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RehearsalUI"))

local UIBuilders = script.Parent:WaitForChild("UIBuilders")

local modules = {
	PadRow = require(UIBuilders:WaitForChild("PadRow")),
	TenorGrid = require(UIBuilders:WaitForChild("TenorGrid")),
	Grid4x2 = require(UIBuilders:WaitForChild("Grid4x2")),
	KeyboardPiano = require(UIBuilders:WaitForChild("KeyboardPiano"))
}

local StarterGui = game:GetService("StarterGui")
local InstrumentHUD = StarterGui:WaitForChild("InstrumentHUD")

local function template(p) -- 3 equivalent calls inferred from this helper
	local clone = InstrumentHUD.Templates[p]:Clone()
	clone.Visible = true
	return clone
end

function InstrumentUI.KeyboardInset(p, p2)
	local poseUI = p.Parent and p.Parent:FindFirstChild("PoseUI")
	local poses = poseUI and poseUI:FindFirstChild("Poses")
	local v = p.AbsoluteSize.Y < 500 and 88 or 0

	if poseUI and poseUI.Enabled and poses and poses.Visible and poses.Size.X.Scale == 0 then
		v = poses.Position.X.Offset + poses.Size.X.Offset + 12
	end

	if UserInputService.TouchEnabled or not (p2 and v <= (p.AbsoluteSize.X - p2) / 2) then
		return v
	end

	return 0
end

function InstrumentUI.CreateRoot(parent)
	local instrumentAudioGui = InstrumentHUD:Clone()
	instrumentAudioGui.Name = "InstrumentAudioGui"
	instrumentAudioGui.Templates:Destroy()
	instrumentAudioGui.Enabled = true
	instrumentAudioGui.Parent = parent

	local padBar = instrumentAudioGui.PadBar
	local instrumentHeader = instrumentAudioGui.InstrumentHeader

	local mobileScale = padBar.MobileScale
	local function updateScale()
		local absoluteSize = instrumentAudioGui.AbsoluteSize

		if absoluteSize.X <= 0 then
			return
		end

		local v = padBar:GetAttribute("Keyboard") and 1
			or math.clamp(math.min(absoluteSize.X / 1340, absoluteSize.Y / 700), 1, 1.5)
		mobileScale.Scale = math.min(v, math.max(1, absoluteSize.X - 24) / math.max(1, padBar.Size.X.Offset))
		local v2 = math.min(1, mobileScale.Scale)
		local padHeight = padBar:GetAttribute("PadHeight")

		if padHeight then
			padHeight /= v2

			if math.abs(padBar.Size.Y.Offset - padHeight) > 0.5 then
				padBar.Size = UDim2.fromOffset(padBar.Size.X.Offset, padHeight)
			end

			for _, button in ipairs(padBar:GetDescendants()) do
				if not button:IsA("TextButton") then
					continue
				end

				if button.Name == "Pad" then
					button.Content.Label.TextSize = math.min(32, 15 / v2)
				elseif button.Name == "BankButton" then
					button.Size = UDim2.fromOffset(56 / v2, 40 / v2)
					button.TextSize = 14 / v2
				end
			end
		end

		local v3 = UserInputService.TouchEnabled and 90 or 100
		local v4 = padBar:GetAttribute("Keyboard")
			and InstrumentUI.KeyboardInset(instrumentAudioGui, padBar:GetAttribute("KeyboardNaturalWidth"))
			or 0
		padBar.Position = UDim2.new(0.5, v4 / 2, 1, -v3)
		instrumentHeader.Size = UDim2.fromOffset(padBar.Size.X.Offset * mobileScale.Scale, 48)
		instrumentHeader.Position = UDim2.new(0.5, v4 / 2, 1, -v3 - padBar.Size.Y.Offset * mobileScale.Scale - 4)
	end
	task.defer(updateScale)
	instrumentAudioGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateScale)
	padBar:GetPropertyChangedSignal("Size"):Connect(updateScale)
	padBar:GetAttributeChangedSignal("PadHeight"):Connect(updateScale)
	padBar:GetAttributeChangedSignal("Keyboard"):Connect(updateScale)

	return instrumentAudioGui, padBar
end

function InstrumentUI.SetPadText(instance, controlLabel)
	instance:SetAttribute("ControlLabel", controlLabel)
	local match, v = controlLabel:match("^(.-)%s*%[(.-)%]$")
	local text = (match or controlLabel):gsub("(%l)(%d)", "%1 %2"):gsub("^%l", string.upper)
	instance.Content.Label.Text = text
	instance.Content.Key.Text = v or ""
	local key = instance.Content.Key
	key.Visible = v ~= nil and v ~= "?" and RehearsalUI.InputKind() == "Keyboard"
end

function InstrumentUI.MakePad(parent, controlLabel: string)
	local pad = template("Pad") -- inferred equivalent call
	pad.Size = UDim2.new(0, 110, 1, 0)
	pad:SetAttribute("ControlLabel", controlLabel)
	pad.Parent = parent
	RehearsalUI.BindButtonFeedback(pad)
	pad.Selectable = true
	RehearsalUI.BindInput(pad, function()
		InstrumentUI.SetPadText(pad, pad:GetAttribute("ControlLabel") or "")
	end)
	return pad
end

function InstrumentUI:BindActionPad(p, p2)
	self.UIConns = self.UIConns or {}
	table.insert(self.UIConns, p.InputBegan:Connect(function(input)
		local userInputType = input.UserInputType

		if userInputType == Enum.UserInputType.MouseButton1 or userInputType == Enum.UserInputType.Touch then
			self:Trigger(p2)
		end
	end))
	table.insert(self.UIConns, p.Activated:Connect(function(p3)
		local userInputType = p3 and p3.UserInputType

		if userInputType == Enum.UserInputType.MouseButton1 or userInputType == Enum.UserInputType.Touch then
			return
		end

		self:Trigger(p2)
	end))
end

local function makeKey(p, parent, value, value2) -- 2 equivalent calls inferred from this helper
	local key = template(p) -- inferred equivalent call
	key.Parent = parent
	local keyLabel = key.KeyLabel
	keyLabel.Text = value or ""
	key.NoteLabel.Text = value2 or ""
	RehearsalUI.BindInput(keyLabel, function(p2)
		keyLabel.Visible = p2 == "Keyboard"
	end)
	return key
end

function InstrumentUI.MakeWhiteKey(parent, value: string?, value2: string?)
	return makeKey("WhiteKey", parent, value, value2) -- inferred equivalent call
end

function InstrumentUI.MakeBlackKey(parent, value: string?, value2: string?)
	return makeKey("BlackKey", parent, value, value2) -- inferred equivalent call
end

function InstrumentUI:ResizeBarForCount(p: number)
	local v = p * 110 + math.max(0, p - 1) * 4
	self.Size = UDim2.new(0, math.clamp(v, 260, 900), 0, 64)
end

function InstrumentUI.MakeBankButton(parent)
	local bankButton = template("BankButton") -- inferred equivalent call
	bankButton.Text = ""
	bankButton.Parent = parent
	RehearsalUI.BindButtonFeedback(bankButton)
	bankButton.Selectable = true
	return bankButton
end

function InstrumentUI:SetBankButtonColor(p: string, p2)
	self.BackgroundColor3 = RehearsalUI.Surface
	self.BackgroundTransparency = 0.5
	self.TextColor3 = RehearsalUI.Text
	RehearsalUI.SetSelected(self, p ~= "Hits")
	local text = p == "Buzzes" and "Buzz" or p

	if p2 and UserInputService.KeyboardEnabled then
		text ..= "\n[" .. p2.Name .. "]"
	end

	self.Text = text
end

function InstrumentUI.Build(p)
	local kind = p.Config.Ui and p.Config.Ui.Kind or "PadRow"
	(modules[kind] or modules.PadRow).Build(p, InstrumentUI)

	if kind ~= "KeyboardPiano" then
		p.Bar:SetAttribute("PadHeight", p.Bar.Size.Y.Offset)
	end
end

return InstrumentUI