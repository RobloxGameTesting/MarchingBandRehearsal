local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer

local InstrumentAudio = ReplicatedStorage:WaitForChild("InstrumentAudio")
local Configs = InstrumentAudio:WaitForChild("Configs")
local WindClient = require(InstrumentAudio.Client:WaitForChild("WindClient"))
local WindPose = require(ReplicatedStorage:WaitForChild("InstrumentSystem"):WaitForChild("WindPose"))

local v = {}

local v2 = nil
local v3 = nil
local v4 = nil

local v5 = nil
local childAddedConnection = nil
local childRemovedConnection = nil
local v6 = nil
local childAddedConnection2 = nil
local childRemovedConnection2 = nil

local ancestryChangedConnection = nil
local destroyingConnection = nil
local connections = {}

local flag = false

local function disconnect(connection): nil -- 14 equivalent calls inferred from this helper
	if connection then
		connection:Disconnect()
	end

	return nil
end

local function getWindConfigModule(instrumentId: string)
	local v7 = v[instrumentId]

	if v7 ~= nil then
		return v7 or nil
	end

	local moduleScript = Configs:FindFirstChild(instrumentId)

	if moduleScript then
		if moduleScript:IsA("ModuleScript") then
			local success, result = pcall(require, moduleScript)

			if success then
				if result.PlayType == "WindSustain" then
					v[instrumentId] = moduleScript
					return moduleScript
				end
			else
				warn("[WindInstrumentController] Failed to require config:", moduleScript:GetFullName(), result)
			end

			v[instrumentId] = false
			return nil
		end

		warn("[WindInstrumentController] Config is not a ModuleScript:", moduleScript:GetFullName())
		v[instrumentId] = false
		return nil
	end

	warn("[WindInstrumentController] No config ModuleScript found for InstrumentId:", instrumentId)
	v[instrumentId] = false
	return nil
end

local function getWindConfigForTool(tool) -- 1 equivalent call inferred from this helper
	if not tool:IsA("Tool") then
		return nil
	end

	local instrumentId = tool:GetAttribute("InstrumentId")

	if typeof(instrumentId) == "string" and instrumentId ~= "" then
		return getWindConfigModule(instrumentId)
	end

	return nil
end

local function getEquippedWindTool()
	local character = LocalPlayer.Character

	if not character then
		return nil, nil
	end

	for _, tool in ipairs(character:GetChildren()) do
		if not tool:IsA("Tool") then
			continue
		end

		local windConfigForTool = getWindConfigForTool(tool) -- inferred equivalent call

		if windConfigForTool then
			return tool, windConfigForTool
		end
	end

	return nil, nil
end

local syncActiveTool

local function queueSync() -- 5 equivalent calls inferred from this helper
	if flag then
		return
	end

	flag = true
	task.defer(function()
		flag = false
		syncActiveTool()
	end)
end

local function disconnectActiveToolWatchers()
	ancestryChangedConnection = disconnect(ancestryChangedConnection) -- inferred equivalent call
	destroyingConnection = disconnect(destroyingConnection) -- inferred equivalent call

	for _, connection in connections do
		connection:Disconnect()
	end

	table.clear(connections)
end

local function stopPlayback() -- 4 equivalent calls inferred from this helper
	if v2 then
		v2:Stop()
		v2 = nil
	end
end

local function stopActiveClient() -- 3 equivalent calls inferred from this helper
	disconnectActiveToolWatchers()
	stopPlayback() -- inferred equivalent call
	v3 = nil
	v4 = nil
end

local function watchActiveTool(instance)
	disconnectActiveToolWatchers()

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

	for _, v7 in { "WindReady", "WindLocalReady", "WindLocalPose" } do
		table.insert(connections, instance:GetAttributeChangedSignal(v7):Connect(function()
			if not WindPose.CanPlay(instance, true) then
				stopPlayback() -- inferred equivalent call
			end

			queueSync() -- inferred equivalent call
		end))
	end

	local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		table.insert(connections, humanoid.Died:Connect(stopPlayback))
	end
end

local function startClientForTool(p, p2, flag2: boolean?)
	if v3 ~= p then
		stopActiveClient() -- inferred equivalent call
		v3 = p
		v4 = p2
		watchActiveTool(p)
	end

	if WindPose.CanPlay(p, true) then
		if flag2 then
			stopPlayback() -- inferred equivalent call
		end

		if not v2 then
			v2 = WindClient.new(p, p2)
			v2:Start()
		end
	else
		stopPlayback() -- inferred equivalent call
	end
end

syncActiveTool = function()
	local equippedWindTool, v7 = getEquippedWindTool()

	if equippedWindTool and v7 then
		startClientForTool(equippedWindTool, v7)
		return
	end

	stopActiveClient() -- inferred equivalent call
end

local function bindContainer(instance, p: string)
	if instance == nil then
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

	if p == "backpack" then
		childAddedConnection = disconnect(childAddedConnection) -- inferred equivalent call
		childRemovedConnection = disconnect(childRemovedConnection) -- inferred equivalent call
		childAddedConnection = instance.ChildAdded:Connect(onChildChanged)
		childRemovedConnection = instance.ChildRemoved:Connect(onChildChanged)
	else
		childAddedConnection2 = disconnect(childAddedConnection2) -- inferred equivalent call
		childRemovedConnection2 = disconnect(childRemovedConnection2) -- inferred equivalent call
		childAddedConnection2 = instance.ChildAdded:Connect(onChildChanged)
		childRemovedConnection2 = instance.ChildRemoved:Connect(onChildChanged)
	end
end

local function bindBackpack(backpack) -- 3 equivalent calls inferred from this helper
	v5 = backpack
	childAddedConnection = disconnect(childAddedConnection) -- inferred equivalent call
	childRemovedConnection = disconnect(childRemovedConnection) -- inferred equivalent call

	if v5 then
		local v7 = v5

		if v7 == nil then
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

		childAddedConnection = disconnect(childAddedConnection) -- inferred equivalent call
		childRemovedConnection = disconnect(childRemovedConnection) -- inferred equivalent call
		childAddedConnection = v7.ChildAdded:Connect(onChildChanged)
		childRemovedConnection = v7.ChildRemoved:Connect(onChildChanged)
	end
end

local function bindCharacter(character) -- 3 equivalent calls inferred from this helper
	v6 = character
	childAddedConnection2 = disconnect(childAddedConnection2) -- inferred equivalent call
	childRemovedConnection2 = disconnect(childRemovedConnection2) -- inferred equivalent call

	if v6 then
		local v7 = v6

		if v7 == nil then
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

		childAddedConnection2 = disconnect(childAddedConnection2) -- inferred equivalent call
		childRemovedConnection2 = disconnect(childRemovedConnection2) -- inferred equivalent call
		childAddedConnection2 = v7.ChildAdded:Connect(onChildChanged)
		childRemovedConnection2 = v7.ChildRemoved:Connect(onChildChanged)
	end
end

local function restartActiveClientForUi()
	if not (LocalPlayer:GetAttribute("UIHidden") ~= true and (v3 and v4) and v3.Parent == LocalPlayer.Character) then
		return
	end

	startClientForTool(v3, v4, true)
end

bindBackpack(LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:WaitForChild("Backpack")) -- inferred equivalent call
bindCharacter(LocalPlayer.Character) -- inferred equivalent call

LocalPlayer.CharacterAdded:Connect(function(character)
	bindCharacter(character) -- inferred equivalent call
	queueSync() -- inferred equivalent call
end)

LocalPlayer.CharacterRemoving:Connect(function(character)
	if character == v6 then
		stopActiveClient() -- inferred equivalent call
		bindCharacter(nil) -- inferred equivalent call
	end
end)

LocalPlayer.ChildAdded:Connect(function(backpack)
	if backpack:IsA("Backpack") then
		bindBackpack(backpack) -- inferred equivalent call
		queueSync() -- inferred equivalent call
	end
end)

LocalPlayer.ChildRemoved:Connect(function(child)
	if child == v5 then
		bindBackpack(nil) -- inferred equivalent call
		queueSync() -- inferred equivalent call
	end
end)

LocalPlayer:GetAttributeChangedSignal("UIHidden"):Connect(function()
	if LocalPlayer:GetAttribute("UIHidden") == true then
		return
	end

	if v3 then
		if not (v4 and v3.Parent == LocalPlayer.Character) then
			return
		end

		startClientForTool(v3, v4, true)
	end
end)
queueSync() -- inferred equivalent call