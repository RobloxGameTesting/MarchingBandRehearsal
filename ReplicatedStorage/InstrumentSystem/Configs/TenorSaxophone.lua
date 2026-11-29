return {
	DefaultKey = Enum.KeyCode.X,
	Grips = {
		Carry = CFrame.new(0.266, -0.485, -0.151) * CFrame.fromEulerAnglesYXZ(
			0.003892084231947355,
			0,
			-0.04092797095926703
		),
		Set = CFrame.new(0.298, -0.925, 0.459) * CFrame.fromEulerAnglesYXZ(
			0.30325095753401476,
			-1.9498294804505052,
			-1.9051665048919704
		),
		Up = CFrame.new(0.125, -0.837, -0.07) * CFrame.fromEulerAnglesYXZ(
			-0.05874778262212913,
			0.6903300790413172,
			-0.48987901444976845
		),
		ToBox = CFrame.new(0.125, -1.157, 0.352) * CFrame.fromEulerAnglesYXZ(
			-0.32571334500718174,
			0.7355515599604903,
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