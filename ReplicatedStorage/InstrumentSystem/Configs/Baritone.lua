return {
	DefaultKey = Enum.KeyCode.X,
	Grips = {
		Carry = CFrame.new(0.006, 0.192, -0.062) * CFrame.fromEulerAnglesYXZ(
			1.5670613221956287,
			3.129322988948273,
			3.088412471281526
		),
		Standby = CFrame.new(0.201, -0.545, -0.166) * CFrame.fromEulerAnglesYXZ(
			0.4769461246924905,
			-0.9882577823567492,
			-0.525413918020373
		),
		Set = CFrame.new(0.313, 0.91, -0.092) * CFrame.fromEulerAnglesYXZ(
			1.0346835404597985,
			1.5692953436381816,
			1.5265173236718004
		),
		Up = CFrame.new(0.199, 0.532, -0.293) * CFrame.fromEulerAnglesYXZ(
			0.5954714341954254,
			0.5707575719871856,
			-0.99415699522849
		),
		ToBox = CFrame.new(0.199, 0.532, -0.162) * CFrame.fromEulerAnglesYXZ(
			0.5954714341954254,
			0.5707575719871856,
			-0.99415699522849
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
			anim = "rbxassetid://91528718012813",
			grip = "Standby"
		},
		[Enum.KeyCode.V] = { name = "Set", anim = "rbxassetid://89955343540625", grip = "Set" },
		[Enum.KeyCode.B] = { name = "HornsUp", anim = "rbxassetid://116054885086067", grip = "Up" },
		[Enum.KeyCode.N] = { name = "ToBox", anim = "rbxassetid://109864794897089", grip = "ToBox" }
	}
}