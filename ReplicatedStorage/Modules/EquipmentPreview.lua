local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InstrumentColors = require(ReplicatedStorage:WaitForChild("InstrumentSystem"):WaitForChild("InstrumentColors"))

local v = {
	BassClarinet = true,
	Bassoon = true,
	Clarinet = true,
	Flute = true,
	Oboe = true,
	PiccoloFlute = true,
	SopranoSaxophone = true
}

local function viewRotation(p, name)
	local v2 = Vector3.new(1, 0.32, -0.42)
	local v3 = 0

	if p == "Pit" then
		v2 = Vector3.new(0.25, 0.82, -1)
	elseif p == "Battery" then
		if name == "TenorDrums" or name == "SnareDrum" then
			v2 = Vector3.new(0.24, 0.96, 1)
		else
			v2 = Vector3.new(1, 0.4, -0.62)
		end
	elseif name == "Keytar" then
		v2 = Vector3.new(0.14, 0.08, 1)
		v3 = 65
	elseif name == "Trumpet" then
		v2 = Vector3.new(-0.1, -0.25, 1)
		v3 = 82
	elseif p == "Color Guard" or v[name] then
		v2 = Vector3.new(0.14, 0.08, -1)
		v3 = if name == "flag" then 40 else 65
	elseif p == "Woodwind" then
		v3 = 30
	elseif name == "FrenchHorn" or name == "ConcertEuphonium" or name == "Sousaphone" then
		v2 = Vector3.new(0.3, 0.18, -1)
	end

	return CFrame.lookAt(Vector3.new(0, 0, 0), -v2) * CFrame.Angles(0, 0, (math.rad(v3)))
end

local function isVisible(part): boolean
	if part.Transparency < 1 then
		return true
	end

	for _, decal in part:GetChildren() do
		if decal:IsA("Decal") and decal.Transparency < 1 then
			return true
		end
	end

	return false
end

local function geometry(instance)
	local clone = instance:Clone()
	local definition = InstrumentColors.GetDefinition(instance.Name)

	if definition and definition.HasMetalPresets then
		InstrumentColors.Apply(clone, instance.Name, "Default")
	end

	local geometry2 = Instance.new("Model")
	geometry2.Name = "Geometry"

	for _, part in clone:GetDescendants() do
		if not (part:IsA("BasePart") and part.Name ~= "Handle" and isVisible(part)) then
			continue
		end

		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false

		if part.Material == Enum.Material.Metal then
			part.Material = Enum.Material.SmoothPlastic
			part.Reflectance = 0
		end

		if instance.Name == "Keytar" and part.Name == "white key" then
			part.Color = Color3.fromRGB(221, 217, 205)
		end

		part.Parent = geometry2
	end

	clone:Destroy()

	for _, child in geometry2:GetChildren() do
		for _, tag in child:GetTags() do
			child:RemoveTag(tag)
		end

		for _, child2 in child:GetChildren() do
			if child2:IsA("DataModelMesh") or child2:IsA("Decal") or child2:IsA("SurfaceAppearance") then
				for _, tag in child2:GetTags() do
					child2:RemoveTag(tag)
				end
			else
				child2:Destroy()
			end
		end
	end

	return geometry2
end

local function setupCamera(instrumentPreview, instance, cframe, name)
	local v2 = Vector3.new(1, 1, 1) * 1e999
	local v3 = -v2

	for _, child in instance:GetChildren() do
		local objectSpace = cframe:ToObjectSpace(child.CFrame)
		local v4 = child.Size * 0.5

		if name == "Trumpet" and child:FindFirstChildOfClass("CylinderMesh") then
			local v5 = math.min(v4.X, v4.Z)
			v4 = Vector3.new(v5, v4.Y, v5)
		end

		local v5 = objectSpace.RightVector:Abs() * v4.X + objectSpace.UpVector:Abs() * v4.Y + objectSpace.LookVector:Abs() * v4.Z
		v2 = v2:Min(objectSpace.Position - v5)
		v3 = v3:Max(objectSpace.Position + v5)
	end

	local v4 = cframe * ((v2 + v3) * 0.5)
	local v5 = (v3 - v2) * 0.5
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	camera.Parent = instrumentPreview
	instrumentPreview.CurrentCamera = camera
	local v6 = math.tan((math.rad(camera.FieldOfView * 0.5)))
	local function fit()
		local absoluteSize = instrumentPreview.AbsoluteSize
		local v7 = not (absoluteSize.X > 0 and absoluteSize.Y > 0) and 1.75 or absoluteSize.X / absoluteSize.Y
		local v8 = v5.Z + math.max(v5.Y, v5.X / v7) * 1.07 / v6
		camera.CFrame = CFrame.new(v4) * cframe * CFrame.new(0, 0, v8 + 0.05)
	end
	fit()
	instrumentPreview:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
end

return {
	mount = function(parent, p, p2)
		if p2.Name == "Hands" then
			local conductingHands = Instance.new("ImageLabel")
			conductingHands.Name = "ConductingHands"
			conductingHands.Image = "rbxassetid://9759886280"
			conductingHands.ScaleType = Enum.ScaleType.Fit
			conductingHands.BackgroundTransparency = 1
			conductingHands.AnchorPoint = Vector2.new(0.5, 0.5)
			conductingHands.Position = UDim2.fromScale(0.5, 0.5)
			conductingHands.Size = UDim2.fromScale(0.84, 0.84)
			conductingHands.ZIndex = parent.ZIndex
			conductingHands.Parent = parent
			return conductingHands
		else
			local instrumentPreview = Instance.new("ViewportFrame")
			instrumentPreview.Name = "InstrumentPreview"
			instrumentPreview.BackgroundTransparency = 1
			instrumentPreview.Ambient = Color3.fromRGB(205, 205, 205)
			instrumentPreview.LightColor = Color3.fromRGB(255, 247, 236)
			local cframe = viewRotation(p, p2.Name)
			instrumentPreview.LightDirection = cframe:VectorToWorldSpace((Vector3.new(-0.4, -0.75, -1)).Unit)
			instrumentPreview.Size = UDim2.fromScale(1, 1)
			instrumentPreview.ZIndex = parent.ZIndex
			local v2 = geometry(p2)
			v2.Parent = instrumentPreview
			instrumentPreview.Parent = parent

			if v2:FindFirstChildWhichIsA("BasePart") then
				setupCamera(instrumentPreview, v2, cframe, p2.Name)
			end

			return instrumentPreview
		end
	end
}