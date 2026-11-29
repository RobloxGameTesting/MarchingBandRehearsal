local AssetService = game:GetService("AssetService")
local Lighting = game:GetService("Lighting")

local v = 0

local v2 = 96

local function prepare(p, color) -- 2 equivalent calls inferred from this helper
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.Reflectance = 0
	p.Color = color
end

local function weights(p)
	local v3 = p * p
	local v4 = p * p * p
	return {
		-0.5 * p + v3 - 0.5 * v4,
		1 - 2.5 * v3 + 1.5 * v4,
		0.5 * p + 2 * v3 - 1.5 * v4,
		-0.5 * v3 + 0.5 * v4
	}
end

local function edge(p, p2)
	if p < 0 then
		return {
			{ 0, 2 },
			{ 1, -1 }
		}
	end

	if p2 < p then
		return {
			{ p2, 2 },
			{ p2 - 1, -1 }
		}
	end

	return {
		{ p, 1 }
	}
end

local function surface(data, p, p2)
	local count = 0

	while data.points[count + 2] and not data.points[count + 2].pinned do
		count += 1
	end

	local v3 = #data.points / (count + 1) - 1
	local v4 = { points = {}, triangles = {}, normals = {} }

	for i = 0, p2 do
		for j = 0, p do
			local v5 = j * count / p
			local v6 = i * v3 / p2
			local v7 = math.floor(v5)
			local v8 = math.floor(v6)
			local v9 = weights(v5 - v7)
			local v10 = weights(v6 - v8)
			local v11 = {}

			for k = 1, 4 do
				for i2 = 1, 4 do
					for _, v12 in edge(v7 + i2 - 2, count) do
						for _, v13 in edge(v8 + k - 2, v3) do
							local v14 = v13[1] * (count + 1) + v12[1] + 1
							v11[v14] = (v11[v14] or 0) + v9[i2] * v10[k] * v12[2] * v13[2]
						end
					end
				end
			end

			local stencil = {}

			for k, v12 in v11 do
				if math.abs(v12) > 1e-6 then
					table.insert(stencil, { k, v12 })
				end
			end

			table.insert(v4.points, {
				rest = Vector3.new(data.width * j / p, -data.height * i / p2, 0),
				stencil = stencil
			})
		end
	end

	for i = 0, p2 - 1 do
		for j = 0, p - 1 do
			local v5 = i * (p + 1) + j + 1
			local v6 = v5 + 1
			local v7 = v5 + p + 1
			local v8 = v5 + p + 2
			table.insert(v4.triangles, { v5, v7, v6 })
			table.insert(v4.triangles, { v6, v7, v8 })
		end
	end

	return v4
end

local function updateSurface(surface2, solver)
	for _, point in surface2.points do
		local total = Vector3.new(0, 0, 0)

		for _, v3 in point.stencil do
			total += solver.points[v3[1]].position * v3[2]
		end

		point.position = total
	end
end

local function updateNormals(surface2)
	for k in surface2.points do
		surface2.normals[k] = Vector3.new(0, 0, 0)
	end

	for _, triangle in surface2.triangles do
		local position = surface2.points[triangle[1]].position
		local position2 = surface2.points[triangle[2]].position
		local position3 = surface2.points[triangle[3]].position
		local cross = (position2 - position):Cross(position3 - position)

		for _, v3 in triangle do
			surface2.normals[v3] += cross
		end
	end
end

local function triangle(position, position2, position3, wedge, wedge2, triangleVisibility, k)
	local vector = position2 - position
	local vector2 = position3 - position
	local vector3 = position3 - position2
	local dot = vector:Dot(vector)
	local dot2 = vector2:Dot(vector2)
	local dot3 = vector3:Dot(vector3)

	if dot2 < dot and dot3 < dot then
		position3, position = position, position3
	elseif dot3 < dot2 and dot < dot2 then
		position, position2 = position2, position
	end

	local vector4 = position2 - position
	local vector5 = position3 - position
	local v3 = position3 - position2
	local cross = vector5:Cross(vector4)

	if cross.Magnitude < 1e-6 or v3.Magnitude < 1e-6 then
		if triangleVisibility[k] then
			wedge.Transparency = 1
			wedge2.Transparency = 1
			triangleVisibility[k] = false
		end
	else
		local unit = cross.Unit
		local unit2 = v3.Unit
		local unit3 = unit2:Cross(unit).Unit
		local v4 = math.abs((vector4:Dot(unit3)))
		wedge.Size = Vector3.new(0.006, math.max(0.001, v4), (math.max(0.001, (math.abs((vector4:Dot(unit2)))))))
		wedge2.Size = Vector3.new(0.006, math.max(0.001, v4), (math.max(0.001, (math.abs((vector5:Dot(unit2)))))))
		wedge.CFrame = CFrame.fromMatrix((position + position2) / 2, unit, unit3, unit2)
		wedge2.CFrame = CFrame.fromMatrix((position + position3) / 2, -unit, unit3, -unit2)

		if not triangleVisibility[k] then
			wedge.Transparency = 0
			wedge2.Transparency = 0
			triangleVisibility[k] = true
		end
	end
end

local function fallback(state) -- 2 equivalent calls inferred from this helper
	if not state.alive then
		return
	end

	state.surface = surface(state.solver, 12, 9)
	state.fallbackPending = true
	state.folder:SetAttribute("Renderer", "Triangles")
end

local FlagClothRenderer = {}

function FlagClothRenderer.beginFrame()
	v2 = 96
end

function FlagClothRenderer.new(solver, instance, ownerUserId)
	local v3 = {
		solver = solver,
		silk = instance,
		wedges = {},
		triangleVisibility = {},
		alive = true,
		originalSilkTransparency = instance.LocalTransparencyModifier
	}

	instance:SetAttribute("RCIClothOriginalLTM", v3.originalSilkTransparency)
	v3.folder = Instance.new("Folder")
	v3.folder.Name = "GuardSilkVisual"
	v3.folder:SetAttribute("Renderer", "Pending")
	v3.folder:SetAttribute("OwnerUserId", ownerUserId)
	v3.folder.Parent = workspace
	task.spawn(function()
		if not v3.alive then
			return
		end

		if os.clock() < v then
			fallback(v3) -- inferred equivalent call
		else
			local mesh = nil
			local flowingSilk = nil
			local success, result = pcall(function()
				mesh = AssetService:CreateEditableMesh()
				assert(mesh, "Editable mesh memory budget exhausted")
				local surface2 = surface(solver, 16, 12)
				local vertices = {}
				local normals = {}

				for k, point in surface2.points do
					vertices[k] = mesh:AddVertex(point.rest)
					normals[k] = mesh:AddNormal(Vector3.new(0, 0, 1))
				end

				for _, triangle2 in surface2.triangles do
					local v4 = mesh:AddTriangle(vertices[triangle2[1]], vertices[triangle2[2]], vertices[triangle2[3]])
					mesh:SetFaceNormals(v4, { normals[triangle2[1]], normals[triangle2[2]], normals[triangle2[3]] })
				end

				flowingSilk = AssetService:CreateMeshPartAsync(Content.fromObject(mesh))
				prepare(flowingSilk, instance.Color) -- inferred equivalent call
				flowingSilk.Name = "FlowingSilk"
				flowingSilk.DoubleSided = true
				flowingSilk.Transparency = 1

				if not v3.alive then
					return
				end

				local part = flowingSilk
				v3.mesh = mesh
				v3.part = part
				v3.vertices = vertices
				v3.normals = normals
				v3.surface = surface2
				flowingSilk.Parent = v3.folder
				v3.folder:SetAttribute("Renderer", "SmoothMesh")
			end)

			if not (success and v3.alive) then
				if flowingSilk then
					flowingSilk:Destroy()
				end

				if mesh then
					mesh:Destroy()
				end

				if not success then
					v = os.clock() + 30

					if v3.alive then
						v3.folder:SetAttribute("MeshFallbackReason", (tostring(result)))
					end
				end

				if v3.alive then
					fallback(v3) -- inferred equivalent call
				end
			end
		end
	end)
	return v3
end

function FlagClothRenderer:draw(cframe)
	if not (self.alive and self.surface) then
		return
	end

	if self.fallbackPending then
		local v3 = #self.surface.triangles * 2
		local v4 = math.min(48, v2, v3 - #self.wedges)
		v2 -= v4

		for _ = 1, v4 do
			local silk = Instance.new("WedgePart")
			silk.Name = "Silk"
			prepare(silk, self.silk.Color) -- inferred equivalent call
			silk.Transparency = 1

			silk.Material = Enum.Material.Neon
			silk.Parent = self.folder
			table.insert(self.wedges, silk)
		end

		if #self.wedges < v3 then
			return
		end

		self.fallbackPending = false
	end

	local color = self.silk.Color

	if color ~= self.color then
		self.color = color

		if self.part then
			self.part.Color = color
		end
	end

	local surface2 = self.surface
	updateSurface(surface2, self.solver)
	updateNormals(surface2)

	if self.mesh then
		for k, point in surface2.points do
			self.mesh:SetPosition(self.vertices[k], cframe:PointToObjectSpace(point.position))
			local normal = surface2.normals[k]
			self.mesh:SetNormal(
				self.normals[k],
				normal.Magnitude > 1e-6 and cframe:VectorToObjectSpace(normal.Unit) or Vector3.new(0, 0, 1)
			)
		end

		self.part.CFrame = cframe

		if not self.visible then
			self.part.Transparency = 0
		end
	else
		local sunDirection = Lighting:GetSunDirection()
		local v3 = math.clamp(sunDirection.Y * 3, 0, 1) * 0.55 + 0.45

		for k, triangle2 in surface2.triangles do
			local wedge = self.wedges[k * 2 - 1]
			local wedge2 = self.wedges[k * 2]
			triangle(
				surface2.points[triangle2[1]].position,
				surface2.points[triangle2[2]].position,
				surface2.points[triangle2[3]].position,
				wedge,
				wedge2,
				self.triangleVisibility,
				k
			)
			local v4 = surface2.normals[triangle2[1]] + surface2.normals[triangle2[2]] + surface2.normals[triangle2[3]]
			local v5 = (0.45 + 0.09 * (v4.Magnitude > 1e-6 and math.abs((v4.Unit:Dot(sunDirection))) or 0)) * v3
			local color2 = Color3.new(color.R * v5, color.G * v5, color.B * v5)
			wedge.Color = color2
			wedge2.Color = color2
		end
	end

	self.visible = true

	if self.silk.LocalTransparencyModifier ~= 1 then
		self.silk.LocalTransparencyModifier = 1
	end
end

function FlagClothRenderer:destroy(p)
	if not self.alive then
		return
	end

	self.alive = false
	self.silk.LocalTransparencyModifier = p and 1 or self.originalSilkTransparency
	self.silk:SetAttribute("RCIClothOriginalLTM", nil)
	self.folder:Destroy()

	if self.mesh then
		self.mesh:Destroy()
	end
end

return FlagClothRenderer