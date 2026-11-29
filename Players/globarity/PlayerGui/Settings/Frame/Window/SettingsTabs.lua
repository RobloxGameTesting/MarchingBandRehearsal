local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Modules = ReplicatedStorage:WaitForChild("Modules")
local RehearsalUI = require(Modules:WaitForChild("RehearsalUI"))
local parent = script.Parent
local parent2 = parent.Parent
local tabs = parent:WaitForChild("Tabs")
local main = parent:WaitForChild("Main")
local v = { FieldMarkings = main:WaitForChild("Frame"), Controls = main:WaitForChild("Controls") }
local PreferenceSliders = require(Modules:WaitForChild("PreferenceSliders"))
local SettingsControls = require(Modules:WaitForChild("SettingsControls"))
local controls = tabs:WaitForChild("Controls")
local preferences = controls:Clone()
preferences.Name = "Preferences"
preferences.LayoutOrder = 0
preferences.Label.Text = "Audio & View"
preferences.Label.UIPadding.PaddingRight = UDim.new(0, 0)
preferences.Parent = tabs
local fieldMarkings = tabs:WaitForChild("FieldMarkings")
fieldMarkings.LayoutOrder = 1
controls.LayoutOrder = 2
SettingsControls(v.Controls)
v.Preferences = PreferenceSliders(main)
local UserInputService = game:GetService("UserInputService")

if UserInputService.TouchEnabled then
	local screenGui = parent2:FindFirstAncestorOfClass("ScreenGui")
	local parent3 = screenGui.Parent
	local function aboveTouchControls(touchGui) -- 1 equivalent call inferred from this helper
		if touchGui and touchGui.Name == "TouchGui" then
			screenGui.DisplayOrder = math.max(screenGui.DisplayOrder, touchGui.DisplayOrder + 1)
		end
	end
	aboveTouchControls(parent3:FindFirstChild("TouchGui")) -- inferred equivalent call
	parent3.ChildAdded:Connect(aboveTouchControls)
	parent2.AnchorPoint = Vector2.new(0.5, 0.5)
	parent2.Position = UDim2.fromScale(0.5, 0.5)
	parent2.Size = UDim2.fromScale(0.9, 0.8)
	local uiSizeConstraint = Instance.new("UISizeConstraint")
	uiSizeConstraint.MaxSize = Vector2.new(640, 420)
	uiSizeConstraint.Parent = parent2

	for k in v do
		tabs[k].Size = UDim2.new(0.95, 0, 0, 44)
	end
end

local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function showPage(p)
	for k, v2 in v do
		local visible = k == p
		v2.Visible = visible
		local tab = tabs[k]
		local backgroundColor

		if visible then
			backgroundColor = Color3.new(1, 1, 1)
		else
			backgroundColor = Color3.new(0, 0, 0)
		end

		TweenService:Create(tab, tweenInfo, {
			BackgroundColor3 = backgroundColor,
			BackgroundTransparency = visible and 0.8 or 0.5
		}):Play()
	end
end

for childName in v do
	tabs:WaitForChild(childName).Activated:Connect(function()
		showPage(childName)
	end)
end

showPage("Preferences")

local close = parent2:WaitForChild("Top"):FindFirstChild("Close", true)

if close then
	close.Activated:Connect(function()
		parent2.Visible = false
	end)
end

RehearsalUI.Motion(parent2, "Bottom")