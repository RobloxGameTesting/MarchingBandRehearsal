local Field = require(script.Parent.Field)
local SheetDrafts = {}
SheetDrafts.__index = SheetDrafts

SheetDrafts.slotCount = 5
SheetDrafts.maxSets = 256

local function unpackSets(list)
	if #list == 0 then
		return {
			{ counts = 0 }
		}
	end

	local result = table.create(#list)

	for i, item in ipairs(list) do
		result[i] = {
			dot = Field.fromSteps(item.x, item.y),
			counts = item.counts
		}
	end

	return result
end

local function packSets(sets)
	if not sets[1].dot then
		return {}
	end

	local result = table.create(#sets)

	for i, item in ipairs(sets) do
		local steps, v = Field.toSteps(item.dot)
		result[i] = { x = steps, y = v, counts = item.counts }
	end

	return result
end

local function restore(state, p) -- 2 equivalent calls inferred from this helper
	state.sets = unpackSets(p.sets)
	state.index = math.min(state.index, #state.sets)
	state.revision = p.revision
	state.dirty = false
	state.conflict = nil
	state.notice = nil
end

function SheetDrafts.new(request, changed)
	local self = setmetatable({
		active = 1,
		slots = {},
		phase = "new",
		request = request,
		changed = changed
	}, SheetDrafts)

	for i = 1, SheetDrafts.slotCount do
		self.slots[i] = {
			sets = unpackSets({}),
			index = 1,
			revision = 0,
			edit = 0,
			dirty = false
		}
	end

	return self
end

function SheetDrafts:current()
	return self.slots[self.active]
end

function SheetDrafts:markEdited()
	local current = self:current()
	current.edit += 1
	current.dirty = true
	current.notice = nil
end

function SheetDrafts:load()
	if self.phase == "loading" or self.phase == "ready" then
		return
	end

	self.phase = "loading"
	self.changed()
	task.spawn(function()
		local success, result = pcall(self.request, "List")

		if success and result and result.ok then
			for i, slot in ipairs(self.slots) do
				local slot2 = result.slots[tostring(i)]

				if not slot2 then
					continue
				end

				if slot.dirty then
					if #slot2.sets == 0 then
						slot.revision = slot2.revision
					else
						slot.conflict = slot2
					end
				else
					restore(slot, slot2) -- inferred equivalent call
				end
			end

			self.phase = "ready"
		else
			self.phase = "unavailable"
		end

		self.changed()
	end)
end

function SheetDrafts:save()
	local current = self:current()

	if self.phase ~= "ready" or current.saving or not current.dirty then
		return
	end

	local active = self.active
	local edit = current.edit
	local revision

	if current.conflict then
		revision = current.conflict.revision
	else
		revision = current.revision
	end

	local v = packSets(current.sets)
	current.notice = nil
	current.saving = true
	self.changed()
	task.spawn(function()
		local success, result = pcall(self.request, "Save", active, revision, v)
		current.saving = false

		if success and result and result.ok then
			current.revision = result.revision
			current.conflict = nil
			current.dirty = current.edit ~= edit

			if not current.dirty then
				current.notice = "Saved"
			end
		elseif success and result and result.code == "conflict" and result.slot then
			current.conflict = result.slot
		else
			current.notice = "Save failed - try again"
		end

		self.changed()
	end)
end

function SheetDrafts:canClear()
	local current = self:current()
	return self.phase == "ready"
		and not current.saving
		and not current.conflict
		and (current.sets[1].dot ~= nil or current.dirty)
end

function SheetDrafts:clear()
	if not self:canClear() then
		return
	end

	local current = self:current()
	current.sets = unpackSets({})
	current.index = 1
	self:markEdited()
	self:save()
end

function SheetDrafts:useSaved()
	local current = self:current()

	if not current.conflict or current.saving then
		return
	end

	restore(current, current.conflict) -- inferred equivalent call
	self.changed()
end

function SheetDrafts:status()
	local current = self:current()

	if self.phase == "loading" then
		return "Loading sheets"
	end

	if self.phase == "unavailable" then
		return "Saves unavailable"
	end

	if current.saving then
		return "Saving"
	end

	if current.notice then
		return current.notice
	end

	if current.conflict then
		return "Another save exists"
	end

	if current.dirty then
		return "Unsaved changes"
	end

	return if current.sets[1].dot then "Saved" else ""
end

return SheetDrafts