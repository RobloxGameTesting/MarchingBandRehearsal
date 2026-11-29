local loopRegions = {
	Ab2 = NumberRange.new(1.185854, 6.126854),
	Bb2 = NumberRange.new(1.664875, 5.569146),
	C3 = NumberRange.new(1.153917, 6.36725),
	D3 = NumberRange.new(1.778437, 6.803937),
	E3 = NumberRange.new(1.240375, 7.823667),
	Gb3 = NumberRange.new(2.354667, 9.143937),
	Ab3 = NumberRange.new(5.129187, 9.367021),
	Bb3 = NumberRange.new(0.871604, 5.650958),
	C4 = NumberRange.new(1.107896, 5.155521),
	D4 = NumberRange.new(0.913854, 5.617),
	E4 = NumberRange.new(0.83775, 6.013104),
	Gb4 = NumberRange.new(1.030646, 5.868062),
	Ab4 = NumberRange.new(1.808104, 6.798396),
	Bb4 = NumberRange.new(0.826063, 6.729521),
	C5 = NumberRange.new(1.895646, 8.502354),
	D5 = NumberRange.new(1.201688, 7.412104),
	E5 = NumberRange.new(1.048833, 6.654958),
	Gb5 = NumberRange.new(0.703583, 5.800479),
	Ab5 = NumberRange.new(1.599312, 4.473438),
	Bb5 = NumberRange.new(0.467542, 5.477062),
	C6 = NumberRange.new(0.908458, 5.577875),
	D6 = NumberRange.new(1.176708, 4.774458),
	E6 = NumberRange.new(0.633208, 4.078958)
}

local anchors = {}

for k in loopRegions do
	anchors[k] = k
end

return {
	InstrumentId = "TenorSaxophone",
	InstrumentFamily = "Woodwind",
	PlayType = "WindSustain",
	Ui = { DefaultMode = "Marching" },
	Transposition = { Semitones = 14 },
	Range = { ConcertMin = "Ab2", ConcertMax = "F5", ConcertDefault = "Bb2", WrittenDefault = "C4" },
	Sound = {
		Library = "Winds",
		Set = "TenorSaxophone",
		SampleMode = "Anchors",
		Volume = 1.25,
		Anchors = anchors,
		LoopRegions = loopRegions
	}
}