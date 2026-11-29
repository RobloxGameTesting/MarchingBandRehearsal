local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local InstrumentNoteRelay = require(ReplicatedStorage:WaitForChild("InstrumentAudio"):WaitForChild("Client"):WaitForChild("InstrumentNoteRelay"))
local InstrumentSystem = ReplicatedStorage:WaitForChild("InstrumentSystem")
local BassMotion = require(InstrumentSystem:WaitForChild("BassMotion"))
local BassCameraMode = InstrumentSystem:WaitForChild("BassCameraMode")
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

local BassHitLocal = InstrumentSystem:FindFirstChild("BassHitLocal")

if not BassHitLocal then
	BassHitLocal = Instance.new("BindableEvent")
	BassHitLocal.Name = "BassHitLocal"
	BassHitLocal.Parent = InstrumentSystem
end

local v = {
	BassDrum1 = true,
	BassDrum2 = true,
	BassDrum3 = true,
	BassDrum4 = true,
	BassDrum5 = true
}
local v2 = {}
local v3 = {}
local v4 = {}

local function remove(p) -- 5 equivalent calls inferred from this helper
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

local function add(previousCharacter, tool)
	if not tool:IsA("Tool") or not v[tool:GetAttribute("InstrumentId")] or v2[tool] or v3[tool] then
		return
	end

	local v5 = {}
	v3[tool] = v5
	task.spawn(function()
		local handle = tool:WaitForChild("Handle", 5)

		if handle then
			handle:WaitForChild("BassCarrierMount", 5)
		end

		local function stillEquipped() -- 2 equivalent calls inferred from this helper
			local v6

			if v3[tool] == v5 then
				v6 = not v2[tool]

				if v6 then
					if tool.Parent == previousCharacter then
						return previousCharacter.Parent ~= nil
					end

					return false
				end
			else
				return false
			end

			return v6
		end

		local v6 = os.clock() + 5
		local motion = nil

		while stillEquipped() and os.clock() < v6 do -- inferred equivalent call
			motion = BassMotion.Create(previousCharacter, tool)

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

			local v7 = { motion = motion, connections = {} }
			v2[tool] = v7
			local function pose()
				motion:SetPose(tool:GetAttribute("BassPose") or "DrumUp", false, tool:GetAttribute("BassPoseStartedAt"))
			end
			local bassPose = tool:GetAttribute("BassPose") or "DrumUp"
			local bassPoseFrom = tool:GetAttribute("BassPoseFrom")
			local bassTransitionEndsAt = tool:GetAttribute("BassTransitionEndsAt")

			if
				type(bassPoseFrom) == "string"
				and type(bassTransitionEndsAt) == "number"
				and workspace:GetServerTimeNow() < bassTransitionEndsAt
			then
				motion:SetPose(bassPoseFrom, true)
				motion:SetPose(bassPose, false, tool:GetAttribute("BassPoseStartedAt"))
			else
				motion:SetPose(bassPose, true)
			end

			v7.connections[#v7.connections + 1] = tool:GetAttributeChangedSignal("BassPose"):Connect(pose)
			v7.connections[#v7.connections + 1] = tool.AncestryChanged:Connect(function()
				if tool.Parent ~= previousCharacter then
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

	for k, v6 in v2 do
		if v6.motion.character ~= character and v6.motion.character == v5.previousCharacter then
			remove(k) -- inferred equivalent call
		end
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
		for k, v6 in v2 do
			if v6.motion.character == character then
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
	local v5 = v4[player]

	if not v5 then
		return
	end

	v5.added:Disconnect()
	v5.removing:Disconnect()

	for _, connection in v5.character do
		connection:Disconnect()
	end

	for k, v6 in v2 do
		if v6.motion.character == v5.previousCharacter then
			remove(k) -- inferred equivalent call
		end
	end

	v4[player] = nil
end)

for _, v5 in Players:GetPlayers() do
	watchPlayer(v5)
end

BassHitLocal.Event:Connect(function(p, p2, p3)
	local v5 = v2[p]

	if v5 then
		v5.motion:Hit(p2, p3)
	end
end)
InstrumentNoteRelay.ConnectHit("Bass", function(player, p, p2)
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
		if k.Parent == v5.motion.character and v5.motion.character.Parent then
			local v6 = v5.motion.character == LocalPlayer.Character
			local sentCameraMode = v6 and cameraAllowsCrab(v5.motion.character)
				or not v6 and k:GetAttribute("BassCrabEnabled") == true

			if v5.motion.locomotion then
				v5.motion.locomotion:SetCrabEnabled(sentCameraMode)
			end

			if v6 then
				local now = os.clock()

				if v5.sentCameraMode ~= sentCameraMode or not v5.nextCameraReport or v5.nextCameraReport <= now then
					BassCameraMode:FireServer(k, sentCameraMode)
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