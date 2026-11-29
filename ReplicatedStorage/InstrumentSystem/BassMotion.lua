local BassMotion = {}
BassMotion.__index = BassMotion

local BassMotionAssets = script.Parent:WaitForChild("BassMotionAssets")
local BassTransition = require(script.Parent:WaitForChild("BassTransition"))
local BassLocomotion = require(script.Parent:WaitForChild("BassLocomotion"))
local BassStroke = require(script.Parent:WaitForChild("BassStroke"))
local v = {
	DrumUp = true,
	DrumDown = true,
	SticksOut = true,
	Ready = true,
	OpenStance = true
}
local v2 = { -1, 1 }

local function smooth(value) -- 5 equivalent calls inferred from this helper
	local v3 = math.clamp(value, 0, 1)
	return v3 * v3 * (3 - 2 * v3)
end

local function unitOr(p, p2) -- 3 equivalent calls inferred from this helper
	return p.Magnitude > 0.00001 and p.Unit or p2
end

local function armForGrip(p, p2, p3)
	local vector = unitOr((p3 or Vector3.new(p * 1.5, 0.5, 0)) - p2, Vector3.new(0, 1, 0)) -- inferred equivalent call
	local v3 = Vector3.new(1, 0, 0) - vector * vector:Dot(Vector3.new(1, 0, 0))

	if v3.Magnitude < 0.00001 then
		v3 = Vector3.new(0, 0, 1) - vector * vector:Dot(Vector3.new(0, 0, 1))
	end

	local unit = v3.Unit
	return CFrame.fromMatrix(p2 + vector * 0.98, unit, vector, unit:Cross(vector))
end

local v3 = {}
local function armDown(p)
	if v3[p] then
		return v3[p]
	end

	local vector3 = Vector3.new(p * 1.5, 0.5, 0)
	local unit = (vector3 - Vector3.new(p * 1.55, -1.5, -0.12)).Unit
	local unit2 = (Vector3.new(1, 0, 0) - unit * unit:Dot(Vector3.new(1, 0, 0))).Unit
	local v4 = CFrame.new(0, 0.4, 0) * CFrame.fromMatrix(vector3 - unit, unit2, unit, unit2:Cross(unit))
	v3[p] = v4
	return v4
end

local function malletFrame(p, p2) -- 4 equivalent calls inferred from this helper
	local vector = unitOr(p2 - p, Vector3.new(0, -1, -0.07)) -- inferred equivalent call
	local v4 = math.abs((vector:Dot(Vector3.new(0, 1, 0)))) > 0.98 and Vector3.new(1, 0, 0) or Vector3.new(0, 1, 0)
	return CFrame.lookAt(p, p + vector, v4)
end

local function heldFrame(cframe, rotation) -- 2 equivalent calls inferred from this helper
	return CFrame.new(cframe:PointToWorldSpace(Vector3.new(0, -0.98, 0))) * rotation.Rotation
end

local function measureGeometry(folder, handle, c0)
	local weldsByPart1 = {}
	local welds = {}

	for _, weld in folder:GetDescendants() do
		if not (weld:IsA("Weld") and weld.Part0 == handle and weld.Part1) then
			continue
		end

		weldsByPart1[weld.Part1] = weld
		welds[#welds + 1] = weld
	end

	local result = {}
	local v4 = 0
	local v5 = nil

	for _, part in folder:GetDescendants() do
		if not part:IsA("BasePart") or part == handle or part:GetAttribute("BassMotionOwned") then
			continue
		end

		local v6 = weldsByPart1[part]
		local v7 = c0 * (v6 and v6.C0 * v6.C1:Inverse() or handle.CFrame:ToObjectSpace(part.CFrame))

		if
			part:IsA("Part")
			and part.Shape == Enum.PartType.Cylinder
			and part.Size.X < 0.2
			and part.Size.Y > 1
			and part.Size.Z > 1
		then
			local v8 = v7.Position.X < 0 and -1 or 1
			local normal = unitOr(v7.RightVector, Vector3.new(1, 0, 0)) -- inferred equivalent call

			if normal.X * v8 < 0 then
				normal = -normal
			end

			local radiusY = math.sqrt((v7.UpVector.Y * part.Size.Y / 2) ^ 2 + (v7.LookVector.Y * part.Size.Z / 2) ^ 2)
			local radiusZ = math.sqrt((v7.UpVector.Z * part.Size.Y / 2) ^ 2 + (v7.LookVector.Z * part.Size.Z / 2) ^ 2)
			local v9 = {
				center = v7.Position + normal * (part.Size.X / 2),
				normal = normal,
				radiusY = radiusY,
				radiusZ = radiusZ
			}

			if not result[v8] or math.abs(v9.center.X) > math.abs(result[v8].center.X) then
				result[v8] = v9
			end
		elseif part:IsA("UnionOperation") then
			local v8 = part.Size.X * part.Size.Y * part.Size.Z

			if v4 < v8 then
				v5 = {
					center = v7.Position,
					width = part.Size.X,
					radiusY = part.Size.Y / 2,
					radiusZ = part.Size.Z / 2
				}
				v4 = v8
			end
		end
	end

	if result[-1] and result[1] then
		return result, v5 or {
			center = (result[-1].center + result[1].center) / 2,
			width = (result[1].center - result[-1].center).Magnitude,
			radiusY = math.max(result[-1].radiusY, result[1].radiusY) + 0.06,
			radiusZ = math.max(result[-1].radiusZ, result[1].radiusZ) + 0.06
		}, welds
	end

	return nil
end

local function makeMallet(childName, tool, handle)
	local clone = BassMotionAssets:WaitForChild(childName):Clone()
	clone.Name = "Bass" .. childName
	clone:SetAttribute("BassMotionOwned", true)
	local parts = {}

	for _, part in clone:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		local cframe = part.CFrame
		part:SetAttribute("BassMotionOwned", true)
		part.Anchored = false
		part.Massless = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		local bassMalletAttachment = Instance.new("Weld")
		bassMalletAttachment.Name = "BassMalletAttachment"
		bassMalletAttachment.Part0 = handle
		bassMalletAttachment.Part1 = part
		local identity = CFrame.identity
		bassMalletAttachment.C0 = cframe
		bassMalletAttachment.C1 = identity
		bassMalletAttachment.Parent = part
		part.CFrame = handle.CFrame * cframe
		parts[#parts + 1] = {
			part = part,
			offset = cframe,
			transparency = part.Transparency,
			weld = bassMalletAttachment
		}
	end

	clone.Parent = tool
	return { model = clone, parts = parts }
end

local function removeHandGrip(p) -- 2 equivalent calls inferred from this helper
	local rightGrip = p.arms[1]:FindFirstChild("RightGrip")

	if
		rightGrip
		and rightGrip:IsA("JointInstance")
		and (rightGrip.Part0 == p.handle or rightGrip.Part1 == p.handle)
	then
		rightGrip:Destroy()
	end
end

local function supportArm(p, p2) -- 2 equivalent calls inferred from this helper
	local head = p.heads[p2]

	return armForGrip(
		p2,
		head.center + head.normal * 0.43 + Vector3.new(0, 1, 0) * math.clamp(head.radiusY * 0.27, 0.34, 0.44) + Vector3.new(0, 0, 1) * (head.radiusZ * 0.55)
	)
end

local function readyArm(p, p2)
	local sample, _, v4 = p.stroke:Sample(p2)
	local v5 = sample - v4

	local v6 = v5 + Vector3.new(0, 0, 0.98) - Vector3.new(0, 0.12, 0) - p.heads[p2].normal * 0.08

	local vector3 = Vector3.new(v6.X, math.min(v6.Y, 0.6), v6.Z)
	return CFrame.new(v4) * armForGrip(p2, v5, vector3)
end

local function targetState(p, pose, p2)
	if BassTransition.IsPlaying(pose) then
		local sample, v4 = p.stroke:Sample(p2)
		return readyArm(p, p2), malletFrame(sample, v4), true -- inferred equivalent call
	elseif pose == "SticksOut" then
		local cframe = armDown(p2)
		local pointToWorldSpace = cframe:PointToWorldSpace(Vector3.new(0, -0.98, 0))
		return cframe, malletFrame(pointToWorldSpace, pointToWorldSpace + Vector3.new(0, -1, -0.07)), true -- inferred equivalent call
	else
		local v4

		if pose == "DrumUp" then
			v4 = supportArm(p, p2) or armDown(p2) -- inferred equivalent call
		else
			v4 = armDown(p2)
		end

		return v4, p.storedFrames[p2], false
	end
end

local function setupStorage(object)
	local body = object.body

	object.storedFrames = {}
	object.reachArms = {}
	object.liftArms = {}
	object.clearArms = {}

	for _, v4 in v2 do
		local vector3 = Vector3.new(
			body.center.X + v4 * 0.23,
			body.center.Y + body.radiusY + 0.005,
			body.center.Z + 0.55
		)
		local storedFrames = object.storedFrames
		storedFrames[v4] = malletFrame(vector3, vector3 + Vector3.new(0, 0.17364818, -0.9848077)) -- inferred equivalent call
		object.reachArms[v4] = armForGrip(v4, vector3)
		object.liftArms[v4] = armForGrip(v4, vector3 + Vector3.new(0, 0.28, 0))
		local vector3_2 = Vector3.new(
			v4 * (math.abs(object.heads[v4].center.X) + object.tipLength + 0.12),
			vector3.Y + 0.28,
			body.center.Z + body.radiusZ + 0.2
		)
		object.clearArms[v4] = armForGrip(v4, vector3_2)
	end
end

local function lerpSegment(p, p2, value, p3, p4) -- 8 equivalent calls inferred from this helper
	return p:Lerp(p2, smooth((value - p3) / (p4 - p3))) -- inferred equivalent call
end

local function sampleTransition(data, p, value)
	local v4, v5, v6 = targetState(data, data.pose, p)
	local fromArm = data.fromArms[p]
	local fromMallet = data.fromMallets[p]
	local storedFrame = data.storedFrames[p]
	local route = data.routes[p]
	local v7, rotation, _

	if route == "draw" then
		if value < 0.22 then
			return lerpSegment(fromArm, data.reachArms[p], value, 0, 0.22), storedFrame, false -- inferred equivalent call
		end

		if value < 0.42 then
			v7 = lerpSegment(data.reachArms[p], data.liftArms[p], value, 0.22, 0.42) -- inferred equivalent call
		elseif value < 0.65 then
			v7 = lerpSegment(data.liftArms[p], data.clearArms[p], value, 0.42, 0.65) -- inferred equivalent call
		else
			v7 = lerpSegment(data.clearArms[p], v4, value, 0.65, 1) -- inferred equivalent call
		end

		rotation = storedFrame:Lerp(v5, smooth((value - 0.42) / 0.58)).Rotation -- inferred equivalent call

		return v7, heldFrame(v7, rotation), true -- inferred equivalent call
	end

	if route == "stow" then
		if value < 0.35 then
			v7 = lerpSegment(fromArm, data.clearArms[p], value, 0, 0.35) -- inferred equivalent call
		elseif value < 0.58 then
			v7 = lerpSegment(data.clearArms[p], data.liftArms[p], value, 0.35, 0.58) -- inferred equivalent call
		elseif value < 0.78 then
			v7 = lerpSegment(data.liftArms[p], data.reachArms[p], value, 0.58, 0.78) -- inferred equivalent call
		else
			return lerpSegment(data.reachArms[p], v4, value, 0.78, 1), storedFrame, false -- inferred equivalent call
		end

		rotation = fromMallet:Lerp(storedFrame, smooth(value / 0.58)).Rotation -- inferred equivalent call
	else
		v7 = fromArm:Lerp(v4, smooth(value)) -- inferred equivalent call

		if not v6 then
			return v7, storedFrame, false
		end

		rotation = fromMallet:Lerp(v5, smooth(value)).Rotation -- inferred equivalent call
	end

	return v7, heldFrame(v7, rotation), true -- inferred equivalent call
end

function BassMotion.Create(instance, tool)
	local torso = instance:FindFirstChild("Torso")
	local leftArm = instance:FindFirstChild("Left Arm")
	local rightArm = instance:FindFirstChild("Right Arm")
	local handle = tool:FindFirstChild("Handle", true)
	local leftShoulder = torso and torso:FindFirstChild("Left Shoulder")
	local rightShoulder = torso and torso:FindFirstChild("Right Shoulder")

	if not (torso and leftArm and rightArm and handle and leftShoulder and rightShoulder) then
		return nil
	end

	local bassCarrierMount = handle:FindFirstChild("BassCarrierMount")

	local grip = tool:IsA("Tool") and tool.Grip or tool:GetAttribute("SourceGrip")

	if not bassCarrierMount and typeof(grip) ~= "CFrame" then
		return nil
	end

	local c0 = bassCarrierMount and bassCarrierMount.C0 or CFrame.new(1.5, 0.5, -1.5) * grip:Inverse()
	local heads, body, fixedWelds = measureGeometry(tool, handle, c0)

	if not heads then
		return nil
	end

	local object = setmetatable({
		character = instance,
		instrument = tool,
		torso = torso,
		handle = handle,
		arms = { [-1] = leftArm, [1] = rightArm },
		motors = { [-1] = leftShoulder, [1] = rightShoulder },
		baseC0 = {},
		heads = heads,
		body = body,
		fixedWelds = fixedWelds,
		mountCF = c0,
		tipLength = BassMotionAssets:GetAttribute("TipLength") or 1.1,
		headRadius = BassMotionAssets:GetAttribute("HeadRadius") or 0.19,
		headHalfLength = BassMotionAssets:GetAttribute("HeadHalfLength") or 0.17,
		pose = "DrumUp",
		duration = 0,
		elapsed = 0,
		destroyed = false,
		armFrames = {},
		malletFrames = {},
		held = {},
		fromArms = {},
		fromMallets = {},
		routes = {},
		preview = instance:FindFirstAncestorOfClass("WorldModel") ~= nil
	}, BassMotion)

	object.stroke = BassStroke.Create(heads, object.tipLength)
	setupStorage(object)

	for _, v4 in v2 do
		local motor = object.motors[v4]
		object.baseC0[v4] = motor:GetAttribute("BassBaseC0") or motor.C0
		motor:SetAttribute("BassBaseC0", object.baseC0[v4])
		local armFrames = object.armFrames
		local malletFrames = object.malletFrames
		local held = object.held
		local v5, v6, v7

		if BassTransition.IsPlaying("DrumUp") then
			local sample, v8 = object.stroke:Sample(v4)
			v5 = readyArm(object, v4)
			v6 = malletFrame(sample, v8) -- inferred equivalent call
			v7 = true
		else
			v5 = supportArm(object, v4) or armDown(v4) -- inferred equivalent call
			v6 = object.storedFrames[v4]
			v7 = false
		end

		armFrames[v4] = v5
		malletFrames[v4] = v6
		held[v4] = v7
		local fromArms = object.fromArms
		local fromMallets = object.fromMallets
		local armFrame = object.armFrames[v4]
		local malletFrame2 = object.malletFrames[v4]
		fromArms[v4] = armFrame
		fromMallets[v4] = malletFrame2
		object.routes[v4] = "direct"
	end

	object.mallets = {
		[-1] = makeMallet("LeftMallet", tool, handle),
		[1] = makeMallet("RightMallet", tool, handle)
	}
	object.locomotion = BassLocomotion.Create(instance, object.preview)
	removeHandGrip(object) -- inferred equivalent call
	object:Step(0)
	return object
end

function BassMotion:SetPose(pose, p, value)
	if self.destroyed or not v[pose] or pose == self.pose and not p then
		return
	end

	if BassTransition.IsPlaying(pose) and BassTransition.IsPlaying(self.pose) and not p then
		self.pose = pose
		return
	end

	local pose2 = self.pose
	local hasSticks = BassTransition.HasSticks(pose)

	for _, v4 in v2 do
		local fromArms = self.fromArms
		local fromMallets = self.fromMallets
		local armFrame = self.armFrames[v4]
		local malletFrame2 = self.malletFrames[v4]
		fromArms[v4] = armFrame
		fromMallets[v4] = malletFrame2
		local routes = self.routes
		local v5

		if hasSticks then
			v5 = self.held[v4] and "direct" or "draw"
		else
			v5 = self.held[v4] and "stow" or "direct"
		end

		routes[v4] = v5
	end

	self.pose = pose
	self.duration = p and 0 or BassTransition.GetDuration(pose2, pose)
	local startedAt

	if not (p or self.preview or type(value) ~= "number" or not value) then
		startedAt = value
	end

	self.startedAt = startedAt
	self.elapsed = p and 0
		or math.clamp(type(value) == "number" and workspace:GetServerTimeNow() - value or 0, 0, self.duration)
	self.stroke:Reset()

	if p then
		for _, v4 in v2 do
			local armFrames = self.armFrames
			local malletFrames = self.malletFrames
			local held = self.held
			local v5, v6, v7 = targetState(self, pose, v4)
			armFrames[v4] = v5
			malletFrames[v4] = v6
			held[v4] = v7
			local fromArms = self.fromArms
			local fromMallets = self.fromMallets
			local armFrame = self.armFrames[v4]
			local malletFrame2 = self.malletFrames[v4]
			fromArms[v4] = armFrame
			fromMallets[v4] = malletFrame2
			self.routes[v4] = "direct"
		end
	end
end

function BassMotion:Hit(p, p2)
	if self.startedAt and not self.destroyed then
		self:Step(0)
	end

	if self.destroyed or not BassTransition.IsPlaying(self.pose) or self.elapsed < self.duration then
		return nil
	end

	return self.stroke:Hit(p, p2)
end

function BassMotion:Step(p)
	if self.destroyed or not (self.torso.Parent and self.instrument.Parent) then
		return
	end

	local v4 = math.max(0, p)
	removeHandGrip(self) -- inferred equivalent call
	self.stroke:Step(v4)
	self.elapsed = self.startedAt and math.clamp(workspace:GetServerTimeNow() - self.startedAt, 0, self.duration)
		or math.min(self.duration, self.elapsed + v4)
	local v5 = self.duration > 0 and self.elapsed / self.duration or 1

	for _, v6 in v2 do
		if v5 >= 1 then
			local armFrames = self.armFrames
			local malletFrames = self.malletFrames
			local held = self.held
			local v7, v8, v9 = targetState(self, self.pose, v6)
			armFrames[v6] = v7
			malletFrames[v6] = v8
			held[v6] = v9
		else
			local armFrames = self.armFrames
			local malletFrames = self.malletFrames
			local held = self.held
			local v7, v8, v9 = sampleTransition(self, v6, v5)
			armFrames[v6] = v7
			malletFrames[v6] = v8
			held[v6] = v9
		end

		local motor = self.motors[v6]
		local c0 = self.armFrames[v6] * motor.C1

		if motor.C0 ~= c0 then
			motor.C0 = c0
		end

		if motor.Transform ~= CFrame.identity then
			motor.Transform = CFrame.identity
		end

		if self.preview then
			self.arms[v6].CFrame = self.torso.CFrame * self.armFrames[v6]
		end
	end

	local bassCarrierMount = self.handle:FindFirstChild("BassCarrierMount")
	local c0 = bassCarrierMount and bassCarrierMount.C0 or self.mountCF

	if self.preview then
		self.handle.CFrame = self.torso.CFrame * c0

		for _, fixedWeld in self.fixedWelds do
			if fixedWeld.Parent and fixedWeld.Part1 then
				fixedWeld.Part1.CFrame = self.handle.CFrame * fixedWeld.C0 * fixedWeld.C1:Inverse()
			end
		end
	end

	if self.locomotion then
		self.locomotion:Step(v4, self.pose)
	end

	for _, v6 in v2 do
		local part2 = self.held[v6] and self.arms[v6] or self.handle
		local cframe

		if self.held[v6] then
			cframe = self.armFrames[v6] or c0
		else
			cframe = c0
		end

		local malletFrame2 = self.malletFrames[v6]
		local objectSpace = cframe:ToObjectSpace(malletFrame2)
		local mallet = self.mallets[v6]
		local v7 = mallet.lastRelative ~= objectSpace
		mallet.lastRelative = objectSpace

		for _, part in mallet.parts do
			if v7 then
				part.targetC0 = objectSpace * part.offset
			end

			if part.weld.C0 ~= part.targetC0 then
				part.weld.C0 = part.targetC0
			end

			if part.weld.Part0 ~= part2 then
				part.weld.Part0 = part2
			end

			if part.part.Transparency ~= part.transparency then
				part.part.Transparency = part.transparency
			end

			if self.preview then
				part.part.CFrame = self.torso.CFrame * malletFrame2 * part.offset
			end
		end
	end
end

function BassMotion:Destroy()
	if self.destroyed then
		return
	end

	self.destroyed = true

	if self.locomotion then
		self.locomotion:Destroy()
	end

	for _, v4 in v2 do
		local motor = self.motors[v4]

		if motor.Parent then
			local c0 = self.baseC0[v4]
			local identity = CFrame.identity
			motor.C0 = c0
			motor.Transform = identity
			motor:SetAttribute("BassBaseC0", nil)
		end

		if self.mallets[v4] then
			self.mallets[v4].model:Destroy()
		end
	end
end

return BassMotion