local settings = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Settings")
local parent = script.Parent
local frame = settings:WaitForChild("Frame")

frame.Visible = false

parent.Activated:Connect(function()
	frame.Visible = not frame.Visible
end)