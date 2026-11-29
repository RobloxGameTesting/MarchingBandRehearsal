local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")

local LocalPlayer = Players.LocalPlayer

local function getPromptOwnerUserId(p) -- 1 equivalent call inferred from this helper
	local parent = p.Parent

	if not parent then
		return nil
	end

	local model = parent:FindFirstAncestorOfClass("Model")

	if not model then
		return nil
	end

	local ownerUserId = model:GetAttribute("OwnerUserId")
	return if type(ownerUserId) == "number" then ownerUserId else nil
end

local function isPitInstrumentPrompt(p): boolean -- 1 equivalent call inferred from this helper
	return p.Name == "EnterPlayingModePrompt" or p.Name == "PickupInstrumentPrompt"
end

local function enforcePromptOwnership(p) -- 3 equivalent calls inferred from this helper
	if not isPitInstrumentPrompt(p) then -- inferred equivalent call
		return
	end

	local promptOwnerUserId = getPromptOwnerUserId(p) -- inferred equivalent call

	if type(promptOwnerUserId) ~= "number" then
		return
	end

	if promptOwnerUserId ~= LocalPlayer.UserId then
		p.Enabled = false
	end
end

ProximityPromptService.PromptShown:Connect(function(p)
	enforcePromptOwnership(p) -- inferred equivalent call
end)

workspace.DescendantAdded:Connect(function(proximityPrompt)
	if proximityPrompt:IsA("ProximityPrompt") then
		task.defer(function()
			if proximityPrompt.Parent then
				enforcePromptOwnership(proximityPrompt) -- inferred equivalent call
			end
		end)
	end
end)

for _, proximityPrompt in ipairs(workspace:GetDescendants()) do
	if proximityPrompt:IsA("ProximityPrompt") then
		enforcePromptOwnership(proximityPrompt) -- inferred equivalent call
	end
end