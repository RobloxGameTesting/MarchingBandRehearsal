local parent = script.Parent
local Icon = require(parent.Icon)

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local v = { TouchGui = true, RobloxTouchGui = true, Shiftlock = true, SprintGUI = true }

local v2 = false
local enableds = {}

local function syncHiddenAttribute() -- 3 equivalent calls inferred from this helper
	LocalPlayer:SetAttribute("UIHidden", v2)
end

local function shouldIgnoreGui(screenGui): boolean -- 2 equivalent calls inferred from this helper
	if not screenGui:IsA("ScreenGui") or v[screenGui.Name] then
		return true
	end

	for _, v3 in pairs(Icon.container) do
		if screenGui == v3 then
			return true
		end
	end

	return false
end

local function hideAllCustomUi()
	enableds = {}

	for _, child in ipairs(PlayerGui:GetChildren()) do
		if shouldIgnoreGui(child) then -- inferred equivalent call
			continue
		end

		enableds[child] = child.Enabled
		child.Enabled = false
	end

	v2 = true
	syncHiddenAttribute() -- inferred equivalent call
end

local function showAllCustomUi()
	for k, enabled in pairs(enableds) do
		if k and k.Parent then
			k.Enabled = enabled
		end
	end

	enableds = {}
	v2 = false
	syncHiddenAttribute() -- inferred equivalent call
end

local function keepNewUiHiddenWhileOff(screenGui)
	if not v2 then
		return
	end

	if not shouldIgnoreGui(screenGui) then -- inferred equivalent call
		enableds[screenGui] = screenGui.Enabled
		screenGui.Enabled = false
	end
end

syncHiddenAttribute() -- inferred equivalent call
PlayerGui.ChildAdded:Connect(keepNewUiHiddenWhileOff)

Icon.new():setName("UIToggle"):setOrder(1):setLabel("UI: ON"):autoDeselect(false):bindEvent("selected", function(object)
	hideAllCustomUi()
	object:setLabel("UI: OFF")
end):bindEvent("deselected", function(object)
	showAllCustomUi()
	object:setLabel("UI: ON")
end)