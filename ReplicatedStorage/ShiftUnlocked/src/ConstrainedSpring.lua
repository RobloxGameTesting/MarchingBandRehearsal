local ConstrainedSpring = {}
ConstrainedSpring.__index = ConstrainedSpring

function ConstrainedSpring.new(freq: number, goal: number, minValue: number, maxValue: number)
	local self = setmetatable({}, ConstrainedSpring)

	self.Freq = freq
	self.CurrentPos = math.clamp(goal, minValue, maxValue)
	self.CurrentVelocity = 0
	self.MinValue = minValue
	self.MaxValue = maxValue
	self.Goal = goal

	return self
end

function ConstrainedSpring:Step(p: number)
	local v = self.Freq * 2 * 3.141592653589793
	local currentPos = self.CurrentPos
	local currentVelocity = self.CurrentVelocity
	local minValue = self.MinValue
	local maxValue = self.MaxValue
	local goal = self.Goal

	local v2 = goal - currentPos
	local v3 = v * p
	local v4 = math.exp(-v3)

	local currentPos2 = goal + (currentVelocity * p - v2 * (v3 + 1)) * v4
	local currentVelocity2 = ((v2 * v - currentVelocity) * v3 + currentVelocity) * v4

	if currentPos2 < minValue then
		currentPos2 = minValue
		currentVelocity2 = 0
	elseif maxValue < currentPos2 then
		currentPos2 = maxValue
		currentVelocity2 = 0
	end

	self.CurrentPos = currentPos2
	self.CurrentVelocity = currentVelocity2

	return currentPos2
end

return ConstrainedSpring