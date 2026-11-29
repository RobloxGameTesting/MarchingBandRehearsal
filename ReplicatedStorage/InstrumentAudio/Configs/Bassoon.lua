local loopRegions = {
	Bb1 = NumberRange.new(1.060431, 1.437596),
	B1 = NumberRange.new(0.9678, 1.388141),
	C2 = NumberRange.new(1.074104, 1.513673),
	Db2 = NumberRange.new(1.027687, 1.515578),
	D2 = NumberRange.new(0.913991, 1.505102),
	Eb2 = NumberRange.new(0.926553, 1.437619),
	E2 = NumberRange.new(0.848662, 1.512222),
	F2 = NumberRange.new(1.050249, 1.530295),
	Gb2 = NumberRange.new(1.046621, 1.458957),
	G2 = NumberRange.new(1.0161, 1.453787),
	Ab2 = NumberRange.new(0.932608, 1.376735),
	A2 = NumberRange.new(0.995941, 1.575941),
	Bb2 = NumberRange.new(1.01585, 1.392857),
	B2 = NumberRange.new(0.951202, 1.430726),
	C3 = NumberRange.new(0.937891, 1.274989),
	Db3 = NumberRange.new(0.914671, 1.32449),
	D3 = NumberRange.new(0.880726, 1.266825),
	Eb3 = NumberRange.new(0.891587, 1.23678),
	E3 = NumberRange.new(0.952698, 1.277778),
	F3 = NumberRange.new(0.406825, 1.333424),
	Gb3 = NumberRange.new(0.795397, 1.247188),
	G3 = NumberRange.new(0.881678, 1.284354),
	Ab3 = NumberRange.new(0.771519, 1.156395),
	A3 = NumberRange.new(0.90229, 1.261973),
	Bb3 = NumberRange.new(0.402925, 1.305986),
	C4 = NumberRange.new(0.411088, 1.108163),
	Db4 = NumberRange.new(0.380204, 1.237256),
	D4 = NumberRange.new(0.844603, 1.209909),
	Eb4 = NumberRange.new(0.874172, 1.246327),
	E4 = NumberRange.new(0.93873, 1.264286),
	F4 = NumberRange.new(0.981995, 1.363401),
	Gb4 = NumberRange.new(0.470023, 1.22381),
	G4 = NumberRange.new(0.973152, 1.329546),
	Ab4 = NumberRange.new(1.002948, 1.382857),
	A4 = NumberRange.new(0.858503, 1.29839),
	Bb4 = NumberRange.new(1.022404, 1.37),
	B4 = NumberRange.new(0.9522, 1.274014),
	C5 = NumberRange.new(0.603447, 1.325374),
	Db5 = NumberRange.new(1.021542, 1.445669),
	D5 = NumberRange.new(1.057415, 1.413356)
}

local anchors = {}

for k in loopRegions do
	anchors[k] = k
end

return {
	InstrumentId = "Bassoon",
	InstrumentFamily = "Woodwind",
	PlayType = "WindSustain",
	Ui = { DefaultMode = "Marching" },
	Transposition = { Semitones = 0 },
	Range = {
		ConcertMin = "Bb1",
		ConcertMax = "F5",
		ConcertDefault = "Bb2",
		WrittenDefault = "Bb2"
	},
	Sound = {
		Library = "Winds",
		Set = "Bassoon",
		SampleMode = "Anchors",
		Volume = 2,
		Anchors = anchors,
		LoopRegions = loopRegions
	}
}