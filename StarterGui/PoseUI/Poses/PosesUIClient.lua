local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local LocalPlayer = Players.LocalPlayer
local RehearsalUI = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RehearsalUI"))
local InstrumentSystem = ReplicatedStorage:WaitForChild("InstrumentSystem")
local Configs = InstrumentSystem:WaitForChild("Configs")
local PoseSelect = InstrumentSystem:WaitForChild("PoseSelect")
local parent = script.Parent
local parent2 = parent.Parent

local pose = parent:WaitForChild("Pose")
pose.Visible = false
local uiListLayout = parent:WaitForChild("UIListLayout")
local uiPadding = parent:WaitForChild("UIPadding")
local position = parent.Position
local size = parent.Size
local padding = uiListLayout.Padding
local scale = uiPadding.PaddingTop.Scale
local TweenService = game:GetService("TweenService")
local tweenInfo = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local v = {
	Enum.KeyCode.X,
	Enum.KeyCode.C,
	Enum.KeyCode.V,
	Enum.KeyCode.B,
	Enum.KeyCode.G,
	Enum.KeyCode.N,
	Enum.KeyCode.M
}
local clones = {}
local v2 = {}
local v3 = nil
local count = 0
local v4 = false
local poseToggle = parent2:WaitForChild("PoseToggle")

local function fitCamera(data)
	local viewport = data.viewport
	local rig = data.rig
	local camera = data.camera

	if not rig.Parent or not viewport.Parent or viewport.AbsoluteSize.X <= 0 or viewport.AbsoluteSize.Y <= 0 then
		return
	end

	local boundingBox, v5 = rig:GetBoundingBox()
	local position2 = boundingBox.Position
	local unit = (Vector3.new(0.8, 0.25, -1)).Unit
	local rotation = CFrame.lookAt(position2 + unit, position2).Rotation
	local v6 = math.tan((math.rad(camera.FieldOfView / 2)))
	local v7 = v6 * viewport.AbsoluteSize.X / viewport.AbsoluteSize.Y
	local v8 = 1

	for i = -1, 1, 2 do
		for j = -1, 1, 2 do
			for k = -1, 1, 2 do
				local vectorToObjectSpace = rotation:VectorToObjectSpace(boundingBox:PointToWorldSpace(v5 * Vector3.new(i, j, k) / 2) - position2)
				v8 = math.max(
					v8,
					vectorToObjectSpace.Z + math.abs(vectorToObjectSpace.X) / v7,
					vectorToObjectSpace.Z + math.abs(vectorToObjectSpace.Y) / v6
				)
			end
		end
	end

	local v9 = math.max(1, viewport.Size.X.Scale * 0.7)
	camera.CFrame = CFrame.lookAt(position2 + unit * (v8 * 1.08 * v9 + 0.2), position2)
	return true
end

local function resize()
	local absoluteSize = parent2.AbsoluteSize
	local wraps = absoluteSize.X < 600 or absoluteSize.Y < 500
	local v5 = math.max(1, #clones)
	poseToggle.Visible = wraps and #clones > 0
	poseToggle.Text = v4 and "Close" or "Poses"
	parent.Visible = #clones > 0 and (not wraps or v4)
	local v6, v7

	if wraps then
		parent.Position = UDim2.fromOffset(8, 100)
		parent.Size = UDim2.new(1, -16, 1, -108)
		v6 = 6
		v7 = 56
	else
		parent.Position = position
		parent.Size = size
		local v8 = 1 - scale * 2
		local v9 = (absoluteSize.X * size.X.Scale + size.X.Offset) * v8
		local v10 = (absoluteSize.Y * size.Y.Scale + size.Y.Offset) * v8
		v6 = absoluteSize.Y * padding.Scale + padding.Offset
		v7 = math.min(v9, (v10 - (v5 - 1) * v6) / v5)

		if v7 < v9 then
			v6 = math.max(6, absoluteSize.Y * 0.012)
			v7 = math.min(v9, (v10 - (v5 - 1) * v6) / v5)
		end
	end

	local udim = UDim.new(wraps and 0 or scale, 0)
	uiPadding.PaddingTop = udim
	uiPadding.PaddingBottom = udim
	uiPadding.PaddingLeft = udim
	uiPadding.PaddingRight = udim
	uiListLayout.Padding = UDim.new(0, v6)
	uiListLayout.Wraps = wraps
	uiListLayout.VerticalAlignment = wraps and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Center

	for _, v8 in clones do
		v8.Size = UDim2.fromOffset(v7, v7)
	end

	for _, v8 in v2 do
		task.defer(fitCamera, v8)
	end
end
parent2:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
poseToggle.Activated:Connect(function()
	v4 = not v4
	resize()
end)

local function clear()
	count += 1

	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(parent) then
		GuiService.SelectedObject = nil
	end

	for _, v5 in clones do
		v5:Destroy()
	end

	table.clear(clones)
	table.clear(v2)
	v4 = false
	resize()
end

local function cleanClone(folder, p)
	for _, descendant in folder:GetDescendants() do
		for _, tag in descendant:GetTags() do
			descendant:RemoveTag(tag)
		end

		if
			descendant:GetAttribute("SnareMotionOwned") == true
			or descendant:GetAttribute("TenorMotionOwned") == true
			or descendant:GetAttribute("BassMotionOwned") == true
			or descendant:GetAttribute("CymbalMotionOwned") == true
			or descendant:IsA("LuaSourceContainer")
			or descendant:IsA("Animator")
			or descendant:IsA("Sound")
			or descendant:IsA("ParticleEmitter")
			or descendant:IsA("Trail")
			or descendant:IsA("Beam")
			or descendant:IsA("BillboardGui")
			or descendant:IsA("SurfaceGui")
			or p and descendant:IsA("Tool")
			or descendant.Name == "RightGrip"
		then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored = descendant.Name == "HumanoidRootPart"
			descendant.CanCollide = false
			descendant.LocalTransparencyModifier = 0
		elseif descendant:IsA("Motor6D") then
			descendant.Transform = CFrame.identity
		end
	end
end

local function previewTemplate(instance)
	local instrumentId = instance:GetAttribute("InstrumentId")
	local tools = ReplicatedStorage:FindFirstChild("Tools")

	if not tools then
		return instance
	end

	for _, child in tools:GetChildren() do
		for _, tool in child:GetChildren() do
			if tool:IsA("Tool") and tool:GetAttribute("InstrumentId") == instrumentId then
				return tool
			end
		end
	end

	return instance
end

local function buildPreview(instance, object, p, p2, p3)
	if p3 ~= count or not instance.Parent then
		return
	end

	local character = LocalPlayer.Character

	if not character then
		return
	end

	local archivable = character.Archivable
	character.Archivable = true
	local rig = character:Clone()
	character.Archivable = archivable

	if not rig then
		return
	end

	cleanClone(rig, true)
	rig.Name = "Rig"
	rig:PivotTo(CFrame.identity)
	local viewport = instance.Container.Viewport
	rig.Parent = viewport.WorldModel
	local humanoid = rig:FindFirstChildOfClass("Humanoid")
	local rightHand = rig:FindFirstChild("RightHand") or rig:FindFirstChild("Right Arm")

	if not (humanoid and rightHand) then
		rig:Destroy()
		return
	end

	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local v5 = p.Procedural == "Snare" or p.Procedural == "Tenor" or p.Procedural == "Bass" or p.Procedural == "Cymbal"
	local v6 = v5 and object or previewTemplate(object)
	local archivable2 = v6.Archivable
	v6.Archivable = true
	local clone = v6:Clone()
	v6.Archivable = archivable2

	if not clone then
		rig:Destroy()
		return
	end

	local v7 = {}
	local function pairAppearance(instance2, clone2)
		local v8 = {}
		local v9 = {}

		for _, child in clone2:GetChildren() do
			local v10 = child.ClassName .. ":" .. child.Name
			v8[v10] = v8[v10] or {}
			table.insert(v8[v10], child)
		end

		for _, child in instance2:GetChildren() do
			local v10 = child.ClassName .. ":" .. child.Name
			v9[v10] = (v9[v10] or 0) + 1
			local copy = v8[v10] and v8[v10][v9[v10]]

			if not copy then
				continue
			end

			if child:IsA("BasePart") or child:IsA("Decal") then
				table.insert(v7, { source = child, copy = copy })
			end

			pairAppearance(child, copy)
		end
	end
	pairAppearance(object, clone)
	cleanClone(clone, false)
	local previewInstrument = Instance.new("Model")
	previewInstrument.Name = "PreviewInstrument"
	previewInstrument:SetAttribute("SourceGrip", object.Grip)

	for _, child in clone:GetChildren() do
		child.Parent = previewInstrument
	end

	clone:Destroy()
	previewInstrument.Parent = rig
	local function syncAppearance()
		if p3 ~= count or not instance.Parent then
			return
		end

		for _, v8 in v7 do
			local source = v8.source
			local copy = v8.copy

			if not (source.Parent and copy.Parent) then
				continue
			end

			if source:IsA("BasePart") then
				local color = source.Color
				local material = source.Material
				copy.Color = color
				copy.Material = material
				copy.Reflectance = source.Reflectance
			else
				copy.Color3 = source.Color3
			end

			copy.Transparency = source.Transparency
		end
	end
	local skinIdChangedConnection = object:GetAttributeChangedSignal("SkinId"):Connect(function()
		task.defer(syncAppearance)
		task.delay(0.15, syncAppearance)
	end)
	instance.Destroying:Once(function()
		skinIdChangedConnection:Disconnect()
	end)
	syncAppearance()
	task.delay(0.25, syncAppearance)
	local handle = previewInstrument:FindFirstChild("Handle")

	if not v5 and handle and handle:IsA("BasePart") then
		local child = character:FindFirstChild(rightHand.Name)
		local rightGrip = child and child:FindFirstChild("RightGrip")
		local rightGripAttachment = rightHand:FindFirstChild("RightGripAttachment")
		local c0 = rightGrip and rightGrip.C0
			or humanoid.RigType == Enum.HumanoidRigType.R6
			and CFrame.new(0, -1, 0) * CFrame.Angles(-1.5707963267948966, 0, 0)
			or rightGripAttachment and rightGripAttachment.CFrame
			or CFrame.identity
		local cframe = p.Grips and p.Grips[p2.grip]

		if typeof(cframe) ~= "CFrame" then
			cframe = object.Grip
		end

		for _, descendant in previewInstrument:GetDescendants() do
			if descendant:IsA("JointInstance") or descendant:IsA("WeldConstraint") then
				descendant:Destroy()
			end
		end

		previewInstrument:PivotTo(rightHand.CFrame * c0 * cframe:Inverse() * handle.CFrame:Inverse() * previewInstrument:GetPivot())

		for _, part in previewInstrument:GetDescendants() do
			if not part:IsA("BasePart") then
				continue
			end

			part.Anchored = false

			if part == handle then
				continue
			end

			local previewAssembly = Instance.new("Weld")
			previewAssembly.Name = "PreviewAssembly"
			previewAssembly.Part0 = handle
			previewAssembly.Part1 = part
			previewAssembly.C0 = handle.CFrame:ToObjectSpace(part.CFrame)
			previewAssembly.Parent = part
		end

		local previewGrip = Instance.new("Weld")
		previewGrip.Name = "PreviewGrip"
		previewGrip.Part0 = rightHand
		previewGrip.Part1 = handle
		previewGrip.C0 = c0
		previewGrip.C1 = cframe
		previewGrip.Parent = rightHand
	end

	local camera = Instance.new("Camera")
	camera.FieldOfView = 35
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	local v8 = { viewport = viewport, rig = rig, camera = camera }
	table.insert(v2, v8)
	local function refreshCamera() -- 3 equivalent calls inferred from this helper
		if p3 == count and instance.Parent and fitCamera(v8) then
			instance:SetAttribute("PreviewReady", true)
		end
	end
	local absoluteSizeChangedConnection = viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(refreshCamera)
	instance.Destroying:Once(function()
		absoluteSizeChangedConnection:Disconnect()
	end)
	refreshCamera() -- inferred equivalent call

	if v5 then
		local module = require(InstrumentSystem:WaitForChild(p.Procedural .. "Motion"))

		if p3 ~= count or not instance.Parent then
			return
		end

		local v9 = module.Create(rig, previewInstrument)

		if not v9 then
			return
		end

		instance.Destroying:Once(function()
			v9:Destroy()
		end)
		v9:SetPose(p2.grip, true)
		v9:Step(0)
		RunService.Heartbeat:Wait()
		RunService.Heartbeat:Wait()

		if p3 ~= count or not instance.Parent then
			return
		end

		fitCamera(v8)
		instance:SetAttribute("PreviewReady", true)
	else
		local animator = Instance.new("Animator", humanoid)
		local animation = Instance.new("Animation")
		animation.AnimationId = p2.anim or ""
		local track = nil
		instance.Destroying:Once(function()
			if track then
				track:Stop(0)
				track:Destroy()
			end

			animation:Destroy()
		end)
		local success, result = pcall(function()
			local v9 = false
			ContentProvider:PreloadAsync({ animation }, function(_, p4)
				v9 = p4 == Enum.AssetFetchStatus.Success
			end)

			if p3 ~= count or not instance.Parent then
				return
			end

			assert(v9, "Pose animation unavailable")
			track = animator:LoadAnimation(animation)
			track.Priority = Enum.AnimationPriority.Action4
			track.Looped = true
			track:Play(0, 1, 0)

			track.TimePosition = math.min(0.1, track.Length / 2)
			RunService.Heartbeat:Wait()
			RunService.Heartbeat:Wait()

			if p3 ~= count or not instance.Parent then
				return
			end

			instance:SetAttribute("PreviewPoseApplied", true)
			refreshCamera() -- inferred equivalent call
		end)
		animation:Destroy()

		if not success and p3 == count and instance.Parent then
			instance:SetAttribute("PreviewPoseApplied", false)
			refreshCamera() -- inferred equivalent call
			warn("[Pose preview] Keeping static preview for " .. object.Name .. "/" .. p2.grip .. ": " .. tostring(result))
		end
	end
end

local function bind(tool)
	local instrumentId = tool:GetAttribute("InstrumentId")
	local v5

	if type(instrumentId) == "string" then
		v5 = Configs:FindFirstChild(instrumentId)
	else
		v5 = false
	end

	if not v5 then
		return
	end

	local module = require(v5)
	clear()
	v3 = tool
	local v6 = count

	for k, v7 in v do
		local v8 = module.Poses and module.Poses[v7]

		if not (v8 and v8.grip) then
			continue
		end

		local clone = pose:Clone()
		clone.Name = v8.grip
		clone.LayoutOrder = k
		clone.Visible = true

		clone:RemoveTag("GrowOnHover")
		clone:RemoveTag("ShrinkOnClick")
		clone:SetAttribute("PoseKey", v7.Name)
		clone.Container.Viewport.WorldModel:ClearAllChildren()
		local hoverScale = clone.Container.HoverScale
		local function scaleTo(scale2) -- 4 equivalent calls inferred from this helper
			TweenService:Create(hoverScale, tweenInfo, { Scale = scale2 }):Play()
		end
		clone.MouseEnter:Connect(function()
			scaleTo(1.08) -- inferred equivalent call
		end)
		clone.MouseLeave:Connect(function()
			scaleTo(1) -- inferred equivalent call
		end)
		clone.MouseButton1Down:Connect(function()
			scaleTo(0.94) -- inferred equivalent call
		end)
		clone.MouseButton1Up:Connect(function()
			scaleTo(1.08) -- inferred equivalent call
		end)
		local poseName = clone.PoseName
		local v9 = (v8.name or v8.grip):gsub("(%l)(%u)", "%1 %2")
		RehearsalUI.BindInput(clone, function(p)
			poseName.Text = v9 .. (p == "Keyboard" and " [" .. v7.Name .. "]" or "")
		end)
		clone.Activated:Connect(function()
			PoseSelect:Fire(v7)
			v4 = false
			resize()
		end)
		clone.Parent = parent
		table.insert(clones, clone)
		task.defer(buildPreview, clone, tool, module, v8, v6)
	end

	resize()
end

local connections = {}
local function hookCharacter(character)
	for _, connection in connections do
		connection:Disconnect()
	end

	table.clear(connections)
	clear()
	v3 = nil
	table.insert(connections, character.ChildAdded:Connect(function(tool)
		if tool:IsA("Tool") then
			bind(tool)
		end
	end))
	table.insert(connections, character.ChildRemoved:Connect(function(child)
		if child == v3 then
			clear()
			v3 = nil
		end
	end))

	for _, tool in character:GetChildren() do
		if tool:IsA("Tool") then
			bind(tool)
		end
	end
end

if LocalPlayer.Character then
	hookCharacter(LocalPlayer.Character)
end

LocalPlayer.CharacterAdded:Connect(hookCharacter)