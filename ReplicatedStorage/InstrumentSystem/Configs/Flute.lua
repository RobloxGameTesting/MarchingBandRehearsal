return {
	DefaultKey = Enum.KeyCode.X,
	Grips = {
		Carry = CFrame.new(-0.088, -0.485, 0.151) * CFrame.fromEulerAnglesYXZ(
			0.003909537524467298,
			3.141575200297273,
			-0.04089306437422714
		),
		Standby = CFrame.new(-0.483, -0.458, 0.069) * CFrame.fromEulerAnglesYXZ(
			-0.908286796030369,
			-2.069855773110155,
			-0.005148721293383272
		),
		Set = CFrame.new(-0.205, -1.555, -0.081) * CFrame.fromEulerAnglesYXZ(
			-0.3837455426359932,
			-1.668831470879418,
			-0.6373593362432892
		),
		Up = CFrame.new(-0.308, -1.379, 0.046) * CFrame.fromEulerAnglesYXZ(
			-0.3254340923268627,
			-2.1467375266605053,
			-2.0026955034934133
		),
		ToBox = CFrame.new(-0.462, -1.379, -0.008) * CFrame.fromEulerAnglesYXZ(
			-0.32538173244930285,
			-2.1467724332455456,
			-2.002747863370973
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
		[Enum.KeyCode.B] = { name = "HornsUp", anim = "rbxassetid://110273107853211", grip = "Up" },
		[Enum.KeyCode.N] = { name = "ToBox", anim = "rbxassetid://123518976671979", grip = "ToBox" }
	}
}