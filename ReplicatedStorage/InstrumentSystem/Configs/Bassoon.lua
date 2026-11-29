return {
	DefaultKey = Enum.KeyCode.X,
	Grips = {
		Carry = CFrame.new(-0.088, -0.485, 0.151) * CFrame.fromEulerAnglesYXZ(
			0.003909537524467298,
			3.141575200297273,
			-0.04089306437422714
		),
		Playing = CFrame.new(0.186, -1.171, 0.296) * CFrame.fromEulerAnglesYXZ(
			-0.10382963720114266,
			-2.5998424537707536,
			-0.43346997302531165
		)
	},
	Poses = {
		[Enum.KeyCode.X] = { name = "Carry", anim = "rbxassetid://80120017498845", grip = "Carry" },
		[Enum.KeyCode.C] = {
			name = "Playing",
			anim = "rbxassetid://85265795150207",
			grip = "Playing"
		}
	}
}