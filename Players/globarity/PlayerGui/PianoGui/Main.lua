local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RehearsalUI = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RehearsalUI"))
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local PianoKeyboardLayout = require(ReplicatedStorage2:WaitForChild("InstrumentAudio"):WaitForChild("Client"):WaitForChild("PianoKeyboardLayout"))
local ContextActionService = game:GetService("ContextActionService")

local v = Enum.ContextActionPriority.High.Value + 1000

local v2 = PianoKeyboardLayout.Build(36, 96)
local index = PianoKeyboardLayout.Index(v2)
local v3 = {}

local keyCodeSet = {}
local v4 = {}

for i, v5 in ipairs(v2) do
	v3[v5.NoteId] = i

	if not v5.KeyCode or keyCodeSet[v5.KeyCode] then
		continue
	end

	keyCodeSet[v5.KeyCode] = true
	table.insert(v4, v5.KeyCode)
end

for _, v5 in ipairs({
	Enum.KeyCode.LeftShift,
	Enum.KeyCode.RightShift,
	Enum.KeyCode.LeftControl,
	Enum.KeyCode.RightControl,
	Enum.KeyCode.Backspace,
	Enum.KeyCode.Return
}) do
	table.insert(v4, v5)
end

local object = setmetatable({}, { __mode = "k" })
Gui = script.Parent
Player = game.Players.LocalPlayer
PlayingEnabled = false

ScriptReady = false

PianoId = nil
Connector = game.Workspace:WaitForChild("GlobalPianoConnector")

function Receive(p, ...)
	local v5 = { ... }

	if not ScriptReady then
		return
	end

	if p == "activate" then
		if not PlayingEnabled then
			Activate(v5[1], v5[2])
		end
	elseif p == "deactivate" then
		if PlayingEnabled then
			Deactivate()
		end
	elseif p == "play" and Player ~= v5[1] then
		PlayNoteServer(v5[2], v5[3], v5[4], v5[5])
	end
end
function Activate(p, p2)
	PlayingEnabled = true
	MakeHumanoidConnections()
	MakeKeyboardConnections()
	MakeGuiConnections()
	SetCamera(p)
	SetSounds(p2)
	ShowPiano()
end
function Deactivate()
	PlayingEnabled = false
	BreakHumanoidConnections()
	BreakKeyboardConnections()
	BreakGuiConnections()
	HidePiano()
	ReturnCamera()
	Jump()
end
function PlayNoteClient(value)
	if not PlayingEnabled or type(value) ~= "number" or value ~= math.floor(value) or value < 1 or value > 61 then
		return
	end

	PlayNoteSound(value)
	HighlightPianoKey(value)
	Connector:FireServer("play", value)
end
function PlayNoteServer(p, p2, p3)
	PlayNoteSound(p, p2, p3)
end
function Abort()
	Connector:FireServer("abort")
end

Connector.OnClientEvent:connect(Receive)

local UserInputService = game:GetService("UserInputService")
InputService = UserInputService
Mouse = Player:GetMouse()
TextBoxFocused = false
FocusLost = false
ShiftLock = false

function KeyDown(p)
	local keyCode = p.KeyCode

	if keyCode == Enum.KeyCode.Return then
		if FocusLost then
			FocusLost = false
		else
			ToggleCaps()
		end
	else
		FocusLost = false

		if keyCode == Enum.KeyCode.Backspace then
			Deactivate()
			return
		end

		local v5, v6 = PianoKeyboardLayout.ReadModifiers(InputService)

		if ShiftLock then
			v5 = not v5
		end

		local resolved = PianoKeyboardLayout.Resolve(index, keyCode, v5, v6)

		if resolved then
			PlayNoteClient(v3[resolved.NoteId])
		end
	end
end

function TextFocus()
	TextBoxFocused = true
end
function TextUnfocus()
	FocusLost = true
	TextBoxFocused = false
end

JumpConnection = nil
FocusConnection = InputService.TextBoxFocused:connect(TextFocus)
UnfocusConnection = InputService.TextBoxFocusReleased:connect(TextUnfocus)

function MakeKeyboardConnections()
	ContextActionService:UnbindAction("LegacyPianoKeyboard")
	ContextActionService:BindActionAtPriority("LegacyPianoKeyboard", function(_, p, p2)
		if PlayingEnabled and not (TextBoxFocused or InputService:GetFocusedTextBox()) then
			if p == Enum.UserInputState.Begin then
				KeyDown(p2)
			end

			return Enum.ContextActionResult.Sink
		end

		return Enum.ContextActionResult.Pass
	end, false, v, table.unpack(v4))
end
function BreakKeyboardConnections()
	ContextActionService:UnbindAction("LegacyPianoKeyboard")
end

PianoGui = Gui.PianoGui

for _, button in ipairs(PianoGui.Keys:GetChildren()) do
	if not button:IsA("GuiButton") then
		continue
	end

	button:SetAttribute("CustomButtonFeedback", true)
	button.AutoButtonColor = false
end

function ShowPiano()
	PianoGui:TweenPosition(UDim2.new(0.5, -380, 1, -220), Enum.EasingDirection.Out, Enum.EasingStyle.Sine, 0.5, true)
end
function HidePiano()
	PianoGui:TweenPosition(UDim2.new(0.5, -380, 1, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Sine, 0.5, true)
end
function IsBlack(p)
	if p % 12 == 2 or p % 12 == 4 or p % 12 == 7 or p % 12 == 9 or p % 12 == 11 then
		return true
	end
end

function HighlightPianoKey(p)
	local key = PianoGui.Keys[p]
	local v5 = (object[key] or 0) + 1
	object[key] = v5
	RehearsalUI.SetSelected(key, true)
	task.delay(0.12, function()
		if key.Parent and object[key] == v5 then
			RestorePianoKey(p)
		end
	end)
end
function RestorePianoKey(p)
	local key = PianoGui.Keys[p]
	RehearsalUI.SetSelected(key, false)
end

function PianoKeyPressed(p, p2)
	local name = p.UserInputType.Name

	if name == "MouseButton1" or name == "Touch" then
		PlayNoteClient(p2)
	end
end

function ExitButtonPressed(p)
	local name = p.UserInputType.Name

	if name == "MouseButton1" or name == "Touch" then
		Deactivate()
	end
end

function ToggleCaps()
	ShiftLock = not ShiftLock

	if ShiftLock then
		PianoGui.CapsButton.BackgroundColor3 = Color3.new(1, 1, 1)
		PianoGui.CapsButton.BackgroundTransparency = 0.8
		PianoGui.CapsButton.BorderColor3 = Color3.new(154 / 255, 103 / 255, 0)
		PianoGui.CapsButton.TextColor3 = Color3.new(1, 1, 1)
	else
		PianoGui.CapsButton.BackgroundColor3 = Color3.new(0, 0, 0)
		PianoGui.CapsButton.BackgroundTransparency = 0.5
		PianoGui.CapsButton.BorderColor3 = Color3.new(68 / 255, 68 / 255, 68 / 255)
		PianoGui.CapsButton.TextColor3 = Color3.fromRGB(190, 194, 192)
	end
end

function CapsButtonPressed(p)
	local name = p.UserInputType.Name

	if name == "MouseButton1" or name == "Touch" then
		ToggleCaps()
	end
end

PianoKeysConnections = {}
ExitButtonConnection = nil
CapsButtonConnection = nil

function MakeGuiConnections()
	for _, button in pairs(PianoGui.Keys:GetChildren()) do
		if not button:IsA("GuiButton") then
			continue
		end

		table.insert(PianoKeysConnections, button.InputBegan:Connect(function(input)
			PianoKeyPressed(input, (tonumber(button.Name)))
		end))
		table.insert(PianoKeysConnections, button.Activated:Connect(function(p)
			if p and p.UserInputType.Name:match("^Gamepad") then
				PlayNoteClient((tonumber(button.Name)))
			end
		end))
	end

	ExitButtonConnection = PianoGui.ExitButton.Activated:Connect(Deactivate)
	CapsButtonConnection = PianoGui.CapsButton.Activated:Connect(ToggleCaps)
end
function BreakGuiConnections()
	for _, v5 in pairs(PianoKeysConnections) do
		v5:disconnect()
	end

	table.clear(PianoKeysConnections)

	ExitButtonConnection:disconnect()
	CapsButtonConnection:disconnect()
end

local ContentProvider2 = game:GetService("ContentProvider")
ContentProvider = ContentProvider2

LocalSounds = { "233836579", "233844049", "233845680", "233852841", "233854135", "233856105" }

SoundFolder = Gui.SoundFolder
ExistingSounds = {}

function PreloadAudio(items)
	for _, item in pairs(items) do
		ContentProvider:Preload("rbxassetid://" .. item)
	end
end
function SetSounds(p)
	PreloadAudio(p)
	LocalSounds = p
end

local ReplicatedStorage3 = game:GetService("ReplicatedStorage")
local PlayerPreferences = require(ReplicatedStorage3:WaitForChild("Modules"):WaitForChild("PlayerPreferences"))

function PlayNoteSound(value, _, _, p)
	if type(value) ~= "number" or value ~= math.floor(value) or value < 1 or value > 61 then
		return
	end

	local v5 = p or LocalSounds
	local v6 = (value - 1) % 12 + 1
	local v7 = math.ceil(value / 12)
	local v8 = math.ceil(v6 / 2)
	local v9 = (v7 - 1) * 16 + 8 * (1 - v6 % 2)

	local keyboard = workspace:FindFirstChild("Keyboard")

	if not keyboard then
		warn("No Keyboard model found in Workspace!")
		return
	end

	local boundingBox = keyboard:FindFirstChild("BoundingBox") or keyboard:FindFirstChildWhichIsA("BasePart")

	local sound = Instance.new("Sound")
	sound.SoundGroup = PlayerPreferences.SoundGroup("Instruments")
	sound.SoundId = "rbxassetid://" .. v5[v8]
	sound.TimePosition = v9 + (v7 - 0.9) / 15
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 10
	sound.RollOffMaxDistance = 120
	sound.Volume = 0.5
	sound.Parent = boundingBox or workspace

	sound:Play()

	task.delay(4, function()
		if sound and sound.Parent then
			sound:Destroy()
		end
	end)
end

Camera = game.Workspace.CurrentCamera

function Jump()
	local character = Player.Character

	local humanoid = character and character:FindFirstChild("Humanoid")

	if humanoid then
		humanoid.Jump = true
	end
end
function HumanoidChanged(p, p2)
	if p2 == "Jump" then
		p.Jump = false
	elseif p2 == "Sit" then
		p.Sit = true
	elseif p2 == "Parent" then
		Deactivate()
		Abort()
	end
end
function HumanoidDied()
	Deactivate()
end
function SetCamera(p)
	Camera.CameraType = Enum.CameraType.Scriptable
	Camera:Interpolate(p, p + p.lookVector, 0.5)
end
function ReturnCamera()
	Camera.CameraType = Enum.CameraType.Custom
end

HumanoidChangedConnection = nil
HumanoidDiedConnection = nil

function MakeHumanoidConnections()
	local character = Player.Character

	local humanoid = character and character:FindFirstChild("Humanoid")

	if humanoid then
		HumanoidChangedConnection = humanoid.Changed:connect(function(p)
			HumanoidChanged(humanoid, p)
		end)
		HumanoidDiedConnection = humanoid.Died:connect(HumanoidDied)
	end
end
function BreakHumanoidConnections()
	HumanoidChangedConnection:disconnect()
	HumanoidDiedConnection:disconnect()
end

ScriptReady = true