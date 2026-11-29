local Promise

if script.Parent:FindFirstChild("Promise") then
	Promise = require(script.Parent.Promise)
else
	Promise = nil
end

local object = setmetatable({}, {
	__tostring = function(): string
		return "IndicesReference"
	end
})

local object2 = setmetatable({}, {
	__tostring = function(): string
		return "LinkToInstanceIndex"
	end
})

local Janitor = {
	["ClassName"] = nil,
	["ClassName"] = nil,
	["ClassName"] = nil,
	["ClassName"] = nil,
	["ClassName"] = nil,
	["ClassName"] = nil,
	["ClassName"] = nil,
	["ClassName"] = nil,
	["ClassName"] = nil,
	["ClassName"] = nil,
	["ClassName"] = nil,
	["ClassName"] = nil,
	["ClassName"] = nil,
	ClassName = "Janitor",
	CurrentlyCleaning = true,
	SuppressInstanceReDestroy = false,
	[object] = nil
}

Janitor.__index = Janitor

local v = { ["function"] = true, thread = true, RBXScriptConnection = "Disconnect" }

function Janitor.new()
	return (setmetatable({ CurrentlyCleaning = false, [object] = nil }, Janitor))
end

function Janitor.Is(p): boolean
	return type(p) == "table" and getmetatable(p) == Janitor
end

Janitor.instanceof = Janitor.Is

function Janitor:Add(p, p2, p3)
	if p3 then
		self:Remove(p3)

		local v2 = self[object]

		if not v2 then
			v2 = {}
			self[object] = v2
		end

		v2[p3] = p
	end

	local typeName = typeof(p)
	local v2 = p2 or v[typeName] or "Destroy"

	if typeName == "function" or typeName == "thread" then
		if v2 ~= true then
			warn(string.format(
				"Object is a %* and as such expected `true?` for the method name and instead got %*. Traceback: %*",
				typeName,
				tostring(v2),
				debug.traceback(nil, 2)
			))
		end
	elseif not p[v2] then
		warn(string.format(
			"Object %* doesn't have method %*, are you sure you want to add it? Traceback: %*",
			tostring(p),
			tostring(v2),
			debug.traceback(nil, 2)
		))
	end

	self[p] = v2
	return p
end

function Janitor:AddPromise(object3)
	if not Promise then
		return object3
	end

	if not Promise.is(object3) then
		error(string.format(
			"Invalid argument #1 to 'Janitor:AddPromise' (Promise expected, got %* (%*)) Traceback: %*",
			typeof(object3),
			tostring(object3),
			debug.traceback(nil, 2)
		))
	end

	if object3:getStatus() ~= Promise.Status.Started then
		return object3
	end

	local v2 = newproxy(false)
	local v3 = self:Add(Promise.new(function(callback, _, callback2)
		if callback2(function()
			object3:cancel()
		end) then
			return
		end

		callback(object3)
	end), "cancel", v2)

	v3:finallyCall(self.Remove, self, v2)
	return v3
end

function Janitor:Remove(p)
	local v2 = self[object]

	local v3 = v2 and v2[p]

	if not v3 then
		return self
	end

	local v4 = self[v3]

	if v4 then
		if v4 == true then
			if type(v3) == "function" then
				v3()
			else
				local v5

				if coroutine.running() ~= v3 then
					v5 = pcall(function()
						task.cancel(v3)
					end)
				end

				if not v5 then
					task.defer(function()
						if v3 then
							task.cancel(v3)
						end
					end)
				end
			end
		else
			local v5 = v3[v4]

			if v5 then
				if self.SuppressInstanceReDestroy and v4 == "Destroy" and typeof(v3) == "Instance" then
					pcall(v5, v3)
				else
					v5(v3)
				end
			end
		end

		self[v3] = nil
	end

	v2[p] = nil

	return self
end

function Janitor:RemoveNoClean(p)
	local v2 = self[object]

	if not v2 then
		return self
	end

	local v3 = v2[p]

	if v3 then
		self[v3] = nil
	end

	v2[p] = nil

	return self
end

function Janitor:RemoveList(...)
	if not self[object] then
		return self
	end

	local v2 = select("#", ...)

	if v2 == 1 then
		return self:Remove(...)
	end

	for i = 1, v2 do
		self:Remove((select)(i, ...))
	end

	return self
end

function Janitor:RemoveListNoClean(...)
	local v2 = self[object]

	if not v2 then
		return self
	end

	local v3 = select("#", ...)

	if v3 == 1 then
		return self:RemoveNoClean(...)
	end

	for i = 1, v3 do
		local v4 = select(i, ...)
		local v5 = v2[v4]

		if v5 then
			self[v5] = nil
		end

		v2[v4] = nil
	end

	return self
end

function Janitor.Get(p, p2)
	local v2 = p[object]

	if v2 then
		return v2[p2]
	end

	return nil
end

function Janitor.GetAll(p)
	local v2 = p[object]

	if v2 then
		return (table.freeze(table.clone(v2)))
	end

	return {}
end

local function GetFenv(items) -- 1 equivalent call inferred from this helper
	return function()
		for k, item in next, items do
			if k ~= object and k ~= "SuppressInstanceReDestroy" then
				return k, item
			end
		end
	end
end

function Janitor:Cleanup()
	if not self.CurrentlyCleaning then
		self.CurrentlyCleaning = nil
		local fenv = GetFenv(self) -- inferred equivalent call
		local v2, v3 = fenv()

		while v2 and v3 do
			if v3 == true then
				if type(v2) == "function" then
					v2()
				else
					local v4

					if coroutine.running() ~= v2 then
						v4 = pcall(function()
							task.cancel(v2)
						end)
					end

					if not v4 then
						task.defer(function()
							if v2 then
								task.cancel(v2)
							end
						end)
					end
				end
			else
				local v4 = v2[v3]

				if v4 then
					if self.SuppressInstanceReDestroy and v3 == "Destroy" and typeof(v2) == "Instance" then
						pcall(v4, v2)
					else
						v4(v2)
					end
				end
			end

			self[v2] = nil
			local v4
			v4, v3 = fenv()
			v2 = v4
		end

		local v4 = self[object]

		if v4 then
			table.clear(v4)
			self[object] = {}
		end

		self.CurrentlyCleaning = false
	end
end

function Janitor:Destroy()
	self:Cleanup()
	table.clear(self)
	setmetatable(self, nil)
end

Janitor.__call = Janitor.Cleanup

function Janitor:LinkToInstance(instance, flag: boolean?)
	local v2

	if flag then
		v2 = newproxy(false)
	else
		v2 = object2
	end

	return self:Add(instance.Destroying:Connect(function()
		self:Cleanup()
	end), "Disconnect", v2)
end

Janitor.LegacyLinkToInstance = Janitor.LinkToInstance

function Janitor:LinkToInstances(...)
	local maid = Janitor.new()

	for i = 1, select("#", ...) do
		local v2 = select(i, ...)

		if typeof(v2) == "Instance" then
			maid:Add(self:LinkToInstance(v2, true), "Disconnect")
		end
	end

	return maid
end

function Janitor.__tostring(_): string
	return "Janitor"
end

table.freeze(Janitor)
return Janitor