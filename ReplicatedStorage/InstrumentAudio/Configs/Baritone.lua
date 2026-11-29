local module = require("./Trombone")
local clone = table.clone(module.Sound)
clone.Volume = 3

return {
	InstrumentId = "Baritone",
	InstrumentFamily = "Brass",
	PlayType = "WindSustain",
	Ui = { DefaultMode = "Marching" },
	Transposition = { Semitones = 0 },
	Range = {
		ConcertMin = "Bb1",
		ConcertMax = "Bb4",
		ConcertDefault = "Bb2",
		WrittenDefault = "Bb2"
	},
	Sound = clone
}