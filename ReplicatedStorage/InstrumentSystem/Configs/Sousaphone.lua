return {
	DefaultKey = Enum.KeyCode.X,
	Grips = {
		Carry = CFrame.new(-0.317, 0.217, 0.488) * CFrame.fromEulerAnglesYXZ(
			1.076693615555302,
			1.2511043677070954,
			1.9693597147803217
		),
		Standby = CFrame.new(0.901, -1.559, 1.005) * CFrame.fromEulerAnglesYXZ(
			1.2085183339584336,
			2.6942124064260864,
			2.7136030144157437
		),
		Up = CFrame.new(0.037, 0.64, 1.345) * CFrame.fromEulerAnglesYXZ(
			0.8063944742989402,
			1.6279209532126708,
			1.9683648771066848
		),
		ToBox = CFrame.new(0.021, 0.426, 1.238) * CFrame.fromEulerAnglesYXZ(
			0.8063944742989402,
			1.6279209532126708,
			1.9683648771066848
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
			anim = "rbxassetid://110063365771690",
			grip = "Standby"
		},
		[Enum.KeyCode.V] = { name = "HornsUp", anim = "rbxassetid://120780782021790", grip = "Up" },
		[Enum.KeyCode.B] = { name = "ToBox", anim = "rbxassetid://110347052199022", grip = "ToBox" }
	}
}