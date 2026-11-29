local module = require("./FrenchHorn")
return {
	InstrumentId = "Mellophone",
	InstrumentFamily = "Brass",
	PlayType = "WindSustain",
	Ui = { DefaultMode = "Marching" },
	Transposition = { Semitones = 7 },
	Range = { ConcertMin = "Bb1", ConcertMax = "Bb5", ConcertDefault = "F4", WrittenDefault = "C4" },
	Sound = module.Sound
}