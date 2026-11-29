local Players = game:GetService("Players")

local CurrentCamera = game.Workspace.CurrentCamera

local min = math.min
local tan = math.tan
local rad = math.rad

local newRay = Ray.new

local function getTotalTransparency(trussPart) -- 1 equivalent call inferred from this helper
	return 1 - (1 - trussPart.Transparency) * (1 - trussPart.LocalTransparencyModifier)
end

local function eraseFromEnd(list, p) -- 3 equivalent calls inferred from this helper
	for i = #list, p + 1, -1 do
		list[i] = nil
	end
end

local v = nil
local v2 = nil
local function updateProjection()
	local v3 = rad(CurrentCamera.FieldOfView)
	local viewportSize = CurrentCamera.ViewportSize
	local v4 = viewportSize.X / viewportSize.Y

	v2 = tan(v3 / 2) * 2
	v = v4 * v2
end

CurrentCamera:GetPropertyChangedSignal("FieldOfView"):Connect(updateProjection)
CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateProjection)
local fieldOfView = rad(CurrentCamera.FieldOfView)
local ViewportSize = CurrentCamera.ViewportSize
local v3 = ViewportSize.X / ViewportSize.Y

v2 = tan(fieldOfView / 2) * 2
v = v3 * v2

local NearPlaneZ = CurrentCamera.NearPlaneZ
CurrentCamera:GetPropertyChangedSignal("NearPlaneZ"):Connect(function()
	NearPlaneZ = CurrentCamera.NearPlaneZ
end)

local v4 = {}
local v5 = {}

local function refreshIgnoreList() -- 4 equivalent calls inferred from this helper
	local v6 = 1
	v4 = {}

	for _, v7 in pairs(v5) do
		v4[v6] = v7
		v6 += 1
	end
end

local function playerAdded(player)
	local function characterAdded(character) -- 1 equivalent call inferred from this helper
		v5[player] = character
		refreshIgnoreList() -- inferred equivalent call
	end
	local function characterRemoving()
		v5[player] = nil
		refreshIgnoreList() -- inferred equivalent call
	end

	player.CharacterAdded:Connect(characterAdded)
	player.CharacterRemoving:Connect(characterRemoving)

	if player.Character then
		characterAdded(player.Character) -- inferred equivalent call
	end
end

local function playerRemoving(p)
	v5[p] = nil
	refreshIgnoreList() -- inferred equivalent call
end

Players.PlayerAdded:Connect(playerAdded)
Players.PlayerRemoving:Connect(playerRemoving)

for _, v6 in ipairs(Players:GetPlayers()) do
	playerAdded(v6)
end

refreshIgnoreList() -- inferred equivalent call
local rootPart = nil
local v6 = nil

CurrentCamera:GetPropertyChangedSignal("CameraSubject"):Connect(function()
	local cameraSubject = CurrentCamera.CameraSubject

	if cameraSubject:IsA("Humanoid") then
		v6 = cameraSubject.RootPart
	elseif cameraSubject:IsA("BasePart") then
		v6 = cameraSubject
	else
		v6 = nil
	end
end)

local function canOcclude(trussPart) -- 1 equivalent call inferred from this helper
	local v7

	if getTotalTransparency(trussPart) < 0.25 then -- inferred equivalent call
		v7 = trussPart.CanCollide

		if v7 then
			if rootPart == (trussPart:GetRootPart() or trussPart) then
				return false
			end

			return not trussPart:IsA("TrussPart")
		end
	else
		return false
	end

	return v7
end

local v7 = {
	Vector2.new(0.4, 0),
	Vector2.new(-0.4, 0),
	Vector2.new(0, -0.4),
	Vector2.new(0, 0.4),
	Vector2.new(0, 0.2)
}

local function getCollisionPoint(p, p2)
	local count = #v4

	while true do
		local part, v8 = workspace:FindPartOnRayWithIgnoreList(newRay(p, p2), v4, false, true)

		if part then
			if part.CanCollide then
				eraseFromEnd(v4, count) -- inferred equivalent call
				return v8, true
			end

			v4[#v4 + 1] = part
		end

		if not part then
			eraseFromEnd(v4, count) -- inferred equivalent call
			return p + p2, false
		end
	end
end

local function queryPoint(p, p2, p3, p4)
	debug.profilebegin("queryPoint")

	local v8 = #v4

	local v9 = p3 + NearPlaneZ
	local v10 = p + p2 * v9
	local v11 = p
	local count = 0
	local v12 = 1e999
	local v13 = 1e999

	repeat
		local part, v14 = workspace:FindPartOnRayWithIgnoreList(newRay(v11, v10 - v11), v4, false, true)
		count += 1

		if part then
			local v15 = count >= 64

			if canOcclude(part) or v15 then -- inferred equivalent call
				local v16 = { part }
				local part2 = workspace:FindPartOnRayWithWhitelist(newRay(v10, v14 - v10), v16, true)

				local magnitude = (v14 - p).Magnitude

				if part2 and not v15 then
					local v17

					if p4 then
						v17 = workspace:FindPartOnRayWithWhitelist(newRay(p4, v10 - p4), v16, true)
							or workspace:FindPartOnRayWithWhitelist(newRay(v10, p4 - v10), v16, true)
					else
						v17 = false
					end

					if v17 then
						v12 = magnitude
					elseif v9 < v13 then
						v13 = magnitude
					end
				else
					v12 = magnitude
				end
			end

			v4[#v4 + 1] = part
			v11 = v14 - p2 * 0.001
		end
	until v12 < 1e999 or not part

	eraseFromEnd(v4, v8) -- inferred equivalent call
	debug.profileend()
	return v13 - NearPlaneZ, v12 - NearPlaneZ
end

local function queryViewport(data, p)
	debug.profilebegin("queryViewport")

	local p2 = data.p
	local rightVector = data.rightVector
	local upVector = data.upVector
	local v8 = -data.lookVector

	local viewportSize = CurrentCamera.ViewportSize
	local v9 = 1e999
	local v10 = 1e999

	for i = 0, 1 do
		local v11 = rightVector * ((i - 0.5) * v)

		for j = 0, 1 do
			local v12 = upVector * ((j - 0.5) * v2)

			local v13, v14 = queryPoint(
				p2 + NearPlaneZ * (v11 + v12),
				v8,
				p,
				CurrentCamera:ViewportPointToRay(viewportSize.x * i, viewportSize.y * j).Origin
			)

			if v14 < v9 then
				v9 = v14
			end

			if v13 < v10 then
				v10 = v13
			end
		end
	end

	debug.profileend()

	return v10, v9
end

local function testPromotion(data, p, data2): boolean
	debug.profilebegin("testPromotion")

	local p2 = data.p
	local rightVector = data.rightVector
	local upVector = data.upVector
	local v8 = -data.lookVector

	debug.profilebegin("extrapolate")

	local magnitude = (getCollisionPoint(p2, data2.posVelocity * 1.25) - p2).Magnitude

	local magnitude2 = data2.posVelocity.magnitude

	for i = 0, min(1.25, data2.rotVelocity.magnitude + magnitude / magnitude2), 0.0625 do
		local extrapolate = data2.extrapolate(i)

		if p <= queryPoint(extrapolate.p, -extrapolate.lookVector, p) then
			return false
		end
	end

	debug.profileend()

	debug.profilebegin("testOffsets")

	for _, v9 in ipairs(v7) do
		local collisionPoint = getCollisionPoint(p2, rightVector * v9.x + upVector * v9.y)

		if queryPoint(collisionPoint, (p2 + v8 * p - collisionPoint).Unit, p) == 1e999 then
			return false
		end
	end

	debug.profileend()

	debug.profileend()
	return true
end

local function Popper(p, p2, p3)
	debug.profilebegin("popper")

	rootPart = v6 and v6:GetRootPart() or v6

	local v8, v9 = queryViewport(p, p2)

	if not (v9 < p2) then
		v9 = p2
	end

	if v8 < v9 and testPromotion(p, p2, p3) then
		v9 = v8
	end

	rootPart = nil

	debug.profileend()
	return v9
end

return Popper