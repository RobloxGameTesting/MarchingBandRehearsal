local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local AvatarEditorService = game:GetService("AvatarEditorService")

local function copyItems(list)
	local clones = {}

	for i, item in ipairs(list) do
		clones[i] = table.clone(item)
	end

	return clones
end

local function createStore(fn, p, p2, searchCatalog, options)
	local v = p or os.clock
	local v2 = p2 or task.wait
	local v3 = copyItems(options or {})
	local v4 = 0
	local v5 = false
	local v6 = false
	local store = {}
	function store.Snapshot()
		local v7 = v6 and v() < v4
		return copyItems(v3), {
			state = v7 and "Ready" or v5 and "Loading" or #v3 > 0 and "Stale" or "Unavailable",
			retryAfter = v5 and 3 or math.max(1, v4 - v())
		}
	end

	function store.Fetch()
		if v5 or v() < v4 then
			return store.Snapshot()
		end

		v5 = true
		local v7 = {}
		local idSet = {}
		local nextPageCursorSet = {}
		local success = false
		local result = nil

		if searchCatalog then
			for i = 1, 2 do
				local success2, result2 = pcall(searchCatalog)

				if success2 and type(result2) == "table" and #result2 > 0 then
					v7 = result2
					success = true
					break
				end

				if i < 2 then
					v2(1)
				end

				result = result2
			end
		end

		if not success then
			success, result = pcall(function()
				local nextPageCursor = nil

				for _ = 1, 25 do
					local v8 = nil
					local v9 = nil

					for i = 1, 3 do
						local success2, result2 = pcall(fn, nextPageCursor)

						if success2 and type(result2) == "table" and type(result2.data) == "table" then
							v9 = result2
							break
						end

						if i < 3 then
							v2(i)
						end

						v8 = result2
					end

					assert(v9, "Catalog page failed: " .. tostring(v8))

					for _, v10 in ipairs(v9.data) do
						if not (type(v10) == "table" and type(v10.id) == "number" and v10.id > 0) then
							continue
						end

						if
							type(v10.name) ~= "string"
							or idSet[v10.id]
							or not (v10.assetType == 2 or v10.assetType == 11 or v10.assetType == 12)
						then
							continue
						end

						idSet[v10.id] = true
						table.insert(v7, {
							Id = v10.id,
							Name = v10.name,
							Price = v10.price or 0,
							Type = "Clothing",
							AssetType = v10.assetType,
							CreatorId = v10.creatorTargetId
						})
					end

					nextPageCursor = v9.nextPageCursor

					if nextPageCursor == nil or nextPageCursor == "" then
						return
					end

					local v10 = type(nextPageCursor) == "string" and not nextPageCursorSet[nextPageCursor]
					assert(v10, "Invalid/repeated catalog cursor")
					nextPageCursorSet[nextPageCursor] = true
				end

				error("Catalog exceeded the page limit")
			end)
		end

		v5 = false
		v6 = success and #v7 > 0

		if v6 then
			v3 = v7
			v4 = v() + 300
		else
			if #v3 == 0 then
				v3 = v7
			end

			v4 = v() + 10
			warn("[Clothing] Catalog refresh incomplete; retrying:", result or "empty response")
		end

		return store.Snapshot()
	end

	return store
end

local v = {
	{ Id = 116864923058035, Name = "2024 Blue Devils [+]", Price = 7, AssetType = 11 },
	{ Id = 118492490292260, Name = "2024 Blue Devils [-]", Price = 7, AssetType = 12 },
	{ Id = 134576807249315, Name = "2024 Santa Clara Vanguard [-]", Price = 7, AssetType = 12 },
	{ Id = 105817855945177, Name = "2025 Boston Crusaders [+]", Price = 7, AssetType = 11 },
	{ Id = 114655469486221, Name = "2024 Bluecoats [-]", Price = 7, AssetType = 12 },
	{ Id = 119900977558318, Name = "2017 Blue Devils [-]", Price = 7, AssetType = 12 },
	{ Id = 83720285483767, Name = "2024 Boston Crusaders Black [+]", Price = 7, AssetType = 11 },
	{ Id = 106531012202286, Name = "2025 Bluecoats [-]", Price = 7, AssetType = 12 },
	{ Id = 108702857290547, Name = "2024 Bluecoats [+]", Price = 7, AssetType = 11 },
	{ Id = 97807700549014, Name = "2024 Bluecoats v2 [+]", Price = 7, AssetType = 11 },
	{ Id = 107940720133747, Name = "2025 Bluecoats [+]", Price = 7, AssetType = 11 },
	{ Id = 100560759313391, Name = "2025 Boston Crusaders [-]", Price = 7, AssetType = 12 },
	{ Id = 99366754380839, Name = "2024 Mandarins [-]", Price = 7, AssetType = 12 },
	{ Id = 81143168924937, Name = "2026 Rhythm X [+]", Price = 7, AssetType = 11 },
	{ Id = 107041134068796, Name = "2024 Boston Crusaders Yellow [-]", Price = 7, AssetType = 12 },
	{ Id = 79197646729644, Name = "2024 Boston Crusaders Red [+]", Price = 7, AssetType = 11 },
	{ Id = 120882833467322, Name = "2024 Boston Crusaders Yellow [+]", Price = 7, AssetType = 11 },
	{ Id = 132527035155002, Name = "2024 Boston Crusaders Black [-]", Price = 7, AssetType = 12 },
	{ Id = 105707238624796, Name = "2026 Rhythm X [-]", Price = 7, AssetType = 12 },
	{ Id = 73136528071411, Name = "2024 Boston Crusaders Magenta [+]", Price = 7, AssetType = 11 },
	{ Id = 88713898565529, Name = "2017 Blue Devils [+]", Price = 7, AssetType = 11 },
	{ Id = 82462717822361, Name = "2024 Bluecoats v3 [+]", Price = 7, AssetType = 11 },
	{ Id = 94115475520861, Name = "2024 Boston Crusaders White [-]", Price = 7, AssetType = 12 },
	{ Id = 75328886776859, Name = "2024 Boston Crusaders Red [-]", Price = 7, AssetType = 12 },
	{ Id = 130283758478303, Name = "2024 Boston Crusaders White [+]", Price = 7, AssetType = 11 },
	{ Id = 96753580240918, Name = "2024 Santa Clara Vanguard [+]", Price = 7, AssetType = 11 },
	{ Id = 119499279468125, Name = "2024 Boston Crusaders Magenta [-]", Price = 7, AssetType = 12 }
}
local Catalog = { GroupId = 34886490, Items = {} }

for _, v2 in v do
	local groupId = Catalog.GroupId
	v2.Type = "Clothing"
	v2.CreatorId = groupId
end

Catalog.Items = copyItems(v)

local function searchCatalog()
	local catalogSearchParams = CatalogSearchParams.new()
	catalogSearchParams.CreatorType = Enum.CreatorTypeFilter.Group
	catalogSearchParams.CreatorId = Catalog.GroupId
	catalogSearchParams.AssetTypes = {
		Enum.AvatarAssetType.Shirt,
		Enum.AvatarAssetType.Pants,
		Enum.AvatarAssetType.TShirt
	}
	catalogSearchParams.Limit = 120
	local catalogAsync = AvatarEditorService:SearchCatalogAsync(catalogSearchParams)
	local idSet = {}
	local catalog = {}

	for _ = 1, 25 do
		for _, v2 in catalogAsync:GetCurrentPage() do
			local v3

			if type(v2.AssetType) == "string" then
				v3 = Enum.AssetType:FromName(v2.AssetType)
			else
				v3 = false
			end

			if not v3 or type(v2.Id) ~= "number" or type(v2.Name) ~= "string" or idSet[v2.Id] then
				continue
			end

			idSet[v2.Id] = true
			table.insert(catalog, {
				Id = v2.Id,
				Name = v2.Name,
				Price = v2.Price or 0,
				Type = "Clothing",
				AssetType = v3.Value,
				CreatorId = v2.CreatorTargetId
			})
		end

		if catalogAsync.IsFinished then
			break
		end

		catalogAsync:AdvanceToNextPageAsync()
	end

	return catalog
end

local store = createStore(function(p)
	local v2 = "https://catalog.roproxy.com/v2/search/items/details?Category=Clothing&CreatorType=Group&CreatorTargetId=" .. Catalog.GroupId

	if p then
		v2 ..= "&cursor=" .. HttpService:UrlEncode(p)
	end

	return HttpService:JSONDecode(HttpService:GetAsync(v2, true))
end, nil, nil, searchCatalog, v)

function Catalog.FetchGroupStore()
	local fetched, v2 = store.Fetch()
	Catalog.Items = copyItems(fetched)
	return fetched, v2
end

function Catalog.GetSnapshot()
	return store.Snapshot()
end

if RunService:IsStudio() then
	Catalog._Test = { CreateStore = createStore }
end

return Catalog