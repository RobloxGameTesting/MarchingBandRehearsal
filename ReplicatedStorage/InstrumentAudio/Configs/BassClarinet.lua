local loopRegions = {
	Db2 = NumberRange.new(0.993084, 1.469705),
	D2 = NumberRange.new(0.909365, 1.295896),
	Eb2 = NumberRange.new(0.910567, 1.428231),
	E2 = NumberRange.new(0.970408, 1.313107),
	F2 = NumberRange.new(0.979909, 1.681633),
	Gb2 = NumberRange.new(0.885306, 1.386122),
	G2 = NumberRange.new(0.954467, 1.546508),
	Ab2 = NumberRange.new(1.084376, 1.479773),
	A2 = NumberRange.new(1.18322, 1.511474),
	Bb2 = NumberRange.new(0.964921, 1.560204),
	B2 = NumberRange.new(1.024354, 1.595057),
	C3 = NumberRange.new(1.027664, 1.459002),
	Db3 = NumberRange.new(0.96059, 1.527324),
	D3 = NumberRange.new(0.993424, 1.746667),
	Eb3 = NumberRange.new(0.983311, 1.281224),
	E3 = NumberRange.new(0.94932, 1.291542),
	F3 = NumberRange.new(1.057982, 1.489864),
	Gb3 = NumberRange.new(1.051701, 1.528503),
	G3 = NumberRange.new(0.982902, 1.357846),
	Ab3 = NumberRange.new(0.958299, 1.30424),
	A3 = NumberRange.new(0.939683, 1.631973),
	Bb3 = NumberRange.new(1.029932, 1.443197),
	B3 = NumberRange.new(1.039025, 1.434218),
	C4 = NumberRange.new(0.852109, 1.731565),
	Db4 = NumberRange.new(1.066576, 1.445147),
	D4 = NumberRange.new(1.061361, 1.687098),
	Eb4 = NumberRange.new(0.98424, 1.310408),
	E4 = NumberRange.new(0.94678, 1.511429),
	F4 = NumberRange.new(1.068299, 1.526009),
	Gb4 = NumberRange.new(1.12254, 1.853152),
	G4 = NumberRange.new(0.991156, 1.4722),
	Ab4 = NumberRange.new(1.036281, 1.672268),
	A4 = NumberRange.new(1.033605, 1.408934),
	Bb4 = NumberRange.new(0.969546, 1.389501),
	B4 = NumberRange.new(1.130363, 1.488662),
	C5 = NumberRange.new(1.000249, 1.386485),
	Db5 = NumberRange.new(1.002789, 1.341497),
	D5 = NumberRange.new(0.855533, 1.461088),
	Eb5 = NumberRange.new(0.982268, 1.331361),
	E5 = NumberRange.new(1.059887, 1.610544),
	F5 = NumberRange.new(0.99839, 1.39195),
	Gb5 = NumberRange.new(0.983764, 1.392698),
	G5 = NumberRange.new(0.904739, 1.637778),
	Ab5 = NumberRange.new(0.881361, 1.328889),
	A5 = NumberRange.new(0.792381, 1.558367),
	Bb5 = NumberRange.new(1.053016, 1.87263)
}

local anchors = {}

for k in loopRegions do
	anchors[k] = k
end

return {
	InstrumentId = "BassClarinet",
	InstrumentFamily = "Woodwind",
	PlayType = "WindSustain",
	Ui = { DefaultMode = "Marching" },
	Transposition = { Semitones = 14 },
	Range = { ConcertMin = "Bb1", ConcertMax = "G5", ConcertDefault = "Bb2", WrittenDefault = "C4" },
	Sound = {
		Library = "Winds",
		Set = "BassClarinet",
		SampleMode = "Anchors",
		Volume = 1.75,
		Anchors = anchors,
		LoopRegions = loopRegions
	}
}