tool = script.Parent

while not tool:FindFirstChild("WeldProfile") do
	wait()
end

profile = tool.WeldProfile
function reweld()
	for _, child in pairs(profile:GetChildren()) do
		local part = child.Value
		part:BreakJoints()
		local handleWeld = Instance.new("ManualWeld")
		handleWeld.Name = "HandleWeld"
		handleWeld.Part0 = part
		handleWeld.Part1 = profile.Value
		handleWeld.C0 = child.C0.Value
		handleWeld.C1 = child.C1.Value
		handleWeld.Parent = game.JointsService
	end
end
tool.AncestryChanged:connect(reweld)
reweld()