local loopRegions = {
	D3 = NumberRange.new(1.425306, 2.075034),
	Eb3 = NumberRange.new(1.553061, 1.903039),
	E3 = NumberRange.new(1.575057, 1.929478),
	F3 = NumberRange.new(1.717551, 2.089773),
	Gb3 = NumberRange.new(1.310385, 1.878209),
	G3 = NumberRange.new(1.518957, 1.982721),
	Ab3 = NumberRange.new(1.418435, 1.798231),
	A3 = NumberRange.new(1.536893, 1.900726),
	Bb3 = NumberRange.new(1.692358, 2.019297),
	B3 = NumberRange.new(1.458662, 1.93034),
	C4 = NumberRange.new(1.612222, 1.987438),
	Db4 = NumberRange.new(1.123492, 2.379728),
	D4 = NumberRange.new(1.549342, 1.994308),
	Eb4 = NumberRange.new(1.173424, 2.002494),
	E4 = NumberRange.new(1.311338, 1.806599),
	F4 = NumberRange.new(1.324694, 1.677506),
	Gb4 = NumberRange.new(1.465556, 1.830839),
	G4 = NumberRange.new(1.290204, 1.693333),
	Ab4 = NumberRange.new(1.445215, 1.819773),
	A4 = NumberRange.new(1.553379, 2.441429),
	Bb4 = NumberRange.new(1.713152, 2.564603),
	B4 = NumberRange.new(1.5922, 2.412449),
	C5 = NumberRange.new(1.327551, 1.682336),
	Db5 = NumberRange.new(1.304603, 2.020703),
	D5 = NumberRange.new(1.285374, 2.063946),
	Eb5 = NumberRange.new(1.281633, 2.121905),
	E5 = NumberRange.new(1.245238, 1.711088),
	F5 = NumberRange.new(1.151383, 1.800499),
	Gb5 = NumberRange.new(1.086463, 1.935147),
	G5 = NumberRange.new(1.475578, 1.811678),
	Ab5 = NumberRange.new(1.019819, 1.813469),
	A5 = NumberRange.new(1.115125, 1.920431),
	Bb5 = NumberRange.new(1.175102, 1.985079),
	B5 = NumberRange.new(1.088821, 1.468073),
	C6 = NumberRange.new(1.219365, 1.632744),
	Db6 = NumberRange.new(1.104626, 1.781066),
	D6 = NumberRange.new(1.269342, 1.969093),
	Eb6 = NumberRange.new(1.093061, 1.499048),
	E6 = NumberRange.new(1.057596, 1.43381),
	F6 = NumberRange.new(1.36542, 1.973991),
	Gb6 = NumberRange.new(1.31288, 2.131088),
	G6 = NumberRange.new(1.518413, 2.11068),
	Ab6 = NumberRange.new(1.305465, 1.810431),
	A6 = NumberRange.new(1.28102, 2.160839),
	Bb6 = NumberRange.new(1.299592, 2.049048),
	B6 = NumberRange.new(1.169274, 1.636508)
}

local anchors = {}

for k in loopRegions do
	anchors[k] = k
end

return {
	InstrumentId = "Clarinet",
	InstrumentFamily = "Woodwind",
	PlayType = "WindSustain",
	Ui = { DefaultMode = "Marching" },
	Transposition = { Semitones = 2 },
	Range = {
		ConcertMin = "Db3",
		ConcertMax = "Bb6",
		ConcertDefault = "Bb3",
		WrittenDefault = "C4"
	},
	Sound = {
		Library = "Winds",
		Set = "Clarinet",
		SampleMode = "Anchors",
		Volume = 1.85,
		Anchors = anchors,
		LoopRegions = loopRegions
	}
}