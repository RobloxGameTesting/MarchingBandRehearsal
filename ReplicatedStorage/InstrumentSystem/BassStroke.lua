local BassStroke = {}
BassStroke.__index = BassStroke

local v = {
	bassLeft = { side = -1, sound = "bass" },
	bassRight = { side = 1, sound = "bass" },
	rimLeft = { side = -1, sound = "rimshot" },
	rimRight = { side = 1, sound = "rimshot" }
}

local function ease(value) -- 6 equivalent calls inferred from this helper
	local v2 = math.clamp(value, 0, 1)
	return v2 * v2 * v2 * (v2 * (v2 * 6 - 15) + 10)
end

local function unitOr(p, p2) -- 4 equivalent calls inferred from this helper
	return p.Magnitude > 0.00001 and p.Unit or p2
end

local function rimDirection(p) -- 2 equivalent calls inferred from this helper
	return Vector3.new(0, 0.533436, -0.7908514) - p.normal * 0.3
end

local function targetFor(data, p, length) -- 1 equivalent call inferred from this helper
	if p == "rimshot" then
		return data.center + Vector3.new(0, 1, 0) * (data.radiusY * 1.06 + 0.015) + Vector3.new(0, 0, 1) * (data.radiusZ * 0.12) + data.normal * 0.17 + rimDirection(data) * (length * 0.4) -- inferred equivalent call
	end

	return data.center + data.normal * 0.09469266040387861
end

local function gripFor(object, side, p, p2)
	local head = object.heads[side]

	if p2 == "rimshot" then
		return p - rimDirection(head) * object.length -- inferred equivalent call
	end

	local v2 = object.length * 0.38
	local v3 = math.sqrt(object.length ^ 2 - v2 ^ 2)

	local v4 = v3 * 0.4067366430758002
	local v5 = v3 * 0.9135454576426009
	return p + head.normal * v2 - Vector3.new(0, 1, 0) * v4 + Vector3.new(0, 0, 1) * v5
end

local function tipAt(data, p, p2, p3, p4) -- 2 equivalent calls inferred from this helper
	return p + unitOr(p2 + p3 * p4 - p, -p3) * data.length -- inferred equivalent call
end

local function pulse(p) -- 1 equivalent call inferred from this helper
	if p < 0.065 then
		return ease(p / 0.065) -- inferred equivalent call
	end

	return 1 - ease((p - 0.065) / 0.14) -- inferred equivalent call
end

function BassStroke.Create(heads, value)
	assert(heads and heads[-1] and heads[1], "Bass strokes need both side heads")
	local self = setmetatable({
		heads = heads,
		length = math.max(0.3, value or 1.1)
	}, BassStroke)

	self:Reset()
	return self
end

function BassStroke:Reset()
	self.clock = 0
	self.nextHand = 1
	self.hands = {}

	for _, v2 in ipairs({ -1, 1 }) do
		local head = self.heads[v2]
		local _length = self.length
		local home = head.center + head.normal * 0.09469266040387861

		local hands = self.hands
		local head2 = self.heads[v2]

		local v3 = self.length * 0.38
		local v4 = math.sqrt(self.length ^ 2 - v3 ^ 2)

		local v5 = v4 * 0.4067366430758002
		local v6 = v4 * 0.9135454576426009
		hands[v2] = {
			home = home,
			homeGrip = home + head2.normal * v3 - Vector3.new(0, 1, 0) * v5 + Vector3.new(0, 0, 1) * v6
		}
	end
end

function BassStroke:Step(p)
	self.clock += math.max(0, p)
end

function BassStroke:Sample(p)
	local hand = self.hands[p]
	local normal = self.heads[p].normal
	local v2 = tipAt(self, hand.homeGrip, hand.home, normal, 0.24) -- inferred equivalent call
	local hit = hand.hit

	if not hit then
		return hand.homeGrip, v2, Vector3.new(0, 0, 0)
	end

	local v3 = hit.actionId == "rimshot" and Vector3.new(0, 1, 0) or normal

	local v4 = math.max(0, self.clock - hit.start)

	if v4 < hit.attack then
		local v5 = v4 / hit.attack
		local v6 = ease(v5) -- inferred equivalent call
		local lerped = hit.fromGrip:Lerp(hit.grip, v6)
		return
			lerped,
			lerped + unitOr( -- inferred equivalent call
				unitOr(hit.fromDirection:Lerp(hit.direction, v6), hit.direction) + v3 * (math.sin(v5 * 3.141592653589793) * hit.clearance / self.length), -- inferred equivalent call
				hit.direction
			) * self.length,
			hit.fromRecoil * (1 - v6)
	else
		local v5 = v4 - hit.attack
		local v6 = pulse(v5) -- inferred equivalent call
		local v7 = (v3 * 0.025 + Vector3.new(0, 0.035, 0)) * v6
		local v8 = hit.grip + v7
		local v9

		if v5 < 0.065 then
			v9 = (hit.actionId == "rimshot" and 0.22 or 0.44) * ease(v5 / 0.065) -- inferred equivalent call
		else
			local v10 = hit.actionId == "rimshot" and 0.22 or 0.44
			v9 = v10 + (0.24 - v10) * ease((v5 - 0.065) / 0.14) -- inferred equivalent call
		end

		local v10 = tipAt(self, v8, hit.contact, v3, v9) -- inferred equivalent call

		if v5 <= 0.3 then
			return v8, v10, v7
		end

		local v11 = ease((v5 - 0.3) / 0.22) -- inferred equivalent call
		local lerped = v8:Lerp(hand.homeGrip, v11)
		return
			lerped,
			lerped + unitOr((v10 - v8).Unit:Lerp((v2 - hand.homeGrip).Unit, v11), -normal) * self.length, -- inferred equivalent call
			v7 * (1 - v11)
	end
end

function BassStroke:Hit(actionId, _)
	local v2 = v[actionId]

	if not v2 and actionId ~= "bass" and actionId ~= "rimshot" then
		return nil
	end

	local side = v2 and v2.side or self.nextHand
	actionId = v2 and v2.sound or actionId
	local sample, v3, fromRecoil = self:Sample(side)
	local contact = targetFor(self.heads[side], actionId, self.length) -- inferred equivalent call
	local grip = gripFor(self, side, contact, actionId)
	local magnitude = (grip - sample).Magnitude
	self.hands[side].hit = {
		start = self.clock,
		attack = math.clamp(0.04 + magnitude * 0.018, 0.04, 0.085),
		clearance = math.clamp(magnitude * 0.06, 0.012, 0.09),
		fromGrip = sample,
		fromDirection = (v3 - sample).Unit,
		fromRecoil = fromRecoil,
		grip = grip,
		direction = (contact - grip).Unit,
		contact = contact,
		actionId = actionId
	}

	self.nextHand = -side
	return side
end

return BassStroke