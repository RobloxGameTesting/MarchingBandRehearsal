return {
	DefaultKey = Enum.KeyCode.X,
	Grips = {
		Carry = CFrame.new(0.088, -0.485, -0.151) * CFrame.fromEulerAnglesYXZ(
			0.003892084231947355,
			0,
			-0.04092797095926703
		),
		Standby = CFrame.new(0.459, -0.395, -0.069) * CFrame.fromEulerAnglesYXZ(
			-0.9083391559079288,
			1.071719427187118,
			-0.005113814708343385
		),
		Set = CFrame.new(0.17, -1.209, 0.137) * CFrame.fromEulerAnglesYXZ(
			-0.3837280893434733,
			1.1793364288650885,
			-0.6374116961208491
		),
		Up = CFrame.new(0.035, -0.695, 0.228) * CFrame.fromEulerAnglesYXZ(
			-0.30272735875841644,
			0.9946980472966083,
			-1.0598162816885166
		),
		ToBox = CFrame.new(0.035, -0.743, 0.329) * CFrame.fromEulerAnglesYXZ(
			-0.30276226534345635,
			0.9947329538816482,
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