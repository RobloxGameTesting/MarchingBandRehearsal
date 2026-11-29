local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Modules = ReplicatedStorage:WaitForChild("Modules")
local Icon = require(ReplicatedStorage:WaitForChild("TopbarPlus"):WaitForChild("Icon"))
local EquipmentPickerPanel = require(Modules:WaitForChild("EquipmentPickerPanel"))
local info = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Info")
local section = LocalPlayer:WaitForChild("Info"):WaitForChild("Section")

local equipmentPicker = Instance.new("ScreenGui")
equipmentPicker.Name = "EquipmentPicker"
equipmentPicker.Enabled = false
equipmentPicker.ResetOnSpawn = false
equipmentPicker.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
equipmentPicker.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
equipmentPicker.DisplayOrder = 20
equipmentPicker.Parent = PlayerGui

local v = Icon.new():setName("EquipmentPicker"):setImage(97146358282033):setImageScale(0.65):setOrder(1.5):setWidth(44):setCaption("Choose equipment")
local v2 = nil
local flag = nil
local v3 = nil

local function choose(section2, instrument)
	if v3 or not equipmentPicker.Enabled then
		return
	end

	local guid = HttpService:GenerateGUID(false)
	v3 = guid
	v2:SetError("")
	v2:SetPending(true)
	info:FireServer("SelectEquipment", { Section = section2, Instrument = instrument }, guid)
	task.delay(15, function()
		if v3 == guid then
			v3 = nil
			v2:SetPending(false)
			v2:SetError("Your selection hasn't been confirmed. Please try again.")
		end
	end)
end

info.OnClientEvent:Connect(function(p, p2, p3, value)
	if p ~= "EquipmentResult" or not v3 or p2 ~= v3 then
		return
	end

	v3 = nil
	v2:SetPending(false)

	if p3 then
		v:deselect()
	else
		v2:SetError(value or "Couldn't equip that instrument. Please try again.")
	end
end)

local function refreshSelection()
	if not (v2 and equipmentPicker.Enabled) then
		return
	end

	local character = LocalPlayer.Character
	local tool = character and character:FindFirstChildWhichIsA("Tool")
	local name = tool and tool.Name

	if name and section.Value == "Color Guard" then
		name = name:lower()
	end

	v2:SetSelected(section.Value, name)
end

v:bindEvent("selected", function()
	local v4 = LocalPlayer:GetAttribute("UIHidden") and Icon.getIcon("UIToggle")

	if v4 then
		v4:deselect()
	end

	if flag then
		return
	end

	if not v2 then
		flag = true
		v2 = EquipmentPickerPanel.Create(equipmentPicker, choose, function()
			v:deselect()
		end)
		flag = false
	end

	if not v.isSelected then
		return
	end

	equipmentPicker.Enabled = true
	v2:SetError("")
	refreshSelection()
	v2:SetOpen(true)
end)
v:bindEvent("deselected", function()
	v3 = nil

	if v2 then
		v2:SetOpen(false)
	end
end)

LocalPlayer:GetAttributeChangedSignal("UIHidden"):Connect(function()
	if LocalPlayer:GetAttribute("UIHidden") then
		v:deselect()
	elseif not v.isSelected then
		equipmentPicker.Enabled = false
	end
end)
local function watchCharacter(character)
	character.ChildAdded:Connect(function(tool)
		if tool:IsA("Tool") then
			refreshSelection()
		end
	end)
	character.ChildRemoved:Connect(function(tool)
		if tool:IsA("Tool") then
			refreshSelection()
		end
	end)
end
LocalPlayer.CharacterAdded:Connect(watchCharacter)

if LocalPlayer.Character then
	watchCharacter(LocalPlayer.Character)
end

section.Changed:Connect(refreshSelection)
equipmentPicker.Destroying:Once(function()
	v:destroy()
end)