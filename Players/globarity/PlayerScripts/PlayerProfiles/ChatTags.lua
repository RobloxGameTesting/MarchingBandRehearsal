local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Modules = ReplicatedStorage:WaitForChild("Modules")
local TagStyle = require(Modules:WaitForChild("TagStyle"))
local Tags = require(Modules:WaitForChild("Tags"))
local ChatWindowConfiguration = TextChatService:WaitForChild("ChatWindowConfiguration")

local font = Font.fromEnum(Enum.Font.SourceSansBold)
local color = Color3.new(0, 0, 0)

function TextChatService.OnChatWindowAdded(data)
	local textSource = data.TextSource
	local playerByUserId = textSource and Players:GetPlayerByUserId(textSource.UserId)
	local info = playerByUserId and playerByUserId:FindFirstChild("Info")
	local equippedTag = info and info:FindFirstChild("EquippedTag")

	if not equippedTag or equippedTag.Value == "" then
		return
	end

	local value = equippedTag.Value
	local display = TagStyle.GetDisplay(value, playerByUserId:GetAttribute("PlaytimeSeconds") or 0)

	if display == "" then
		return
	end

	local tag = Tags[value]
	local newMessageProperties = ChatWindowConfiguration:DeriveNewMessageProperties()
	local newMessageProperties2 = ChatWindowConfiguration:DeriveNewMessageProperties()
	newMessageProperties2.FontFace = font
	newMessageProperties2.TextStrokeColor3 = tag.OutlineColor or color
	newMessageProperties2.TextStrokeTransparency = 0
	newMessageProperties.PrefixTextProperties = newMessageProperties2
	newMessageProperties.PrefixText = TagStyle.Escape(display)

	local v = data.PrefixText .. " "
	newMessageProperties.Text = v .. data.Text

	if data.Translation ~= "" then
		newMessageProperties.Translation = v .. data.Translation
	end

	local v2 = data.Timestamp.UnixTimestampMillis / 1000

	if not (tag.GradientColors or tag.SheenColors) then
		newMessageProperties2.TextColor3 = tag.TextColor or Color3.new(1, 1, 1)

		return newMessageProperties
	end

	newMessageProperties2.TextColor3 = Color3.new(1, 1, 1)
	local uiGradient = Instance.new("UIGradient")
	local color2

	if tag.SheenColors then
		color2 = TagStyle.SheenSequence(tag, v2)
	else
		color2 = TagStyle.GradientSequence(tag, v2, display)
	end

	uiGradient.Color = color2

	uiGradient.Parent = newMessageProperties2
	return newMessageProperties
end