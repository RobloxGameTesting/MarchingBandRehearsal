local SnareMotion = {}
SnareMotion.__index = SnareMotion

local SnareMotionAssets = script.Parent:WaitForChild("SnareMotionAssets")
local SnareLocomotion = require(script.Parent:WaitForChild("SnareLocomotion"))
local SnareTransition = require(script.Parent:WaitForChild("SnareTransition"))
local Normal = SnareTransition.Normal

local cframe = CFrame.new(0, -0.9, -1.25)
local cframe2 = CFrame.new(
	-0.0918263197,
	-1.0979869366,
	-1.1753925085,
	-0.9222214222,
	-0.0000267228,
	0.3866622448,
	-0.0025120534,
	0.9999793172,
	-0.005922345,
	-0.386654079,
	-0.0064330297,
	-0.9222023487
)

local v = {
	DrumUp = true,
	DrumDown = true,
	SticksOut = true,
	Ready = true,
	OpenStance = true
}

local function playingPose(p): boolean -- 10 equivalent calls inferred from this helper
	return p == "Ready" or p == "OpenStance"
end

local function smooth(value) -- 13 equivalent calls inferred from this helper
	local v2 = math.clamp(value, 0, 1)
	return v2 * v2 * (3 - 2 * v2)
end

local inverse = cframe:Inverse()
local v2 = nil
local v3 = nil
local function tilt(p) -- 10 equivalent calls inferred from this helper
	if v2 ~= p then
		v3 = cframe * CFrame.Angles(p, 0, 0) * inverse
		v2 = p
	end

	return v3
end

local function armAt(p, p2, p3) -- 14 equivalent calls inferred from this helper
	local v4 = p3 or Vector3.new(p * 1.5, 0.5, 0)
	local unit = (v4 - p2).Unit
	local unit2 = (Vector3.new(1, 0, 0) - unit * unit:Dot(Vector3.new(1, 0, 0))).Unit
	return CFrame.fromMatrix(v4 - unit, unit2, unit, unit2:Cross(unit))
end

local v4 = {}
local function armDown(p) -- 4 equivalent calls inferred from this helper
	if v4[p] then
		return v4[p]
	end

	local v5 = CFrame.new(0, 0.4, 0) * armAt(p, Vector3.new(p * 1.55, -1.5, -0.12)) -- inferred equivalent call
	v4[p] = v5
	return v5
end

local function armSupport(p, p2)
	return armAt(p, tilt(p2):PointToWorldSpace((Vector3.new(p * 0.91, -0.94, -2.18)))) -- inferred equivalent call
end

local v5 = {}
local function armReady(p) -- 1 equivalent call inferred from this helper
	if v5[p] then
		return v5[p]
	end

	local selected

	if p == -1 then
		local unit = (Vector3.new(-0.23000002, -0.33999997, 1.9300001)).Unit
		local unit2 = (Vector3.new(1, 0, 0) - unit * unit:Dot(Vector3.new(1, 0, 0))).Unit
		selected = CFrame.fromMatrix(Vector3.new(-1.65, -0.9, -0.05) - unit, unit2, unit, unit2:Cross(unit)) * CFrame.Angles(0, -1.8325957145940461, 0)
	else
		selected = armAt(p, Vector3.new(0.95, -0.65, -1.3)) -- inferred equivalent call
	end

	v5[p] = selected
	return selected
end

local function existingBagFrame(instance, handle)
	local meshes7 = instance:FindFirstChild("Meshes/7", true)
	local snareCarrierMount = handle:FindFirstChild("SnareCarrierMount")
	local c0 = snareCarrierMount and snareCarrierMount.C0 or cframe2

	if not (meshes7 and meshes7:IsA("BasePart")) then
		return
			CFrame.new(0.864, -1.516, -1.902) * CFrame.Angles(0, -2.839650692994774, 0),
			Vector3.new(0.231, 1.44, 0.372)
	end

	for _, weld in handle:GetChildren() do
		if weld:IsA("Weld") and weld.Part0 == handle and weld.Part1 == meshes7 then
			return c0 * (weld:GetAttribute("SnareBaseC0") or weld.C0) * weld.C1:Inverse(), meshes7.Size
		end
	end

	return c0 * handle.CFrame:ToObjectSpace(meshes7.CFrame), meshes7.Size
end

local function armForGrip(p, p2) -- 1 equivalent call inferred from this helper
	local unit = (Vector3.new(p * 1.5, 0.5, 0) - p2).Unit
	local unit2 = (Vector3.new(1, 0, 0) - unit * unit:Dot(Vector3.new(1, 0, 0))).Unit
	return CFrame.fromMatrix(p2 + unit * 0.85, unit2, unit, unit2:Cross(unit))
end

local function carryFrame(p, p2) -- 3 equivalent calls inferred from this helper
	return CFrame.lookAt(p2, p2 - p.bagUp, p.bagRadial)
end

local function bagStickFrame(state, k, angle) -- 2 equivalent calls inferred from this helper
	return tilt(angle) * carryFrame(state, state.bagGrip + state.bagTangent * (k * 0.06)) -- inferred equivalent call
end

local function drawArm(state, k, p, heldPose)
	local v6 = armDown(k) -- inferred equivalent call
	local v7

	if k == 1 then
		local bagGrip = state.bagGrip
		local unit = (Vector3.new(1.5, 0.5, 0) - bagGrip).Unit
		local unit2 = (Vector3.new(1, 0, 0) - unit * unit:Dot(Vector3.new(1, 0, 0))).Unit
		v7 = CFrame.fromMatrix(bagGrip + unit * 0.85, unit2, unit, unit2:Cross(unit)) or v6
	else
		v7 = v6
	end

	local v8

	if k == 1 then
		local v9 = state.bagGrip + Vector3.new(0, 1.45, 0)
		local unit = (Vector3.new(1.5, 0.5, 0) - v9).Unit
		local unit2 = (Vector3.new(1, 0, 0) - unit * unit:Dot(Vector3.new(1, 0, 0))).Unit
		v8 = CFrame.fromMatrix(v9 + unit * 0.85, unit2, unit, unit2:Cross(unit)) or v6
	else
		v8 = v6
	end

	local v9 = armForGrip( -- inferred equivalent call
		k,
		Vector3.new(0.22, 0.65, -1.8) + (k == -1 and -state.bagTangent * 0.12 - Vector3.new(0, 0.9, 0) or Vector3.new(0, 0, 0))
	)
	local v10

	if playingPose(heldPose) then -- inferred equivalent call
		local v11

		if v5[k] then
			v11 = v5[k]
		else
			if k == -1 then
				local unit = (Vector3.new(-0.23000002, -0.33999997, 1.9300001)).Unit
				local unit2 = (Vector3.new(1, 0, 0) - unit * unit:Dot(Vector3.new(1, 0, 0))).Unit
				v11 = CFrame.fromMatrix(Vector3.new(-1.65, -0.9, -0.05) - unit, unit2, unit, unit2:Cross(unit)) * CFrame.Angles(0, -1.8325957145940461, 0)
			else
				v11 = armAt(k, Vector3.new(0.95, -0.65, -1.3)) -- inferred equivalent call
			end

			v5[k] = v11
		end

		v10 = v11 or v6
	else
		v10 = v6
	end

	if p < 0.2 then
		return v6:Lerp(v7, smooth(p / 0.2)) -- inferred equivalent call
	end

	if p < 0.45 then
		return v7:Lerp(v8, smooth((p - 0.2) / 0.25)) -- inferred equivalent call
	end

	if p < 0.7 then
		return v8:Lerp(v9, smooth((p - 0.45) / 0.25)) -- inferred equivalent call
	end

	return v9:Lerp(v10, smooth((p - 0.7) / 0.3)) -- inferred equivalent call
end

local function poseArm(p, p2, p3)
	if p == "DrumUp" then
		return armSupport(p2, p3)
	end

	if playingPose(p) then -- inferred equivalent call
		return armReady(p2) -- inferred equivalent call
	end

	return armDown(p2) -- inferred equivalent call
end

local function stroke(p, p2)
	local hit = p.hits[p2]

	if not hit then
		return nil
	end

	local v6 = p.clock - hit.start - hit.delay
	local v7 = hit.kind == "buzz" and 0.34 or 0.2

	if v7 < v6 then
		p.hits[p2] = nil
		return nil
	end

	if v6 < 0 then
		return nil
	end

	local v8

	if hit.kind == "buzz" then
		v8 = math.abs((math.sin(v6 * 3.141592653589793 * 26))) * (1 - v6 / v7)
	else
		v8 = v6 < 0.035 and 1 - v6 / 0.035
			or math.sin(math.clamp((v6 - 0.035) / (v7 - 0.035), 0, 1) * 3.141592653589793)
	end

	return hit, v8
end

local function makeStick(childName, parent, part)
	local clone = SnareMotionAssets:WaitForChild(childName):Clone()
	clone.Name = "Snare" .. childName
	clone:SetAttribute("SnareMotionOwned", true)
	local parts = {}

	for _, part2 in clone:GetDescendants() do
		if not part2:IsA("BasePart") then
			continue
		end

		local cframe3 = part2.CFrame
		local snareStickAttachment = Instance.new("Weld")
		snareStickAttachment.Name = "SnareStickAttachment"
		snareStickAttachment.Part0 = part
		snareStickAttachment.Part1 = part2
		snareStickAttachment.C0 = cframe3
		snareStickAttachment.C1 = CFrame.identity
		snareStickAttachment.Parent = part2
		parts[#parts + 1] = {
			part = part2,
			cf = cframe3,
			transparency = part2.Transparency,
			weld = snareStickAttachment
		}
		part2.CFrame = part.CFrame * cframe3
		part2.Transparency = 1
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

local function removeSnareGrip(p) -- 2 equivalent calls inferred from this helper
	local rightGrip = p.arms[1]:FindFirstChild("RightGrip")

	if
		rightGrip
		and rightGrip:IsA("JointInstance")
		and (rightGrip.Part0 == p.handle or rightGrip.Part1 == p.handle)
	then
		rightGrip:Destroy()
	end
end

function SnareMotion.Create(instance, instance2)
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
		elapsed = Normal,
		angle = 1.361356816555577,
		armFrames = {},
		renderArmFrames = {},
		visibleSticks = 0,
		hits = {},
		nextHand = 1,
		clock = 0,
		duration = 0,
		destroyed = false,
		preview = instance:FindFirstAncestorOfClass("WorldModel") ~= nil
	}, SnareMotion)

	for k, motor in object.motors do
		object.baseC0[k] = motor:GetAttribute("SnareBaseC0") or motor.C0
		motor:SetAttribute("SnareBaseC0", object.baseC0[k])
		local armFrames = object.armFrames
		local pointToWorldSpace, v6 = tilt(1.361356816555577):PointToWorldSpace((Vector3.new(k * 0.91, -0.94, -2.18))) -- inferred equivalent call

		armFrames[k] = armAt(k, pointToWorldSpace, v6) -- inferred equivalent call
	end

	for _, weld in handle:GetChildren() do
		if not (weld:IsA("Weld") and weld.Part0 == handle and weld.Part1) then
			continue
		end

		local snareBaseC0 = weld:GetAttribute("SnareBaseC0") or weld.C0
		local position = snareBaseC0.Position

		if not (position.Y < -0.25 or position.Z > 0.35 and position.Y < 0.4) then
			continue
		end

		weld:SetAttribute("SnareBaseC0", snareBaseC0)
		object.drumWelds[#object.drumWelds + 1] = { weld = weld, base = snareBaseC0 }
	end

	removeSnareGrip(object) -- inferred equivalent call
	object.sticks = {
		[-1] = makeStick("LeftStick", instance2, leftArm),
		[1] = makeStick("RightStick", instance2, rightArm)
	}
	local cframe3, v6 = existingBagFrame(instance2, handle)
	object.bagGrip = cframe3:PointToWorldSpace((Vector3.new(0, v6.Y * 0.5 - 0.02, 0)))
	object.bagUp = cframe3.UpVector.Unit
	object.bagRadial = -cframe3.RightVector.Unit
	object.bagTangent = cframe3.ZVector.Unit
	object.locomotion = SnareLocomotion.Create(instance, object.preview)
	return object
end

function SnareMotion:SetPose(p, p2, value)
	if not v[p] or self.destroyed or p == self.pose and not p2 then
		return
	end

	if playingPose(p) and playingPose(self.pose) and not p2 then -- inferred equivalent call
		self.pose = p
		return
	end

	self.fromPose = self.pose
	self.fromAngle = self.angle
	self.fromArms = { [-1] = self.armFrames[-1], [1] = self.armFrames[1] }
	self.pose = p
	self.duration = p2 and 0 or SnareTransition.GetDuration(self.fromPose, p)
	self.elapsed = p2 and 0
		or math.clamp(type(value) == "number" and workspace:GetServerTimeNow() - value or 0, 0, self.duration)
	self.crossesSticks = not p2 and SnareTransition.HasSticks(self.fromPose) ~= SnareTransition.HasSticks(p)
	self.drawing = self.crossesSticks and SnareTransition.HasSticks(p)
	self.heldPose = self.drawing and p or self.fromPose
	self.hits = {}

	if p2 then
		self.fromPose = p
		self.angle = p == "DrumUp" and 1.361356816555577 or 0
		self.fromAngle = self.angle

		for k in self.arms do
			local armFrames = self.armFrames
			local angle = self.angle
			local v6

			if p == "DrumUp" then
				local pointToWorldSpace, v7 = tilt(angle):PointToWorldSpace((Vector3.new(k * 0.91, -0.94, -2.18))) -- inferred equivalent call
				v6 = armAt(k, pointToWorldSpace, v7) -- inferred equivalent call
			elseif playingPose(p) then -- inferred equivalent call
				if v5[k] then
					v6 = v5[k]
				else
					if k == -1 then
						local unit = (Vector3.new(-0.23000002, -0.33999997, 1.9300001)).Unit
						local unit2 = (Vector3.new(1, 0, 0) - unit * unit:Dot(Vector3.new(1, 0, 0))).Unit
						v6 = CFrame.fromMatrix(Vector3.new(-1.65, -0.9, -0.05) - unit, unit2, unit, unit2:Cross(unit)) * CFrame.Angles(0, -1.8325957145940461, 0)
					else
						v6 = armAt(k, Vector3.new(0.95, -0.65, -1.3)) -- inferred equivalent call
					end

					v5[k] = v6
				end
			elseif v4[k] then
				v6 = v4[k]
			else
				v6 = CFrame.new(0, 0.4, 0) * armAt(k, Vector3.new(k * 1.55, -1.5, -0.12)) -- inferred equivalent call
				v4[k] = v6
			end

			armFrames[k] = v6
		end
	end
end

function SnareMotion:Hit(kind)
	if not self.destroyed and playingPose(self.pose) then -- inferred equivalent call
		local v6

		if kind == "snareleft" then
			v6 = -1
		elseif kind == "snarehit" then
			v6 = 1
		else
			v6 = self.nextHand
			self.nextHand = -v6
		end

		if kind == "buzz" then
			self.hits[-1] = { start = self.clock, kind = "buzz", delay = 0 }
			self.hits[1] = { start = self.clock, kind = "buzz", delay = 0.025 }
		else
			if kind ~= "stickshot" then
				self.hits[v6] = { start = self.clock, kind = kind, delay = 0 }

				return
			end

			self.hits[-1] = { start = self.clock, kind = "stickshot", delay = 0 }
			self.hits[1] = { start = self.clock, kind = "rimshot", delay = 0.025 }
		end
	end
end

local function handStickFrame(state, k, cframe3, p, p2, p3)
	local v6 = k == -1 and Vector3.new(-0.1, -0.76, 0.18) or Vector3.new(0, -0.85, 0)
	local v7 = cframe3:PointToWorldSpace((Vector3.new(0, -0.85, 0)):Lerp(v6, p)) + (p2 or Vector3.new(0, 0, 0))
	local v8 = (v7 + Vector3.new(0, -1.2, -0.12) + Vector3.new(k * 0.03, 0, 0)):Lerp(
		k == -1 and Vector3.new(-0.02, -0.59, -2.3) or Vector3.new(0.12, -0.59, -2.4),
		p
	)
	local v9, v10 = stroke(state, k)

	if p3 and v9 and p > 0.9 then
		local v11 = v9.kind == "rimshot" and -0.77 or -0.75
		local vector3 = Vector3.new(v8.X, v11 + v10 * (v9.kind == "rimshot" and 0.6 or 0.4), v8.Z)
		v8 = v9.kind == "stickshot" and Vector3.new(-0.2, -0.71, -2) or vector3
	end

	if k == -1 and p > 0 then
		local vector3 = Vector3.new(v8.X - v7.X, 0, v8.Z - v7.Z)

		if vector3.Magnitude > 0.001 then
			local v11 = math.clamp(v8.Y - v7.Y, -1.25, 1.25)
			v8 = v8:Lerp(v7 + vector3.Unit * math.sqrt(1.6848040000000002 - v11 ^ 2) + Vector3.new(0, v11, 0), p)
		end
	end

	return CFrame.lookAt(v7, v8, Vector3.new(0, 1, 0))
end

function SnareMotion:Step(p)
	if self.destroyed or not (self.torso.Parent and self.instrument.Parent) then
		return
	end

	removeSnareGrip(self) -- inferred equivalent call
	self.clock += math.max(0, p)
	self.elapsed = math.min(self.duration, self.elapsed + math.max(0, p))
	local v6 = self.duration > 0 and self.elapsed / self.duration or 1
	local v7 = smooth(v6) -- inferred equivalent call
	local v8 = self.crossesSticks and v6 < 1
	local v9 = nil
	local v10 = nil
	local v11 = nil
	local v12 = SnareTransition.FoldAndSticks - SnareTransition.Sticks

	if v8 then
		if self.drawing then
			local v13 = self.fromPose == "DrumUp" and v12 or 0

			if v13 > 0 then
				v10 = self.elapsed < v13
			else
				v10 = false
			end

			v9 = math.clamp((self.elapsed - v13) / SnareTransition.Sticks, 0, 1)
			local angle

			if v13 > 0 then
				angle = self.fromAngle * (1 - smooth(self.elapsed / v13)) or 0 -- inferred equivalent call
			else
				angle = 0
			end

			self.angle = angle
		else
			v9 = 1 - math.clamp(self.elapsed / SnareTransition.Sticks, 0, 1)

			if self.pose == "DrumUp" then
				v11 = self.elapsed > SnareTransition.Sticks
			else
				v11 = false
			end

			local angle

			if v11 then
				angle = 1.361356816555577 * smooth((self.elapsed - SnareTransition.Sticks) / v12) or 0 -- inferred equivalent call
			else
				angle = 0
			end

			self.angle = angle
		end
	else
		local v13 = self.pose == "DrumUp" and 1.361356816555577 or 0
		self.angle = (self.fromAngle or v13) + (v13 - (self.fromAngle or v13)) * v7
	end

	for k, motor in self.motors do
		local pose = self.pose
		local angle = self.angle
		local v13

		if pose == "DrumUp" then
			local pointToWorldSpace, v14 = tilt(angle):PointToWorldSpace((Vector3.new(k * 0.91, -0.94, -2.18))) -- inferred equivalent call
			v13 = armAt(k, pointToWorldSpace, v14) -- inferred equivalent call
		elseif playingPose(pose) then -- inferred equivalent call
			if v5[k] then
				v13 = v5[k]
			else
				if k == -1 then
					local unit = (Vector3.new(-0.23000002, -0.33999997, 1.9300001)).Unit
					local unit2 = (Vector3.new(1, 0, 0) - unit * unit:Dot(Vector3.new(1, 0, 0))).Unit
					v13 = CFrame.fromMatrix(Vector3.new(-1.65, -0.9, -0.05) - unit, unit2, unit, unit2:Cross(unit)) * CFrame.Angles(0, -1.8325957145940461, 0)
				else
					v13 = armAt(k, Vector3.new(0.95, -0.65, -1.3)) -- inferred equivalent call
				end

				v5[k] = v13
			end
		elseif v4[k] then
			v13 = v4[k]
		else
			v13 = CFrame.new(0, 0.4, 0) * armAt(k, Vector3.new(k * 1.55, -1.5, -0.12)) -- inferred equivalent call
			v4[k] = v13
		end

		if v8 then
			if v10 then
				local v14 = smooth(self.elapsed / v12) -- inferred equivalent call
				local armFrames = self.armFrames
				local pointToWorldSpace, v15 = tilt(self.angle):PointToWorldSpace((Vector3.new(k * 0.91, -0.94, -2.18))) -- inferred equivalent call
				armFrames[k] = armAt(k, pointToWorldSpace, v15):Lerp(armDown(k), smooth((v14 - 0.65) / 0.35)) -- inferred equivalent call
			elseif v11 then
				local armFrames = self.armFrames
				local v14 = armDown(k) -- inferred equivalent call
				local pointToWorldSpace, v15 = tilt(self.angle):PointToWorldSpace((Vector3.new(k * 0.91, -0.94, -2.18))) -- inferred equivalent call
				armFrames[k] = v14:Lerp(
					armAt(k, pointToWorldSpace, v15), -- inferred equivalent call
					smooth((self.elapsed - SnareTransition.Sticks) / v12 * 3) -- inferred equivalent call
				)
			else
				self.armFrames[k] = drawArm(self, k, v9, self.heldPose)
			end
		elseif self.pose == "DrumUp" and v6 < 1 then
			local armFrames = self.armFrames
			local fromArm = self.fromArms[k]
			local pointToWorldSpace, v14 = tilt(self.angle):PointToWorldSpace((Vector3.new(k * 0.91, -0.94, -2.18))) -- inferred equivalent call
			armFrames[k] = fromArm:Lerp(armAt(k, pointToWorldSpace, v14), smooth(v6 / 0.25)) -- inferred equivalent call
		elseif (self.fromAngle or 0) > 0.01 and v6 < 1 then
			local armFrames = self.armFrames
			local pointToWorldSpace, v14 = tilt(self.angle):PointToWorldSpace((Vector3.new(k * 0.91, -0.94, -2.18))) -- inferred equivalent call
			armFrames[k] = armAt(k, pointToWorldSpace, v14):Lerp(v13, smooth((v6 - 0.65) / 0.35)) -- inferred equivalent call
		else
			local armFrames = self.armFrames
			local v14

			if self.fromArms then
				v14 = self.fromArms[k] or v13
			else
				v14 = v13
			end

			armFrames[k] = v14:Lerp(v13, v7)
		end

		local v14 = self.armFrames[k]

		if playingPose(self.pose) and v6 >= 1 then -- inferred equivalent call
			local v15, v16 = stroke(self, k)

			if v15 then
				local v17 = k == -1 and -0.13962634015954636 * v16 or 0
				v14 = CFrame.new(0, v16 * 0.05, -v16 * 0.02) * v14 * CFrame.Angles(0, v17, 0)
			end
		end

		self.renderArmFrames[k] = v14
		local c0 = v14 * motor.C1

		if motor.C0 ~= c0 then
			motor.C0 = c0
		end

		if motor.Transform ~= CFrame.identity then
			motor.Transform = CFrame.identity
		end

		if self.preview then
			self.arms[k].CFrame = self.torso.CFrame * v14
		end
	end

	local snareCarrierMount = self.handle:FindFirstChild("SnareCarrierMount")
	local c0 = snareCarrierMount and snareCarrierMount.C0 or cframe2

	if self.preview then
		self.handle.CFrame = self.torso.CFrame * c0
	end

	if self.preview or self.lastAppliedAngle ~= self.angle then
		local v13 = c0:Inverse() * tilt(self.angle) * c0 -- inferred equivalent call

		for _, drumWeld in self.drumWelds do
			if drumWeld.weld.Parent then
				drumWeld.weld.C0 = v13 * drumWeld.base
			end
		end

		self.lastAppliedAngle = self.angle
	end

	if self.preview then
		for _, weld in self.handle:GetChildren() do
			if weld:IsA("Weld") and weld.Part0 == self.handle and weld.Part1 then
				weld.Part1.CFrame = self.handle.CFrame * weld.C0 * weld.C1:Inverse()
			end
		end
	end

	if self.locomotion then
		self.locomotion:Step(p, self.pose)
	end

	for k, stick in self.sticks do
		local v13, part2, cframe3

		if v8 then
			if v9 <= 0.2 then
				v13 = bagStickFrame(self, k, self.angle) -- inferred equivalent call
				part2 = self.handle
				cframe3 = c0
			elseif v9 <= 0.7 then
				v13 = carryFrame( -- inferred equivalent call
					self,
					self.renderArmFrames[1]:PointToWorldSpace(Vector3.new(0, -0.85, 0)) + self.bagTangent * (k * 0.06)
				)

				part2 = self.arms[1]
				cframe3 = self.renderArmFrames[1]
			else
				local v14 = smooth((v9 - 0.7) / 0.3) -- inferred equivalent call
				part2 = self.arms[k]
				cframe3 = self.renderArmFrames[k]
				local heldPose = self.heldPose
				local v15 = handStickFrame(
					self,
					k,
					cframe3,
					(heldPose == "Ready" or heldPose == "OpenStance") and v14 or 0,
					(self.bagTangent * 0.06 + (k == -1 and Vector3.new(0, 0.9, 0) or Vector3.new(0, 0, 0))) * (1 - v14),
					false
				)
				v13 = carryFrame(self, v15.Position):Lerp(v15, v14) -- inferred equivalent call
			end
		elseif SnareTransition.HasSticks(self.pose) then
			part2 = self.arms[k]
			cframe3 = self.renderArmFrames[k]
			local v14 = playingPose(self.fromPose) and 1 or 0 -- inferred equivalent call
			local v15 = playingPose(self.pose) and 1 or 0 -- inferred equivalent call
			v13 = handStickFrame(self, k, cframe3, self.crossesSticks and v15 or v14 + (v15 - v14) * v7, nil, v6 >= 1)
		else
			v13 = bagStickFrame(self, k, self.angle) -- inferred equivalent call
			part2 = self.handle
			cframe3 = c0
		end

		local objectSpace = cframe3:ToObjectSpace(v13)
		local v14 = stick.lastRelative ~= objectSpace
		stick.lastRelative = objectSpace

		for _, part in stick.parts do
			if v14 then
				part.targetC0 = objectSpace * part.cf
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
				part.part.CFrame = self.torso.CFrame * v13 * part.cf
			end
		end
	end
end

function SnareMotion:Destroy()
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
		motor:SetAttribute("SnareBaseC0", nil)
	end

	for _, drumWeld in self.drumWelds do
		if not drumWeld.weld.Parent then
			continue
		end

		drumWeld.weld.C0 = drumWeld.base
		drumWeld.weld:SetAttribute("SnareBaseC0", nil)
	end

	for _, stick in self.sticks do
		stick.model:Destroy()
	end
end

return SnareMotion