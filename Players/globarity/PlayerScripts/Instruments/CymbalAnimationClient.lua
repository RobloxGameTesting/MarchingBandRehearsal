local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local InstrumentNoteRelay = require(ReplicatedStorage:WaitForChild("InstrumentAudio"):WaitForChild("Client"):WaitForChild("InstrumentNoteRelay"))
local InstrumentSystem = ReplicatedStorage:WaitForChild("InstrumentSystem")
local CymbalMotion = require(InstrumentSystem:WaitForChild("CymbalMotion"))
local CymbalCameraMode = InstrumentSystem:WaitForChild("CymbalCameraMode")
local LocalPlayer = Players.LocalPlayer

local function cameraAllowsCrab(character): boolean
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local currentCamera = workspace.CurrentCamera

	if
		not humanoid
		or humanoid.Health <= 0
		or not currentCamera
		or currentCamera.CameraType == Enum.CameraType.Scriptable
	then
		return false
	end

	local cameraSubject = currentCamera.CameraSubject

	if not (cameraSubject and cameraSubject:IsDescendantOf(character)) then
		return false
	end

	if not (LocalPlayer:GetAttribute("MobileShiftLockEnabled") ~= true and LocalPlayer:GetAttribute("GamepadShiftLockEnabled") ~= true and LocalPlayer:GetAttribute("DesktopShiftLockEnabled") ~= true) then
		return true
	end

	return LocalPlayer:GetAttribute("FirstPersonCameraEnabled") == true
end

local CymbalHitLocal = InstrumentSystem:FindFirstChild("CymbalHitLocal")

if not CymbalHitLocal then
	CymbalHitLocal = Instance.new("BindableEvent")
	CymbalHitLocal.Name = "CymbalHitLocal"
	CymbalHitLocal.Parent = InstrumentSystem
end

local v = { MarchingCymbals = true }
local v2 = {}
local v3 = {}
local v4 = {}

local function remove(p) -- 4 equivalent calls inferred from this helper
	v3[p] = nil
	local v5 = v2[p]

	if v5 then
		v2[p] = nil

		for _, connection in v5.connections do
			connection:Disconnect()
		end

		v5.motion:Destroy()
	end
end

local function clearCharacter(p)
	for k, v5 in v3 do
		if v5.character == p then
			v3[k] = nil
		end
	end

	for k, v5 in v2 do
		if v5.motion.character == p then
			remove(k) -- inferred equivalent call
		end
	end
end

local function add(previousCharacter, tool)
	if not tool:IsA("Tool") or not v[tool:GetAttribute("InstrumentId")] or v2[tool] or v3[tool] then
		return
	end

	local v5 = { character = previousCharacter }
	v3[tool] = v5
	task.spawn(function()
		local function stillEquipped() -- 3 equivalent calls inferred from this helper
			local humanoid = previousCharacter:FindFirstChildOfClass("Humanoid")
			local v6

			if v3[tool] == v5 then
				v6 = not v2[tool]

				if v6 then
					if tool.Parent == previousCharacter and previousCharacter.Parent ~= nil then
						return not humanoid or humanoid.Health > 0
					end

					return false
				end
			else
				return false
			end

			return v6
		end

		local handle = tool:WaitForChild("Handle", 5)

		if handle and stillEquipped() then -- inferred equivalent call
			handle:WaitForChild("CymbalCarrierMount", 5)
		end

		local v6 = os.clock() + 5
		local motion = nil

		while stillEquipped() and os.clock() < v6 do -- inferred equivalent call
			local humanoid = previousCharacter:FindFirstChildOfClass("Humanoid")

			if humanoid and humanoid.Health > 0 then
				motion = CymbalMotion.Create(previousCharacter, tool)
			end

			if motion then
				break
			end

			local v7 = v6 - os.clock()

			if v7 <= 0 then
				break
			end

			task.wait((math.min(0.1, v7)))
		end

		if stillEquipped() then -- inferred equivalent call
			v3[tool] = nil

			if not motion then
				return
			end

			local humanoid = previousCharacter:FindFirstChildOfClass("Humanoid")

			if not humanoid or humanoid.Health <= 0 then
				motion:Destroy()
				return
			end

			local v7 = { motion = motion, humanoid = humanoid, connections = {} }
			v2[tool] = v7
			v7.connections[#v7.connections + 1] = humanoid.Died:Connect(function()
				if v2[tool] == v7 then
					remove(tool) -- inferred equivalent call
				end
			end)
			local function pose()
				motion:SetPose(
					tool:GetAttribute("CymbalPose") or "DrumDown",
					false,
					tool:GetAttribute("CymbalPoseStartedAt")
				)
			end
			local cymbalPose = tool:GetAttribute("CymbalPose") or "DrumDown"
			local cymbalPoseFrom = tool:GetAttribute("CymbalPoseFrom")
			local cymbalTransitionEndsAt = tool:GetAttribute("CymbalTransitionEndsAt")

			if
				type(cymbalPoseFrom) == "string"
				and type(cymbalTransitionEndsAt) == "number"
				and workspace:GetServerTimeNow() < cymbalTransitionEndsAt
			then
				motion:SetPose(cymbalPoseFrom, true)
				motion:SetPose(cymbalPose, false, tool:GetAttribute("CymbalPoseStartedAt"))
			else
				motion:SetPose(cymbalPose, true)
			end

			v7.connections[#v7.connections + 1] = tool:GetAttributeChangedSignal("CymbalPose"):Connect(pose)
			v7.connections[#v7.connections + 1] = tool.AncestryChanged:Connect(function()
				if v2[tool] == v7 and tool.Parent ~= previousCharacter then
					remove(tool) -- inferred equivalent call
				end
			end)
		else
			if motion then
				motion:Destroy()
			end

			if v3[tool] == v5 then
				v3[tool] = nil
			end
		end
	end)
end

local function watchCharacter(player, character)
	local v5 = v4[player]

	for _, connection in v5.character do
		connection:Disconnect()
	end

	v5.character = {}

	if v5.previousCharacter and v5.previousCharacter ~= character then
		clearCharacter(v5.previousCharacter)
	end

	v5.previousCharacter = character
	v5.character[#v5.character + 1] = character.ChildAdded:Connect(function(child)
		add(character, child)
	end)
	v5.character[#v5.character + 1] = character.ChildRemoved:Connect(remove)

	for _, child in character:GetChildren() do
		add(character, child)
	end
end

local function watchPlayer(player)
	local v5 = { character = {} }
	v4[player] = v5
	v5.added = player.CharacterAdded:Connect(function(character)
		watchCharacter(player, character)
	end)
	v5.removing = player.CharacterRemoving:Connect(function(character)
		clearCharacter(character)

		if v5.previousCharacter == character then
			for _, connection in v5.character do
				connection:Disconnect()
			end

			v5.character = {}
			v5.previousCharacter = nil
		end
	end)

	if player.Character then
		watchCharacter(player, player.Character)
	end
end

Players.PlayerAdded:Connect(watchPlayer)
Players.PlayerRemoving:Connect(function(player)
	local v5 = v4[player]

	if not v5 then
		return
	end

	v5.added:Disconnect()
	v5.removing:Disconnect()

	for _, connection in v5.character do
		connection:Disconnect()
	end

	if v5.previousCharacter then
		clearCharacter(v5.previousCharacter)
	end

	v4[player] = nil
end)

for _, v5 in Players:GetPlayers() do
	watchPlayer(v5)
end

CymbalHitLocal.Event:Connect(function(p, p2, p3)
	local v5 = v2[p]

	if v5 then
		v5.motion:Hit(p2, p3)
	end
end)
InstrumentNoteRelay.ConnectHit("Cymbal", function(player, p, p2)
	if player == Players.LocalPlayer or not player.Character then
		return
	end

	for k, v5 in v2 do
		if k.Parent == player.Character then
			v5.motion:Hit(p, p2)
			break
		end
	end
end)

RunService.PreSimulation:Connect(function(dt)
	for k, v5 in v2 do
		if k.Parent == v5.motion.character and v5.motion.character.Parent and not (v5.humanoid.Health <= 0) then
			local v6 = v5.motion.character == LocalPlayer.Character
			local sentCameraMode = v6 and cameraAllowsCrab(v5.motion.character)
				or not v6 and k:GetAttribute("CymbalCrabEnabled") == true

			if v5.motion.locomotion then
				v5.motion.locomotion:SetCrabEnabled(sentCameraMode)
			end

			if v6 then
				local now = os.clock()

				if v5.sentCameraMode ~= sentCameraMode or not v5.nextCameraReport or v5.nextCameraReport <= now then
					CymbalCameraMode:FireServer(k, sentCameraMode)
					v5.sentCameraMode = sentCameraMode
					v5.nextCameraReport = now + 1
				end
			end

			v5.motion:Step(dt)
		else
			remove(k) -- inferred equivalent call
		end
	end
end)