local function smooth(value) -- 67 equivalent calls inferred from this helper
	local v = (math.clamp)(value, 0, 1)
	return v * v * (3 - 2 * v)
end

local function sampleState(cframe, left, right, p, p2, p3, p4)
	return {
		Equipment = cframe,
		Left = left,
		Right = right,
		LeftGrip = p or cframe:PointToObjectSpace(left),
		RightGrip = p2 or cframe:PointToObjectSpace(right),
		LeftContact = p3 == nil and 1 or p3,
		RightContact = p4 == nil and 1 or p4
	}
end

local function absorb(p, p2, p3) -- 6 equivalent calls inferred from this helper
	return p3 * (1 - (1 - math.clamp(p / p2, 0, 1)) ^ 3)
end

local function frame(p, p2, p3, p4) -- 2 equivalent calls inferred from this helper
	return CFrame.new(p, p2, p3) * CFrame.Angles(0, 0, (math.rad(p4)))
end

local function pivot(p, p2): number
	if p.Type == "Flag" and (p2 == "Spin" or p2 == "Toss") then
		return 2.1
	end

	return 0
end

local function hold(p, p2)
	if p.Type == "Flag" then
		return p2 == "Spin" and CFrame.new(0, 1.05, -1.8) * CFrame.Angles(0, 0, 0) * CFrame.new(0, -2.1, 0)
			or p2 == "Toss"
			and CFrame.new(0, -0.1, -1.7) * CFrame.Angles(0, 0, 1.5707963267948966) * CFrame.new(0, -2.1, 0)
			or p2 == "Sweep" and CFrame.new(0, 0.1, -1.25) * CFrame.Angles(0, 0, 0.6108652381980153)
			or CFrame.new(0.1, -0.15, -1.55) * CFrame.Angles(0, 0, 0.6108652381980153)
	end

	if p.Type == "Rifle" then
		return p2 == "Spin" and CFrame.new(0, -0.05, -1.75) * CFrame.Angles(0, 0, 0)
			or CFrame.new(0, -0.25, -1.55) * CFrame.Angles(0, 0, -1.5707963267948966)
	end

	return p2 == "Toss" and CFrame.new(1.3, -0.3, -1.6) * CFrame.Angles(0, 0, 1.5707963267948966)
		or p2 == "Spin" and CFrame.new(0.9, 1.1, -1.7) * CFrame.Angles(0, 0, -0.3490658503988659)
		or CFrame.new(0.9, -0.45, -1.5) * CFrame.Angles(0, 0, -0.3490658503988659)
end

local function contacts(p, cframe, p2)
	if p.Type == "Saber" then
		return Vector3.new(-1.3, -0.95, -0.3), cframe.Position
	end

	local v = p.Type == "Flag" and (p2 == "Sweep" and 0.3 or 0.7) or 0.75
	local v2 = p.Type == "Flag" and 1 or -1
	local v3 = p.Type == "Flag" and (p2 == "Spin" or p2 == "Toss") and 2.1 or 0

	return
		cframe:PointToWorldSpace((Vector3.new(0, v3 + v * v2, 0))),
		cframe:PointToWorldSpace((Vector3.new(0, v3 - v * v2, 0)))
end

local v = {
	RightShoulder = true,
	LeftShoulder = true,
	RightFlat = true,
	LeftFlat = true,
	DropSpin = true,
	LeftDropSpin = true,
	ThumbFlips = true,
	LeftThumbFlips = true
}

local function flagSpinHand(cframe, p, p2, p3, p4)
	local pointToWorldSpace = cframe:PointToWorldSpace(p2)

	if p4 == nil then
		return pointToWorldSpace, 1
	end

	local v2 = math.sin(3.141592653589793 * p4) ^ 2
	return pointToWorldSpace:Lerp(p + Vector3.new(p3 * 0.72, -0.28, 0.08), v2), 1 - smooth(v2 / 0.14) -- inferred equivalent call
end

local function flagThumbFlip(p, p2, p3)
	local v2 = p and -1 or 1
	local v3 = 6.283185307179586 * (p3 and math.max(0, p2) % 2.4 / 2.4 or 0)

	local v4 = v3 - math.sin(2 * v3) * 0.3
	local v5 = v2 * v4
	local vector3 = Vector3.new(
		v2 * (math.sin(v4) * 0.1 + 0.72),
		math.sin(v4) * 0.1 + 1.22 + (1 - math.cos(v4)) * 0.05,
		-1.2
	)

	local cframe = CFrame.new(vector3) * CFrame.Angles(0, 0, v5) * CFrame.new(0, -2.0999999046325684, 0)
	local vector3_2 = Vector3.new(-v2 * 1.35, -0.65, -0.45)

	if p then
		return {
			Equipment = cframe,
			Left = vector3,
			Right = vector3_2,
			LeftGrip = Vector3.new(0, 2.1, 0),
			RightGrip = cframe:PointToObjectSpace(vector3_2),
			LeftContact = 1,
			RightContact = 0
		}
	end

	return {
		Equipment = cframe,
		Left = vector3_2,
		Right = vector3,
		LeftGrip = cframe:PointToObjectSpace(vector3_2),
		RightGrip = Vector3.new(0, 2.1, 0),
		LeftContact = 0,
		RightContact = 1
	}
end

local function flagBasic(p, p2, p3)
	if p == "ThumbFlips" or p == "LeftThumbFlips" then
		return flagThumbFlip(p == "LeftThumbFlips", p2, p3)
	end

	local v2 = p == "LeftShoulder" or p == "LeftFlat" or p == "LeftDropSpin"
	local v3 = v2 and -1 or 1
	local v4 = p == "RightFlat" or p == "LeftFlat"

	if p == "RightShoulder" or p == "LeftShoulder" or v4 then
		local cframe

		if v4 then
			cframe = frame(-v3 * 0.35, -0.35, -1.2, -v3 * 90) or CFrame.new(0, -0.15, -1.2) * CFrame.Angles(0, 0, 0) -- inferred equivalent call
		else
			cframe = CFrame.new(0, -0.15, -1.2) * CFrame.Angles(0, 0, 0)
		end

		local right = cframe:PointToWorldSpace(Vector3.new(0, 1.3, 0))
		local pointToWorldSpace = cframe:PointToWorldSpace(Vector3.new(0, -0.45, 0))
		local left = v2 and right or pointToWorldSpace
		right = v2 and pointToWorldSpace or right
		return {
			Equipment = cframe,
			Left = left,
			Right = right,
			LeftGrip = cframe:PointToObjectSpace(left),
			RightGrip = cframe:PointToObjectSpace(right),
			LeftContact = 1,
			RightContact = 1
		}
	else
		local v5 = (p3 and math.max(0, p2) or 0) % 2 / 2
		local v6 = v3 * 6.283185307179586 * v5
		local v7 = (1 - math.cos(v6)) * 0.15
		local cframe = CFrame.new(0, 1.16 - v7, -1.2)
		local cframe2 = cframe * CFrame.Angles(0, 0, v6) * CFrame.new(0, -2.1, 0)
		local position = cframe.Position
		local v8 = v2 and Vector3.new(0, 1.88, 0) or Vector3.new(0, 2.1, 0)
		local v9 = v2 and Vector3.new(0, 2.1, 0) or Vector3.new(0, 1.88, 0)
		local v10

		if v5 < 0.5 then
			v10 = v5 * 2 or nil
		end

		local v11 = v5 >= 0.5 and (v5 - 0.5) * 2 or nil

		if v2 then
			v11, v10 = v10, v11
		end

		local pointToWorldSpace = cframe2:PointToWorldSpace(v8)
		local v12

		if v10 == nil then
			v12 = 1
		else
			local v13 = math.sin(3.141592653589793 * v10) ^ 2
			pointToWorldSpace = pointToWorldSpace:Lerp(position + Vector3.new(-0.72, -0.28, 0.08), v13)
			v12 = 1 - smooth(v13 / 0.14) -- inferred equivalent call
		end

		local pointToWorldSpace2 = cframe2:PointToWorldSpace(v9)
		local v13

		if v11 == nil then
			v13 = 1
		else
			local v14 = math.sin(3.141592653589793 * v11) ^ 2
			pointToWorldSpace2 = pointToWorldSpace2:Lerp(position + Vector3.new(0.72, -0.28, 0.08), v14)
			v13 = 1 - smooth(v14 / 0.14) -- inferred equivalent call
		end

		return sampleState(cframe2, pointToWorldSpace, pointToWorldSpace2, v8, v9, v12, v13)
	end
end

local function flagPoleSpin(p, p2)
	local v2 = -6.283185307179586 * (p2 and math.max(0, p) % 1.6 / 1.6 or 0)

	local cframe = CFrame.new(math.sin(v2) * 0.06 + 0.85, math.sin(v2) ^ 2 * 0.04 + 1.25, -1.2) * CFrame.Angles(0, 0, v2) * CFrame.new(0, -2.1, 0)

	local pointToWorldSpace = cframe:PointToWorldSpace(Vector3.new(0, 2.1, 0))
	return {
		Equipment = cframe,
		Left = Vector3.new(-1.35, -0.65, -0.45),
		Right = pointToWorldSpace,
		LeftGrip = cframe:PointToObjectSpace(Vector3.new(-1.35, -0.65, -0.45)),
		RightGrip = Vector3.new(0, 2.1, 0),
		LeftContact = 0,
		RightContact = 1
	}
end

local function flagToss(toss, p, p2)
	local dipTime = toss.DipTime or 0.32
	local releaseTime = toss.ReleaseTime or 0.72
	local v2 = releaseTime + toss.Flight

	local vector3 = Vector3.new(0.9, 1.1 + 0.08 * (toss.Turns - 1), -1.2)

	local v3 = 6.283185307179586 * (toss.Turns - 0.25)
	local v4 = v3 / toss.Flight
	local v5 = releaseTime - dipTime

	local v6 = 0.10995574287564275 / v5
	local v7 = (4 * toss.Height + 0.15000000596046448 - vector3.Y) / toss.Flight

	local function equipmentAt(position, p3) -- 7 equivalent calls inferred from this helper
		return CFrame.new(position) * CFrame.Angles(0, 0, p3) * CFrame.new(0, -2.1, 0)
	end

	local function grips(cframe)
		return cframe:PointToWorldSpace(Vector3.new(0, 1.1, 0)), cframe:PointToWorldSpace(Vector3.new(0, 2.4, 0))
	end

	local cframe = equipmentAt(Vector3.new(0.05, 0.1, -1.2), -2.356194490192345) -- inferred equivalent call
	cframe:PointToWorldSpace(Vector3.new(0, 1.1, 0))
	local pointToWorldSpace = cframe:PointToWorldSpace(Vector3.new(0, 2.4, 0))

	local function pushed(p3) -- 2 equivalent calls inferred from this helper
		return CFrame.new(pointToWorldSpace) * CFrame.Angles(0, 0, p3) * CFrame.new(0, -2.4, 0)
	end

	local pointToWorldSpace2 = pushed(-1.3962634015954636):PointToWorldSpace(Vector3.new(0, 2.1, 0)) -- inferred equivalent call
	local cframe2 = equipmentAt(vector3, -0.7853981633974483) -- inferred equivalent call
	local cframe3 = equipmentAt(Vector3.new(0.15, 0.15, -1.2), -2.356194490192345) -- inferred equivalent call
	local pointToWorldSpace3 = cframe3:PointToWorldSpace(Vector3.new(0, 1.1, 0))
	local pointToWorldSpace4 = cframe3:PointToWorldSpace(Vector3.new(0, 2.4, 0))
	cframe2:PointToWorldSpace(Vector3.new(0, 1.1, 0))
	local pointToWorldSpace5 = cframe2:PointToWorldSpace(Vector3.new(0, 2.4, 0))

	local vector3_2 = Vector3.new(-0.21213203435596426 * v4, v7 - -0.21213203435596423 * v4, 0)
	local v8 = math.min(0.085, 0.38 / vector3_2.Y)
	local v9 = p2 and math.max(0, p) or 0
	local left = nil
	local right = nil
	local v10 = 1
	local v11 = 1
	local cframe4

	if v9 < dipTime then
		local v12 = v9 / dipTime

		cframe4 = pushed(-2.356194490192345 + 0.9599310885968813 * (smooth(v12) + (v12 ^ 3 - v12 ^ 2) * v6 * dipTime / 0.9599310885968813)) -- inferred equivalent call
	elseif v9 < releaseTime then
		local v12 = (v9 - dipTime) / (releaseTime - dipTime)
		local v13 = (v4 * v5 / 0.6108652381980153 - 0.18) / 0.8200000000000001
		local v14 = v7 * (releaseTime - dipTime) / (vector3.Y - pointToWorldSpace2.Y)
		local lerped = pointToWorldSpace2:Lerp(vector3, smooth(v12)) -- inferred equivalent call
		local v15 = -1.3962634015954636 + 0.6108652381980153 * (0.18 * v12 + 0.8200000000000001 * v12 ^ v13)
		local v16 = pointToWorldSpace2.Y + (vector3.Y - pointToWorldSpace2.Y) * v12 ^ v14
		local v17 = Vector3.new(0.052094452, -0.2954423, 0) * v6 * (v5 * v12 * (1 - v12) ^ 2)

		cframe4 = equipmentAt(Vector3.new(lerped.X, v16, lerped.Z) + v17, v15) -- inferred equivalent call
		local pointToWorldSpace6 = cframe4:PointToWorldSpace(Vector3.new(0, 1.1, 0))
		right = cframe4:PointToWorldSpace(Vector3.new(0, 2.4, 0))

		left = pointToWorldSpace6:Lerp(Vector3.new(-0.72, -1, -1.2), smooth(v12 / 0.45)) -- inferred equivalent call
		v10 = 1 - smooth(v12 / 0.45) -- inferred equivalent call
	elseif v9 < v2 then
		local v12 = (v9 - releaseTime) / toss.Flight
		local lerped = vector3:Lerp(Vector3.new(0.15, 0.15, -1.2), smooth(v12)) -- inferred equivalent call
		cframe4 = equipmentAt( -- inferred equivalent call
			Vector3.new(
				lerped.X,
				vector3.Y + (0.15000000596046448 - vector3.Y) * v12 + 4 * toss.Height * v12 * (1 - v12),
				lerped.Z
			),
			-0.7853981633974483 + v3 * v12
		)

		local v13 = smooth((v12 - 0.7) / 0.3) -- inferred equivalent call
		left = (Vector3.new(-0.72, -1, -1.2)):Lerp(pointToWorldSpace3, v13)
		right = (pointToWorldSpace5 + vector3_2 * (v8 / 3) * absorb(v9 - releaseTime, v8, 1)):Lerp( -- inferred equivalent call
			pointToWorldSpace4,
			v13
		)
		v10 = 0
		v11 = 0
	elseif v9 < v2 + 0.22 then
		local v12 = absorb(v9 - v2, 0.22, 1) -- inferred equivalent call
		cframe4 = equipmentAt( -- inferred equivalent call
			Vector3.new(0.15, 0.15, -1.2) + Vector3.new(0, -0.13 * v12, 0),
			-2.356194490192345 + 0.13962634015954636 * v12
		)
	else
		local v12 = equipmentAt(Vector3.new(0.15, 0.02000001, -1.2), -2.2165681500327983) -- inferred equivalent call
		local v13 = math.clamp((v9 - v2 - 0.22) / 0.4600000000000001, 0, 1)
		cframe4 = v12:Lerp(cframe, smooth(v13)) -- inferred equivalent call
		left = cframe4:PointToWorldSpace(Vector3.new(0, 1.1, 0))
		right = cframe4:PointToWorldSpace(Vector3.new(0, 2.4, 0))

		if v13 < 0.5 then
			local v14 = math.sin(3.141592653589793 * v13 * 2) ^ 2
			left += Vector3.new(-0.09, 0, -0.04) * v14
			v10 = 1 - smooth(v14 / 0.14) -- inferred equivalent call
		else
			local v14 = math.sin(3.141592653589793 * (v13 - 0.5) * 2) ^ 2
			right += Vector3.new(0.09, 0, -0.04) * v14
			v11 = 1 - smooth(v14 / 0.14) -- inferred equivalent call
		end
	end

	if not left then
		left = cframe4:PointToWorldSpace(Vector3.new(0, 1.1, 0))
		right = cframe4:PointToWorldSpace(Vector3.new(0, 2.4, 0))
	end

	return {
		Equipment = cframe4,
		Left = left,
		Right = right,
		LeftGrip = Vector3.new(0, 1.1, 0),
		RightGrip = Vector3.new(0, 2.4, 0),
		LeftContact = v10 == nil and 1 or v10,
		RightContact = v11 == nil and 1 or v11
	}
end

local function flag45Toss(toss, p, p2)
	local v2 = p2 and math.max(0, p) or 0
	local v3 = toss.Style == "OneHanded45"
	local dipTime = toss.DipTime or 0.32
	local releaseTime = toss.ReleaseTime or 0.72
	local v4 = releaseTime + toss.Flight
	local v5 = releaseTime - dipTime
	local cframe = CFrame.Angles(-0.7853981633974483, 0, 0)

	local function held(position, p3) -- 6 equivalent calls inferred from this helper
		return CFrame.new(position) * cframe * CFrame.Angles(0, 0, p3) * CFrame.new(0, -1.649999976158142, 0)
	end

	local function airborne(position, p3) -- 1 equivalent call inferred from this helper
		return CFrame.new(position) * cframe * CFrame.Angles(0, 0, p3) * CFrame.new(0, -1.95, 0)
	end

	local v6 = held(Vector3.new(1.1, 1.15, -1.1), -1.9198621771937625) -- inferred equivalent call
	local cframe2 = held(Vector3.new(1.2, 1.3, -1.3), -1.5707963267948966) -- inferred equivalent call
	local cframe3 = held(Vector3.new(1.1, 1.65, 0.75), -0.7853981633974483) -- inferred equivalent call
	local cframe4 = held(Vector3.new(0.9, 0.9, -2), -0.7853981633974483) -- inferred equivalent call
	local pointToWorldSpace = cframe3:PointToWorldSpace(Vector3.new(0, 1.95, 0))
	local pointToWorldSpace2 = cframe4:PointToWorldSpace(Vector3.new(0, 1.95, 0))
	local pointToWorldSpace3 = cframe2:PointToWorldSpace(Vector3.new(0, -0.7567, 0))
	local pointToWorldSpace4 = cframe4:PointToWorldSpace(Vector3.new(0, -0.7567, 0))
	local v7 = v3 and 0 or 1
	local v8 = 1
	local right, cframe5, left

	if v2 < dipTime then
		local v9 = smooth(v2 / dipTime) -- inferred equivalent call
		right = (Vector3.new(1.1, 1.15, -1.1)):Lerp(Vector3.new(1.2, 1.3, -1.3), v9)
		cframe5 = held(right, -1.9198621771937625 + 0.34906585039886595 * v9) -- inferred equivalent call
		left = v3 and (Vector3.new(-1.3, -0.6, -0.3)):Lerp(Vector3.new(-1.15, 1.25, 0.55), v9)
			or cframe5:PointToWorldSpace(Vector3.new(0, -0.7567, 0))
	elseif v2 < releaseTime then
		local v9 = (v2 - dipTime) / v5

		local lerped = (Vector3.new(1.2, 1.3, -1.3)):Lerp(Vector3.new(1.1, 1.65, 0.75), smooth(v9)) -- inferred equivalent call
		local x = lerped.X
		local v10 = lerped.Y + math.sin(3.141592653589793 * math.min(v9 / 0.8, 1)) ^ 2
		right = Vector3.new(x, v10, -1.2999999523162842 + 2.049999952316284 * smooth(v9 / 0.65)) -- inferred equivalent call
		cframe5 = held( -- inferred equivalent call
			right,
			-1.5707963267948966 + 0.7853981633974483 * v9 ^ (6.283185307179586 / toss.Flight * v5 / 0.7853981633974483)
		)

		if v3 then
			left = Vector3.new(-1.15, 1.25, 0.55)
		else
			left = pointToWorldSpace3:Lerp(Vector3.new(-1.15, 1.25, 0.55), smooth(v9 / 0.45)) -- inferred equivalent call
		end

		v7 = 0
	elseif v2 < v4 then
		local v9 = (v2 - releaseTime) / toss.Flight
		cframe5 = airborne( -- inferred equivalent call
			pointToWorldSpace:Lerp(pointToWorldSpace2, v9) + Vector3.new(0, 4 * toss.Height * v9 * (1 - v9), 0),
			-0.7853981633974483 + 6.283185307179586 * toss.Turns * v9
		)
		local v10 = smooth((v9 - 0.82) / 0.18) -- inferred equivalent call
		right = (Vector3.new(1.1, 1.65, 0.75) + Vector3.new(0, 0.15, 0) * smooth(v9 / 0.1)):Lerp( -- inferred equivalent call
			Vector3.new(0.9, 0.9, -2),
			v10
		)
		left = (Vector3.new(-1.15, 1.25, 0.55)):Lerp(pointToWorldSpace4, v10)
		v7 = 0
		v8 = 0
	elseif v2 < v4 + 0.22 then
		cframe5 = cframe4 + Vector3.new(0, -absorb(v2 - v4, 0.22, 0.12), 0) -- inferred equivalent call
		left = cframe5:PointToWorldSpace(Vector3.new(0, -0.7567, 0))
		right = cframe5:PointToWorldSpace(Vector3.new(0, 1.65, 0))
		v7 = 1
	else
		local v9 = smooth((v2 - v4 - 0.22) / 0.46) -- inferred equivalent call
		cframe5 = (cframe4 + Vector3.new(0, -0.12, 0)):Lerp(v6, v9)
		left = cframe5:PointToWorldSpace(Vector3.new(0, -0.7567, 0))
		right = cframe5:PointToWorldSpace(Vector3.new(0, 1.65, 0))

		if v3 then
			left = left:Lerp(Vector3.new(-1.3, -0.6, -0.3), v9)
			v7 = 1 - v9
		else
			v7 = 1
		end
	end

	return {
		Equipment = cframe5,
		Left = left,
		Right = right,
		LeftGrip = Vector3.new(0, -0.7567, 0),
		RightGrip = Vector3.new(0, 1.65, 0),
		LeftContact = v7 == nil and 1 or v7,
		RightContact = v8 == nil and 1 or v8
	}
end

local function rifleGrips(cframe, p, p2)
	return cframe:PointToWorldSpace((Vector3.new(0, p, 0))), cframe:PointToWorldSpace((Vector3.new(0, p2, 0)))
end

local function rifleFlatExchange(value)
	local v2 = (math.clamp)(value, 0, 1)
	local v3 = 0.25 - 0.6 * smooth(v2) -- inferred equivalent call

	local cframe = CFrame.new(v3, -0.65, -1.2) * CFrame.Angles(0, 0, -1.5707963267948966)

	local v4 = smooth(v2 * 2) -- inferred equivalent call
	local v5 = smooth(v2 * 2 - 1) -- inferred equivalent call
	local v6 = -1.45 + 0.30000000000000004 * v4
	local v7 = 0.55 + 1.3 * v5
	local pointToWorldSpace = cframe:PointToWorldSpace((Vector3.new(0, v6, 0)))
	local pointToWorldSpace2 = cframe:PointToWorldSpace((Vector3.new(0, v7, 0)))

	return sampleState(
		cframe,
		pointToWorldSpace + Vector3.new(0, 0, math.sin(3.141592653589793 * v4) * -0.12),
		pointToWorldSpace2 + Vector3.new(0, 0, math.sin(3.141592653589793 * v5) * -0.12),
		Vector3.new(0, v6, 0),
		Vector3.new(0, v7, 0),
		1 - math.sin(3.141592653589793 * v4),
		1 - math.sin(3.141592653589793 * v5)
	)
end

local function rifleDrop(p, p2)
	local v2 = -1.5707963267948966 + p * 6.283185307179586 * p2

	local v3 = p * 0.1
	local vector3 = Vector3.new(p * 0.95, -0.22, -1.2)

	local equipment = CFrame.new(vector3) * CFrame.Angles(0, 0, v2) * CFrame.new(0, -v3, 0)
	local left = p == 1 and Vector3.new(-1.3, -0.8, -0.3) or vector3
	local right = p == 1 and vector3 or Vector3.new(1.3, -0.8, -0.3)
	local vector3_2

	if p == -1 then
		vector3_2 = Vector3.new(0, v3, 0) or nil
	end

	local v4

	if p == 1 then
		v4 = Vector3.new(0, v3, 0) or nil
	end

	return sampleState(equipment, left, right, vector3_2, v4, p == -1 and 1 or 0, p == 1 and 1 or 0)
end

local function rifleSpinExchange(p)
	local v2 = p % 2.8
	local cframe = frame(0, 0.55, -1.2, -90 + 360 * v2 / 1.4) -- inferred equivalent call
	local v3, v4

	if v2 < 1.16 then
		v3 = 0
		v4 = 1
	elseif v2 < 1.4 then
		local v5 = (v2 - 1.16) / 0.24
		v3 = smooth(v5 * 2) -- inferred equivalent call
		v4 = 1 - smooth(v5 * 2 - 1) -- inferred equivalent call
	elseif v2 < 2.56 then
		v3 = 1
		v4 = 0
	else
		local v5 = (v2 - 2.56) / 0.24
		v3 = 1 - smooth(v5 * 2 - 1) -- inferred equivalent call
		v4 = smooth(v5 * 2) -- inferred equivalent call
	end

	local pointToWorldSpace = cframe:PointToWorldSpace(Vector3.new(0, -0.32, 0))
	local pointToWorldSpace2 = cframe:PointToWorldSpace(Vector3.new(0, 0.32, 0))
	return {
		Equipment = cframe,
		Left = (Vector3.new(-1.3, -0.8, -0.3)):Lerp(pointToWorldSpace, v3),
		Right = (Vector3.new(1.3, -0.8, -0.3)):Lerp(pointToWorldSpace2, v4),
		LeftGrip = Vector3.new(0, -0.32, 0),
		RightGrip = Vector3.new(0, 0.32, 0),
		LeftContact = v3 == nil and 1 or v3,
		RightContact = v4 == nil and 1 or v4
	}
end

local function rifleBasic(p, p2, p3)
	local v2 = p3 and math.max(0, p2) or 0

	if p == "DropSpin" or p == "LeftDropSpin" then
		return rifleDrop(p == "DropSpin" and 1 or -1, v2 % 1.4 / 1.4)
	end

	if p == "Spin" then
		return rifleSpinExchange(v2)
	end

	if p == "RightFlat" or p == "LeftFlat" then
		return rifleFlatExchange(p == "LeftFlat" and 1 or 0)
	end

	if p == "FlatExchange" then
		local v3, v4

		if v2 < 1.4 then
			v3 = smooth((v2 - 0.2) / 0.9) -- inferred equivalent call

			if not v3 then
				v4 = math.clamp((v2 - 1.4) / 0.9, 0, 1)
				v3 = 1 - v4 * v4 * (3 - 2 * v4)
			end
		else
			v4 = math.clamp((v2 - 1.4) / 0.9, 0, 1)
			v3 = 1 - v4 * v4 * (3 - 2 * v4)
		end

		return rifleFlatExchange(v3)
	else
		local v3 = 1
		local v4 = 1
		local cframe, left, right

		if p == "RightShoulder" or p == "LeftShoulder" then
			local v5 = p == "RightShoulder" and 1 or -1
			local v6 = v5 * 1.15
			cframe = CFrame.new(v6, 0.1, -1.2) * CFrame.Angles(0, 0, 3.141592653589793)

			local pointToWorldSpace = cframe:PointToWorldSpace(Vector3.new(0, 0.55, 0))
			left = v5 == 1 and Vector3.new(-1.3, -0.8, -0.3) or pointToWorldSpace
			right = v5 == 1 and pointToWorldSpace or Vector3.new(1.3, -0.8, -0.3)
			v3 = v5 == 1 and 0 or 1
			v4 = v5 == 1 and 1 or 0
		elseif p == "PortArms" then
			cframe = CFrame.new(0, -0.1, -1.2) * CFrame.Angles(0, 0, -2.356194490192345)

			left = cframe:PointToWorldSpace(Vector3.new(0, -1.1, 0))
			right = cframe:PointToWorldSpace(Vector3.new(0, 0.9, 0))
		else
			cframe = CFrame.new(0, -0.65, -1.2) * CFrame.Angles(0, 0, -1.3089969389957472)

			left = cframe:PointToWorldSpace(Vector3.new(0, -1.1, 0))
			right = cframe:PointToWorldSpace(Vector3.new(0, 0.8, 0))
		end

		return {
			Equipment = cframe,
			Left = left,
			Right = right,
			LeftGrip = cframe:PointToObjectSpace(left),
			RightGrip = cframe:PointToObjectSpace(right),
			LeftContact = v3 == nil and 1 or v3,
			RightContact = v4 == nil and 1 or v4
		}
	end
end

local function rifleToss(toss, p, p2)
	local v2 = p2 and math.max(0, p) or 0
	local dipTime = toss.DipTime or 0.32
	local releaseTime = toss.ReleaseTime or 0.72
	local v3 = releaseTime + toss.Flight
	local v4 = rifleFlatExchange(1)

	local v5 = math.rad(toss.Turns == 1 and -75 or -45)
	local function locked(p3) -- 1 equivalent call inferred from this helper
		return CFrame.new(v4.Left) * CFrame.Angles(0, 0, p3) * CFrame.new(0, 1.15, 0)
	end

	local v6 = math.rad(-115 - 5 * (toss.Turns - 1))

	local v7 = releaseTime - dipTime

	local v8 = -6.283185307179586 * toss.Turns - 1.5707963267948966
	local vector3 = Vector3.new(v4.Left.X, 0.85 + 0.12 * (toss.Turns - 1), -1.2)
	local position = (CFrame.new(vector3) * CFrame.Angles(0, 0, -6.283185307179586) * CFrame.new(0, 1.15, 0)).Position
	local function hermite(p3, p4, p5, p6, p7, p8)
		return (2 * p7 ^ 3 - 3 * p7 ^ 2 + 1) * p3 + (p7 ^ 3 - 2 * p7 ^ 2 + p7) * p8 * p5 + (-2 * p7 ^ 3 + 3 * p7 ^ 2) * p4 + (p7 ^ 3 - p7 ^ 2) * p8 * p6
	end

	local v9 = (v6 - v5) * 1.6 / (v7 * 0.28)
	local function lifting(p3)
		local v10

		if p3 <= 0.28 then
			v10 = hermite(v5, v6, 0, v9, p3 / 0.28, v7 * 0.28)
		else
			v10 = hermite(v6, -6.283185307179586, v9, v8 / toss.Flight, (p3 - 0.28) / 0.72, v7 * 0.72)
		end

		local lerped = v4.Left:Lerp(vector3, smooth(p3 / 0.32)) -- inferred equivalent call
		return CFrame.new(lerped) * CFrame.Angles(0, 0, v10) * CFrame.new(0, 1.15, 0)
	end

	local function grips(cframe, p3, p4)
		return cframe:PointToWorldSpace(p3), cframe:PointToWorldSpace(p4)
	end

	local cframe = CFrame.new(Vector3.new(0.45, -0.43, -1.2)) * CFrame.Angles(0, 0, -1.5707963267948966)
	local pointToWorldSpace = lifting(0.28):PointToWorldSpace(Vector3.new(0, 1.85, 0))
	local v10 = vector3 + Vector3.new(0, 0.18, 0.04)
	local pointToWorldSpace2 = cframe:PointToWorldSpace(Vector3.new(-0.04, -1.85, 0))
	local pointToWorldSpace3 = cframe:PointToWorldSpace(Vector3.new(0.28, 0.95, 0))

	local v11 = CFrame.new(Vector3.new(0.45, -0.55, -1.2)) * CFrame.Angles(0, 0, -1.5707963267948966)

	local v12 = Vector3.new(0, -1.15, 0)
	local v13 = Vector3.new(0, 1.85, 0)
	local v14 = 1
	local v15 = 1
	local cframe2, v16, v17

	if v2 < dipTime then
		cframe2 = locked(-1.5707963267948966 + (v5 + 1.5707963267948966) * smooth(v2 / dipTime)) -- inferred equivalent call
		v16 = cframe2:PointToWorldSpace(v12)
		v17 = cframe2:PointToWorldSpace(v13)
	elseif v2 < releaseTime then
		local v18 = (v2 - dipTime) / (releaseTime - dipTime)
		cframe2 = lifting(v18)
		v16 = cframe2:PointToWorldSpace(v12)
		v17 = cframe2:PointToWorldSpace(v13)

		if v18 > 0.28 then
			v17 = pointToWorldSpace:Lerp(Vector3.new(1.3, -0.8, -0.3), smooth((v18 - 0.28) / 0.72)) -- inferred equivalent call
			v15 = 0
		end
	elseif v2 < v3 then
		local v18 = (v2 - releaseTime) / toss.Flight
		local v19 = position:Lerp(Vector3.new(0.45, -0.43, -1.2), v18) + Vector3.new(0, 4 * toss.Height * v18 * (1 - v18), 0)
		cframe2 = CFrame.new(v19) * CFrame.Angles(0, 0, -6.283185307179586 + v8 * v18)
		local v20 = smooth((v18 - 0.82) / 0.18) -- inferred equivalent call
		v16 = vector3:Lerp(v10, smooth(v18 / 0.12)):Lerp(pointToWorldSpace2, v20) -- inferred equivalent call
		v17 = (Vector3.new(1.3, -0.8, -0.3)):Lerp(pointToWorldSpace3, v20)
		v12 = (Vector3.new(0, -1.15, 0)):Lerp(Vector3.new(-0.04, -1.85, 0), smooth(v18 / 0.5)) -- inferred equivalent call
		v13 = (Vector3.new(0, 1.85, 0)):Lerp(Vector3.new(0.28, 0.95, 0), smooth(v18 / 0.5)) -- inferred equivalent call
		v14 = 0
		v15 = 0
	elseif v2 < v3 + 0.3 then
		cframe2 = CFrame.new(Vector3.new(0.45, -0.43, -1.2) + Vector3.new(0, -absorb(v2 - v3, 0.18, 0.12), 0)) * CFrame.Angles(0, 0, -1.5707963267948966) -- inferred equivalent call
		v12 = Vector3.new(-0.04, -1.85, 0)
		v13 = Vector3.new(0.28, 0.95, 0)
		v16 = cframe2:PointToWorldSpace(v12)
		v17 = cframe2:PointToWorldSpace(v13)
	else
		local v18 = math.clamp((v2 - v3 - 0.3) / 0.38, 0, 1)
		cframe2 = v11:Lerp(v4.Equipment, smooth(v18)) -- inferred equivalent call
		local v19 = smooth(v18 * 2) -- inferred equivalent call
		local v20 = smooth(v18 * 2 - 1) -- inferred equivalent call
		v13 = (Vector3.new(0.28, 0.95, 0)):Lerp(Vector3.new(0, 1.85, 0), v19)
		v12 = (Vector3.new(-0.04, -1.85, 0)):Lerp(Vector3.new(0, -1.15, 0), v20)
		local pointToWorldSpace4 = cframe2:PointToWorldSpace(v12)
		local pointToWorldSpace5 = cframe2:PointToWorldSpace(v13)

		local v21 = math.sin(3.141592653589793 * v20) ^ 2
		local v22 = math.sin(3.141592653589793 * v19) ^ 2
		v16 = pointToWorldSpace4 + Vector3.new(0, 0, v21 * -0.08)
		v17 = pointToWorldSpace5 + Vector3.new(0, 0, v22 * -0.08)
		v14 = 1 - v21
		v15 = 1 - v22
	end

	return sampleState(cframe2, v16, v17, v12, v13, v14, v15)
end

local function saberAt(position, p, p2) -- 8 equivalent calls inferred from this helper
	return CFrame.new(position) * CFrame.Angles(0, 0, p2) * CFrame.new(0, -p, 0)
end

local function saberContacts(cframe, p) -- 1 equivalent call inferred from this helper
	local position = cframe.Position
	local v2 = cframe:PointToWorldSpace(Vector3.new(0, 2.1, 0))
	local v3 = p and v2 or position
	v2 = p and position or v2
	return v3, v2
end

local function saberCurve(p, p2, p3, p4, p5) -- 3 equivalent calls inferred from this helper
	return 0.5 * (2 * p2 + (-p + p3) * p5 + (2 * p - 5 * p2 + 4 * p3 - p4) * p5 * p5 + (-p + 3 * p2 - 3 * p3 + p4) * p5 * p5 * p5)
end

local v2 = {
	{ 0, Vector3.new(1.05, -0.55, -1.2), 2.1, -90 },
	{ 0.16, Vector3.new(0.7, 0.55, -1.2), 1.7, -50 },
	{ 0.28, Vector3.new(0.85, 0.15, -1.3), 1.35, -125 },
	{ 0.48, Vector3.new(1.35, 0.35, -1.3), 1.35, -230 },
	{ 0.65, Vector3.new(0.85, 1.45, -1.3), 1.35, -320 },
	{ 0.82, Vector3.new(0.8, 0.25, -1.25), 1.35, -400 },
	{ 1, Vector3.new(1.05, -0.55, -1.2), 2.1, -450 }
}

local function saberTrackAt(p)
	for i = 1, #v2 - 1 do
		local v3 = v2[i]
		local v4 = v2[i + 1]

		if p <= v4[1] then
			local v5 = v2[math.max(1, i - 1)]
			local v6 = v2[math.min(#v2, i + 2)]
			local v7 = math.clamp((p - v3[1]) / (v4[1] - v3[1]), 0, 1)
			return
				saberCurve(v5[2], v3[2], v4[2], v6[2], v7), -- inferred equivalent call
				saberCurve(v5[3], v3[3], v4[3], v6[3], v7), -- inferred equivalent call
				(math.rad(saberCurve(v5[4], v3[4], v4[4], v6[4], v7))) -- inferred equivalent call
		end
	end
end

local function saberBasic(p, p2, p3)
	local v3 = p3 and math.max(0, p2) or 0

	local v4 = 1
	local v5 = 1
	local cframe, right, left

	if p == "RightFlat" or p == "LeftFlat" or p == "Presentation" then
		local v6 = p == "LeftFlat"
		local v7 = p == "Presentation" and 0.8 or -0.55
		cframe = CFrame.new(v6 and 1.05 or -1.05, v7, -1.2) * CFrame.Angles(0, 0, (math.rad(v6 and 90 or -90)))
		left, right = saberContacts(cframe, v6) -- inferred equivalent call
		return {
			Equipment = cframe,
			Left = left,
			Right = right,
			LeftGrip = cframe:PointToObjectSpace(left),
			RightGrip = cframe:PointToObjectSpace(right),
			LeftContact = v4 == nil and 1 or v4,
			RightContact = v5 == nil and 1 or v5
		}
	elseif p == "RightShoulder" or p == "LeftShoulder" then
		local v6 = p == "RightShoulder" and 1 or -1
		local v7 = v6 * 0.95
		cframe = CFrame.new(v7, -0.45, -1.2) * CFrame.Angles(0, 0, 0)

		left = v6 == 1 and Vector3.new(-1.3, -0.8, -0.3) or cframe.Position
		right = v6 == 1 and cframe.Position or Vector3.new(1.3, -0.8, -0.3)
		v4 = v6 == 1 and 0 or 1
		v5 = v6 == 1 and 1 or 0
		return {
			Equipment = cframe,
			Left = left,
			Right = right,
			LeftGrip = cframe:PointToObjectSpace(left),
			RightGrip = cframe:PointToObjectSpace(right),
			LeftContact = v4 == nil and 1 or v4,
			RightContact = v5 == nil and 1 or v5
		}
	elseif p == "DropSpin" or p == "LeftDropSpin" then
		local v6 = p == "DropSpin" and 1 or -1
		local v7 = v3 % 1.4 / 1.4
		local v8 = v6 * (6.283185307179586 * v7 - math.sin(6.283185307179586 * v7) * 0.08)
		local vector3 = Vector3.new(
			v6 * (math.sin(6.283185307179586 * v7) * 0.035 + 0.95),
			math.sin(6.283185307179586 * v7) * 0.055 + -0.22,
			-1.25
		)
		local v9 = smooth((v7 - 0.16) / 0.09) * (1 - smooth((v7 - 0.72) / 0.14)) -- inferred equivalent call
		local equipment = saberAt( -- inferred equivalent call
			vector3 + Vector3.new(0, math.sin(3.141592653589793 * math.clamp((v7 - 0.16) / 0.7, 0, 1)) ^ 2 * 0.08, 0),
			1.35,
			v8
		)
		local left2 = v6 == 1 and Vector3.new(-1.3, -0.8, -0.3) or vector3
		local right2 = v6 == 1 and vector3 or Vector3.new(1.3, -0.8, -0.3)
		local v10 = v6 == 1 and 0 or 1 - v9
		local v11 = v6 == 1 and 1 - v9 or 0
		return sampleState(
			equipment,
			left2,
			right2,
			v6 == -1 and Vector3.new(0, 1.35, 0) or nil,
			v6 == 1 and Vector3.new(0, 1.35, 0) or nil,
			v10,
			v11
		)
	elseif p == "Whips" then
		local v6 = -0.7853981633974483 + 6.283185307179586 * (v3 % 0.75 / 0.75)
		local v7 = (1 - math.cos(v6)) / 2

		local vector3 = Vector3.new(
			math.cos(v6) * 0.08 + 2.55,
			v7 * 0.78 * v7 + 0.35 + math.sin(2 * v6) * 0.04,
			math.sin(v6) * 0.035 + -1.28
		)
		local left2 = Vector3.new(-1.3, -0.8, -0.3)
		local cframe2 = saberAt(vector3, 0, v6) * CFrame.Angles(0, math.sin(v6) * 0.12217304763960307, 0) -- inferred equivalent call
		return {
			Equipment = cframe2,
			Left = left2,
			Right = vector3,
			LeftGrip = cframe2:PointToObjectSpace(left2),
			RightGrip = Vector3.new(0, 0, 0),
			LeftContact = 0,
			RightContact = 1
		}
	elseif p == "Spin" then
		local v6 = 6.283185307179586 * (v3 % 2 / 2)

		right = Vector3.new(math.sin(v6) * 0.12 + 1.05, (1 - math.cos(v6)) * 0.14 + 1.04, -1.25)

		cframe = saberAt(right, 0, -v6 + math.sin(v6) * 0.12) -- inferred equivalent call
		left = Vector3.new(-1.3, -0.8, -0.3)
		v4 = 0
		return {
			Equipment = cframe,
			Left = left,
			Right = right,
			LeftGrip = cframe:PointToObjectSpace(left),
			RightGrip = cframe:PointToObjectSpace(right),
			LeftContact = v4 == nil and 1 or v4,
			RightContact = v5 == nil and 1 or v5
		}
	elseif p == "Sweep" then
		local v6 = smooth(v3 / 2.6) -- inferred equivalent call
		local right2, v7, v8 = saberTrackAt(v6)
		local cframe2 = saberAt(right2, v7, v8) -- inferred equivalent call
		local v9 = 1 - smooth((v6 - 0.12) / 0.12) + smooth((v6 - 0.82) / 0.18) -- inferred equivalent call
		return {
			Equipment = cframe2,
			Left = (Vector3.new(-1.3, -0.8, -0.3)):Lerp(cframe2.Position, v9),
			Right = right2,
			LeftGrip = Vector3.new(0, 0, 0),
			RightGrip = Vector3.new(0, v7, 0) or cframe2:PointToObjectSpace(right2),
			LeftContact = v9 == nil and 1 or v9,
			RightContact = 1
		}
	else
		cframe = CFrame.new(1, -0.65, -1.2) * CFrame.Angles(0, 0, -0.3490658503988659)

		right = cframe.Position
		left = Vector3.new(-1.3, -0.8, -0.3)
		v4 = 0
		return {
			Equipment = cframe,
			Left = left,
			Right = right,
			LeftGrip = cframe:PointToObjectSpace(left),
			RightGrip = cframe:PointToObjectSpace(right),
			LeftContact = v4 == nil and 1 or v4,
			RightContact = v5 == nil and 1 or v5
		}
	end
end

local function saberBladeToss(data, p)
	local v3 = 0.72
	local v4 = 0.72 + data.Flight
	local v5 = CFrame.new(Vector3.new(0.65, -0.45, -1.25)) * CFrame.Angles(0, 0, -2.530727415391778) * CFrame.new(0, -2.1, 0)
	local cframe = CFrame.new(Vector3.new(0.95, 0.55, -1.3)) * CFrame.Angles(0, 0, 3.141592653589793) * CFrame.new(0, -2.1, 0)
	local cframe2 = CFrame.new(Vector3.new(0.9, -0.12, -1.3)) * CFrame.Angles(0, 0, 3.141592653589793) * CFrame.new(0, -1.35, 0)

	local v6 = 6.283185307179586 * data.Turns
	local pointToWorldSpace = cframe:PointToWorldSpace(Vector3.new(0, 1.65, 0))
	local pointToWorldSpace2 = cframe2:PointToWorldSpace(Vector3.new(0, 1.65, 0))
	local function airborne(position, p2) -- 3 equivalent calls inferred from this helper
		return CFrame.new(position) * CFrame.Angles(0, 0, p2) * CFrame.new(0, -1.65, 0)
	end

	local v7 = 1
	local v8 = 1
	local v9 = Vector3.new(0, 2.1, 0)
	local right, cframe3, left

	if p < 0.32 then
		local v10 = smooth(p / 0.32) -- inferred equivalent call
		right = (Vector3.new(0.65, -0.45, -1.25)):Lerp(Vector3.new(0.75, -0.6, -1.3), v10)
		local v11 = -2.530727415391778 + -0.17453292519943275 * v10
		cframe3 = CFrame.new(right) * CFrame.Angles(0, 0, v11) * CFrame.new(0, -2.1, 0)

		left = cframe3.Position
	elseif p < v3 then
		local v10 = (p - 0.32) / 0.4

		right = (Vector3.new(0.75, -0.6, -1.3)):Lerp(Vector3.new(0.95, 0.55, -1.3), smooth(v10)) + Vector3.new( -- inferred equivalent call
			math.sin(3.141592653589793 * v10) * -0.16,
			math.sin(3.141592653589793 * v10) * -0.22,
			0
		)
		local v11 = -2.705260340591211 + 5.846852994181004 * v10 ^ 1.6
		cframe3 = CFrame.new(right) * CFrame.Angles(0, 0, v11) * CFrame.new(0, -2.1, 0)
		v7 = 1 - smooth(v10 / 0.42) -- inferred equivalent call
		left = (Vector3.new(-1.3, -0.8, -0.3)):Lerp(cframe3.Position, v7)
	elseif p < v4 then
		local v10 = (p - 0.72) / data.Flight
		cframe3 = airborne( -- inferred equivalent call
			pointToWorldSpace:Lerp(pointToWorldSpace2, v10) + Vector3.new(0, 4 * data.Height * v10 * (1 - v10), 0),
			3.141592653589793 + v6 * v10
		)

		right = (Vector3.new(0.95, 0.55, -1.3)):Lerp(Vector3.new(0.99, 0.69, -1.3), smooth(v10 / 0.13)):Lerp( -- inferred equivalent call
			Vector3.new(0.9, -0.12, -1.3),
			smooth((v10 - 0.82) / 0.18) -- inferred equivalent call
		)
		v9 = (Vector3.new(0, 2.1, 0)):Lerp(Vector3.new(0, 1.35, 0), smooth(v10 / 0.4)) -- inferred equivalent call
		left = Vector3.new(-1.3, -0.8, -0.3)
		v7 = 0
		v8 = 0
	elseif p < v4 + 0.2 then
		local v10 = absorb(p - v4, 0.2, 1) -- inferred equivalent call
		cframe3 = airborne( -- inferred equivalent call
			pointToWorldSpace2 + Vector3.new(0, -0.14 * v10, 0),
			3.141592653589793 + 0.05235987755982989 * v10
		)
		v9 = Vector3.new(0, 1.35, 0)
		right = cframe3:PointToWorldSpace(v9)
		left = Vector3.new(-1.3, -0.8, -0.3)
		v7 = 0
	else
		local v10 = smooth((p - v4 - 0.2) / 0.48) -- inferred equivalent call
		cframe3 = airborne(pointToWorldSpace2 + Vector3.new(0, -0.14, 0), 3.193952531149623):Lerp(v5, v10) -- inferred equivalent call
		v9 = (Vector3.new(0, 1.35, 0)):Lerp(Vector3.new(0, 2.1, 0), v10)
		right = cframe3:PointToWorldSpace(v9)
		v7 = smooth((v10 - 0.35) / 0.65) -- inferred equivalent call
		left = (Vector3.new(-1.3, -0.8, -0.3)):Lerp(cframe3.Position, v7)
	end

	return {
		Equipment = cframe3,
		Left = left,
		Right = right,
		LeftGrip = Vector3.new(0, 0, 0),
		RightGrip = v9 or cframe3:PointToObjectSpace(right),
		LeftContact = v7 == nil and 1 or v7,
		RightContact = v8 == nil and 1 or v8
	}
end

local function saberToss(toss, p, p2)
	local v3 = p2 and math.max(0, p) or 0

	if toss.Style == "Blade" then
		return saberBladeToss(toss, v3)
	end

	local v4 = 0.72 + toss.Flight
	local v5 = 1
	local v6 = 1
	local cframe = CFrame.new(-1.05, -0.55, -1.2) * CFrame.Angles(0, 0, -1.5707963267948966)

	local position = cframe.Position
	local pointToWorldSpace = cframe:PointToWorldSpace(Vector3.new(0, 2.1, 0))
	local v7 = {
		Equipment = cframe,
		Left = position,
		Right = pointToWorldSpace,
		LeftGrip = cframe:PointToObjectSpace(position),
		RightGrip = cframe:PointToObjectSpace(pointToWorldSpace),
		LeftContact = v5 == nil and 1 or v5,
		RightContact = v6 == nil and 1 or v6
	}

	local left = v7.Left

	local v8 = math.rad(toss.Turns == 1 and -90 or -40)

	local v9 = (-1.7453292519943295 - v8) * 1.6 / 0.112

	local v10 = -6.283185307179586 * toss.Turns - 1.5707963267948966
	local vector3 = Vector3.new(left.X, 0.9 + 0.16 * (toss.Turns - 1), -1.2)

	local pointToWorldSpace2 = saberAt(vector3, 0, -6.283185307179586):PointToWorldSpace(Vector3.new(0, 1.65, 0)) -- inferred equivalent call
	local v11 = v7.Equipment:PointToWorldSpace(Vector3.new(0, 1.65, 0)) + Vector3.new(0, 0.12, 0)
	local function at(position2, p3) -- 4 equivalent calls inferred from this helper
		return CFrame.new(position2) * CFrame.Angles(0, 0, p3) * CFrame.new(0, -1.65, 0)
	end

	local function hermite(p3, p4, p5, p6, p7, p8)
		return (2 * p7 ^ 3 - 3 * p7 ^ 2 + 1) * p3 + (p7 ^ 3 - 2 * p7 ^ 2 + p7) * p8 * p5 + (-2 * p7 ^ 3 + 3 * p7 ^ 2) * p4 + (p7 ^ 3 - p7 ^ 2) * p8 * p6
	end

	local function lifting(p3)
		local v12

		if p3 <= 0.28 then
			v12 = hermite(v8, -1.7453292519943295, 0, v9, p3 / 0.28, 0.112)
		else
			v12 = hermite(-1.7453292519943295, -6.283185307179586, v9, v10 / toss.Flight, (p3 - 0.28) / 0.72, 0.288)
		end

		return saberAt(left:Lerp(vector3, smooth((p3 - 0.26) / 0.17)), 0, v12) -- inferred equivalent call
	end

	local v12 = 0 * v8 + 0 + -1.7453292519943295 + 0 * v9

	local pointToWorldSpace3 = saberAt(left:Lerp(vector3, smooth(0.11764705882352951)), 0, v12):PointToWorldSpace(Vector3.new(0, 2.1, 0)) -- inferred equivalent call
	local cframe2 = at(v11, -1.5707963267948966) -- inferred equivalent call
	local position2 = cframe2.Position
	local pointToWorldSpace4 = cframe2:PointToWorldSpace(Vector3.new(0, 2.1, 0))

	local v13 = 1
	local v14 = 1
	local cframe3, left2, right

	if v3 < 0.32 then
		cframe3 = saberAt(left, 0, -1.5707963267948966 + (v8 + 1.5707963267948966) * smooth(v3 / 0.32)) -- inferred equivalent call
		left2 = cframe3.Position
		right = cframe3:PointToWorldSpace(Vector3.new(0, 2.1, 0))
	elseif v3 < 0.72 then
		local v15 = (v3 - 0.32) / 0.39999999999999997
		cframe3 = lifting(v15)
		left2 = cframe3.Position
		right = cframe3:PointToWorldSpace(Vector3.new(0, 2.1, 0))

		if v15 > 0.28 then
			right = pointToWorldSpace3:Lerp(Vector3.new(1.3, -0.8, -0.3), smooth((v15 - 0.28) / 0.72)) -- inferred equivalent call
			v14 = 0
		end
	elseif v3 < v4 then
		local v15 = (v3 - 0.72) / toss.Flight
		cframe3 = at( -- inferred equivalent call
			pointToWorldSpace2:Lerp(v11, v15) + Vector3.new(0, 4 * toss.Height * v15 * (1 - v15), 0),
			-6.283185307179586 + v10 * v15
		)

		left2 = vector3:Lerp(vector3 + Vector3.new(0, 0.14, 0.04), smooth(v15 / 0.13)):Lerp( -- inferred equivalent call
			position2,
			smooth((v15 - 0.82) / 0.18) -- inferred equivalent call
		)
		right = (Vector3.new(1.3, -0.8, -0.3)):Lerp(pointToWorldSpace4, smooth((v15 - 0.82) / 0.18)) -- inferred equivalent call
		v13 = 0
		v14 = 0
	else
		if v3 < v4 + 0.2 then
			local v15 = absorb(v3 - v4, 0.2, 1) -- inferred equivalent call
			cframe3 = at(v11 + Vector3.new(0, -0.2 * v15, 0), -1.5707963267948966 + -0.13962634015954636 * v15) -- inferred equivalent call
		else
			local v15 = at(v11 + Vector3.new(0, -0.2, 0), -1.710422666954443) -- inferred equivalent call
			cframe3 = v15:Lerp(v7.Equipment, smooth((v3 - v4 - 0.2) / 0.48)) -- inferred equivalent call
		end

		left2 = cframe3.Position
		right = cframe3:PointToWorldSpace(Vector3.new(0, 2.1, 0))
	end

	return {
		Equipment = cframe3,
		Left = left2,
		Right = right,
		LeftGrip = Vector3.new(0, 0, 0),
		RightGrip = Vector3.new(0, 2.1, 0),
		LeftContact = v13 == nil and 1 or v13,
		RightContact = v14 == nil and 1 or v14
	}
end

local function equipmentSample(p, p2, p3, p4)
	if p.Type == "Saber" then
		for _, v3 in p.Moves or {} do
			if v3.Id == p2 and v3.Toss then
				return saberToss(v3.Toss, p3, p4)
			end
		end

		return saberBasic(p2, p3, p4)
	elseif p.Type == "Rifle" then
		for _, v3 in p.Moves or {} do
			if v3.Id == p2 and v3.Toss then
				return rifleToss(v3.Toss, p3, p4)
			end
		end

		return rifleBasic(p2, p3, p4)
	else
		if p.Type == "Flag" then
			for _, v3 in p.Moves or {} do
				if v3.Id == p2 and v3.Toss then
					if v3.Toss.Style == "Standard45" or v3.Toss.Style == "OneHanded45" then
						return flag45Toss(v3.Toss, p3, p4)
					end

					return flagToss(v3.Toss, p3, p4)
				end
			end
		end

		if p.Type == "Flag" and v[p2] then
			return flagBasic(p2, p3, p4)
		end

		if p.Type == "Flag" and p2 == "Spin" then
			return flagPoleSpin(p3, p4)
		end

		local v3 = hold(p, p2)

		local left = nil
		local right = nil
		local v4 = math.max(0, p3)
		local cframe

		if p4 and p2 == "Sweep" then
			local v5 = math.clamp(v4 / 2.4, 0, 1)
			local v6 = math.sin(3.141592653589793 * smooth(v5)) -- inferred equivalent call
			local v7 = math.sin(6.283185307179586 * smooth(v5)) -- inferred equivalent call
			cframe = CFrame.new(v7 * 0.1, v6 * 0.25, v6 * -0.1) * v3 * CFrame.Angles(
				0,
				v7 * 0.05235987755982989,
				v7 * 0.7853981633974483
			)
		elseif p4 and p2 == "Spin" then
			local v5 = v4 % 1.6 / 1.6
			local cframe2 = CFrame.new(0, p.Type == "Flag" and ("Spin" == "Spin" or "Spin" == "Toss") and 2.1 or 0, 0)
			cframe = v3 * cframe2 * CFrame.Angles(0, 0, -6.283185307179586 * v5) * cframe2:Inverse()

			right = (v3 * cframe2).Position
			left = Vector3.new(-1.3, -0.9, -0.6)
		elseif p4 and p2 == "Toss" then
			if v4 < 0.35 then
				cframe = v3 + Vector3.new(0, -0.4 * smooth(v4 / 0.35), 0) -- inferred equivalent call
			elseif v4 < 0.6 then
				cframe = v3 + Vector3.new(0, -0.4 + 1.15 * smooth((v4 - 0.35) / 0.25), 0) -- inferred equivalent call
			elseif v4 < 1.65 then
				local v5 = (v4 - 0.6) / 1.05
				local cframe2 = CFrame.new(
					0,
					p.Type == "Saber" and 1.65 or p.Type == "Flag" and ("Toss" == "Spin" or "Toss" == "Toss") and 2.1 or 0,
					0
				)
				cframe = (v3 + Vector3.new(0, v5 * 13.6 * (1 - v5) + 0.75, 0)) * cframe2 * CFrame.Angles(0, 0, -6.283185307179586 * v5) * cframe2:Inverse()
				local v6, v7 = contacts(p, v3 + Vector3.new(0, 0.75, 0), "Toss")
				local v8 = math.sin(3.141592653589793 * v5)
				left = v6 + Vector3.new(v8 * -0.25, v8 * -0.35, 0)
				right = v7 + Vector3.new(v8 * 0.25, v8 * -0.35, 0)
			elseif v4 < 1.9 then
				cframe = v3 + Vector3.new(0, 0.75 - 1 * smooth((v4 - 1.65) / 0.25), 0) -- inferred equivalent call
			else
				cframe = v3 + Vector3.new(0, -0.25 * (1 - smooth((v4 - 1.9) / 0.5)), 0) -- inferred equivalent call
			end
		else
			cframe = v3
		end

		if not left then
			left, right = contacts(p, cframe, p2)
		end

		if p4 then
			if p2 == "Toss" and v4 >= 0.6 then
				p4 = v4 < 1.65
			else
				p4 = false
			end
		end

		local v5 = p4 and 0 or 1
		local v6 = p4 and 0 or 1
		return {
			Equipment = cframe,
			Left = left,
			Right = right,
			LeftGrip = cframe:PointToObjectSpace(left),
			RightGrip = cframe:PointToObjectSpace(right),
			LeftContact = v5 == nil and 1 or v5,
			RightContact = v6 == nil and 1 or v6
		}
	end
end

local function bodySample(p, p2, p3, p4)
	local torso = CFrame.identity
	local head = CFrame.identity

	if not p4 then
		return { Torso = torso, Head = head }
	end

	local v3 = nil

	for _, v4 in p.Moves or {} do
		if v4.Id == p2 then
			v3 = v4
			break
		end
	end

	if not v3 or v3.Kind == "Pose" then
		return { Torso = torso, Head = head }
	end

	local v4 = math.max(0, p3)

	if v3.Toss then
		local dipTime = v3.Toss.DipTime or 0.32
		local releaseTime = v3.Toss.ReleaseTime or 0.72
		local v5 = releaseTime + v3.Toss.Flight
		local v6 = 0

		if v4 < dipTime then
			v6 = smooth(v4 / dipTime) -- inferred equivalent call
		elseif v4 < releaseTime then
			v6 = 1 - smooth((v4 - dipTime) / (releaseTime - dipTime)) -- inferred equivalent call
		elseif v4 < v5 then
			local v7 = (v4 - releaseTime) / v3.Toss.Flight
			local v8 = math.sin(3.141592653589793 * v7) ^ 2
			head = CFrame.Angles(v8 * 0.3490658503988659, 0, 0)
		elseif v4 < v5 + 0.34 then
			v6 = math.sin(3.141592653589793 * (v4 - v5) / 0.34) ^ 2 * 0.8
		end

		local v7 = p.Type == "Flag" and 0.045 or 0.07
		torso = CFrame.new(0, -v7 * v6, 0) * CFrame.Angles(v6 * -0.061086523819801536, 0, 0)
	elseif p2 == "Sweep" then
		local v5 = math.sin(6.283185307179586 * smooth(math.clamp(v4 / v3.Duration, 0, 1))) -- inferred equivalent call
		torso = CFrame.Angles(0, v5 * 0.08726646259971647, 0)
		head = CFrame.Angles(0, v5 * -0.03490658503988659, 0)
	end

	return { Torso = torso, Head = head }
end

local Motion = {}

function Motion.Sample(p, p2, p3, p4)
	local v3 = equipmentSample(p, p2, p3, p4)
	v3.Body = bodySample(p, p2, p3, p4)
	return v3
end

function Motion.Blend(data, data2, value)
	value = math.clamp(value, 0, 1)
	local cframe = data.Equipment:Lerp(data2.Equipment, value)

	local upVector = data.Equipment.UpVector
	local upVector2 = data2.Equipment.UpVector

	if
		math.abs(upVector.Y) < 0.01
		and math.abs(upVector2.Y) < 0.01
		and upVector:Dot(upVector2) < -0.9999
		and data.Equipment.LookVector:Dot(data2.Equipment.LookVector) > 0.9999
		and math.abs(data.Equipment.LookVector.Y) < 0.25
		and (data.LeftContact or 0) == 1
		and (data.RightContact or 0) == 1
		and (data2.LeftContact or 0) == 1
		and (data2.RightContact or 0) == 1
	then
		local v3 = -data.Equipment.LookVector
		local unit = (Vector3.new(0, 1, 0) - v3 * v3.Y).Unit
		local cframe2 = CFrame.fromMatrix(
			data.Equipment.Position:Lerp(data2.Equipment.Position, 0.5),
			unit:Cross(v3),
			unit,
			v3
		)
		cframe = value <= 0.5 and data.Equipment:Lerp(cframe2, value * 2)
			or cframe2:Lerp(data2.Equipment, (value - 0.5) * 2)
	elseif upVector:Dot(upVector2) < -0.9999 and data.Equipment.LookVector:Dot(data2.Equipment.LookVector) > 0.9999 then
		local midpoint = ((data.LeftGrip and data.LeftGrip.Y or 0) + (data2.LeftGrip and data2.LeftGrip.Y or 0)) / 2
		local midpoint2 = ((data.RightGrip and data.RightGrip.Y or 0) + (data2.RightGrip and data2.RightGrip.Y or 0)) / 2
		local v3 = -data.Equipment.LookVector
		local vector = midpoint2 <= midpoint and -Vector3.new(1, 0, 0) or Vector3.new(1, 0, 0)
		local unit = (vector - v3 * vector:Dot(v3)).Unit
		local cframe2 = CFrame.fromMatrix(
			data.Equipment.Position:Lerp(data2.Equipment.Position, 0.5),
			unit:Cross(v3),
			unit,
			v3
		)
		cframe = value <= 0.5 and data.Equipment:Lerp(cframe2, value * 2)
			or cframe2:Lerp(data2.Equipment, (value - 0.5) * 2)
	end

	local result = { Equipment = cframe }

	for _, v3 in { "Left", "Right" } do
		local v4 = v3 .. "Grip"
		local v5 = v3 .. "Contact"
		local v6 = data[v4] or data.Equipment:PointToObjectSpace(data[v3])
		local v7 = data2[v4] or data2.Equipment:PointToObjectSpace(data2[v3])
		local v8 = data[v5] or 0
		local v9 = data2[v5] or 0
		local lerped = v6:Lerp(v7, value)

		local lerped2 = data.Equipment:PointToWorldSpace(v6):Lerp(data2.Equipment:PointToWorldSpace(v7), value)
		result[v3] = data[v3]:Lerp(data2[v3], value) + (cframe:PointToWorldSpace(lerped) - lerped2) * math.min(v8, v9)
		result[v4] = lerped
		result[v5] = v8 + (v9 - v8) * value
	end

	if value > 0 and value < 1 then
		local v3 = Vector3.new(0, 0, 0)

		for _ = 1, 24 do
			local v4 = false

			for _, v5 in { "Left", "Right" } do
				local v6 = v5 .. "Contact"

				if not ((data[v6] or 0) >= 0.9999 and (data2[v6] or 0) >= 0.9999) then
					continue
				end

				local vector3 = Vector3.new(v5 == "Left" and -1.5 or 1.5, 0.45, 0)
				local v7 = result[v5] + v3 - vector3

				if not (v7.Magnitude > 2.2) then
					continue
				end

				local vector3_2 = Vector3.new(v7.X, v7.Y, 0)
				local v8 = math.sqrt((math.max(0, 4.840000000000001 - v7.Z ^ 2)))

				if vector3_2.Magnitude > 0.0001 then
					v3 -= vector3_2.Unit * math.max(0, vector3_2.Magnitude - v8)
				end

				v4 = true
			end

			if not v4 then
				break
			end
		end

		result.Equipment = cframe + v3

		for _, v4 in { "Left", "Right" } do
			local v5 = v4 .. "Contact"
			result[v4] += v3 * math.min(data[v5] or 0, data2[v5] or 0)
		end
	end

	local body = data.Body or {}
	local body2 = data2.Body or {}
	result.Body = {
		Torso = (body.Torso or CFrame.identity):Lerp(body2.Torso or CFrame.identity, value),
		Head = (body.Head or CFrame.identity):Lerp(body2.Head or CFrame.identity, value)
	}
	return result
end

function Motion.ArmFrame(p, p2, p3)
	local v3 = Vector3.new(p2 * 1.5, 0.45, 0) - p
	local unit = v3.Magnitude > 0.001 and v3.Unit or Vector3.new(0, 1, 0)
	local v4 = Vector3.new(1, 0, 0) - unit * unit.X

	if v4.Magnitude < 0.001 then
		v4 = Vector3.new(0, 0, 1) - unit * unit.Z
	end

	local unit2 = v4.Unit
	return CFrame.fromMatrix(p + unit * (p3 / 2 - 0.08), unit2, unit, unit2:Cross(unit))
end

return Motion