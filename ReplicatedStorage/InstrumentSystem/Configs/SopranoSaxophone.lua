return {
	DefaultKey = Enum.KeyCode.X,
	Grips = {
		Carry = CFrame.new(0.088, -0.485, -0.151) * CFrame.fromEulerAnglesYXZ(
			0.003909537524467298,
			-0.000017453292519943296,
			-0.04089306437422714
		),
		Standby = CFrame.new(0.427, -0.278, -0.069) * CFrame.fromEulerAnglesYXZ(
			-0.9025446627913077,
			1.075716231174185,
			-0.010210176124166827
		),
		Set = CFrame.new(0.152, -1.04, 0.137) * CFrame.fromEulerAnglesYXZ(
			-0.3837280893434733,
			1.1793364288650885,
			-0.6374116961208491
		),
		Up = CFrame.new(0.035, -0.497, 0.24) * CFrame.fromEulerAnglesYXZ(
			-0.30272735875841644,
			0.9946980472966083,
			-1.0598162816885166
		),
		ToBox = CFrame.new(0.035, -0.523, 0.299) * CFrame.fromEulerAnglesYXZ(
			-0.30272735875841644,
			0.9946980472966083,
			-1.0598162816885166
		)
	},
	Poses = {
		[Enum.KeyCode.X] = {
			name = "DownSide",
			anim = "rbxassetid://80120017498845",
			grip = "Carry"
		},
		[Enum.KeyCode.C] = {
			name = "Standby",
			anim = "rbxassetid://93481839577879",
			grip = "Standby"
		},
		[Enum.KeyCode.V] = { name = "Set", anim = "rbxassetid://101221374932411", grip = "Set" },
		[Enum.KeyCode.B] = { name = "HornsUp", anim = "rbxassetid://102269288168802", grip = "Up" },
		[Enum.KeyCode.N] = { name = "ToBox", anim = "rbxassetid://88170235277542", grip = "ToBox" }
	}
}