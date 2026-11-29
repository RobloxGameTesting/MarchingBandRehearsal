local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Patterns = require(ReplicatedStorage:WaitForChild("ConductingSystem"):WaitForChild("Patterns"))

local v = {}

local function finite(value): boolean -- 3 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and math.abs(value) < 1e999
end

local function restore(state) -- 4 equivalent calls inferred from this helper
	local motor = state.motor

	if motor.Parent and state.applied and motor.Transform == state.applied then
		motor.Transform = state.base
	end

	state.applied = nil
end

local function clearPose(p) -- 4 equivalent calls inferred from this helper
	if p.pose then
		restore(p.pose.right) -- inferred equivalent call
		restore(p.pose.left) -- inferred equivalent call
		p.pose = nil
	end
end

local function readState(instance, p)
	local conductingState = instance:GetAttribute("ConductingState")
	local success, result = pcall(function()
		return HttpService:JSONDecode(conductingState)
	end)

	if
		success
		and type(result) == "table"
		and type(result.Playing) == "boolean"
		and Patterns.IsValidMeter(result.Meter)
		and finite(result.BPM) -- inferred equivalent call
		and result.BPM >= Patterns.MinBPM
		and result.BPM <= Patterns.MaxBPM
		and finite(result.Epoch) -- inferred equivalent call
		and finite(result.Phase) -- inferred equivalent call
	then
		p.state = result
		return
	end

	p.state = nil
end

local function bindPlayer(object)
	if v[object] then
		return
	end

	local v2 = { connections = {} }
	v[object] = v2
	readState(object, v2)
	table.insert(v2.connections, object:GetAttributeChangedSignal("ConductingState"):Connect(function()
		readState(object, v2)
	end))
	table.insert(v2.connections, object.CharacterRemoving:Connect(function()
		clearPose(v2) -- inferred equivalent call
	end))
end

local function equippedCharacter(player)
	local character = player.Character

	if not character then
		return nil
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")

	if not humanoid or humanoid.Health <= 0 or humanoid.RigType ~= Enum.HumanoidRigType.R6 then
		return nil
	end

	for _, tool in ipairs(character:GetChildren()) do
		if tool:IsA("Tool") and tool.Name == "Hands" and tool:GetAttribute("ConductingTool") == true then
			return character
		end
	end

	return nil
end

local function jointRecord(motor) -- 2 equivalent calls inferred from this helper
	return { motor = motor, base = motor.Transform }
end

local function createPose(instance)
	local torso = instance:FindFirstChild("Torso")
	local rightShoulder = torso and torso:FindFirstChild("Right Shoulder")
	local leftShoulder = torso and torso:FindFirstChild("Left Shoulder")

	if
		rightShoulder
		and leftShoulder
		and rightShoulder:IsA("Motor6D")
		and leftShoulder:IsA("Motor6D")
		and rightShoulder.Part0 == torso
		and leftShoulder.Part0 == torso
		and rightShoulder.Part1
		and leftShoulder.Part1
	then
		return {
			character = instance,
			right = jointRecord(rightShoulder), -- inferred equivalent call
			left = jointRecord(leftShoulder), -- inferred equivalent call
			weight = 0
		}
	end

	return nil
end

local function rotationBetween(unit, unit2)
	local v2 = math.clamp(unit:Dot(unit2), -1, 1)
	local v3 = unit:Cross(unit2)

	if not (v3.Magnitude < 0.00001) then
		return CFrame.fromAxisAngle(v3.Unit, (math.acos(v2)))
	end

	if v2 > 0 then
		return CFrame.identity
	end

	v3 = unit:Cross(Vector3.new(1, 0, 0))

	if v3.Magnitude < 0.00001 then
		v3 = unit:Cross(Vector3.new(0, 0, 1))
	end

	return CFrame.fromAxisAngle(v3.Unit, (math.acos(v2)))
end

local function armTransform(p, p2) -- 2 equivalent calls inferred from this helper
	local motor = p.motor

	local v2 = rotationBetween((Vector3.new(0, -motor.Part1.Size.Y / 2, 0) - motor.C1.Position).Unit, p2.Unit)
	return motor.C0.Rotation:Inverse() * v2 * motor.C1.Rotation
end

local function apply(state, p, weight) -- 2 equivalent calls inferred from this helper
	local motor = state.motor
	state.base = motor.Transform
	state.applied = state.base:Lerp(p, weight)
	motor.Transform = state.applied
end

RunService.PreAnimation:Connect(function()
	for _, v2 in pairs(v) do
		if not v2.pose then
			continue
		end

		restore(v2.pose.right) -- inferred equivalent call
		restore(v2.pose.left) -- inferred equivalent call
	end
end)

RunService.PreSimulation:Connect(function(dt)
	local serverTimeNow = workspace:GetServerTimeNow()
	local v2 = 1 - math.exp(-math.min(dt, 0.1) / 0.09)

	for k, v3 in pairs(v) do
		local state = v3.state
		local playing = state and state.Playing

		if not (playing or v3.pose) then
			continue
		end

		local character = equippedCharacter(k)
		local pose = v3.pose

		if
			pose
			and (pose.character ~= character or not (pose.right.motor.Parent and pose.left.motor.Parent and pose.right.motor.Part1 and pose.left.motor.Part1))
		then
			clearPose(v3) -- inferred equivalent call
			pose = nil
		end

		if playing and character and not pose then
			pose = createPose(character)
			v3.pose = pose
		end

		if not pose then
			continue
		end

		pose.weight += ((playing and 1 or 0) - pose.weight) * v2

		if playing then
			local v4 = state.Phase + math.max(0, serverTimeNow - state.Epoch) * state.BPM / 60
			local armTargets, v5 = Patterns.GetArmTargets(state.Meter, v4)
			pose.rightTarget = armTransform(pose.right, armTargets) -- inferred equivalent call
			pose.leftTarget = armTransform(pose.left, v5) -- inferred equivalent call
		end

		if pose.weight < 0.001 and not playing then
			clearPose(v3) -- inferred equivalent call
		elseif pose.rightTarget and pose.leftTarget then
			apply(pose.right, pose.rightTarget, pose.weight) -- inferred equivalent call
			apply(pose.left, pose.leftTarget, pose.weight) -- inferred equivalent call
		end
	end
end)

Players.PlayerAdded:Connect(bindPlayer)
Players.PlayerRemoving:Connect(function(player)
	local v2 = v[player]

	if not v2 then
		return
	end

	clearPose(v2) -- inferred equivalent call

	for _, connection in ipairs(v2.connections) do
		connection:Disconnect()
	end

	v[player] = nil
end)

for _, v2 in ipairs(Players:GetPlayers()) do
	bindPlayer(v2)
end