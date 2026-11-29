local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer

local InstrumentAudio = ReplicatedStorage:WaitForChild("InstrumentAudio")
local Configs = InstrumentAudio:WaitForChild("Configs")
local InstrumentClient = require(InstrumentAudio.Client:WaitForChild("InstrumentClient"))

local v = {}
local v2 = {
	SnareDrum = "SnareReady",
	TenorDrums = "TenorReady",
	BassDrum1 = "BassReady",
	BassDrum2 = "BassReady",
	BassDrum3 = "BassReady",
	BassDrum4 = "BassReady",
	BassDrum5 = "BassReady",
	MarchingCymbals = "CymbalReady"
}

local v3 = nil
local v4 = nil
local v5 = nil
local v6 = nil

local v7 = nil
local childAddedConnection = nil
local childRemovedConnection = nil
local ancestryChangedConnection = nil
local destroyingConnection = nil
local connection = nil

local flag = false

local function disconnect(connection2): nil -- 5 equivalent calls inferred from this helper
	if connection2 then
		connection2:Disconnect()
	end

	return nil
end

local function getBatteryConfigModule(instrumentId: string)
	local v8 = v[instrumentId]

	if v8 ~= nil then
		return v8 or nil
	end

	local moduleScript = Configs:FindFirstChild(instrumentId)

	if moduleScript then
		if moduleScript:IsA("ModuleScript") then
			local success, result = pcall(require, moduleScript)

			if success then
				if result.AccessMode == "Held" and result.PlayType == "ActionOneShot" then
					v[instrumentId] = moduleScript
					return moduleScript
				end
			else
				warn("[BatteryInstrumentController] Failed to require config:", moduleScript:GetFullName(), result)
			end

			v[instrumentId] = false
			return nil
		end

		warn("[BatteryInstrumentController] Config is not a ModuleScript:", moduleScript:GetFullName())
		v[instrumentId] = false
		return nil
	end

	warn("[BatteryInstrumentController] No config ModuleScript found for InstrumentId:", instrumentId)
	v[instrumentId] = false
	return nil
end

local function getBatteryConfigForTool(tool) -- 1 equivalent call inferred from this helper
	if not tool:IsA("Tool") then
		return nil
	end

	local instrumentId = tool:GetAttribute("InstrumentId")

	if typeof(instrumentId) == "string" and instrumentId ~= "" then
		return getBatteryConfigModule(instrumentId)
	end

	return nil
end

local function getEquippedBatteryTool()
	local character = LocalPlayer.Character

	if not character then
		return nil, nil
	end

	for _, tool in ipairs(character:GetChildren()) do
		if not tool:IsA("Tool") then
			continue
		end

		local batteryConfigForTool = getBatteryConfigForTool(tool) -- inferred equivalent call

		if batteryConfigForTool then
			return tool, batteryConfigForTool
		end
	end

	return nil, nil
end

local syncActiveTool

local function queueSync() -- 2 equivalent calls inferred from this helper
	if flag then
		return
	end

	flag = true
	task.defer(function()
		flag = false
		syncActiveTool()
	end)
end

local function disconnectActiveToolWatchers() -- 2 equivalent calls inferred from this helper
	ancestryChangedConnection = disconnect(ancestryChangedConnection) -- inferred equivalent call
	destroyingConnection = disconnect(destroyingConnection) -- inferred equivalent call
	connection = disconnect(connection) -- inferred equivalent call
end

local function stopPlayback() -- 2 equivalent calls inferred from this helper
	if v3 then
		v3:Stop()
		v3 = nil
	end
end

local function stopActiveClient() -- 3 equivalent calls inferred from this helper
	disconnectActiveToolWatchers() -- inferred equivalent call
	stopPlayback() -- inferred equivalent call

	if v4 then
		v4:Stop()
		v4 = nil
	end

	v5 = nil
	v6 = nil
end

local function watchActiveTool(instance)
	disconnectActiveToolWatchers() -- inferred equivalent call
	ancestryChangedConnection = instance.AncestryChanged:Connect(function()
		if flag then
			return
		end

		flag = true
		task.defer(function()
			flag = false
			syncActiveTool()
		end)
	end)

	destroyingConnection = instance.Destroying:Connect(function()
		if flag then
			return
		end

		flag = true
		task.defer(function()
			flag = false
			syncActiveTool()
		end)
	end)

	local v8 = v2[instance:GetAttribute("InstrumentId")]

	if v8 then
		connection = instance:GetAttributeChangedSignal(v8):Connect(queueSync)
	end
end

local function startClientForTool(equippedBatteryTool, p)
	if v5 ~= equippedBatteryTool then
		stopActiveClient() -- inferred equivalent call
		v5 = equippedBatteryTool
		v6 = p
		watchActiveTool(equippedBatteryTool)
	end

	local v8 = v2[equippedBatteryTool:GetAttribute("InstrumentId")]

	if v8 and equippedBatteryTool:GetAttribute(v8) ~= true then
		stopPlayback() -- inferred equivalent call

		if not v4 then
			v4 = InstrumentClient.new(equippedBatteryTool, p)
			v4:PrepareBatteryVoices()
		end
	elseif not v3 then
		v3 = v4 or InstrumentClient.new(equippedBatteryTool, p)
		v4 = nil
		v3:Start()
	end
end

syncActiveTool = function()
	local equippedBatteryTool, v8 = getEquippedBatteryTool()

	if equippedBatteryTool and v8 then
		startClientForTool(equippedBatteryTool, v8)
		return
	end

	stopActiveClient() -- inferred equivalent call
end

local function bindCharacter(p)
	v7 = p
	childAddedConnection = disconnect(childAddedConnection) -- inferred equivalent call
	childRemovedConnection = disconnect(childRemovedConnection) -- inferred equivalent call

	if not v7 then
		return
	end

	local function onChildChanged(tool)
		if tool:IsA("Tool") then
			if flag then
				return
			end

			flag = true
			task.defer(function()
				flag = false
				syncActiveTool()
			end)
		end
	end

	childAddedConnection = v7.ChildAdded:Connect(onChildChanged)
	childRemovedConnection = v7.ChildRemoved:Connect(onChildChanged)
end

bindCharacter(LocalPlayer.Character)

LocalPlayer.CharacterAdded:Connect(function(character)
	bindCharacter(character)
	queueSync() -- inferred equivalent call
end)

LocalPlayer.CharacterRemoving:Connect(function(character)
	if character == v7 then
		stopActiveClient() -- inferred equivalent call
		bindCharacter(nil)
	end
end)
queueSync() -- inferred equivalent call