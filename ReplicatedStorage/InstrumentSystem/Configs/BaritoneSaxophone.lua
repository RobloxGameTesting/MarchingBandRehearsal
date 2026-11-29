return {
	DefaultKey = Enum.KeyCode.X,
	Grips = {
		Carry = CFrame.new(-0.405, -0.493, -0.321) * CFrame.fromEulerAnglesYXZ(
			-0.20308651176206016,
			2.506432432204017,
			0.37243580908306995
		),
		Set = CFrame.new(-0.125, -0.512, -0.766) * CFrame.fromEulerAnglesYXZ(
			0.5599714372098608,
			0.8643743120501917,
			-1.6858658843788827
		),
		Up = CFrame.new(-0.293, -0.695, -0.098) * CFrame.fromEulerAnglesYXZ(
			-0.5812819073767115,
			-2.9177367237290004,
			-0.17884388845185895
		),
		ToBox = CFrame.new(-0.226, -0.877, -0.405) * CFrame.fromEulerAnglesYXZ(
			-0.5812819073767115,
			-2.9177367237290004,
			-0.17884388845185895
		)
	},
	Poses = {
		[Enum.KeyCode.X] = { name = "Carry", anim = "rbxassetid://80120017498845", grip = "Carry" },
		[Enum.KeyCode.C] = { name = "Set", anim = "rbxassetid://95142140488924", grip = "Set" },
		[Enum.KeyCode.V] = { name = "Up", anim = "rbxassetid://108389543099075", grip = "Up" },
		[Enum.KeyCode.B] = { name = "ToBox", anim = "rbxassetid://139078025985217", grip = "ToBox" }
	}
}