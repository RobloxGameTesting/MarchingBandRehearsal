return {
	DefaultKey = Enum.KeyCode.X,
	Grips = {
		Carry = CFrame.new(0.03, 0.154, -0.007) * CFrame.fromEulerAnglesYXZ(
			1.5265347769643203,
			1.5739728260335264,
			1.5570954921667413
		),
		Standby = CFrame.new(0.137, 0.057, 1.283) * CFrame.fromEulerAnglesYXZ(
			0.6443406532512665,
			1.5744615182240846,
			1.5855269056817287
		),
		Set2 = CFrame.new(0.492, 0.304, -0.752) * CFrame.fromEulerAnglesYXZ(
			1.0269517318734636,
			1.87451852322695,
			2.607609168942128
		),
		Set = CFrame.new(0.242, -0.273, -1.255) * CFrame.fromEulerAnglesYXZ(
			0.36840409851096306,
			1.1744146003744644,
			1.3699438364753893
		),
		Up = CFrame.new(0.313, -0.101, -1.223) * CFrame.fromEulerAnglesYXZ(
			0.5156051676241649,
			1.2369322941809011,
			-0.15219271077390556
		),
		ToBox = CFrame.new(0.32, -0.254, -1.186) * CFrame.fromEulerAnglesYXZ(
			0.5156051676241649,
			1.2369322941809011,
			-0.15219271077390556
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
			anim = "rbxassetid://72305544684633",
			grip = "Standby"
		},
		[Enum.KeyCode.V] = { name = "Set2", anim = "rbxassetid://74699205598887", grip = "Set2" },
		[Enum.KeyCode.B] = { name = "Set", anim = "rbxassetid://137436274321490", grip = "Set" },
		[Enum.KeyCode.N] = { name = "HornsUp", anim = "rbxassetid://111078559620484", grip = "Up" },
		[Enum.KeyCode.M] = { name = "ToBox", anim = "rbxassetid://134976983370795", grip = "ToBox" }
	}
}