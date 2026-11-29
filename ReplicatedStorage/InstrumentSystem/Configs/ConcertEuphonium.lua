return {
	DefaultKey = Enum.KeyCode.X,
	Grips = {
		Carry = CFrame.new(-0.146, 0.131, 0.162) * CFrame.fromEulerAnglesYXZ(
			-0.33129839861356364,
			0.6771004833112002,
			1.0052747425636939
		),
		Playing = CFrame.new(-0.008, 0.258, -0.025) * CFrame.fromEulerAnglesYXZ(
			0.1800830722207749,
			-0.047420595776685934,
			0.7643145860333568
		)
	},
	Poses = {
		[Enum.KeyCode.X] = { name = "Carry", anim = "rbxassetid://136937030486662", grip = "Carry" },
		[Enum.KeyCode.C] = {
			name = "Playing",
			anim = "rbxassetid://133943115097613",
			grip = "Playing"
		}
	}
}