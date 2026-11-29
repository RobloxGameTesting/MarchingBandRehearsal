local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local InstrumentNoteRelay = require(ReplicatedStorage:WaitForChild("InstrumentAudio"):WaitForChild("Client"):WaitForChild("InstrumentNoteRelay"))
local InstrumentSystem = ReplicatedStorage:WaitForChild("InstrumentSystem")
local TenorMotion = require(InstrumentSystem:WaitForChild("TenorMotion"))
local TenorCameraMode = InstrumentSystem:WaitForChild("TenorCameraMode")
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

local TenorHitLocal = InstrumentSystem:FindFirstChild("TenorHitLocal")

if not TenorHitLocal then
	TenorHitLocal = Instance.new("BindableEvent")
	TenorHitLocal.Name = "TenorHitLocal"
	TenorHitLocal.Parent = InstrumentSystem
end

local v = {}
local v2 = {}
local v3 = {}

local function remove(p) -- 5 equivalent calls inferred from this helper
	v2[p] = nil
	local v4 = v[p]

	if v4 then
		v[p] = nil

		for _, connection in v4.connections do
			connection:Disconnect()
		end

		v4.motion:Destroy()
	end
end

local function add(previousCharacter, tool)
	if not tool:IsA("Tool") or tool:GetAttribute("InstrumentId") ~= "TenorDrums" or v[tool] or v2[tool] then
		return
	end

	local v4 = {}
	v2[tool] = v4
	task.spawn(function()
		local handle = tool:WaitForChild("Handle", 5)

		if handle then
			handle:WaitForChild("TenorCarrierMount", 5)
		end

		if v2[tool] ~= v4 then
			return
		end

		v2[tool] = nil

		if v[tool] or tool.Parent ~= previousCharacter or not previousCharacter.Parent then
			return
		end

		local motion = TenorMotion.Create(previousCharacter, tool)

		if not motion then
			return
		end

		local v5 = { motion = motion, connections = {} }
		v[tool] = v5
		local function pose()
			motion:SetPose(tool:GetAttribute("TenorPose") or "DrumUp", false, tool:GetAttribute("TenorPoseStartedAt"))
		end
		local tenorPose = tool:GetAttribute("TenorPose") or "DrumUp"
		local tenorPoseFrom = tool:GetAttribute("TenorPoseFrom")
		local tenorTransitionEndsAt = tool:GetAttribute("TenorTransitionEndsAt")

		if
			type(tenorPoseFrom) == "string"
			and type(tenorTransitionEndsAt) == "number"
			and workspace:GetServerTimeNow() < tenorTransitionEndsAt
		then
			motion:SetPose(tenorPoseFrom, true)
			motion:SetPose(tenorPose, false, tool:GetAttribute("TenorPoseStartedAt"))
		else
			motion:SetPose(tenorPose, true)
		end

		v5.connections[#v5.connections + 1] = tool:GetAttributeChangedSignal("TenorPose"):Connect(pose)
		v5.connections[#v5.connections + 1] = tool.AncestryChanged:Connect(function()
			if tool.Parent ~= previousCharacter then
				remove(tool) -- inferred equivalent call
			end
		end)
	end)
end

local function watchCharacter(player, character)
	local v4 = v3[player]

	for _, connection in v4.character do
		connection:Disconnect()
	end

	v4.character = {}

	for k, v5 in v do
		if v5.motion.character ~= character and v5.motion.character == v4.previousCharacter then
			remove(k) -- inferred equivalent call
		end
	end

	v4.previousCharacter = character
	v4.character[#v4.character + 1] = character.ChildAdded:Connect(function(child)
		add(character, child)
	end)
	v4.character[#v4.character + 1] = character.ChildRemoved:Connect(remove)

	for _, child in character:GetChildren() do
		add(character, child)
	end
end

local function watchPlayer(player)
	local v4 = { character = {} }
	v3[player] = v4
	v4.added = player.CharacterAdded:Connect(function(character)
		watchCharacter(player, character)
	end)
	v4.removing = player.CharacterRemoving:Connect(function(character)
		for k, v5 in v do
			if v5.motion.character == character then
				remove(k) -- inferred equivalent call
			end
		end
	end)

	if player.Character then
		watchCharacter(player, player.Character)
	end
end

Players.PlayerAdded:Connect(watchPlayer)
Players.PlayerRemoving:Connect(function(player)
	local v4 = v3[player]

	if not v4 then
		return
	end

	v4.added:Disconnect()
	v4.removing:Disconnect()

	for _, connection in v4.character do
		connection:Disconnect()
	end

	for k, v5 in v do
		if v5.motion.character == v4.previousCharacter then
			remove(k) -- inferred equivalent call
		end
	end

	v3[player] = nil
end)

for _, v4 in Players:GetPlayers() do
	watchPlayer(v4)
end

TenorHitLocal.Event:Connect(function(p, p2, p3)
	local v4 = v[p]

	if v4 then
		v4.motion:Hit(p2, p3)
	end
end)
InstrumentNoteRelay.ConnectHit("Tenor", function(player, p, p2)
	if player == Players.LocalPlayer or not player.Character then
		return
	end

	for k, v4 in v do
		if k.Parent == player.Character then
			v4.motion:Hit(p, p2)
			break
		end
	end
end)

RunService.PreSimulation:Connect(function(dt)
	for k, v4 in v do
		if k.Parent == v4.motion.character and v4.motion.character.Parent then
			local v5 = v4.motion.character == LocalPlayer.Character
			local sentCameraMode = v5 and cameraAllowsCrab(v4.motion.character)
				or not v5 and k:GetAttribute("TenorCrabEnabled") == true

			if v4.motion.locomotion then
				v4.motion.locomotion:SetCrabEnabled(sentCameraMode)
			end

			if v5 then
				local now = os.clock()

				if v4.sentCameraMode ~= sentCameraMode or not v4.nextCameraReport or v4.nextCameraReport <= now then
					TenorCameraMode:FireServer(k, sentCameraMode)
					v4.sentCameraMode = sentCameraMode
					v4.nextCameraReport = now + 1
				end
			end

			v4.motion:Step(dt)
		else
			remove(k) -- inferred equivalent call
		end
	end
end)