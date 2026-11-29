return {
	InstrumentId = "BassDrum5",
	InstrumentFamily = "Battery",
	AccessMode = "Held",
	PlayType = "ActionOneShot",
	Ui = { Kind = "PadRow" },
	Sound = {
		Library = "Drums",
		Set = "BassDrum5",
		Volume = 4.7,
		SemitonesBySoundKey = { rimshot = -2 }
	},
	SoundMap = { rimLeft = "rimshot", bassLeft = "bass", bassRight = "bass", rimRight = "rimshot" },
	Actions = {
		{ ActionId = "rimLeft", Label = "Left Rim", KeyCode = Enum.KeyCode.H, KeyLabel = "H" },
		{ ActionId = "bassLeft", Label = "Left Hit", KeyCode = Enum.KeyCode.J, KeyLabel = "J" },
		{ ActionId = "bassRight", Label = "Right Hit", KeyCode = Enum.KeyCode.K, KeyLabel = "K" },
		{ ActionId = "rimRight", Label = "Right Rim", KeyCode = Enum.KeyCode.L, KeyLabel = "L" }
	}
}