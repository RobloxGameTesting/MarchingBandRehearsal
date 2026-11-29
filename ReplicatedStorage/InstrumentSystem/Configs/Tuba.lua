return {
	DefaultKey = Enum.KeyCode.X,
	Grips = {
		Carry = CFrame.new(0.276, 0.643, -1.025) * CFrame.fromEulerAnglesYXZ(
			-0.5124112150930152,
			-1.6979610160952034,
			1.9996411773024232
		),
		Playing = CFrame.new(-0.071, 0.581, -0.322) * CFrame.fromEulerAnglesYXZ(
			0.05777039824101231,
			-1.9390433456731802,
			0.6792123317061133
		)
	},
	Poses = {
		[Enum.KeyCode.X] = { name = "Carry", anim = "rbxassetid://82874044022115", grip = "Carry" },
		[Enum.KeyCode.C] = {
			name = "Playing",
			anim = "rbxassetid://89881558076984",
			grip = "Playing"
		}
	}
}