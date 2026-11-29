local GuardAudio = require(script.Parent:WaitForChild("GuardAudio"))
local object = setmetatable({}, { __index = GuardAudio })
object.__index = object
local crossed = GuardAudio.crossed

local v = {
	Spin1 = { 80459179054325, 0.48, 0.03 },
	Spin2 = { 138349564957795, 0.44, 0.024 },
	Spin3 = { 126633391934965, 0.34, 0.024 },
	Release = { 120392566135473, 0.62, 0.204 },
	Catch1 = { 92012448653064, 0.84, 0.03 },
	Catch4 = { 118515924873779, 0.8, 0.029 }
}

local v2 = { "Spin1", "Spin2", "Spin3" }
local v3 = { "Catch1", "Catch4" }

function object.new(p)
	local v4 = object:attach(p, "Rifle", v)
	v4.spinIndex = 0
	v4.catchIndex = 0
	return v4
end

function object:Begin(move, previous)
	self.move = move
	self.previous = previous
	self.sounds.Release:Stop()
end

function object:Step(previous, playbackSpeed)
	local move = self.move

	if not move or previous <= self.previous then
		return
	end

	local v4 = math.max(self.previous, previous - 0.15 * playbackSpeed)
	self.previous = previous

	if move.Toss then
		local releaseTime = move.Toss.ReleaseTime or 0.72
		local v5 = releaseTime - v.Release[3]

		if crossed(v4, previous, v5) then
			self:play("Release", previous - v5, playbackSpeed)
		elseif self.sounds.Release.IsPlaying and self.sounds.Release.PlaybackSpeed ~= playbackSpeed then
			self.sounds.Release.PlaybackSpeed = playbackSpeed
		end

		local v6 = crossed(v4, previous, releaseTime + move.Toss.Flight)

		if v6 then
			self.catchIndex = self.catchIndex % #v3 + 1
			local v7 = v3[self.catchIndex]
			self:play(v7, v[v7][3] + (previous - v6) / playbackSpeed, 1)
		end
	else
		local v5 = nil

		if move.Id == "DropSpin" or move.Id == "LeftDropSpin" then
			v5 = crossed(v4, previous, move.Duration / 2, move.Duration)
		elseif move.Id == "Spin" then
			local halfDuration = move.Duration / 2
			v5 = crossed(v4, previous, halfDuration - 0.12, halfDuration)
		elseif move.Id == "FlatExchange" then
			local v6 = crossed(v4, previous, 1.1) or crossed(v4, previous, 2.3)

			if v6 then
				self:play("Spin3", v.Spin3[3] + (previous - v6) / playbackSpeed, 1)
			end

			return
		end

		if v5 then
			self.spinIndex = self.spinIndex % #v2 + 1
			local v6 = v2[self.spinIndex]
			self:play(v6, v[v6][3] + (previous - v5) / playbackSpeed, 1)
		end
	end
end

return object