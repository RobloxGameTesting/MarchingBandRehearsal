local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local ContentProvider = game:GetService("ContentProvider")

local LocalPlayer = Players.LocalPlayer

local InstrumentSystem = ReplicatedStorage:WaitForChild("InstrumentSystem")
local PoseRemote = InstrumentSystem:WaitForChild("PoseRemote")
InstrumentSystem:WaitForChild("SkinRemote")
local Configs = InstrumentSystem:WaitForChild("Configs")
local WindPose = require(InstrumentSystem:WaitForChild("WindPose"))

local PoseSelect = InstrumentSystem:FindFirstChild("PoseSelect")

if not PoseSelect then
	PoseSelect = Instance.new("BindableEvent")
	PoseSelect.Name = "PoseSelect"
	PoseSelect.Parent = InstrumentSystem
end

local v = nil
local v2 = nil

local parent = nil
local v3 = nil
local tracks = {}
local v4 = nil

local count = 0

local v5 = nil

local v6 = {
	[Enum.KeyCode.X] = 1,
	[Enum.KeyCode.C] = 2,
	[Enum.KeyCode.V] = 3,
	[Enum.KeyCode.B] = 4,
	[Enum.KeyCode.G] = 5,
	[Enum.KeyCode.N] = 5,
	[Enum.KeyCode.M] = 6
}

local function poseRank(p) -- 4 equivalent calls inferred from this helper
	return v6[p] or 999
end

local function cfToYXZString(grip: CFrame)
	local position = grip.Position
	local eulerAnglesYXZ, v7, v8 = grip:ToEulerAnglesYXZ()
	return string.format(
		"CFrame.new(%.3f, %.3f, %.3f) * CFrame.fromEulerAnglesYXZ(math.rad(%.3f), math.rad(%.3f), math.rad(%.3f))",
		position.X,
		position.Y,
		position.Z,
		math.deg(eulerAnglesYXZ),
		math.deg(v7),
		(math.deg(v8))
	)
end

local function getHumanoid() -- 1 equivalent call inferred from this helper
	local character = LocalPlayer.Character

	if character then
		return character:FindFirstChildOfClass("Humanoid")
	end

	return nil
end

local function ensureAnimator() -- 1 equivalent call inferred from this helper
	parent = getHumanoid() -- inferred equivalent call

	if not parent then
		return nil
	end

	v3 = parent:FindFirstChildOfClass("Animator")

	if not v3 then
		v3 = Instance.new("Animator")
		v3.Parent = parent
	end

	return v3
end

local function stopCurrent() -- 3 equivalent calls inferred from this helper
	if v4 then
		v4:Stop(0.12)
		v4 = nil
	end
end

local function clearAllTracks()
	stopCurrent() -- inferred equivalent call

	for _, v7 in pairs(tracks) do
		pcall(function()
			v7:Stop(0)
		end)
	end

	table.clear(tracks)
end

local function loadConfigFor(instance) -- 1 equivalent call inferred from this helper
	local instrumentId = instance:GetAttribute("InstrumentId")

	if type(instrumentId) ~= "string" then
		return nil
	end

	local child = Configs:FindFirstChild(instrumentId)

	if child then
		return require(child)
	end

	return nil
end

local function setGripLocal(grip: CFrame) -- 2 equivalent calls inferred from this helper
	if v then
		v.Grip = grip
	end
end

local function setGripBoth(p: string)
	if not (v2 and v2.Grips) then
		return
	end

	local grip = v2.Grips[p]

	if typeof(grip) ~= "CFrame" then
		return
	end

	setGripLocal(grip) -- inferred equivalent call
	PoseRemote:FireServer(p)
end

local function loadTrackFor(p)
	if tracks[p] then
		return tracks[p]
	end

	if not (v3 and (v2 and v2.Poses)) then
		return nil
	end

	local pos = v2.Poses[p]

	if not pos then
		return nil
	end

	local animation = Instance.new("Animation")
	animation.AnimationId = pos.anim

	local track = v3:LoadAnimation(animation)
	track.Name = pos.name or p.Name
	track.Priority = Enum.AnimationPriority.Action
	track.Looped = true

	tracks[p] = track
	return track
end

local function playPose(p)
	if not (v and v2 and v2.Poses) then
		return
	end

	local pos = v2.Poses[p]

	if not (pos and pos.grip) then
		return
	end

	v5 = p

	if v2.Procedural == "Snare" or v2.Procedural == "Tenor" or v2.Procedural == "Bass" or v2.Procedural == "Cymbal" then
		count += 1
		stopCurrent() -- inferred equivalent call
		PoseRemote:FireServer(pos.grip)
	else
		local config = WindPose.GetConfig(v:GetAttribute("InstrumentId"))

		if config then
			local v7 = v:GetAttribute("WindLocalReady") == true
				and WindPose.IsPlayingGrip(config, v:GetAttribute("WindLocalPose"))
				and WindPose.IsPlayingGrip(config, pos.grip)
			v:SetAttribute("WindLocalReady", v7)
			v:SetAttribute("WindLocalPose", pos.grip)
		end

		ensureAnimator() -- inferred equivalent call

		if not v3 then
			return
		end

		local v7 = loadTrackFor(p)

		if not v7 then
			return
		end

		stopCurrent() -- inferred equivalent call
		v4 = v7
		v4:Play(0.12, 1, 1)

		count += 1
		local v8 = count
		local v9 = v
		local v10 = v2
		local grip = pos.grip

		task.defer(function()
			task.wait()

			if not (v8 == count and v == v9 and v2 == v10) then
				return
			end

			local grip3 = grip

			if v2 then
				if not v2.Grips then
					return
				end

				local grip2 = v2.Grips[grip3]

				if typeof(grip2) ~= "CFrame" then
					return
				end

				setGripLocal(grip2) -- inferred equivalent call
				PoseRemote:FireServer(grip3)
			end
		end)

		if config and WindPose.IsPlayingGrip(config, grip) then
			task.spawn(function()
				local v11 = os.clock() + 10

				while true do
					task.wait(0.05)

					if v8 ~= count or v ~= v9 or v4 ~= v7 or v9.Parent ~= LocalPlayer.Character then
						break
					end

					if
						ContentProvider:GetAssetFetchStatus(pos.anim) == Enum.AssetFetchStatus.Success
						and v7.IsPlaying
						and v7.WeightCurrent >= 0.99
					then
						v9:SetAttribute("WindLocalReady", true)
						break
					elseif v11 <= os.clock() then
						break
					end
				end
			end)
		end
	end
end

local function bindTool(tool)
	local configFor = loadConfigFor(tool) -- inferred equivalent call

	if not configFor then
		return
	end

	v = tool
	v2 = configFor
	clearAllTracks()

	count += 1

	if v2.DefaultKey and v2.Poses and v2.Poses[v2.DefaultKey] then
		playPose(v2.DefaultKey)
		return
	end

	local v7 = {}

	for k, v8 in pairs(v2.Poses or {}) do
		if not (typeof(k) == "EnumItem" and k.EnumType == Enum.KeyCode and v8 and v8.grip) then
			continue
		end

		table.insert(v7, k)
	end

	table.sort(v7, function(a, b): boolean
		local v8 = poseRank(a) -- inferred equivalent call
		local v9 = poseRank(b) -- inferred equivalent call

		if v8 == v9 then
			return a.Name < b.Name
		end

		return v8 < v9
	end)

	local defaultKey = v7[1]

	if defaultKey then
		v2.DefaultKey = defaultKey
		playPose(defaultKey)
	end
end

local function unbindTool(tool)
	if tool ~= v then
		return
	end

	if WindPose.GetConfig(tool:GetAttribute("InstrumentId")) then
		tool:SetAttribute("WindLocalReady", false)
		tool:SetAttribute("WindLocalPose", nil)
	end

	clearAllTracks()
	v = nil
	v2 = nil
	parent = nil
	v3 = nil
	count += 1
	v5 = nil
end

local function hookCharacter(character)
	character.ChildAdded:Connect(function(tool)
		if tool:IsA("Tool") then
			bindTool(tool)
		end
	end)

	character.ChildRemoved:Connect(function(tool)
		if tool:IsA("Tool") then
			unbindTool(tool)
		end
	end)

	for _, tool in ipairs(character:GetChildren()) do
		if tool:IsA("Tool") then
			bindTool(tool)
		end
	end
end

if LocalPlayer.Character then
	hookCharacter(LocalPlayer.Character)
end

LocalPlayer.CharacterAdded:Connect(hookCharacter)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end

	if input.KeyCode == Enum.KeyCode.G and not (v2 and v2.Poses and v2.Poses[input.KeyCode]) then
		if v and v:GetAttribute("InstrumentId") ~= "SnareDrum" then
			print("[GRIP YXZ COPY]", cfToYXZString(v.Grip))
		end
	elseif v2 and v2.Poses and v2.Poses[input.KeyCode] then
		playPose(input.KeyCode)
	end
end)

PoseSelect.Event:Connect(function(p)
	if typeof(p) ~= "EnumItem" or p.EnumType ~= Enum.KeyCode then
		return
	end

	if v2 and v2.Poses and v2.Poses[p] then
		playPose(p)
	end
end)

local function getSortedPoseKeys()
	if not (v2 and v2.Poses) then
		return {}
	end

	local result = {}

	for k, pos in pairs(v2.Poses) do
		if not (typeof(k) == "EnumItem" and k.EnumType == Enum.KeyCode and pos and pos.grip) then
			continue
		end

		table.insert(result, k)
	end

	table.sort(result, function(a, b): boolean
		local v7 = poseRank(a) -- inferred equivalent call
		local v8 = poseRank(b) -- inferred equivalent call

		if v7 == v8 then
			return a.Name < b.Name
		end

		return v7 < v8
	end)

	return result
end

local function cyclePose(p: number)
	local sortedPoseKeys = getSortedPoseKeys()

	if #sortedPoseKeys == 0 then
		return
	end

	local v7 = v5 or v2.DefaultKey
	local v8 = 1

	if v7 then
		for i, sortedPoseKey in ipairs(sortedPoseKeys) do
			if sortedPoseKey == v7 then
				v8 = i
				break
			end
		end
	end

	local v9 = v8 + p
	local v10 = v9 < 1 and #sortedPoseKeys or v9
	local sortedPoseKey = sortedPoseKeys[#sortedPoseKeys < v10 and 1 or v10]

	if
		v2.Procedural ~= "Snare"
		and v2.Procedural ~= "Tenor"
		and v2.Procedural ~= "Bass"
		and v2.Procedural ~= "Cymbal"
	then
		v2.DefaultKey = sortedPoseKey
	end

	playPose(sortedPoseKey)
end

local function onGamepadAction(p, p2, _)
	if not (p2 == Enum.UserInputState.Begin and UserInputService.GamepadEnabled and (v2 and v)) then
		return Enum.ContextActionResult.Pass
	end

	if p == "PosePrev" then
		cyclePose(-1)
		return Enum.ContextActionResult.Sink
	end

	if p ~= "PoseNext" then
		return Enum.ContextActionResult.Pass
	end

	cyclePose(1)
	return Enum.ContextActionResult.Sink
end

ContextActionService:BindAction("PosePrev", onGamepadAction, false, Enum.KeyCode.ButtonL2)
ContextActionService:BindAction("PoseNext", onGamepadAction, false, Enum.KeyCode.ButtonR2)