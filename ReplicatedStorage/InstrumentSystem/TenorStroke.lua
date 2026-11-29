local TenorStroke = {}
TenorStroke.__index = TenorStroke

TenorStroke.ShoulderHeight = 0.9

local function ease(value) -- 7 equivalent calls inferred from this helper
	local v = math.clamp(value, 0, 1)
	return v * v * v * (v * (v * 6 - 15) + 10)
end

local function horizontal(p) -- 3 equivalent calls inferred from this helper
	return (Vector3.new(p.X, 0, p.Z))
end

local function unitOr(p, p2) -- 7 equivalent calls inferred from this helper
	return p.Magnitude > 0.00001 and p.Unit or p2
end

local function blendDirection(p, p2, p3) -- 3 equivalent calls inferred from this helper
	return unitOr(p:Lerp(p2, p3), p2) -- inferred equivalent call
end

local function shoulderFor(p) -- 3 equivalent calls inferred from this helper
	return (Vector3.new(p * 1.5, 0.9, 0))
end

local function reachGripAt(p, p2, data)
	local v = shoulderFor(p2) -- inferred equivalent call
	local v2 = data.Y + 0.24
	local v3 = v2 - v.Y
	local v4 = math.sqrt((math.max(0, 3.4225000000000003 - v3 * v3)))
	local v5 = math.sqrt((math.max(0.0001, p.length * p.length - 0.0576)))
	local v6 = data + Vector3.new(p2 * math.max(0.18, 0.6 - math.max(0, p2 * data.X - 0.4) * 0.38), 0, 1.1).Unit * v5
	local vector3 = Vector3.new(v6.X, v2, v6.Z)
	local v7 = horizontal(data - v) -- inferred equivalent call
	local magnitude = v7.Magnitude
	local v8 = unitOr(v7, Vector3.new(0, 0, -1)) -- inferred equivalent call
	local vector3_2 = Vector3.new(v.X, v2, v.Z)

	if magnitude > 0.00001 and math.abs(v3) <= 1.85 and magnitude <= v4 + v5 and math.abs(v4 - v5) <= magnitude then
		local v9 = (v4 * v4 - v5 * v5 + magnitude * magnitude) / (2 * magnitude)
		local v10 = math.sqrt((math.max(0, v4 * v4 - v9 * v9)))
		local v11 = vector3_2 + v8 * v9
		local v12 = Vector3.new(-v8.Z, 0, v8.X) * v10
		local v13 = v11 + v12
		local v14 = v11 - v12
		local v15 = p2 * (v13.X - data.X) >= -0.00001

		if v15 == (p2 * (v14.X - data.X) >= -0.00001) then
			v14 = (v13 - vector3).Magnitude <= (v14 - vector3).Magnitude and v13 or v14
		else
			v14 = v15 and v13 or v14
		end

		return v14, 0
	else
		local v9 = -v8

		if magnitude < 0.00001 then
			local v10 = horizontal(vector3 - data) -- inferred equivalent call
			v9 = Vector3.new(p2, 0, 0)
			v9 = unitOr(v10, v9) -- inferred equivalent call
		end

		local vector3_3 = Vector3.new(data.X, v2, data.Z)
		local v10 = vector3_3 + v9 * v5
		local v11 = vector3_3 - v9 * v5
		local v12 = math.abs((v10 - v).Magnitude - 1.85)
		local v13 = math.abs((v11 - v).Magnitude - 1.85)

		if v12 <= v13 then
			return v10, v12
		end

		return v11, v13
	end
end

local function gripAt(object, p, data, p2, p3, p4)
	if p3 then
		local v = p * p3.center.X >= 0
		local v2 = data.Y + 0.18
		local v3 = v and -0.75 or -0.95
		local v4 = v2 - data.Y
		local v5 = v3 - data.Z
		local v6 = object.length * object.length - v4 * v4 - v5 * v5

		if v6 > 0 then
			return Vector3.new(data.X + p * math.sqrt(v6), v2, v3), 0
		end
	end

	local v, v2 = reachGripAt(object, p, data)

	if p4 then
		local v3 = data.Y + 0.18
		local v4 = -1.05
		local v5 = v3 - data.Y
		local v6 = -1.05 - data.Z
		local v7 = object.length * object.length - v5 * v5 - v6 * v6

		if v7 > 0 then
			return Vector3.new(data.X + p * math.sqrt(v7), v3, v4), v2
		end
	end

	if not p2 then
		return v, v2
	end

	v = data + (v + Vector3.new(0, -0.12, 0.4) - data).Unit * object.length

	local v3 = p * 1.7
	local v4 = v3 - data.X
	local v5 = v.Y - data.Y
	local v6 = object.length * object.length - v4 * v4 - v5 * v5

	if v6 > 0 then
		v = Vector3.new(v3, v.Y, data.Z + math.sqrt(v6))
	end

	return v, v2
end

local function blendGrip(p, p2, p3, p4)
	if p4 <= 0 then
		return p2
	end

	if p4 >= 1 then
		return p3
	end

	local v = shoulderFor(p) -- inferred equivalent call
	local v2 = p2 - v
	local v3 = p3 - v
	local v4 = unitOr(v2, -Vector3.new(0, 1, 0)) -- inferred equivalent call
	local v5 = unitOr(v3, -Vector3.new(0, 1, 0)) -- inferred equivalent call
	v5 = blendDirection(v4, v5, p4) -- inferred equivalent call
	return v + v5 * (v2.Magnitude + (v3.Magnitude - v2.Magnitude) * p4)
end

local function liftedTip(data, p, p2, p3)
	local v = unitOr(horizontal(p2 - p), Vector3.new(0, 0, -1)) -- inferred equivalent call
	local v2 = math.clamp(p2.Y + p3 - p.Y, -data.length * 0.98, data.length * 0.98)
	return p + v * math.sqrt((math.max(0.0001, data.length * data.length - v2 * v2))) + Vector3.new(0, 1, 0) * v2
end

local function contactFor(object, lastAction, p) -- 1 equivalent call inferred from this helper
	local head = object.heads[lastAction]

	if not head then
		return nil
	end

	if p ~= "Rims" then
		return head.contact
	end

	local v = lastAction == "spock1" or lastAction == "spock2"
	local v2 = head.center.X < -0.067 and -1 or 1
	local unit = v and Vector3.new(v2 * 0.32, 0, 1).Unit or Vector3.new(0, 0, -1)

	return head.center + unit * head.radius + Vector3.new(0, 0.025, 0)
end

local function rimGripAt(object, lastAction, p) -- 1 equivalent call inferred from this helper
	local v = object.heads[lastAction].center.X < -0.067 and -1 or 1
	local v2 = lastAction == "spock1" or lastAction == "spock2"
	local unit = Vector3.new(-v * (v2 and 0.32 or 0.18), -0.06, -1).Unit
	local v3 = object.length * 0.55
	local v4 = p - unit * v3
	return v4, v4 + unit * object.length, v3
end

local function reboundHeight(bank, p)
	if bank == "Buzzes" then
		if p < 0.2 then
			return math.abs((math.sin(p * 3.141592653589793 * 30))) * 0.065 * (1 - p / 0.2)
		end

		return 0.12 * ease((p - 0.2) / 0.1) -- inferred equivalent call
	else
		local v = bank == "Rims" and 0.28 or 0.4

		if p < 0.065 then
			return v * ease(p / 0.065) -- inferred equivalent call
		end

		return v + (0.12 - v) * ease((p - 0.065) / 0.14) -- inferred equivalent call
	end
end

local function armRecoil(bank, p)
	local v

	if bank == "Buzzes" then
		v = p < 0.2 and math.abs((math.sin(p * 3.141592653589793 * 30))) * (1 - p / 0.2) * 0.3 or 0
	elseif p < 0.065 then
		v = ease(p / 0.065) -- inferred equivalent call
	else
		v = 1 - ease((p - 0.065) / 0.14) -- inferred equivalent call
	end

	return (Vector3.new(0, v * 0.05, -v * 0.02))
end

function TenorStroke.Create(heads, value)
	assert(heads and heads.drum1 and heads.drum2, "Tenor strokes need both inner heads")
	local object = setmetatable({
		heads = heads,
		length = math.max(0.3, value or 1.355),
		clock = 0,
		nextHand = 1,
		hands = {}
	}, TenorStroke)

	object:Reset()
	return object
end

function TenorStroke:Reset()
	self.clock = 0
	self.nextHand = 1
	self.lastAction = nil
	self.lastHitAt = nil
	self.hands = {}

	for _, v in ipairs({ -1, 1 }) do
		local contact = (v == -1 and self.heads.drum2 or self.heads.drum1).contact
		local homeGrip, _ = reachGripAt(self, v, contact)

		self.hands[v] = { home = contact, homeGrip = homeGrip }
	end
end

function TenorStroke:Step(p)
	self.clock += math.max(0, p)
end

function TenorStroke:Sample(p)
	local hand = self.hands[p]
	local hit = hand.hit

	if not hit then
		return hand.homeGrip, liftedTip(self, hand.homeGrip, hand.home, 0.12), Vector3.new(0, 0, 0), 0, 0
	end

	local v = math.max(0, self.clock - hit.start)

	if v < hit.attack then
		local v2 = v / hit.attack
		local v3 = ease(v2) -- inferred equivalent call
		local v4 = blendGrip(p, hit.fromGrip, hit.grip, v3)
		local fromDirection = hit.fromDirection
		local direction = hit.direction
		direction = blendDirection(fromDirection, direction, v3) -- inferred equivalent call
		local v5 = math.sin(v2 * 3.141592653589793) * hit.clearance / self.length
		return
			v4,
			v4 + unitOr(direction + Vector3.new(0, 1, 0) * v5, hit.direction) * self.length, -- inferred equivalent call
			hit.fromRecoil * (1 - v3),
			hit.fromOutside + (hit.outside - hit.fromOutside) * v3,
			hit.fromSpock + (hit.spock - hit.fromSpock) * v3
	else
		local v2 = v - hit.attack
		local v3 = armRecoil(hit.bank, v2)
		local v4 = hit.grip + v3
		local v5 = liftedTip(self, v4, hit.contact, reboundHeight(hit.bank, v2))

		if v2 <= 0.38 then
			return v4, v5, v3, hit.outside, hit.spock
		end

		local v6 = ease((v2 - 0.38) / 0.3) -- inferred equivalent call
		local v7 = blendGrip(p, v4, hand.homeGrip, v6)
		local v8 = liftedTip(self, hand.homeGrip, hand.home, 0.12)
		local unit = (v5 - v4).Unit
		local unit2 = (v8 - hand.homeGrip).Unit
		unit2 = blendDirection(unit, unit2, v6) -- inferred equivalent call
		return v7, v7 + unit2 * self.length, Vector3.new(0, 0, 0), hit.outside * (1 - v6), hit.spock * (1 - v6)
	end
end

function TenorStroke:Hit(lastAction, p)
	local bank = p == "Buzzes" and "Buzzes" or p == "Rims" and "Rims" or "Hits"
	local v = contactFor(self, lastAction, bank) -- inferred equivalent call

	if not v then
		return nil
	end

	local v2 = lastAction == "drum3" or lastAction == "drum4"
	local v3 = lastAction == "spock1" or lastAction == "spock2"
	local v4 = {}

	for _, v5 in ipairs({ -1, 1 }) do
		local sample, tip, recoil, fromOutside, fromSpock = self:Sample(v5)
		local v6 = v2 and v5 * self.heads[lastAction].center.X < 0

		local tipContact = nil
		local shaftDistance = nil
		local destination, v7

		if bank == "Rims" then
			destination, tipContact, shaftDistance = rimGripAt(self, lastAction, v) -- inferred equivalent call
			v7 = math.max(0, (destination - shoulderFor(v5)).Magnitude - 1.85) -- inferred equivalent call
		else
			local v8

			if v3 then
				v8 = self.heads[lastAction] or nil
			end

			destination, v7 = gripAt(self, v5, v, v2, v8, v6)
		end

		local magnitude = (destination - sample).Magnitude
		local hand = self.hands[v5]
		local v8 = hand.hit and self.clock - hand.hit.start or 1e999

		local v9 = v5 * v.X < -0.7 and 0.95 or v5 * v.X < -0.18 and 0.12 or 0
		local v10 = v8 < 0.075 and (1 - v8 / 0.075) * 1.5 or 0
		local v11 = self.lastAction == lastAction
		local v12 = v5 == self.nextHand and (v11 and -0.42 or -0.1) or 0
		v4[v5] = {
			grip = sample,
			tip = tip,
			recoil = recoil,
			fromOutside = fromOutside,
			fromSpock = fromSpock,
			destination = destination,
			distance = magnitude,
			tipContact = tipContact,
			shaftDistance = shaftDistance,
			cost = magnitude * 0.24 + v9 + v10 + v12 + (v7 > 0.0001 and 4 + v7 * 8 or 0)
		}
	end

	local v5 = v4[-1].cost < v4[1].cost and -1 or 1

	local v6 = v2 or lastAction == "drum1" or lastAction == "drum2"

	if bank == "Rims" then
		v5 = self.heads[lastAction].center.X < -0.067 and -1 or 1
	elseif
		v6
		and self.lastAction == lastAction
		and self.lastHitAt ~= nil
		and self.clock - self.lastHitAt <= 0.250001
	then
		v5 = self.nextHand
	end

	local v7 = v4[v5]
	local tipContact = v7.tipContact or v
	local unit = (tipContact - v7.destination).Unit
	self.hands[v5].hit = {
		start = self.clock,
		attack = math.clamp(0.038 + v7.distance * 0.022, 0.038, 0.09),
		clearance = math.clamp(v7.distance * 0.07, 0.018, 0.12),
		fromGrip = v7.grip,
		fromRecoil = v7.recoil,
		fromOutside = v7.fromOutside,
		outside = v2 and v5 * self.heads[lastAction].center.X >= 0 and 1 or 0,
		fromSpock = v7.fromSpock,
		spock = v3 and 1 or 0,
		fromDirection = (v7.tip - v7.grip).Unit,
		grip = v7.destination,
		direction = unit,
		contact = tipContact,
		rimContact = bank == "Rims" and v or nil,
		shaftDistance = v7.shaftDistance,
		bank = bank,
		actionId = lastAction
	}

	self.nextHand = -v5
	self.lastAction = lastAction
	self.lastHitAt = self.clock
	return v5
end

return TenorStroke