return {
	DefaultKey = Enum.KeyCode.X,
	Grips = {
		Carry = CFrame.new(-0.088, 0.151, 0.151) * CFrame.fromEulerAnglesYXZ(
			1.5669915090255488,
			0.0028448866807507574,
			3.103544475896317
		),
		Standby = CFrame.new(-0.33, 0.069, 0.458) * CFrame.fromEulerAnglesYXZ(
			0.2988003679414292,
			-2.5410074046860243,
			1.1597014747801522
		),
		Set = CFrame.new(-0.03, 0.255, 0.423) * CFrame.fromEulerAnglesYXZ(
			0.4011988351559365,
			-1.2844925162977467,
			1.1556872175005652
		),
		Up = CFrame.new(-0.091, -0.299, 0.533) * CFrame.fromEulerAnglesYXZ(
			0.5502324999837324,
			-2.379721528509229,
			-0.4327020281544342
		),
		ToBox = CFrame.new(-0.126, -0.215, 0.375) * CFrame.fromEulerAnglesYXZ(
			0.5502324999837324,
			-2.379721528509229,
			-0.4327020281544342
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
			anim = "rbxassetid://93481839577879",
			grip = "Standby"
		},
		[Enum.KeyCode.V] = { name = "Set", anim = "rbxassetid://112140021180356", grip = "Set" },
		[Enum.KeyCode.B] = { name = "HornsUp", anim = "rbxassetid://73017780560751", grip = "Up" },
		[Enum.KeyCode.N] = { name = "ToBox", anim = "rbxassetid://75204062837488", grip = "ToBox" }
	}
}