local loopRegions = {
	Bb1 = NumberRange.new(0.585102, 1.999592),
	B1 = NumberRange.new(0.863084, 1.856871),
	C2 = NumberRange.new(0.509592, 1.674263),
	Db2 = NumberRange.new(1.120771, 2.123787),
	D2 = NumberRange.new(0.899002, 1.950385),
	Eb2 = NumberRange.new(0.992744, 2.185374),
	E2 = NumberRange.new(1.090091, 2.174444),
	F2 = NumberRange.new(0.515714, 1.707528),
	Gb2 = NumberRange.new(0.906032, 1.77966),
	G2 = NumberRange.new(0.746712, 2.136485),
	Ab2 = NumberRange.new(1.097982, 1.843923),
	A2 = NumberRange.new(1.110091, 2.047098),
	Bb2 = NumberRange.new(1.11542, 1.797664),
	B2 = NumberRange.new(1.019524, 1.743878),
	C3 = NumberRange.new(1.129751, 1.828367),
	Db3 = NumberRange.new(1.091383, 1.754603),
	D3 = NumberRange.new(1.136984, 1.838435),
	Eb3 = NumberRange.new(1.151043, 1.84068),
	E3 = NumberRange.new(0.9161, 1.782426),
	F3 = NumberRange.new(0.954218, 1.699297),
	Gb3 = NumberRange.new(0.498209, 1.734807),
	G3 = NumberRange.new(1.025896, 1.74288),
	Ab3 = NumberRange.new(1.049184, 1.880317),
	A3 = NumberRange.new(1.107868, 2.380703),
	Bb3 = NumberRange.new(0.953492, 2.064467),
	B3 = NumberRange.new(0.963356, 1.903175),
	C4 = NumberRange.new(0.890816, 1.781429),
	Db4 = NumberRange.new(1.013878, 1.649161),
	D4 = NumberRange.new(0.873787, 1.556009),
	Eb4 = NumberRange.new(0.881429, 1.57932),
	E4 = NumberRange.new(1.028231, 1.756349),
	F4 = NumberRange.new(0.84059, 1.781995),
	Gb4 = NumberRange.new(0.742744, 1.575397),
	G4 = NumberRange.new(0.908277, 1.529342),
	Ab4 = NumberRange.new(0.875329, 1.454739),
	A4 = NumberRange.new(0.646372, 1.507574),
	Bb4 = NumberRange.new(0.432358, 1.454626),
	B4 = NumberRange.new(0.708231, 1.490068),
	C5 = NumberRange.new(0.73576, 1.494444),
	Db5 = NumberRange.new(0.528458, 1.494308),
	D5 = NumberRange.new(0.900635, 1.525147),
	Eb5 = NumberRange.new(0.636508, 1.483719),
	E5 = NumberRange.new(0.906735, 1.523129),
	F5 = NumberRange.new(0.83, 1.381542)
}

local anchors = {}

for k in loopRegions do
	anchors[k] = k
end

return {
	InstrumentId = "FrenchHorn",
	InstrumentFamily = "Brass",
	PlayType = "WindSustain",
	Ui = { DefaultMode = "Marching" },
	Transposition = { Semitones = 7 },
	Range = { ConcertMin = "Bb1", ConcertMax = "Bb5", ConcertDefault = "F4", WrittenDefault = "C4" },
	Sound = {
		Library = "Winds",
		Set = "IowaFrenchHorn",
		SampleMode = "Anchors",
		Volume = 2.75,
		Anchors = anchors,
		LoopRegions = loopRegions
	}
}