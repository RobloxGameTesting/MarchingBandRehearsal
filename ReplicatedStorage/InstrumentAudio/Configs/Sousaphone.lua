local module = require("./Tuba")
return {
	InstrumentId = "Sousaphone",
	InstrumentFamily = "Brass",
	PlayType = "WindSustain",
	Ui = { DefaultMode = "Marching" },
	Transposition = { Semitones = 0 },
	Range = {
		ConcertMin = "Bb0",
		ConcertMax = "Bb4",
		ConcertDefault = "Bb1",
		WrittenDefault = "Bb1"
	},
	Sound = module.Sound
}