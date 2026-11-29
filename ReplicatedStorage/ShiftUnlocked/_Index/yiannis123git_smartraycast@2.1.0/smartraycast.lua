local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local Janitor = require(script.Parent.Janitor)

local v = {}

function TypeCheck(p, p2: string, flag: boolean?)
	local v2

	if typeof(p) == p2 then
		v2 = true
	elseif typeof(p) == "nil" then
		v2 = flag == true
	else
		v2 = false
	end

	assert(v2, string.format("[SmartRaycast] Expected " .. p2 .. " got %*", (typeof(p))))
end

function TableMemberCheck(items)
	if items == nil then
		return
	end

	for k, item in items do
		local v2 = typeof(k) == "number" and (typeof(item) == "Instance" or typeof(item) == "string")
		assert(
			v2,
			string.format(
				"[SmartRaycast] Invalid base table stracture expected {instance | string} got { [%*]: %*}",
				typeof(k),
				(typeof(item))
			)
		)
	end
end

local class = {}
class.__index = class

function class.new(name: string, items, canBeAdded, p, flag: boolean?, value: string?, flag2: boolean?, flag3: boolean?)
	local object = setmetatable({}, class)

	TypeCheck(name, "string")
	TypeCheck(items, "table", true)
	TypeCheck(canBeAdded, "function", true)
	TypeCheck(p, "EnumItem", true)
	TypeCheck(flag, "boolean", true)
	TypeCheck(value, "string", true)
	TypeCheck(flag2, "boolean", true)
	TypeCheck(flag3, "boolean", true)

	TableMemberCheck(items)

	assert(v[name] == nil, "[SmartRaycast] A channel with this name already exist: " .. name)

	object._Name = name

	object.RaycastParams = RaycastParams.new()

	local raycastParams = object.RaycastParams

	raycastParams.FilterType = p or Enum.RaycastFilterType.Exclude
	raycastParams.IgnoreWater = flag or false
	raycastParams.CollisionGroup = value or "Default"
	raycastParams.RespectCanCollide = flag2 or false
	raycastParams.BruteForceAllSlow = flag3 or false

	object._CanBeAdded = canBeAdded

	object._Janitor = Janitor.new()

	object._BaseArray = {}
	object._BaseMap = {}
	object._BaseCounter = 0

	if items then
		for _, item in items do
			object:AddToFilter(item)
		end
	end

	RunService:BindToRenderStep("SmartRaycast: " .. name, 0, function()
		raycastParams.FilterDescendantsInstances = object._BaseArray
	end)

	raycastParams.FilterDescendantsInstances = object._BaseArray

	object._GCCoroutine = coroutine.create(function()
		while true do
			wait(180)
			local count = 0
			local bases = {}

			for _, base in object._BaseArray do
				if base:FindFirstAncestorOfClass("DataModel") ~= nil then
					continue
				end

				count += 1
				bases[count] = base
			end

			for _, v2 in bases do
				object:_RemoveFromBase(v2)
			end
		end
	end)

	coroutine.resume(object._GCCoroutine)

	v[name] = object

	return object
end

function class:Destroy()
	coroutine.close(self._GCCoroutine)
	self._Janitor:Destroy()
	RunService:UnbindFromRenderStep("SmartRaycast: " .. self._Name)
	v[self._Name] = nil
end

function class:AddToFilter(instance)
	if typeof(instance) == "Instance" then
		self:_AppendToBase(instance)
		return
	end

	local tagged = CollectionService:GetTagged(instance)

	for _, v2 in tagged do
		self:_AppendToBase(v2)
	end

	self._Janitor:Add(CollectionService:GetInstanceAddedSignal(instance):Connect(function(p)
		self:_AppendToBase(p)
	end), "Disconnect", instance .. "Added")

	self._Janitor:Add(CollectionService:GetInstanceRemovedSignal(instance):Connect(function(p)
		self:_RemoveFromBase(p)
	end), "Disconnect", instance .. "Removed")
end

function class:RemoveFromFilter(instance)
	if typeof(instance) == "Instance" then
		self:_RemoveFromBase(instance)
		return
	end

	self._Janitor:Remove(instance .. "Added")
	self._Janitor:Remove(instance .. "Removed")

	local tagged = CollectionService:GetTagged(instance)

	for _, v2 in tagged do
		self:_RemoveFromBase(v2)
	end
end

function class:_AppendToBase(p)
	if self._BaseMap[p] == nil then
		self._BaseCounter += 1
		self._BaseArray[self._BaseCounter] = p
		self._BaseMap[p] = self._BaseCounter
	end
end

function class:_RemoveFromBase(p)
	local base = self._BaseMap[p]
	local base2 = self._BaseArray[self._BaseCounter]

	if base then
		if base == self._BaseCounter then
			self._BaseMap[p] = nil
			self._BaseArray[self._BaseCounter] = nil
			self._BaseCounter -= 1
		else
			self._BaseMap[p] = nil
			self._BaseArray[base] = base2
			self._BaseMap[base2] = base
			self._BaseArray[self._BaseCounter] = nil
			self._BaseCounter -= 1
		end
	end
end

function class:ForceUpdateFilter()
	self.RaycastParams.FilterDescendantsInstances = self._BaseArray
end

function class:Cast(vector3: Vector3, vector3_2: Vector3, p)
	return self:_RaycastOperation("Raycast", p, vector3, vector3_2)
end

function class:Blockcast(cframe: CFrame, vector3: Vector3, vector3_2: Vector3, p)
	return self:_RaycastOperation("Blockcast", p, cframe, vector3, vector3_2)
end

function class:Spherecast(vector3: Vector3, p: number, vector3_2: Vector3, p2)
	return self:_RaycastOperation("Spherecast", p2, vector3, p, vector3_2)
end

function class:Shapecast(p, vector3: Vector3, p2)
	return self:_RaycastOperation("Shapecast", p2, p, vector3)
end

function class:_RaycastOperation(p: string, p2, ...)
	p2 = p2 or Workspace
	local raycastParams = self.RaycastParams
	local v2 = raycastParams.FilterType == Enum.RaycastFilterType.Exclude
	local v3 = p2[p]

	local raycastParams2 = { ... }
	raycastParams2[#raycastParams2 + 1] = raycastParams

	if self._CanBeAdded == nil or v2 == false then
		return v3(p2, table.unpack(raycastParams2))
	end

	local canBeAdded = self._CanBeAdded

	while true do
		local v4 = v3(p2, table.unpack(raycastParams2))

		if v4 then
			if canBeAdded(v4.Instance) ~= true then
				return v4
			end

			raycastParams:AddToFilter(v4.Instance)
		end

		if v4 == nil then
			return nil
		end
	end
end

function GetChannel(p: string)
	return v[p]
end

return { GCCycleInterval = 180, ["CreateChannel"] = class.new, GetChannel = GetChannel }