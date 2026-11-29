return {
	InstrumentId = "SnareDrum",
	InstrumentFamily = "Battery",
	AccessMode = "Held",
	PlayType = "ActionOneShot",
	Ui = { Kind = "PadRow" },
	Sound = { Library = "Drums", Set = "SnareDrum", Volume = 4.7 },
	Actions = {
		{ ActionId = "buzz", Label = "buzz", KeyCode = Enum.KeyCode.G, KeyLabel = "G" },
		{ ActionId = "rimshot", Label = "rimshot", KeyCode = Enum.KeyCode.H, KeyLabel = "H" },
		{ ActionId = "snareleft", Label = "Left", KeyCode = Enum.KeyCode.J, KeyLabel = "J" },
		{ ActionId = "snarehit", Label = "Right", KeyCode = Enum.KeyCode.K, KeyLabel = "K" },
		{ ActionId = "stickshot", Label = "stickshot", KeyCode = Enum.KeyCode.L, KeyLabel = "L" }
	}
}