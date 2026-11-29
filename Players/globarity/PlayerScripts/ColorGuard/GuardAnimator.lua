local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ColorGuardSystem = ReplicatedStorage:WaitForChild("ColorGuardSystem")
local Config = require(ColorGuardSystem:WaitForChild("Config"))
local Motion = require(ColorGuardSystem:WaitForChild("Motion"))
local modules = {
	Rifle = require(script.Parent:WaitForChild("RifleAudio")),
	Flag = require(script.Parent:WaitForChild("FlagAudio"))
}
local v = {}
local v2 = {}
local v3 = {}

local function disconnect(list) -- 3 equivalent calls inferred from this helper
	for _, connection in list do
		connection:Disconnect()
	end

	table.clear(list)
end

local function jointRecord(motor) -- 4 equivalent calls inferred from this helper
	return { motor = motor, base = motor.Transform, applied = nil }
end

local function restore(joint) -- 3 equivalent calls inferred from this helper
	if joint.motor.Parent and joint.applied and joint.motor.Transform == joint.applied then
		joint.motor.Transform = joint.base
	end

	joint.applied = nil
end

local function write(p, p2) -- 5 equivalent calls inferred from this helper
	p.base = p.motor.Transform
	p.applied = p2
	p.motor.Transform = p2
end

local function bodyJoint(state, p, motor6D, p2, p3)
	if not motor6D or not motor6D:IsA("Motor6D") or not p2 or not p3 or motor6D.Part0 ~= p2 or motor6D.Part1 ~= p3 then
		motor6D = nil
	end

	local joint = state.joints[p]

	if joint and joint.motor == motor6D then
		return
	end

	if joint then
		restore(joint) -- inferred equivalent call
	end

	state.joints[p] = motor6D and jointRecord(motor6D) or nil -- inferred equivalent call
end

local function refreshBodyJoints(state)
	local character = state.character
	local torso = state.torso
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	bodyJoint(state, "Root", humanoidRootPart and humanoidRootPart:FindFirstChild("RootJoint"), humanoidRootPart, torso)
	bodyJoint(state, "Neck", torso:FindFirstChild("Neck"), torso, character:FindFirstChild("Head"))
	bodyJoint(state, "LeftHip", torso:FindFirstChild("Left Hip"), torso, character:FindFirstChild("Left Leg"))
	bodyJoint(state, "RightHip", torso:FindFirstChild("Right Hip"), torso, character:FindFirstChild("Right Leg"))
	state.root = humanoidRootPart
end

local function boundedOffset(cframe, p, p2)
	if typeof(cframe) ~= "CFrame" then
		return CFrame.identity
	end

	for _, v4 in { cframe:GetComponents() } do
		if v4 ~= v4 or math.abs(v4) == 1e999 then
			return CFrame.identity
		end
	end

	local position = cframe.Position
	local v4 = p < position.Magnitude and (p > 0 and position.Unit * p or Vector3.new(0, 0, 0)) or position

	local axisAngle, v5 = cframe:ToAxisAngle()
	return CFrame.new(v4) * CFrame.fromAxisAngle(axisAngle, (math.min(v5, p2)))
end

local function applyBody(state, sample, p)
	refreshBodyJoints(state)
	local body = type(sample.Body) == "table" and sample.Body or {}
	local joints = state.joints
	local root = joints.Root
	local leftHip = joints.LeftHip
	local rightHip = joints.RightHip
	local v4

	if
		root
		and state.root
		and state.humanoid.FloorMaterial ~= Enum.Material.Air
		and not (state.humanoid.Sit or state.humanoid.PlatformStand)
	then
		local assemblyLinearVelocity = state.root.AssemblyLinearVelocity
		v4 = 1 - math.clamp(Vector3.new(assemblyLinearVelocity.X, 0, assemblyLinearVelocity.Z).Magnitude / 5, 0, 1)
	else
		v4 = 0
	end

	state.bodyWeight += (v4 - state.bodyWeight) * (1 - math.exp(-math.min(p, 0.1) / 0.1))

	if root and leftHip and rightHip then
		local cframe = CFrame.identity:Lerp(boundedOffset(body.Torso, 0.16, 0.20943951023931956), state.bodyWeight)
		local motor = root.motor

		write(root, motor.Transform * motor.C1:Inverse() * cframe * motor.C1) -- inferred equivalent call

		for _, v5 in { leftHip, rightHip } do
			local motor2 = v5.motor
			write(v5, motor2.C0:Inverse() * cframe:Inverse() * motor2.C0 * motor2.Transform) -- inferred equivalent call
		end
	end

	if joints.Neck then
		local motor = joints.Neck.motor
		local v5 = boundedOffset(body.Head, 0, 0.5235987755982988)
		write(joints.Neck, motor.Transform * motor.C1:Inverse() * v5 * motor.C1) -- inferred equivalent call
	end
end

local function remove(k) -- 2 equivalent calls inferred from this helper
	local v4 = v[k]

	if not v4 then
		return
	end

	v[k] = nil

	if v4.audio then
		v4.audio:Destroy()
	end

	for _, joint in v4.joints do
		restore(joint) -- inferred equivalent call
	end
end

local function attach(instance, tool)
	if v[tool] then
		return
	end

	local config = Config.Get(tool)
	local torso = instance:FindFirstChild("Torso")
	local handle = tool:FindFirstChild("Handle")
	local guardMount = handle and handle:FindFirstChild("GuardMount")
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	local leftShoulder = torso and torso:FindFirstChild("Left Shoulder")
	local rightShoulder = torso and torso:FindFirstChild("Right Shoulder")

	if
		not config
		or not torso
		or not humanoid
		or humanoid.Health <= 0
		or humanoid.RigType ~= Enum.HumanoidRigType.R6
		or not guardMount
		or not guardMount:IsA("Motor6D")
		or guardMount.Part0 ~= torso
		or guardMount.Part1 ~= handle
		or not leftShoulder
		or not leftShoulder:IsA("Motor6D")
		or leftShoulder.Part0 ~= torso
		or not leftShoulder.Part1
		or not rightShoulder
		or not rightShoulder:IsA("Motor6D")
		or rightShoulder.Part0 ~= torso
		or not rightShoulder.Part1
	then
		return
	end

	v[tool] = {
		character = instance,
		torso = torso,
		humanoid = humanoid,
		config = config,
		mount = guardMount,
		motors = { leftShoulder, rightShoulder },
		revision = nil,
		visible = nil,
		from = nil,
		blendAt = 0,
		joints = {
			Mount = jointRecord(guardMount), -- inferred equivalent call
			Left = jointRecord(leftShoulder), -- inferred equivalent call
			Right = jointRecord(rightShoulder) -- inferred equivalent call
		},
		bodyWeight = 0
	}

	local v4 = modules[config.Type]

	if v4 then
		v[tool].audio = v4.new(handle)
	end
end

local function clearCharacter(p)
	local v4 = v2[p]

	if not v4 then
		return
	end

	v2[p] = nil
	disconnect(v4.connections) -- inferred equivalent call

	for k, v5 in v do
		if v5.character == v4.character then
			remove(k) -- inferred equivalent call
		end
	end
end

local function watchCharacter(player, character)
	clearCharacter(player)
	local v4 = { character = character, connections = {} }
	v2[player] = v4

	table.insert(v4.connections, character.DescendantAdded:Connect(function()
		for _, tool in character:GetChildren() do
			if tool:IsA("Tool") then
				attach(character, tool)
			end
		end
	end))
	table.insert(v4.connections, character.ChildRemoved:Connect(remove))

	for _, tool in character:GetChildren() do
		if tool:IsA("Tool") then
			attach(character, tool)
		end
	end
end

local function watchPlayer(player)
	local connections = {}
	v3[player] = connections
	table.insert(connections, player.CharacterAdded:Connect(function(character)
		watchCharacter(player, character)
	end))
	table.insert(connections, player.CharacterRemoving:Connect(function()
		clearCharacter(player)
	end))

	if player.Character then
		watchCharacter(player, player.Character)
	end
end

local playerAddedConnection = Players.PlayerAdded:Connect(watchPlayer)
local playerRemovingConnection = Players.PlayerRemoving:Connect(function(player)
	clearCharacter(player)

	if v3[player] then
		disconnect(v3[player]) -- inferred equivalent call
		v3[player] = nil
	end
end)
local v4 = true

for _, v5 in Players:GetPlayers() do
	watchPlayer(v5)
end

local preAnimationConnection = RunService.PreAnimation:Connect(function()
	for _, v5 in v do
		for _, joint in v5.joints do
			restore(joint) -- inferred equivalent call
		end
	end
end)

local preSimulationConnection = RunService.PreSimulation:Connect(function(dt)
	if not v4 then
		return
	end

	local serverTimeNow = workspace:GetServerTimeNow()

	for k, v5 in v do
		if
			k.Parent == v5.character
			and not (v5.humanoid.Health <= 0)
			and v5.mount.Parent
			and v5.torso.Parent == v5.character
			and v5.mount.Part0 == v5.torso
			and v5.motors[1].Parent
			and v5.motors[2].Parent
			and v5.motors[1].Part1
			and v5.motors[2].Part1
		then
			local guardMove = k:GetAttribute("GuardMove") or "Ready"
			local guardPlaying = k:GetAttribute("GuardPlaying") == true
			local guardClock = k:GetAttribute("GuardClock")

			if guardClock ~= v5.clockValue then
				v5.clockValue = guardClock
				v5.clock = Config.DecodeClock(guardClock)
			end

			local guardStartedAt = k:GetAttribute("GuardStartedAt") or serverTimeNow
			local v6 = v5.clock and Config.Elapsed(v5.clock, serverTimeNow)
				or math.max(0, serverTimeNow - guardStartedAt)
			local sample = Motion.Sample(v5.config, guardMove, v6, guardPlaying)
			local guardRevision = k:GetAttribute("GuardRevision")

			if guardRevision ~= v5.revision then
				v5.revision = guardRevision
				v5.from = v5.visible
				v5.blendAt = serverTimeNow

				if v5.audio then
					local audio = v5.audio
					local v7

					if guardPlaying then
						v7 = Config.FindMove(v5.config, guardMove) or nil
					end

					audio:Begin(v7, v6)
				end
			end

			if guardPlaying and v5.audio then
				v5.audio:Step(v6, v5.clock and v5.clock.Rate or 1)
			end

			if v5.from and serverTimeNow - v5.blendAt < 0.18 then
				local v7 = math.clamp((serverTimeNow - v5.blendAt) / 0.18, 0, 1)
				sample = Motion.Blend(v5.from, sample, v7 * v7 * (3 - v7 * 2))
			end

			v5.visible = sample
			applyBody(v5, sample, math.max(0, dt))
			write(v5.joints.Mount, v5.mount.C0:Inverse() * sample.Equipment) -- inferred equivalent call

			for k2, motor in v5.motors do
				local left = k2 == 1 and sample.Left or sample.Right
				local armFrame = Motion.ArmFrame(left, k2 == 1 and -1 or 1, motor.Part1.Size.Y)
				write(k2 == 1 and v5.joints.Left or v5.joints.Right, motor.C0:Inverse() * armFrame * motor.C1) -- inferred equivalent call
			end
		else
			remove(k) -- inferred equivalent call
		end
	end
end)

script.Destroying:Once(function()
	v4 = false
	preAnimationConnection:Disconnect()
	preSimulationConnection:Disconnect()
	playerAddedConnection:Disconnect()
	playerRemovingConnection:Disconnect()

	for k in v2 do
		clearCharacter(k)
	end

	for _, v5 in v3 do
		disconnect(v5) -- inferred equivalent call
	end

	table.clear(v3)
end)