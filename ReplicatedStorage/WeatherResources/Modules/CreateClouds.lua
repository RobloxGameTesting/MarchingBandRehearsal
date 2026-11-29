function CreateClouds()
	local smallClouds = Instance.new("Model")
	smallClouds.Name = "SmallClouds"
	smallClouds.Parent = game.Workspace
	local cloud = Instance.new("Part")
	cloud.Name = "Cloud"
	cloud.Size = Vector3.new(0.1, 0.1, 0.1)
	cloud.Position = Vector3.new(0, -100, 0)
	cloud.Anchored = true
	cloud.Parent = smallClouds
end

return CreateClouds