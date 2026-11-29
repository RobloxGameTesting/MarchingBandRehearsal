local SmoothShiftLock = {}
SmoothShiftLock.__index = SmoothShiftLock

local value = Enum.ContextActionPriority.Medium.Value

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local gameSettings = UserSettings().GameSettings

local CameraUtils = require(script.Parent:WaitForChild("CameraUtils"))
local Maid = require(script.Parent:WaitForChild("Maid"))

local LocalPlayer = Players.LocalPlayer
local CurrentCamera = Workspace.CurrentCamera

local Settings = require(script:WaitForChild("Settings"))

function SmoothShiftLock.new()
	local object = setmetatable({}, SmoothShiftLock)
	object._runtimeMaid = Maid.new()

	object.isEnabled = false
	object.isMouseLocked = false
	LocalPlayer:SetAttribute("DesktopShiftLockEnabled", false)
	object.mouseLockToggledEvent = Instance.new("BindableEvent")

	gameSettings.Changed:Connect(function(p)
		if p == "ControlMode" or p == "ComputerMovementMode" then
			object:UpdateMouseLockAvailability()
		end
	end)

	LocalPlayer:GetPropertyChangedSignal("DevEnableMouseLock"):Connect(function()
		object:UpdateMouseLockAvailability()
	end)

	LocalPlayer:GetPropertyChangedSignal("DevComputerMovementMode"):Connect(function()
		object:UpdateMouseLockAvailability()
	end)

	if LocalPlayer.Character then
		object.Character = LocalPlayer.Character
		object.Humanoid = object.Character:WaitForChild("Humanoid")
		object.HumanoidRootPart = object.Character:WaitForChild("HumanoidRootPart")
	end

	LocalPlayer.CharacterAdded:Connect(function(character)
		object.Character = character
		object.Humanoid = object.Character:WaitForChild("Humanoid")
		object.HumanoidRootPart = object.Character:WaitForChild("HumanoidRootPart")
	end)

	object:UpdateMouseLockAvailability()

	return object
end

function SmoothShiftLock:UpdateMouseLockAvailability()
	local devEnableMouseLock = LocalPlayer.DevEnableMouseLock
	local v = LocalPlayer.DevComputerMovementMode == Enum.DevComputerMovementMode.Scriptable
	local v2 = gameSettings.ControlMode == Enum.ControlMode.MouseLockSwitch
	local v3 = gameSettings.ComputerMovementMode == Enum.ComputerMovementMode.ClickToMove
	local v4 = devEnableMouseLock and v2 and not v3 and not v

	if v4 ~= self.isEnabled then
		self:EnableMouseLock(v4)
	end
end

function SmoothShiftLock.GetBindableToggleEvent(p)
	return p.mouseLockToggledEvent.Event
end

function SmoothShiftLock:EnableMouseLock(isEnabled: boolean)
	if isEnabled ~= self.isEnabled then
		self.isEnabled = isEnabled

		if self.isEnabled then
			self:BindContextActions()
		else
			self:UnbindContextActions()
			self:ToggleShiftLock(false)
		end
	end
end

function SmoothShiftLock:DoMouseLockSwitch(_, p, _)
	if p ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end

	self:ToggleShiftLock(not self.isMouseLocked)
	return Enum.ContextActionResult.Sink
end

function SmoothShiftLock:BindContextActions()
	ContextActionService:BindActionAtPriority("MouseLockSwitchAction", function(p, p2, p3)
		return self:DoMouseLockSwitch(p, p2, p3)
	end, false, value, unpack(Settings.SHIFT_LOCK_KEYBINDS))
end

function SmoothShiftLock:UnbindContextActions()
	ContextActionService:UnbindAction("MouseLockSwitchAction")
end

function SmoothShiftLock:ToggleShiftLock(isMouseLocked: boolean)
	self.isMouseLocked = isMouseLocked
	LocalPlayer:SetAttribute("DesktopShiftLockEnabled", isMouseLocked == true)

	if self.isMouseLocked then
		CameraUtils.setMouseIconOverride(Settings.LOCKED_MOUSE_ICON)

		if self.isMouseLocked and self.Character then
			self._runtimeMaid:GiveTask(RunService.RenderStepped:Connect(function(dt: number)
				if not (self.Humanoid and self.HumanoidRootPart) then
					return
				end

				self.Humanoid.AutoRotate = not self.isMouseLocked

				if self.Humanoid.Sit then
					return
				end

				if Settings.CHARACTER_SMOOTH_ROTATION then
					local _, v, _ = CurrentCamera.CFrame:ToOrientation()
					self.HumanoidRootPart.CFrame = self.HumanoidRootPart.CFrame:Lerp(
						CFrame.new(self.HumanoidRootPart.Position) * CFrame.Angles(0, v, 0),
						dt * 5 * Settings.CHARACTER_ROTATION_SPEED
					)
				else
					local _, v, _ = CurrentCamera.CFrame:ToOrientation()
					self.HumanoidRootPart.CFrame = CFrame.new(self.HumanoidRootPart.Position) * CFrame.Angles(0, v, 0)
				end
			end))
		end
	else
		self._runtimeMaid:Destroy()

		if self.Humanoid then
			self.Humanoid.AutoRotate = not self.isMouseLocked
		end

		CameraUtils.restoreMouseIcon()
	end

	self.mouseLockToggledEvent:Fire()
end

function SmoothShiftLock.GetIsMouseLocked(p)
	return p.isMouseLocked
end

return SmoothShiftLock