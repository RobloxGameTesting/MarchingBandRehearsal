wait(0)
local LocalPlayer = game.Players.LocalPlayer

local clones = {}

for _, child in ipairs(workspace:GetChildren()) do
	if child.Name ~= "TrafficSignal" then
		continue
	end

	for _, child2 in ipairs(child.D1:GetChildren()) do
		if not (child2.Name:sub(1, 2) == "3M" or child2.Name:sub(1, 2) == "PV") then
			continue
		end

		for _, child3 in ipairs(child2.Lights:GetChildren()) do
			child3.Light.Enabled = false
			local clone = child3.Light:Clone()
			clone.Parent = LocalPlayer.PlayerGui
			clone.Adornee = child3
			clone.Enabled = true
			clone.ResetOnSpawn = false
			table.insert(clones, clone)
		end
	end
end

for _, v in ipairs(clones) do
	local RunService = game:GetService("RunService")
	RunService.RenderStepped:Connect(function()
		if not (v.Parent and v.Adornee and v.Adornee.Parent and workspace.CurrentCamera) then
			return
		end

		if (v.Adornee.Position - workspace.CurrentCamera.CFrame.p).magnitude < 500 then
			local imageTransparency = v.Adornee.Light.On.ImageTransparency
			local v2 = math.max(
				math.min(
					(math.abs((v.Adornee.Position - workspace.CurrentCamera.CFrame.p).magnitude) - v.Adornee.Configuration.CutoffDistance.Value) / v.Adornee.Configuration.DistanceCutoffSmoothness.Value,
					1
				),
				0
			)
			local v3 = v.Adornee.Position - workspace.CurrentCamera.CFrame.p
			local v4 = math.max(
				math.min(
					(math.abs(180 - math.abs((math.deg((math.atan2(v3.X, v3.Z))))) - (180 - math.abs(v.Adornee.Orientation.Y))) - v.Adornee.Configuration.CutoffAngle.Value) / v.Adornee.Configuration.AngleCutoffSmoothness.Value,
					1
				),
				0
			)
			local v5 = math.max(math.min(imageTransparency + v2 + v4, 1), 0)
			v.On.ImageTransparency = v5
			v.LightInfluence = v5
		end
	end)
end

local localPlayer = game.Players.LocalPlayer

local clones2 = {}

for _, child in ipairs(workspace:GetChildren()) do
	if child.Name ~= "TrafficSignal" then
		continue
	end

	for _, child2 in ipairs(child.D2:GetChildren()) do
		if not (child2.Name:sub(1, 2) == "3M" or child2.Name:sub(1, 2) == "PV") then
			continue
		end

		for _, child3 in ipairs(child2.Lights:GetChildren()) do
			child3.Light.Enabled = false
			local clone = child3.Light:Clone()
			clone.Parent = localPlayer.PlayerGui
			clone.Adornee = child3
			clone.Enabled = true
			clone.ResetOnSpawn = false
			table.insert(clones2, clone)
		end
	end
end

for _, v in ipairs(clones2) do
	local RunService = game:GetService("RunService")
	RunService.RenderStepped:Connect(function()
		if not (v.Parent and v.Adornee and v.Adornee.Parent and workspace.CurrentCamera) then
			return
		end

		if (v.Adornee.Position - workspace.CurrentCamera.CFrame.p).magnitude < 500 then
			local imageTransparency = v.Adornee.Light.On.ImageTransparency
			local v2 = math.max(
				math.min(
					(math.abs((v.Adornee.Position - workspace.CurrentCamera.CFrame.p).magnitude) - v.Adornee.Configuration.CutoffDistance.Value) / v.Adornee.Configuration.DistanceCutoffSmoothness.Value,
					1
				),
				0
			)
			local v3 = v.Adornee.Position - workspace.CurrentCamera.CFrame.p
			local v4 = math.max(
				math.min(
					(math.abs(180 - math.abs((math.deg((math.atan2(v3.X, v3.Z))))) - (180 - math.abs(v.Adornee.Orientation.Y))) - v.Adornee.Configuration.CutoffAngle.Value) / v.Adornee.Configuration.AngleCutoffSmoothness.Value,
					1
				),
				0
			)
			local v5 = math.max(math.min(imageTransparency + v2 + v4, 1), 0)
			v.On.ImageTransparency = v5
			v.LightInfluence = v5
		end
	end)
end

local localPlayer2 = game.Players.LocalPlayer

local clones3 = {}

for _, child in ipairs(workspace:GetChildren()) do
	if child.Name ~= "TrafficSignal" then
		continue
	end

	for _, child2 in ipairs(child.D3:GetChildren()) do
		if not (child2.Name:sub(1, 2) == "3M" or child2.Name:sub(1, 2) == "PV") then
			continue
		end

		for _, child3 in ipairs(child2.Lights:GetChildren()) do
			child3.Light.Enabled = false
			local clone = child3.Light:Clone()
			clone.Parent = localPlayer2.PlayerGui
			clone.Adornee = child3
			clone.Enabled = true
			clone.ResetOnSpawn = false
			table.insert(clones3, clone)
		end
	end
end

for _, v in ipairs(clones3) do
	local RunService = game:GetService("RunService")
	RunService.RenderStepped:Connect(function()
		if not (v.Parent and v.Adornee and v.Adornee.Parent and workspace.CurrentCamera) then
			return
		end

		if (v.Adornee.Position - workspace.CurrentCamera.CFrame.p).magnitude < 500 then
			local imageTransparency = v.Adornee.Light.On.ImageTransparency
			local v2 = math.max(
				math.min(
					(math.abs((v.Adornee.Position - workspace.CurrentCamera.CFrame.p).magnitude) - v.Adornee.Configuration.CutoffDistance.Value) / v.Adornee.Configuration.DistanceCutoffSmoothness.Value,
					1
				),
				0
			)
			local v3 = v.Adornee.Position - workspace.CurrentCamera.CFrame.p
			local v4 = math.max(
				math.min(
					(math.abs(180 - math.abs((math.deg((math.atan2(v3.X, v3.Z))))) - (180 - math.abs(v.Adornee.Orientation.Y))) - v.Adornee.Configuration.CutoffAngle.Value) / v.Adornee.Configuration.AngleCutoffSmoothness.Value,
					1
				),
				0
			)
			local v5 = math.max(math.min(imageTransparency + v2 + v4, 1), 0)
			v.On.ImageTransparency = v5
			v.LightInfluence = v5
		end
	end)
end

local localPlayer3 = game.Players.LocalPlayer

local clones4 = {}

for _, child in ipairs(workspace:GetChildren()) do
	if child.Name ~= "TrafficSignal" then
		continue
	end

	for _, child2 in ipairs(child.D4:GetChildren()) do
		if not (child2.Name:sub(1, 2) == "3M" or child2.Name:sub(1, 2) == "PV") then
			continue
		end

		for _, child3 in ipairs(child2.Lights:GetChildren()) do
			child3.Light.Enabled = false
			local clone = child3.Light:Clone()
			clone.Parent = localPlayer3.PlayerGui
			clone.Adornee = child3
			clone.Enabled = true
			clone.ResetOnSpawn = false
			table.insert(clones4, clone)
		end
	end
end

for _, v in ipairs(clones4) do
	local RunService = game:GetService("RunService")
	RunService.RenderStepped:Connect(function()
		if not (v.Parent and v.Adornee and v.Adornee.Parent and workspace.CurrentCamera) then
			return
		end

		if (v.Adornee.Position - workspace.CurrentCamera.CFrame.p).magnitude < 500 then
			local imageTransparency = v.Adornee.Light.On.ImageTransparency
			local v2 = math.max(
				math.min(
					(math.abs((v.Adornee.Position - workspace.CurrentCamera.CFrame.p).magnitude) - v.Adornee.Configuration.CutoffDistance.Value) / v.Adornee.Configuration.DistanceCutoffSmoothness.Value,
					1
				),
				0
			)
			local v3 = v.Adornee.Position - workspace.CurrentCamera.CFrame.p
			local v4 = math.max(
				math.min(
					(math.abs(180 - math.abs((math.deg((math.atan2(v3.X, v3.Z))))) - (180 - math.abs(v.Adornee.Orientation.Y))) - v.Adornee.Configuration.CutoffAngle.Value) / v.Adornee.Configuration.AngleCutoffSmoothness.Value,
					1
				),
				0
			)
			local v5 = math.max(math.min(imageTransparency + v2 + v4, 1), 0)
			v.On.ImageTransparency = v5
			v.LightInfluence = v5
		end
	end)
end