local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")

local LocalPlayer = Players.LocalPlayer

local InstrumentAudio = ReplicatedStorage:WaitForChild("InstrumentAudio")
local PianoKeyboardLayout = require(InstrumentAudio:WaitForChild("Client"):WaitForChild("PianoKeyboardLayout"))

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

local function unbindInstrumentNoteActions()
	ContextActionService:UnbindAction("InstrumentPianoModifiers")
	local configs = InstrumentAudio:FindFirstChild("Configs")

	if not configs then
		return
	end

	for _, moduleScript in ipairs(configs:GetChildren()) do
		if not moduleScript:IsA("ModuleScript") then
			continue
		end

		local success, result = pcall(require, moduleScript)

		if not (success and typeof(result) == "table" and typeof(result.KeyboardMap) == "table") then
			continue
		end

		local keyCodeSet = {}

		for _, v in ipairs(PianoKeyboardLayout.Assign(result.KeyboardMap)) do
			if typeof(v) ~= "table" or not v.KeyCode or keyCodeSet[v.KeyCode] then
				continue
			end

			keyCodeSet[v.KeyCode] = true
			ContextActionService:UnbindAction("InstrumentKey_" .. tostring(v.KeyCode))
		end
	end
end

local function cleanupPitUiAndInput()
	ContextActionService:UnbindAction("LeavePitPlayingMode")
	ContextActionService:UnbindAction("DrumSetKeys")
	ContextActionService:UnbindAction("VibraphoneSustain")
	unbindInstrumentNoteActions()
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

InstrumentAudio:WaitForChild("Remotes"):WaitForChild("ExitInstrumentMode").OnClientEvent:Connect(function()
	cleanupPitUiAndInput()
end)

LocalPlayer.CharacterRemoving:Connect(function()
	cleanupPitUiAndInput()
end)

LocalPlayer.CharacterAdded:Connect(function()
	cleanupPitUiAndInput()
end)