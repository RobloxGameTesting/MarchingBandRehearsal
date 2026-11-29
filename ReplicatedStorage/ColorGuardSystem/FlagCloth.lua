local FlagCloth = {}
FlagCloth.Columns = 8
FlagCloth.Rows = 6

local function index(p, p2) -- 8 equivalent calls inferred from this helper
	return p2 * (FlagCloth.Columns + 1) + p + 1
end

function FlagCloth.new(width, height, cframe)
	local v = {
		width = width,
		height = height,
		points = {},
		links = {},
		triangles = {},
		frame = cframe,
		accumulator = 0
	}

	for i = 0, FlagCloth.Rows do
		for j = 0, FlagCloth.Columns do
			local vector3 = Vector3.new(width * j / FlagCloth.Columns, -height * i / FlagCloth.Rows, 0)
			local pointToWorldSpace = cframe:PointToWorldSpace(vector3)
			table.insert(v.points, {
				rest = vector3,
				position = pointToWorldSpace,
				previous = pointToWorldSpace,
				pinned = j == 0
			})
		end
	end

	local function link(p, p2, stiffness) -- 6 equivalent calls inferred from this helper
		table.insert(v.links, {
			a = p,
			b = p2,
			length = (v.points[p].rest - v.points[p2].rest).Magnitude,
			stiffness = stiffness
		})
	end

	for i = 0, FlagCloth.Rows do
		for j = 0, FlagCloth.Columns do
			local v2 = index(j, i) -- inferred equivalent call

			if j < FlagCloth.Columns then
				link(v2, index(j + 1, i), 1) -- inferred equivalent call
			end

			if i < FlagCloth.Rows then
				link(v2, index(j, i + 1), 1) -- inferred equivalent call
			end

			if j < FlagCloth.Columns and i < FlagCloth.Rows then
				local v3 = index(j + 1, i) -- inferred equivalent call
				local v4 = index(j, i + 1) -- inferred equivalent call
				local v5 = index(j + 1, i + 1) -- inferred equivalent call
				link(v2, v5, 0.7) -- inferred equivalent call
				link(v3, v4, 0.7) -- inferred equivalent call
				table.insert(v.triangles, { v2, v4, v3 })
				table.insert(v.triangles, { v3, v4, v5 })
			end

			if j + 2 <= FlagCloth.Columns then
				link(v2, index(j + 2, i), 0.12) -- inferred equivalent call
			end

			if i + 2 <= FlagCloth.Rows then
				link(v2, index(j, i + 2), 0.12) -- inferred equivalent call
			end
		end
	end

	return v
end

function FlagCloth:reset(frame)
	for _, point in self.points do
		point.position = frame:PointToWorldSpace(point.rest)
		point.previous = point.position
	end

	self.frame = frame
	self.accumulator = 0
end

local function separateBody(state, items)
	if not items then
		return
	end

	for _, point in state.points do
		if point.pinned then
			continue
		end

		for _, item in items do
			local pointToObjectSpace = item.frame:PointToObjectSpace(point.position)
			local halfSize = item.halfSize
			local v = halfSize.X - math.abs(pointToObjectSpace.X)
			local v2 = halfSize.Y - math.abs(pointToObjectSpace.Y)
			local v3 = halfSize.Z - math.abs(pointToObjectSpace.Z)

			if not (v > 0 and v2 > 0 and v3 > 0) then
				continue
			end

			local vectorToWorldSpace = item.frame:VectorToWorldSpace((Vector3.new(
				0,
				0,
				(pointToObjectSpace.Z <= 0 and -1 or 1) * v3
			)))
			point.position += vectorToWorldSpace

			point.previous += vectorToWorldSpace
		end
	end
end

function FlagCloth:step(frame, p, p2, p3, p4)
	if p <= 0 then
		return
	end

	if p > 0.2 or (frame.Position - self.frame.Position).Magnitude > 12 then
		FlagCloth.reset(self, frame)
		separateBody(self, p4)
	else
		self.accumulator = math.min(self.accumulator + p, 0.05)
		local v = math.floor(self.accumulator / (1 / 60))

		if v == 0 then
			for _, point in self.points do
				if not point.pinned then
					continue
				end

				point.position = frame:PointToWorldSpace(point.rest)
				point.previous = point.position
			end

			separateBody(self, p4)
		else
			self.accumulator -= v * (1 / 60)
			local frame2 = self.frame

			for i = 1, v do
				local cframe = frame2:Lerp(frame, i / v)

				for _, point in self.points do
					if point.pinned then
						point.position = cframe:PointToWorldSpace(point.rest)
						point.previous = point.position
					else
						local v2 = (point.position - point.previous) * 0.975

						if v2.Magnitude > 0.8 then
							v2 = v2.Unit * 0.8
						end

						local v3 = math.sin(p2 * 7 - point.rest.X * 2 + point.rest.Y * 0.8)
						local v4 = Vector3.new(0, -18, 0) + p3 + cframe.LookVector * v3 * 7
						point.previous = point.position
						point.position += v2 + v4 * 0.0002777777777777778
					end
				end

				for _ = 1, 6 do
					for _, link in self.links do
						local point = self.points[link.a]
						local point2 = self.points[link.b]
						local v2 = point2.position - point.position
						local magnitude = v2.Magnitude
						local v3 = (point.pinned and 0 or 1) + (point2.pinned and 0 or 1)

						if not (magnitude > 0.00001 and v3 > 0) then
							continue
						end

						local v4 = v2 * ((magnitude - link.length) / magnitude * link.stiffness / v3)

						if not point.pinned then
							point.position += v4
						end

						if not point2.pinned then
							point2.position -= v4
						end
					end

					for _, point in self.points do
						if point.pinned then
							continue
						end

						local pointToWorldSpace = cframe:PointToWorldSpace((Vector3.new(0, point.rest.Y, 0)))
						local v2 = point.position - pointToWorldSpace
						local v3 = point.rest.X * 1.12 + 0.03

						if not (v3 < v2.Magnitude) then
							continue
						end

						local v4 = v2.Unit * (v3 - v2.Magnitude)
						point.position += v4
						point.previous += v4
					end

					separateBody(self, p4)
				end
			end

			self.frame = frame
		end
	end
end

return FlagCloth