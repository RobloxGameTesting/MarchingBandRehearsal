local UI = {}
local RehearsalUI = require(script.Parent:WaitForChild("RehearsalUI"))

local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local fx = workspace:WaitForChild("FX")

local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0)

local random = Random.new()

local function GetProperty(descendant)
	if descendant:IsA("TextLabel") or descendant:IsA("TextButton") or descendant:IsA("TextBox") then
		return "TextTransparency"
	end

	if descendant:IsA("ViewportFrame") or descendant:IsA("ImageButton") or descendant:IsA("ImageLabel") then
		return "ImageTransparency"
	end

	if descendant:IsA("Frame") then
		return "BackgroundTransparency"
	end

	if descendant:IsA("ScrollingFrame") then
		return "ScrollBarImageTransparency"
	end
end

function UI:PlaySound(p, volume, playbackSpeed)
	local sound = Instance.new("Sound")
	sound.SoundId = tostring(p)
	sound.Parent = fx

	if volume then
		if type(volume) == "number" then
			sound.Volume = volume
		end

		if volume == "random" then
			sound.Volume = random:NextNumber(0.8, 1.4)
		end
	end

	if playbackSpeed then
		if type(playbackSpeed) == "number" then
			sound.PlaybackSpeed = playbackSpeed
		end

		if playbackSpeed == "random" then
			sound.PlaybackSpeed = random:NextNumber(0.8, 1.4)
		end
	end

	sound:Play()
	sound.Ended:Connect(function()
		sound:Destroy()
	end)
end

function UI.FadeIn(_, folder, duration)
	if not folder:HasTag("DisableFade") or folder:HasTag("Fading") then
		local tweenInfo2 = TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
		local descendants = folder:GetDescendants()
		descendants[#descendants + 1] = folder
		local v = nil

		for _, descendant in pairs(descendants) do
			local property = GetProperty(descendant)

			if not property then
				continue
			end

			if descendant:FindFirstChild("DefaultTransparencyValue") then
				v = TweenService:Create(descendant, tweenInfo2, {
					[property] = descendant:FindFirstChild("DefaultTransparencyValue").Value
				})
				v:Play()
			else
				local defaultTransparencyValue = Instance.new("NumberValue")
				defaultTransparencyValue.Name = "DefaultTransparencyValue"
				defaultTransparencyValue.Value = descendant[property]
				defaultTransparencyValue.Parent = descendant

				descendant[property] = 1
				v = TweenService:Create(descendant, tweenInfo2, {
					[property] = descendant:FindFirstChild("DefaultTransparencyValue").Value
				})
				v:Play()
			end

			folder:AddTag("Fading")
			v.Completed:Connect(function()
				CollectionService:RemoveTag(folder, "Fading")
			end)
		end

		CollectionService:GetInstanceAddedSignal("DisableFade"):Connect(function(p)
			if p == folder and v ~= nil then
				v:Cancel()
			end
		end)
	end
end

function UI.FadeOut(_, folder, duration)
	if not folder:HasTag("DisableFade") or folder:HasTag("Fading") then
		local tweenInfo2 = TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
		local descendants = folder:GetDescendants()
		descendants[#descendants + 1] = folder
		local v = nil

		for _, descendant in pairs(descendants) do
			local property = GetProperty(descendant)

			if not property then
				continue
			end

			if descendant:FindFirstChild("DefaultTransparencyValue") then
				v = TweenService:Create(descendant, tweenInfo2, { [property] = 1 })
				v:Play()
			else
				local defaultTransparencyValue = Instance.new("NumberValue")
				defaultTransparencyValue.Name = "DefaultTransparencyValue"
				defaultTransparencyValue.Value = descendant[property]
				defaultTransparencyValue.Parent = descendant

				v = TweenService:Create(descendant, tweenInfo2, { [property] = 1 })
				v:Play()
			end

			folder:AddTag("Fading")
			v.Completed:Connect(function()
				CollectionService:RemoveTag(folder, "Fading")
			end)
		end

		CollectionService:GetInstanceAddedSignal("DisableFade"):Connect(function(p)
			if p == folder and v ~= nil then
				v:Cancel()
			end
		end)
	end
end

local function GrowOnHover(instance)
	if not instance:GetAttribute("OriginalSize") then
		instance:SetAttribute("OriginalSize", instance.Size)
	end

	local originalSize = instance:GetAttribute("OriginalSize")
	local v, v2

	if instance:GetAttribute("growScale") then
		v = instance:GetAttribute("growScale").X
		v2 = instance:GetAttribute("growScale").Y
	else
		v = 0.05
		v2 = 0.05
	end

	local udim = UDim2.new(
		originalSize.X.Scale + v,
		originalSize.X.Offset,
		originalSize.Y.Scale + v2,
		originalSize.Y.Offset
	)

	instance.MouseEnter:Connect(function()
		TweenService:Create(instance, tweenInfo, { Size = udim }):Play()
	end)

	instance.MouseLeave:Connect(function()
		TweenService:Create(instance, tweenInfo, { Size = originalSize }):Play()
	end)
end

local function ShrinkOnClick(instance)
	if not instance:GetAttribute("OriginalSize") then
		instance:SetAttribute("OriginalSize", instance.Size)
	end

	local originalSize = instance:GetAttribute("OriginalSize")
	local v, v2

	if instance:GetAttribute("shrinkScale") then
		v = instance:GetAttribute("shrinkScale").X
		v2 = instance:GetAttribute("shrinkScale").Y
	else
		v = 0.01
		v2 = 0.01
	end

	local udim = UDim2.new(
		originalSize.X.Scale - v,
		originalSize.X.Offset,
		originalSize.Y.Scale - v2,
		originalSize.Y.Offset
	)

	local udim2 = UDim2.new(
		originalSize.X.Scale - v / 2,
		originalSize.X.Offset,
		originalSize.Y.Scale - v2 / 2,
		originalSize.Y.Offset
	)

	instance.MouseButton1Down:Connect(function()
		if instance.Size.X.Scale > originalSize.X.Scale then
			local v3 = v * 1.5
			local v4 = v2 * 1.5
			udim = UDim2.new(
				originalSize.X.Scale - v3,
				originalSize.X.Offset,
				originalSize.Y.Scale - v4,
				originalSize.Y.Offset
			)
		end

		TweenService:Create(instance, tweenInfo, { Size = udim }):Play()
	end)

	instance.MouseButton1Up:Connect(function()
		TweenService:Create(instance, tweenInfo, { Size = udim2 }):Play()
	end)
end

local function DimOnHover(p) -- 1 equivalent call inferred from this helper
	RehearsalUI.BindButtonFeedback(p)
end

local function SoundOnHover(instance) -- 1 equivalent call inferred from this helper
	instance.MouseEnter:Connect(function()
		local hoverSound = instance:GetAttribute("HoverSound") or "rbxassetid://876939830"
		UI:PlaySound(hoverSound)
	end)
end

local function SoundOnClick(instance) -- 1 equivalent call inferred from this helper
	instance.Activated:Connect(function()
		if instance:GetAttribute("Selected") == true then
			return
		end

		local clickSound = instance:GetAttribute("ClickSound") or "rbxassetid://4601634016"
		UI:PlaySound(clickSound)
	end)
end

local function DropdownToggle(instance, active)
	instance:SetAttribute("Active", active)
	local chevron = instance:FindFirstChild("Chevron")
	local options = instance:FindFirstChild("Options")
	local visible = active and true or false
	local rotation = active and 180 or 0

	if chevron then
		TweenService:Create(chevron, tweenInfo, { Rotation = rotation }):Play()
	end

	if options then
		options.Visible = visible
	end
end

local function ResetDropdown(button, p: string?)
	if not (button and button:IsA("TextButton")) then
		return
	end

	local label = button:FindFirstChild("Label")

	if label and label:IsA("TextLabel") then
		label.Text = p or button.Name
	end

	button:SetAttribute("SelectedValue", nil)
	button:SetAttribute("Selected", false)
end

local function Dropdown(instance)
	instance:SetAttribute("Active", false)

	local options = instance:FindFirstChild("Options")

	if options then
		options.Visible = false

		for _, button in pairs(options:GetChildren()) do
			if button:IsA("TextButton") then
				button.Activated:Connect(function()
					if instance:FindFirstChild("Label") and instance.Label:IsA("TextLabel") then
						instance.Label.Text = button.Label and button.Label.Text or button.Name
					end

					local v = button.Name

					if (not v or v == "") and button:FindFirstChild("Label") then
						v = button.Label.Text
					end

					instance:SetAttribute("SelectedValue", v)
					instance:SetAttribute("Selected", true)

					local parent = (instance.Name == "Section" or instance:GetAttribute("DropdownKind") == "Section")
						and instance.Parent

					if parent then
						local instrument = parent:FindFirstChild("Instrument")

						if instrument and instrument:IsA("TextButton") then
							ResetDropdown(instrument, "Instrument")
						end
					end

					DropdownToggle(instance, false)
				end)
			end
		end
	end

	instance.Activated:Connect(function()
		instance:SetAttribute("Active", not instance:GetAttribute("Active"))
		DropdownToggle(instance, instance:GetAttribute("Active"))
	end)
end

for _, v in pairs(CollectionService:GetTagged("GrowOnHover")) do
	GrowOnHover(v)
end

for _, v in pairs(CollectionService:GetTagged("ShrinkOnClick")) do
	ShrinkOnClick(v)
end

for _, v in pairs(CollectionService:GetTagged("DimOnHover")) do
	DimOnHover(v) -- inferred equivalent call
end

for _, v in pairs(CollectionService:GetTagged("SoundOnHover")) do
	SoundOnHover(v) -- inferred equivalent call
end

for _, v in pairs(CollectionService:GetTagged("SoundOnClick")) do
	SoundOnClick(v) -- inferred equivalent call
end

for _, v in pairs(CollectionService:GetTagged("Dropdown")) do
	Dropdown(v)
end

CollectionService:GetInstanceAddedSignal("GrowOnHover"):Connect(GrowOnHover)
CollectionService:GetInstanceAddedSignal("ShrinkOnClick"):Connect(ShrinkOnClick)
CollectionService:GetInstanceAddedSignal("DimOnHover"):Connect(DimOnHover)
CollectionService:GetInstanceAddedSignal("SoundOnHover"):Connect(SoundOnHover)
CollectionService:GetInstanceAddedSignal("SoundOnClick"):Connect(SoundOnClick)
CollectionService:GetInstanceAddedSignal("Dropdown"):Connect(Dropdown)

return UI