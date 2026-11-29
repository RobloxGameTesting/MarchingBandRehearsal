local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local value = Enum.RenderPriority.Camera.Value

LocalPlayer.CameraMaxZoomDistance = 100
LocalPlayer.CameraMinZoomDistance = 0.5
UserInputService.MouseIconEnabled = true

local humanoid = nil
local v = nil
local cframe3 = nil
local cframe = nil
local v2 = 0
local v3 = 0
local total = 0
local total2 = 0
local total3 = 0

local function restoreView() -- 1 equivalent call inferred from this helper
	if v and v.CFrame == cframe then
		v.CFrame = cframe3
	end

	v = nil
end

local function updateBob(p)
	local currentCamera = workspace.CurrentCamera
	local character = LocalPlayer.Character

	if character and (not humanoid or humanoid.Parent ~= character) then
		humanoid = character:FindFirstChildOfClass("Humanoid")
		total = 0
		total2 = 0
		total3 = 0
	end

	local rootPart = humanoid and humanoid.RootPart

	if
		character
		and rootPart
		and not (humanoid.Health <= 0)
		and currentCamera
		and currentCamera.CameraType ~= Enum.CameraType.Scriptable
	then
		local v4 = math.min(p, 1 / 15)
		local v5 = 1 - math.exp(v4 * -8)
		local cframe2 = currentCamera.CFrame
		local assemblyLinearVelocity = rootPart.AssemblyLinearVelocity
		local v6 = math.sqrt(assemblyLinearVelocity.X * assemblyLinearVelocity.X + assemblyLinearVelocity.Z * assemblyLinearVelocity.Z)
		local v7 = v6 > 0.1
		local v8 = v6 > 6
		v2 = (v2 + v4 * 1.4) % 6.283185307179586
		v3 = (v3 + (v8 and 10 or 6) * v4) % 12.566370614359172

		local v9 = not v7 and 0 or math.sin(v3) * (v8 and 0.09 or 0.07)
		local v10 = v9 + math.sin(v2) * 0.012
		local v11 = math.cos(v2) * 0.008

		if v6 > 1 then
			v11 += math.cos(v3 * 0.5) * (v8 and 0.025 or 0.015)
		end

		local v12 = UserInputService:GetLastInputType() == Enum.UserInputType.Touch
		local dot = assemblyLinearVelocity:Dot(cframe2.RightVector)
		local v13 = v12 and 1.25 or 3
		local v14 = math.clamp(-2.3 * dot / math.max(humanoid.WalkSpeed, 1), -v13, v13) + ((not UserInputService.MouseEnabled or v12 or not (p > 0)) and 0 or math.clamp(
			UserInputService:GetMouseDelta().X / (60 * p),
			-2.5,
			2.5
		)) + v9 * (math.min(v6, 25) / 5) + math.sin(v2) * 0.04

		total += (v10 - total) * v5
		total2 += (v11 - total2) * v5
		total3 += (v14 - total3) * v5
		cframe3 = cframe2
		currentCamera.CFrame = cframe2 * CFrame.Angles(math.rad(total), math.rad(total2), (math.rad(total3)))
		cframe = currentCamera.CFrame
		v = currentCamera
	else
		total = 0
		total2 = 0
		total3 = 0
	end
end

RunService:BindToRenderStep("RehearsalCameraBobRestore", value - 3, restoreView)
RunService:BindToRenderStep("RehearsalCameraBobApply", value + 2, updateBob)

script.Destroying:Connect(function()
	RunService:UnbindFromRenderStep("RehearsalCameraBobRestore")
	RunService:UnbindFromRenderStep("RehearsalCameraBobApply")
	restoreView() -- inferred equivalent call
end)