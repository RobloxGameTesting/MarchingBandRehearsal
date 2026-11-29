local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local playInstrument = ReplicatedStorage:WaitForChild("InstrumentAudio"):WaitForChild("Remotes"):WaitForChild("PlayInstrument")

local v = {}
local InstrumentNoteRelay = {}

local v2 = {
	SnareDrum = "Snare",
	TenorDrums = "Tenor",
	MarchingCymbals = "Cymbal",
	BassDrum1 = "Bass",
	BassDrum2 = "Bass",
	BassDrum3 = "Bass",
	BassDrum4 = "Bass",
	BassDrum5 = "Bass"
}

for _, v3 in ipairs({ "Audio", "Snare", "Tenor", "Bass", "Cymbal" }) do
	v[v3] = { queue = {}, first = 1, last = 0, initialized = false }
end

local function invoke(callback, list) -- 2 equivalent calls inferred from this helper
	task.spawn(function()
		if list[1].Parent == Players then
			callback(table.unpack(list, 1, list.n))
		end
	end)
end

local function dispatch(state, ...)
	local v3 = table.pack(...)

	if state.callback then
		invoke(state.callback, v3) -- inferred equivalent call
	elseif not state.initialized then
		if state.last - state.first + 1 >= 2048 then
			state.queue[state.first] = nil
			state.first += 1

			if not state.warned then
				state.warned = true
				warn("[InstrumentNoteRelay] Consumer startup buffer full; oldest pending note discarded")
			end
		end

		state.last += 1
		state.queue[state.last] = v3
	end
end

local function connect(state, callback)
	assert(type(callback) == "function", "Expected note callback")
	assert(not state.callback, "Instrument note consumer already connected")
	state.callback = callback
	state.initialized = true

	for i = state.first, state.last do
		local v3 = state.queue[i]

		if v3 then
			invoke(callback, v3) -- inferred equivalent call
		end
	end

	table.clear(state.queue)
	state.first = 1
	state.last = 0
	local v3 = { Connected = true }
	function v3:Disconnect()
		if not self.Connected then
			return
		end

		self.Connected = false

		if state.callback == callback then
			state.callback = nil
		end
	end
	return v3
end

function InstrumentNoteRelay.ConnectAudio(callback)
	return connect(v.Audio, callback)
end

function InstrumentNoteRelay.ConnectHit(p, callback)
	local v3 = p ~= "Audio" and v[p]
	assert(v3, "Unknown battery hit kind")
	return connect(v[p], callback)
end

playInstrument.OnClientEvent:Connect(function(p, p2, p3, p4, p5)
	if not p or p == Players.LocalPlayer or p.Parent ~= Players then
		return
	end

	dispatch(v.Audio, p, p2, p3, p4, p5)
	local v3 = v2[p2]

	if v3 then
		dispatch(v[v3], p, p3, p4)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	for _, v3 in pairs(v) do
		local queue = {}

		for i = v3.first, v3.last do
			local v4 = v3.queue[i]

			if v4 and v4[1] ~= player then
				queue[#queue + 1] = v4
			end
		end

		local last = #queue
		v3.queue = queue
		v3.first = 1
		v3.last = last
	end
end)

return InstrumentNoteRelay