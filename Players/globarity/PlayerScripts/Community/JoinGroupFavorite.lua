local Players = game:GetService("Players")
local AvatarEditorService = game:GetService("AvatarEditorService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CommunityMembership = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("CommunityMembership"))
local LocalPlayer = Players.LocalPlayer

task.wait(5)

local success, result = pcall(function()
	return LocalPlayer:IsInGroupAsync(CommunityMembership.GroupId)
end)

if success and not result then
	CommunityMembership.PromptJoin()
end

task.wait(2)

local v = os.clock() + 30

while LocalPlayer:GetAttribute("CommunityProfileReady") ~= true and os.clock() < v do
	task.wait(0.25)
end

if
	LocalPlayer:GetAttribute("CommunityProfileReady") ~= true
	or LocalPlayer:GetAttribute("SkipFavoritePrompt") == true
then
	return
end

local RememberFavoritePrompt = ReplicatedStorage:WaitForChild("RememberFavoritePrompt", 10)

if not RememberFavoritePrompt then
	return
end

local function promptResult(object, fn, p)
	local v2 = false
	local v3 = nil
	local connection = object:Connect(function(p2)
		v2 = true
		v3 = p2
	end)
	local v4 = pcall(fn)
	local v5 = os.clock() + p

	while v4 and not v2 and os.clock() < v5 do
		task.wait(0.25)
	end

	connection:Disconnect()
	local v6
	return if v4 and v2 then v3 else v6
end

if promptResult(AvatarEditorService.PromptAllowInventoryReadAccessCompleted, function()
	AvatarEditorService:PromptAllowInventoryReadAccess()
end, 30) ~= Enum.AvatarPromptResult.Success then
	return
end

local success2, result2 = pcall(function()
	return AvatarEditorService:GetFavoriteAsync(game.PlaceId, Enum.AvatarItemType.Asset)
end)

if not success2 then
	return
end

if result2 == true then
	RememberFavoritePrompt:FireServer()
elseif promptResult(AvatarEditorService.PromptSetFavoriteCompleted, function()
	AvatarEditorService:PromptSetFavorite(game.PlaceId, Enum.AvatarItemType.Asset, true)
end, 120) == Enum.AvatarPromptResult.Success then
	RememberFavoritePrompt:FireServer()
end