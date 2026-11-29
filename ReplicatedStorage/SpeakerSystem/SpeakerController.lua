local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerPreferences = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("PlayerPreferences"))
local Metronome = require(script.Parent:WaitForChild("Metronome"))
local SpeakerDirectivity = require(script.Parent:WaitForChild("SpeakerDirectivity"))

local v = nil
local player = nil

local broadcastPlaced = nil
local broadcastPickedUp = nil
local broadcastPlay = nil
local broadcastStop = nil
local broadcastMetroStart = nil
local broadcastMetroStop = nil
local broadcastVolumeChanged = nil

local requestStop = nil
local requestSync = nil
local syncState = nil
local promptToggleMute = nil

local metronomeTick = nil
local metronomeTick2 = nil
local droppedSpeakers = nil

local v2 = {}
local v3 = {}

local function isHidden(p) -- 8 equivalent calls inferred from this helper
	return v.IsHidden(p)
end

local function canHear(p) -- 12 equivalent calls inferred from this helper
	return v.CanHear(p)
end

local v4 = {}
local flag = false
local function requestSync2(p) -- 5 equivalent calls inferred from this helper
	v4[p] = true

	if flag then
		return
	end

	flag = true
	task.defer(function()
		while next(v4) do
			local v5 = next(v4)
			v4[v5] = nil

			if canHear(v5) then -- inferred equivalent call
				requestSync:FireServer(v5)
			end

			task.wait(0.15)
		end

		flag = false
	end)
end

local function getDroppedModel(p)
	if droppedSpeakers then
		for _, model in ipairs(droppedSpeakers:GetChildren()) do
			if model:IsA("Model") and model:GetAttribute("OwnerUserId") == p then
				return model
			end
		end
	end

	local v5 = v.DroppedHighlightByOwner[p]

	if v5 and v5.Adornee and v5.Adornee:IsA("Model") then
		return v5.Adornee
	end

	return nil
end

local v5 = {}

local function stopMusic(p) -- 7 equivalent calls inferred from this helper
	v5[p] = nil
	local v6 = v.ActiveMusic[p]
	v.ActiveMusic[p] = nil

	if v6 then
		pcall(function()
			v6:Destroy()
		end)
	end
end

local function stopMetro(p)
	local v6 = v.ActiveMetro[p]
	v.ActiveMetro[p] = nil

	if v6 then
		v6.running = false
	end

	if v6 and v6.sound then
		pcall(function()
			v6.sound:Destroy()
		end)
	end

	if v6 and v6.accent then
		v6.accent:Destroy()
	end
end

local function resolveReplicatedParent(p)
	local droppedModel = getDroppedModel(p)

	if droppedModel then
		local primaryPart = droppedModel.PrimaryPart or droppedModel:FindFirstChild("Base")

		if primaryPart and primaryPart:IsA("BasePart") then
			return primaryPart
		end
	end

	local playerByUserId = Players:GetPlayerByUserId(p)
	local character = playerByUserId and playerByUserId.Character
	local speaker = character and character:FindFirstChild("Speaker")
	local speakerHandle = speaker and (speaker:FindFirstChild("SpeakerHandle") or speaker:FindFirstChild("Handle"))

	if speakerHandle and speakerHandle:IsA("BasePart") then
		return speakerHandle
	end

	return nil
end

local function waitForParentPart(p, isCurrent, p2)
	for _ = 1, 31 do
		if not isCurrent() then
			return nil
		end

		p = p or resolveReplicatedParent(p2)

		if p and p.Parent then
			return p
		end

		task.wait(0.05)
	end

	return nil
end

local function getOrMakeEmitter(parent) -- 1 equivalent call inferred from this helper
	local speakerEmitter = parent:FindFirstChild("SpeakerEmitter")

	if not speakerEmitter then
		speakerEmitter = Instance.new("Attachment")
		speakerEmitter.Name = "SpeakerEmitter"
		speakerEmitter.Parent = parent
	end

	return speakerEmitter
end

local function make3DSound(parent, p, volume, range, p2, instance)
	local emitter = getOrMakeEmitter(parent) -- inferred equivalent call
	local clone = instance and instance:Clone() or Instance.new("Sound")
	clone.SoundGroup = PlayerPreferences.SoundGroup(p2)

	if not instance then
		clone.SoundId = "rbxassetid://" .. tostring(p)
	end

	clone.Volume = volume
	clone.RollOffMode = Enum.RollOffMode.InverseTapered
	clone.RollOffMaxDistance = range
	clone.EmitterSize = 4
	clone.Parent = emitter
	SpeakerDirectivity.attach(clone, emitter)

	return clone
end

local function startMusicFromState(p, p2, data)
	stopMusic(p) -- inferred equivalent call

	if not (data and data.MusicPlaying) then
		return
	end

	local musicSoundId = tonumber(data.MusicSoundId)

	if not musicSoundId or musicSoundId <= 0 or not canHear(p) then -- inferred equivalent call
		return
	end

	local musicVolume = tonumber(data.MusicVolume or data.Volume) or 1
	local range = tonumber(data.Range) or 500
	local musicStartTime = tonumber(data.MusicStartTime) or 0
	local v6 = {}
	v5[p] = v6

	task.spawn(function()
		local v7 = nil
		local function isCurrent() -- 4 equivalent calls inferred from this helper
			local v8

			if v5[p] == v6 then
				v8 = canHear(p) -- inferred equivalent call

				if v8 then
					v8 = not v7

					if not v8 then
						if v.ActiveMusic[p] == v7 then
							return v7.Parent ~= nil
						end

						return false
					end
				end
			else
				return false
			end

			return v8
		end

		local function discard() -- 5 equivalent calls inferred from this helper
			if v5[p] == v6 then
				v5[p] = nil
			end

			if v7 then
				if v.ActiveMusic[p] == v7 then
					v.ActiveMusic[p] = nil
				end

				v7:Destroy()
			end
		end
		p2 = waitForParentPart(p2, isCurrent, p)

		if p2 and isCurrent() then -- inferred equivalent call
			v7 = make3DSound(p2, musicSoundId, musicVolume, range, "SpeakerMusic")
			v.ActiveMusic[p] = v7
			local v8 = os.clock() + 15

			while true do
				if isCurrent() and not v7.IsLoaded and os.clock() < v8 then -- inferred equivalent call
					task.wait(0.1)
				else
					break
				end
			end

			if isCurrent() then -- inferred equivalent call
				if v7.IsLoaded then
					local timePosition = musicStartTime > 0
						and math.max(0, workspace:GetServerTimeNow() - musicStartTime)
						or 0

					if v7.TimeLength > 0 and v7.TimeLength <= timePosition then
						discard() -- inferred equivalent call

						if p == player.UserId then
							requestStop:FireServer()
						end
					else
						v7.TimePosition = timePosition
						v7.Ended:Connect(function()
							local current = isCurrent() -- inferred equivalent call
							discard() -- inferred equivalent call

							if current and p == player.UserId then
								requestStop:FireServer()
							end
						end)
						v7:Play()
					end

					return
				end

				discard() -- inferred equivalent call
				warn("[SpeakerClient] Song could not load; check the audio ID and experience access.")
				return
			end

			discard() -- inferred equivalent call
			return
		end

		discard() -- inferred equivalent call
	end)
end

local function startMetroFromState(p, p2, data)
	stopMetro(p)

	if not (data and data.MetroRunning and canHear(p)) then -- inferred equivalent call
		return
	end

	local bpm = tonumber(data.BPM) or 120
	local tickSoundId = tonumber(data.TickSoundId) or 0

	local metroVolume = tonumber(data.MetroVolume or data.Volume) or 1
	local range = tonumber(data.Range) or 500

	local v6 = (bpm ~= bpm or math.abs(bpm) == 1e999) and 120 or bpm
	local v7 = Metronome.Meters[data.Meter] or Metronome.Meters[Metronome.DefaultMeter]
	local v8 = data.AccentsEnabled and Metronome.maskFor(v7, data.AccentMask) or 0
	local v9 = 60 / math.clamp(v6, 10, 300) / v7.subdivision
	local v10 = tonumber(data.MetroStartTime)

	if not v10 or v10 ~= v10 or math.abs(v10) == 1e999 then
		v10 = workspace:GetServerTimeNow()
	end

	local v11 = { running = true, sound = nil }

	v.ActiveMetro[p] = v11

	task.spawn(function()
		local function isCurrent() -- 3 equivalent calls inferred from this helper
			local running = v11.running

			if running then
				if v.ActiveMetro[p] == v11 then
					return (canHear(p)) -- inferred equivalent call
				end

				return false
			end

			return running
		end

		p2 = waitForParentPart(p2, isCurrent, p)

		if p2 and isCurrent() then -- inferred equivalent call
			if tickSoundId <= 0 and not metronomeTick then
				v.ActiveMetro[p] = nil
				warn("[SpeakerClient] Missing MetronomeTick")
				return
			else
				local parent = p2
				local v12

				if tickSoundId <= 0 then
					v12 = metronomeTick
				end

				local sound = make3DSound(parent, tickSoundId, metroVolume, range, "Metronome", v12)
				v11.sound = sound
				local accent

				if not (v8 == 0 or not metronomeTick2) then
					accent = make3DSound(p2, nil, metroVolume, range, "Metronome", metronomeTick2)
				end

				v11.accent = accent
				local v13 = math.max(0, (math.ceil((workspace:GetServerTimeNow() - v10) / v9)))

				while isCurrent() and sound.Parent and p2.Parent do -- inferred equivalent call
					local v14 = v10 + v13 * v9
					local v15 = v14 - workspace:GetServerTimeNow()

					if v15 > 0 then
						task.wait(v15)
					end

					if not (isCurrent() and sound.Parent and p2.Parent) then -- inferred equivalent call
						break
					end

					local serverTimeNow = workspace:GetServerTimeNow()

					if serverTimeNow - v14 < math.min(0.1, v9 * 0.9) then
						local v16

						if accent and Metronome.isAccent(v8, v13 % v7.counts + 1) then
							v16 = accent
						else
							v16 = sound
						end

						pcall(function()
							v16.TimePosition = 0
							v16:Play()
						end)
					end

					v13 = math.max(v13 + 1, (math.ceil((serverTimeNow - v10) / v9)))
				end

				if v.ActiveMetro[p] == v11 then
					v.ActiveMetro[p] = nil
				end

				pcall(function()
					sound:Destroy()
				end)

				if accent then
					accent:Destroy()
				end

				return
			end
		end

		if v.ActiveMetro[p] == v11 then
			v.ActiveMetro[p] = nil
		end
	end)
end

local function setDroppedModelHidden(p, p2)
	local droppedModel = getDroppedModel(p)

	if not droppedModel then
		return
	end

	v2[p] = v2[p] or {}
	v3[p] = v3[p] or {}

	local v6 = v2[p]
	local enabledsByDescendant = v3[p]

	for _, descendant in ipairs(droppedModel:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.LocalTransparencyModifier = p2 and 1 or 0
		elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
			if p2 then
				if v6[descendant] == nil then
					v6[descendant] = descendant.Transparency
				end

				descendant.Transparency = 1
			else
				local transparency = v6[descendant]

				if transparency ~= nil then
					descendant.Transparency = transparency
				end
			end
		elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") or descendant:IsA("Beam") then
			if p2 then
				if v6[descendant] == nil then
					v6[descendant] = descendant.Enabled
				end

				descendant.Enabled = false
			else
				local enabled = v6[descendant]

				if enabled ~= nil then
					descendant.Enabled = enabled
				end
			end
		elseif descendant:IsA("BillboardGui") or descendant:IsA("SurfaceGui") then
			if p2 then
				if v6[descendant] == nil then
					v6[descendant] = descendant.Enabled
				end

				descendant.Enabled = false
			else
				local enabled = v6[descendant]

				if enabled ~= nil then
					descendant.Enabled = enabled
				end
			end
		elseif descendant:IsA("ProximityPrompt") then
			if p2 then
				if enabledsByDescendant[descendant] == nil then
					enabledsByDescendant[descendant] = descendant.Enabled
				end

				descendant.Enabled = false
			else
				local enabled = enabledsByDescendant[descendant]

				if enabled ~= nil then
					descendant.Enabled = enabled
				end
			end
		end
	end

	if not p2 then
		v2[p] = {}
		v3[p] = {}
	end
end

local function setDroppedMutedVisual(p)
	local v6 = v.DroppedHighlightByOwner[p]

	if not v6 then
		setDroppedModelHidden(p, isHidden(p))
	elseif isHidden(p) then -- inferred equivalent call
		v6.Enabled = false
		setDroppedModelHidden(p, true)
	else
		setDroppedModelHidden(p, false)

		v6.Enabled = not canHear(p) -- inferred equivalent call
	end
end

local function refreshDroppedPromptText(p)
	local v6 = v.DroppedPromptByOwner[p]

	if not (v6 and v6.Parent) then
		return
	end

	if isHidden(p) then -- inferred equivalent call
		v6.ActionText = "Hidden"
		v6.ObjectText = "Speaker"
	elseif p == player.UserId then
		v6.ActionText = "Pick Up"
		v6.ObjectText = "Speaker"
	else
		local v7 = not canHear(p) -- inferred equivalent call

		v6.HoldDuration = 0
		v6.ActionText = v7 and "Unmute" or "Mute"
		v6.ObjectText = "Speaker"
	end
end

local function tryRegisterDroppedPrompt(instance)
	local ownerUserId = instance:GetAttribute("OwnerUserId")

	if type(ownerUserId) ~= "number" then
		return
	end

	local part = instance.PrimaryPart

	if not (part and part:IsA("BasePart")) then
		part = instance:FindFirstChild("Base")
	end

	if not (part and part:IsA("BasePart")) then
		return
	end

	local speakerPrompt = part:FindFirstChild("SpeakerPrompt")

	if speakerPrompt and speakerPrompt:IsA("ProximityPrompt") then
		v.DroppedPromptByOwner[ownerUserId] = speakerPrompt
		refreshDroppedPromptText(ownerUserId)
	end
end

local function attachDroppedHighlight(model)
	local ownerUserId = model:GetAttribute("OwnerUserId")

	if type(ownerUserId) ~= "number" then
		return
	end

	if v.DroppedHighlightByOwner[ownerUserId] and v.DroppedHighlightByOwner[ownerUserId].Parent then
		tryRegisterDroppedPrompt(model)
		setDroppedMutedVisual(ownerUserId)
	else
		local speakerMutedHighlight = Instance.new("Highlight")
		speakerMutedHighlight.Name = "SpeakerMutedHighlight"
		speakerMutedHighlight.Adornee = model
		speakerMutedHighlight.FillColor = Color3.fromRGB(255, 60, 60)
		speakerMutedHighlight.FillTransparency = 0.65
		speakerMutedHighlight.OutlineTransparency = 1
		speakerMutedHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		speakerMutedHighlight.Parent = model

		v.DroppedHighlightByOwner[ownerUserId] = speakerMutedHighlight
		tryRegisterDroppedPrompt(model)
		setDroppedMutedVisual(ownerUserId)
		requestSync2(ownerUserId) -- inferred equivalent call
		model.AncestryChanged:Connect(function(_, parent)
			if parent == nil then
				if v.DroppedHighlightByOwner[ownerUserId] == speakerMutedHighlight then
					v.DroppedHighlightByOwner[ownerUserId] = nil
				end

				if v.DroppedPromptByOwner[ownerUserId] and not v.DroppedPromptByOwner[ownerUserId].Parent then
					v.DroppedPromptByOwner[ownerUserId] = nil
				end

				v2[ownerUserId] = nil
				v3[ownerUserId] = nil
			end
		end)
	end
end

local function getHeldSpeakerTool(p) -- 2 equivalent calls inferred from this helper
	local playerByUserId = Players:GetPlayerByUserId(p)

	if not playerByUserId then
		return nil
	end

	local character = playerByUserId.Character

	if not character then
		return nil
	end

	local speaker = character:FindFirstChild("Speaker")
	return if speaker and speaker:IsA("Tool") then speaker else nil
end

local function getHeldSpeakerHandle(p) -- 2 equivalent calls inferred from this helper
	local heldSpeakerTool = getHeldSpeakerTool(p) -- inferred equivalent call

	if not heldSpeakerTool then
		return nil
	end

	local speakerHandle = heldSpeakerTool:FindFirstChild("SpeakerHandle") or heldSpeakerTool:FindFirstChild("Handle")

	if speakerHandle and speakerHandle:IsA("BasePart") then
		return speakerHandle
	end

	return nil
end

local function getHeldSpeakerHighlightAdornee(p)
	local heldSpeakerTool = getHeldSpeakerTool(p) -- inferred equivalent call

	if not heldSpeakerTool then
		return nil
	end

	local speaker = heldSpeakerTool:FindFirstChild("Speaker")

	if speaker and speaker:IsA("Model") then
		return speaker
	end

	local visual = heldSpeakerTool:FindFirstChild("Visual")

	if visual and (visual:IsA("Model") or visual:IsA("BasePart")) then
		return visual
	end

	return getHeldSpeakerHandle(p) -- inferred equivalent call
end

local function refreshHeldPromptText(p) -- 2 equivalent calls inferred from this helper
	local v6 = v.HeldPromptByOwner[p]

	if not (v6 and v6.Parent) then
		return
	end

	if isHidden(p) then -- inferred equivalent call
		v6.ActionText = "Hidden"
	else
		v6.ActionText = canHear(p) and "Mute" or "Unmute" -- inferred equivalent call
	end

	v6.ObjectText = "Speaker"
end

local function ensureHeldHighlight(p)
	if p == player.UserId then
		local v6 = v.HeldHighlightByOwner[p]

		if v6 then
			pcall(function()
				v6:Destroy()
			end)
		end

		v.HeldHighlightByOwner[p] = nil
	elseif isHidden(p) then -- inferred equivalent call
		local v6 = v.HeldHighlightByOwner[p]

		if v6 then
			pcall(function()
				v6:Destroy()
			end)
		end

		v.HeldHighlightByOwner[p] = nil
	else
		local heldSpeakerHighlightAdornee = getHeldSpeakerHighlightAdornee(p)

		if heldSpeakerHighlightAdornee then
			local enabled = not canHear(p) -- inferred equivalent call

			local speakerMutedHeldHighlight = v.HeldHighlightByOwner[p]

			if not (speakerMutedHeldHighlight and speakerMutedHeldHighlight.Parent) then
				speakerMutedHeldHighlight = Instance.new("Highlight")
				speakerMutedHeldHighlight.Name = "SpeakerMutedHeldHighlight"
				speakerMutedHeldHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				speakerMutedHeldHighlight.FillColor = Color3.fromRGB(255, 60, 60)
				speakerMutedHeldHighlight.FillTransparency = 0.65
				speakerMutedHeldHighlight.OutlineTransparency = 1
				speakerMutedHeldHighlight.Parent = workspace
				v.HeldHighlightByOwner[p] = speakerMutedHeldHighlight
			end

			speakerMutedHeldHighlight.Adornee = heldSpeakerHighlightAdornee
			speakerMutedHeldHighlight.Enabled = enabled
		else
			local v6 = v.HeldHighlightByOwner[p]

			if v6 then
				pcall(function()
					v6:Destroy()
				end)
			end

			v.HeldHighlightByOwner[p] = nil
		end
	end
end

local function destroyHeldPrompt(p) -- 7 equivalent calls inferred from this helper
	local v6 = v.HeldPromptByOwner[p]
	v.HeldPromptByOwner[p] = nil

	if v6 then
		pcall(function()
			v6:Destroy()
		end)
	end

	ensureHeldHighlight(p)
end

local function toggleMuteFor(p)
	if p == player.UserId then
		return
	end

	if isHidden(p) then -- inferred equivalent call
		stopMusic(p) -- inferred equivalent call
		stopMetro(p)
	else
		local v6 = not canHear(p) -- inferred equivalent call

		v.Unmuted[p] = v6

		if v6 then
			requestSync2(p) -- inferred equivalent call
		else
			stopMusic(p) -- inferred equivalent call
			stopMetro(p)
		end

		refreshDroppedPromptText(p)
		refreshHeldPromptText(p) -- inferred equivalent call
		setDroppedMutedVisual(p)
		ensureHeldHighlight(p)
	end
end

local function ensureHeldPrompt(userId)
	if userId == player.UserId then
		destroyHeldPrompt(userId) -- inferred equivalent call
	elseif v.IsHidden(userId) then
		destroyHeldPrompt(userId) -- inferred equivalent call
	else
		local heldSpeakerHandle = getHeldSpeakerHandle(userId) -- inferred equivalent call

		if heldSpeakerHandle then
			local v6 = v.HeldPromptByOwner[userId]

			if v6 and v6.Parent == heldSpeakerHandle then
				local v7 = v.HeldPromptByOwner[userId]

				if v7 then
					if not v7.Parent then
						return
					end

					if v.IsHidden(userId) then
						v7.ActionText = "Hidden"
						v7.ObjectText = "Speaker"
					else
						v7.ActionText = v.CanHear(userId) and "Mute" or "Unmute"
						v7.ObjectText = "Speaker"
					end
				end
			else
				if v6 then
					destroyHeldPrompt(userId) -- inferred equivalent call
				end

				local heldSpeakerPrompt_Local = Instance.new("ProximityPrompt")
				heldSpeakerPrompt_Local.Name = "HeldSpeakerPrompt_Local"
				heldSpeakerPrompt_Local.RequiresLineOfSight = false
				heldSpeakerPrompt_Local.MaxActivationDistance = 10
				heldSpeakerPrompt_Local.HoldDuration = 0
				heldSpeakerPrompt_Local.KeyboardKeyCode = Enum.KeyCode.F
				heldSpeakerPrompt_Local.ObjectText = "Speaker"
				heldSpeakerPrompt_Local.Parent = heldSpeakerHandle

				v.HeldPromptByOwner[userId] = heldSpeakerPrompt_Local
				refreshHeldPromptText(userId) -- inferred equivalent call
				heldSpeakerPrompt_Local.Triggered:Connect(function(player2)
					if player2 ~= player or isHidden(userId) then -- inferred equivalent call
						return
					end

					toggleMuteFor(userId)

					if v.MuteUI.rebuild then
						task.defer(v.MuteUI.rebuild)
					end

					if v.MuteUI.refreshBottom then
						task.defer(v.MuteUI.refreshBottom)
					end
				end)

				ensureHeldHighlight(userId)
				requestSync2(userId) -- inferred equivalent call
			end
		else
			destroyHeldPrompt(userId) -- inferred equivalent call
		end
	end
end

local function setupDroppedTracking()
	if not droppedSpeakers then
		droppedSpeakers = workspace:WaitForChild("DroppedSpeakers")
	end

	for _, model in ipairs(droppedSpeakers:GetChildren()) do
		if model:IsA("Model") then
			attachDroppedHighlight(model)
		end
	end

	droppedSpeakers.ChildAdded:Connect(function(model)
		if model:IsA("Model") then
			task.defer(function()
				attachDroppedHighlight(model)
			end)
		end
	end)
end

local function setupPromptHooks() -- 1 equivalent call inferred from this helper
	ProximityPromptService.PromptShown:Connect(function(instance)
		if instance.Name ~= "SpeakerPrompt" then
			return
		end

		local parent = instance.Parent

		if not parent then
			return
		end

		local model = parent:FindFirstAncestorOfClass("Model")

		if not model then
			return
		end

		local ownerUserId = model:GetAttribute("OwnerUserId")

		if type(ownerUserId) ~= "number" then
			return
		end

		v.DroppedPromptByOwner[ownerUserId] = instance
		refreshDroppedPromptText(ownerUserId)
		setDroppedMutedVisual(ownerUserId)
	end)
end

local function setupPlayerHooks()
	Players.PlayerRemoving:Connect(function(player2)
		stopMusic(player2.UserId) -- inferred equivalent call
		stopMetro(player2.UserId)
		v4[player2.UserId] = nil
		v.KnownParent[player2.UserId] = nil
		v.KnownState[player2.UserId] = nil
		destroyHeldPrompt(player2.UserId) -- inferred equivalent call

		local v6 = v.HeldHighlightByOwner[player2.UserId]
		v.HeldHighlightByOwner[player2.UserId] = nil

		if v6 then
			pcall(function()
				v6:Destroy()
			end)
		end

		v2[player2.UserId] = nil
		v3[player2.UserId] = nil
	end)

	task.spawn(function()
		while true do
			for _, v6 in ipairs(Players:GetPlayers()) do
				if v6 == player then
					continue
				end

				if isHidden(v6.UserId) then -- inferred equivalent call
					destroyHeldPrompt(v6.UserId) -- inferred equivalent call
				else
					ensureHeldPrompt(v6.UserId)
					ensureHeldHighlight(v6.UserId)
				end
			end

			task.wait(0.5)
		end
	end)
end

local function setupRemotes()
	broadcastPlaced.OnClientEvent:Connect(function(p, p2)
		v.KnownParent[p] = p2

		if canHear(p) then -- inferred equivalent call
			task.defer(function()
				task.wait(0.1)
				requestSync2(p) -- inferred equivalent call
			end)
		else
			stopMusic(p) -- inferred equivalent call
			stopMetro(p)
		end

		refreshDroppedPromptText(p)
		setDroppedMutedVisual(p)
		ensureHeldHighlight(p)

		if v.MuteUI.rebuild then
			task.defer(v.MuteUI.rebuild)
		end

		if v.MuteUI.refreshBottom then
			task.defer(v.MuteUI.refreshBottom)
		end
	end)

	broadcastPickedUp.OnClientEvent:Connect(function(p)
		refreshDroppedPromptText(p)
		setDroppedMutedVisual(p)
		ensureHeldHighlight(p)

		if v.MuteUI.rebuild then
			task.defer(v.MuteUI.rebuild)
		end

		if v.MuteUI.refreshBottom then
			task.defer(v.MuteUI.refreshBottom)
		end
	end)

	broadcastStop.OnClientEvent:Connect(function(p)
		if v.KnownState[p] then
			v.KnownState[p].MusicPlaying = false
		end

		stopMusic(p) -- inferred equivalent call
	end)

	broadcastMetroStop.OnClientEvent:Connect(function(p)
		if v.KnownState[p] then
			v.KnownState[p].MetroRunning = false
		end

		stopMetro(p)
	end)

	broadcastVolumeChanged.OnClientEvent:Connect(function(p, p2)
		local v6 = tonumber(p2)

		if not v6 then
			return
		end

		v.KnownState[p] = v.KnownState[p] or {}
		v.KnownState[p].Volume = v6
		v.KnownState[p].MusicVolume = v6
		v.KnownState[p].MetroVolume = v6

		local v7 = v.ActiveMusic[p]

		if v7 then
			v7.Volume = v6
		end

		local v8 = v.ActiveMetro[p]

		if v8 and v8.sound then
			v8.sound.Volume = v6

			if v8.accent then
				v8.accent.Volume = v6
			end
		end
	end)

	broadcastPlay.OnClientEvent:Connect(function(p, p2, musicSoundId, data)
		v.KnownParent[p] = p2
		v.KnownState[p] = v.KnownState[p] or {}
		local v6 = v.KnownState[p]
		v6.MusicPlaying = true
		v6.MusicSoundId = musicSoundId
		v6.MusicVolume = tonumber(data and (data.MusicVolume or data.Volume)) or 1
		v6.Range = tonumber(data and data.Range) or 500
		v6.MusicStartTime = tonumber(data and data.StartTime) or 0
		startMusicFromState(p, p2, v6)
	end)

	broadcastMetroStart.OnClientEvent:Connect(function(p, p2, bpm, tickSoundId, data)
		v.KnownParent[p] = p2
		v.KnownState[p] = v.KnownState[p] or {}
		v.KnownState[p].MetroRunning = true
		v.KnownState[p].BPM = bpm
		v.KnownState[p].MetroStartTime = tonumber(data and data.MetroStartTime) or workspace:GetServerTimeNow()
		v.KnownState[p].TickSoundId = tickSoundId
		v.KnownState[p].Meter = data and data.Meter
		v.KnownState[p].AccentMask = data and data.AccentMask
		v.KnownState[p].AccentsEnabled = data and data.AccentsEnabled
		v.KnownState[p].MetroVolume = tonumber(data and (data.MetroVolume or data.Volume))
			or v.KnownState[p].MetroVolume
			or 1
		v.KnownState[p].Range = tonumber(data and data.Range) or v.KnownState[p].Range or 500

		startMetroFromState(p, p2, v.KnownState[p])
	end)

	syncState.OnClientEvent:Connect(function(p, p2, p3)
		v.KnownState[p] = p3
		v.KnownParent[p] = p2

		startMusicFromState(p, p2, p3)
		startMetroFromState(p, p2, p3)
	end)

	promptToggleMute.OnClientEvent:Connect(function(p)
		toggleMuteFor(p)

		if v.MuteUI.rebuild then
			task.defer(v.MuteUI.rebuild)
		end

		if v.MuteUI.refreshBottom then
			task.defer(v.MuteUI.refreshBottom)
		end
	end)
end

local SpeakerController = {}

function SpeakerController.StopMusic(p)
	stopMusic(p) -- inferred equivalent call
end

function SpeakerController.StopMetro(p)
	stopMetro(p)
end

function SpeakerController.RequestSyncFor(p)
	requestSync2(p) -- inferred equivalent call
end

function SpeakerController.ToggleMuteFor(p)
	toggleMuteFor(p)
end

function SpeakerController.RefreshDroppedPromptText(p)
	refreshDroppedPromptText(p)
end

function SpeakerController.RefreshHeldPromptText(p)
	local v6 = v.HeldPromptByOwner[p]

	if v6 then
		if not v6.Parent then
			return
		end

		if isHidden(p) then -- inferred equivalent call
			v6.ActionText = "Hidden"
			v6.ObjectText = "Speaker"
		else
			v6.ActionText = canHear(p) and "Mute" or "Unmute" -- inferred equivalent call
			v6.ObjectText = "Speaker"
		end
	end
end

function SpeakerController.SetDroppedMutedVisual(p)
	setDroppedMutedVisual(p)
end

function SpeakerController.EnsureHeldHighlight(p)
	ensureHeldHighlight(p)
end

function SpeakerController.DestroyHeldPrompt(p)
	destroyHeldPrompt(p) -- inferred equivalent call
end

function SpeakerController.Init(p)
	v = p
	player = v.Player

	local remotes = v.Remotes

	broadcastPlaced = remotes:WaitForChild("BroadcastPlaced")
	broadcastPickedUp = remotes:WaitForChild("BroadcastPickedUp")
	broadcastPlay = remotes:WaitForChild("BroadcastPlay")
	broadcastStop = remotes:WaitForChild("BroadcastStop")
	broadcastMetroStart = remotes:WaitForChild("BroadcastMetroStart")
	broadcastMetroStop = remotes:WaitForChild("BroadcastMetroStop")
	broadcastVolumeChanged = remotes:WaitForChild("BroadcastVolumeChanged")

	requestStop = remotes:WaitForChild("RequestStop")
	requestSync = remotes:WaitForChild("RequestSync")
	syncState = remotes:WaitForChild("SyncState")
	promptToggleMute = remotes:WaitForChild("PromptToggleMute")

	local assets = v.Assets
	metronomeTick = assets and assets:FindFirstChild("MetronomeTick")
	metronomeTick2 = assets and assets:FindFirstChild("MetronomeTick2")

	if metronomeTick and metronomeTick2 then
		task.spawn(function()
			local ContentProvider = game:GetService("ContentProvider")
			ContentProvider:PreloadAsync({ metronomeTick, metronomeTick2 })
		end)
	end

	setupRemotes()
	setupDroppedTracking()
	setupPromptHooks() -- inferred equivalent call
	setupPlayerHooks()
end

return SpeakerController