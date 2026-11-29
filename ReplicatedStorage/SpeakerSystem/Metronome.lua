local Metronome = {}
Metronome.Order = { "2/4", "3/4", "4/4", "2/2", "6/8", "12/8" }
Metronome.DefaultMeter = "4/4"
Metronome.Meters = {
	["2/4"] = { counts = 2, subdivision = 1, unit = "quarter", accents = 1 },
	["3/4"] = { counts = 3, subdivision = 1, unit = "quarter", accents = 1 },
	["4/4"] = { counts = 4, subdivision = 1, unit = "quarter", accents = 1 },
	["2/2"] = { counts = 2, subdivision = 1, unit = "half", accents = 1 },
	["6/8"] = { counts = 6, subdivision = 3, unit = "dotted quarter", accents = 9 },
	["12/8"] = { counts = 12, subdivision = 3, unit = "dotted quarter", accents = 585 }
}

function Metronome.maskFor(p, value)
	if type(value) == "number" and value % 1 == 0 and not (value < 0 or 2 ^ p.counts <= value) then
		return value
	end

	return p.accents
end

function Metronome.isAccent(p, p2)
	return (bit32.btest(p, (bit32.lshift(1, p2 - 1))))
end

function Metronome.tap(list, p)
	local item = list[#list]

	if item then
		local v = p - item

		if v < 0.18 then
			return nil
		end

		local v2

		if #list > 1 then
			v2 = (item - list[1]) / (#list - 1) or nil
		end

		if v > 6.1 or v2 and v2 * 1.8 < v then
			table.clear(list)
		end
	end

	table.insert(list, p)

	if #list > 5 then
		table.remove(list, 1)
	end

	if #list < 2 then
		return nil
	end

	return (math.clamp(math.round((#list - 1) * 60 / (p - list[1])), 10, 300))
end

return Metronome