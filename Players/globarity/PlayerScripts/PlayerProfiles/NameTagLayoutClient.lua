local CollectionService = game:GetService("CollectionService")
local TextService = game:GetService("TextService")

local v = {}

local function track(frame)
	if not frame:IsA("Frame") or v[frame] then
		return
	end

	local v2 = { connections = {}, metrics = {}, alive = true, pending = false }
	v[frame] = v2

	local function connect(object, p) -- 6 equivalent calls inferred from this helper
		table.insert(v2.connections, object:Connect(p))
	end
	local function cleanup()
		if not v2.alive then
			return
		end

		v2.alive = false

		for _, connection in ipairs(v2.connections) do
			connection:Disconnect()
		end

		v[frame] = nil
	end
	v2.cleanup = cleanup

	local function measure(p, p2)
		local contentText = p.ContentText
		local v3 = v2.metrics[p]

		if not v3 or v3.content ~= contentText then
			v3 = { content = contentText, sizes = {} }
			v2.metrics[p] = v3
		end

		local v4 = v3.sizes[p2]

		if not v4 then
			v4 = TextService:GetTextSize(contentText, p2, Enum.Font.SourceSansBold, Vector2.new(100000, 1000))
			v3.sizes[p2] = v4
		end

		return v4
	end

	local function layout()
		if not (v2.ready and v2.alive) then
			return
		end

		local x = frame.AbsoluteSize.X
		local y = frame.AbsoluteSize.Y

		if x <= 0 or y <= 0 then
			return
		end

		local v3 = { v2.name }

		if v2.sheenTag.Visible then
			table.insert(v3, v2.sheenTag)
		end

		if v2.flag.Visible then
			table.insert(v3, v2.flag)
		end

		if v2.fallback.Visible then
			table.insert(v3, v2.fallback)
		end

		local visible = v2.icon.Visible
		local v4 = #v3 + (visible and 1 or 0)
		local v5 = visible and 1 or 0
		local maxY = 1

		for _, v6 in ipairs(v3) do
			local v7 = measure(v6, 100) / 100
			v5 += v7.X
			maxY = math.max(maxY, v7.Y)
		end

		local v6 = v5 + math.max(v4 - 1, 0) * 0.18

		local textSize = math.clamp(
			math.floor((math.min(100, y / maxY, math.max(x - #v3 * 2 - v4 * 2, 1) / math.max(v6, 1)))),
			1,
			100
		)
		local v7

		while true do
			v7 = math.max(1, (math.floor(textSize * 0.18 + 0.5)))
			local v8 = (visible and textSize or 0) + math.max(v4 - 1, 0) * v7
			local v9 = visible and textSize or 0

			for _, v10 in ipairs(v3) do
				local v11 = measure(v10, textSize)
				v8 += math.ceil(v11.X) + 2
				v9 = math.max(v9, v11.Y)
			end

			if textSize == 1 or v8 <= x and v9 <= y then
				break
			end

			textSize -= 1
		end

		for _, v8 in ipairs(v3) do
			v8.TextSize = textSize
			v8.Size = UDim2.fromOffset(math.ceil(measure(v8, textSize).X) + 2, y)
		end

		v2.icon.Size = UDim2.fromOffset(textSize, textSize)
		v2.list.Padding = UDim.new(0, v7)
	end

	local function schedule()
		if v2.pending or not v2.alive then
			return
		end

		v2.pending = true
		task.defer(function()
			v2.pending = false

			if v2.alive then
				layout()
			end
		end)
	end

	local function bindChildren()
		if v2.ready then
			return
		end

		local playerName = frame:FindFirstChild("PlayerName")
		local flag = frame:FindFirstChild("Flag")
		local deviceIcon = frame:FindFirstChild("DeviceIcon")
		local deviceFallback = frame:FindFirstChild("DeviceFallback")
		local sheenTag = frame:FindFirstChild("SheenTag")
		local uiListLayout = frame:FindFirstChildOfClass("UIListLayout")

		if not (playerName and flag and deviceIcon and deviceFallback and sheenTag and uiListLayout) then
			return
		end

		v2.name = playerName
		v2.flag = flag
		v2.icon = deviceIcon
		v2.fallback = deviceFallback
		v2.list = uiListLayout
		v2.sheenTag = sheenTag
		v2.ready = true

		for _, v3 in ipairs({ playerName, flag, deviceFallback, sheenTag }) do
			local propertyChangedSignal = v3:GetPropertyChangedSignal("ContentText")
			local function fn()
				local metric = v2.metrics[v3]

				if (not metric or metric.content ~= v3.ContentText) and not v2.pending then
					if not v2.alive then
						return
					end

					v2.pending = true
					task.defer(function()
						v2.pending = false

						if v2.alive then
							layout()
						end
					end)
				end
			end

			connect(propertyChangedSignal, fn) -- inferred equivalent call
			connect(v3:GetPropertyChangedSignal("Visible"), schedule) -- inferred equivalent call
		end

		connect(deviceIcon:GetPropertyChangedSignal("Visible"), schedule) -- inferred equivalent call

		if not v2.pending then
			if not v2.alive then
				return
			end

			v2.pending = true
			task.defer(function()
				v2.pending = false

				if v2.alive then
					layout()
				end
			end)
		end
	end

	connect(frame.ChildAdded, bindChildren) -- inferred equivalent call
	connect(frame:GetPropertyChangedSignal("AbsoluteSize"), schedule) -- inferred equivalent call
	connect(frame.Destroying, cleanup) -- inferred equivalent call
	bindChildren()
end

local connection = CollectionService:GetInstanceAddedSignal("PlayerNameDeviceRow"):Connect(track)
local connection2 = CollectionService:GetInstanceRemovedSignal("PlayerNameDeviceRow"):Connect(function(p)
	local v2 = v[p]

	if v2 then
		v2.cleanup()
	end
end)

for _, v2 in ipairs(CollectionService:GetTagged("PlayerNameDeviceRow")) do
	track(v2)
end

script.Destroying:Once(function()
	connection:Disconnect()
	connection2:Disconnect()

	for _, v2 in pairs(v) do
		v2.cleanup()
	end
end)