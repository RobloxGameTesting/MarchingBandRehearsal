return {
	DefaultKey = Enum.KeyCode.X,
	Grips = {
		Carry = CFrame.new(-0.151, -0.485, -0.266) * CFrame.fromEulerAnglesYXZ(
			0.003892084231947355,
			1.5707963267948966,
			-0.04092797095926703
		),
		Set = CFrame.new(0.459, -1.002, -0.298) * CFrame.fromEulerAnglesYXZ(
			0.30325095753401476,
			-0.3790855135331684,
			-1.9051839581844903
		),
		Up = CFrame.new(-0.445, -0.96, -0.089) * CFrame.fromEulerAnglesYXZ(
			-0.05873032932960919,
			2.2611438591287336,
			-0.4898266545722086
		),
		ToBox = CFrame.new(-0.025, -1.255, -0.067) * CFrame.fromEulerAnglesYXZ(
			-0.32571334500718174,
			2.306347886755387,
			-0.72329934861149
		)
	},
	Poses = {
		[Enum.KeyCode.X] = { name = "Carry", anim = "rbxassetid://80120017498845", grip = "Carry" },
		[Enum.KeyCode.C] = { name = "Set", anim = "rbxassetid://95142140488924", grip = "Set" },
		[Enum.KeyCode.V] = { name = "Up", anim = "rbxassetid://115326233991313", grip = "Up" },
		[Enum.KeyCode.B] = { name = "ToBox", anim = "rbxassetid://93503085993374", grip = "ToBox" }
	}
}