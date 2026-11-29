local parent = script.Parent
local SnareGui = script:WaitForChild("SnareGui")
local playDrumSound = parent:WaitForChild("PlayDrumSound")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = game.Players.LocalPlayer

local v = false

parent.Equipped:Connect(function()
	SnareGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	v = true
end)

parent.Unequipped:Connect(function()
	SnareGui.Parent = script
	v = false
end)

local function flashButtonEffect(childName)
	local button = SnareGui:FindFirstChild(childName, true)

	if button and button:IsA("TextButton") and button.Parent:FindFirstChild("UIStroke") then
		task.spawn(function()
			button.Parent.UIStroke.Color = Color3.new(1, 1, 1)
			wait(0.1)
			button.Parent.UIStroke.Color = Color3.fromRGB(57, 57, 57)
		end)
	end
end

for _, button in SnareGui:GetDescendants() do
	if button:IsA("TextButton") then
		button.MouseButton1Click:Connect(function()
			playDrumSound:FireServer(button.Name)
			flashButtonEffect(button.Name)
		end)
	end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not v or gameProcessed then
		return
	end

	local v2 = ({
		[Enum.KeyCode.J] = "buzz",
		[Enum.KeyCode.K] = "rimshot",
		[Enum.KeyCode.H] = "snarehit",
		[Enum.KeyCode.L] = "stickshot"
	})[input.KeyCode]

	if v2 then
		playDrumSound:FireServer(v2)
		flashButtonEffect(v2)
	end
end)