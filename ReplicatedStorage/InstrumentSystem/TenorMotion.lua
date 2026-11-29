local TenorMotion = {}
TenorMotion.__index = TenorMotion

local TenorMotionAssets = script.Parent:WaitForChild("TenorMotionAssets")
local TenorLocomotion = require(script.Parent:WaitForChild("TenorLocomotion"))
local SnareTransition = require(script.Parent:WaitForChild("SnareTransition"))
local TenorStroke = require(script.Parent:WaitForChild("TenorStroke"))

local cframe = CFrame.new(-0.067, -0.91, -0.91)
local v = CFrame.new(-0.06655884, -1.02283478, -0.90844727) * CFrame.Angles(0, 3.141592653589793, 0)
local v2 = {
	DrumUp = true,
	DrumDown = true,
	SticksOut = true,
	Ready = true,
	OpenStance = true
}
local v3 = { "spock1", "spock2", "drum1", "drum2", "drum3", "drum4" }

local function smooth(value) -- 14 equivalent calls inferred from this helper
	local v4 = math.clamp(value, 0, 1)
	return v4 * v4 * (3 - 2 * v4)
end

local inverse = cframe:Inverse()
local v4 = nil
local v5 = nil
local function tilt(p) -- 4 equivalent calls inferred from this helper
	if v4 ~= p then
		v5 = cframe * CFrame.Angles(p, 0, 0) * inverse
		v4 = p
	end

	return v5
end

local function playing(p) -- 12 equivalent calls inferred from this helper
	return SnareTransition.IsPlaying(p)
end

local function armForGrip(p, p2, value) -- 2 equivalent calls inferred from this helper
	local unit = (Vector3.new(p * 1.5, value or 0.5, 0) - p2).Unit
	local unit2 = (Vector3.new(1, 0, 0) - unit * unit:Dot(Vector3.new(1, 0, 0))).Unit
	return CFrame.fromMatrix(p2 + unit * 0.85, unit2, unit, unit2:Cross(unit))
end

local v6 = {}
local function armDown(p)
	if v6[p] then
		return v6[p]
	end

	local vector3 = Vector3.new(p * 1.5, 0.5, 0)
	local unit = (vector3 - Vector3.new(p * 1.55, -1.5, -0.12)).Unit
	local unit2 = (Vector3.new(1, 0, 0) - unit * unit:Dot(Vector3.new(1, 0, 0))).Unit
	local v7 = CFrame.new(0, 0.4, 0) * CFrame.fromMatrix(vector3 - unit, unit2, unit, unit2:Cross(unit))
	v6[p] = v7
	return v7
end

local function armSupport(p, p2) -- 5 equivalent calls inferred from this helper
	return armForGrip(p, tilt(p2):PointToWorldSpace((Vector3.new(p * 1.15, -0.94, -1.63)))) -- inferred equivalent call
end

local function armReady(p, p2)
	local sample, _, v7, v8, v9 = p.stroke:Sample(p2)
	local v10 = v7 or Vector3.new(0, 0, 0)
	local v11 = sample - v10
	local v12 = math.max(smooth((math.abs(v11.X) - 1.55) / 0.75), v8 or 0) -- inferred equivalent call
	local v13 = armForGrip(p2, v11, TenorStroke.ShoulderHeight)

	local unit = (Vector3.new(p2 * 1.55, -0.05, 0.45):Lerp(v11 + Vector3.new(0, 0.48, 0.8), v8 or 0) - v11).Unit
	local unit2 = v13.UpVector:Lerp(unit, v12).Unit

	local v14 = math.clamp((p2 * 1.9 - v11.X) / 1.85, -0.6, 0.6)

	local unit3 = unit2:Lerp(Vector3.new(v14, 0.42, (math.sqrt(1 - v14 * v14 - 0.17639999999999997))), v9 or 0).Unit
	local unit4 = (Vector3.new(1, 0, 0) - unit3 * unit3:Dot(Vector3.new(1, 0, 0))).Unit
	local cframe2 = CFrame.fromMatrix(v11 + unit3 * 0.85, unit4, unit3, unit4:Cross(unit3))
	return CFrame.new(v10) * cframe2
end

local function poseArm(state, p, k, angle) -- 2 equivalent calls inferred from this helper
	if p == "DrumUp" then
		return armSupport(k, angle)
	end

	if playing(p) then -- inferred equivalent call
		return armReady(state, k)
	end

	return armDown(k)
end

local function carryFrame(p) -- 2 equivalent calls inferred from this helper
	return CFrame.lookAt(p, p - Vector3.new(0, 1, 0), Vector3.new(1, 0, 0))
end

local function storedFrame(state, k, angle, p) -- 3 equivalent calls inferred from this helper
	local bag = state.bags[k]
	return tilt(angle) * carryFrame(p and bag.spareGrip or bag.grip) -- inferred equivalent call
end

local function drawArm(data, k, p, heldPose)
	local v7 = armDown(k)
	local grip = data.bags[k].grip
	local v8 = armForGrip(k, grip) -- inferred equivalent call
	local v9 = armForGrip(k, grip + Vector3.new(0, data.tipLength + 0.1, 0)) -- inferred equivalent call
	local v10

	if data.drawing then
		v10 = playing(heldPose) and armReady(data, k) -- inferred equivalent call

		if not v10 then
			if v7 then
				v10 = v7
			else
				v10 = data.fromArms[k]
			end
		end
	else
		v10 = data.fromArms[k]
	end

	if p < 0.2 then
		return v7:Lerp(v8, smooth(p / 0.2)) -- inferred equivalent call
	end

	if p < 0.58 then
		return v8:Lerp(v9, smooth((p - 0.2) / 0.38)) -- inferred equivalent call
	end

	return v9:Lerp(v10, smooth((p - 0.58) / 0.42)) -- inferred equivalent call
end

local function makeBag(object, p)
	local clone = TenorMotionAssets:WaitForChild("StickBag"):Clone()
	clone.Name = p == -1 and "TenorLeftStickBag" or "TenorRightStickBag"
	clone:SetAttribute("TenorMotionOwned", true)
	clone.Anchored = false
	clone.Massless = true
	clone.CanCollide = false
	clone.CanTouch = false
	clone.CanQuery = false
	local drum4 = p == -1 and object.heads.drum4 or object.heads.drum3

	local cframe2 = CFrame.new(
		drum4.center.X,
		drum4.center.Y - 0.07 - clone.Size.Y / 2,
		drum4.center.Z + drum4.radius + 0.06
	) * CFrame.Angles(0, 1.5707963267948966, 0)
	local tenorBagAttachment = Instance.new("Weld")
	tenorBagAttachment.Name = "TenorBagAttachment"
	tenorBagAttachment.Part0 = object.handle
	tenorBagAttachment.Part1 = clone
	tenorBagAttachment.Parent = clone
	clone.Parent = object.instrument
	return {
		part = clone,
		weld = tenorBagAttachment,
		cf = cframe2,
		grip = cframe2:PointToWorldSpace((Vector3.new(0, clone.Size.Y / 2 - 0.02, p * 0.06))),
		spareGrip = cframe2:PointToWorldSpace((Vector3.new(0, clone.Size.Y / 2 - 0.02, -p * 0.06)))
	}
end

local function makeStick(childName, parent, part)
	local clone = TenorMotionAssets:WaitForChild(childName):Clone()
	clone.Name = "Tenor" .. childName
	clone:SetAttribute("TenorMotionOwned", true)
	local parts = {}

	for _, part2 in clone:GetDescendants() do
		if not part2:IsA("BasePart") then
			continue
		end

		local cframe2 = part2.CFrame
		local tenorStickAttachment = Instance.new("Weld")
		tenorStickAttachment.Name = "TenorStickAttachment"
		tenorStickAttachment.Part0 = part
		tenorStickAttachment.Part1 = part2
		tenorStickAttachment.C0 = cframe2
		tenorStickAttachment.C1 = CFrame.identity
		tenorStickAttachment.Parent = part2
		parts[#parts + 1] = {
			part = part2,
			cf = cframe2,
			transparency = part2.Transparency,
			weld = tenorStickAttachment
		}
		part2.CFrame = part.CFrame * cframe2
		part2.Anchored = false
		part2.Massless = true
		part2.CanCollide = false
		part2.CanTouch = false
		part2.CanQuery = false
		part2.CastShadow = false
	end

	clone.Parent = parent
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

local function headGeometry(folder, handle, c0)
	local weldsByPart1 = {}

	for _, weld in handle:GetChildren() do
		if weld:IsA("Weld") and weld.Part0 == handle and weld.Part1 then
			weldsByPart1[weld.Part1] = weld
		end
	end

	local v7 = {}

	for _, part in folder:GetDescendants() do
		if not (part:IsA("Part") and part.Shape == Enum.PartType.Cylinder and part.Size.X < 0.1 and part.Size.Y > 0.5) then
			continue
		end

		if not (part.Size.Z > 0.5) then
			continue
		end

		local v8 = weldsByPart1[part]
		local v9 = c0 * (v8 and (v8:GetAttribute("TenorBaseC0") or v8.C0) * v8.C1:Inverse() or handle.CFrame:ToObjectSpace(part.CFrame))

		v7[#v7 + 1] = {
			center = v9.Position + Vector3.new(0, part.Size.X * 0.5, 0),
			radius = part.Size.Y * 0.5
		}
	end

	table.sort(v7, function(a, b): boolean
		return a.radius < b.radius
	end)
	local result = {}

	for k, v8 in v7 do
		local v9 = v3[k]

		if not v9 then
			continue
		end

		local vector3 = Vector3.new(-0.067 - v8.center.X, 0, -1.75 - v8.center.Z)
		local center = v8.center

		if k > 2 and vector3.Magnitude > 0.01 then
			center += vector3.Unit * v8.radius * 0.35
		end

		result[v9] = { contact = center, center = v8.center, radius = v8.radius }
	end

	return result
end

function TenorMotion.Create(instance, instance2)
	local torso = instance:FindFirstChild("Torso")
	local leftArm = instance:FindFirstChild("Left Arm")
	local rightArm = instance:FindFirstChild("Right Arm")
	local handle = instance2:FindFirstChild("Handle", true)

	if not (torso and leftArm and rightArm and handle) then
		return nil
	end

	local leftShoulder = torso:FindFirstChild("Left Shoulder")
	local rightShoulder = torso:FindFirstChild("Right Shoulder")

	if not (leftShoulder and rightShoulder) then
		return nil
	end

	local tenorCarrierMount = handle:FindFirstChild("TenorCarrierMount")
	local c0 = tenorCarrierMount and tenorCarrierMount.C0 or v
	local heads = headGeometry(instance2, handle, c0)

	if not (heads.drum1 and heads.drum2) then
		return nil
	end

	local object = setmetatable({
		character = instance,
		instrument = instance2,
		torso = torso,
		handle = handle,
		arms = { [-1] = leftArm, [1] = rightArm },
		motors = { [-1] = leftShoulder, [1] = rightShoulder },
		baseC0 = {},
		drumWelds = {},
		pose = "DrumUp",
		elapsed = 0,
		angle = 1.3264502315156905,
		armFrames = {},
		renderArmFrames = {},
		armOffsets = {},
		heads = heads,
		clock = 0,
		duration = 0,
		destroyed = false,
		tipLength = TenorMotionAssets:GetAttribute("TipLength") or 1.355,
		preview = instance:FindFirstAncestorOfClass("WorldModel") ~= nil
	}, TenorMotion)

	object.stroke = TenorStroke.Create(heads, object.tipLength)

	for k, motor in object.motors do
		object.baseC0[k] = motor:GetAttribute("TenorBaseC0") or motor.C0
		motor:SetAttribute("TenorBaseC0", object.baseC0[k])
		local armFrames = object.armFrames
		armFrames[k] = armSupport(k, 1.3264502315156905) -- inferred equivalent call
	end

	for _, weld in handle:GetChildren() do
		if not (weld:IsA("Weld") and weld.Part0 == handle and weld.Part1) then
			continue
		end

		local tenorBaseC0 = weld:GetAttribute("TenorBaseC0") or weld.C0
		local position = tenorBaseC0.Position

		if not (position.Y < 0.4 and (position.Z > -0.16 or math.abs(position.X) > 0.9)) then
			continue
		end

		weld:SetAttribute("TenorBaseC0", tenorBaseC0)
		object.drumWelds[#object.drumWelds + 1] = { weld = weld, base = tenorBaseC0 }
	end

	removeHandGrip(object) -- inferred equivalent call
	object.bags = { [-1] = makeBag(object, -1), [1] = makeBag(object, 1) }
	object.sticks = {
		[-1] = makeStick("LeftStick", instance2, leftArm),
		[1] = makeStick("RightStick", instance2, rightArm)
	}
	object.spareSticks = {
		[-1] = makeStick("LeftStick", instance2, handle),
		[1] = makeStick("RightStick", instance2, handle)
	}
	object.spareSticks[-1].model.Name = "TenorLeftSpareStick"
	object.spareSticks[1].model.Name = "TenorRightSpareStick"
	object.locomotion = TenorLocomotion.Create(instance, object.preview)
	return object
end

function TenorMotion:SetPose(p, p2, value)
	if not v2[p] or self.destroyed or p == self.pose and not p2 then
		return
	end

	if playing(p) and playing(self.pose) and not p2 then -- inferred equivalent call
		self.pose = p
		return
	end

	self.fromPose = self.pose
	self.fromTips = {}

	for k in self.arms do
		local _, v7 = self.stroke:Sample(k)
		self.fromTips[k] = v7
	end

	self.fromAngle = self.angle
	self.fromArms = { [-1] = self.armFrames[-1], [1] = self.armFrames[1] }
	self.fromArmOffsets = {
		[-1] = self.armOffsets[-1] or Vector3.new(0, 0, 0),
		[1] = self.armOffsets[1] or Vector3.new(0, 0, 0)
	}
	self.pose = p
	self.duration = p2 and 0 or SnareTransition.GetDuration(self.fromPose, p)
	self.elapsed = p2 and 0
		or math.clamp(type(value) == "number" and workspace:GetServerTimeNow() - value or 0, 0, self.duration)
	self.crossesSticks = not p2 and SnareTransition.HasSticks(self.fromPose) ~= SnareTransition.HasSticks(p)
	self.drawing = self.crossesSticks and SnareTransition.HasSticks(p)
	self.heldPose = self.drawing and p or self.fromPose
	self.stroke:Reset()

	if p2 then
		self.fromPose = p
		self.angle = p == "DrumUp" and 1.3264502315156905 or 0
		self.fromAngle = self.angle

		for k in self.arms do
			local armFrames = self.armFrames
			armFrames[k] = poseArm(self, p, k, self.angle) -- inferred equivalent call
		end
	end
end

function TenorMotion:Hit(p, p2)
	if not self.destroyed and playing(self.pose) and not (self.elapsed < self.duration) then -- inferred equivalent call
		return self.stroke:Hit(p, p2)
	end
end

local function handFrame(data, k, cframe2, p)
	local pointToWorldSpace = cframe2:PointToWorldSpace(Vector3.new(0, -0.85, 0))
	local _, v7 = data.stroke:Sample(k)

	if not playing(data.pose) and playing(data.fromPose) and data.fromTips then -- inferred equivalent call
		v7 = data.fromTips[k]
	end

	local lerped = (pointToWorldSpace + Vector3.new(0, -1, -0.07)):Lerp(v7, p)
	return CFrame.lookAt(pointToWorldSpace, lerped, Vector3.new(0, 1, 0))
end

local function attachStick(state, state2, p, part, cframe2)
	local objectSpace = cframe2:ToObjectSpace(p)
	local v7 = state2.lastRelative ~= objectSpace
	state2.lastRelative = objectSpace

	for _, part2 in state2.parts do
		if v7 then
			part2.targetC0 = objectSpace * part2.cf
		end

		if part2.weld.C0 ~= part2.targetC0 then
			part2.weld.C0 = part2.targetC0
		end

		if part2.weld.Part0 ~= part then
			part2.weld.Part0 = part
		end

		if part2.part.Transparency ~= part2.transparency then
			part2.part.Transparency = part2.transparency
		end

		if state.preview then
			part2.part.CFrame = state.torso.CFrame * p * part2.cf
		end
	end
end

function TenorMotion:Step(p)
	if self.destroyed or not (self.torso.Parent and self.instrument.Parent) then
		return
	end

	removeHandGrip(self) -- inferred equivalent call
	local v7 = math.max(0, p)
	self.clock += v7
	self.stroke:Step(v7)
	self.elapsed = math.min(self.duration, self.elapsed + v7)
	local v8 = self.duration > 0 and self.elapsed / self.duration or 1
	local v9 = smooth(v8) -- inferred equivalent call
	local v10 = self.crossesSticks and v8 < 1
	local v11 = nil
	local v12 = nil
	local v13 = nil
	local v14 = SnareTransition.FoldAndSticks - SnareTransition.Sticks

	if v10 then
		if self.drawing then
			local v15 = self.fromPose == "DrumUp" and v14 or 0

			if v15 > 0 then
				v12 = self.elapsed < v15
			else
				v12 = false
			end

			v11 = math.clamp((self.elapsed - v15) / SnareTransition.Sticks, 0, 1)
			local angle

			if v15 > 0 then
				angle = self.fromAngle * (1 - smooth(self.elapsed / v15)) or 0 -- inferred equivalent call
			else
				angle = 0
			end

			self.angle = angle
		else
			v11 = 1 - math.clamp(self.elapsed / SnareTransition.Sticks, 0, 1)

			if self.pose == "DrumUp" then
				v13 = self.elapsed > SnareTransition.Sticks
			else
				v13 = false
			end

			local angle

			if v13 then
				angle = 1.3264502315156905 * smooth((self.elapsed - SnareTransition.Sticks) / v14) or 0 -- inferred equivalent call
			else
				angle = 0
			end

			self.angle = angle
		end
	else
		local v15 = self.pose == "DrumUp" and 1.3264502315156905 or 0
		self.angle = (self.fromAngle or v15) + (v15 - (self.fromAngle or v15)) * v9
	end

	for k, motor in self.motors do
		local v15 = poseArm(self, self.pose, k, self.angle) -- inferred equivalent call

		if v10 then
			if v12 then
				local v16 = smooth(self.elapsed / v14) -- inferred equivalent call
				local armFrames = self.armFrames
				local v17 = armSupport(k, self.angle) -- inferred equivalent call
				armFrames[k] = v17:Lerp(armDown(k), smooth((v16 - 0.65) / 0.35)) -- inferred equivalent call
			elseif v13 then
				local armFrames = self.armFrames
				armFrames[k] = armDown(k):Lerp(
					armSupport(k, self.angle), -- inferred equivalent call
					smooth((self.elapsed - SnareTransition.Sticks) / v14 * 3) -- inferred equivalent call
				)
			else
				self.armFrames[k] = drawArm(self, k, v11, self.heldPose)
			end
		elseif self.pose == "DrumUp" and v8 < 1 then
			local armFrames = self.armFrames
			armFrames[k] = self.fromArms[k]:Lerp(armSupport(k, self.angle), smooth(v8 / 0.25)) -- inferred equivalent call
		elseif (self.fromAngle or 0) > 0.01 and v8 < 1 then
			local armFrames = self.armFrames
			armFrames[k] = armSupport(k, self.angle):Lerp(v15, smooth((v8 - 0.65) / 0.35)) -- inferred equivalent call
		else
			local armFrames = self.armFrames
			local v16

			if self.fromArms then
				v16 = self.fromArms[k] or v15
			else
				v16 = v15
			end

			armFrames[k] = v16:Lerp(v15, v9)
		end

		local v16 = self.armFrames[k]

		if playing(self.pose) and v8 >= 1 then -- inferred equivalent call
			v16 = armReady(self, k)
			self.armFrames[k] = v16
		end

		local v17

		if playing(self.pose) then -- inferred equivalent call
			local _, _, _, v18 = self.stroke:Sample(k)
			v17 = Vector3.new(-k * 0.12, 0, -0.1) * (v18 or 0)
		else
			v17 = Vector3.new(0, 0, 0)
		end

		local v18 = self.fromArmOffsets and self.fromArmOffsets[k] or Vector3.new(0, 0, 0)
		local v19 = v18:Lerp(v17, v9)

		if v10 and not self.drawing then
			v19 = v18 * smooth((v11 - 0.58) / 0.42) -- inferred equivalent call
		end

		self.armOffsets[k] = v19
		local v20 = CFrame.new(v19) * v16
		self.renderArmFrames[k] = v20
		local c0 = v20 * motor.C1

		if motor.C0 ~= c0 then
			motor.C0 = c0
		end

		if motor.Transform ~= CFrame.identity then
			motor.Transform = CFrame.identity
		end

		if self.preview then
			self.arms[k].CFrame = self.torso.CFrame * v20
		end
	end

	local tenorCarrierMount = self.handle:FindFirstChild("TenorCarrierMount")
	local c0 = tenorCarrierMount and tenorCarrierMount.C0 or v

	if self.preview then
		self.handle.CFrame = self.torso.CFrame * c0
	end

	if self.preview or self.lastAppliedAngle ~= self.angle then
		local v15 = c0:Inverse() * tilt(self.angle) * c0 -- inferred equivalent call

		for _, drumWeld in self.drumWelds do
			if drumWeld.weld.Parent then
				drumWeld.weld.C0 = v15 * drumWeld.base
			end
		end

		self.lastAppliedAngle = self.angle
	end

	for _, bag in self.bags do
		local v15 = tilt(self.angle) * bag.cf -- inferred equivalent call
		local c0_2 = c0:Inverse() * v15

		if bag.weld.C0 ~= c0_2 then
			bag.weld.C0 = c0_2
		end

		if self.preview then
			bag.part.CFrame = self.torso.CFrame * v15
		end
	end

	if self.preview then
		for _, weld in self.handle:GetChildren() do
			if weld:IsA("Weld") and weld.Part0 == self.handle and weld.Part1 then
				weld.Part1.CFrame = self.handle.CFrame * weld.C0 * weld.C1:Inverse()
			end
		end
	end

	if self.locomotion then
		self.locomotion:Step(v7, self.pose)
	end

	for k, stick in self.sticks do
		local v15, v16, v17

		if v10 then
			if v11 <= 0.2 then
				v15 = storedFrame(self, k, self.angle, false) -- inferred equivalent call
				v16 = self.handle
				v17 = c0
			else
				v16 = self.arms[k]
				v17 = self.renderArmFrames[k]
				local v18 = smooth((v11 - 0.58) / 0.42) -- inferred equivalent call
				local v19 = handFrame(self, k, self.armFrames[k], playing(self.heldPose) and 1 or 0) -- inferred equivalent call
				v15 = carryFrame(v19.Position):Lerp(v19, v18) -- inferred equivalent call
			end
		elseif SnareTransition.HasSticks(self.pose) then
			v16 = self.arms[k]
			v17 = self.renderArmFrames[k]
			local v18 = playing(self.fromPose) and 1 or 0 -- inferred equivalent call
			local v19 = playing(self.pose) and 1 or 0 -- inferred equivalent call
			local v20 = self.crossesSticks and v19 or v18 + (v19 - v18) * v9
			v15 = handFrame(self, k, self.armFrames[k], v20)
		else
			v15 = storedFrame(self, k, self.angle, false) -- inferred equivalent call
			v16 = self.handle
			v17 = c0
		end

		attachStick(self, stick, v15, v16, v17)
		attachStick(self, self.spareSticks[k], storedFrame(self, k, self.angle, true), self.handle, c0) -- inferred equivalent call
	end
end

function TenorMotion:Destroy()
	if self.destroyed then
		return
	end

	self.destroyed = true

	if self.locomotion then
		self.locomotion:Destroy()
	end

	for k, motor in self.motors do
		if not motor.Parent then
			continue
		end

		motor.C0 = self.baseC0[k]
		motor.Transform = CFrame.identity
		motor:SetAttribute("TenorBaseC0", nil)
	end

	for _, drumWeld in self.drumWelds do
		if not drumWeld.weld.Parent then
			continue
		end

		drumWeld.weld.C0 = drumWeld.base
		drumWeld.weld:SetAttribute("TenorBaseC0", nil)
	end

	for _, stick in self.sticks do
		stick.model:Destroy()
	end

	for _, spareStick in self.spareSticks do
		spareStick.model:Destroy()
	end

	for _, bag in self.bags do
		bag.part:Destroy()
	end
end

return TenorMotion