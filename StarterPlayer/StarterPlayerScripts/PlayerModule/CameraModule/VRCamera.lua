local Players = game:GetService("Players")
local VRService = game:GetService("VRService")
UserSettings():GetService("UserGameSettings")

require(script.Parent:WaitForChild("CameraInput"))
require(script.Parent:WaitForChild("CameraUtils"))

local VRBaseCamera = require(script.Parent:WaitForChild("VRBaseCamera"))
local object = setmetatable({}, VRBaseCamera)
object.__index = object

function object.new()
	local self = setmetatable(VRBaseCamera.new(), object)

	self.lastUpdate = tick()
	self.focusOffset = CFrame.new()
	self:Reset()

	return self
end

function object:Reset()
	self.needsReset = true
	self.needsBlackout = true
	self.motionDetTime = 0
	self.blackOutTimer = 0
	self.lastCameraResetPosition = nil
	VRBaseCamera.Reset(self)
end

function object:Update(value)
	local currentCamera = workspace.CurrentCamera
	local cframe = currentCamera.CFrame
	local lastCameraFocus = currentCamera.Focus

	local localPlayer = Players.LocalPlayer
	self:GetHumanoid()
	local _cameraSubject = currentCamera.CameraSubject

	if self.lastUpdate == nil or value > 1 then
		self.lastCameraTransform = nil
	end

	self:UpdateFadeFromBlack(value)
	self:UpdateEdgeBlur(localPlayer, value)

	local lastSubjectPosition = self.lastSubjectPosition
	local subjectPosition = self:GetSubjectPosition()

	if self.needsBlackout then
		self:StartFadeFromBlack()

		local v = math.clamp(value, 0.0001, 0.1)
		self.blackOutTimer += v

		if self.blackOutTimer > 0.1 and game:IsLoaded() then
			self.needsBlackout = false
			self.needsReset = true
		end
	end

	if subjectPosition and localPlayer and currentCamera then
		local vrFocus = self:GetVRFocus(subjectPosition, value)

		if self:IsInFirstPerson() then
			cframe, lastCameraFocus = self:UpdateFirstPersonTransform(
				value,
				cframe,
				vrFocus,
				lastSubjectPosition,
				subjectPosition
			)
		elseif VRService.ThirdPersonFollowCamEnabled then
			cframe, lastCameraFocus = self:UpdateThirdPersonFollowTransform(
				value,
				cframe,
				vrFocus,
				lastSubjectPosition,
				subjectPosition
			)
		else
			cframe, lastCameraFocus = self:UpdateThirdPersonComfortTransform(
				value,
				cframe,
				vrFocus,
				lastSubjectPosition,
				subjectPosition
			)
		end

		self.lastCameraTransform = cframe
		self.lastCameraFocus = lastCameraFocus
	end

	self.lastUpdate = tick()
	return cframe, lastCameraFocus
end

function object.GetAvatarFeetWorldYValue(_)
	local cameraSubject = workspace.CurrentCamera.CameraSubject

	if not cameraSubject then
		return nil
	end

	if cameraSubject:IsA("Humanoid") and cameraSubject.RootPart then
		local rootPart = cameraSubject.RootPart
		return rootPart.Position.Y - rootPart.Size.Y / 2 - cameraSubject.HipHeight
	end

	return nil
end

function object:UpdateFirstPersonTransform(p, _, p2, p3, p4)
	if self.needsReset then
		self:StartFadeFromBlack()
		self.needsReset = false
	end

	local localPlayer = Players.LocalPlayer

	if (p3 - p4).magnitude > 0.01 then
		self:StartVREdgeBlur(localPlayer)
	end

	local p5 = p2.p
	local cameraLookVector = self:GetCameraLookVector()
	local unit = Vector3.new(cameraLookVector.X, 0, cameraLookVector.Z).Unit

	local rotation = self:getRotation(p)

	local newLookVectorFromArg = self:CalculateNewLookVectorFromArg(unit, Vector2.new(rotation, 0))
	return CFrame.new(p5 - 0.5 * newLookVectorFromArg, p5), p2
end

function object:UpdateThirdPersonComfortTransform(p, p2, cframe, p3, lastCameraResetPosition)
	local cameraToSubjectDistance = self:GetCameraToSubjectDistance()
	local v = cameraToSubjectDistance < 0.5 and 0.5 or cameraToSubjectDistance

	if p3 == nil or self.lastCameraFocus == nil then
		return p2, cframe
	end

	local localPlayer = Players.LocalPlayer
	local v2 = p3 - lastCameraResetPosition
	local ControlModule = require(localPlayer:WaitForChild("PlayerScripts").PlayerModule:WaitForChild("ControlModule"))
	local moveVector = ControlModule:GetMoveVector()

	local v3 = v2.magnitude > 0.01 or moveVector.magnitude > 0.01

	if v3 then
		self.motionDetTime = 0.1
	end

	self.motionDetTime -= p

	if (self.motionDetTime > 0 or v3) and not self.needsReset then
		local lastCameraFocus = self.lastCameraFocus

		self.VRCameraFocusFrozen = true
		return p2, lastCameraFocus
	else
		local v4 = self.lastCameraResetPosition == nil
			or (lastCameraResetPosition - self.lastCameraResetPosition).Magnitude > 1

		local rotation = self:getRotation(p)

		if math.abs(rotation) > 0 then
			local objectSpace = cframe:ToObjectSpace(p2)
			p2 = cframe * CFrame.Angles(0, -rotation, 0) * objectSpace
		end

		if not (self.VRCameraFocusFrozen and v4 or self.needsReset) then
			return p2, cframe
		end

		VRService:RecenterUserHeadCFrame()

		self.VRCameraFocusFrozen = false
		self.needsReset = false
		self.lastCameraResetPosition = lastCameraResetPosition

		self:ResetZoom()
		self:StartFadeFromBlack()

		local humanoid = self:GetHumanoid()
		local lookVector = humanoid.Torso and humanoid.Torso.CFrame.lookVector or Vector3.new(1, 0, 0)

		local vector3 = Vector3.new(lookVector.X, 0, lookVector.Z)
		local v5 = cframe.Position - vector3 * v

		local vector3_2 = Vector3.new(cframe.Position.X, v5.Y, cframe.Position.Z)

		p2 = CFrame.new(v5, vector3_2)

		return p2, cframe
	end
end

function object:UpdateThirdPersonFollowTransform(p, _, _, p2, p3)
	local currentCamera = workspace.CurrentCamera
	local cameraToSubjectDistance = self:GetCameraToSubjectDistance()
	local vrFocus = self:GetVRFocus(p3, p)

	if self.needsReset then
		self.needsReset = false

		VRService:RecenterUserHeadCFrame()
		self:ResetZoom()
		self:StartFadeFromBlack()
	end

	if self.recentered then
		local subjectCFrame = self:GetSubjectCFrame()

		if not subjectCFrame then
			return currentCamera.CFrame, currentCamera.Focus
		end

		local v = vrFocus * subjectCFrame.Rotation * CFrame.new(0, 0, cameraToSubjectDistance)

		self.focusOffset = vrFocus:ToObjectSpace(v)

		self.recentered = false
		return v, vrFocus
	else
		local selected = vrFocus:ToWorldSpace(self.focusOffset)

		local localPlayer = Players.LocalPlayer
		local v = p2 - p3
		local ControlModule = require(localPlayer:WaitForChild("PlayerScripts").PlayerModule:WaitForChild("ControlModule"))
		local moveVector = ControlModule:GetMoveVector()

		if v.magnitude > 0.01 or moveVector.magnitude > 0 then
			local estimatedVRTorsoFrame = ControlModule:GetEstimatedVRTorsoFrame()

			local v2 = estimatedVRTorsoFrame.Rotation + estimatedVRTorsoFrame.Position * currentCamera.HeadScale
			local v3 = currentCamera.CFrame * v2
			local lookVector = v3.LookVector

			local v4 = Vector3.new(lookVector.X, 0, lookVector.Z).Unit * cameraToSubjectDistance
			local v5 = vrFocus.Position - v4

			selected = selected:Lerp(
				CFrame.new(currentCamera.CFrame.Position + v5 - v3.Position) * selected.Rotation,
				0.01
			)
		end

		local rotation = self:getRotation(p)

		if math.abs(rotation) > 0 then
			local objectSpace = vrFocus:ToObjectSpace(selected)
			selected = vrFocus * CFrame.Angles(0, -rotation, 0) * objectSpace
		end

		self.focusOffset = vrFocus:ToObjectSpace(selected)

		local v2 = selected * CFrame.new(0, 0, -cameraToSubjectDistance)

		if (v2.Position - currentCamera.Focus.Position).Magnitude > 0.01 then
			self:StartVREdgeBlur(Players.LocalPlayer)
		end

		return selected, v2
	end
end

function object:LeaveFirstPerson()
	VRBaseCamera.LeaveFirstPerson(self)

	self.needsReset = true

	if self.VRBlur then
		self.VRBlur.Visible = false
	end
end

return object