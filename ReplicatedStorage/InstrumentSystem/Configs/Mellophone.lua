return {
	DefaultKey = Enum.KeyCode.X,
	Grips = {
		Carry = CFrame.new(0.279, 0.151, 0.015) * CFrame.fromEulerAnglesYXZ(
			1.5669915090255488,
			-3.1387477669090424,
			3.103544475896317
		),
		Standby = CFrame.new(0.118, -0.34, -0.024) * CFrame.fromEulerAnglesYXZ(
			0.47698103127753033,
			-0.988310142234309,
			-0.5253964647278531
		),
		Set = CFrame.new(0.515, 0.679, -0.031) * CFrame.fromEulerAnglesYXZ(
			0.9705426904490068,
			1.497422685041055,
			1.52663949671944
		),
		Up = CFrame.new(0.385, 0.348, -0.359) * CFrame.fromEulerAnglesYXZ(
			0.47778388273344774,
			0.5703910528442668,
			0.25282839544389857
		),
		ToBox = CFrame.new(0.385, 0.317, -0.417) * CFrame.fromEulerAnglesYXZ(
			0.47778388273344774,
			0.5703910528442668,
			0.25282839544389857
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
			anim = "rbxassetid://112875606029506",
			grip = "Standby"
		},
		[Enum.KeyCode.V] = { name = "Set", anim = "rbxassetid://110834038494199", grip = "Set" },
		[Enum.KeyCode.B] = { name = "HornsUp", anim = "rbxassetid://80795567222069", grip = "Up" },
		[Enum.KeyCode.N] = { name = "ToBox", anim = "rbxassetid://93974974728700", grip = "ToBox" }
	}
}