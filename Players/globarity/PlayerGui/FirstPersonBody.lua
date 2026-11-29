local RunService = game:GetService("RunService")

local LocalPlayer = game.Players.LocalPlayer
local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local head = character:WaitForChild("Head")
local humanoid = character:WaitForChild("Humanoid")
local CurrentCamera = workspace.CurrentCamera

RunService.RenderStepped:Connect(function()
	if (CurrentCamera.CFrame.Position - head.Position).Magnitude < 1.6 then
		humanoid.CameraOffset = Vector3.new(0, 0, -1)
	else
		humanoid.CameraOffset = Vector3.new(0, 0, 0)
	end

	for _, part in character:GetChildren() do
		if part:IsA("BasePart") and part ~= head then
			part.LocalTransparencyModifier = 0
		end
	end
end)