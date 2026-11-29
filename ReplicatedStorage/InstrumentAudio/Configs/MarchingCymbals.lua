return {
	InstrumentId = "MarchingCymbals",
	InstrumentFamily = "Battery",
	AccessMode = "Held",
	PlayType = "ActionOneShot",
	Ui = { Kind = "Grid4x2" },
	Sound = {
		Library = "Drums",
		Set = "MarchingCymbals",
		Volume = 2.35,
		VolumeBySoundKey = { fullcrash = 4.7, tap = 1.57, tapchoke = 1.57 }
	},
	Actions = {
		{ ActionId = "fullcrash", Label = "full crash", KeyCode = Enum.KeyCode.H, KeyLabel = "H" },
		{ ActionId = "halfcrash", Label = "half crash", KeyCode = Enum.KeyCode.J, KeyLabel = "J" },
		{ ActionId = "crashchoke", Label = "crash choke", KeyCode = Enum.KeyCode.K, KeyLabel = "K" },
		{ ActionId = "smash", Label = "smash", KeyCode = Enum.KeyCode.L, KeyLabel = "L" },
		{ ActionId = "tap", Label = "tap", KeyCode = Enum.KeyCode.B, KeyLabel = "B" },
		{ ActionId = "tapchoke", Label = "tap choke", KeyCode = Enum.KeyCode.N, KeyLabel = "N" },
		{ ActionId = "sizzle", Label = "sizzle", KeyCode = Enum.KeyCode.M, KeyLabel = "M" },
		{ ActionId = "hihat", Label = "hi-hat", KeyCode = Enum.KeyCode.Comma, KeyLabel = "," }
	}
}