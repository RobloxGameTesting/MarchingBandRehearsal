local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local gameSettings = UserSettings().GameSettings
local v = {}

while not Players.LocalPlayer do
	wait()
end

local LocalPlayer = Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()
LocalPlayer:WaitForChild("PlayerGui")
local inputBeganConnection = nil

local v2 = true
local v3 = false
local v4 = false
v.OnShiftLockToggled = Instance.new("BindableEvent")
local function isShiftLockMode() -- 2 equivalent calls inferred from this helper
	local devEnableMouseLock = LocalPlayer.DevEnableMouseLock

	if devEnableMouseLock then
		if
			gameSettings.ControlMode == Enum.ControlMode.MouseLockSwitch
			and LocalPlayer.DevComputerMovementMode ~= Enum.DevComputerMovementMode.ClickToMove
			and gameSettings.ComputerMovementMode ~= Enum.ComputerMovementMode.ClickToMove
		then
			return LocalPlayer.DevComputerMovementMode ~= Enum.DevComputerMovementMode.Scriptable
		end

		return false
	end

	return devEnableMouseLock
end

local v5

if UserInputService.TouchEnabled then
	v5 = true
else
	v5 = LocalPlayer.DevEnableMouseLock

	if v5 then
		if
			gameSettings.ControlMode == Enum.ControlMode.MouseLockSwitch
			and LocalPlayer.DevComputerMovementMode ~= Enum.DevComputerMovementMode.ClickToMove
			and gameSettings.ComputerMovementMode ~= Enum.ComputerMovementMode.ClickToMove
		then
			v5 = LocalPlayer.DevComputerMovementMode ~= Enum.DevComputerMovementMode.Scriptable
		else
			v5 = false
		end
	end
end

local function onShiftLockToggled() -- 1 equivalent call inferred from this helper
	v2 = not v2
	v.OnShiftLockToggled:Fire()
end

function v.IsShiftLocked(_)
	return v5 and v2
end

function v.SetIsInFirstPerson(_, p)
	v4 = p
end
local function mouseLockSwitchFunc(_, _, _)
	if v5 then
		onShiftLockToggled() -- inferred equivalent call
	end
end
local function disableShiftLock() -- 4 equivalent calls inferred from this helper
	v5 = false
	mouse.Icon = ""

	if inputBeganConnection then
		inputBeganConnection:disconnect()
		inputBeganConnection = nil
	end

	v3 = false
	v.OnShiftLockToggled:Fire()
end
local function fn(p, p2)
	if p2 then
		return
	end

	if p.UserInputType == Enum.UserInputType.Keyboard and p.KeyCode ~= Enum.KeyCode.LeftShift then
		local _ = p.KeyCode == Enum.KeyCode.RightShift
	end
end
local function enableShiftLock() -- 5 equivalent calls inferred from this helper
	v5 = isShiftLockMode() -- inferred equivalent call

	if v5 then
		if v2 then
			v.OnShiftLockToggled:Fire()
		end

		if not v3 then
			inputBeganConnection = UserInputService.InputBegan:connect(fn)
			v3 = true
		end
	end
end
gameSettings.Changed:connect(function(p)
	if p == "ControlMode" then
		if gameSettings.ControlMode == Enum.ControlMode.MouseLockSwitch then
			enableShiftLock() -- inferred equivalent call
		else
			disableShiftLock() -- inferred equivalent call
		end
	elseif p == "ComputerMovementMode" then
		if gameSettings.ComputerMovementMode == Enum.ComputerMovementMode.ClickToMove then
			disableShiftLock() -- inferred equivalent call
		else
			enableShiftLock() -- inferred equivalent call
		end
	end
end)
LocalPlayer.Changed:connect(function(p)
	if p == "DevEnableMouseLock" then
		if LocalPlayer.DevEnableMouseLock then
			enableShiftLock() -- inferred equivalent call
		else
			disableShiftLock() -- inferred equivalent call
		end
	elseif p == "DevComputerMovementMode" then
		if
			LocalPlayer.DevComputerMovementMode == Enum.DevComputerMovementMode.ClickToMove
			or LocalPlayer.DevComputerMovementMode == Enum.DevComputerMovementMode.Scriptable
		then
			disableShiftLock() -- inferred equivalent call
		else
			enableShiftLock() -- inferred equivalent call
		end
	end
end)

local function fn2() -- 2 equivalent calls inferred from this helper
	print("enabled")
end

LocalPlayer.CharacterAdded:connect(function(_)
	if not UserInputService.TouchEnabled then
		fn2() -- inferred equivalent call
	end
end)

if not UserInputService.TouchEnabled then
	fn2() -- inferred equivalent call

	if isShiftLockMode() then -- inferred equivalent call
		inputBeganConnection = UserInputService.InputBegan:connect(fn)
		v3 = true
	end
end

enableShiftLock() -- inferred equivalent call
return v