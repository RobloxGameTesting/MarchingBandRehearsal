function CreateLightning()
	repeat
		wait()
	until #game.Players:GetPlayers() > 0

	math.randomseed(tick())
	local lightning = Instance.new("Model")
	lightning.Name = "Lightning"

	local lightning2 = game.ReplicatedStorage.WeatherResources.Parts.Lightning

	local clone = script.LightningScript:clone()
	clone.Disabled = false
	clone.Parent = lightning

	function GetPosition()
		local v = game.Players:GetPlayers()[math.random(1, #game.Players:GetPlayers())]

		if v.Character:FindFirstChild("Torso") then
			return v.Character.Torso.Position
		end

		if v.Character:FindFirstChild("UpperTorso") then
			return v.Character.UpperTorso.Position
		end

		GetPosition()
	end

	local v = GetPosition()
	local v2

	repeat
		v2 = math.random(-1, 1)
	until v2 ~= 0

	local v3

	repeat
		v3 = math.random(-1, 1)
	until v3 ~= 0

	local v4, v5

	if math.random(0, 10) == 5 then
		v4 = 0
		v5 = 0
	else
		v4 = 200
		v5 = 200
	end

	local v6 = Vector3.new(v.x + v2 * math.random(v4, 2000), v.y + 600, v.z + v3 * math.random(v5, 2000))
	local v7 = 800
	local v8 = true
	local count = 0

	while v7 > 0 and v8 and count < 40 do
		count += 1

		local v9 = v6 + Vector3.new(math.random(-20, 20), math.random(-40, -5), math.random(-20, 20))
		local partsInRegion3 = game.Workspace:FindPartsInRegion3(
			Region3.new(v6 - Vector3.new(10, 40, 10), v6 + Vector3.new(10, -5, 10)),
			nil,
			100
		)

		if partsInRegion3 and #partsInRegion3 > 0 then
			for _, v10 in ipairs(partsInRegion3) do
				if v10 and v10.Position.y > v9.y then
					v9 = v10.Position
				end
			end
		end

		local _magnitude = (v6 - v9).magnitude
		local partOnRay, position = game.Workspace:FindPartOnRay(Ray.new(v6, v9 - v6))

		if partOnRay ~= nil and position ~= nil then
			local explosion = Instance.new("Explosion")
			explosion.BlastRadius = 50
			explosion.BlastPressure = 20000000000
			explosion.ExplosionType = Enum.ExplosionType.NoCraters
			explosion.Position = position
			explosion.Parent = lightning
			v8 = false
		end

		if position ~= nil then
			v9 = position
		end

		v7 = v9.y
		local clone2 = lightning2:Clone()
		local magnitude = (v6 - v9).magnitude
		clone2.Size = Vector3.new(3, magnitude, 3)
		clone2.CFrame = CFrame.new(v6, v9) * CFrame.Angles(1.5707963267948966, 0, 0) * CFrame.new(0, -magnitude / 2, 0)
		clone2.Parent = lightning
		v6 = v9
	end

	lightning.Parent = game.Workspace
end

return CreateLightning