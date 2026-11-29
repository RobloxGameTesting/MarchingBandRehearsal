local loopRegions = {
	Ab3 = NumberRange.new(1.637075, 2.867392),
	A3 = NumberRange.new(1.124172, 2.24127),
	Bb3 = NumberRange.new(1.265238, 2.313651),
	B3 = NumberRange.new(1.255918, 2.335873),
	C4 = NumberRange.new(1.336621, 2.421882),
	Db4 = NumberRange.new(1.346349, 2.300431),
	D4 = NumberRange.new(1.268844, 1.890975),
	Eb4 = NumberRange.new(1.301361, 2.15034),
	E4 = NumberRange.new(1.346236, 2.330227),
	F4 = NumberRange.new(1.362472, 2.337755),
	Gb4 = NumberRange.new(1.514535, 2.278458),
	G4 = NumberRange.new(1.643696, 2.398163),
	Ab4 = NumberRange.new(1.308662, 2.272812),
	A4 = NumberRange.new(1.15932, 1.998957),
	Bb4 = NumberRange.new(0.980227, 2.365601),
	B4 = NumberRange.new(1.077551, 2.344921),
	C5 = NumberRange.new(1.273787, 1.87771),
	Db5 = NumberRange.new(1.253968, 2.226644),
	D5 = NumberRange.new(1.288322, 1.815193),
	Eb5 = NumberRange.new(1.416531, 2.315397),
	E5 = NumberRange.new(1.676395, 2.292086),
	F5 = NumberRange.new(1.045828, 2.229773),
	Gb5 = NumberRange.new(1.164512, 2.20381),
	G5 = NumberRange.new(1.131474, 2.211406),
	Ab5 = NumberRange.new(1.190136, 2.229773),
	A5 = NumberRange.new(1.57424, 2.436122),
	Bb5 = NumberRange.new(1.08907, 2.154127),
	B5 = NumberRange.new(1.13161, 2.209887),
	C6 = NumberRange.new(1.213265, 2.160794),
	D6 = NumberRange.new(1.177211, 2.342132),
	Eb6 = NumberRange.new(1.117029, 2.282404),
	E6 = NumberRange.new(1.618617, 2.475011)
}

local anchors = {}

for k in loopRegions do
	anchors[k] = k
end

return {
	InstrumentId = "SopranoSaxophone",
	InstrumentFamily = "Woodwind",
	PlayType = "WindSustain",
	Ui = { DefaultMode = "Marching" },
	Transposition = { Semitones = 2 },
	Range = { ConcertMin = "Ab3", ConcertMax = "F6", ConcertDefault = "Bb3", WrittenDefault = "C4" },
	Sound = {
		Library = "Winds",
		Set = "SopranoSaxophone",
		SampleMode = "Anchors",
		Volume = 2,
		Anchors = anchors,
		LoopRegions = loopRegions
	}
}