local loopRegions = {
	C1 = NumberRange.new(0.575261, 1.210045),
	Db1 = NumberRange.new(0.757324, 1.622721),
	D1 = NumberRange.new(0.640249, 1.601429),
	Eb1 = NumberRange.new(0.476485, 1.33805),
	E1 = NumberRange.new(0.575941, 1.489025),
	F1 = NumberRange.new(0.407188, 1.355828),
	Gb1 = NumberRange.new(0.496712, 1.177846),
	G1 = NumberRange.new(0.334966, 1.478866),
	Ab1 = NumberRange.new(0.516667, 1.291837),
	A1 = NumberRange.new(0.315442, 1.162925),
	Bb1 = NumberRange.new(0.651315, 1.476893),
	B1 = NumberRange.new(0.519252, 1.189138),
	C2 = NumberRange.new(0.37678, 1.191361),
	Db2 = NumberRange.new(0.563515, 1.159388),
	D2 = NumberRange.new(0.539637, 1.218118),
	Eb2 = NumberRange.new(0.550317, 1.13381),
	E2 = NumberRange.new(0.505646, 1.197596),
	F2 = NumberRange.new(0.409002, 1.214059),
	Gb2 = NumberRange.new(0.552789, 1.053379),
	G2 = NumberRange.new(0.485986, 1.110408),
	Ab2 = NumberRange.new(0.593243, 1.041134),
	A2 = NumberRange.new(0.614694, 1.069683),
	Bb2 = NumberRange.new(0.606259, 1.118095),
	B2 = NumberRange.new(0.332721, 1.112925),
	C3 = NumberRange.new(0.603152, 1.049796),
	Db3 = NumberRange.new(0.460317, 1.082313),
	D3 = NumberRange.new(0.601315, 1.064308),
	Eb3 = NumberRange.new(0.616168, 1.129615),
	E3 = NumberRange.new(0.305329, 1.10746),
	F3 = NumberRange.new(0.382857, 1.063651),
	Gb3 = NumberRange.new(0.281769, 1.016417),
	G3 = NumberRange.new(0.506848, 1.046213),
	Ab3 = NumberRange.new(0.345578, 1.152109),
	A3 = NumberRange.new(0.55619, 1.035488),
	Bb3 = NumberRange.new(0.667732, 1.132993),
	B3 = NumberRange.new(0.668821, 1.152154),
	C4 = NumberRange.new(0.650249, 1.27898)
}

local anchors = {}

for k in loopRegions do
	anchors[k] = k
end

return {
	InstrumentId = "Tuba",
	InstrumentFamily = "Brass",
	PlayType = "WindSustain",
	Ui = { DefaultMode = "Marching" },
	Transposition = { Semitones = 0 },
	Range = {
		ConcertMin = "Bb0",
		ConcertMax = "Bb4",
		ConcertDefault = "Bb1",
		WrittenDefault = "Bb1"
	},
	Sound = {
		Library = "Winds",
		Set = "IowaTuba",
		SampleMode = "Anchors",
		Volume = 1.8,
		Anchors = anchors,
		LoopRegions = loopRegions
	}
}