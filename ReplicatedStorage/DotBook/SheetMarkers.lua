local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RehearsalUI = require(ReplicatedStorage.Modules.RehearsalUI)

local SheetMarkers = {}
SheetMarkers.__index = SheetMarkers

local color = Color3.fromRGB(170, 174, 178)
local color2 = Color3.fromRGB(15, 53, 66)
local numberSequence = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.06),
	NumberSequenceKeypoint.new(0.55, 0.38),
	NumberSequenceKeypoint.new(1, 1)
})

local numberSequence2 = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.42),
	NumberSequenceKeypoint.new(0.55, 0.68),
	NumberSequenceKeypoint.new(1, 1)
})

local function circle(name, p, zIndex)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(p, p)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.ZIndex = zIndex
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = frame
	return frame
end

local function ring(parent, name, color3, thickness, p, zIndex)
	local parent2 = circle(name, 0.79, zIndex)
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color3
	uiStroke.Thickness = thickness
	uiStroke.Transparency = 1 - p
	uiStroke.Parent = parent2
	parent2.Parent = parent
end

local function visitLabel(list)
	local v = 1
	local v2 = {}
	local v3 = 0

	while v <= #list do
		local v4 = v

		while v4 < #list and list[v4 + 1] == list[v4] + 1 do
			v4 += 1
		end

		local item = list[v]
		local v5

		if v == v4 then
			v5 = tostring(item)
		else
			v5 = item .. "-" .. list[v4]
		end

		table.insert(v2, v5)

		if v == 1 then
			v3 = v4
		end

		v = v4 + 1
	end

	local joined = table.concat(v2, ", ")

	if #joined <= 16 then
		return joined, false
	end

	return v2[1] .. " +" .. #list - v3, true
end

local function makeBeacon(part, color3, transparency)
	local beaconBase = Instance.new("Attachment")
	beaconBase.Name = "BeaconBase"
	beaconBase.Position = Vector3.new(0, part.Size.Y / 2, 0)
	beaconBase.Parent = part
	local beaconTip = Instance.new("Attachment")
	beaconTip.Name = "BeaconTip"
	beaconTip.Position = beaconBase.Position + Vector3.new(0, 4.5, 0)
	beaconTip.Parent = part
	local beacon = Instance.new("Beam")
	beacon.Name = "Beacon"
	beacon.Attachment0 = beaconBase
	beacon.Attachment1 = beaconTip
	beacon.FaceCamera = true
	beacon.Color = ColorSequence.new(color3)
	beacon.Width0 = 0.43
	beacon.Width1 = 0.12
	beacon.LightEmission = 0.35
	beacon.Segments = 3
	beacon.Transparency = transparency
	beacon.Parent = beaconBase
end

local function makeFootprint(name, color3, p)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = Vector3.new(3.1, 0.05, 3.1)
	part.Transparency = 1
	part.Anchored = true
	part.CastShadow = false
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false

	local footprint = Instance.new("SurfaceGui")
	footprint.Name = "Footprint"
	footprint.Face = Enum.NormalId.Top
	footprint.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	footprint.CanvasSize = Vector2.new(128, 128)
	footprint.LightInfluence = 0
	footprint.Parent = part
	local color4 = if p then color else color2
	local parent = circle("Edge", 0.79, 1)
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color4
	uiStroke.Thickness = 9
	uiStroke.Transparency = 1 - (p and 0.22 or 0.72)
	uiStroke.Parent = parent
	parent.Parent = footprint
	local parent2 = circle("Ring", 0.79, 2)
	local uiStroke2 = Instance.new("UIStroke")
	uiStroke2.Color = color3
	uiStroke2.Thickness = 6
	uiStroke2.Transparency = 1 - (p and 0.6 or 0.9)
	uiStroke2.Parent = parent2
	parent2.Parent = footprint
	local v = if p then numberSequence2 else numberSequence
	makeBeacon(part, color3, v)
	return part
end

local function makeMarker(p, markerColor)
	local footprint = makeFootprint("Set" .. p, markerColor, false)
	local setNumbers = Instance.new("BillboardGui")
	setNumbers.Name = "SetNumbers"
	setNumbers.StudsOffsetWorldSpace = Vector3.new(0, 1.15, 0)

	setNumbers.StudsOffset = Vector3.new(1.25, 0, 0)
	setNumbers.Size = UDim2.fromScale(8, 1.1)
	setNumbers.LightInfluence = 0
	setNumbers.MaxDistance = 100
	setNumbers.Parent = footprint
	local numbers = Instance.new("TextLabel")
	numbers.Name = "Numbers"
	numbers.Size = UDim2.fromScale(1, 1)
	numbers.BackgroundTransparency = 1
	numbers.TextScaled = true
	numbers.TextColor3 = markerColor
	numbers.TextStrokeColor3 = color2
	numbers.TextStrokeTransparency = 0.08
	numbers.FontFace = RehearsalUI.Bold
	local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
	uiTextSizeConstraint.MinTextSize = 6
	uiTextSizeConstraint.MaxTextSize = 17
	uiTextSizeConstraint.Parent = numbers
	numbers.Parent = setNumbers
	return { part = footprint, label = numbers }
end

function SheetMarkers.new(field)
	local self = setmetatable({}, SheetMarkers)
	self.field = field
	self.folder = Instance.new("Folder")
	self.folder.Name = "DotBookLocalMarkers"
	self.byFirst = {}
	self.bySet = {}
	return self
end

function SheetMarkers:show(sets, selectedIndex, revision)
	if self.sets ~= sets or self.revision ~= revision then
		table.clear(self.bySet)
		self.selectedIndex = nil
		self.sets = sets
		self.revision = revision
		local columns = {}
		self.columns = columns

		for i, set in ipairs(sets) do
			local dot = set.dot

			if not dot then
				continue
			end

			local v = columns[dot.X]

			if not v then
				v = {}
				columns[dot.X] = v
			end

			local v2 = v[dot.Y]

			if not v2 then
				v2 = {}
				v[dot.Y] = v2
			end

			table.insert(v2, i)
		end

		local byFirst = {}

		for k, v in columns do
			for k2, v2 in v do
				local v3 = v2[1]
				local v4 = self.byFirst[v3] or makeMarker(v3, self.field.markerColor)
				v4.part.Position = self.field.toWorld(Vector2.new(k, k2)) + Vector3.new(0, 0.05, 0)
				local text, abbreviated = visitLabel(v2)
				v4.text = text
				v4.abbreviated = abbreviated
				v4.count = #v2
				v4.label.Text = v4.text
				v4.part.Parent = self.folder
				byFirst[v3] = v4

				for _, v5 in v2 do
					self.bySet[v5] = v4
				end
			end
		end

		for k, v in self.byFirst do
			if not byFirst[k] then
				v.part:Destroy()
			end
		end

		self.byFirst = byFirst
	end

	if self.selectedIndex ~= selectedIndex then
		local v = self.bySet[self.selectedIndex]
		local v2 = self.bySet[selectedIndex]

		if v and v.abbreviated then
			v.label.Text = v.text
		end

		if v2 and v2.abbreviated then
			v2.label.Text = selectedIndex .. " +" .. v2.count - 1
		end

		self.selectedIndex = selectedIndex
	end

	self.folder.Parent = workspace
end

function SheetMarkers:setPreview(previewDot)
	local v = previewDot and self.folder.Parent and self.columns and self.columns[previewDot.X]

	if v and v[previewDot.Y] then
		previewDot = nil
	end

	if self.previewDot == previewDot then
		return
	end

	self.previewDot = previewDot

	if previewDot then
		self.preview = self.preview or makeFootprint("DotBookPlacementPreview", color, true)
		self.preview.Position = self.field.toWorld(previewDot) + Vector3.new(0, 0.05, 0)
		self.preview.Parent = workspace
	elseif self.preview then
		self.preview.Parent = nil
	end
end

function SheetMarkers.hide(p)
	p.folder.Parent = nil
end

function SheetMarkers:destroy()
	if self.preview then
		self.preview:Destroy()
	end

	self.folder:Destroy()
	table.clear(self.byFirst)
	table.clear(self.bySet)
	self.sets = nil
end

return SheetMarkers