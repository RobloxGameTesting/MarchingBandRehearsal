return {
	DefaultKey = Enum.KeyCode.X,
	Grips = {
		Carry = CFrame.new(0.39, 0.184, 0.015) * CFrame.fromEulerAnglesYXZ(
			1.566956602440509,
			3.1303527332069496,
			3.0894596688327227
		),
		Standby = CFrame.new(0.396, -0.41, -0.024) * CFrame.fromEulerAnglesYXZ(
			0.47698103127753033,
			-0.9882926889417891,
			-0.525379011435333
		),
		Set = CFrame.new(0.609, 0.513, -0.056) * CFrame.fromEulerAnglesYXZ(
			0.970507783863967,
			1.5363784339455686,
			1.5267616697670798
		),
		Up = CFrame.new(0.533, 0.303, -0.453) * CFrame.fromEulerAnglesYXZ(
			0.47774897614840783,
			0.5704085061367868,
			0.2527934888588587
		),
		ToBox = CFrame.new(0.536, 0.201, -0.467) * CFrame.fromEulerAnglesYXZ(
			0.47774897614840783,
			0.5704085061367868,
			0.2527934888588587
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