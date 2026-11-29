local class = {}
class.__index = class

function class.new(p: number, p2: number, p3: number)
	local self = setmetatable({}, class)

	self.X = p
	self.Y = p2
	self.Z = p3

	return self
end

function class.__add(data, data2)
	local v = class.new(data.X, data.Y, data.Z)

	v.X += data2.X
	v.Y += data2.Y
	v.Z += data2.Z

	return v
end

function class.__sub(data, data2)
	local v = class.new(data.X, data.Y, data.Z)

	v.X -= data2.X
	v.Y -= data2.Y
	v.Z -= data2.Z

	return v
end

function class.__mul(data, p)
	local v = class.new(data.X, data.Y, data.Z)

	v.X *= p
	v.Y *= p
	v.Z *= p

	return v
end

function class.__div(data, p)
	local v = data.new(data.X, data.Y, data.Z)

	v.X /= p
	v.Y /= p
	v.Z /= p

	return v
end

local class2 = {}
class2.__index = class2

function class2.new(damping: number, frequency: number, p)
	local self = setmetatable({}, class2)

	self.Damping = damping
	self.Frequency = frequency
	self.Goal = p
	self.Position = p
	self.Velocity = p * 0

	return self
end

function class2:Step(p: number)
	local damping = self.Damping
	local frequency = self.Frequency
	local goal = self.Goal
	local position = self.Position
	local velocity = self.Velocity

	local v = position - goal
	local v2 = math.exp(-p * damping * frequency)

	if damping == 1 then
		self.Position = (velocity * p + v * (frequency * p + 1)) * v2 + goal
		self.Velocity = (velocity - (v * frequency + velocity) * (frequency * p)) * v2
	elseif damping < 1 then
		local v3 = math.sqrt(1 - damping * damping)

		local v4 = math.cos(p * frequency * v3)
		local v5 = math.sin(p * frequency * v3)

		self.Position = (v * v4 + (velocity + v * (damping * frequency)) * v5 / (frequency * v3)) * v2 + goal
		self.Velocity = (velocity * (v4 * v3) - (velocity * damping + v * frequency) * v5) * (v2 / v3)
	else
		local v3 = math.sqrt(damping * damping - 1)

		local v4 = -frequency * (damping - v3)
		local v5 = -frequency * (damping + v3)

		local v6 = (velocity - v * v4) / (2 * frequency * v3)
		local v7 = (v - v6) * math.exp(v4 * p)
		local v8 = v6 * math.exp(v5 * p)

		self.Position = v7 + v8 + goal
		self.Velocity = v4 * v7 + v5 * v8
	end

	return self.Position
end

function ConvertVector3(vector3: Vector3)
	return class.new(vector3.X, vector3.Y, vector3.Z)
end

function ConvertV3(data)
	return (Vector3.new(data.X, data.Y, data.Z))
end

local Vector3Spring = {}
Vector3Spring.__index = Vector3Spring

function Vector3Spring.new(p: number, p2: number)
	local self = setmetatable({}, Vector3Spring)

	self.Spring = class2.new(p2, p, class.new(0, 0, 0))

	return self
end

function Vector3Spring.SetGoal(p, vector3: Vector3)
	p.Spring.Goal = ConvertVector3(vector3)
end

function Vector3Spring:Step(p: number)
	local v = self.Spring:Step(p)

	return ConvertV3(v)
end

function Vector3Spring.Reset(p, vector3: Vector3)
	p.Spring.Position = ConvertVector3(vector3)
	p.Spring.Velocity = ConvertVector3(Vector3.new(0, 0, 0))
	p.Spring.Goal = ConvertVector3(vector3)
end

function Vector3Spring.GetDisplacement(p)
	return (ConvertV3(p.Spring.Goal) - ConvertV3(p.Spring.Position)).Magnitude
end

return Vector3Spring