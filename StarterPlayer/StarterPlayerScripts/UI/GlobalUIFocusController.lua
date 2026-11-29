local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")

local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

GuiService.AutoSelectGuiEnabled = false

local function isActuallyVisible(instance): boolean
	while instance and instance ~= PlayerGui do
		if instance:IsA("GuiObject") then
			if instance.Visible == false then
				return false
			end
		elseif instance:IsA("ScreenGui") and instance.Enabled == false then
			return false
		end

		instance = instance.Parent
	end

	return true
end

local function isSelectableButton(button) -- 4 equivalent calls inferred from this helper
	local v = button:IsA("GuiButton")

	if v then
		if button.Selectable == true and button.Active == true then
			return isActuallyVisible(button)
		end

		return false
	end

	return v
end

local function getInfoPriorityTarget()
	local info = PlayerGui:FindFirstChild("Info")
	local buttons = PlayerGui:FindFirstChild("Buttons")

	if info then
		local edit = info:FindFirstChild("Edit")

		if edit and edit:IsA("GuiObject") and edit.Visible then
			local middle = edit:FindFirstChild("Middle")

			local section = middle and middle:FindFirstChild("Section")

			if section and isSelectableButton(section) then -- inferred equivalent call
				return section
			end
		end
	end

	if not buttons then
		return nil
	end

	local right = buttons:FindFirstChild("Right")

	local edit = right and right:FindFirstChild("Edit")

	if edit and isSelectableButton(edit) then -- inferred equivalent call
		return edit
	end

	return nil
end

local function getAllSelectableButtons()
	local descendants = {}

	for _, descendant in ipairs(PlayerGui:GetDescendants()) do
		if isSelectableButton(descendant) then -- inferred equivalent call
			table.insert(descendants, descendant)
		end
	end

	table.sort(descendants, function(a, b): boolean
		local absolutePosition = a.AbsolutePosition
		local absolutePosition2 = b.AbsolutePosition

		if math.abs(absolutePosition.Y - absolutePosition2.Y) > 6 then
			return absolutePosition.Y < absolutePosition2.Y
		end

		return absolutePosition.X < absolutePosition2.X
	end)

	return descendants
end

local function getBestTarget()
	local equipmentPicker = PlayerGui:FindFirstChild("EquipmentPicker")
	local close = equipmentPicker and equipmentPicker.Enabled and equipmentPicker:FindFirstChild("Close", true)

	if close and isSelectableButton(close) then -- inferred equivalent call
		return close
	end

	return getInfoPriorityTarget() or getAllSelectableButtons()[1]
end

local function toggleUIFocus() -- 1 equivalent call inferred from this helper
	local selectedObject = GuiService.SelectedObject

	if selectedObject and selectedObject.Parent and isActuallyVisible(selectedObject) then
		GuiService.SelectedObject = nil
		return
	end

	local bestTarget = getBestTarget()

	if not bestTarget then
		return
	end

	RunService.Heartbeat:Wait()
	GuiService.SelectedObject = bestTarget
end

ContextActionService:BindAction("GlobalUIFocusToggle", function(_, p)
	if p ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end

	toggleUIFocus() -- inferred equivalent call
	return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.ButtonY)