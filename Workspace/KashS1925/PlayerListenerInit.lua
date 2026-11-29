local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function setupAudio()
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return
	end

	local audioListener = currentCamera:FindFirstChildWhichIsA("AudioListener")
		or currentCamera:WaitForChild("AudioListener", 0.7)

	if currentCamera ~= workspace.CurrentCamera or not script.Parent then
		return
	end

	if not audioListener then
		local audioListener2 = Instance.new("AudioListener")
		audioListener2.AudioInteractionGroup = ""
		audioListener2.Parent = currentCamera

		local wire = Instance.new("Wire")
		wire.SourceInstance = audioListener2
		wire.Parent = audioListener2

		local audioDeviceOutput = Instance.new("AudioDeviceOutput")
		audioDeviceOutput.Player = LocalPlayer
		audioDeviceOutput.Parent = wire
		wire.TargetInstance = audioDeviceOutput
	end
end

local currentCameraChangedConnection = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	task.defer(setupAudio)
end)
script.Destroying:Connect(function()
	currentCameraChangedConnection:Disconnect()
end)
setupAudio()