local parent = script.Parent
local Players = game:GetService("Players")
local edit = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Info"):WaitForChild("Edit")
edit.Visible = false

parent.Activated:Connect(function()
	parent.Visible = false
	edit.Visible = true
end)