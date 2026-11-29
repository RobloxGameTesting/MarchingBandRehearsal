local loopRegions = {
	Db3 = NumberRange.new(1.083107, 1.685374),
	D3 = NumberRange.new(1.517619, 2.151474),
	Eb3 = NumberRange.new(1.344218, 1.814376),
	E3 = NumberRange.new(1.438776, 2.204127),
	F3 = NumberRange.new(1.091361, 1.678866),
	Gb3 = NumberRange.new(1.253628, 1.644308),
	G3 = NumberRange.new(1.305873, 1.729138),
	Ab3 = NumberRange.new(1.213764, 1.798095),
	A3 = NumberRange.new(0.925397, 1.576259),
	Bb3 = NumberRange.new(1.27966, 1.798413),
	B3 = NumberRange.new(1.195896, 1.629229),
	C4 = NumberRange.new(0.829093, 1.625488),
	Db4 = NumberRange.new(1.113265, 1.742222),
	D4 = NumberRange.new(1.127891, 1.751043),
	Eb4 = NumberRange.new(0.942698, 1.721111),
	E4 = NumberRange.new(1.134762, 1.83254),
	F4 = NumberRange.new(1.421497, 1.861134),
	Gb4 = NumberRange.new(1.059705, 1.681519),
	G4 = NumberRange.new(0.901202, 1.918322),
	Ab4 = NumberRange.new(1.393787, 1.806122),
	A4 = NumberRange.new(1.381179, 1.884512),
	Bb4 = NumberRange.new(1.495442, 2.037302),
	B4 = NumberRange.new(1.327392, 2.124943),
	C5 = NumberRange.new(1.404989, 2.171905),
	Db5 = NumberRange.new(0.758912, 1.892971),
	D5 = NumberRange.new(0.72415, 1.814104),
	Eb5 = NumberRange.new(1.42737, 1.857642),
	E5 = NumberRange.new(1.102268, 2.074853),
	F5 = NumberRange.new(1.633107, 2.228367),
	Gb5 = NumberRange.new(1.496893, 2.092698),
	G5 = NumberRange.new(1.424875, 1.933447),
	Ab5 = NumberRange.new(1.241088, 1.810612)
}

local anchors = {}

for k in loopRegions do
	anchors[k] = k
end

return {
	InstrumentId = "AltoSaxophone",
	InstrumentFamily = "Woodwind",
	PlayType = "WindSustain",
	Ui = { DefaultMode = "Marching" },
	Transposition = { Semitones = 9 },
	Range = { ConcertMin = "Db3", ConcertMax = "B5", ConcertDefault = "Bb3", WrittenDefault = "G4" },
	Sound = {
		Library = "Winds",
		Set = "AltoSaxophone",
		SampleMode = "Anchors",
		Volume = 2.05,
		Anchors = anchors,
		LoopRegions = loopRegions
	}
}