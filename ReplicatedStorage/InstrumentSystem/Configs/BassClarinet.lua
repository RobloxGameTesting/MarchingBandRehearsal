return {
	DefaultKey = Enum.KeyCode.X,
	Grips = {
		Carry = CFrame.new(-0.131, -0.572, -0.288) * CFrame.fromEulerAnglesYXZ(
			-0.04975933697435834,
			1.5518420511182383,
			0.061959188445798695
		),
		Set = CFrame.new(-0.337, -1.002, -0.465) * CFrame.fromEulerAnglesYXZ(
			0.30412362216001193,
			1.2373686264939,
			-1.90214708528602
		),
		Up = CFrame.new(-0.412, -1.138, -0.192) * CFrame.fromEulerAnglesYXZ(
			-0.2695486496780043,
			2.217021935638317,
			-0.20867156536844203
		),
		ToBox = CFrame.new(-0.228, -1.185, -0.199) * CFrame.fromEulerAnglesYXZ(
			-0.2695486496780043,
			2.217021935638317,
			-0.20867156536844203
		)
	},
	Poses = {
		[Enum.KeyCode.X] = { name = "Carry", anim = "rbxassetid://80120017498845", grip = "Carry" },
		[Enum.KeyCode.C] = { name = "Set", anim = "rbxassetid://95142140488924", grip = "Set" },
		[Enum.KeyCode.V] = { name = "Up", anim = "rbxassetid://108389543099075", grip = "Up" },
		[Enum.KeyCode.B] = { name = "ToBox", anim = "rbxassetid://139078025985217", grip = "ToBox" }
	}
}