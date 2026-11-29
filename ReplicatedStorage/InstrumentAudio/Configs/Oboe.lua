local loopRegions = {
	Bb3 = NumberRange.new(0.857982, 1.175329),
	B3 = NumberRange.new(0.78907, 1.111043),
	C4 = NumberRange.new(0.780952, 1.076531),
	Db4 = NumberRange.new(0.763265, 1.106009),
	D4 = NumberRange.new(0.765669, 1.058458),
	Eb4 = NumberRange.new(0.812562, 1.093107),
	E4 = NumberRange.new(0.74229, 1.078798),
	F4 = NumberRange.new(0.699751, 0.951633),
	Gb4 = NumberRange.new(0.737528, 0.998821),
	G4 = NumberRange.new(0.734603, 1.020567),
	Ab4 = NumberRange.new(0.601769, 1.08102),
	A4 = NumberRange.new(0.693946, 0.966576),
	Bb4 = NumberRange.new(0.798866, 1.15746),
	B4 = NumberRange.new(0.704649, 1.037937),
	C5 = NumberRange.new(0.702109, 1.085737),
	Db5 = NumberRange.new(0.751927, 1.051338),
	D5 = NumberRange.new(0.60424, 0.980771),
	Eb5 = NumberRange.new(0.498844, 0.966349),
	E5 = NumberRange.new(0.565238, 1.540181),
	F5 = NumberRange.new(0.711066, 1.015828),
	Gb5 = NumberRange.new(0.43551, 0.885488),
	G5 = NumberRange.new(0.667392, 1.04576),
	Ab5 = NumberRange.new(0.487868, 1.156757),
	A5 = NumberRange.new(0.78322, 1.067302),
	Bb5 = NumberRange.new(0.791837, 1.085714),
	B5 = NumberRange.new(0.721202, 0.961066),
	C6 = NumberRange.new(0.597302, 0.923333),
	Db6 = NumberRange.new(0.420612, 0.893469),
	D6 = NumberRange.new(0.525306, 1.023333),
	Eb6 = NumberRange.new(0.729478, 1.014422),
	E6 = NumberRange.new(0.698095, 1.044558),
	F6 = NumberRange.new(0.64678, 1.012313),
	Gb6 = NumberRange.new(0.692993, 1.052766),
	G6 = NumberRange.new(0.633696, 0.912222),
	Ab6 = NumberRange.new(0.573447, 0.846349)
}

local anchors = {}

for k in loopRegions do
	anchors[k] = k
end

return {
	InstrumentId = "Oboe",
	InstrumentFamily = "Woodwind",
	PlayType = "WindSustain",
	Ui = { DefaultMode = "Marching" },
	Transposition = { Semitones = 0 },
	Range = {
		ConcertMin = "Bb3",
		ConcertMax = "A6",
		ConcertDefault = "Bb4",
		WrittenDefault = "Bb4"
	},
	Sound = {
		Library = "Winds",
		Set = "Oboe",
		SampleMode = "Anchors",
		Volume = 1.8,
		Anchors = anchors,
		LoopRegions = loopRegions
	}
}