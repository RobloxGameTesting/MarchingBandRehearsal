local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")

local LocalPlayer = Players.LocalPlayer

local v = false
local flag = false
local v2 = false
LocalPlayer:SetAttribute("GamepadShiftLockEnabled", false)
local gameSettings = UserSettings().GameSettings
gameSettings:GetPropertyChangedSignal("RotationType"):Connect(function()
	if gameSettings.RotationType ~= Enum.RotationType.CameraRelative then
		LocalPlayer:SetAttribute("GamepadShiftLockEnabled", false)
	end
end)

local v3 = 0

local v4 = 0

local function getHumanoid() -- 2 equivalent calls inferred from this helper
	local character = LocalPlayer.Character

	if character then
		return character:FindFirstChildOfClass("Humanoid")
	end

	return nil
end

local function computeTargetSpeed(): number
	if flag then
		return 8
	end

	if v or v2 or LocalPlayer:GetAttribute("MobileSprintToggled") == true then
		return 22
	end

	return 16
end

local function applySpeed()
	local humanoid = getHumanoid() -- inferred equivalent call

	if not humanoid then
		return
	end

	local walkSpeed = flag and 8 or (v or v2 or LocalPlayer:GetAttribute("MobileSprintToggled") == true) and 22 or 16

	LocalPlayer:SetAttribute("DesiredWalkSpeed", walkSpeed)

	if LocalPlayer:GetAttribute("InstrumentMovementLocked") == true then
		return
	end

	humanoid.WalkSpeed = walkSpeed

	task.defer(function()
		local humanoid2 = getHumanoid() -- inferred equivalent call

		if not humanoid2 then
			return
		end

		if math.abs(humanoid2.WalkSpeed - walkSpeed) > 0.01 then
			warn("[MovementController] WalkSpeed overwritten!", "wanted", walkSpeed, "got", humanoid2.WalkSpeed)
		else
			print("[MovementController] WalkSpeed set OK:", walkSpeed)
		end
	end)
end

LocalPlayer.CharacterAdded:Connect(function()
	task.wait(0.1)
	applySpeed()
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end

	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		v = true
		applySpeed()
	elseif input.KeyCode == Enum.KeyCode.LeftAlt then
		flag = true
		applySpeed()
	end
end)

UserInputService.InputEnded:Connect(function(input, _)
	if input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end

	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		v = false
		applySpeed()
	elseif input.KeyCode == Enum.KeyCode.LeftAlt then
		flag = false
		applySpeed()
	end
end)

UserInputService.WindowFocusReleased:Connect(function()
	v = false
	flag = false
	applySpeed()
end)
LocalPlayer:GetAttributeChangedSignal("MobileSprintToggled"):Connect(applySpeed)
LocalPlayer:GetAttributeChangedSignal("InstrumentMovementLocked"):Connect(applySpeed)

local function onToggleRun(_, p, _)
	if p ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end

	local now = os.clock()

	if now - v4 < 0.25 then
		return Enum.ContextActionResult.Sink
	end

	v4 = now

	print("[MovementController] L3 pressed")

	v2 = not v2
	applySpeed()
	return Enum.ContextActionResult.Sink
end

ContextActionService:BindActionAtPriority("ToggleRun_Controller", onToggleRun, false, 2000, Enum.KeyCode.ButtonL3)

local function toggleControllerShiftLock()
	local now = os.clock()

	if now - v3 < 0.25 then
		return
	end

	v3 = now

	local gameSettings2 = UserSettings().GameSettings

	if gameSettings2.RotationType == Enum.RotationType.CameraRelative then
		gameSettings2.RotationType = Enum.RotationType.MovementRelative
		LocalPlayer:SetAttribute("GamepadShiftLockEnabled", false)
	else
		gameSettings2.RotationType = Enum.RotationType.CameraRelative
		LocalPlayer:SetAttribute("GamepadShiftLockEnabled", true)
	end

	print("[MovementController] ShiftLock toggled; RotationType =", gameSettings2.RotationType.Name)
end

local function onToggleShiftLock(_, p, _)
	if p ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end

	print("[MovementController] X pressed (CAS)")
	toggleControllerShiftLock()
	return Enum.ContextActionResult.Sink
end

ContextActionService:BindActionAtPriority(
	"ToggleShiftLock_Controller",
	onToggleShiftLock,
	false,
	2000,
	Enum.KeyCode.ButtonX
)

UserInputService.InputBegan:Connect(function(input, _)
	if input.UserInputType ~= Enum.UserInputType.Gamepad1 then
		return
	end

	if input.KeyCode == Enum.KeyCode.ButtonX then
		print("[MovementController] X pressed (UIS fallback)")
		toggleControllerShiftLock()
	end
end)

print("[MovementController] Loaded; GamepadEnabled =", UserInputService.GamepadEnabled)

task.defer(applySpeed)