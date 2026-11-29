return {
	InstrumentId = "DrumSet",
	DisplayName = "Drum Set",
	InstrumentFamily = "FrontEnsemble",
	AccessMode = "Placed",
	PlayType = "ActionOneShot",
	Placement = { ModelName = "DrumSetPlaced", PlacementReference = "PickupHandle" },
	Ui = { Kind = "Grid4x2", LeaveLabel = "Leave drum set" },
	Sound = {
		Library = "FrontEnsemble",
		Set = "DrumSet",
		Volume = 2,
		VolumeBySoundKey = {
			snare = 1.65,
			kick = 2.2,
			lowTom = 2.4,
			crash = 2.7,
			hiHat = 1.8,
			ride = 4.6
		}
	},
	Actions = {
		{ ActionId = "crash", Label = "Crash", KeyCode = Enum.KeyCode.Y, KeyLabel = "Y" },
		{
			ActionId = "highTom",
			Label = "High tom",
			KeyCode = Enum.KeyCode.D,
			AlternateKeyCode = Enum.KeyCode.F,
			KeyLabel = "D/F"
		},
		{
			ActionId = "midTom",
			Label = "Mid tom",
			KeyCode = Enum.KeyCode.G,
			AlternateKeyCode = Enum.KeyCode.H,
			KeyLabel = "G/H"
		},
		{ ActionId = "ride", Label = "Ride", KeyCode = Enum.KeyCode.U, KeyLabel = "U" },
		{
			ActionId = "hiHat",
			Label = "Hi-hat",
			KeyCode = Enum.KeyCode.R,
			AlternateKeyCode = Enum.KeyCode.T,
			KeyLabel = "R/T"
		},
		{
			ActionId = "snare",
			Label = "Snare",
			KeyCode = Enum.KeyCode.A,
			AlternateKeyCode = Enum.KeyCode.S,
			KeyLabel = "A/S"
		},
		{
			ActionId = "kick",
			Label = "Kick",
			KeyCode = Enum.KeyCode.X,
			AlternateKeyCode = Enum.KeyCode.C,
			KeyLabel = "X/C"
		},
		{
			ActionId = "lowTom",
			Label = "Low tom",
			KeyCode = Enum.KeyCode.J,
			AlternateKeyCode = Enum.KeyCode.K,
			KeyLabel = "J/K"
		}
	}
}