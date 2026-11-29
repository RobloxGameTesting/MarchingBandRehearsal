return {
	OneMillion = {
		Display = "[1M]",
		Source = "Free",
		AutoEquip = false,
		Order = 20,
		GradientColors = {
			Color3.fromRGB(255, 180, 192),
			Color3.fromRGB(255, 220, 173),
			Color3.fromRGB(252, 245, 181),
			Color3.fromRGB(187, 239, 204),
			Color3.fromRGB(181, 220, 255),
			Color3.fromRGB(219, 190, 255)
		},
		GradientPeriod = 8
	},
	Playtime = {
		Display = "[0h 0m]",
		Source = "Shop",
		Dynamic = "Playtime",
		AutoEquip = false,
		Order = 21,
		TextColor = Color3.fromRGB(190, 225, 255)
	},
	TopDonor = {
		Display = "[Top Donor]",
		Source = "TopDonor",
		AutoEquip = false,
		Order = 22,
		GradientColors = {
			Color3.fromRGB(255, 189, 49),
			Color3.fromRGB(255, 230, 130),
			Color3.fromRGB(255, 255, 225),
			Color3.fromRGB(255, 211, 78)
		},
		GradientPeriod = 3,
		Sparkle = true
	},
	BLOO = {
		Display = "[BLOO 🍁]",
		Source = "UserId",
		UserIds = { [23140548] = true },
		AutoEquip = false,
		Order = 25,
		OutlineColor = Color3.fromRGB(9, 25, 55),
		OutlineThickness = 1,
		GradientColors = {
			Color3.fromRGB(0, 38, 89),
			Color3.fromRGB(0, 49, 108),
			Color3.fromRGB(8, 73, 145),
			Color3.fromRGB(102, 155, 211),
			Color3.fromRGB(238, 246, 255),
			Color3.fromRGB(150, 188, 226),
			Color3.fromRGB(6, 56, 121)
		},
		GradientPeriod = 5
	},
	BAC = {
		Display = "[BAC]",
		Source = "UserId",
		UserIds = { [23140548] = true },
		AutoEquip = false,
		Order = 26,
		OutlineColor = Color3.fromRGB(0, 0, 0),
		OutlineThickness = 1,
		GradientColors = {
			Color3.fromRGB(0, 0, 0),
			Color3.fromRGB(20, 0, 0),
			Color3.fromRGB(60, 1, 1),
			Color3.fromRGB(105, 2, 2),
			Color3.fromRGB(145, 5, 5),
			Color3.fromRGB(80, 1, 1),
			Color3.fromRGB(20, 0, 0)
		},
		GradientPeriod = 2.5
	},
	DCIFan = {
		Display = "[DCI Fan]",
		Source = "Shop",
		AutoEquip = false,
		Order = 27,
		TextColor = Color3.fromRGB(0, 174, 232),
		OutlineColor = Color3.fromRGB(255, 255, 255),
		OutlineThickness = 1
	},
	WorldClass = {
		Display = "[World Class]",
		Source = "Shop",
		AutoEquip = false,
		Order = 28,
		TextColor = Color3.fromRGB(210, 20, 35),
		OutlineColor = Color3.fromRGB(0, 0, 0),
		OutlineThickness = 1
	},
	Creator = {
		Display = "[Creator]",
		OutlineColor = Color3.fromRGB(0, 0, 0),
		SheenColors = { Color3.fromRGB(255, 0, 0), Color3.fromRGB(255, 255, 0), Color3.fromRGB(0, 0, 255) },
		GradientPeriod = 6,
		Source = "GroupRole",
		RoleId = 144288025,
		Order = 1
	},
	MapDeveloper = {
		Display = "[Map Developer]",
		TextColor = Color3.fromRGB(197, 18, 10),
		StrokeColor = Color3.fromRGB(255, 255, 255),
		Source = "GroupRole",
		RoleId = 922024135,
		Order = 2
	},
	UIUXDeveloper = {
		Display = "[UI/UX Developer]",
		TextColor = Color3.fromRGB(57, 197, 130),
		StrokeColor = Color3.fromRGB(0, 0, 0),
		Source = "GroupRole",
		RoleId = 922354118,
		Order = 3
	},
	Contributor = {
		Display = "[Contributor]",
		TextColor = Color3.fromRGB(0, 51, 255),
		OutlineColor = Color3.fromRGB(0, 0, 0),
		OutlineThickness = 1,
		Source = "GroupRole",
		RoleId = 922378097,
		Order = 4
	},
	Legacy = {
		Display = "[Legacy]",
		TextColor = Color3.fromRGB(225, 180, 15),
		StrokeColor = Color3.fromRGB(0, 0, 0),
		Source = "GroupRole",
		RoleId = 144374038,
		Order = 6
	},
	UniformArtist = {
		Display = "[Uniform Artist]",
		TextColor = Color3.fromRGB(112, 160, 255),
		StrokeColor = Color3.fromRGB(0, 0, 0),
		Source = "GroupRole",
		RoleId = 143774054,
		Order = 5
	},
	Performer = {
		Display = "[Performer]",
		TextColor = Color3.fromRGB(255, 255, 255),
		OutlineColor = Color3.fromRGB(255, 0, 0),
		OutlineThickness = 1,
		Source = "GroupMember",
		AutoEquip = false,
		Order = 9
	},
	Donor = {
		Display = "[Donor]",
		TextColor = Color3.fromRGB(50, 200, 80),
		StrokeColor = Color3.fromRGB(0, 0, 0),
		Source = "Donor",
		Order = 7
	},
	SUTA = {
		Display = "[SUTA]",
		TextColor = Color3.fromRGB(200, 16, 46),
		OutlineColor = Color3.fromRGB(255, 255, 255),
		OutlineThickness = 1,
		Source = "UserId",
		AutoEquip = false,
		Order = 24,
		UserIds = { [122377067] = true }
	},
	BlueSmoke = {
		Display = "[BLUE SMOKE]",
		TextColor = Color3.fromRGB(0, 54, 160),
		OutlineColor = Color3.fromRGB(0, 0, 0),
		OutlineThickness = 1,
		GradientColors = {
			Color3.fromRGB(0, 0, 0),
			Color3.fromRGB(3, 9, 24),
			Color3.fromRGB(8, 25, 77),
			Color3.fromRGB(0, 54, 160),
			Color3.fromRGB(12, 88, 210),
			Color3.fromRGB(0, 42, 115),
			Color3.fromRGB(2, 7, 19)
		},
		GradientPeriod = 2.5,
		Source = "UserId",
		AutoEquip = false,
		Order = 23,
		UserIds = { [23140548] = true }
	}
}