local v = {}
v.MinBPM = 10
v.MaxBPM = 300
v.DefaultBPM = 120
v.DefaultMeter = "4/4"
v.Meters = table.freeze({ "2/4", "3/4", "4/4", "6/8" })
v.BeatsPerBar = table.freeze({ ["2/4"] = 2, ["3/4"] = 3, ["4/4"] = 4, ["6/8"] = 2 })

v.BeatUnit = table.freeze({
	["2/4"] = "Quarter note",
	["3/4"] = "Quarter note",
	["4/4"] = "Quarter note",
	["6/8"] = "Dotted quarter"
})

local v2 = {
	["2/4"] = { Vector3.new(0.1, -1.25, -1.45), Vector3.new(0.22, 0.4, -1.45) },
	["3/4"] = { Vector3.new(0.1, -1.25, -1.45), Vector3.new(1.1, -0.55, -1.45), Vector3.new(0.22, 0.4, -1.45) },
	["4/4"] = {
		Vector3.new(0.1, -1.25, -1.45),
		Vector3.new(-0.6, -0.55, -1.45),
		Vector3.new(1.1, -0.55, -1.45),
		Vector3.new(0.22, 0.4, -1.45)
	},
	["6/8"] = { Vector3.new(0.1, -1.25, -1.45), Vector3.new(0.22, 0.4, -1.45) }
}

local function finite(p: number): boolean -- 2 equivalent calls inferred from this helper
	return p == p and p > -1e999 and p < 1e999
end

function v.IsValidMeter(value): boolean
	return type(value) == "string" and v2[value] ~= nil
end

function v.ClampBPM(p)
	local v3 = tonumber(p)

	if v3 ~= nil and finite(v3) then -- inferred equivalent call
		return (math.clamp(math.floor(v3 + 0.5), v.MinBPM, v.MaxBPM))
	end

	return v.DefaultBPM
end

function v.GetArmTargets(p: string, p2: number)
	local v3 = v2[p] or v2[v.DefaultMeter]

	local v4 = (not finite(p2) and 0 or p2) % #v3 -- inferred equivalent call
	local v5 = math.floor(v4) + 1
	local v6 = v4 - math.floor(v4)
	local v7 = v3[v5]
	local v8 = v3[v5 % #v3 + 1]

	local v9 = v6 * 4 * (1 - v6)

	local v10 = #v3 ~= 2 and 0 or (v5 == 1 and 0.44 or -0.12) * v9

	local v11 = (v7:Lerp(v8, v6) + Vector3.new(v10, v9 * 0.28, v9 * -0.1)).Unit * 2
	return v11, (Vector3.new(-v11.X, v11.Y, v11.Z))
end

return table.freeze(v)