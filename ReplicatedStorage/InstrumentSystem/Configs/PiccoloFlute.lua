return {
	DefaultKey = Enum.KeyCode.X,
	Grips = {
		Carry = CFrame.new(-0.151, -0.001, 0.088) * CFrame.fromEulerAnglesYXZ(
			-0.003909537524467298,
			1.5708137800874167,
			3.100699589215566
		),
		Standby = CFrame.new(-0.097, 0.501, 0.425) * CFrame.fromEulerAnglesYXZ(
			0.8773595616850295,
			0.512463574970575,
			3.110176727053895
		),
		Set = CFrame.new(-0.049, 0.868, -0.089) * CFrame.fromEulerAnglesYXZ(
			-0.1652303202863032,
			0.08487536152448426,
			2.5887421597280698
		),
		Up = CFrame.new(-0.096, 1.134, 0.286) * CFrame.fromEulerAnglesYXZ(
			0.32541663903434276,
			0.6380400146515671,
			1.1388447902188201
		),
		ToBox = CFrame.new(-0.241, 1.126, 0.057) * CFrame.fromEulerAnglesYXZ(
			0.29002136180389776,
			0.10953686385516412,
			1.1850611088116298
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
		[Enum.KeyCode.V] = { name = "Set", anim = "rbxassetid://89397553029079", grip = "Set" },
		[Enum.KeyCode.B] = { name = "HornsUp", anim = "rbxassetid://109705040650306", grip = "Up" },
		[Enum.KeyCode.N] = { name = "ToBox", anim = "rbxassetid://118125484335930", grip = "ToBox" }
	}
}