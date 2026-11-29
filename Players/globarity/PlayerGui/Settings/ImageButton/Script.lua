local parent = script.Parent
local Frame = script.Parent.Parent:WaitForChild("Frame")

Frame.Visible = false

parent.Activated:Connect(function()
	Frame.Visible = not Frame.Visible
end)