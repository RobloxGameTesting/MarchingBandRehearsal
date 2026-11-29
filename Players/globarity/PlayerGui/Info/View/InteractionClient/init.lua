local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GroupService = game:GetService("GroupService")

local Modules = ReplicatedStorage:WaitForChild("Modules")
local Tags = require(Modules:WaitForChild("Tags"))

local LocalPlayer = Players.LocalPlayer
local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
LocalPlayer:GetMouse()

task.spawn(function()
	local torso = character:FindFirstChild("Torso") or character:WaitForChild("Torso", 10)

	local proximityPrompt = torso and torso:FindFirstChild("ProximityPrompt")

	if proximityPrompt then
		proximityPrompt:Destroy()
	end
end)

LocalPlayer.CharacterAdded:Connect(function(character2)
	task.spawn(function()
		local torso = character2:FindFirstChild("Torso") or character2:WaitForChild("Torso", 10)

		local proximityPrompt = torso and torso:FindFirstChild("ProximityPrompt")

		if proximityPrompt then
			proximityPrompt:Destroy()
		end
	end)
end)

local Highlight = script:WaitForChild("Highlight")
local v = nil
local v2 = false

local parent = script.Parent
parent.Visible = false

local top = parent:WaitForChild("Top")
local title = top:WaitForChild("Title")
local close = top:WaitForChild("Close")
local hideButton = top:WaitForChild("HideButton")

local main = parent:WaitForChild("Window"):WaitForChild("Main")
local middle = main:WaitForChild("Middle")
local bio = main:WaitForChild("Bio")
local section = middle:WaitForChild("Section")
local tag = middle:WaitForChild("Tag")
local corps = main:WaitForChild("Corps")

local Main = script.Parent.Window.Main
local Preview = Main:WaitForChild("Preview")
local ViewportFrame = Preview:WaitForChild("ViewportFrame")

local camera = Instance.new("Camera")
camera.FieldOfView = 40
ViewportFrame.CurrentCamera = camera
camera.Parent = ViewportFrame

local v3 = nil
local v4 = nil
local v5 = 0
local v6 = 15
local v7 = Vector3.new(0, 3, 10)
local v8 = Vector3.new(0, 0, 0)

local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.In)

local udim = UDim2.new(0, 0, 0, 0)
local udim2 = UDim2.new(0, 0, 0, 0)

Preview.Position = udim

local v9 = {}

local function getGroupEmblemUrlCached(p)
	local v10 = tonumber(p)

	if not v10 or v10 <= 0 then
		return nil
	end

	if v9[v10] ~= nil then
		return v9[v10] ~= false and v9[v10] or nil
	end

	local success, result = pcall(function()
		return GroupService:GetGroupInfoAsync(v10)
	end)

	if success and result and type(result) == "table" then
		local emblemUrl = result.EmblemUrl

		if emblemUrl and type(emblemUrl) == "string" and emblemUrl ~= "" then
			v9[v10] = emblemUrl
			return emblemUrl
		end

		v9[v10] = false
		return nil
	end

	v9[v10] = false
	warn("GetGroupInfoAsync failed for group id:", v10)
	return nil
end

local function applyCorpsIconToImage(corps2, value) -- 2 equivalent calls inferred from this helper
	if not corps2 then
		return
	end

	corps2.Visible = false
	corps2.Image = ""

	if not value or tostring(value) == "" then
		return
	end

	local groupEmblemUrlCached = getGroupEmblemUrlCached(value)

	if groupEmblemUrlCached then
		corps2.Image = groupEmblemUrlCached
		corps2.Visible = true
	else
		corps2.Image = ""
		corps2.Visible = false
	end
end

local function getTagDisplayTextFromPlayerInfo(instance)
	local equippedTag = instance:FindFirstChild("EquippedTag")

	if not (equippedTag and equippedTag:IsA("StringValue")) then
		return "No Tag"
	end

	local value = equippedTag.Value

	if value == "" then
		return "No Tag"
	end

	local tag2 = Tags[value]

	if tag2 then
		return tag2.Display or value
	end

	return value
end

local function setTagDisplayText(text: string)
	if tag:FindFirstChild("Label") and tag.Label:IsA("TextLabel") then
		tag.Label.Text = text
	elseif tag:IsA("TextLabel") then
		tag.Text = text
	elseif tag:IsA("TextButton") then
		tag.Text = text
	end
end

local function setSectionDisplayText(text: string)
	if section:FindFirstChild("Label") and section.Label:IsA("TextLabel") then
		section.Label.Text = text
	elseif section:IsA("TextLabel") then
		section.Text = text
	elseif section:IsA("TextButton") then
		section.Text = text
	end
end

local function cleanProfilePreviewClone(folder)
	for _, descendant in ipairs(folder:GetDescendants()) do
		if
			descendant:IsA("Tool")
			or descendant:IsA("BaseScript")
			or descendant:IsA("ProximityPrompt")
			or descendant:IsA("Sound")
			or descendant:IsA("ParticleEmitter")
			or descendant:IsA("Trail")
			or descendant:IsA("Beam")
		then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
			descendant.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			descendant.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
		end
	end
end

close.Activated:Connect(function()
	parent.Visible = false
	v4 = nil
end)

local HidePlayerRequest = ReplicatedStorage:WaitForChild("HidePlayerRequest")

hideButton.Activated:Connect(function()
	local v10 = v4

	if not v10 and v then
		v10 = Players:GetPlayerFromCharacter(v)
	end

	if not (v10 and v10 ~= LocalPlayer) then
		return
	end

	HidePlayerRequest:Fire(v10.UserId, true)

	parent.Visible = false
	v4 = nil
end)
local function updatePreview(adornee)
	if adornee == v or adornee == LocalPlayer.Character or not adornee and v2 then
		return
	end

	if adornee and Players:FindFirstChild(adornee.Name) then
		print("Viewing " .. adornee.Name)

		local player = Players[adornee.Name]
		v4 = player
		local info = player:FindFirstChild("Info")

		if info then
			local bio2 = info:FindFirstChild("Bio")
			local section2 = info:FindFirstChild("Section")
			local corps2 = info:FindFirstChild("Corps")

			bio.Text = bio2 and bio2:IsA("StringValue") and bio2.Value or ""
			setSectionDisplayText(section2 and section2:IsA("StringValue") and section2.Value or "")
			local equippedTag = info:FindFirstChild("EquippedTag")
			local v10

			if equippedTag and equippedTag:IsA("StringValue") then
				v10 = equippedTag.Value

				if v10 == "" then
					v10 = "No Tag"
				else
					local tag2 = Tags[v10]

					v10 = tag2 and tag2.Display or v10
				end
			else
				v10 = "No Tag"
			end

			setTagDisplayText(v10)
			applyCorpsIconToImage(corps, corps2 and corps2.Value or 0) -- inferred equivalent call
		else
			bio.Text = ""
			setSectionDisplayText("")
			setTagDisplayText("No Tag")
			applyCorpsIconToImage(corps, 0) -- inferred equivalent call
		end

		if title:FindFirstChild("Label") and title.Label:IsA("TextLabel") then
			title.Label.Text = player.DisplayName .. "'s Profile (@" .. player.Name .. ")"
		elseif title:IsA("TextLabel") then
			title.Text = player.DisplayName .. "'s Profile (@" .. player.Name .. ")"
		end
	end

	Highlight.Adornee = adornee
	v = adornee

	if adornee then
		v5 = 0

		if v3 then
			v3:Destroy()
			v3 = nil
		end

		TweenService:Create(Preview, tweenInfo, { Position = udim2 }):Play()

		local clone = adornee:Clone()
		cleanProfilePreviewClone(clone)

		local rotationOffset = adornee:GetAttribute("RotationOffset")
		local positionOffset = adornee:GetAttribute("PositionOffset")
		local scaleOffset = adornee:GetAttribute("ScaleOffset")

		local cframe = CFrame.new()

		if rotationOffset and typeof(rotationOffset) == "Vector3" then
			cframe = CFrame.Angles(math.rad(rotationOffset.X), math.rad(rotationOffset.Y), (math.rad(rotationOffset.Z)))
		end

		if positionOffset and typeof(positionOffset) == "Vector3" then
			v8 = positionOffset
		else
			v8 = Vector3.new(0, 0, 0)
		end

		local v10 = (not scaleOffset or typeof(scaleOffset) ~= "number") and 1 or math.max(scaleOffset, 0.1)

		for _, part in ipairs(clone:GetDescendants()) do
			if not part:IsA("BasePart") then
				continue
			end

			if part:IsA("MeshPart") then
				part.Size *= v10
				part.Transform *= CFrame.new(Vector3.new(0, 0, 0))
			else
				local specialMesh = part:FindFirstChildWhichIsA("SpecialMesh")

				if specialMesh then
					specialMesh.Scale *= v10
				else
					part.Size *= v10
				end
			end

			part.Position *= v10
		end

		clone:PivotTo(CFrame.new(0, 0, 0) * cframe)

		clone.Parent = ViewportFrame
		v3 = clone

		local primaryPart = clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart")

		if primaryPart then
			clone.PrimaryPart = primaryPart
			v6 = 6.25
			v7 = Vector3.new(0, 0, v6) + v8
		end
	else
		if Main:GetAttribute("Locked") == true then
			return
		end

		local tween = TweenService:Create(Preview, tweenInfo2, { Position = udim })
		tween:Play()
		tween.Completed:Wait()
		tween:Destroy()
	end
end

RunService.Heartbeat:Connect(function()
	if v == nil or LocalPlayer.Character == nil or v2 then
		return
	end

	Highlight.Adornee = nil
	v = nil

	if Main:GetAttribute("Locked") == true then
		return
	end

	local tween = TweenService:Create(Preview, tweenInfo2, { Position = udim })
	tween:Play()
	tween.Completed:Wait()
	tween:Destroy()
end)

ProximityPromptService.PromptShown:Connect(function(p, _)
	v2 = p

	local parent2 = p.Parent.Parent
	local v10 = nil

	if parent2 then
		if Main:GetAttribute("Locked") == true then
			return
		end

		if CollectionService:HasTag(parent2, "Interactive") then
			v10 = parent2
		elseif parent2.Parent and CollectionService:HasTag(parent2.Parent, "Interactive") then
			v10 = parent2.Parent
		end
	end

	updatePreview(v10)
end)

ProximityPromptService.PromptHidden:Connect(function(_)
	v2 = false

	if not parent.Visible then
		if v == nil or LocalPlayer.Character == nil or v2 then
			return
		end

		Highlight.Adornee = nil
		v = nil

		if Main:GetAttribute("Locked") == true then
			return
		end

		local tween = TweenService:Create(Preview, tweenInfo2, { Position = udim })
		tween:Play()
		tween.Completed:Wait()
		tween:Destroy()
	end
end)

ProximityPromptService.PromptTriggered:Connect(function(prompt, _)
	if prompt.Parent.Name == "Torso" then
		parent.Visible = true
		updatePreview(prompt.Parent.Parent)
	end
end)

RunService.RenderStepped:Connect(function(dt)
	if v3 and v3.PrimaryPart then
		v5 -= 0.5235987755982988 * dt

		local position = v3.PrimaryPart.Position
		local v10 = position + CFrame.Angles(0, v5, 0) * v7

		camera.CFrame = CFrame.lookAt(v10, position)
	end
end)