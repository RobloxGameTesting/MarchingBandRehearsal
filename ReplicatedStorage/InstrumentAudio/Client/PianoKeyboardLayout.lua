local PianoKeyboardLayout = {}

local v = {
	"One",
	"Two",
	"Three",
	"Four",
	"Five",
	"Six",
	"Seven",
	"Eight",
	"Nine",
	"Zero",
	"Q",
	"W",
	"E",
	"R",
	"T",
	"Y",
	"U",
	"I",
	"O",
	"P",
	"A",
	"S",
	"D",
	"F",
	"G",
	"H",
	"J",
	"K",
	"L",
	"Z",
	"X",
	"C",
	"V",
	"B",
	"N",
	"M"
}

local v2 = {
	"C",
	"C#",
	"D",
	"D#",
	"E",
	"F",
	"F#",
	"G",
	"G#",
	"A",
	"A#",
	"B"
}
local v3 = {
	C = 0,
	["C#"] = 1,
	Db = 1,
	D = 2,
	["D#"] = 3,
	Eb = 3,
	E = 4,
	F = 5,
	["F#"] = 6,
	Gb = 6,
	G = 7,
	["G#"] = 8,
	Ab = 8,
	A = 9,
	["A#"] = 10,
	Bb = 10,
	B = 11
}

local v4 = {
	[1] = true,
	[3] = true,
	[6] = true,
	[8] = true,
	[10] = true
}

local function midiOf(noteId) -- 1 equivalent call inferred from this helper
	local v5, v6 = string.match(noteId, "^([A-G][#b]?)(%-?%d+)$")
	assert(v5 and v3[v5] ~= nil, "Invalid piano note: " .. tostring(noteId))
	return (tonumber(v6) + 1) * 12 + v3[v5]
end

function PianoKeyboardLayout.Assign(list)
	local clones = {}

	for _, item in ipairs(list) do
		local clone = table.clone(item)
		clone.Midi = midiOf(clone.NoteId) -- inferred equivalent call
		clone.IsBlack = v4[clone.Midi % 12] == true
		table.insert(clones, clone)
	end

	table.sort(clones, function(a, b): boolean
		return a.Midi < b.Midi
	end)
	local midi = nil
	local count = 0

	for _, v5 in ipairs(clones) do
		assert(v5.Midi ~= midi, "Duplicate piano pitch: " .. v5.NoteId)

		if not v5.IsBlack or midi ~= v5.Midi - 1 then
			count += 1
		end

		assert(count <= #v * 2, "Piano range exceeds both keyboard layers")
		local v6 = (count - 1) % #v + 1
		v5.KeyCode = Enum.KeyCode[v[v6]]
		v5.RequiresShift = v5.IsBlack
		v5.RequiresControl = #v < count
		v5.KeyLabel = string.sub(
			v5.IsBlack and "!@#$%^&*()QWERTYUIOPASDFGHJKLZXCVBNM" or "1234567890qwertyuiopasdfghjklzxcvbnm",
			v6,
			v6
		)
		v5.Bind = string.sub("1234567890qwertyuiopasdfghjklzxcvbnm", v6, v6)
		midi = v5.Midi
	end

	return clones
end

function PianoKeyboardLayout.Build(p, p2)
	local v5 = p == math.floor(p) and p2 == math.floor(p2) and p <= p2
	assert(v5, "Invalid piano range")
	local v6 = {}

	for i = p, p2 do
		table.insert(v6, {
			NoteId = v2[i % 12 + 1] .. tostring(math.floor(i / 12) - 1)
		})
	end

	return PianoKeyboardLayout.Assign(v6)
end

local function variant(p, p2) -- 2 equivalent calls inferred from this helper
	return (p and 1 or 0) + (p2 and 2 or 0) + 1
end

function PianoKeyboardLayout.Index(list)
	local result = {}

	for _, item in ipairs(list) do
		local v5 = result[item.KeyCode] or {}
		result[item.KeyCode] = v5
		local v6 = variant(item.RequiresShift, item.RequiresControl) -- inferred equivalent call
		assert(not v5[v6], "Duplicate piano binding: " .. item.KeyLabel)
		v5[v6] = item
	end

	return result
end

function PianoKeyboardLayout.Resolve(p, p2, p3, p4)
	local v5 = p[p2]
	local v6

	if v5 then
		return v5[variant(p3, p4)] or nil -- inferred equivalent call
	end

	return v6
end

function PianoKeyboardLayout.ReadModifiers(object)
	return
		object:IsKeyDown(Enum.KeyCode.LeftShift) or object:IsKeyDown(Enum.KeyCode.RightShift),
		object:IsKeyDown(Enum.KeyCode.LeftControl) or object:IsKeyDown(Enum.KeyCode.RightControl)
end

return PianoKeyboardLayout