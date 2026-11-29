local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local LocalPlayer = Players.LocalPlayer
local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local mouse = LocalPlayer:GetMouse()

character:WaitForChild("Torso"):WaitForChild("ProximityPrompt"):Destroy()

LocalPlayer.CharacterAdded:Connect(function(character2)
	task.spawn(function()
		character2:WaitForChild("Torso"):WaitForChild("ProximityPrompt"):Destroy()
	end)
end)

local Highlight = script.Highlight
local v = nil
local v2 = false

local parent = script.Parent
local preview = parent.Preview
local viewportFrame = preview.ViewportFrame

local camera = Instance.new("Camera")
camera.FieldOfView = 40
viewportFrame.CurrentCamera = camera
camera.Parent = viewportFrame

local v3 = nil
local v4 = 0
local v5 = 15
local v6 = Vector3.new(0, 3, 10)
local v7 = Vector3.new(0, 0, 0)

local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.In)

local udim = UDim2.new(-0.51, 0, 0, 0)
local udim2 = UDim2.new(0, 0, 0, 0)

preview.Position = udim

local function updatePreview(adornee)
	if adornee == v or adornee == LocalPlayer.Character or not adornee and v2 then
		return
	end

	Highlight.Adornee = adornee
	v = adornee

	if adornee then
		v4 = 0

		if v3 then
			v3:Destroy()
			v3 = nil
		end

		TweenService:Create(preview, tweenInfo, { Position = udim2 }):Play()

		if v3 then
			v3:Destroy()
			v3 = nil
		end

		local clone = adornee:Clone()

		local rotationOffset = adornee:GetAttribute("RotationOffset")
		local positionOffset = adornee:GetAttribute("PositionOffset")
		local scaleOffset = adornee:GetAttribute("ScaleOffset")

		local cframe = CFrame.new()

		if rotationOffset and typeof(rotationOffset) == "Vector3" then
			cframe = CFrame.Angles(math.rad(rotationOffset.X), math.rad(rotationOffset.Y), (math.rad(rotationOffset.Z)))
		end

		if positionOffset and typeof(positionOffset) == "Vector3" then
			v7 = positionOffset
		else
			v7 = Vector3.new(0, 0, 0)
		end

		local v8 = (not scaleOffset or typeof(scaleOffset) ~= "number") and 1 or math.max(scaleOffset, 0.1)

		for _, part in ipairs(clone:GetDescendants()) do
			if not part:IsA("BasePart") then
				continue
			end

			if part:IsA("MeshPart") then
				part.Size *= v8
				part.Transform *= CFrame.new(Vector3.new(0, 0, 0))
			else
				local specialMesh = part:FindFirstChildWhichIsA("SpecialMesh")

				if specialMesh then
					specialMesh.Scale *= v8
				else
					part.Size *= v8
				end
			end

			part.Position *= v8
		end

		clone:PivotTo(CFrame.new(0, 0, 0) * cframe)

		clone.Parent = viewportFrame
		v3 = clone

		local primaryPart = clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart")

		if primaryPart then
			clone.PrimaryPart = primaryPart
			v5 = 6.25
			v6 = Vector3.new(0, 0, v5) + v7
		end
	else
		if parent:GetAttribute("Locked") == true then
			return
		end

		local tween = TweenService:Create(preview, tweenInfo2, { Position = udim })
		tween:Play()
		tween.Completed:Wait()
		tween:Destroy()
	end
end

RunService.Heartbeat:Connect(function()
	local target = mouse.Target
	local v8 = nil

	if target then
		if parent:GetAttribute("Locked") == true then
			return
		end

		if CollectionService:HasTag(target, "Interactive") then
			v8 = target
		elseif target.Parent and CollectionService:HasTag(target.Parent, "Interactive") then
			v8 = target.Parent
		elseif v2 then
			local parent2 = v2.Parent.Parent
			local v9 = nil

			if parent2 then
				if CollectionService:HasTag(parent2, "Interactive") then
					v9 = parent2
				elseif parent2.Parent and CollectionService:HasTag(parent2.Parent, "Interactive") then
					v9 = parent2.Parent
				end
			end

			updatePreview(v9)
		end
	else
		if parent:GetAttribute("Locked") == true then
			return
		end

		if v2 then
			local parent2 = v2.Parent.Parent
			local v9 = nil

			if parent2 then
				if CollectionService:HasTag(parent2, "Interactive") then
					v9 = parent2
				elseif parent2.Parent and CollectionService:HasTag(parent2.Parent, "Interactive") then
					v9 = parent2.Parent
				end
			end

			updatePreview(v9)
		end
	end

	updatePreview(v8)
end)

ProximityPromptService.PromptShown:Connect(function(p, _)
	v2 = p

	local parent2 = p.Parent.Parent
	local v8 = nil

	if parent2 then
		if parent:GetAttribute("Locked") == true then
			return
		end

		if CollectionService:HasTag(parent2, "Interactive") then
			v8 = parent2
		elseif parent2.Parent and CollectionService:HasTag(parent2.Parent, "Interactive") then
			v8 = parent2.Parent
		end
	end

	updatePreview(v8)
end)

ProximityPromptService.PromptHidden:Connect(function(_)
	v2 = false

	if v == nil or LocalPlayer.Character == nil or v2 then
		return
	end

	Highlight.Adornee = nil
	v = nil

	if parent:GetAttribute("Locked") == true then
		return
	end

	local tween = TweenService:Create(preview, tweenInfo2, { Position = udim })
	tween:Play()
	tween.Completed:Wait()
	tween:Destroy()
end)

RunService.RenderStepped:Connect(function(dt)
	if v3 and v3.PrimaryPart then
		v4 -= 0.5235987755982988 * dt

		local position = v3.PrimaryPart.Position

		local v8 = v6

		local v9 = position + ((CFrame.new(v7) * CFrame.Angles(0, v4, 0)).Position + v8)

		camera.CFrame = CFrame.new(v9, position + Vector3.new(0, v7.Y, 0))
	end

	if v3 and v3.PrimaryPart then
		v4 -= 0.5235987755982988 * dt

		local position = v3.PrimaryPart.Position

		local v8 = position + CFrame.Angles(0, v4, 0) * v6

		camera.CFrame = CFrame.lookAt(v8, position)
	end
end)