local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ColorGuardSystem = ReplicatedStorage:WaitForChild("ColorGuardSystem")
local FlagCloth = require(ColorGuardSystem:WaitForChild("FlagCloth"))
local FlagClothRenderer = require(ColorGuardSystem:WaitForChild("FlagClothRenderer"))
local v = {}
local total = 0
local v2 = true
local function hidden(player): boolean -- 3 equivalent calls inferred from this helper
	return player:GetAttribute("RCIHiddenLocally") == true
end

local function remove(p) -- 3 equivalent calls inferred from this helper
	local v3 = v[p]

	if v3 then
		FlagClothRenderer.destroy(v3.renderer, hidden(v3.player)) -- inferred equivalent call
		v[p] = nil
	end
end
local function refresh()
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return
	end

	local v3 = {}

	for _, player in Players:GetPlayers() do
		if hidden(player) then -- inferred equivalent call
			continue
		end

		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")

		if not humanoid or humanoid.Health <= 0 then
			continue
		end

		for _, tool in character:GetChildren() do
			if not (tool:IsA("Tool") and string.lower(tool.Name) == "flag" and tool:GetAttribute("FlowingFlag") == true) then
				continue
			end

			local handle = tool:FindFirstChild("Handle")
			local clothOrigin = handle and handle:FindFirstChild("ClothOrigin")
			local silk = tool:FindFirstChild("Silk")

			if not (clothOrigin and clothOrigin:IsA("Attachment") and silk and silk:IsA("BasePart")) then
				continue
			end

			local magnitude = (clothOrigin.WorldPosition - currentCamera.CFrame.Position).Magnitude
			local v4 = v[tool] ~= nil

			if magnitude < (v4 and 90 or 85) then
				table.insert(v3, {
					tool = tool,
					origin = clothOrigin,
					silk = silk,
					distance = magnitude,
					priority = magnitude - (v4 and 5 or 0),
					player = player,
					character = character,
					humanoid = humanoid
				})
			end
		end
	end

	table.sort(v3, function(a, b): boolean
		return a.priority < b.priority
	end)
	local toolSet = {}

	for i = 1, math.min(#v3, 6) do
		local v4 = v3[i]
		local tool = v4.tool
		toolSet[tool] = true

		if v[tool] then
			continue
		end

		local clothWidth = tool:GetAttribute("ClothWidth")
		local clothHeight = tool:GetAttribute("ClothHeight")

		if not (type(clothWidth) == "number" and type(clothHeight) == "number") then
			continue
		end

		if clothWidth <= 0 or clothWidth > 10 or clothHeight <= 0 or clothHeight > 10 then
			continue
		end

		v4.solver = FlagCloth.new(clothWidth, clothHeight, v4.origin.WorldCFrame)
		v4.colliders = {}

		for _, childName in { "Torso", "Head" } do
			local part = v4.character:FindFirstChild(childName)

			if part and part:IsA("BasePart") then
				table.insert(v4.colliders, {
					part = part,
					frame = part.CFrame,
					halfSize = part.Size / 2 + Vector3.new(0.25, 0.25, 0.3)
				})
			end
		end

		v4.renderer = FlagClothRenderer.new(v4.solver, v4.silk, v4.player.UserId)
		v[tool] = v4
	end

	for k in v do
		if not toolSet[k] then
			remove(k) -- inferred equivalent call
		end
	end
end

local postSimulationConnection = RunService.PostSimulation:Connect(function(dt)
	if not v2 then
		return
	end

	total += dt

	if total >= 0.25 then
		total = 0
		refresh()
	end

	local serverTimeNow = workspace:GetServerTimeNow()
	local v3 = Vector3.new(14, 3, 6) + workspace.GlobalWind * 0.35

	if v3.Magnitude > 35 then
		v3 = v3.Unit * 35
	end

	FlagClothRenderer.beginFrame()

	for ancestor, v4 in v do
		if
			hidden(v4.player) -- inferred equivalent call
			or ancestor.Parent ~= v4.character
			or v4.humanoid.Health <= 0
			or not (v4.origin:IsDescendantOf(ancestor) and v4.silk:IsDescendantOf(ancestor))
		then
			remove(ancestor) -- inferred equivalent call
		else
			local worldCFrame = v4.origin.WorldCFrame

			for _, collider in v4.colliders do
				collider.frame = collider.part.CFrame
			end

			FlagCloth.step(v4.solver, worldCFrame, dt, serverTimeNow, v3, v4.colliders)
			FlagClothRenderer.draw(v4.renderer, worldCFrame)
		end
	end
end)

script.Destroying:Once(function()
	v2 = false
	postSimulationConnection:Disconnect()

	for k in v do
		remove(k) -- inferred equivalent call
	end
end)