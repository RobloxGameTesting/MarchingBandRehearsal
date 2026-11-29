local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local RehearsalUI = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RehearsalUI"))
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local v = {
	SpeakerMuteUI = true,
	SpeakerToolUI = true,
	InfoTutorialOverlay = true,
	PitPlaceGui = true,
	PitLeaveGui = true,
	InstrumentAudioGui = true,
	WindGui = true
}

for _, screenGui in ipairs(StarterGui:GetChildren()) do
	if screenGui:IsA("ScreenGui") then
		v[screenGui.Name] = true
	end
end

local function bind(button)
	if not button:IsA("GuiButton") then
		return
	end

	local screenGui = button:FindFirstAncestorOfClass("ScreenGui")

	if screenGui and v[screenGui.Name] then
		local v2

		if screenGui.Name == "Info" then
			v2 = screenGui:FindFirstChild("Edit")
		else
			v2 = false
		end

		local v3

		if screenGui.Name == "Info" then
			v3 = screenGui:FindFirstChild("View")
		else
			v3 = false
		end

		if
			screenGui.Name == "Settings"
			or screenGui.Name == "PoseUI"
			or screenGui.Name == "SprintGUI"
			or screenGui.Name == "Shiftlock"
			or v2 and button:IsDescendantOf(v2)
			or v3 and button:IsDescendantOf(v3)
		then
			button:SetAttribute("ButtonOutlineEnabled", false)
		end

		RehearsalUI.BindButtonFeedback(button)
	end
end

PlayerGui.DescendantAdded:Connect(function(button)
	if button:IsA("GuiButton") then
		task.defer(bind, button)
	end
end)

for _, descendant in ipairs(PlayerGui:GetDescendants()) do
	bind(descendant)
end