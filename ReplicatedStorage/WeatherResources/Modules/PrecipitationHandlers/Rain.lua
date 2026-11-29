local color = Color3.new(1, 1, 1)

local numberSequence = NumberSequence.new(10)
local numberRange = NumberRange.new(0.8)

local numberSequence2 = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 5.33, 2.75),
	NumberSequenceKeypoint.new(1, 5.33, 2.75)
})

local numberRange2 = NumberRange.new(0.8)
local numberRange3 = NumberRange.new(0, 360)

local numberSequence3 = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(0.4, 3),
	NumberSequenceKeypoint.new(1, 0)
})

local numberRange4 = NumberRange.new(0.1, 0.15)
local numberRange5 = NumberRange.new(0, 360)

local vector2 = Vector2.new(10, 10)

local collisionMode = { None = 0, Whitelist = 1, Blacklist = 2, Function = 3 }

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local numberValue = Instance.new("NumberValue")
numberValue.Value = 1

local v = collisionMode.None

local newVector3 = Vector3.new
local numberSequenceKeypoint = NumberSequenceKeypoint.new(0, 1, 0)
local numberSequenceKeypoint2 = NumberSequenceKeypoint.new(1, 1, 0)

local v2 = {}
local volume2 = 0
local v3 = nil
local v4 = nil
local connections = {}
local vector = Vector3.new(0, -1, 0)
local v5 = nil
local v6 = true
local v7 = 1
local v8 = 1
local v9 = 0
local v10 = 0

for _, v11 in pairs({
	Vector3.new(0.14142136, 0, 0.14142136),
	Vector3.new(-0.14142136, 0, 0.14142136),
	Vector3.new(-0.14142136, 0, -0.14142136),
	Vector3.new(0.14142136, 0, -0.14142136),
	Vector3.new(0.4, 0, 0),
	Vector3.new(0.28284273, 0, 0.28284273),
	Vector3.new(2.4492937e-17, 0, 0.4),
	Vector3.new(-0.28284273, 0, 0.28284273),
	Vector3.new(-0.4, 0, 4.8985874e-17),
	Vector3.new(-0.28284273, 0, -0.28284273),
	Vector3.new(-7.3478805e-17, 0, -0.4),
	Vector3.new(0.28284273, 0, -0.28284273),
	Vector3.new(0.6, 0, 0),
	Vector3.new(0.4854102, 0, 0.35267115),
	Vector3.new(0.1854102, 0, 0.57063395),
	Vector3.new(-0.1854102, 0, 0.57063395),
	Vector3.new(-0.4854102, 0, 0.35267115),
	Vector3.new(-0.6, 0, 7.347881e-17),
	Vector3.new(-0.4854102, 0, -0.35267115),
	Vector3.new(-0.1854102, 0, -0.57063395),
	Vector3.new(0.1854102, 0, -0.57063395),
	Vector3.new(0.4854102, 0, -0.35267115),
	Vector3.new(0.77274066, 0, 0.20705524),
	Vector3.new(0.56568545, 0, 0.56568545),
	Vector3.new(0.20705524, 0, 0.77274066),
	Vector3.new(-0.20705524, 0, 0.77274066),
	Vector3.new(-0.56568545, 0, 0.56568545),
	Vector3.new(-0.77274066, 0, 0.20705524),
	Vector3.new(-0.77274066, 0, -0.20705524),
	Vector3.new(-0.56568545, 0, -0.56568545),
	Vector3.new(-0.20705524, 0, -0.77274066),
	Vector3.new(0.20705524, 0, -0.77274066),
	Vector3.new(0.56568545, 0, -0.56568545),
	Vector3.new(0.77274066, 0, -0.20705524)
}) do
	table.insert(v2, v11 * 35)
end

table.sort(v2, function(a, b): boolean
	return a.magnitude < b.magnitude
end)

local __rainSoundGroup = Instance.new("SoundGroup")
__rainSoundGroup.Name = "__RainSoundGroup"
__rainSoundGroup.Volume = 0.2
__rainSoundGroup.Archivable = false

local rainSound = Instance.new("Sound")
rainSound.Name = "RainSound"
rainSound.Volume = volume2
rainSound.SoundId = "rbxassetid://1516791621"
rainSound.Looped = true
rainSound.SoundGroup = __rainSoundGroup
rainSound.Parent = __rainSoundGroup
rainSound.Archivable = false

local __rainEmitter = Instance.new("Part")
__rainEmitter.Transparency = 1
__rainEmitter.Anchored = true
__rainEmitter.CanCollide = false
__rainEmitter.Locked = false
__rainEmitter.Archivable = false
__rainEmitter.TopSurface = Enum.SurfaceType.Smooth
__rainEmitter.BottomSurface = Enum.SurfaceType.Smooth
__rainEmitter.Name = "__RainEmitter"
__rainEmitter.Size = Vector3.new(0.05, 0.05, 0.05)
__rainEmitter.Archivable = false

local rainStraight = Instance.new("ParticleEmitter")
rainStraight.Name = "RainStraight"
rainStraight.LightEmission = 0.05
rainStraight.LightInfluence = 0.9
rainStraight.Size = numberSequence
rainStraight.Texture = "rbxassetid://1822883048"
rainStraight.LockedToPart = true
rainStraight.Enabled = false
rainStraight.Lifetime = numberRange
rainStraight.Rate = 600
rainStraight.Speed = NumberRange.new(60)
rainStraight.EmissionDirection = Enum.NormalId.Bottom
rainStraight.Parent = __rainEmitter

local rainTopDown = Instance.new("ParticleEmitter")
rainTopDown.Name = "RainTopDown"
rainTopDown.LightEmission = 0.05
rainTopDown.LightInfluence = 0.9
rainTopDown.Size = numberSequence2
rainTopDown.Texture = "rbxassetid://1822856633"
rainTopDown.LockedToPart = true
rainTopDown.Enabled = false
rainTopDown.Rotation = numberRange3
rainTopDown.Lifetime = numberRange2
rainTopDown.Rate = 600
rainTopDown.Speed = NumberRange.new(60)
rainTopDown.EmissionDirection = Enum.NormalId.Bottom
rainTopDown.Parent = __rainEmitter

local v11 = {}
local v12 = {}

for _ = 1, 20 do
	local __rainSplashAttachment = Instance.new("Attachment")
	__rainSplashAttachment.Name = "__RainSplashAttachment"
	local rainSplash = Instance.new("ParticleEmitter")
	rainSplash.LightEmission = 0.05
	rainSplash.LightInfluence = 0.9
	rainSplash.Size = numberSequence3
	rainSplash.Texture = "rbxassetid://1822856633"
	rainSplash.Rotation = numberRange5
	rainSplash.Lifetime = numberRange4
	rainSplash.Transparency = NumberSequence.new({
		numberSequenceKeypoint,
		NumberSequenceKeypoint.new(0.25, 0.6, 0),
		NumberSequenceKeypoint.new(0.75, 0.6, 0),
		numberSequenceKeypoint2
	})

	rainSplash.Enabled = false
	rainSplash.Rate = 0
	rainSplash.Speed = NumberRange.new(0)
	rainSplash.Name = "RainSplash"
	rainSplash.Parent = __rainSplashAttachment
	__rainSplashAttachment.Archivable = false
	table.insert(v11, __rainSplashAttachment)

	local __rainOccludedAttachment = Instance.new("Attachment")
	__rainOccludedAttachment.Name = "__RainOccludedAttachment"
	local clone = __rainEmitter.RainStraight:Clone()
	clone.Speed = NumberRange.new(70, 100)
	clone.SpreadAngle = vector2
	clone.LockedToPart = false
	clone.Enabled = false
	clone.Parent = __rainOccludedAttachment
	local clone2 = __rainEmitter.RainTopDown:Clone()
	clone2.Speed = NumberRange.new(70, 100)
	clone2.SpreadAngle = vector2
	clone2.LockedToPart = false
	clone2.Enabled = false
	clone2.Parent = __rainOccludedAttachment
	__rainOccludedAttachment.Archivable = false
	table.insert(v12, __rainOccludedAttachment)
end

local v13 = { __rainEmitter }

local v14 = {
	[collisionMode.None] = function(p, p2)
		return workspace:FindPartOnRayWithIgnoreList(
			p,
			p2 and { __rainEmitter, Players.LocalPlayer and Players.LocalPlayer.Character } or v13
		)
	end,
	[collisionMode.Blacklist] = function(p)
		return workspace:FindPartOnRayWithIgnoreList(p, v3)
	end,
	[collisionMode.Whitelist] = function(p)
		return workspace:FindPartOnRayWithWhitelist(p, v3)
	end,
	[collisionMode.Function] = function(p)
		local v14 = p.Origin + p.Direction

		while p.Direction.magnitude > 0.001 do
			local part, v15, v16, v17 = workspace:FindPartOnRayWithIgnoreList(p, v13)

			if part and not v4(part) then
				local v18 = v15 + p.Direction.Unit * 0.001
				p = Ray.new(v18, v14 - v18)
			else
				return part, v15, v16, v17
			end
		end
	end
}

local v15 = v14[v]

local function connectLoop()
	local random = Random.new()

	local flag = true
	local v16 = 6

	table.insert(connections, RunService.RenderStepped:connect(function()
		local v17, _ = v15(Ray.new(workspace.CurrentCamera.CFrame.p, -vector * 1000), true)

		if v5 and not (workspace.CurrentCamera.CFrame.p.y <= v5) or v17 then
			__rainEmitter.RainStraight.Enabled = false
			__rainEmitter.RainTopDown.Enabled = false

			flag = true
		else
			if volume2 < 1 and not v6 then
				volume2 = 1
				TweenService:Create(rainSound, TweenInfo.new(0.5), { Volume = 1 }):Play()
			end

			v16 = 6

			local v18 = math.abs((workspace.CurrentCamera.CFrame.lookVector:Dot(vector)))

			local p = workspace.CurrentCamera.CFrame.p
			local cross = workspace.CurrentCamera.CFrame.lookVector:Cross(-vector)
			local unit = cross.magnitude > 0.001 and cross.unit or -vector
			local unit2 = vector:Cross(unit).unit

			__rainEmitter.Size = newVector3(40, 40, (1 - v18) * 60 + 40)

			__rainEmitter.CFrame = CFrame.new(
				p.x,
				p.y,
				p.z,
				unit.x,
				-vector.x,
				unit2.x,
				unit.y,
				-vector.y,
				unit2.y,
				unit.z,
				-vector.z,
				unit2.z
			) + (1 - v18) * workspace.CurrentCamera.CFrame.lookVector * __rainEmitter.Size.Z / 3 - v18 * vector * 20

			__rainEmitter.RainStraight.Enabled = true
			__rainEmitter.RainTopDown.Enabled = true

			flag = false
		end
	end))

	local stepped = RunService:IsRunning() and RunService.Stepped or RunService.RenderStepped
	table.insert(connections, stepped:connect(function()
		v16 += 1

		if v16 >= 6 then
			local v17 = math.abs((workspace.CurrentCamera.CFrame.lookVector:Dot(vector)))

			local numberSequence4 = NumberSequence.new({
				numberSequenceKeypoint,
				NumberSequenceKeypoint.new(0.25, (1 - v17) * v7 + v17, 0),
				NumberSequenceKeypoint.new(0.75, (1 - v17) * v7 + v17, 0),
				numberSequenceKeypoint2
			})

			local numberSequence5 = NumberSequence.new({
				numberSequenceKeypoint,
				NumberSequenceKeypoint.new(0.25, v17 * v8 + (1 - v17), 0),
				NumberSequenceKeypoint.new(0.75, v17 * v8 + (1 - v17), 0),
				numberSequenceKeypoint2
			})

			local v18 = workspace.Camera.CFrame:inverse() * (workspace.Camera.CFrame.p - vector)
			local numberRange6 = NumberRange.new((math.deg((math.atan2(-v18.x, v18.y)))))

			if flag then
				for _, v19 in pairs(v12) do
					v19.RainStraight.Transparency = numberSequence4
					v19.RainStraight.Rotation = numberRange6
					v19.RainTopDown.Transparency = numberSequence5
				end

				if not v6 then
					local v19

					if v5 and not (workspace.CurrentCamera.CFrame.p.y <= v5) then
						v19 = 0
					else
						local v20 = -vector * 1000
						local v21 = 35

						for i = 1, #v2 do
							if not v15(Ray.new(workspace.CurrentCamera.CFrame * v2[i], v20), true) then
								v21 = v2[i].magnitude
								break
							end
						end

						v19 = 1 - v21 / 35
					end

					if math.abs(v19 - volume2) > 0.01 then
						volume2 = v19
						TweenService:Create(rainSound, TweenInfo.new(1), { Volume = volume2 }):Play()
					end
				end
			else
				__rainEmitter.RainStraight.Transparency = numberSequence4
				__rainEmitter.RainStraight.Rotation = numberRange6
				__rainEmitter.RainTopDown.Transparency = numberSequence5
			end

			v16 = 0
		end

		local p = workspace.CurrentCamera.CFrame.p
		local cross = workspace.CurrentCamera.CFrame.lookVector:Cross(-vector)
		local unit = cross.magnitude > 0.001 and cross.unit or -vector
		local unit2 = vector:Cross(unit).unit
		local cframe = CFrame.new(
			p.x,
			p.y,
			p.z,
			unit.x,
			-vector.x,
			unit2.x,
			unit.y,
			-vector.y,
			unit2.y,
			unit.z,
			-vector.z,
			unit2.z
		)

		local v17 = vector * 550

		for i = 1, v9 do
			local v18 = v11[i]
			local v19 = v12[i]

			local number = random:NextNumber(-100, 100)
			local number2 = random:NextNumber(-100, 100)
			local v20, v21, v22 = v15(Ray.new(cframe * newVector3(number, 500, number2), v17))

			if v20 then
				v18.Position = v21 + v22 * 0.5
				v18.RainSplash:Emit(1)

				if flag then
					local v23 = v21 - vector * 50

					if v5 then
						local y = v23.Y

						if v5 < y and vector.Y < 0 then
							v23 += vector * (v5 - v23.Y) / vector.Y
						end
					end

					v19.CFrame = cframe - cframe.p + v23
					v19.RainStraight:Emit(v10)
					v19.RainTopDown:Emit(v10)
				end
			elseif flag then
				local v23 = cframe * newVector3(number, random:NextNumber(20, 100), number2)

				if v5 then
					local y = v23.Y

					if v5 < y and vector.Y < 0 then
						v23 += vector * (v5 - v23.Y) / vector.Y
					end
				end

				v19.CFrame = cframe - cframe.p + v23
				v19.RainStraight:Emit(v10)
				v19.RainTopDown:Emit(v10)
			end
		end
	end))
end

local function disconnectLoop()
	if #connections > 0 then
		for _, connection in pairs(connections) do
			connection:disconnect()
		end

		connections = {}
	end
end

local function disableSound(tweenInfo)
	volume2 = 0
	local tween = TweenService:Create(rainSound, tweenInfo, { Volume = 0 })
	tween.Completed:connect(function(p)
		if p == Enum.PlaybackState.Completed then
			rainSound:Stop()
		end

		tween:Destroy()
	end)
	tween:Play()
end

local function disable() -- 2 equivalent calls inferred from this helper
	disconnectLoop()

	__rainEmitter.RainStraight.Enabled = false
	__rainEmitter.RainTopDown.Enabled = false
	__rainEmitter.Size = Vector3.new(0.05, 0.05, 0.05)

	if not v6 then
		disableSound(TweenInfo.new(1))
	end
end

local function makeProperty(className, color2, callback) -- 7 equivalent calls inferred from this helper
	local instance = Instance.new(className)

	if color2 then
		instance.Value = color2
	end

	instance.Changed:connect(callback)
	callback(instance.Value)
	return instance
end

local function fn(p)
	local colorSequence = ColorSequence.new(p)

	__rainEmitter.RainStraight.Color = colorSequence
	__rainEmitter.RainTopDown.Color = colorSequence

	for _, v16 in pairs(v11) do
		v16.RainSplash.Color = colorSequence
	end

	for _, v16 in pairs(v12) do
		v16.RainStraight.Color = colorSequence
		v16.RainTopDown.Color = colorSequence
	end
end

local property = makeProperty("Color3Value", color, fn) -- inferred equivalent call

local function updateTransparency(p)
	local v16 = (1 - p) * (1 - numberValue.Value)
	local v17 = 1 - v16

	v7 = 0.7 * v16 + v17
	v8 = 0.85 * v16 + v17

	local numberSequence4 = NumberSequence.new({
		numberSequenceKeypoint,
		NumberSequenceKeypoint.new(0.25, v16 * 0.6 + v17, 0),
		NumberSequenceKeypoint.new(0.75, v16 * 0.6 + v17, 0),
		numberSequenceKeypoint2
	})

	for _, v18 in pairs(v11) do
		v18.RainSplash.Transparency = numberSequence4
	end
end

local property2 = makeProperty("NumberValue", 0, updateTransparency) -- inferred equivalent call
numberValue.Changed:connect(updateTransparency)

local function fn2(p)
	__rainEmitter.RainStraight.Speed = NumberRange.new(p * 60)
	__rainEmitter.RainTopDown.Speed = NumberRange.new(p * 60)
end

local property3 = makeProperty("NumberValue", 1, fn2) -- inferred equivalent call

local function fn3(p)
	__rainEmitter.RainStraight.Rate = 600 * p
	__rainEmitter.RainTopDown.Rate = 600 * p

	v10 = math.ceil(2 * p)
	v9 = 20 * p
end

local property4 = makeProperty("NumberValue", 1, fn3) -- inferred equivalent call

local function fn4(lightEmission)
	__rainEmitter.RainStraight.LightEmission = lightEmission
	__rainEmitter.RainTopDown.LightEmission = lightEmission

	for _, v16 in pairs(v12) do
		v16.RainStraight.LightEmission = lightEmission
		v16.RainTopDown.LightEmission = lightEmission
	end

	for _, v16 in pairs(v11) do
		v16.RainSplash.LightEmission = lightEmission
	end
end

local property5 = makeProperty("NumberValue", 0.05, fn4) -- inferred equivalent call

local function fn5(lightInfluence)
	__rainEmitter.RainStraight.LightInfluence = lightInfluence
	__rainEmitter.RainTopDown.LightInfluence = lightInfluence

	for _, v16 in pairs(v12) do
		v16.RainStraight.LightInfluence = lightInfluence
		v16.RainTopDown.LightInfluence = lightInfluence
	end

	for _, v16 in pairs(v11) do
		v16.RainSplash.LightInfluence = lightInfluence
	end
end

local property6 = makeProperty("NumberValue", 0.9, fn5) -- inferred equivalent call

local function fn6(p)
	if p.magnitude > 0.001 then
		vector = p.unit
	end
end

local property7 = makeProperty("Vector3Value", Vector3.new(0, -1, 0), fn6) -- inferred equivalent call
local Rain = {}
Rain.CollisionMode = collisionMode

function Rain.Enable(_, tweenInfo)
	if tweenInfo ~= nil and typeof(tweenInfo) ~= "TweenInfo" then
		error("bad argument #1 to 'Enable' (TweenInfo expected, got " .. typeof(tweenInfo) .. ")", 2)
	end

	disconnectLoop()

	__rainEmitter.RainStraight.Enabled = true
	__rainEmitter.RainTopDown.Enabled = true
	__rainEmitter.Parent = workspace.CurrentCamera

	for i = 1, 20 do
		v11[i].Parent = workspace.Terrain
		v12[i].Parent = workspace.Terrain
	end

	if RunService:IsRunning() then
		__rainSoundGroup.Parent = game:GetService("SoundService")
	end

	connectLoop()

	if tweenInfo then
		TweenService:Create(numberValue, tweenInfo, { Value = 0 }):Play()
	else
		numberValue.Value = 0
	end

	if not rainSound.Playing then
		rainSound:Play()
		rainSound.TimePosition = math.random() * rainSound.TimeLength
	end

	v6 = false
end

function Rain.Disable(_, tweenInfo)
	if tweenInfo ~= nil and typeof(tweenInfo) ~= "TweenInfo" then
		error("bad argument #1 to 'Disable' (TweenInfo expected, got " .. typeof(tweenInfo) .. ")", 2)
	end

	if tweenInfo then
		local tween = TweenService:Create(numberValue, tweenInfo, { Value = 1 })
		tween.Completed:connect(function(p)
			if p == Enum.PlaybackState.Completed then
				disable() -- inferred equivalent call
			end

			tween:Destroy()
		end)
		tween:Play()

		disableSound(tweenInfo)
	else
		numberValue.Value = 1
		disable() -- inferred equivalent call
	end

	v6 = true
end

function Rain.SetColor(_, p, tweenInfo)
	if typeof(p) == "Color3" then
		if tweenInfo ~= nil and typeof(tweenInfo) ~= "TweenInfo" then
			error("bad argument #2 to 'SetColor' (TweenInfo expected, got " .. typeof(tweenInfo) .. ")", 2)
		end
	else
		error("bad argument #1 to 'SetColor' (Color3 expected, got " .. typeof(p) .. ")", 2)
	end

	if tweenInfo then
		TweenService:Create(property, tweenInfo, { Value = p }):Play()
	else
		property.Value = p
	end
end

local function makeRatioSetter(p, property8) -- 5 equivalent calls inferred from this helper
	return function(_, value, tweenInfo)
		if typeof(value) == "number" then
			if tweenInfo ~= nil and typeof(tweenInfo) ~= "TweenInfo" then
				error("bad argument #2 to '" .. p .. "' (TweenInfo expected, got " .. typeof(tweenInfo) .. ")", 2)
			end
		else
			error("bad argument #1 to '" .. p .. "' (number expected, got " .. typeof(value) .. ")", 2)
		end

		local v16 = math.clamp(value, 0, 1)

		if tweenInfo then
			TweenService:Create(property8, tweenInfo, { Value = v16 }):Play()
		else
			property8.Value = v16
		end
	end
end

Rain.SetTransparency = makeRatioSetter("SetTransparency", property2) -- inferred equivalent call
Rain.SetSpeedRatio = makeRatioSetter("SetSpeedRatio", property3) -- inferred equivalent call
Rain.SetIntensityRatio = makeRatioSetter("SetIntensityRatio", property4) -- inferred equivalent call
Rain.SetLightEmission = makeRatioSetter("SetLightEmission", property5) -- inferred equivalent call
Rain.SetLightInfluence = makeRatioSetter("SetLightInfluence", property6) -- inferred equivalent call

function Rain.SetVolume(_, volume, tweenInfo)
	if typeof(volume) == "number" then
		if tweenInfo ~= nil and typeof(tweenInfo) ~= "TweenInfo" then
			error("bad argument #2 to 'SetVolume' (TweenInfo expected, got " .. typeof(tweenInfo) .. ")", 2)
		end
	else
		error("bad argument #1 to 'SetVolume' (number expected, got " .. typeof(volume) .. ")", 2)
	end

	if tweenInfo then
		TweenService:Create(__rainSoundGroup, tweenInfo, { Volume = volume }):Play()
	else
		__rainSoundGroup.Volume = volume
	end
end

function Rain.SetDirection(_, p, tweenInfo)
	if typeof(p) == "Vector3" then
		if tweenInfo ~= nil and typeof(tweenInfo) ~= "TweenInfo" then
			error("bad argument #2 to 'SetDirection' (TweenInfo expected, got " .. typeof(tweenInfo) .. ")", 2)
		end
	else
		error("bad argument #1 to 'SetDirection' (Vector3 expected, got " .. typeof(p) .. ")", 2)
	end

	if not (p.unit.magnitude > 0) then
		warn("Attempt to set rain direction to a zero-length vector, falling back on default direction = (" .. tostring(Vector3.new(0, -1, 0)) .. ")")
		p = Vector3.new(0, -1, 0)
	end

	if tweenInfo then
		TweenService:Create(property7, tweenInfo, { Value = p }):Play()
	else
		property7.Value = p
	end
end

function Rain.SetCeiling(_, value)
	if value ~= nil and typeof(value) ~= "number" then
		error("bad argument #1 to 'SetCeiling' (number expected, got " .. typeof(value) .. ")", 2)
	end

	v5 = value
end

function Rain.SetStraightTexture(_, texture)
	if typeof(texture) ~= "string" then
		error("bad argument #1 to 'SetStraightTexture' (string expected, got " .. typeof(texture) .. ")", 2)
	end

	__rainEmitter.RainStraight.Texture = texture

	for _, v16 in pairs(v12) do
		v16.RainStraight.Texture = texture
	end
end

function Rain.SetTopDownTexture(_, texture)
	if typeof(texture) ~= "string" then
		error("bad argument #1 to 'SetStraightTexture' (string expected, got " .. typeof(texture) .. ")", 2)
	end

	__rainEmitter.RainTopDown.Texture = texture

	for _, v16 in pairs(v12) do
		v16.RainTopDown.Texture = texture
	end
end

function Rain.SetSplashTexture(_, texture)
	if typeof(texture) ~= "string" then
		error("bad argument #1 to 'SetStraightTexture' (string expected, got " .. typeof(texture) .. ")", 2)
	end

	for _, v16 in pairs(v11) do
		v16.RainSplash.Texture = texture
	end
end

function Rain.SetSoundId(_, soundId)
	if typeof(soundId) ~= "string" then
		error("bad argument #1 to 'SetSoundId' (string expected, got " .. typeof(soundId) .. ")", 2)
	end

	rainSound.SoundId = soundId
end

function Rain.SetCollisionMode(_, p, value)
	if p == collisionMode.None then
		v3 = nil
		v4 = nil
	elseif p == collisionMode.Blacklist then
		if typeof(value) == "Instance" then
			v3 = { value, __rainEmitter }
		elseif typeof(value) == "table" then
			for i = 1, #value do
				if typeof(value[i]) ~= "Instance" then
					error(
						"bad argument #2 to 'SetCollisionMode' (blacklist contained a " .. typeof(value[i]) .. " on index " .. tostring(i) .. " which is not an Instance)",
						2
					)
				end
			end

			v3 = { __rainEmitter }

			for i = 1, #value do
				table.insert(v3, value[i])
			end
		else
			error(
				"bad argument #2 to 'SetCollisionMode (Instance or array of Instance expected, got " .. typeof(value) .. ")'",
				2
			)
		end

		v4 = nil
	elseif p == collisionMode.Whitelist then
		if typeof(value) == "Instance" then
			v3 = { value }
		elseif typeof(value) == "table" then
			for i = 1, #value do
				if typeof(value[i]) ~= "Instance" then
					error(
						"bad argument #2 to 'SetCollisionMode' (whitelist contained a " .. typeof(value[i]) .. " on index " .. tostring(i) .. " which is not an Instance)",
						2
					)
				end
			end

			v3 = {}

			for i = 1, #value do
				table.insert(v3, value[i])
			end
		else
			error(
				"bad argument #2 to 'SetCollisionMode (Instance or array of Instance expected, got " .. typeof(value) .. ")'",
				2
			)
		end

		v4 = nil
	elseif p == collisionMode.Function then
		if typeof(value) ~= "function" then
			error("bad argument #2 to 'SetCollisionMode' (function expected, got " .. typeof(value) .. ")", 2)
		end

		v3 = nil

		v4 = value
	else
		error("bad argument #1 to 'SetCollisionMode (Rain.CollisionMode expected, got " .. typeof(value) .. ")'", 2)
	end

	v = p
	v15 = v14[p]
end

return Rain