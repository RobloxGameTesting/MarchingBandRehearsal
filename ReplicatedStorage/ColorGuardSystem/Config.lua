local function tossMove(id, name, p, turns, flight, height)
	return {
		Id = id,
		Name = name,
		Key = p,
		Category = "Tosses",
		Kind = "Once",
		Duration = 0.72 + flight + 0.68,
		Toss = { Turns = turns, Flight = flight, Height = height }
	}
end

local v = tossMove("Standard45", "Standard 45", "P", 1, 1.25, 3.4)
v.Toss.Style = "Standard45"
v.GameplayArchived = true
local v2 = tossMove("OneHanded45", "One-handed 45", "Z", 1, 1.25, 3.4)
v2.Toss.Style = "OneHanded45"
v2.GameplayArchived = true

local moves2 = {
	{
		Id = "Ready",
		Name = "Ready",
		Key = "X",
		Category = "Poses",
		Kind = "Pose",
		Duration = 0
	},
	{
		Id = "RightShoulder",
		Name = "Right shoulder",
		Key = "R",
		Category = "Poses",
		Kind = "Pose",
		Duration = 0
	},
	{
		Id = "LeftShoulder",
		Name = "Left shoulder",
		Key = "T",
		Category = "Poses",
		Kind = "Pose",
		Duration = 0
	},
	{
		Id = "RightFlat",
		Name = "Right flat",
		Key = "G",
		Category = "Poses",
		Kind = "Pose",
		Duration = 0
	},
	{
		Id = "LeftFlat",
		Name = "Left flat",
		Key = "H",
		Category = "Poses",
		Kind = "Pose",
		Duration = 0
	},
	{
		Id = "Sweep",
		Name = "Flag sweep",
		Key = "C",
		Category = "Basics",
		Kind = "Once",
		Duration = 2.4
	},
	{
		Id = "ThumbFlips",
		Name = "Right thumbflips",
		Key = "J",
		Category = "Basics",
		Kind = "Loop",
		Duration = 2.4
	},
	{
		Id = "LeftThumbFlips",
		Name = "Left thumbflips",
		Key = "K",
		Category = "Basics",
		Kind = "Loop",
		Duration = 2.4
	},
	{
		Id = "Spin",
		Name = "Pole spin",
		Key = "V",
		Category = "Spins",
		Kind = "Loop",
		Duration = 1.6
	},
	{
		Id = "DropSpin",
		Name = "Right drop spins",
		Key = "Y",
		Category = "Spins",
		Kind = "Loop",
		Duration = 2
	},
	{
		Id = "LeftDropSpin",
		Name = "Left drop spins",
		Key = "U",
		Category = "Spins",
		Kind = "Loop",
		Duration = 2
	},
	tossMove("Toss", "Single toss", "B", 1, 1.1, 3.2),
	tossMove("DoubleToss", "Double toss", "N", 2, 1.4, 5.2),
	tossMove("TripleToss", "Triple toss", "M", 3, 1.7, 7.6),
	tossMove("QuadToss", "Quad toss", "L", 4, 2, 10.4),
	v,
	v2
}

local moves3 = {
	{
		Id = "Ready",
		Name = "Ready",
		Key = "X",
		Category = "Poses",
		Kind = "Pose",
		Duration = 0
	},
	{
		Id = "RightShoulder",
		Name = "Right shoulder",
		Key = "R",
		Category = "Poses",
		Kind = "Pose",
		Duration = 0
	},
	{
		Id = "LeftShoulder",
		Name = "Left shoulder",
		Key = "T",
		Category = "Poses",
		Kind = "Pose",
		Duration = 0
	},
	{
		Id = "RightFlat",
		Name = "Right flat",
		Key = "G",
		Category = "Poses",
		Kind = "Pose",
		Duration = 0
	},
	{
		Id = "LeftFlat",
		Name = "Left flat",
		Key = "H",
		Category = "Poses",
		Kind = "Pose",
		Duration = 0
	},
	{
		Id = "PortArms",
		Name = "Port arms",
		Key = "P",
		Category = "Poses",
		Kind = "Pose",
		Duration = 0
	},
	{
		Id = "FlatExchange",
		Name = "Flat grip exchange",
		Key = "J",
		Category = "Basics",
		Kind = "Once",
		Duration = 2.6
	},
	{
		Id = "Spin",
		Name = "Spin exchange",
		Key = "V",
		Category = "Spins",
		Kind = "Loop",
		Duration = 2.8
	},
	{
		Id = "DropSpin",
		Name = "Right drop spins",
		Key = "Y",
		Category = "Spins",
		Kind = "Loop",
		Duration = 1.4
	},
	{
		Id = "LeftDropSpin",
		Name = "Left drop spins",
		Key = "U",
		Category = "Spins",
		Kind = "Loop",
		Duration = 1.4
	},
	tossMove("Toss", "Single toss", "B", 1, 0.85, 2.6),
	tossMove("DoubleToss", "Double toss", "N", 2, 1.05, 4.1),
	tossMove("TripleToss", "Triple toss", "M", 3, 1.25, 5.8),
	tossMove("QuadToss", "Quad toss", "L", 4, 1.45, 7.7)
}
local Config = {}

for _, v3 in { moves2, moves3 } do
	for _, v4 in v3 do
		if not v4.Toss then
			continue
		end

		v4.Toss.ReleaseTime = 0.56
		v4.Toss.DipTime = v3 == moves2 and 0.24 or 0.2
		v4.Duration = v4.Toss.ReleaseTime + v4.Toss.Flight + 0.68
	end
end

local v3 = tossMove("BladeToss", "Blade single", "J", 1, 0.95, 2.8)
v3.Toss.Style = "Blade"
local v4 = {
	Flag = { Type = "Flag", DisplayName = "Flag", Moves = moves2 },
	Rifle = { Type = "Rifle", DisplayName = "Rifle", Moves = moves3 },
	Saber = {
		Type = "Saber",
		DisplayName = "Saber",
		Moves = {
			{
				Id = "Ready",
				Name = "Ready",
				Key = "X",
				Category = "Poses",
				Kind = "Pose",
				Duration = 0
			},
			{
				Id = "RightShoulder",
				Name = "Right upright",
				Key = "R",
				Category = "Poses",
				Kind = "Pose",
				Duration = 0
			},
			{
				Id = "LeftShoulder",
				Name = "Left upright",
				Key = "T",
				Category = "Poses",
				Kind = "Pose",
				Duration = 0
			},
			{
				Id = "RightFlat",
				Name = "Blade right",
				Key = "G",
				Category = "Poses",
				Kind = "Pose",
				Duration = 0
			},
			{
				Id = "LeftFlat",
				Name = "Blade left",
				Key = "H",
				Category = "Poses",
				Kind = "Pose",
				Duration = 0
			},
			{
				Id = "Presentation",
				Name = "High presentation",
				Key = "P",
				Category = "Poses",
				Kind = "Pose",
				Duration = 0
			},
			{
				Id = "Sweep",
				Name = "Presentation sweep",
				Key = "C",
				Category = "Basics",
				Kind = "Once",
				Duration = 2.6
			},
			{
				Id = "Whips",
				Name = "Whips",
				Key = "K",
				Category = "Spins",
				Kind = "Loop",
				Duration = 0.75,
				GameplayArchived = true
			},
			{
				Id = "Spin",
				Name = "Hilt circle",
				Key = "V",
				Category = "Spins",
				Kind = "Loop",
				Duration = 2
			},
			{
				Id = "DropSpin",
				Name = "Right blade spins",
				Key = "Y",
				Category = "Spins",
				Kind = "Loop",
				Duration = 1.4
			},
			{
				Id = "LeftDropSpin",
				Name = "Left blade spins",
				Key = "U",
				Category = "Spins",
				Kind = "Loop",
				Duration = 1.4
			},
			tossMove("Toss", "Hilt single", "B", 1, 1, 2.8),
			tossMove("DoubleToss", "Hilt double", "N", 2, 1.2, 4.2),
			tossMove("TripleToss", "Hilt triple", "M", 3, 1.4, 5.8),
			tossMove("QuadToss", "Hilt quad", "L", 4, 1.6, 7.6),
			v3
		}
	}
}

local v5 = {}
local v6 = { flag = "Flag", rifle = "Rifle", saber = "Saber" }

for k, v7 in v4 do
	local moves = {}

	for _, move in v7.Moves do
		if not move.GameplayArchived then
			table.insert(moves, move)
		end
	end

	v5[k] = { Type = v7.Type, DisplayName = v7.DisplayName, Moves = moves }
end

function Config.Get(tool, p)
	if typeof(tool) == "Instance" and tool:IsA("Tool") then
		return (p and v4 or v5)[v6[string.lower(tool.Name)]]
	end

	return nil
end

function Config.FindMove(p, p2)
	if not p then
		return nil
	end

	for _, move in p.Moves do
		if move.Id == p2 then
			return move
		end
	end

	return nil
end

function Config.Calibration(folder)
	local v7 = Config.Get(folder)
	local handle = folder:FindFirstChild("Handle")

	if not (v7 and handle and handle:IsA("BasePart")) then
		return nil
	end

	local guardCalibration = handle:FindFirstChild("GuardCalibration")

	if guardCalibration and guardCalibration:IsA("Attachment") then
		return guardCalibration.CFrame
	end

	local v8 = 0
	local v9 = nil

	for _, part in folder:GetDescendants() do
		if not (part:IsA("BasePart") and part ~= handle) then
			continue
		end

		local v10 = part.Size.X * part.Size.Y * part.Size.Z

		if not (v8 < v10) then
			continue
		end

		v9 = part
		v8 = v10
	end

	if not v9 then
		return nil
	end

	local v10

	if v7.Type == "Flag" then
		v10 = v9.CFrame * CFrame.new(-2.018, -2.1, 0)
	elseif v7.Type == "Rifle" then
		v10 = v9.CFrame * CFrame.Angles(0, 1.5707963267948966, -0.30805061297699915)
	else
		v10 = v9.CFrame * CFrame.new(0, 0, -1.65) * CFrame.Angles(1.5707963267948966, 0, 0)
	end

	return handle.CFrame:ToObjectSpace(v10)
end

Config.SpeedMin = 0.5
Config.SpeedMax = 1.5
Config.SpeedStep = 0.05
function Config.SupportsSpeed(p): boolean
	return p ~= nil and (p.Kind == "Loop" or p.Toss ~= nil)
end

function Config.NormalizeSpeed(value)
	if type(value) == "number" and value == value and math.abs(value) ~= 1e999 then
		return (math.clamp(math.round(value / Config.SpeedStep) * Config.SpeedStep, Config.SpeedMin, Config.SpeedMax))
	end

	return 1
end

function Config.PlaybackRate(p, p2)
	return Config.SupportsSpeed(p) and Config.NormalizeSpeed(p2) or 1
end

function Config.EncodeClock(data)
	return string.format("%.6f|%.6f|%.2f", data.At, data.Elapsed, data.Rate)
end

function Config.DecodeClock(value)
	if type(value) ~= "string" then
		return nil
	end

	local match, v7, v8 = value:match("^([%d%.]+)|([%d%.]+)|([%d%.]+)$")
	local at = tonumber(match)
	local elapsed = tonumber(v7)
	local rate = tonumber(v8)

	if at and elapsed and rate then
		return { At = at, Elapsed = elapsed, Rate = rate }
	end

	return nil
end

function Config.Elapsed(data, p)
	return (math.max(0, data.Elapsed + math.max(0, p - data.At) * data.Rate))
end

return Config