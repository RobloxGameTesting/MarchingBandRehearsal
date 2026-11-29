local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TagStyle = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("TagStyle"))
local v = {}

local function isEffectivelyVisible(k, currentCamera, playerGui, Workspace): boolean
	local instance = k
	local instance2 = nil

	while instance do
		if instance:IsA("GuiObject") then
			if not instance.Visible then
				return false
			end

			if instance.ClipsDescendants and instance ~= k then
				local absolutePosition = instance.AbsolutePosition
				local absoluteSize = instance.AbsoluteSize
				local absolutePosition2 = k.AbsolutePosition
				local absoluteSize2 = k.AbsoluteSize

				if
					absolutePosition2.X + absoluteSize2.X < absolutePosition.X
					or absolutePosition2.Y + absoluteSize2.Y < absolutePosition.Y
					or absolutePosition2.X > absolutePosition.X + absoluteSize.X
					or absolutePosition2.Y > absolutePosition.Y + absoluteSize.Y
				then
					return false
				end
			end
		elseif instance:IsA("ScreenGui") or instance:IsA("BillboardGui") or instance:IsA("SurfaceGui") then
			if not instance.Enabled then
				return false
			end

			instance2 = instance
			break
		end

		instance = instance.Parent
	end

	if not (instance2 and (instance2:IsDescendantOf(playerGui) or instance2:IsDescendantOf(Workspace))) then
		return false
	end

	if not currentCamera then
		return true
	end

	if instance2:IsA("ScreenGui") then
		local absolutePosition = k.AbsolutePosition
		local absoluteSize = k.AbsoluteSize
		local viewportSize = currentCamera.ViewportSize

		return absolutePosition.X + absoluteSize.X >= -64
			and absolutePosition.Y + absoluteSize.Y >= -64
			and absolutePosition.X <= viewportSize.X + 64
			and absolutePosition.Y <= viewportSize.Y + 64
	else
		if not instance2:IsA("BillboardGui") then
			return true
		end

		local adornee = instance2.Adornee or instance2.Parent

		if not adornee then
			return true
		end

		local v2 = nil

		if adornee:IsA("Attachment") then
			v2 = adornee.WorldPosition
		elseif adornee:IsA("BasePart") then
			v2 = adornee.Position
		end

		if not v2 then
			return true
		end

		local magnitude = (v2 - currentCamera.CFrame.Position).Magnitude

		if instance2.MaxDistance > 0 and instance2.MaxDistance < magnitude then
			return false
		end

		if
			instance2.ExtentsOffset ~= Vector3.new(0, 0, 0)
			or instance2.ExtentsOffsetWorldSpace ~= Vector3.new(0, 0, 0)
		then
			return true
		end

		local worldToViewportPoint = currentCamera:WorldToViewportPoint(v2 + (instance2.StudsOffsetWorldSpace + currentCamera.CFrame:VectorToWorldSpace(instance2.StudsOffset)))

		if worldToViewportPoint.Z <= 0 then
			return false
		end

		local viewportSize = currentCamera.ViewportSize
		local v3 = viewportSize.Y / (math.tan(math.rad(currentCamera.FieldOfView) / 2) * 2 * worldToViewportPoint.Z)
		local size = instance2.Size

		local v4 = viewportSize.X + math.abs(size.X.Offset) + math.abs(size.X.Scale) * v3
		local v5 = viewportSize.Y + math.abs(size.Y.Offset) + math.abs(size.Y.Scale) * v3
		local v6 = v4 * (math.abs(instance2.SizeOffset.X) + 1)
		local v7 = v5 * (math.abs(instance2.SizeOffset.Y) + 1)
		return worldToViewportPoint.X >= -v6
			and worldToViewportPoint.X <= viewportSize.X + v6
			and worldToViewportPoint.Y >= -v7
			and worldToViewportPoint.Y <= viewportSize.Y + v7
	end
end

local function track(label) -- 1 equivalent call inferred from this helper
	if label:IsA("TextLabel") then
		v[label] = true
	end
end

for _, v2 in ipairs(CollectionService:GetTagged(TagStyle.AnimationTag)) do
	track(v2) -- inferred equivalent call
end

CollectionService:GetInstanceAddedSignal(TagStyle.AnimationTag):Connect(track)
CollectionService:GetInstanceRemovedSignal(TagStyle.AnimationTag):Connect(function(p)
	v[p] = nil
end)

local v2 = 0
RunService.Heartbeat:Connect(function(dt)
	v2 += dt

	if v2 < 1 / 30 then
		return
	end

	v2 %= 1 / 30
	local serverTimeNow = workspace:GetServerTimeNow()
	local values = {}

	for k in pairs(v) do
		if k.Parent then
			if isEffectivelyVisible(k, workspace.CurrentCamera, PlayerGui, workspace) then
				local animatedTagKey = k:GetAttribute("AnimatedTagKey")
				local tagSheen = k:FindFirstChild("TagSheen")

				if tagSheen then
					if animatedTagKey then
						TagStyle.UpdateSheen(k, animatedTagKey, tagSheen, serverTimeNow)
					end
				else
					local tagTextPrefix = k:GetAttribute("TagTextPrefix")
					local tagTextSuffix = k:GetAttribute("TagTextSuffix")

					if
						type(animatedTagKey) == "string"
						and type(tagTextPrefix) == "string"
						and type(tagTextSuffix) == "string"
					then
						local tagDisplayOverride = k:GetAttribute("TagDisplayOverride")
						local v3 = animatedTagKey .. "|" .. (tagDisplayOverride or "")

						if not values[v3] then
							values[v3] = TagStyle.Format(animatedTagKey, serverTimeNow, tagDisplayOverride)
						end

						local text = tagTextPrefix .. values[v3] .. tagTextSuffix

						if k.Text ~= text then
							k.Text = text
						end
					end
				end
			end
		else
			v[k] = nil
		end
	end
end)