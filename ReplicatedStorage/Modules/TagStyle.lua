local CollectionService = game:GetService("CollectionService")
local Tags = require(script.Parent:WaitForChild("Tags"))
local TagStyle = {}
TagStyle.AnimationTag = "AnimatedPlayerTagText"

function TagStyle.Escape(p)
	return (tostring(p):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub("\"", "&quot;"):gsub("'", "&apos;"))
end

local function rgb(data) -- 3 equivalent calls inferred from this helper
	return string.format(
		"rgb(%d,%d,%d)",
		math.floor(data.R * 255 + 0.5),
		math.floor(data.G * 255 + 0.5),
		(math.floor(data.B * 255 + 0.5))
	)
end

local function gradientColor(data, p, p2, p3)
	local gradientColors = data.GradientColors
	local v = (p / (data.GradientPeriod or 6) + p2 / p3) % 1 * #gradientColors
	local v2 = math.floor(v) + 1
	local lerped = gradientColors[v2]:Lerp(gradientColors[v2 % #gradientColors + 1], v % 1)

	if data.Sparkle then
		local v3 = math.max(0, (math.cos(p * 4 + p2 * 2.4))) ^ 12
		lerped = lerped:Lerp(Color3.fromRGB(255, 255, 225), v3 * 0.8)
	end

	return lerped
end

function TagStyle.GradientSequence(p, p2, list)
	local v = math.max(utf8.len(list) or #list, 1)
	local v2 = math.clamp(v, 2, 20)
	local colorSequenceKeypoints = table.create(v2)

	for i = 1, v2 do
		local v3 = (i - 1) / (v2 - 1)
		colorSequenceKeypoints[i] = ColorSequenceKeypoint.new(v3, gradientColor(p, p2, v3 * (v - 1), v))
	end

	return ColorSequence.new(colorSequenceKeypoints)
end

function TagStyle.GetDisplay(p, p2)
	local tag = Tags[p]

	if not tag then
		return ""
	end

	if tag.Dynamic ~= "Playtime" then
		return tag.Display or p
	end

	local Players = game:GetService("Players")
	local localPlayer = Players.LocalPlayer
	local v = p2 or localPlayer and localPlayer:GetAttribute("PlaytimeSeconds") or 0
	return string.format("[%dh %dm]", math.floor(v / 3600), math.floor(v / 60) % 60)
end

local v = { 0, 0.28, 0.36, 0.63, 0.71, 1 }
local function bandColor(sheenColors, p)
	if p < 0.36 then
		return sheenColors[1]:Lerp(sheenColors[2], (math.clamp((p - 0.28) / 0.08, 0, 1)))
	end

	if p < 0.71 then
		return sheenColors[2]:Lerp(sheenColors[3], (math.clamp((p - 0.63) / 0.08, 0, 1)))
	end

	return sheenColors[3]:Lerp(sheenColors[1], (math.clamp((p - 1) / 0.08000000000000007, 0, 1)))
end

function TagStyle.SheenSequence(p, p2, value, value2)
	local v2 = value or 0
	local v3 = value2 or 1
	local sheenColors = p.SheenColors
	local v4 = p2 % p.GradientPeriod / p.GradientPeriod
	local v5 = v4 * 1.08
	local v6 = v4 * 1.4 - 0.2
	local v7 = { 0, 1 }
	local function addStop(p3) -- 6 equivalent calls inferred from this helper
		local v8 = v2 + p3 * v3

		if p3 >= 0 and p3 <= 1 and v8 > 0.00001 and v8 < 0.99999 then
			table.insert(v7, v8)
		end
	end

	addStop(0) -- inferred equivalent call
	addStop(1) -- inferred equivalent call

	for _, v8 in v do
		addStop((v8 + v5) % 1.08) -- inferred equivalent call
	end

	addStop(v6 - 0.15) -- inferred equivalent call
	addStop(v6) -- inferred equivalent call
	addStop(v6 + 0.15) -- inferred equivalent call
	table.sort(v7)
	local colorSequenceKeypoints = {}

	for _, v8 in v7 do
		local v9 = colorSequenceKeypoints[#colorSequenceKeypoints]

		if v9 and v8 - v9.Time < 1e-6 then
			continue
		end

		local v10 = math.clamp((v8 - v2) / v3, 0, 1)
		local v11 = bandColor(sheenColors, (v10 - v5) % 1.08)
		local v12 = math.max(0, 1 - math.abs(v10 - v6) / 0.15) * 0.28 + 0.72
		local color = Color3.new(v11.R * v12, v11.G * v12, v11.B * v12)
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(v8, color))
	end

	return ColorSequence.new(colorSequenceKeypoints)
end

function TagStyle.UpdateSheen(instance, p, p2, p3)
	local tag = Tags[p]
	local x = instance.AbsoluteSize.X

	if not tag or not tag.SheenColors or x <= 0 or instance.TextBounds.X <= 0 then
		return
	end

	local uiPadding = instance:FindFirstChildOfClass("UIPadding")
	local v2, v3

	if uiPadding then
		v2 = uiPadding.PaddingLeft.Scale + uiPadding.PaddingLeft.Offset / x
		v3 = uiPadding.PaddingRight.Scale + uiPadding.PaddingRight.Offset / x
	else
		v2 = 0
		v3 = 0
	end

	local v4 = math.max(0, 1 - v2 - v3)
	local v5 = math.min(instance.TextBounds.X / x, v4)

	if v5 <= 0 then
		return
	end

	local textXAlignment = instance.TextXAlignment
	local v6

	if textXAlignment == Enum.TextXAlignment.Center then
		v6 = (v4 - v5) / 2
	else
		v6 = textXAlignment ~= Enum.TextXAlignment.Right and 0 or v4 - v5
	end

	local v7 = v2 + v6
	p2.Color = TagStyle.SheenSequence(tag, p3, v7, v5)
end

function TagStyle.Format(p, value, p2)
	local tag = Tags[p]

	if not tag then
		return ""
	end

	local v2 = p2 or TagStyle.GetDisplay(p)
	local v3

	if tag.GradientColors then
		local v4 = utf8.len(v2) or #v2
		local count = 0
		local v5 = {}

		for _, v6 in utf8.codes(v2) do
			table.insert(
				v5,
				string.format(
					"<font color=\"%s\">%s</font>",
					rgb(gradientColor(tag, value or 0, count, v4)), -- inferred equivalent call
					TagStyle.Escape(utf8.char(v6))
				)
			)
			count += 1
		end

		v3 = table.concat(v5)
	else
		v3 = string.format(
			"<font color=\"%s\">%s</font>",
			rgb(tag.TextColor or Color3.new(1, 1, 1)), -- inferred equivalent call
			TagStyle.Escape(v2)
		)
	end

	if tag.OutlineColor then
		return (string.format(
			"<stroke color=\"%s\" thickness=\"%s\" transparency=\"0\" joins=\"round\">%s</stroke>",
			rgb(tag.OutlineColor), -- inferred equivalent call
			tostring(tag.OutlineThickness or 1),
			v3
		))
	end

	return v3
end

function TagStyle:Apply(p, tagTextPrefix, tagTextSuffix, tagDisplayOverride)
	local v2 = p and Tags[p]
	local gradientColors = v2 and (v2.GradientColors or v2.SheenColors)
	tagTextPrefix = tagTextPrefix or ""
	tagTextSuffix = tagTextSuffix or ""
	self.RichText = true
	self:SetAttribute("TagTextPrefix", tagTextPrefix)
	self:SetAttribute("TagTextSuffix", tagTextSuffix)
	self:SetAttribute("TagDisplayOverride", tagDisplayOverride)
	self:SetAttribute("AnimatedTagKey", gradientColors and p or nil)
	self.Text = tagTextPrefix .. (v2 and TagStyle.Format(p, workspace:GetServerTimeNow(), tagDisplayOverride) or "") .. tagTextSuffix
	local tagSheen = self:FindFirstChild("TagSheen")

	if v2 and v2.SheenColors then
		if not tagSheen then
			local tagSheen2 = Instance.new("UIGradient")
			tagSheen2.Name = "TagSheen"
			tagSheen2.Color = TagStyle.SheenSequence(v2, workspace:GetServerTimeNow())
			tagSheen2.Parent = self
		end
	elseif tagSheen then
		tagSheen:Destroy()
	end

	if gradientColors then
		CollectionService:AddTag(self, TagStyle.AnimationTag)
	else
		CollectionService:RemoveTag(self, TagStyle.AnimationTag)
	end
end

return TagStyle