local loopRegions = {
	E3 = NumberRange.new(1.174717, 3.354989),
	F3 = NumberRange.new(1.212336, 2.250181),
	Gb3 = NumberRange.new(0.99619, 3.071882),
	G3 = NumberRange.new(1.113288, 2.566803),
	Ab3 = NumberRange.new(1.238413, 2.292517),
	A3 = NumberRange.new(0.999138, 2.273311),
	Bb3 = NumberRange.new(1.133764, 3.023855),
	B3 = NumberRange.new(1.20449, 2.314626),
	C4 = NumberRange.new(0.897687, 3.165306),
	Db4 = NumberRange.new(0.744603, 2.263855),
	D4 = NumberRange.new(0.713991, 2.375397),
	Eb4 = NumberRange.new(1.167075, 3.036916),
	E4 = NumberRange.new(0.990612, 2.336213),
	F4 = NumberRange.new(1.132063, 2.988889),
	Gb4 = NumberRange.new(1.176168, 2.470839),
	G4 = NumberRange.new(0.88483, 2.337234),
	Ab4 = NumberRange.new(1.025215, 3.057937),
	A4 = NumberRange.new(0.919456, 2.435465),
	Bb4 = NumberRange.new(1.134762, 2.555941),
	B4 = NumberRange.new(0.637914, 2.259433),
	C5 = NumberRange.new(1.104104, 2.822698),
	Db5 = NumberRange.new(1.033243, 2.814717),
	D5 = NumberRange.new(0.955488, 2.27542),
	Eb5 = NumberRange.new(1.240408, 2.687687),
	E5 = NumberRange.new(1.131542, 2.552789),
	F5 = NumberRange.new(1.203515, 2.861224),
	Gb5 = NumberRange.new(0.885442, 3.345011),
	G5 = NumberRange.new(0.991587, 2.771905),
	Ab5 = NumberRange.new(1.243696, 2.516122),
	A5 = NumberRange.new(1.24161, 2.372812),
	Bb5 = NumberRange.new(1.131293, 2.403401),
	B5 = NumberRange.new(1.214671, 2.301927),
	C6 = NumberRange.new(1.058934, 2.703946),
	Db6 = NumberRange.new(1.130544, 2.460703),
	D6 = NumberRange.new(0.671859, 3.190068)
}

local anchors = {}

for k in loopRegions do
	anchors[k] = k
end

return {
	InstrumentId = "Trumpet",
	InstrumentFamily = "Brass",
	PlayType = "WindSustain",
	Ui = { DefaultMode = "Marching" },
	Transposition = { Semitones = 2 },
	Range = {
		ConcertMin = "Bb2",
		ConcertMax = "Bb6",
		ConcertDefault = "Bb3",
		WrittenDefault = "C4"
	},
	Sound = {
		Library = "Winds",
		Set = "IowaTrumpet",
		SampleMode = "Anchors",
		Volume = 2.5,
		Anchors = anchors,
		LoopRegions = loopRegions
	}
}