local janitor = require(script.Parent.Parent.janitor)

local maid = janitor.new()
local v = game.Workspace.CurrentCamera
local nearPlaneZ = nil
local v2 = nil
local v3 = nil

local ForkedPopper = {}
ForkedPopper.ActiveSUCamera = nil
local tan = math.tan
local rad = math.rad

function UpdateProjection()
	local v4 = rad(v.FieldOfView)
	local viewportSize = v.ViewportSize
	local v5 = viewportSize.X / viewportSize.Y

	v3 = tan(v4 / 2) * 2
	v2 = v5 * v3
end

function OnCurrentCameraChanged(instance)
	v = instance

	if instance ~= nil then
		maid:Add(
			instance:GetPropertyChangedSignal("FieldOfView"):Connect(UpdateProjection),
			"Disconnect",
			"FieldOfViewChanged"
		)

		maid:Add(
			instance:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateProjection),
			"Disconnect",
			"ViewportSizeChanged"
		)

		maid:Add(instance:GetPropertyChangedSignal("NearPlaneZ"):Connect(function()
			nearPlaneZ = v.NearPlaneZ
		end), "Disconnect", "NearPlaneZChanged")

		UpdateProjection()

		nearPlaneZ = v.NearPlaneZ
	end
end

function ForkedPopper.SetEnabled(flag: boolean)
	if flag ~= true then
		maid:Cleanup()

		return
	end

	maid:Add(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(OnCurrentCameraChanged), "Disconnect")

	OnCurrentCameraChanged(game.Workspace.CurrentCamera)
end

function QueryPoint(vector3: Vector3, vector3_2: Vector3, p: number)
	local v4 = vector3 + vector3_2 * (p + nearPlaneZ)

	local v5 = ForkedPopper.ActiveSUCamera.RaycastChannel:Cast(vector3, v4 - vector3)

	return (not v5 and 1e999 or (v5.Position - vector3).Magnitude) - nearPlaneZ
end

function QueryViewport(cframe: CFrame, p: number)
	local position = cframe.Position
	local rightVector = cframe.RightVector
	local upVector = cframe.UpVector
	local v4 = -cframe.LookVector
	local viewport = 1e999

	for i = 0, 1 do
		local v5 = rightVector * ((i - 0.5) * v2)

		for j = 0, 1 do
			local v6 = upVector * ((j - 0.5) * v3)

			local v7 = position + nearPlaneZ * (v5 + v6)
			local v8 = QueryPoint(v7, v4, p)

			if v8 < viewport then
				viewport = v8
			end
		end
	end

	return viewport
end

function ForkedPopper.GetDistance(cframe: CFrame, p: number)
	local v4 = QueryViewport(cframe, p)

	if v4 < p then
		p = v4
	end

	return p
end

return ForkedPopper