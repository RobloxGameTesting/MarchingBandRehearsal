local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local ConductingSystem = ReplicatedStorage:WaitForChild("ConductingSystem")
local Patterns = require(ConductingSystem:WaitForChild("Patterns"))
local Request = ConductingSystem:WaitForChild("Request")
local RehearsalUI = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RehearsalUI"))

local v = Patterns.DefaultBPM
local v2 = Patterns.DefaultMeter
local v3 = false
local v4 = nil
local conductingGui = nil
local bpm = nil
local v5 = nil
local v6 = nil
local v7 = nil
local beatCount = nil
local v8 = nil
local v9 = false
local v10 = nil
local clonesByMeter = {}
local connections = {}
local connections2 = {}
local count = 0
local count2 = 0
local flag = false
local v11 = false
local lastTime = -1e999

local function finite(value): boolean -- 6 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and math.abs(value) < 1e999
end

local function validMeter(meter): boolean -- 1 equivalent call inferred from this helper
	return type(meter) == "string" and Patterns.BeatsPerBar[meter] ~= nil
end

local function disconnectAll(connections3) -- 3 equivalent calls inferred from this helper
	for _, connection in ipairs(connections3) do
		connection:Disconnect()
	end

	table.clear(connections3)
end

local function usable() -- 5 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local v12 = v4

	if not v12 then
		return v12
	end

	if v4.Parent == character then
		if humanoid then
			if humanoid.Health > 0 then
				return humanoid.RigType == Enum.HumanoidRigType.R6
			end

			return false
		end

		return humanoid
	end

	return false
end

local function readState()
	local conductingState = LocalPlayer:GetAttribute("ConductingState")

	if type(conductingState) ~= "string" then
		return nil
	end

	local success, result = pcall(HttpService.JSONDecode, HttpService, conductingState)

	if
		success
		and type(result) == "table"
		and finite(result.BPM) -- inferred equivalent call
		and validMeter(result.Meter) -- inferred equivalent call
		and type(result.Playing) == "boolean"
	then
		return result
	end

	return nil
end

local function updateBeat()
	if not beatCount then
		return
	end

	local v12 = v8
	local v13 = v12 and v12.Playing

	if v13 then
		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		v13 = v4

		if v13 then
			if v4.Parent == character then
				if humanoid then
					if humanoid.Health > 0 then
						v13 = humanoid.RigType == Enum.HumanoidRigType.R6
					else
						v13 = false
					end
				else
					v13 = humanoid
				end
			else
				v13 = false
			end
		end

		if v13 then
			v13 = finite(v12.Epoch) and finite(v12.Phase) -- inferred equivalent call
		end
	end

	beatCount.Visible = v13 == true

	if not v13 then
		return
	end

	local v14 = math.floor((v12.Phase + math.max(0, workspace:GetServerTimeNow() - v12.Epoch) * v12.BPM / 60) % Patterns.BeatsPerBar[v12.Meter]) + 1
	beatCount.Text = tostring(v14)
end

local function ownMetronome()
	local droppedSpeakers = workspace:FindFirstChild("DroppedSpeakers")
	local model = droppedSpeakers and droppedSpeakers:FindFirstChild("Speaker_" .. LocalPlayer.UserId)
	local v12 = model
		and model:IsA("Model")
		and model.PrimaryPart
		and model:GetAttribute("OwnerUserId") == LocalPlayer.UserId
	local speakerMetronomeState = LocalPlayer:GetAttribute("SpeakerMetronomeState")

	if not v12 or type(speakerMetronomeState) ~= "string" then
		return nil, v12
	end

	local success, result = pcall(HttpService.JSONDecode, HttpService, speakerMetronomeState)

	if success and type(result) == "table" and finite(result.BPM) and finite(result.Epoch) then -- inferred equivalent call
		return result, v12
	end

	return nil, v12
end

local function refresh()
	if not conductingGui then
		return
	end

	conductingGui.Enabled = LocalPlayer:GetAttribute("UIHidden") ~= true
	updateBeat()

	if v9 or not bpm:IsFocused() then
		bpm.Text = tostring(v)
	end

	bpm.TextEditable = not v9
	bpm.TextColor3 = v9 and RehearsalUI.Muted or RehearsalUI.Text
	v7.Visible = LocalPlayer:GetAttribute("OwnsSpeaker") == true
	v7.Text = v10 or "sync with speaker"
	RehearsalUI.SetSelected(v7, v9)

	for k, v12 in pairs(clonesByMeter) do
		RehearsalUI.SetSelected(v12, k == v2)
	end

	local v12 = usable() -- inferred equivalent call
	local v13 = { v5, v6 }

	for _, v14 in ipairs(v13) do
		v14.BackgroundTransparency = v12 and 0.5 or 0.75
		v14.Active = v12 and true or false
		v14.Icon.ImageTransparency = v12 and 0 or 0.5
	end
end

local function syncState()
	local v12 = readState()
	v8 = v12

	if v12 then
		v3 = v12.Playing or v12.Armed == true
		v9 = v12.Synced == true

		if v12.Meter == v2 and (v9 or v12.BPM == v) then
			v11 = false
		end

		if v9 then
			v = v12.BPM
		end

		if not v11 then
			v = v9 and v12.BPM or Patterns.ClampBPM(v12.BPM)
			v2 = v12.Meter
		end
	else
		v3 = false
	end

	refresh()
end

local function cancelQueued() -- 3 equivalent calls inferred from this helper
	count2 += 1
	flag = false
end

local function send(p) -- 4 equivalent calls inferred from this helper
	if not usable() then -- inferred equivalent call
		return
	end

	lastTime = os.clock()
	Request:FireServer(p, v, v2)
end

local function queueUpdate()
	if not usable() then -- inferred equivalent call
		return
	end

	v11 = true

	if flag then
		return
	end

	local v12 = math.max(0, 0.2 - (os.clock() - lastTime))

	if v12 == 0 then
		send("Update") -- inferred equivalent call
	else
		flag = true
		local v13 = count2
		local v14 = count
		task.delay(v12, function()
			if v14 ~= count or v13 ~= count2 then
				return
			end

			flag = false
			send("Update") -- inferred equivalent call
		end)
	end
end

local function setBPM(text) -- 2 equivalent calls inferred from this helper
	if v9 then
		refresh()
		return
	end

	if finite(text) then -- inferred equivalent call
		local clampBPM = Patterns.ClampBPM(text)

		if clampBPM ~= v then
			v = clampBPM
			queueUpdate()
		end
	end

	if bpm then
		bpm.Text = tostring(v)
	end

	refresh()
end

local function closePanel()
	count += 1
	cancelQueued() -- inferred equivalent call
	disconnectAll(connections) -- inferred equivalent call

	if conductingGui then
		conductingGui:Destroy()
	end

	conductingGui = nil
	v4 = nil
	bpm = nil
	v5 = nil
	v6 = nil
	v7 = nil
	v9 = false
	v10 = nil
	beatCount = nil
	v8 = nil
	table.clear(clonesByMeter)
	v11 = false
	v3 = false
end

local StarterGui = game:GetService("StarterGui")
local ConductingHUD = StarterGui:WaitForChild("ConductingHUD")

local function openPanel(child)
	if v4 == child and conductingGui then
		return
	end

	closePanel()
	v4 = child
	local v12 = readState()
	v8 = v12

	if v12 then
		v9 = v12.Synced == true
		v = v9 and v12.BPM or Patterns.ClampBPM(v12.BPM)
		local meter = v12.Meter
		local playing = v12.Playing or v12.Armed == true
		v2 = meter
		v3 = playing
	end

	conductingGui = ConductingHUD:Clone()
	local v13 = conductingGui
	conductingGui.Name = "ConductingGui"
	v13.Enabled = true
	conductingGui.Parent = PlayerGui
	local controls = conductingGui.Controls
	RehearsalUI.AutoScale(controls, { ReserveX = 100 })
	beatCount = controls.BeatCount
	local v14 = beatCount
	beatCount.Text = ""
	v14.Visible = false
	local meter = controls.Meters.Meter
	meter.Parent = nil

	for i, meter2 in ipairs(Patterns.Meters) do
		local clone = meter:Clone()
		clone.Name = "Meter" .. meter2:gsub("/", "_")
		clone.Text = meter2
		clone.LayoutOrder = i
		clone.Parent = controls.Meters
		RehearsalUI.BindButtonFeedback(clone)
		clonesByMeter[meter2] = clone
		table.insert(connections, clone.Activated:Connect(function()
			if v2 ~= meter2 then
				v2 = meter2
				queueUpdate()
				refresh()
			end
		end))
	end

	bpm = controls.BPM
	local start = controls.Start
	local stop = controls.Stop
	local syncMetronome = controls.SyncMetronome
	v5 = start
	v6 = stop
	v7 = syncMetronome

	for _, v15 in { v5, v6, v7 } do
		RehearsalUI.BindButtonFeedback(v15)
	end

	table.insert(connections, v7.Activated:Connect(function()
		if LocalPlayer:GetAttribute("OwnsSpeaker") == true and usable() then -- inferred equivalent call
			cancelQueued() -- inferred equivalent call
			v10 = nil

			if not v9 then
				local v15, v16 = ownMetronome()

				if not v15 or v15.Running ~= true then
					v10 = v16 and "Start met" or "Place met"
					refresh()
					local v17 = count
					task.delay(1.5, function()
						if v17 == count then
							v10 = nil
							refresh()
						end
					end)
					return
				end
			end

			v11 = false
			send(v9 and "Unsync" or "Sync") -- inferred equivalent call
			local v15 = count
			task.delay(1, function()
				if v15 == count then
					syncState()
				end
			end)
		end
	end))
	table.insert(connections, bpm.FocusLost:Connect(function()
		setBPM(tonumber(bpm.Text)) -- inferred equivalent call
	end))
	local function setPlaying(p)
		if not usable() then -- inferred equivalent call
			return
		end

		setBPM(tonumber(bpm.Text)) -- inferred equivalent call
		cancelQueued() -- inferred equivalent call
		v3 = p
		send(p and "Start" or "Stop") -- inferred equivalent call
		refresh()
		local v15 = count

		task.delay(1, function()
			if v15 == count then
				syncState()
			end
		end)
	end
	table.insert(connections, v5.Activated:Connect(function()
		setPlaying(true)
	end))
	table.insert(connections, v6.Activated:Connect(function()
		setPlaying(false)
	end))
	local function layout() -- 1 equivalent call inferred from this helper
		controls.Position = UDim2.new(0.5, 0, 1, UserInputService.TouchEnabled and -90 or -100)
	end
	table.insert(connections, UserInputService:GetPropertyChangedSignal("TouchEnabled"):Connect(layout))
	table.insert(connections, LocalPlayer:GetAttributeChangedSignal("UIHidden"):Connect(refresh))
	table.insert(connections, LocalPlayer:GetAttributeChangedSignal("ConductingState"):Connect(syncState))
	table.insert(connections, RunService.PreSimulation:Connect(updateBeat))
	table.insert(connections, LocalPlayer:GetAttributeChangedSignal("SpeakerMetronomeState"):Connect(refresh))
	table.insert(connections, LocalPlayer:GetAttributeChangedSignal("OwnsSpeaker"):Connect(refresh))
	table.insert(connections, child.Unequipped:Connect(closePanel))
	local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		table.insert(connections, humanoid.Died:Connect(closePanel))
	end

	layout() -- inferred equivalent call
	refresh()
end

local function isConductingTool(tool) -- 2 equivalent calls inferred from this helper
	return tool:IsA("Tool") and tool:GetAttribute("ConductingTool") == true
end

local function bindCharacter(character)
	closePanel()
	disconnectAll(connections2) -- inferred equivalent call
	table.insert(connections2, character.ChildAdded:Connect(function(child)
		if isConductingTool(child) then -- inferred equivalent call
			openPanel(child)
		end
	end))
	table.insert(connections2, character.ChildRemoved:Connect(function(child)
		if child == v4 then
			closePanel()
		end
	end))

	for _, child in ipairs(character:GetChildren()) do
		if isConductingTool(child) then -- inferred equivalent call
			openPanel(child)
			break
		end
	end
end

LocalPlayer.CharacterAdded:Connect(bindCharacter)
LocalPlayer.CharacterRemoving:Connect(function()
	closePanel()
	disconnectAll(connections2) -- inferred equivalent call
end)

if LocalPlayer.Character then
	bindCharacter(LocalPlayer.Character)
end