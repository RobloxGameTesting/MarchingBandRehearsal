local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local edit = PlayerGui:WaitForChild("Buttons").Right:WaitForChild("Edit")

local info = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Info")

local Modules = ReplicatedStorage:WaitForChild("Modules")
require(Modules:WaitForChild("RehearsalUI"))
local Sections = require(Modules:WaitForChild("Sections"))
local Tags = require(Modules:WaitForChild("Tags"))
local TagStyle = require(Modules:WaitForChild("TagStyle"))

local parent = script.Parent
local edit2 = parent:WaitForChild("Edit")
local bottom = edit2:WaitForChild("Bottom")
local cancel = bottom:WaitForChild("Cancel")
local save = bottom:WaitForChild("Save")

local bio = edit2:WaitForChild("Bio")
local middle = edit2:WaitForChild("Middle")
local corps = middle:WaitForChild("Corps")
local section = middle:WaitForChild("Section")
local tag = middle:WaitForChild("Tag")

local groupInput = corps:WaitForChild("GroupInput")

local tweenInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local position = edit2.Position
local size = edit2.Size
local flag = false
local v = nil
local text = nil
local v2 = nil
local v3 = nil

for _, folder in { save, cancel } do
	for _, guiObject in folder:GetDescendants() do
		if not guiObject:IsA("GuiObject") then
			continue
		end

		guiObject.Active = false
		guiObject.Interactable = false
	end
end

middle.ZIndex = math.max(middle.ZIndex, bio.ZIndex + 1)

local function layoutPanel()
	local absoluteSize = parent.AbsoluteSize

	if UserInputService.TouchEnabled and absoluteSize.X > 0 and absoluteSize.Y > 0 then
		local v4 = math.min(absoluteSize.X - 16, (math.max(252, absoluteSize.X * size.X.Scale)))
		local v5 = math.min(absoluteSize.Y - 16, (math.max(264, absoluteSize.Y * size.Y.Scale)))
		edit2.Size = UDim2.fromOffset(v4, v5)
		position = UDim2.new(1, -v4 - 8, 1, -v5 - 8)
		bottom.Size = UDim2.new(1, 0, 0, 44)
		middle.Size = UDim2.new(1, 0, 0, 44)
		local touchGui = PlayerGui:FindFirstChild("TouchGui")

		if touchGui then
			parent.DisplayOrder = math.max(parent.DisplayOrder, touchGui.DisplayOrder + 1)
		end
	end

	if edit2.Visible and not flag then
		if v then
			v:Cancel()
		end

		edit2.Position = position
	end
end
parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutPanel)
PlayerGui.ChildAdded:Connect(function(child)
	if child.Name == "TouchGui" then
		layoutPanel()
	end
end)
layoutPanel()

local Dropdown = require(Modules:WaitForChild("Dropdown"))

local function canPlayerUseTag(p: string): boolean -- 2 equivalent calls inferred from this helper
	return Tags[p] ~= nil and LocalPlayer:GetAttribute("CanUseTag_" .. p) == true
end

local v4 = Dropdown.new(section, "Section")
local v5 = Dropdown.new(tag, "No Tag")

local function buildSectionEntries()
	local v6 = {}

	for k, section2 in pairs(Sections) do
		table.insert(v6, {
			Key = k,
			DisplayText = section2.String or k
		})
	end

	table.sort(v6, function(a, b): boolean
		if Sections[a.Key].IsEmpty == Sections[b.Key].IsEmpty then
			return a.DisplayText < b.DisplayText
		end

		return Sections[a.Key].IsEmpty == true
	end)

	v4:SetOptions(v6)
end

local function buildTagEntries()
	local key = v5:GetKey()
	local tagsReady = LocalPlayer:GetAttribute("TagsReady") == true

	local tagEntries = {}
	local v6 = {
		{ Key = "", DisplayText = "No Tag" }
	}

	for k, tag2 in pairs(Tags) do
		if canPlayerUseTag(k) then -- inferred equivalent call
			table.insert(tagEntries, {
				Key = k,
				TagKey = k,
				DisplayText = tag2.Display or k,
				Order = tag2.Order or 100
			})
		end
	end

	table.sort(tagEntries, function(a, b): boolean
		if a.Order == b.Order then
			return a.DisplayText < b.DisplayText
		end

		return a.Order < b.Order
	end)

	for _, v7 in ipairs(tagEntries) do
		table.insert(v6, v7)
	end

	v5:SetOptions(v6)
	local v7

	if tagsReady then
		if canPlayerUseTag(key) then -- inferred equivalent call
			v7 = key or ""
		else
			v7 = ""
		end
	else
		v7 = key or ""
	end

	v5:SetByKey(v7)
	tag.Active = tagsReady
	tag.Selectable = tagsReady
end

local function Hide()
	if flag then
		return
	end

	flag = true

	if v then
		v:Cancel()
	end

	v4:Close()
	v5:Close()
	edit.Active = false
	v = TweenService:Create(edit2, tweenInfo, {
		Position = UDim2.new(position.X, UDim.new(1, 4))
	})
	v.Completed:Once(function()
		edit2.Visible = false
		flag = false
		edit.Active = true
		edit.Visible = true
	end)
	v:Play()
end

local function syncFromPlayerInfo()
	local info2 = LocalPlayer:WaitForChild("Info")

	bio.Text = info2:WaitForChild("Bio").Value
	text = bio.Text
	groupInput.Text = tostring(info2:WaitForChild("Corps").Value)

	local value = info2:WaitForChild("Section").Value
	v2 = value
	v4:SetByKey(value)

	if v4._Label then
		v4._Label.Text = Sections[value] and (Sections[value].String or value or "Section") or "Section"
	end

	local equippedTag = info2:FindFirstChild("EquippedTag")
	local value2 = equippedTag and equippedTag:IsA("StringValue") and equippedTag.Value or ""
	v3 = value2
	v5:SetByKey(value2)

	if v5._Label then
		TagStyle.Apply(v5._Label, value2, "", Tags[value2] and "" or "No Tag")
		v5._Label.TextColor3 = v5._refTextColor
	end
end

local function truncateBio(text2: string) -- 2 equivalent calls inferred from this helper
	local v6 = utf8.len(text2)

	if not v6 then
		return ""
	end

	if v6 <= 500 then
		return text2
	end

	return (string.sub(text2, 1, (utf8.offset(text2, 501) or #text2 + 1) - 1))
end

local flag2 = false
bio:GetPropertyChangedSignal("Text"):Connect(function()
	if flag2 then
		return
	end

	local text2 = truncateBio(bio.Text) -- inferred equivalent call

	if text2 ~= bio.Text then
		flag2 = true
		bio.Text = text2
		flag2 = false
	end
end)

local function notifyProfile(text2) -- 5 equivalent calls inferred from this helper
	pcall(function()
		StarterGui:SetCore("SendNotification", {
			Title = "Profile update",
			Text = text2,
			Duration = 6
		})
	end)
end

corps.Activated:Connect(function()
	groupInput.Visible = not groupInput.Visible
end)

local v6 = nil
local function finishRequest() -- 3 equivalent calls inferred from this helper
	v6 = nil
	save.Active = true
	save.Interactable = true
end
local function doCancel()
	finishRequest() -- inferred equivalent call
	syncFromPlayerInfo()
	Hide()
end

local function doSave()
	if v6 or flag then
		return
	end

	local bio3 = truncateBio(bio.Text) -- inferred equivalent call
	local info2 = LocalPlayer:FindFirstChild("Info")
	local bio2 = info2 and info2:FindFirstChild("Bio")
	local value = bio2 and bio2:IsA("StringValue") and bio2.Value or ""
	local bioSaveAvailableAt = LocalPlayer:GetAttribute("BioSaveAvailableAt")
	local v7 = typeof(bioSaveAvailableAt) == "number"
		and math.ceil(bioSaveAvailableAt - workspace:GetServerTimeNow())
		or 0
	local v8 = bio3 ~= text

	if v8 and bio3 ~= value and v7 > 0 then
		notifyProfile(("You can update your bio again in %d seconds. Your draft is still here."):format(v7)) -- inferred equivalent call
	else
		local text2 = tonumber(groupInput.Text)

		if text2 and text2 == text2 and not (text2 < 0) and not (text2 > 9007199254740991) and text2 % 1 == 0 then
			local v9 = {
				id = HttpService:GenerateGUID(false),
				bio = bio.Text,
				corps = groupInput.Text,
				section = v4:GetKey(),
				tag = v5:GetKey()
			}

			v6 = v9
			save.Active = false
			save.Interactable = false

			if not v8 then
				bio3 = nil
			end

			local section2

			if v9.section ~= v2 then
				section2 = v9.section
			end

			local v10 = {}
			v10.Bio = bio3
			v10.Corps = text2
			v10.Section = section2
			v10.SeenInfoTutorial = Sections[v4:GetKey()] ~= nil or nil
			local equippedTag

			if LocalPlayer:GetAttribute("TagsReady") == true and v9.tag ~= v3 then
				equippedTag = v9.tag
			end

			v10.EquippedTag = equippedTag
			info:FireServer("Save", v10, v9.id)
			task.delay(15, function()
				if v6 ~= v9 then
					return
				end

				finishRequest() -- inferred equivalent call
				notifyProfile("The server hasn't confirmed your update. Your draft is still here; please try again.") -- inferred equivalent call
			end)
		else
			notifyProfile("Enter a valid group ID, or 0 to clear it. Your draft is still here.") -- inferred equivalent call
		end
	end
end

info.OnClientEvent:Connect(function(p, p2, p3, value)
	if p ~= "SaveResult" or not v6 or p2 ~= v6.id then
		return
	end

	local v7 = v6
	finishRequest() -- inferred equivalent call

	if p3 == true then
		if
			bio.Text == v7.bio
			and groupInput.Text == v7.corps
			and v4:GetKey() == v7.section
			and v5:GetKey() == v7.tag
		then
			Hide()
			return
		end

		notifyProfile("Your earlier changes were applied. Your newer edits are still here.") -- inferred equivalent call
	else
		notifyProfile(type(value) == "string" and value or "Your update was not accepted. Your draft is still here; please try again.") -- inferred equivalent call
	end
end)

cancel.Activated:Connect(doCancel)
save.Activated:Connect(doSave)

save.AutoButtonColor = false
cancel.AutoButtonColor = false
save.Selectable = true
cancel.Selectable = true

buildSectionEntries()
buildTagEntries()
syncFromPlayerInfo()

local flag3 = false
local function scheduleTagRefresh() -- 1 equivalent call inferred from this helper
	if flag3 then
		return
	end

	flag3 = true
	task.defer(function()
		flag3 = false
		buildTagEntries()
		local equippedTag = not edit2.Visible and LocalPlayer.Info:FindFirstChild("EquippedTag")

		if equippedTag then
			v5:SetByKey(equippedTag.Value)
		end
	end)
end

for k in pairs(Tags) do
	LocalPlayer:GetAttributeChangedSignal("CanUseTag_" .. k):Connect(scheduleTagRefresh)
end

LocalPlayer:GetAttributeChangedSignal("TagsReady"):Connect(scheduleTagRefresh)
LocalPlayer.Info:WaitForChild("Section").Changed:Connect(function(p)
	if not edit2.Visible or v4:GetKey() == v2 then
		v4:SetByKey(p)
	end

	v2 = p
end)
local equippedTag = LocalPlayer:WaitForChild("Info"):WaitForChild("EquippedTag")
equippedTag:GetPropertyChangedSignal("Value"):Connect(function()
	if not edit2.Visible then
		v5:SetByKey(equippedTag.Value)
	end
end)
local function onEditVisibility()
	if edit2.Visible then
		buildTagEntries()
		syncFromPlayerInfo()
		edit2.Position = UDim2.new(position.X, UDim.new(1, 4))
		v = TweenService:Create(edit2, tweenInfo, { Position = position })
		v:Play()
	end
end
edit2:GetPropertyChangedSignal("Visible"):Connect(onEditVisibility)
onEditVisibility()
scheduleTagRefresh() -- inferred equivalent call