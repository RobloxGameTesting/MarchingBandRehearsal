local GuardAudio = require(script.Parent:WaitForChild("GuardAudio"))
local object = setmetatable({}, { __index = GuardAudio })
object.__index = object

local v = { 102636159810679, 0.86 }
local v2 = {
	Sweep1 = { 116927610937488, 0.65, 0.34 },
	Sweep2 = { 126120526420560, 0.58, 0.313 },
	Drop1 = { 78359399743961, 0.56, 0.334 },
	Drop2 = { 135804186218390, 0.52, 0.19 },
	Thumb1 = { 120639289916408, 0.52, 0.418 },
	Thumb2 = { 105763831971841, 0.5, 0.42 },
	Release1 = { 94171304730780, 0.67, 0.178 },
	Release2 = { 91141823350947, 0.67, 0.221 },
	Flight = v,
	FlightReturn = v,
	Catch = { 121449686498921, 0.81, 0.03 }
}

local v3 = { "Drop1", "Drop2" }
local v4 = { "Thumb1", "Thumb2" }
local v5 = {
	DropSpin = v3,
	LeftDropSpin = v3,
	ThumbFlips = v4,
	LeftThumbFlips = v4,
	Spin = { "Sweep1", "Sweep2" }
}
local crossed = GuardAudio.crossed

function object.new(p)
	local v6 = object:attach(p, "Flag", v2)
	v6.releaseKey = "Release2"
	return v6
end

function object:Begin(move, previous)
	for k, sound in self.sounds do
		if k ~= "Catch" and sound.IsPlaying then
			sound:Stop()
		end
	end

	self.move = move
	self.previous = previous
	self.flightPass = nil
	self.swish = nil

	if move and move.Toss then
		self.releaseKey = self.releaseKey == "Release1" and "Release2" or "Release1"
	end
end

function object:swishAt(p, p2, p3, p4, p5, p6)
	local v6 = crossed(p4, p5, p2 - v2[p][3], p3)

	if v6 and self:play(p, p5 - v6, p6) then
		self.swish = self.sounds[p]
	end
end

function object:flight(p, p2, p3)
	local flight = self.sounds.Flight
	local flightReturn = self.sounds.FlightReturn

	if p2 < 0 or p.Flight <= p2 then
		if flight.IsPlaying then
			flight:Stop()
		end

		if flightReturn.IsPlaying then
			flightReturn:Stop()
		end
	else
		local v6 = p.Turns >= 3 and 2 or 1
		local v7 = p.Flight / v6
		local flightPass = math.min(math.floor(p2 / v7), v6 - 1)
		local v8 = flightPass == 0 and "Flight" or "FlightReturn"
		local sound = self.sounds[v8]

		if not sound.IsLoaded or sound.TimeLength <= 0 then
			return
		end

		local v9 = sound.TimeLength / v7
		local timePosition = (p2 - flightPass * v7) * v9
		local playbackSpeed = p3 * v9

		if flightPass == self.flightPass then
			if
				sound.IsPlaying
				and (math.abs(sound.PlaybackSpeed - playbackSpeed) > 0.001 or math.abs(sound.TimePosition - timePosition) > 0.1)
			then
				sound.PlaybackSpeed = playbackSpeed
				sound.TimePosition = timePosition
			end
		else
			if flightPass == 1 and flight.IsPlaying then
				flight:Stop()
			end

			if self:play(v8, timePosition, playbackSpeed) then
				self.flightPass = flightPass
			end
		end
	end
end

function object:Step(previous, playbackSpeed)
	local move = self.move

	if not move or previous < self.previous then
		return
	end

	local v6 = math.max(self.previous, previous - 0.15 * playbackSpeed)
	local toss = move.Toss

	if toss then
		self:flight(toss, previous - (toss.ReleaseTime or 0.72), playbackSpeed)
	end

	if previous <= self.previous then
		return
	end

	self.previous = previous

	if self.swish and self.swish.IsPlaying and math.abs(self.swish.PlaybackSpeed - playbackSpeed) > 0.001 then
		self.swish.PlaybackSpeed = playbackSpeed
	end

	if toss then
		local releaseTime = toss.ReleaseTime or 0.72
		self:swishAt(self.releaseKey, releaseTime, nil, v6, previous, playbackSpeed)
		local v7 = crossed(v6, previous, releaseTime + toss.Flight)

		if v7 then
			self:play("Catch", v2.Catch[3] + (previous - v7) / playbackSpeed, 1)
		end
	elseif move.Id == "Sweep" then
		self:swishAt("Sweep2", 0.44, nil, v6, previous, playbackSpeed)
		self:swishAt("Sweep1", move.Duration / 2, nil, v6, previous, playbackSpeed)
	else
		local v7 = v5[move.Id]

		if v7 then
			local duration = move.Duration
			self:swishAt(v7[1], duration * 0.25, duration, v6, previous, playbackSpeed)
			self:swishAt(v7[2], duration * 0.75, duration, v6, previous, playbackSpeed)
		end
	end
end

return object