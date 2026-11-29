local module = require("./Trumpet")
return {
	InstrumentId = "Cornet",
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
	Sound = module.Sound
}