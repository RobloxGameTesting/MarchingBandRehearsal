return {
	DefaultKey = Enum.KeyCode.X,
	Grips = {
		Carry = CFrame.new(0.081, -0.343, -0.254) * CFrame.fromEulerAnglesYXZ(
			0.003787364476827695,
			1.5707788735023767,
			-0.04089306437422714
		),
		Standby = CFrame.new(0.574, -0.41, -0.229) * CFrame.fromEulerAnglesYXZ(
			-0.5105960726709411,
			0.5541420375081997,
			0.7517307621264776
		),
		Set = CFrame.new(-0.464, -0.401, -0.213) * CFrame.fromEulerAnglesYXZ(
			-0.000767944870877505,
			2.3455828883402194,
			-0.04303981935418017
		),
		Up = CFrame.new(-0, -0.731, -0.257) * CFrame.fromEulerAnglesYXZ(
			-0.8555953059126602,
			2.416408349386149,
			-0.7480306641122497
		),
		ToBox = CFrame.new(0.081, -0.764, -0.257) * CFrame.fromEulerAnglesYXZ(
			-0.8555953059126602,
			2.416408349386149,
			-0.7480306641122497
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
			anim = "rbxassetid://112875606029506",
			grip = "Standby"
		},
		[Enum.KeyCode.V] = { name = "Set", anim = "rbxassetid://110834038494199", grip = "Set" },
		[Enum.KeyCode.B] = { name = "HornsUp", anim = "rbxassetid://80795567222069", grip = "Up" },
		[Enum.KeyCode.N] = { name = "ToBox", anim = "rbxassetid://93974974728700", grip = "ToBox" }
	}
}