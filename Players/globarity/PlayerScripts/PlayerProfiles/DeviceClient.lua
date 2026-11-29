local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local VRService = game:GetService("VRService")
local LocalPlayer = Players.LocalPlayer
local ReportPlayerDevice = ReplicatedStorage:WaitForChild("ReportPlayerDevice")
local v = nil
local lastTime = -1e999
local flag = false

local function getDevice(): string
	if VRService.VREnabled then
		return "VR"
	end

	if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
		return "Touch"
	end

	if
		UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
		or UserInputService.PreferredInput == Enum.PreferredInput.MicroGamepad
	then
		return "Gamepad"
	end

	return "Desktop"
end

local function scheduleReport()
	if flag then
		return
	end

	flag = true
	task.delay(math.max(0, 1.25 - (os.clock() - lastTime)), function()
		flag = false

		if LocalPlayer.Parent ~= Players then
			return
		end

		local v2

		if VRService.VREnabled then
			v2 = "VR"
		elseif UserInputService.PreferredInput == Enum.PreferredInput.Touch then
			v2 = "Touch"
		elseif
			UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
			or UserInputService.PreferredInput == Enum.PreferredInput.MicroGamepad
		then
			v2 = "Gamepad"
		else
			v2 = "Desktop"
		end

		if v2 == v then
			return
		end

		v = v2
		lastTime = os.clock()
		ReportPlayerDevice:FireServer(v2)
	end)
end

UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(scheduleReport)
VRService:GetPropertyChangedSignal("VREnabled"):Connect(scheduleReport)

if not flag then
	flag = true
	task.delay(math.max(0, 1.25 - (os.clock() - lastTime)), function()
		flag = false

		if LocalPlayer.Parent ~= Players then
			return
		end

		local v2

		if VRService.VREnabled then
			v2 = "VR"
		elseif UserInputService.PreferredInput == Enum.PreferredInput.Touch then
			v2 = "Touch"
		elseif
			UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
			or UserInputService.PreferredInput == Enum.PreferredInput.MicroGamepad
		then
			v2 = "Gamepad"
		else
			v2 = "Desktop"
		end

		if v2 == v then
			return
		end

		v = v2
		lastTime = os.clock()
		ReportPlayerDevice:FireServer(v2)
	end)
end