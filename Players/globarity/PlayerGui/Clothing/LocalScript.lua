local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RehearsalUI = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RehearsalUI"))
local Icon = require(ReplicatedStorage:WaitForChild("TopbarPlus"):WaitForChild("Icon"))

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local TryOnEvent = Remotes:WaitForChild("TryOnEvent")
local PurchaseEvent = Remotes:WaitForChild("PurchaseEvent")
local FetchCatalogFunction = Remotes:WaitForChild("FetchCatalogFunction")

local LocalPlayer = Players.LocalPlayer
local parent = script.Parent

local drawer = parent:WaitForChild("Drawer")
drawer.Visible = false
local catalogFrame = drawer:WaitForChild("CatalogFrame")
local itemTemplate = catalogFrame:WaitForChild("ItemTemplate")

local catalogStatus = drawer:WaitForChild("CatalogStatus")
local message = catalogStatus.Message
local retry = catalogStatus.Retry
RehearsalUI.AutoScale(drawer, { FillHeight = true })
RehearsalUI.Motion(drawer, "Right")

local v = {}
local v2 = 0
local v3 = {}
local flag = false
local v4 = false
local v5 = false
local v6 = 0
local count = 0
local function updateStatus() -- 5 equivalent calls inferred from this helper
	catalogStatus.Visible = drawer.Visible and v2 == 0
	retry.Visible = not flag
end

local function applyItems(result, p)
	local idSet = {}

	for i, item in ipairs(result) do
		if type(item) ~= "table" or type(item.Id) ~= "number" or type(item.Name) ~= "string" or idSet[item.Id] then
			continue
		end

		idSet[item.Id] = true
		local v7 = v[item.Id]

		if not v7 then
			v7 = itemTemplate:Clone()
			v7.Name = "CatalogItem_" .. tostring(item.Id)
			v7:SetAttribute("CatalogItem", true)
			v7.Visible = true
			local id = item.Id
			local assetType = item.AssetType
			v7.TryOnButton.Activated:Connect(function()
				if v3[id] then
					return
				end

				local now = os.clock()
				v3[id] = now
				v7.TryOnButton.Text = "..."
				TryOnEvent:FireServer(id, assetType)
				task.delay(10, function()
					if v3[id] ~= now then
						return
					end

					v3[id] = nil

					if v7.Parent then
						v7.TryOnButton.Text = "Try again"
					end
				end)
			end)
			v7.BuyButton.Activated:Connect(function()
				PurchaseEvent:FireServer(id)
			end)
			local icon = v7:FindFirstChild("Icon")

			if icon and icon:IsA("ImageLabel") then
				icon.Image = "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420"
			end

			v[id] = v7
			v2 += 1
		end

		v7.LayoutOrder = i
		v7.NameLabel.Text = item.Name
		v7.PriceLabel.Text = "R$" .. tostring(item.Price or 0)
		v7.Parent = catalogFrame
	end

	if p then
		for k, v7 in pairs(v) do
			if idSet[k] then
				continue
			end

			v7:Destroy()
			v[k] = nil
			v2 -= 1
		end
	end
end

local function populateCatalog()
	if flag or os.clock() < v6 then
		return
	end

	flag = true
	message.Text = "Loading clothes..."
	updateStatus() -- inferred equivalent call
	local success, result, v7 = pcall(function()
		return FetchCatalogFunction:InvokeServer()
	end)

	if not parent.Parent then
		return
	end

	local v8

	if success then
		if type(result) == "table" and #result > 0 and type(v7) == "table" then
			v8 = v7.state == "Ready"
		else
			v8 = false
		end
	else
		v8 = success
	end

	if success and type(result) == "table" and #result > 0 then
		applyItems(result, v8)
	end

	flag = false

	if v8 then
		count = 0
		v6 = os.clock() + math.clamp(v7.retryAfter or 300, 1, 300)
	else
		count += 1
		local v9

		if type(v7) == "table" then
			v9 = v7.retryAfter
		end

		v6 = os.clock() + math.clamp(tonumber(v9) or 2 ^ math.min(count, 5), 2, 30)
		message.Text = type(v7) == "table" and v7.state == "Loading" and "Loading clothes..."
			or "Clothes couldn't load yet."
	end

	updateStatus() -- inferred equivalent call
end
TryOnEvent.OnClientEvent:Connect(function(p, p2)
	v3[p] = nil
	local v7 = v[p]

	if v7 then
		v7.TryOnButton.Text = p2 and "Wear" or "Try again"
	end
end)
retry.Activated:Connect(function()
	if flag then
		return
	end

	v6 = 0
	task.spawn(populateCatalog)
end)

local v7 = Icon.new():setName("ClothingCatalog"):setImage(15726694719):setImageScale(0.65):setOrder(4):setWidth(44):setCaption("Clothing")
v7:bindEvent("selected", function(_, p)
	v5 = p == "ClothingTrigger"
	local v8 = LocalPlayer:GetAttribute("UIHidden") and Icon.getIcon("UIToggle")

	if v8 then
		v8:deselect()
	end

	parent.Enabled = true
	drawer.Visible = true
	updateStatus() -- inferred equivalent call
	task.spawn(populateCatalog)
end)
v7:bindEvent("deselected", function()
	v5 = false
	drawer.Visible = false
	updateStatus() -- inferred equivalent call
end)
drawer.Top.Close.Activated:Connect(function()
	v7:deselect()
end)
LocalPlayer:GetAttributeChangedSignal("UIHidden"):Connect(function()
	if LocalPlayer:GetAttribute("UIHidden") then
		v7:deselect()
	end
end)
parent.Destroying:Connect(function()
	v7:destroy()
end)

local catalogTrigger = nil
task.spawn(function()
	catalogTrigger = workspace:WaitForChild("Map"):WaitForChild("ClothesRoom"):WaitForChild("CatalogTrigger")
end)
local total = 0
local function isPlayerInsideTrigger(): boolean
	if not (catalogTrigger and catalogTrigger.Parent) then
		return false
	end

	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

	if not (humanoidRootPart and humanoidRootPart:IsA("BasePart")) then
		return false
	end

	local pointToObjectSpace = catalogTrigger.CFrame:PointToObjectSpace(humanoidRootPart.Position)
	local v8 = catalogTrigger.Size * 0.5
	return math.abs(pointToObjectSpace.X) <= v8.X + 0.5
		and math.abs(pointToObjectSpace.Y) <= v8.Y + 0.5
		and math.abs(pointToObjectSpace.Z) <= v8.Z + 0.5
end

RunService.Heartbeat:Connect(function(dt)
	total += dt

	if total < 0.1 then
		return
	end

	total = 0
	local playerInsideTrigger = isPlayerInsideTrigger()

	if playerInsideTrigger ~= v4 then
		v4 = playerInsideTrigger

		if playerInsideTrigger then
			if not (v7.isSelected or LocalPlayer:GetAttribute("UIHidden")) then
				v7:select("ClothingTrigger")
			end
		elseif v5 then
			v7:deselect()
		end
	end

	if drawer.Visible and not flag then
		local now = os.clock()

		if v6 <= now then
			task.spawn(populateCatalog)
		end
	end
end)
LocalPlayer.CharacterRemoving:Connect(function()
	v4 = false
	v7:deselect()
	drawer.Visible = false
	updateStatus() -- inferred equivalent call
end)

task.spawn(populateCatalog)