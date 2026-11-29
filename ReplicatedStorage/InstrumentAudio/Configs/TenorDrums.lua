return {
	InstrumentId = "TenorDrums",
	InstrumentFamily = "Battery",
	AccessMode = "Held",
	PlayType = "ActionOneShot",
	Ui = {
		Kind = "TenorGrid",
		Banks = { "Hits", "Buzzes", "Rims" },
		BankCycleKey = Enum.KeyCode.U
	},
	Sound = { Library = "Drums", Set = "TenorDrums", Volume = 4.7 },
	Actions = {
		{ ActionId = "drum2", Label = "drum2", KeyCode = Enum.KeyCode.J, KeyLabel = "J" },
		{ ActionId = "drum1", Label = "drum1", KeyCode = Enum.KeyCode.K, KeyLabel = "K" },
		{ ActionId = "drum4", Label = "drum4", KeyCode = Enum.KeyCode.H, KeyLabel = "H" },
		{ ActionId = "spock2", Label = "spock2", KeyCode = Enum.KeyCode.N, KeyLabel = "N" },
		{ ActionId = "spock1", Label = "spock1", KeyCode = Enum.KeyCode.M, KeyLabel = "M" },
		{ ActionId = "drum3", Label = "drum3", KeyCode = Enum.KeyCode.L, KeyLabel = "L" }
	},
	DisplayLabels = {
		Hits = {
			drum1 = "drum1",
			drum2 = "drum2",
			drum3 = "drum3",
			drum4 = "drum4",
			spock1 = "spock 1",
			spock2 = "spock 2"
		},
		Buzzes = {
			drum1 = "buzz 1",
			drum2 = "buzz 2",
			drum3 = "buzz 3",
			drum4 = "buzz 4",
			spock1 = "R buzz",
			spock2 = "L buzz"
		},
		Rims = {
			drum1 = "rim 1",
			drum2 = "rim 2",
			drum3 = "rim 3",
			drum4 = "rim 4",
			spock1 = "R rim",
			spock2 = "L rim"
		}
	},
	SoundMap = {
		Hits = {
			drum1 = "drum1",
			drum2 = "drum2",
			drum3 = "drum3",
			drum4 = "drum4",
			spock1 = "spock1",
			spock2 = "spock2"
		},
		Buzzes = {
			drum1 = "buzz1",
			drum2 = "buzz2",
			drum3 = "buzz3",
			drum4 = "buzz4",
			spock1 = "rbuzz",
			spock2 = "lbuzz"
		},
		Rims = {
			drum1 = "rim1",
			drum2 = "rim2",
			drum3 = "rim3",
			drum4 = "rim4",
			spock1 = "rrim",
			spock2 = "lrim"
		}
	}
}