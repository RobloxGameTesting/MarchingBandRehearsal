local module = require("./Trombone")
return {
	InstrumentId = "F-Trombone",
	InstrumentFamily = "Brass",
	PlayType = "WindSustain",
	Ui = { DefaultMode = "Marching" },
	Transposition = { Semitones = 0 },
	Range = {
		ConcertMin = "Bb1",
		ConcertMax = "F5",
		ConcertDefault = "Bb2",
		WrittenDefault = "Bb2"
	},
	Sound = module.Sound
}