local CymbalMotion = {}
CymbalMotion.__index = CymbalMotion

local CymbalTransition = require(script.Parent:WaitForChild("CymbalTransition"))
local CymbalLocomotion = require(script.Parent:WaitForChild("CymbalLocomotion"))
local v = { -1, 1 }
local v2 = { DrumUp = true, DrumDown = true, Ready = true, OpenStance = true }

local identity = CFrame.identity
local v3 = { [-1] = Vector3.new(-1.46, 0.54, 0.02), [1] = Vector3.new(1.46, 0.54, 0.02) }

local function smooth(value) -- 2 equivalent calls inferred from this helper
	local v4 = math.clamp(value, 0, 1)
	return v4 * v4 * (3 - 2 * v4)
end

local function unitOr(p, unit) -- 3 equivalent calls inferred from this helper
	return p.Magnitude > 0.00001 and p.Unit or unit
end

local function plateFrame(p, p2, value)
	local vector = unitOr(p2, Vector3.new(1, 0, 0)) -- inferred equivalent call
	local v4 = Vector3.new(0, 1, 0) - vector * (Vector3.new(0, 1, 0)):Dot(vector)

	if v4.Magnitude < 0.01 then
		v4 = Vector3.new(0, 0, 1) - vector * (Vector3.new(0, 0, 1)):Dot(vector)
	end

	local unit = v4.Unit
	return CFrame.fromMatrix(p, vector, unit, vector:Cross(unit)) * CFrame.Angles(math.rad(value or 0), 0, 0)
end

local function state(p, p2, p3, p4, p5, p6)
	return {
		plates = { [-1] = plateFrame(p, p2, p5), [1] = plateFrame(p3, p4, p6) },
		elbows = { [-1] = v3[-1], [1] = v3[1] }
	}
end

local function lowElbows(p) -- 3 equivalent calls inferred from this helper
	p.elbows = {
		[-1] = Vector3.new(-1.65, 0.12, -0.35),
		[1] = Vector3.new(1.65, 0.12, -0.35)
	}
	return p
end

local unit = (Vector3.new(0.75, 0.65, 0)).Unit
local vector3 = Vector3.new(-unit.Y, unit.X, 0)
local function portPair(p, p2, value, p3)
	local v4 = math.rad(value or 0)
	local v5 = unit * math.cos(v4)
	local v6 = vector3 * math.sin(v4)
	return lowElbows(state(p - unit * p2, -v5 + v6, p + unit * p2 + (p3 or Vector3.new(0, 0, 0)), v5 + v6, -20, 20)) -- inferred equivalent call
end

local v4 = {
	DrumUp = state(
		Vector3.new(-0.66, 0.02, -1.67),
		Vector3.new(-0.94, 0.1, 0.32),
		Vector3.new(0.66, 0.1, -1.67),
		Vector3.new(0.94, -0.1, 0.32),
		-12,
		12
	),
	DrumDown = state(
		Vector3.new(-1.48, -1.26, -0.12),
		Vector3.new(-0.98, 0.04, 0.18),
		Vector3.new(1.48, -1.26, -0.12),
		Vector3.new(0.98, 0.04, 0.18),
		-7,
		7
	),
	Ready = 0
}
local v5 = unit * 1
local v6 = vector3 * 0
local ready = state(
	Vector3.new(0, 0.12, -1.8) - unit * 0.35,
	-v5 + v6,
	Vector3.new(0, 0.12, -1.8) + unit * 0.35 + Vector3.new(0, 0, 0),
	v5 + v6,
	-20,
	20
)
ready.elbows = {
	[-1] = Vector3.new(-1.65, 0.12, -0.35),
	[1] = Vector3.new(1.65, 0.12, -0.35)
}

v4.Ready = ready

v4.OpenStance = v4.Ready

local v7 = vector3 * 0.08 + Vector3.new(0, 0, -0.1)
local v8 = unit * 1
local v9 = vector3 * 0
local v10 = state(
	Vector3.new(0, 0.12, -1.8) - unit * 0.27,
	-v8 + v9,
	Vector3.new(0, 0.12, -1.8) + unit * 0.27 + (v7 or Vector3.new(0, 0, 0)),
	v8 + v9,
	-20,
	20
)
v10.elbows = {
	[-1] = Vector3.new(-1.65, 0.12, -0.35),
	[1] = Vector3.new(1.65, 0.12, -0.35)
}

local v11 = unit * 0.9510565162951535
local v12 = vector3 * 0.3090169943749474
local v13 = state(
	Vector3.new(0, -0.08, -1.84) - unit * 0.6,
	-v11 + v12,
	Vector3.new(0, -0.08, -1.84) + unit * 0.6 + Vector3.new(0, 0, -0.04),
	v11 + v12,
	-20,
	20
)
v13.elbows = {
	[-1] = Vector3.new(-1.65, 0.12, -0.35),
	[1] = Vector3.new(1.65, 0.12, -0.35)
}

local v14 = unit * 0.9510565162951535
local v15 = vector3 * -0.3090169943749474
local v16 = state(
	Vector3.new(0, 0.1, -1.8) - unit * 0.6,
	-v14 + v15,
	Vector3.new(0, 0.1, -1.8) + unit * 0.6 + Vector3.new(0, 0, -0.08),
	v14 + v15,
	-20,
	20
)
v16.elbows = {
	[-1] = Vector3.new(-1.65, 0.12, -0.35),
	[1] = Vector3.new(1.65, 0.12, -0.35)
}

local function rightOnly(p, unit2, value)
	return lowElbows({ -- inferred equivalent call
		plates = {
			[-1] = v4.Ready.plates[-1],
			[1] = plateFrame(p, unit2, value or 20)
		}
	})
end

local v17 = rightOnly(v4.Ready.plates[-1].Position + unit * 0.54 + vector3 * 0.08 + Vector3.new(0, 0, -0.12), unit)
local v18 = rightOnly(Vector3.new(0.3, 0.18, -2.01), unit)

local v19 = state(
	Vector3.new(-1.02, -0.34, -1.45),
	Vector3.new(-0.95, 0, -0.3),
	Vector3.new(1.02, -0.34, -1.45),
	Vector3.new(0.95, 0, -0.3),
	-12,
	12
)
v19.elbows = {
	[-1] = Vector3.new(-1.65, 0.12, -0.35),
	[1] = Vector3.new(1.65, 0.12, -0.35)
}

local v20 = state(
	Vector3.new(-1.02, -0.4, -0.55),
	Vector3.new(-0.95, 0, -0.3),
	Vector3.new(1.02, -0.4, -0.55),
	Vector3.new(0.95, 0, -0.3),
	-12,
	12
)

v20.elbows = { [-1] = Vector3.new(-1.5, 0.14, 0.2), [1] = Vector3.new(1.5, 0.14, 0.2) }
local v21 = rightOnly(Vector3.new(0.78, 0.04, -2.04), unit, 24)

local unit2 = (Vector3.new(0.95, 0, -0.31)).Unit

local function frontalTap(vector3_2) -- 3 equivalent calls inferred from this helper
	return lowElbows(state( -- inferred equivalent call
		Vector3.new(-0.6, -0.55, -1.52),
		Vector3.new(-unit2.X, 0, unit2.Z),
		vector3_2,
		unit2,
		-12,
		12
	))
end

local v22 = frontalTap(Vector3.new(0.72, -0.55, -1.64)) -- inferred equivalent call
local v23 = frontalTap(Vector3.new( -- inferred equivalent call
	-0.6000000238418579 + (2 * (0.26 * unit2.X + 1.075 * -unit2.Z) + 0.012),
	-0.55,
	-1.52
))
local v24 = frontalTap(Vector3.new(0.68, -0.55, -1.6)) -- inferred equivalent call
local v25 = rightOnly(v4.Ready.plates[1].Position + unit * 0.085, unit)
local v26 = rightOnly(v4.Ready.plates[-1].Position + unit * 0.54 + Vector3.new(0, 0, -0.025), unit)
local v27 = rightOnly(v26.plates[1].Position + unit * 0.018, unit)
local v28 = rightOnly(v4.Ready.plates[1].Position + unit * 0.075, unit)
local v29 = state(
	Vector3.new(-0.06, -0.665, -1.67),
	Vector3.new(0, -1, 0),
	Vector3.new(0.06, -0.125, -1.67),
	Vector3.new(0, 1, 0),
	-14,
	14
)
v29.elbows = {
	[-1] = Vector3.new(-1.65, 0.12, -0.35),
	[1] = Vector3.new(1.65, 0.12, -0.35)
}

local v30 = state(
	Vector3.new(-0.22, -0.74, -1.67),
	Vector3.new(0, -1, 0),
	Vector3.new(0.22, 0.02, -1.67),
	Vector3.new(0, 1, 0),
	-14,
	14
)
v30.elbows = {
	[-1] = Vector3.new(-1.65, 0.12, -0.35),
	[1] = Vector3.new(1.65, 0.12, -0.35)
}

v29.elbows = {
	[-1] = Vector3.new(-2.05, 0.05, -0.55),
	[1] = Vector3.new(2.05, 0.05, -0.55)
}
v30.elbows = v29.elbows

local v31 = {
	fullcrash = {
		{ 0.065, v10, "in" },
		{ 0.19, v13, "out" },
		{ 0.34, v16 },
		{ 0.51, v4.Ready }
	},
	halfcrash = {
		{ 0.06, v17, "in" },
		{ 0.16, v18, "out" },
		{ 0.32, v4.Ready }
	},
	crashchoke = {
		{ 0.06, v10, "in" },
		{ 0.11, v19, "out" },
		{ 0.17, v20 },
		{ 0.26, v20 },
		{ 0.34, v19 },
		{ 0.5, v4.Ready }
	},
	smash = {
		{ 0.055, v17, "in" },
		{ 0.19, v21, "out" },
		{ 0.36, v4.Ready }
	},
	tap = {
		{ 0.035, v22 },
		{ 0.075, v23, "in" },
		{ 0.135, v24, "out" },
		{ 0.33, v4.Ready }
	},
	tapchoke = {
		{ 0.035, v22 },
		{ 0.075, v23, "in" },
		{ 0.12, v19, "out" },
		{ 0.18, v20 },
		{ 0.27, v20 },
		{ 0.35, v19 },
		{ 0.5, v4.Ready }
	},
	sizzle = {
		{ 0.025, v25 },
		{ 0.075, v26, "in" },
		{ 0.28, v27 },
		{ 0.44, v26 },
		{ 0.53, v28, "out" },
		{ 0.67, v4.Ready }
	},
	hihat = {
		{ 0.065, v29, "in" },
		{ 0.105, v29 },
		{ 0.2, v30, "out" },
		{ 0.44, v4.Ready }
	}
}

local function phaseEase(value, p) -- 1 equivalent call inferred from this helper
	local v32 = math.clamp(value, 0, 1)

	if p == "in" then
		return v32 * v32
	elseif p == "out" then
		return 1 - (1 - v32) ^ 3
	end

	return smooth(v32) -- inferred equivalent call
end

local function copyState(p)
	return {
		plates = { [-1] = p.plates[-1], [1] = p.plates[1] },
		elbows = { [-1] = p.elbows[-1], [1] = p.elbows[1] }
	}
end

local function blendState(p, p2, p3)
	local v32 = { plates = {}, elbows = {} }

	for _, v34 in v do
		v32.plates[v34] = p.plates[v34]:Lerp(p2.plates[v34], p3)
		v32.elbows[v34] = p.elbows[v34]:Lerp(p2.elbows[v34], p3)
	end

	return v32
end

local function clearPlates(p)
	local plate = p.plates[-1]
	local plate2 = p.plates[1]
	local v32 = unitOr(plate2.RightVector - plate.RightVector, unit) -- inferred equivalent call
	local v34 = math.clamp(plate2.RightVector:Dot(v32), 0, 1)
	local v35 = math.sqrt((math.max(0, 1 - v34 * v34)))
	local v36 = (v34 * 0.26 + v35 * 1.075) * 2 + 0.012 - (plate2.Position - plate.Position):Dot(v32)

	if v36 <= 0 then
		return p
	end

	local v37 = copyState(p)
	local v38 = v32 * (v36 * 0.5)
	v37.plates[-1] = plate - v38
	v37.plates[1] = plate2 + v38
	return v37
end

local function armFrame(plate, elbow)
	local v32 = plate.Position + plate.RightVector * 0.48
	local vector = unitOr(elbow - v32, Vector3.new(0, 1, 0)) -- inferred equivalent call
	local v34 = Vector3.new(1, 0, 0) - vector * vector:Dot(Vector3.new(1, 0, 0))

	if v34.Magnitude < 0.00001 then
		v34 = Vector3.new(0, 0, 1) - vector * vector:Dot(Vector3.new(0, 0, 1))
	end

	local unit3 = v34.Unit
	return CFrame.fromMatrix(v32 + vector * 0.98, unit3, vector, unit3:Cross(vector))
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

local function findPlateWeld(folder, p)
	for _, weld in folder:GetDescendants() do
		if weld:IsA("Weld") and weld.Part1 == p then
			return weld
		end
	end

	return nil
end

local function sampleHit(state2)
	local hit = state2.hit

	if not hit then
		return v4[state2.pose] or v4.Ready
	end

	local v32 = v31[hit.action]

	if not v32 then
		state2.hit = nil
		return v4.Ready
	end

	local v34 = hit.from
	local v35 = 0

	for _, v36 in v32 do
		if hit.elapsed < v36[1] then
			return blendState(v34, v36[2], phaseEase((hit.elapsed - v35) / (v36[1] - v35), v36[3])) -- inferred equivalent call
		end

		v34 = v36[2]
		v35 = v36[1]
	end

	state2.hit = nil
	return v4.Ready
end

function CymbalMotion.Create(instance, tool)
	local torso = instance:FindFirstChild("Torso")
	local leftArm = instance:FindFirstChild("Left Arm")
	local rightArm = instance:FindFirstChild("Right Arm")
	local handle = tool:FindFirstChild("Handle", true)
	local leftShoulder = torso and torso:FindFirstChild("Left Shoulder")
	local rightShoulder = torso and torso:FindFirstChild("Right Shoulder")
	local plates = {
		[-1] = tool:FindFirstChild("LeftCymbal", true),
		[1] = tool:FindFirstChild("RightCymbal", true)
	}

	if not (torso and leftArm and rightArm and handle and leftShoulder and rightShoulder) then
		return nil
	end

	if not (plates[-1] and plates[-1]:IsA("BasePart") and plates[1] and plates[1]:IsA("BasePart")) then
		return nil
	end

	local welds = {
		[-1] = findPlateWeld(tool, plates[-1]),
		[1] = findPlateWeld(tool, plates[1])
	}

	if not (welds[-1] and welds[1]) then
		return nil
	end

	local cymbalCarrierMount = handle:FindFirstChild("CymbalCarrierMount")
	local grip = tool:IsA("Tool") and tool.Grip or tool:GetAttribute("SourceGrip")

	if not cymbalCarrierMount and typeof(grip) ~= "CFrame" then
		return nil
	end

	local object = setmetatable({
		character = instance,
		instrument = tool,
		torso = torso,
		handle = handle,
		arms = { [-1] = leftArm, [1] = rightArm },
		motors = { [-1] = leftShoulder, [1] = rightShoulder },
		plates = plates,
		welds = welds,
		mountCF = cymbalCarrierMount and cymbalCarrierMount.C0 or CFrame.new(1.5, 0.5, -1.5) * grip:Inverse(),
		baseC0 = {},
		originalWelds = {},
		originalParts = {},
		armFrames = {},
		plateFrames = {},
		geometryCache = { [-1] = {}, [1] = {} },
		pose = "DrumDown",
		elapsed = 0,
		duration = 0,
		hit = nil,
		destroyed = false,
		preview = instance:FindFirstAncestorOfClass("WorldModel") ~= nil,
		visibleState = copyState(v4.DrumDown),
		fromState = copyState(v4.DrumDown)
	}, CymbalMotion)

	for _, v32 in v do
		local motor = object.motors[v32]
		local v36 = welds[v32]
		local v37 = plates[v32]
		object.baseC0[v32] = motor:GetAttribute("CymbalBaseC0") or motor.C0
		motor:SetAttribute("CymbalBaseC0", object.baseC0[v32])
		object.originalWelds[v32] = {
			Part0 = v36.Part0,
			Part1 = v36.Part1,
			C0 = v36.C0,
			C1 = v36.C1
		}
		object.originalParts[v32] = {
			CanCollide = v37.CanCollide,
			CanTouch = v37.CanTouch,
			CanQuery = v37.CanQuery,
			Massless = v37.Massless,
			Anchored = v37.Anchored
		}
		v37.CanCollide = false
		v37.CanTouch = false
		v37.CanQuery = false
		v37.Massless = true
		v37.Anchored = false
	end

	object.locomotion = CymbalLocomotion.Create(instance, object.preview)
	removeHandGrip(object) -- inferred equivalent call
	object:Step(0)
	return object
end

function CymbalMotion:SetPose(pose, p, value)
	if self.destroyed or not v2[pose] or pose == self.pose and not p then
		return
	end

	if CymbalTransition.IsPlaying(pose) and CymbalTransition.IsPlaying(self.pose) and not p then
		self.pose = pose
		return
	end

	local pose2 = self.pose
	self.fromState = copyState(self.visibleState)
	self.pose = pose
	self.duration = p and 0 or CymbalTransition.GetDuration(pose2, pose)
	local startedAt

	if not (p or self.preview or type(value) ~= "number" or not value) then
		startedAt = value
	end

	self.startedAt = startedAt
	self.elapsed = p and 0
		or math.clamp(type(value) == "number" and workspace:GetServerTimeNow() - value or 0, 0, self.duration)
	self.hit = nil

	if p then
		self.visibleState = copyState(v4[pose])
		self.fromState = copyState(self.visibleState)
	end
end

function CymbalMotion:Hit(action, _): nil | boolean
	if self.startedAt and not self.destroyed then
		self:Step(0)
	end

	if
		self.destroyed
		or not v31[action]
		or not CymbalTransition.IsPlaying(self.pose)
		or self.elapsed < self.duration
	then
		return nil
	end

	self.hit = { action = action, elapsed = 0, from = copyState(self.visibleState) }
	return true
end

function CymbalMotion:Step(p)
	if self.destroyed or not (self.torso.Parent and self.instrument.Parent) then
		return
	end

	local v32 = math.max(0, p)
	removeHandGrip(self) -- inferred equivalent call
	self.elapsed = self.startedAt and math.clamp(workspace:GetServerTimeNow() - self.startedAt, 0, self.duration)
		or math.min(self.duration, self.elapsed + v32)

	if self.hit then
		self.hit.elapsed += v32
	end

	local v34 = self.duration > 0 and self.elapsed / self.duration or 1
	local v35

	if v34 < 1 then
		v35 = blendState(self.fromState, v4[self.pose], smooth(v34)) or sampleHit(self) -- inferred equivalent call
	else
		v35 = sampleHit(self)
	end

	self.visibleState = clearPlates(v35)

	for _, v36 in v do
		local plate = self.visibleState.plates[v36]
		local elbow = self.visibleState.elbows[v36]
		local v37 = self.geometryCache[v36]

		if v37.plate ~= plate or v37.elbow ~= elbow then
			v37.plate = plate
			v37.elbow = elbow
			v37.arm = armFrame(plate, elbow)
			v37.weldC0 = v37.arm:ToObjectSpace(plate * identity)
		end

		local arm = v37.arm
		local armFrames = self.armFrames
		local plateFrames = self.plateFrames
		armFrames[v36] = arm
		plateFrames[v36] = plate
		local motor = self.motors[v36]
		local c0 = arm * motor.C1

		if motor.C0 ~= c0 then
			motor.C0 = c0
		end

		if motor.Transform ~= CFrame.identity then
			motor.Transform = CFrame.identity
		end

		local weld = self.welds[v36]

		if weld.C0 ~= v37.weldC0 then
			weld.C0 = v37.weldC0
		end

		if weld.C1 ~= CFrame.identity then
			weld.C1 = CFrame.identity
		end

		if weld.Part0 ~= self.arms[v36] then
			weld.Part0 = self.arms[v36]
		end

		if not self.preview then
			continue
		end

		self.arms[v36].CFrame = self.torso.CFrame * arm
		self.plates[v36].CFrame = self.torso.CFrame * plate * identity
	end

	if self.preview then
		local cymbalCarrierMount = self.handle:FindFirstChild("CymbalCarrierMount")
		self.handle.CFrame = self.torso.CFrame * (cymbalCarrierMount and cymbalCarrierMount.C0 or self.mountCF)
	end

	if self.locomotion then
		self.locomotion:Step(v32, self.pose)
	end
end

function CymbalMotion:Destroy()
	if self.destroyed then
		return
	end

	self.destroyed = true

	if self.locomotion then
		self.locomotion:Destroy()
	end

	for _, v32 in v do
		local motor = self.motors[v32]

		if motor.Parent then
			local c0 = self.baseC0[v32]
			local identity2 = CFrame.identity
			motor.C0 = c0
			motor.Transform = identity2
			motor:SetAttribute("CymbalBaseC0", nil)
		end

		local weld = self.welds[v32]
		local originalWeld = self.originalWelds[v32]

		if weld.Parent then
			local part0 = originalWeld.Part0
			local part1 = originalWeld.Part1
			local c0 = originalWeld.C0
			local c1 = originalWeld.C1
			weld.Part0 = part0
			weld.Part1 = part1
			weld.C0 = c0
			weld.C1 = c1
		end

		local plate = self.plates[v32]

		if not plate.Parent then
			continue
		end

		for k, v34 in self.originalParts[v32] do
			plate[k] = v34
		end
	end
end

return CymbalMotion