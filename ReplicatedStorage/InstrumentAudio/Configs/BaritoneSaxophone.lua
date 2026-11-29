local loopRegions = {
	Db2 = NumberRange.new(1.110181, 4.3178),
	D2 = NumberRange.new(0.977029, 4.200454),
	Eb2 = NumberRange.new(1.201542, 4.838639),
	E2 = NumberRange.new(0.9122, 5.0022),
	F2 = NumberRange.new(1.169297, 5.259048),
	Gb2 = NumberRange.new(2.067347, 5.851224),
	G2 = NumberRange.new(1.638776, 6.004059),
	Ab2 = NumberRange.new(1.092426, 4.535533),
	A2 = NumberRange.new(1.507846, 5.071565),
	Bb2 = NumberRange.new(0.965261, 4.761406),
	B2 = NumberRange.new(0.852902, 5.118118),
	C3 = NumberRange.new(1.988367, 7.642925),
	Db3 = NumberRange.new(3.452313, 7.201111),
	D3 = NumberRange.new(1.059229, 5.140454),
	Eb3 = NumberRange.new(2.021633, 9.00127),
	E3 = NumberRange.new(1.616327, 6.003968),
	F3 = NumberRange.new(1.099002, 5.200726),
	Gb3 = NumberRange.new(1.598141, 6.662993),
	G3 = NumberRange.new(1.925215, 5.719138),
	Ab3 = NumberRange.new(1.155465, 8.321406),
	A3 = NumberRange.new(1.065261, 7.379683),
	Bb3 = NumberRange.new(1.403628, 9.507868),
	B3 = NumberRange.new(1.452222, 9.135034),
	C4 = NumberRange.new(1.505057, 9.832018),
	Db4 = NumberRange.new(1.799184, 6.002132),
	D4 = NumberRange.new(1.598844, 6.398798),
	Eb4 = NumberRange.new(2.18, 8.36966),
	E4 = NumberRange.new(2.090385, 7.754762),
	F4 = NumberRange.new(2.073968, 7.086757),
	Gb4 = NumberRange.new(2.007438, 7.299252),
	G4 = NumberRange.new(1.973401, 8.211633),
	Ab4 = NumberRange.new(1.458231, 11.733333)
}

local anchors = {}

for k in loopRegions do
	anchors[k] = k
end

return {
	InstrumentId = "BaritoneSaxophone",
	InstrumentFamily = "Woodwind",
	PlayType = "WindSustain",
	Ui = { DefaultMode = "Marching" },
	Transposition = { Semitones = 21 },
	Range = { ConcertMin = "C2", ConcertMax = "B4", ConcertDefault = "Bb2", WrittenDefault = "G4" },
	Sound = {
		Library = "Winds",
		Set = "BaritoneSaxophone",
		SampleMode = "Anchors",
		Volume = 2.1,
		Anchors = anchors,
		LoopRegions = loopRegions
	}
}