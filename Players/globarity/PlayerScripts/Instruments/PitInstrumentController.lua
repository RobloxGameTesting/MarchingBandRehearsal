local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")

local LocalPlayer = Players.LocalPlayer
local RehearsalUI = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RehearsalUI"))

local InstrumentAudio = ReplicatedStorage:WaitForChild("InstrumentAudio")
local Configs = InstrumentAudio:WaitForChild("Configs")
local Remotes = InstrumentAudio:WaitForChild("Remotes")

local PlaceInstrument = Remotes:WaitForChild("PlaceInstrument")
local EnterInstrumentMode = Remotes:WaitForChild("EnterInstrumentMode")
local ExitInstrumentMode = Remotes:WaitForChild("ExitInstrumentMode")

local InstrumentClient = require(InstrumentAudio.Client:WaitForChild("InstrumentClient"))

local v = {}

local v2 = nil
local v3 = nil

local v4 = nil
local v5 = nil
local v6 = nil
local v7 = nil
local v8 = nil
local v9 = {}
local flag = false

local v10 = nil
local v11 = nil

local v12 = nil
local childAddedConnection = nil
local childRemovedConnection = nil
local ancestryChangedConnection = nil
local destroyingConnection = nil

local flag2 = false

local function disconnect(connection): nil -- 4 equivalent calls inferred from this helper
	if connection then
		connection:Disconnect()
	end

	return nil
end

local function destroyGui(instance): nil -- 10 equivalent calls inferred from this helper
	if instance then
		instance:Destroy()
	end

	return nil
end

local function destroyNamedGui(childName: string) -- 1 equivalent call inferred from this helper
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")

	if not playerGui then
		return
	end

	local child = playerGui:FindFirstChild(childName)

	if child then
		child:Destroy()
	end
end

local function getPlayerGui() -- 2 equivalent calls inferred from this helper
	return LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui")
end

local function getToolStorage() -- 1 equivalent call inferred from this helper
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")

	if not playerGui then
		return nil
	end

	local pitToolStorage = playerGui:FindFirstChild("_PitToolStorage")

	if pitToolStorage and pitToolStorage:IsA("Folder") then
		return pitToolStorage
	end

	return nil
end

local function getPitConfigModule(childName: string)
	local v13 = v[childName]

	if v13 ~= nil then
		return v13 or nil
	end

	local moduleScript = Configs:FindFirstChild(childName)

	if moduleScript then
		if moduleScript:IsA("ModuleScript") then
			local success, result = pcall(require, moduleScript)

			if success then
				if result.AccessMode == "Placed" then
					v[childName] = moduleScript
					return moduleScript
				end
			else
				warn("[PitInstrumentController] Failed to require config:", moduleScript:GetFullName(), result)
			end

			v[childName] = false
			return nil
		end

		warn("[PitInstrumentController] Config is not a ModuleScript:", moduleScript:GetFullName())
		v[childName] = false
		return nil
	end

	warn("[PitInstrumentController] No config ModuleScript found for InstrumentId:", childName)
	v[childName] = false
	return nil
end

local function getPitConfigForTool(tool) -- 1 equivalent call inferred from this helper
	if not tool:IsA("Tool") then
		return nil
	end

	local instrumentId = tool:GetAttribute("InstrumentId")

	if typeof(instrumentId) == "string" and instrumentId ~= "" then
		return getPitConfigModule(instrumentId)
	end

	return nil
end

local function findPitToolInContainer(instance, p: string)
	if not instance then
		return nil
	end

	for _, tool in ipairs(instance:GetChildren()) do
		if tool:IsA("Tool") and tool:GetAttribute("InstrumentId") == p then
			return tool
		end
	end

	return nil
end

local function findPitToolInstance(p: string) -- 1 equivalent call inferred from this helper
	local pitToolInstance = findPitToolInContainer(LocalPlayer.Character, p)
		or findPitToolInContainer(LocalPlayer:FindFirstChild("Backpack"), p)
		or findPitToolInContainer(getToolStorage(), p) -- inferred equivalent call
	return pitToolInstance
end

local function getEquippedPitTool()
	local character = LocalPlayer.Character

	if not character then
		return nil, nil
	end

	for _, tool in ipairs(character:GetChildren()) do
		if not tool:IsA("Tool") then
			continue
		end

		local pitConfigForTool = getPitConfigForTool(tool) -- inferred equivalent call

		if pitConfigForTool then
			return tool, pitConfigForTool
		end
	end

	return nil, nil
end

local syncEquippedTool

local function queueSync() -- 5 equivalent calls inferred from this helper
	if flag2 then
		return
	end

	flag2 = true
	task.defer(function()
		flag2 = false
		syncEquippedTool()
	end)
end

local function disconnectEquippedToolWatchers() -- 2 equivalent calls inferred from this helper
	ancestryChangedConnection = disconnect(ancestryChangedConnection) -- inferred equivalent call
	destroyingConnection = disconnect(destroyingConnection) -- inferred equivalent call
end

local function clearEquippedTool() -- 6 equivalent calls inferred from this helper
	disconnectEquippedToolWatchers() -- inferred equivalent call
	v2 = nil
	v3 = nil
end

local function watchEquippedTool(equippedPitTool)
	disconnectEquippedToolWatchers() -- inferred equivalent call
	ancestryChangedConnection = equippedPitTool.AncestryChanged:Connect(function()
		if flag2 then
			return
		end

		flag2 = true
		task.defer(function()
			flag2 = false
			syncEquippedTool()
		end)
	end)

	destroyingConnection = equippedPitTool.Destroying:Connect(function()
		if flag2 then
			return
		end

		flag2 = true
		task.defer(function()
			flag2 = false
			syncEquippedTool()
		end)
	end)
end

local function stopPlayingMode()
	for _, v13 in v9 do
		v13:Destroy()
	end

	table.clear(v9)

	if v4 then
		v4:Stop()
		v4 = nil
	end

	ContextActionService:UnbindAction("LeavePitPlayingMode")
	v11 = destroyGui(v11) -- inferred equivalent call

	flag = false
	v5 = nil
	v6 = nil
	v7 = nil
	v8 = nil
end

local function forceCleanupAll()
	stopPlayingMode()
	v10 = destroyGui(v10) -- inferred equivalent call
	clearEquippedTool() -- inferred equivalent call
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")

	local instrumentAudioGui = playerGui and playerGui:FindFirstChild("InstrumentAudioGui")

	if instrumentAudioGui then
		instrumentAudioGui:Destroy()
	end

	local playerGui2 = LocalPlayer:FindFirstChild("PlayerGui")

	local pitLeaveGui = playerGui2 and playerGui2:FindFirstChild("PitLeaveGui")

	if pitLeaveGui then
		pitLeaveGui:Destroy()
	end

	destroyNamedGui("PitPlaceGui") -- inferred equivalent call
end

local function requestLeavePlayingMode()
	if not flag then
		return
	end

	ExitInstrumentMode:FireServer()
	stopPlayingMode()
	queueSync() -- inferred equivalent call
end

local StarterGui = game:GetService("StarterGui")
local PitHUD = StarterGui:WaitForChild("PitHUD")

local function makeLeaveGui(leaveLabel)
	v11 = destroyGui(v11) -- inferred equivalent call
	local playerGui = getPlayerGui() -- inferred equivalent call
	local pitLeaveGui = PitHUD:Clone()
	pitLeaveGui.Name = "PitLeaveGui"
	pitLeaveGui.Enabled = true
	pitLeaveGui.PlaceCard:Destroy()
	pitLeaveGui.Parent = playerGui
	local leaveButton = pitLeaveGui.LeaveButton
	RehearsalUI.AutoScale(leaveButton, { Min = 1 })
	RehearsalUI.TopRightControl(leaveButton, leaveLabel, "Backspace", "B")
	leaveButton.Activated:Connect(requestLeavePlayingMode)

	v11 = pitLeaveGui
end

local function bindLeaveHotkey() -- 1 equivalent call inferred from this helper
	ContextActionService:UnbindAction("LeavePitPlayingMode")
	ContextActionService:BindAction("LeavePitPlayingMode", function(_, p)
		local UserInputService = game:GetService("UserInputService")

		if UserInputService:GetFocusedTextBox() or p ~= Enum.UserInputState.Begin then
			return Enum.ContextActionResult.Pass
		end

		if flag then
			ExitInstrumentMode:FireServer()
			stopPlayingMode()
			queueSync() -- inferred equivalent call
		end

		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.Backspace, Enum.KeyCode.ButtonB)
end

local function requestPlaceInstrument(instance, p, pitPlaceGui)
	if flag or v2 ~= instance or v3 ~= p then
		return
	end

	local instrumentId = instance:GetAttribute("InstrumentId")

	if typeof(instrumentId) ~= "string" or instrumentId == "" then
		return
	end

	local success, result, v13 = pcall(PlaceInstrument.InvokeServer, PlaceInstrument, instrumentId)

	if pitPlaceGui ~= v10 then
		return
	end

	if not success then
		return "Couldn't place the instrument. Try again."
	end

	if not result then
		return v13
	end

	v10 = destroyGui(v10) -- inferred equivalent call
	local character = LocalPlayer.Character
	local humanoid = character and instance.Parent == character and character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		humanoid:UnequipTools()
	end
end

local function makePlaceGui(equippedPitTool, p)
	v10 = destroyGui(v10) -- inferred equivalent call
	local pitPlaceGui = PitHUD:Clone()
	pitPlaceGui.Name = "PitPlaceGui"
	pitPlaceGui.Enabled = true
	pitPlaceGui.LeaveButton:Destroy()
	pitPlaceGui.Parent = getPlayerGui() -- inferred equivalent call
	RehearsalUI.AutoScale(pitPlaceGui.PlaceCard)

	local flag3 = false
	pitPlaceGui.PlaceCard.PlaceButton.Activated:Connect(function()
		if flag3 then
			return
		end

		flag3 = true
		local v13 = requestPlaceInstrument(equippedPitTool, p, pitPlaceGui)
		flag3 = false

		if not v13 then
			return
		end

		local placeCard = pitPlaceGui.PlaceCard
		local placementFeedback = placeCard:FindFirstChild("PlacementFeedback")

		if placementFeedback then
			placementFeedback:Destroy()
		end

		local label = RehearsalUI.Label(placeCard, "PlacementFeedback", v13, 14)
		RehearsalUI.Panel(label)
		label.TextXAlignment = Enum.TextXAlignment.Center
		label.TextWrapped = true
		label.AnchorPoint = Vector2.new(0.5, 1)
		label.Position = UDim2.new(0.5, 0, 0, -6)
		label.Size = UDim2.fromOffset(280, 40)
		local Debris = game:GetService("Debris")
		Debris:AddItem(label, 4)
	end)
	v10 = pitPlaceGui
end

local function startPlayingMode(value: string, model)
	local pitConfigModule = getPitConfigModule(value)

	if not pitConfigModule then
		warn("[PitInstrumentController] Missing placed config for instrument:", value)
		return
	end

	local pitToolInstance = findPitToolInstance(value) -- inferred equivalent call

	if not pitToolInstance then
		warn("[PitInstrumentController] Could not find pit tool for instrument:", value)
		return
	end

	stopPlayingMode()
	v10 = destroyGui(v10) -- inferred equivalent call
	clearEquippedTool() -- inferred equivalent call
	flag = true
	v7 = value
	v8 = model
	v5 = pitToolInstance
	v6 = pitConfigModule

	v4 = InstrumentClient.new(pitToolInstance, pitConfigModule)
	v4:SetPlacedModel(model)
	v4:Start()

	for _, part in model:GetChildren() do
		local kitAction = part:GetAttribute("KitAction")

		if not (kitAction and part:IsA("BasePart")) then
			continue
		end

		local clickDetector = Instance.new("ClickDetector")
		clickDetector.MaxActivationDistance = 12
		clickDetector.MouseClick:Connect(function()
			v4:Trigger(kitAction)
		end)
		table.insert(v9, clickDetector)
		clickDetector.Parent = part
	end

	makeLeaveGui(v4.Config.Ui.LeaveLabel or "Leave keyboard")
	bindLeaveHotkey() -- inferred equivalent call
end

syncEquippedTool = function()
	if flag then
		v10 = destroyGui(v10) -- inferred equivalent call
		clearEquippedTool() -- inferred equivalent call
	else
		local equippedPitTool, v13 = getEquippedPitTool()

		if equippedPitTool and v13 then
			local v14 = v2 ~= equippedPitTool or v3 ~= v13 or not v10
			v2 = equippedPitTool
			v3 = v13
			watchEquippedTool(equippedPitTool)

			if v14 then
				makePlaceGui(equippedPitTool, v13)
			end
		else
			v10 = destroyGui(v10) -- inferred equivalent call
			clearEquippedTool() -- inferred equivalent call
		end
	end
end

local function bindCharacter(p)
	v12 = p
	childAddedConnection = disconnect(childAddedConnection) -- inferred equivalent call
	childRemovedConnection = disconnect(childRemovedConnection) -- inferred equivalent call

	if not v12 then
		return
	end

	local function onChildChanged(tool)
		if tool:IsA("Tool") then
			if flag2 then
				return
			end

			flag2 = true
			task.defer(function()
				flag2 = false
				syncEquippedTool()
			end)
		end
	end

	childAddedConnection = v12.ChildAdded:Connect(onChildChanged)
	childRemovedConnection = v12.ChildRemoved:Connect(onChildChanged)
end

bindCharacter(LocalPlayer.Character)

LocalPlayer.CharacterAdded:Connect(function(character)
	stopPlayingMode()
	v10 = destroyGui(v10) -- inferred equivalent call
	clearEquippedTool() -- inferred equivalent call
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")

	local instrumentAudioGui = playerGui and playerGui:FindFirstChild("InstrumentAudioGui")

	if instrumentAudioGui then
		instrumentAudioGui:Destroy()
	end

	local playerGui2 = LocalPlayer:FindFirstChild("PlayerGui")

	local pitLeaveGui = playerGui2 and playerGui2:FindFirstChild("PitLeaveGui")

	if pitLeaveGui then
		pitLeaveGui:Destroy()
	end

	local playerGui3 = LocalPlayer:FindFirstChild("PlayerGui")

	local pitPlaceGui = playerGui3 and playerGui3:FindFirstChild("PitPlaceGui")

	if pitPlaceGui then
		pitPlaceGui:Destroy()
	end

	bindCharacter(character)
	queueSync() -- inferred equivalent call
end)

LocalPlayer.CharacterRemoving:Connect(function(character)
	stopPlayingMode()
	v10 = destroyGui(v10) -- inferred equivalent call
	clearEquippedTool() -- inferred equivalent call
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")

	local instrumentAudioGui = playerGui and playerGui:FindFirstChild("InstrumentAudioGui")

	if instrumentAudioGui then
		instrumentAudioGui:Destroy()
	end

	local playerGui2 = LocalPlayer:FindFirstChild("PlayerGui")

	local pitLeaveGui = playerGui2 and playerGui2:FindFirstChild("PitLeaveGui")

	if pitLeaveGui then
		pitLeaveGui:Destroy()
	end

	local playerGui3 = LocalPlayer:FindFirstChild("PlayerGui")

	local pitPlaceGui = playerGui3 and playerGui3:FindFirstChild("PitPlaceGui")

	if pitPlaceGui then
		pitPlaceGui:Destroy()
	end

	if character == v12 then
		bindCharacter(nil)
	end
end)

EnterInstrumentMode.OnClientEvent:Connect(function(value, model)
	if typeof(value) ~= "string" or (typeof(model) ~= "Instance" or not model:IsA("Model")) then
		return
	end

	startPlayingMode(value, model)
end)

ExitInstrumentMode.OnClientEvent:Connect(function(value)
	if typeof(value) == "string" and v7 and value ~= v7 then
		return
	end

	stopPlayingMode()
	queueSync() -- inferred equivalent call
end)
queueSync() -- inferred equivalent call