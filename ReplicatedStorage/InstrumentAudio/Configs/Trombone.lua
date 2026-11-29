local loopRegions = {
	E2 = NumberRange.new(0.756803, 1.377506),
	F2 = NumberRange.new(0.461134, 1.577029),
	Gb2 = NumberRange.new(0.789048, 1.583946),
	G2 = NumberRange.new(0.866871, 1.552313),
	Ab2 = NumberRange.new(0.939615, 1.539342),
	A2 = NumberRange.new(0.992404, 1.521451),
	Bb2 = NumberRange.new(0.704354, 1.691179),
	B2 = NumberRange.new(1.05517, 1.492313),
	C3 = NumberRange.new(0.928889, 1.489138),
	Db3 = NumberRange.new(1.042902, 1.535578),
	D3 = NumberRange.new(0.706531, 1.435442),
	Eb3 = NumberRange.new(0.756054, 1.302971),
	E3 = NumberRange.new(0.750658, 1.590816),
	F3 = NumberRange.new(1.00941, 1.519388),
	Gb3 = NumberRange.new(1.005964, 1.652766),
	G3 = NumberRange.new(0.940113, 1.48127),
	Ab3 = NumberRange.new(0.843175, 1.546236),
	A3 = NumberRange.new(1.026644, 1.515782),
	Bb3 = NumberRange.new(1.032426, 1.539184),
	B3 = NumberRange.new(1.063923, 1.511202),
	C4 = NumberRange.new(0.961202, 1.488685),
	Db4 = NumberRange.new(1.056916, 1.548821),
	D4 = NumberRange.new(0.994921, 1.64678),
	Eb4 = NumberRange.new(1.022834, 1.640431),
	E4 = NumberRange.new(0.734331, 1.679683),
	F4 = NumberRange.new(0.550272, 1.687664),
	Gb4 = NumberRange.new(0.841361, 1.833968),
	G4 = NumberRange.new(1.063878, 1.925125),
	Ab4 = NumberRange.new(0.572177, 1.790703),
	A4 = NumberRange.new(1.193605, 2.254444),
	Bb4 = NumberRange.new(1.263175, 1.990136),
	B4 = NumberRange.new(1.029501, 2.13517),
	C5 = NumberRange.new(0.825465, 1.881542)
}

local anchors = {}

for k in loopRegions do
	anchors[k] = k
end

return {
	InstrumentId = "Trombone",
	InstrumentFamily = "Brass",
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
		Set = "IowaTenorTrombone",
		SampleMode = "Anchors",
		Volume = 3.25,
		Anchors = anchors,
		LoopRegions = loopRegions
	}
}