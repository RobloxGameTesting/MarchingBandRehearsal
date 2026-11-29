local function depthV(z) -- 7 equivalent calls inferred from this helper
	return (1095.92798 - z) / 311.62249999999995
end

local Field = {
	enabled = true,
	markerColor = Color3.fromRGB(90, 255, 225),
	turfHeight = 107.8075,
	aspectRatio = 1.8726074015836474,
	depthSteps = 84,
	fineStep = 0.1,
	frontHashV = depthV(888.17963), -- inferred equivalent call
	backHashV = depthV(992.05383), -- inferred equivalent call
	collegeFrontHashV = depthV(903.01898), -- inferred equivalent call
	collegeBackHashV = depthV(977.21503), -- inferred equivalent call
	frontNumberV = depthV(860.36633), -- inferred equivalent call
	backNumberV = depthV(1019.86871), -- inferred equivalent call
	gackRows = {}
}

for _, v in {
	1,
	2,
	3,
	4,
	5,
	6,
	9,
	10,
	11,
	12,
	15,
	16,
	17,
	18,
	19,
	20
} do
	table.insert(Field.gackRows, v / 21)
end

function Field.toWorld(p)
	return (Vector3.new(772.44397 + (0.5 - p.X) * 583.5466, 107.8075, 1095.92798 - p.Y * 311.62249999999995))
end

function Field.fromWorld(p)
	local v = 0.5 - (p.X - 772.44397) / 583.5466
	local v2 = depthV(p.Z) -- inferred equivalent call

	if v < -1e-6 or v > 1.000001 or v2 < -1e-6 or v2 > 1.000001 then
		return nil
	end

	return Vector2.new(math.clamp(v, 0, 1), (math.clamp(v2, 0, 1)))
end

function Field.toSteps(p, p2)
	local v = p2 == 1 and 1 or 10
	return math.round(math.clamp(p.X, 0, 1) * 160 * v) / v, math.round(math.clamp(p.Y, 0, 1) * 84 * v) / v
end

function Field.fromSteps(p, p2)
	return Vector2.new(p / 160, p2 / 84)
end

local function validStep(value, p): boolean -- 2 equivalent calls inferred from this helper
	return type(value) == "number" and value >= 0 and value <= p and value == math.round(value * 10) / 10
end

function Field.validSteps(value, value2)
	return validStep(value, 160) and validStep(value2, 84) -- inferred equivalent call
end

function Field.snap(p, p2)
	return Field.fromSteps(Field.toSteps(p, p2))
end

function Field.nudge(p, p2, p3)
	return Field.snap(p + Vector2.new(p2 / 160, -p3 / 84))
end

local v = {
	hs = {
		{ 0, "front sideline", "front sideline" },
		{ 28, "front HS hash", "front hash (HS)" },
		{ 56, "back HS hash", "back hash (HS)" },
		{ 84, "back sideline", "back sideline" }
	},
	college = {
		{ 0, "front sideline", "front sideline" },
		{ 32, "front college hash", "front hash (NCAA)" },
		{ 52, "back college hash", "back hash (NCAA)" },
		{ 84, "back sideline", "back sideline" }
	}
}

function Field.coordinateColumns(p, p2, p3)
	local steps, v2 = Field.toSteps(p)
	local v3 = math.round(steps / 8)
	local v4 = math.min(v3, 20 - v3) * 5
	local v5 = math.abs(steps - v3 * 8)
	local v6

	if v5 == 0 then
		v6 = "On the " .. v4
	else
		local v7 = math.abs(steps - 80) < math.abs(v3 * 8 - 80)
		v6 = string.format("%g %s %s the %d", v5, v5 == 1 and "step" or "steps", v7 and "inside" or "outside", v4)
	end

	if steps ~= 80 then
		v6 = (steps < 80 and "Side 1" or "Side 2") .. " - " .. v6
	end

	local v7 = 84 - v2
	local v8 = v[p2] or v.hs
	local v9 = v8[1]

	for _, v10 in v8 do
		if not (math.abs(v10[1] - v7) < math.abs(v9[1] - v7)) then
			continue
		end

		v9 = v10
	end

	local v10 = v7 - v9[1]
	local v11 = v9[p3 and 3 or 2]
	local v12

	if v10 == 0 then
		v12 = "On " .. v11
	else
		v12 = string.format(
			"%g %s %s %s",
			math.abs(v10),
			math.abs(v10) == 1 and "step" or "steps",
			v10 > 0 and "behind" or "in front of",
			v11
		)
	end

	return v6, v12
end

function Field.describe(p, p2)
	local coordinateColumns, v2 = Field.coordinateColumns(p, p2)
	return coordinateColumns .. "\n" .. v2
end

return Field