local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local tweenInfo = TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

local flag = false
local function zoomInto(part)
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return
	end

	if flag then
		flag = false
		currentCamera.CameraType = Enum.CameraType.Custom
		currentCamera.FieldOfView = LocalPlayer:GetAttribute("LocalFieldOfView") or 70
	else
		flag = true
		currentCamera.CameraType = Enum.CameraType.Scriptable

		TweenService:Create(currentCamera, tweenInfo, {
			FieldOfView = part.Size.X * 10 / 2,
			CFrame = part.CFrame * CFrame.new(0, 0, -10) * CFrame.Angles(0, 3.141592653589793, 0)
		}):Play()
	end
end

local function init()
	for _, part in CollectionService:GetTagged("Monitor") do
		if not part:IsA("BasePart") or part:FindFirstChild("ZoomClickDetector") then
			continue
		end

		local zoomClickDetector = Instance.new("ClickDetector")
		zoomClickDetector.Parent = part
		zoomClickDetector.Name = "ZoomClickDetector"
		zoomClickDetector.MaxActivationDistance = 20

		zoomClickDetector.MouseClick:Connect(function()
			zoomInto(part)
		end)
	end
end

CollectionService:GetInstanceAddedSignal("Monitor"):Connect(init)
init()