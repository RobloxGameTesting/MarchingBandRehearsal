local loopRegions = {
	B3 = NumberRange.new(0.67551, 1.146803),
	C4 = NumberRange.new(0.734898, 1.286712),
	Db4 = NumberRange.new(0.648141, 1.231247),
	D4 = NumberRange.new(0.991859, 1.569478),
	Eb4 = NumberRange.new(1.241905, 1.796281),
	E4 = NumberRange.new(0.801905, 1.353447),
	F4 = NumberRange.new(0.978753, 1.552336),
	Gb4 = NumberRange.new(0.791701, 1.345488),
	G4 = NumberRange.new(0.537302, 1.21932),
	Ab4 = NumberRange.new(0.661429, 1.240544),
	A4 = NumberRange.new(0.792902, 1.419841),
	Bb4 = NumberRange.new(0.997098, 1.642041),
	B4 = NumberRange.new(0.986735, 1.613991),
	C5 = NumberRange.new(0.823333, 1.406621),
	Db5 = NumberRange.new(0.889955, 1.464195),
	D5 = NumberRange.new(1.142336, 1.700023),
	Eb5 = NumberRange.new(0.800726, 1.365578),
	E5 = NumberRange.new(1.099773, 1.721837),
	F5 = NumberRange.new(0.897415, 1.48805),
	Gb5 = NumberRange.new(0.988776, 1.544467),
	G5 = NumberRange.new(0.523878, 1.082585),
	Ab5 = NumberRange.new(0.55932, 1.116599),
	A5 = NumberRange.new(0.691655, 1.21771),
	Bb5 = NumberRange.new(0.950998, 1.571587),
	B5 = NumberRange.new(0.769365, 1.380113),
	C6 = NumberRange.new(0.700068, 1.251973),
	Db6 = NumberRange.new(0.349932, 0.930839),
	D6 = NumberRange.new(0.767211, 1.382902),
	Eb6 = NumberRange.new(0.76941, 1.328095),
	E6 = NumberRange.new(0.56941, 1.178299),
	F6 = NumberRange.new(0.518005, 1.066848),
	Gb6 = NumberRange.new(0.393129, 1.020612),
	G6 = NumberRange.new(0.657483, 1.542132),
	Ab6 = NumberRange.new(0.929025, 1.606644),
	A6 = NumberRange.new(0.801633, 1.432789),
	Bb6 = NumberRange.new(1.104399, 1.927483),
	B6 = NumberRange.new(0.848662, 1.514036),
	C7 = NumberRange.new(0.844717, 1.397483),
	Db7 = NumberRange.new(0.782993, 1.368118)
}

local anchors = {}

for k in loopRegions do
	anchors[k] = k
end

return {
	InstrumentId = "Flute",
	InstrumentFamily = "Woodwind",
	PlayType = "WindSustain",
	Ui = { DefaultMode = "Marching" },
	Transposition = { Semitones = 0 },
	Range = { ConcertMin = "C4", ConcertMax = "C7", ConcertDefault = "Bb4", WrittenDefault = "Bb4" },
	Sound = {
		Library = "Winds",
		Set = "Flute",
		SampleMode = "Anchors",
		Volume = 1.25,
		Anchors = anchors,
		LoopRegions = loopRegions,
		VolumeBySoundKey = { Eb6 = 4 }
	}
}