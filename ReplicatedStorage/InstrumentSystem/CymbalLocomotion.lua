local CymbalLocomotion = {}
CymbalLocomotion.__index = CymbalLocomotion

local function approach(p, p2, p3) -- 2 equivalent calls inferred from this helper
	return p + (p2 - p) * (1 - math.exp(math.max(0, p3) * -12))
end

local function legAt(p, vector3)
	local vector3_2 = Vector3.new(p * 0.5, -1, 0)
	local unit = (vector3_2 - vector3).Unit
	local unit2 = (Vector3.new(1, 0, 0) - unit * unit:Dot(Vector3.new(1, 0, 0))).Unit
	return CFrame.fromMatrix(vector3_2 - unit, unit2, unit, unit2:Cross(unit))
end

local function openLeg(k) -- 1 equivalent call inferred from this helper
	local cframe = CFrame.Angles(0, -k * 0.20943951023931956, k * 0.3141592653589793)

	return CFrame.new(k * 0.52, -0.9433784702222192, 0) * cframe * CFrame.new(0, -1, 0)
end

local function crabLeg(k, phase, direction)
	local v = phase + (k == -1 and 3.141592653589793 or 0)
	local v2 = direction * math.sin(v) * 0.72
	local v3 = math.clamp(-k * v2 / 0.72, 0, 1)
	local v4 = math.max(0, (math.cos(v))) * 0.19

	local v5 = k * direction * v3 * 0.72
	return legAt(k, Vector3.new(k * 0.5 + v2, v4 + -3, v5))
end

function CymbalLocomotion.Create(instance, p)
	local torso = instance:FindFirstChild("Torso")
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	local leftHip = torso and torso:FindFirstChild("Left Hip")
	local rightHip = torso and torso:FindFirstChild("Right Hip")

	if not (torso and humanoidRootPart and humanoid and leftHip and rightHip) then
		return nil
	end

	local object = setmetatable({
		character = instance,
		torso = torso,
		root = humanoidRootPart,
		humanoid = humanoid,
		motors = { [-1] = leftHip, [1] = rightHip },
		baseC0 = {},
		preview = p == true,
		crabEnabled = false,
		phase = 0,
		crabWeight = 0,
		openWeight = 0,
		direction = 1,
		destroyed = false
	}, CymbalLocomotion)

	for k, motor in object.motors do
		object.baseC0[k] = motor:GetAttribute("CymbalHipBaseC0") or motor.C0
		motor:SetAttribute("CymbalHipBaseC0", object.baseC0[k])
	end

	object.died = humanoid.Died:Connect(function()
		object:Destroy()
	end)
	return object
end

function CymbalLocomotion:SetCrabEnabled(p)
	self.crabEnabled = p == true
end

function CymbalLocomotion:Step(p, p2)
	if self.destroyed or not self.torso.Parent then
		return
	end

	local v = p2 == "OpenStance"
	local vectorToObjectSpace = self.root.CFrame:VectorToObjectSpace(self.root.AssemblyLinearVelocity)
	local magnitude = Vector2.new(vectorToObjectSpace.X, vectorToObjectSpace.Z).Magnitude
	local state = self.humanoid:GetState()
	local v2 = self.humanoid.FloorMaterial ~= Enum.Material.Air
		or state == Enum.HumanoidStateType.Running
		or state == Enum.HumanoidStateType.RunningNoPhysics
	local v3 = self.crabEnabled and not (self.preview or v)

	if v3 then
		if v2 then
			if
				math.abs(vectorToObjectSpace.Y) < 8
				and math.abs(vectorToObjectSpace.X) > 1
				and math.abs(vectorToObjectSpace.X) > math.abs(vectorToObjectSpace.Z) * 1.1
			then
				v3 = not (self.humanoid.Sit or self.humanoid.PlatformStand)
			else
				v3 = false
			end
		else
			v3 = v2
		end
	end

	if v3 then
		self.direction = vectorToObjectSpace.X >= 0 and 1 or -1
		self.phase = (self.phase + math.clamp(magnitude / 8, 0.65, 2.2) * 6.283185307179586 * math.max(0, p)) % 6.283185307179586
	end

	if self.preview then
		self.openWeight = v and 1 or 0
		self.crabWeight = 0
	else
		self.openWeight = approach(self.openWeight, v and 1 or 0, p) -- inferred equivalent call
		self.crabWeight = approach(self.crabWeight, v3 and 1 or 0, p) -- inferred equivalent call
	end

	for k, motor in self.motors do
		if not motor.Parent then
			continue
		end

		local c0 = self.baseC0[k]

		if self.openWeight < 0.001 and self.crabWeight < 0.001 then
			motor.C0 = c0
		else
			local v4 = c0 * motor.Transform
			local v5 = crabLeg(k, self.phase, self.direction) * motor.C1
			local v6 = openLeg(k) * motor.C1 -- inferred equivalent call
			motor.C0 = v4:Lerp(v5, self.crabWeight):Lerp(v6, self.openWeight)
			motor.Transform = CFrame.identity
		end

		if self.preview and motor.Part1 then
			motor.Part1.CFrame = self.torso.CFrame * motor.C0 * motor.Transform * motor.C1:Inverse()
		end
	end
end

function CymbalLocomotion:Destroy()
	if self.destroyed then
		return
	end

	self.destroyed = true

	if self.died then
		self.died:Disconnect()
	end

	for k, motor in self.motors do
		if not motor.Parent then
			continue
		end

		motor.C0 = self.baseC0[k]
		motor.Transform = CFrame.identity
		motor:SetAttribute("CymbalHipBaseC0", nil)
	end
end

return CymbalLocomotion