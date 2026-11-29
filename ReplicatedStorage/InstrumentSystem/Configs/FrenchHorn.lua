return {
	DefaultKey = Enum.KeyCode.X,
	Grips = {
		Carry = CFrame.new(0.06, -0.419, -0.036) * CFrame.fromEulerAnglesYXZ(
			-1.2840212773997084,
			2.849564163146102,
			-1.5195360066638233
		),
		Playing = CFrame.new(1.79, -1.015, -0.152) * CFrame.fromEulerAnglesYXZ(
			-1.1353192251297914,
			-0.20310396505458014,
			0.6990567253012888
		),
		ToBox = CFrame.new(1.916, -0.912, -0.423) * CFrame.fromEulerAnglesYXZ(
			-1.1614293507396267,
			-0.06359979794267337,
			0.7664438877207899
		)
	},
	Poses = {
		[Enum.KeyCode.X] = { name = "Carry", anim = "rbxassetid://80120017498845", grip = "Carry" },
		[Enum.KeyCode.C] = {
			name = "Playing",
			anim = "rbxassetid://92641157658724",
			grip = "Playing"
		},
		[Enum.KeyCode.V] = { name = "ToBox", anim = "rbxassetid://97080260504699", grip = "ToBox" }
	}
}