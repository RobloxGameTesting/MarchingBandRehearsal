local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")

local v = nil
local player = nil

local v2 = {}
local connections = {}
local v3 = {}
local object = setmetatable({}, { __mode = "k" })
local v4 = {}
local v5 = {}

local v6 = {}
local v7 = {}

local setPlayerHiddenState = nil
local hiddenByStatusChanged = nil

local v8 = {
	HumanoidRootPart = true,
	Head = true,
	Torso = true,
	UpperTorso = true,
	LowerTorso = true
}

local v9 = {
	HumanoidRootPart = true,
	Head = true,
	Torso = true,
	UpperTorso = true,
	LowerTorso = true,
	LeftUpperArm = true,
	LeftLowerArm = true,
	LeftHand = true,
	RightUpperArm = true,
	RightLowerArm = true,
	RightHand = true,
	LeftUpperLeg = true,
	LeftLowerLeg = true,
	LeftFoot = true,
	RightUpperLeg = true,
	RightLowerLeg = true,
	RightFoot = true,
	["Left Arm"] = true,
	["Right Arm"] = true,
	["Left Leg"] = true,
	["Right Leg"] = true
}

local function stopMusic(p) -- 1 equivalent call inferred from this helper
	local v10 = v.ActiveMusic[p]
	v.ActiveMusic[p] = nil

	if v10 then
		pcall(function()
			v10:Destroy()
		end)
	end
end

local function stopMetro(p)
	local v10 = v.ActiveMetro[p]
	v.ActiveMetro[p] = nil

	if v10 then
		v10.running = false
	end

	if v10 and v10.sound then
		pcall(function()
			v10.sound:Destroy()
		end)
	end

	if v10 and v10.accent then
		v10.accent:Destroy()
	end
end

local function getSpeakerController() -- 1 equivalent call inferred from this helper
	return v.Controllers and v.Controllers.Speaker
end

local function disconnectList(list)
	for _, connection in ipairs(list) do
		pcall(function()
			connection:Disconnect()
		end)
	end

	table.clear(list)
end

local function replaceUserConnections(p, connections2) -- 1 equivalent call inferred from this helper
	local v10 = v2[p]

	if v10 then
		disconnectList(v10)
	end

	v2[p] = connections2
end

local function setHiddenByHighlight(p, p2)
	if p == player.UserId then
		return
	end

	local playerByUserId = Players:GetPlayerByUserId(p)

	if p2 then
		v6[p] = true

		if not (playerByUserId and playerByUserId.Character) then
			return
		end

		local hiddenByOtherPlayerHighlight = v7[p]

		if not (hiddenByOtherPlayerHighlight and hiddenByOtherPlayerHighlight.Parent) then
			hiddenByOtherPlayerHighlight = Instance.new("Highlight")
			hiddenByOtherPlayerHighlight.Name = "HiddenByOtherPlayerHighlight"
			hiddenByOtherPlayerHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			hiddenByOtherPlayerHighlight.FillColor = Color3.fromRGB(255, 70, 70)
			hiddenByOtherPlayerHighlight.FillTransparency = 0.82
			hiddenByOtherPlayerHighlight.OutlineTransparency = 0.95
			hiddenByOtherPlayerHighlight.Parent = workspace
			v7[p] = hiddenByOtherPlayerHighlight
		end

		hiddenByOtherPlayerHighlight.Adornee = playerByUserId.Character
		hiddenByOtherPlayerHighlight.Enabled = true
	else
		v6[p] = nil

		local v10 = v7[p]
		v7[p] = nil

		if v10 then
			pcall(function()
				v10:Destroy()
			end)
		end
	end
end

local function refreshHiddenByHighlight(p) -- 1 equivalent call inferred from this helper
	if v6[p] then
		setHiddenByHighlight(p, true)
		return
	end

	if p == player.UserId then
		return
	end

	Players:GetPlayerByUserId(p)

	v6[p] = nil

	local v10 = v7[p]
	v7[p] = nil

	if v10 then
		pcall(function()
			v10:Destroy()
		end)
	end
end

local function getLocalFxParent() -- 2 equivalent calls inferred from this helper
	return workspace.CurrentCamera or workspace
end

local function ensureNoCollideFolder(p)
	local noCollideFolder = v.NoCollideFolders[p]

	if noCollideFolder and noCollideFolder.Parent then
		return noCollideFolder
	end

	local folder = Instance.new("Folder")
	folder.Name = ("NoCollide_%d"):format(p)
	folder.Parent = getLocalFxParent() -- inferred equivalent call

	v.NoCollideFolders[p] = folder
	return folder
end

local function clearNoCollide(p) -- 3 equivalent calls inferred from this helper
	local noCollideFolder = v.NoCollideFolders[p]

	if noCollideFolder then
		noCollideFolder:ClearAllChildren()
	end
end

local function isImportantCollisionPart(part)
	if not part:IsA("BasePart") or part:FindFirstAncestorOfClass("Accessory") then
		return false
	end

	if v8[part.Name] then
		return true
	end

	if v9[part.Name] then
		return part.CanCollide
	end

	local parent = part.Parent

	if parent and parent:IsA("Model") then
		return part.CanCollide
	end

	return false
end

local function getCollisionParts(character)
	local children = {}

	for _, child in ipairs(character:GetChildren()) do
		if isImportantCollisionPart(child) and #children < 32 then
			table.insert(children, child)
		end
	end

	return children
end

local function rebuildNoCollideWith(p, p2)
	if p == player.UserId then
		return
	end

	if v.NoCollideEnabled[p] then
		local now = os.clock()

		if not p2 and now - (v.NoCollideLastBuild[p] or 0) < v.NO_COLLIDE_REBUILD_COOLDOWN then
			return
		end

		v.NoCollideLastBuild[p] = now

		local character = player.Character
		local playerByUserId = Players:GetPlayerByUserId(p)
		local character2 = playerByUserId and playerByUserId.Character

		if not (character and character2) then
			return
		end

		clearNoCollide(p) -- inferred equivalent call
		local parent = v.NoCollideFolders[p]

		if not (parent and parent.Parent) then
			parent = Instance.new("Folder")
			parent.Name = ("NoCollide_%d"):format(p)
			parent.Parent = getLocalFxParent() -- inferred equivalent call

			v.NoCollideFolders[p] = parent
		end

		local collisionParts = getCollisionParts(character)
		local collisionParts2 = getCollisionParts(character2)

		for _, collisionPart in ipairs(collisionParts) do
			for _, collisionPart2 in ipairs(collisionParts2) do
				if not (collisionPart ~= collisionPart2 and collisionPart.Parent and collisionPart2.Parent) then
					continue
				end

				local noCollisionConstraint = Instance.new("NoCollisionConstraint")
				noCollisionConstraint.Part0 = collisionPart
				noCollisionConstraint.Part1 = collisionPart2
				noCollisionConstraint.Parent = parent
			end
		end
	else
		clearNoCollide(p) -- inferred equivalent call
	end
end

local function queueRebuildNoCollide(p, p2)
	if p == player.UserId or not v.NoCollideEnabled[p] or v3[p] then
		return
	end

	v3[p] = true

	task.delay(p2 and 0 or 0.12, function()
		v3[p] = nil
		rebuildNoCollideWith(p, p2)
	end)
end

local function setNoCollideWith(p, p2) -- 2 equivalent calls inferred from this helper
	if p == player.UserId then
		return
	end

	if p2 then
		v.NoCollideEnabled[p] = true

		if p == player.UserId or not v.NoCollideEnabled[p] or v3[p] then
			return
		end

		v3[p] = true

		local v10 = true
		task.delay(0, function()
			v3[p] = nil
			rebuildNoCollideWith(p, v10)
		end)
	else
		v.NoCollideEnabled[p] = nil
		clearNoCollide(p) -- inferred equivalent call
	end
end

local function getPromptOwnerUserId(p) -- 1 equivalent call inferred from this helper
	local parent = p.Parent

	if not parent then
		return nil
	end

	local model = parent:FindFirstAncestorOfClass("Model")

	local playerFromCharacter = model and Players:GetPlayerFromCharacter(model)

	if playerFromCharacter then
		return playerFromCharacter.UserId
	end

	if model then
		local ownerUserId = model:GetAttribute("OwnerUserId")

		if type(ownerUserId) == "number" then
			return ownerUserId
		end
	end

	return nil
end

local function suppressPromptForUser(instance, p)
	if
		p == player.UserId
		or not v.IsHidden(p)
		or (instance.Name == "SpeakerPrompt" or instance.Name == "HeldSpeakerPrompt_Local")
	then
		return
	end

	v.SuppressedPrompts[p] = v.SuppressedPrompts[p] or {}
	local suppressedPrompt = v.SuppressedPrompts[p]

	if suppressedPrompt[instance] == nil then
		suppressedPrompt[instance] = instance.Enabled
	end

	instance.Enabled = false

	if not object[instance] then
		object[instance] = instance:GetPropertyChangedSignal("Enabled"):Connect(function()
			if v.IsHidden(p) and instance.Parent then
				instance.Enabled = false
			end
		end)
	end
end

local function restoreSuppressedPrompt(p, p2) -- 2 equivalent calls inferred from this helper
	local suppressedPrompt = v.SuppressedPrompts[p2]
	local enabled = suppressedPrompt and suppressedPrompt[p]

	if enabled == nil then
		return
	end

	suppressedPrompt[p] = nil
	local connection = object[p]
	object[p] = nil

	if connection then
		connection:Disconnect()
	end

	if p.Parent then
		p.Enabled = enabled
	end
end

local function restoreSuppressedPromptsForUser(p)
	local suppressedPrompt = v.SuppressedPrompts[p]

	if not suppressedPrompt then
		return
	end

	for k in pairs(suppressedPrompt) do
		restoreSuppressedPrompt(k, p) -- inferred equivalent call
	end

	v.SuppressedPrompts[p] = nil
end

local function enforcePromptSuppressionInCharacter(folder, p)
	for _, proximityPrompt in ipairs(folder:GetDescendants()) do
		if proximityPrompt:IsA("ProximityPrompt") then
			suppressPromptForUser(proximityPrompt, p)
		end
	end
end

local function forgetSavedInstance(p, p2) -- 3 equivalent calls inferred from this helper
	local v10 = v4[p]

	if v10 then
		v10[p2] = nil
	end

	local savedSoundVolume = v.SavedSoundVolumes[p]

	if savedSoundVolume then
		savedSoundVolume[p2] = nil
	end

	local v11 = v5[p]
	local connection = v11 and v11[p2]

	if connection then
		v11[p2] = nil
		connection:Disconnect()
	end
end

local function trackSavedInstance(p, instance)
	local connections2 = v5[p]

	if not connections2 then
		connections2 = {}
		v5[p] = connections2
	end

	if not connections2[instance] then
		connections2[instance] = instance.Destroying:Connect(function()
			forgetSavedInstance(p, instance) -- inferred equivalent call
		end)
	end
end

local function clearSavedState(p)
	for _, connection in pairs(v5[p] or {}) do
		connection:Disconnect()
	end

	v5[p] = nil
	v4[p] = nil
	v.SavedSoundVolumes[p] = nil
end

local function setHiddenVisualProperty(instance, property, p, p2, p3, p4)
	local v10 = v4[p3]

	if p2 then
		if not v10 then
			v10 = {}
			v4[p3] = v10
		end

		if v10[instance] == nil then
			if p4 == nil then
				p4 = instance[property]
			end

			v10[instance] = { property = property, value = p4 }
			trackSavedInstance(p3, instance)
		end

		instance[property] = p
	else
		local v11 = v10 and v10[instance]

		if v11 then
			instance[v11.property] = v11.value
			forgetSavedInstance(p3, instance) -- inferred equivalent call
		end
	end
end

local function applyHiddenStateToInstance(instance, p, p2)
	if instance:IsA("BasePart") then
		local rciClothOriginalLTM = instance:GetAttribute("RCIClothOriginalLTM")

		if type(rciClothOriginalLTM) ~= "number" then
			rciClothOriginalLTM = nil
		end

		setHiddenVisualProperty(instance, "LocalTransparencyModifier", 1, p, p2, rciClothOriginalLTM)
	elseif instance:IsA("Decal") or instance:IsA("Texture") then
		setHiddenVisualProperty(instance, "Transparency", 1, p, p2)
	elseif instance:IsA("ParticleEmitter") or instance:IsA("Trail") or instance:IsA("Beam") then
		setHiddenVisualProperty(instance, "Enabled", false, p, p2)
	elseif instance:IsA("BillboardGui") or instance:IsA("SurfaceGui") then
		setHiddenVisualProperty(instance, "Enabled", false, p, p2)
	elseif instance:IsA("Sound") then
		v.SavedSoundVolumes[p2] = v.SavedSoundVolumes[p2] or {}
		local savedSoundVolume = v.SavedSoundVolumes[p2]

		if p then
			if savedSoundVolume[instance] == nil then
				savedSoundVolume[instance] = instance.Volume
				trackSavedInstance(p2, instance)
			end

			instance.Volume = 0
		else
			local volume = savedSoundVolume[instance]

			if volume ~= nil then
				instance.Volume = volume
				forgetSavedInstance(p2, instance) -- inferred equivalent call
			end
		end
	elseif instance:IsA("ProximityPrompt") and p then
		suppressPromptForUser(instance, p2)
	end
end

local function applyHideToCharacter(folder, p, p2)
	for _, descendant in ipairs(folder:GetDescendants()) do
		applyHiddenStateToInstance(descendant, p, p2)
	end

	if p then
		enforcePromptSuppressionInCharacter(folder, p2)
	else
		restoreSuppressedPromptsForUser(p2)
	end
end

local function isOwnedPlacedInstrumentModel(model, p): boolean -- 1 equivalent call inferred from this helper
	if model and model:IsA("Model") and model:GetAttribute("OwnerUserId") == p then
		return type((model:GetAttribute("InstrumentId"))) == "string"
	end

	return false
end

local function applyHideToModel(folder, p, p2)
	for _, descendant in ipairs(folder:GetDescendants()) do
		applyHiddenStateToInstance(descendant, p, p2)
	end

	if p then
		for _, proximityPrompt in ipairs(folder:GetDescendants()) do
			if proximityPrompt:IsA("ProximityPrompt") then
				suppressPromptForUser(proximityPrompt, p2)
			end
		end
	else
		restoreSuppressedPromptsForUser(p2)
		v.SavedSoundVolumes[p2] = v.SavedSoundVolumes[p2] or {}
	end
end

local function applyHiddenStateToOwnedPlacedInstruments(p, p2)
	for _, child in ipairs(workspace:GetChildren()) do
		if isOwnedPlacedInstrumentModel(child, p) then -- inferred equivalent call
			applyHideToModel(child, p2, p)
		end
	end
end

local function restoreRemainingSavedState(p)
	for k, v10 in pairs(v4[p] or {}) do
		if k.Parent then
			pcall(function()
				k[v10.property] = v10.value
			end)
		end
	end

	for k, volume in pairs(v.SavedSoundVolumes[p] or {}) do
		if k.Parent then
			pcall(function()
				k.Volume = volume
			end)
		end
	end

	clearSavedState(p)
end

local function enforceHiddenForUserId(p)
	if p == player.UserId then
		return
	end

	local playerByUserId = Players:GetPlayerByUserId(p)

	if not playerByUserId then
		return
	end

	local character = playerByUserId.Character

	if not character then
		return
	end

	applyHideToCharacter(character, v.IsHidden(p), p)

	if v.IsHidden(p) and p ~= player.UserId and v.NoCollideEnabled[p] and not v3[p] then
		v3[p] = true

		local v10 = false
		task.delay(0.12, function()
			v3[p] = nil
			rebuildNoCollideWith(p, v10)
		end)
	end

	applyHiddenStateToOwnedPlacedInstruments(p, v.IsHidden(p))
end

local function setHiddenForUserId(p, p2)
	if p == player.UserId then
		return
	end

	local speakerController = getSpeakerController() -- inferred equivalent call
	local playerByUserId = Players:GetPlayerByUserId(p)

	if playerByUserId then
		playerByUserId:SetAttribute("RCIHiddenLocally", p2 and true or nil)
	end

	if p2 then
		v.HiddenPlayer[p] = true

		if speakerController and speakerController.StopMusic then
			speakerController.StopMusic(p)
		else
			stopMusic(p) -- inferred equivalent call
		end

		if speakerController and speakerController.StopMetro then
			speakerController.StopMetro(p)
		else
			stopMetro(p)
		end

		setNoCollideWith(p, true) -- inferred equivalent call
		local playerByUserId2 = Players:GetPlayerByUserId(p)

		if playerByUserId2 and playerByUserId2.Character then
			applyHideToCharacter(playerByUserId2.Character, true, p)
		end

		applyHiddenStateToOwnedPlacedInstruments(p, true)
	else
		v.HiddenPlayer[p] = nil
		setNoCollideWith(p, false) -- inferred equivalent call
		local playerByUserId2 = Players:GetPlayerByUserId(p)

		if playerByUserId2 and playerByUserId2.Character then
			applyHideToCharacter(playerByUserId2.Character, false, p)
		else
			restoreSuppressedPromptsForUser(p)
		end

		applyHiddenStateToOwnedPlacedInstruments(p, false)
		restoreRemainingSavedState(p)

		if speakerController and speakerController.RequestSyncFor and v.CanHear(p) then
			speakerController.RequestSyncFor(p)
		end
	end

	if setPlayerHiddenState then
		setPlayerHiddenState:FireServer(p, p2)
	end

	if p2 and speakerController then
		if speakerController.DestroyHeldPrompt then
			speakerController.DestroyHeldPrompt(p)
		end

		local v10 = v.HeldHighlightByOwner[p]
		v.HeldHighlightByOwner[p] = nil

		if v10 then
			pcall(function()
				v10:Destroy()
			end)
		end

		local v11 = v.DroppedHighlightByOwner[p]

		if v11 then
			v11.Enabled = false
		end
	elseif speakerController and speakerController.EnsureHeldHighlight then
		speakerController.EnsureHeldHighlight(p)
	end

	if speakerController then
		if speakerController.SetDroppedMutedVisual then
			speakerController.SetDroppedMutedVisual(p)
		end

		if speakerController.RefreshDroppedPromptText then
			speakerController.RefreshDroppedPromptText(p)
		end
	end
end

local function setupPlacedInstrumentHooks()
	local v10 = {}
	local function watchModel(model)
		if not model:IsA("Model") or v10[model] then
			return
		end

		local connections2 = {}
		local v11 = nil
		local flag = false
		v10[model] = connections2

		local function currentOwnerId() -- 2 equivalent calls inferred from this helper
			local ownerUserId = model:GetAttribute("OwnerUserId")

			if
				model.Parent == workspace
				and type(ownerUserId) == "number"
				and type(model:GetAttribute("InstrumentId")) == "string"
			then
				return ownerUserId
			end

			return nil
		end

		local function restoreModel(p)
			for _, proximityPrompt in ipairs(model:GetDescendants()) do
				applyHiddenStateToInstance(proximityPrompt, false, p)

				if proximityPrompt:IsA("ProximityPrompt") then
					restoreSuppressedPrompt(proximityPrompt, p) -- inferred equivalent call
				end
			end
		end

		local function refresh()
			if v10[model] ~= connections2 then
				return
			end

			local ownerUserId = currentOwnerId() -- inferred equivalent call

			if v11 and v11 ~= ownerUserId then
				restoreModel(v11)
			end

			v11 = ownerUserId

			if ownerUserId and ownerUserId ~= player.UserId and v.IsHidden(ownerUserId) then
				applyHideToModel(model, true, ownerUserId)
			end
		end

		local function queueRefresh() -- 1 equivalent call inferred from this helper
			if flag then
				return
			end

			flag = true
			task.defer(function()
				flag = false
				refresh()
			end)
		end

		local function stopWatching(p) -- 2 equivalent calls inferred from this helper
			if v10[model] ~= connections2 then
				return
			end

			v10[model] = nil
			disconnectList(connections2)

			if p and v11 then
				restoreModel(v11)
			end
		end

		table.insert(connections2, model:GetAttributeChangedSignal("OwnerUserId"):Connect(queueRefresh))
		table.insert(connections2, model:GetAttributeChangedSignal("InstrumentId"):Connect(queueRefresh))
		table.insert(connections2, model.DescendantAdded:Connect(function(descendant)
			local ownerUserId = currentOwnerId() -- inferred equivalent call

			if ownerUserId ~= v11 then
				refresh()
			elseif ownerUserId and ownerUserId ~= player.UserId and v.IsHidden(ownerUserId) then
				applyHiddenStateToInstance(descendant, true, ownerUserId)
			end
		end))
		table.insert(connections2, model.AncestryChanged:Connect(function()
			if model.Parent == workspace then
				return
			end

			stopWatching(true) -- inferred equivalent call
		end))
		table.insert(connections2, model.Destroying:Connect(function()
			stopWatching(false) -- inferred equivalent call
		end))
		queueRefresh() -- inferred equivalent call
	end

	workspace.ChildAdded:Connect(watchModel)

	for _, child in ipairs(workspace:GetChildren()) do
		watchModel(child)
	end
end

local function watchCharacter(userId, character)
	local connections2 = {}

	table.insert(connections2, character.DescendantAdded:Connect(function(part)
		if v.IsHidden(userId) then
			applyHiddenStateToInstance(part, true, userId)

			if part.Parent == character and part:IsA("BasePart") and isImportantCollisionPart(part) then
				local v10 = userId

				if v10 == player.UserId or not v.NoCollideEnabled[v10] or v3[v10] then
					return
				end

				v3[v10] = true

				local v11 = false
				task.delay(0.12, function()
					v3[v10] = nil
					rebuildNoCollideWith(v10, v11)
				end)
			end
		end
	end))

	table.insert(connections2, character.AncestryChanged:Connect(function(_, parent)
		local v10 = not parent and v.NoCollideFolders[userId]

		if v10 then
			v10:ClearAllChildren()
		end
	end))
	replaceUserConnections(userId, connections2) -- inferred equivalent call

	if v.IsHidden(userId) then
		task.defer(function()
			local playerByUserId = Players:GetPlayerByUserId(userId)

			if
				not v.IsHidden(userId)
				or not playerByUserId
				or playerByUserId.Character ~= character
				or not character.Parent
			then
				return
			end

			applyHideToCharacter(character, true, userId)
			local v10 = userId

			if v10 == player.UserId or not v.NoCollideEnabled[v10] or v3[v10] then
				return
			end

			v3[v10] = true

			local v11 = true
			task.delay(0, function()
				v3[v10] = nil
				rebuildNoCollideWith(v10, v11)
			end)
		end)
	end

	refreshHiddenByHighlight(userId) -- inferred equivalent call
end

local function hookPlayerForHide(player2) -- 1 equivalent call inferred from this helper
	if player2 == player then
		return
	end

	if player2.Character then
		watchCharacter(player2.UserId, player2.Character)
	end

	player2.CharacterAdded:Connect(function(character)
		watchCharacter(player2.UserId, character)
	end)
end

local function hookLocalCharacter()
	disconnectList(connections)

	local character = player.Character

	if not character then
		return
	end

	table.insert(connections, character.DescendantAdded:Connect(function(part)
		if part.Parent ~= character or not part:IsA("BasePart") then
			return
		end

		for k, v10 in pairs(v.NoCollideEnabled) do
			if not v10 or k == player.UserId or not v.NoCollideEnabled[k] or v3[k] then
				continue
			end

			v3[k] = true

			local v11 = false
			task.delay(0.12, function()
				v3[k] = nil
				rebuildNoCollideWith(k, v11)
			end)
		end
	end))

	table.insert(connections, character.AncestryChanged:Connect(function(_, parent)
		if not parent then
			for k, v10 in pairs(v.NoCollideEnabled) do
				if not v10 then
					continue
				end

				local noCollideFolder = v.NoCollideFolders[k]

				if noCollideFolder then
					noCollideFolder:ClearAllChildren()
				end
			end
		end
	end))
end

local function setupPlayerHooks()
	for _, v10 in ipairs(Players:GetPlayers()) do
		hookPlayerForHide(v10) -- inferred equivalent call
	end

	Players.PlayerAdded:Connect(function(player2)
		if player2 == player then
			return
		end

		if player2.Character then
			watchCharacter(player2.UserId, player2.Character)
		end

		player2.CharacterAdded:Connect(function(character)
			watchCharacter(player2.UserId, character)
		end)
	end)

	Players.PlayerRemoving:Connect(function(player2)
		v.HiddenPlayer[player2.UserId] = nil
		clearSavedState(player2.UserId)

		restoreSuppressedPromptsForUser(player2.UserId)

		v.NoCollideEnabled[player2.UserId] = nil
		v.NoCollideLastBuild[player2.UserId] = nil
		v3[player2.UserId] = nil

		local v10 = v2[player2.UserId]

		if v10 then
			disconnectList(v10)
			v2[player2.UserId] = nil
		end

		local noCollideFolder = v.NoCollideFolders[player2.UserId]
		v.NoCollideFolders[player2.UserId] = nil

		if noCollideFolder then
			pcall(function()
				noCollideFolder:Destroy()
			end)
		end

		local userId = player2.UserId

		if userId == player.UserId then
			return
		end

		Players:GetPlayerByUserId(userId)

		v6[userId] = nil

		local v11 = v7[userId]
		v7[userId] = nil

		if v11 then
			pcall(function()
				v11:Destroy()
			end)
		end
	end)

	if player.Character then
		hookLocalCharacter()
	end

	player.CharacterAdded:Connect(function()
		task.defer(function()
			hookLocalCharacter()

			for k, v10 in pairs(v.NoCollideEnabled) do
				if not v10 or k == player.UserId or not v.NoCollideEnabled[k] or v3[k] then
					continue
				end

				v3[k] = true

				local v11 = true
				task.delay(0, function()
					v3[k] = nil
					rebuildNoCollideWith(k, v11)
				end)
			end
		end)
	end)
end

local function setupPromptSuppression() -- 1 equivalent call inferred from this helper
	ProximityPromptService.PromptShown:Connect(function(p)
		local promptOwnerUserId = getPromptOwnerUserId(p) -- inferred equivalent call

		if type(promptOwnerUserId) == "number" and v.IsHidden(promptOwnerUserId) then
			suppressPromptForUser(p, promptOwnerUserId)
		end
	end)
end

local function setupHiddenByRemote()
	if hiddenByStatusChanged then
		hiddenByStatusChanged.OnClientEvent:Connect(function(p, p2)
			setHiddenByHighlight(p, p2)
		end)
	end
end

local VisibilityController = {}

function VisibilityController.IsHidden(p)
	return v.IsHidden(p)
end

function VisibilityController.SetHiddenForUserId(p, p2)
	setHiddenForUserId(p, p2)
end

function VisibilityController.EnforceHiddenForUserId(p)
	enforceHiddenForUserId(p)
end

function VisibilityController.RebuildNoCollideWith(p, p2)
	rebuildNoCollideWith(p, p2)
end

function VisibilityController.EnforcePromptSuppressionInCharacter(p, p2)
	enforcePromptSuppressionInCharacter(p, p2)
end

function VisibilityController.RestoreSuppressedPromptsForUser(p)
	restoreSuppressedPromptsForUser(p)
end

function VisibilityController.Init(p)
	v = p
	player = v.Player

	local remotes = v.Remotes
	setPlayerHiddenState = remotes:WaitForChild("SetPlayerHiddenState")
	hiddenByStatusChanged = remotes:WaitForChild("HiddenByStatusChanged")
	setupPromptSuppression() -- inferred equivalent call
	setupPlayerHooks()
	setupPlacedInstrumentHooks()

	if hiddenByStatusChanged then
		hiddenByStatusChanged.OnClientEvent:Connect(function(p2, p3)
			setHiddenByHighlight(p2, p3)
		end)
	end
end

return VisibilityController