Vector2.new(0.2617993877991494, 0)
Vector2.new(0.7853981633974483, 0)

Vector2.new(0, 0)

local CameraUtils = require(script.Parent:WaitForChild("CameraUtils"))
local ZoomController = require(script.Parent:WaitForChild("ZoomController"))
local CameraToggleStateController = require(script.Parent:WaitForChild("CameraToggleStateController"))
local CameraInput = require(script.Parent:WaitForChild("CameraInput"))
local CameraUI = require(script.Parent:WaitForChild("CameraUI"))

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
game:GetService("StarterGui")
local VRService = game:GetService("VRService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local Settings = require(script.Parent:WaitForChild("SmoothShiftLock"):WaitForChild("Settings"))
local Spring = require(script.Parent:WaitForChild("Spring"))
local v = Spring.new(Vector3.new(0, 0, 0))
v.Damper = Settings.OFFSET_TRANSITION_DAMPER

local LocalPlayer = Players.LocalPlayer

local BaseCamera = {}
BaseCamera.__index = BaseCamera

function BaseCamera.new()
	local object = setmetatable({}, BaseCamera)

	object.gamepadZoomLevels = { 0, 10, 20 }

	object.FIRST_PERSON_DISTANCE_THRESHOLD = 1

	object.cameraType = nil
	object.cameraMovementMode = nil

	object.lastCameraTransform = nil
	object.lastUserPanCamera = tick()

	object.humanoidRootPart = nil
	object.humanoidCache = {}

	object.lastSubject = nil
	object.lastSubjectPosition = Vector3.new(0, 5, 0)
	object.lastSubjectCFrame = CFrame.new(object.lastSubjectPosition)

	object.currentSubjectDistance = math.clamp(
		12.5,
		LocalPlayer.CameraMinZoomDistance,
		LocalPlayer.CameraMaxZoomDistance
	)

	object.inFirstPerson = false
	object.inMouseLockedMode = false
	object.portraitMode = false
	object.isSmallTouchScreen = false

	object.resetCameraAngle = true

	object.enabled = false

	object.PlayerGui = nil

	object.cameraChangedConn = nil
	object.viewportSizeChangedConn = nil

	object.shouldUseVRRotation = false
	object.VRRotationIntensityAvailable = false
	object.lastVRRotationIntensityCheckTime = 0
	object.lastVRRotationTime = 0
	object.vrRotateKeyCooldown = {}
	object.cameraTranslationConstraints = Vector3.new(1, 1, 1)
	object.humanoidJumpOrigin = nil
	object.trackingHumanoid = nil
	object.cameraFrozen = false
	object.subjectStateChangedConn = nil

	object.gamepadZoomPressConnection = nil

	object.mouseLockOffset = Vector3.new(0, 0, 0)

	if LocalPlayer.Character then
		object:OnCharacterAdded(LocalPlayer.Character)
	end

	LocalPlayer.CharacterAdded:Connect(function(character)
		object:OnCharacterAdded(character)
	end)

	if object.playerCameraModeChangeConn then
		object.playerCameraModeChangeConn:Disconnect()
	end

	object.playerCameraModeChangeConn = LocalPlayer:GetPropertyChangedSignal("CameraMode"):Connect(function()
		object:OnPlayerCameraPropertyChange()
	end)

	if object.minDistanceChangeConn then
		object.minDistanceChangeConn:Disconnect()
	end

	object.minDistanceChangeConn = LocalPlayer:GetPropertyChangedSignal("CameraMinZoomDistance"):Connect(function()
		object:OnPlayerCameraPropertyChange()
	end)

	if object.maxDistanceChangeConn then
		object.maxDistanceChangeConn:Disconnect()
	end

	object.maxDistanceChangeConn = LocalPlayer:GetPropertyChangedSignal("CameraMaxZoomDistance"):Connect(function()
		object:OnPlayerCameraPropertyChange()
	end)

	if object.playerDevTouchMoveModeChangeConn then
		object.playerDevTouchMoveModeChangeConn:Disconnect()
	end

	object.playerDevTouchMoveModeChangeConn = LocalPlayer:GetPropertyChangedSignal("DevTouchMovementMode"):Connect(function()
		object:OnDevTouchMovementModeChanged()
	end)
	object:OnDevTouchMovementModeChanged()

	if object.gameSettingsTouchMoveMoveChangeConn then
		object.gameSettingsTouchMoveMoveChangeConn:Disconnect()
	end

	object.gameSettingsTouchMoveMoveChangeConn = UserGameSettings:GetPropertyChangedSignal("TouchMovementMode"):Connect(function()
		object:OnGameSettingsTouchMovementModeChanged()
	end)
	object:OnGameSettingsTouchMovementModeChanged()

	UserGameSettings:SetCameraYInvertVisible()
	UserGameSettings:SetGamepadCameraSensitivityVisible()

	object.hasGameLoaded = game:IsLoaded()

	if not object.hasGameLoaded then
		object.gameLoadedConn = game.Loaded:Connect(function()
			object.hasGameLoaded = true
			object.gameLoadedConn:Disconnect()
			object.gameLoadedConn = nil
		end)
	end

	object:OnPlayerCameraPropertyChange()

	return object
end

function BaseCamera.GetModuleName(_): string
	return "BaseCamera"
end

function BaseCamera:OnCharacterAdded(instance)
	self.resetCameraAngle = self.resetCameraAngle or self:GetEnabled()
	self.humanoidRootPart = nil

	if UserInputService.TouchEnabled then
		self.PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

		for _, tool in ipairs(instance:GetChildren()) do
			if tool:IsA("Tool") then
				self.isAToolEquipped = true
			end
		end

		instance.ChildAdded:Connect(function(tool)
			if tool:IsA("Tool") then
				self.isAToolEquipped = true
			end
		end)
		instance.ChildRemoved:Connect(function(tool)
			if tool:IsA("Tool") then
				self.isAToolEquipped = false
			end
		end)
	end
end

function BaseCamera:GetHumanoidRootPart()
	local humanoid = (not self.humanoidRootPart and LocalPlayer.Character and true or false)
		and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		self.humanoidRootPart = humanoid.RootPart
	end

	return self.humanoidRootPart
end

function BaseCamera.GetBodyPartToFollow(_, object, _: boolean)
	if object:GetState() == Enum.HumanoidStateType.Dead then
		local parent = object.Parent

		if parent and parent:IsA("Model") then
			return parent:FindFirstChild("Head") or object.RootPart
		end
	end

	return object.RootPart
end

function BaseCamera:GetSubjectCFrame()
	local subjectCFrame = self.lastSubjectCFrame
	local currentCamera = workspace.CurrentCamera
	local cameraSubject = currentCamera and currentCamera.CameraSubject

	if not cameraSubject then
		return subjectCFrame
	end

	if cameraSubject:IsA("Humanoid") then
		local v2 = cameraSubject:GetState() == Enum.HumanoidStateType.Dead

		local part = cameraSubject.RootPart

		part = v2
			and cameraSubject.Parent
			and cameraSubject.Parent:IsA("Model")
			and cameraSubject.Parent:FindFirstChild("Head")
			or part

		if part and part:IsA("BasePart") then
			local v3

			if cameraSubject.RigType == Enum.HumanoidRigType.R15 then
				if cameraSubject.AutomaticScalingEnabled then
					v3 = Vector3.new(0, 1.5, 0)

					local rootPart = cameraSubject.RootPart

					if part == rootPart then
						v3 += Vector3.new(0, (rootPart.Size.Y - 2) / 2, 0)
					end
				else
					v3 = Vector3.new(0, 2, 0)
				end
			else
				v3 = Vector3.new(0, 1.5, 0)
			end

			subjectCFrame = part.CFrame * CFrame.new((v2 and Vector3.new(0, 0, 0) or v3) + cameraSubject.CameraOffset)
		end
	elseif cameraSubject:IsA("BasePart") then
		subjectCFrame = cameraSubject.CFrame
	elseif cameraSubject:IsA("Model") then
		if cameraSubject.PrimaryPart then
			subjectCFrame = cameraSubject:GetPrimaryPartCFrame()
		else
			subjectCFrame = CFrame.new()
		end
	end

	if subjectCFrame then
		self.lastSubjectCFrame = subjectCFrame
	end

	return subjectCFrame
end

function BaseCamera.GetSubjectVelocity(_)
	local currentCamera = workspace.CurrentCamera
	local cameraSubject = currentCamera and currentCamera.CameraSubject

	if not cameraSubject then
		return Vector3.new(0, 0, 0)
	end

	if cameraSubject:IsA("BasePart") then
		return cameraSubject.Velocity
	end

	if cameraSubject:IsA("Humanoid") then
		local rootPart = cameraSubject.RootPart

		if rootPart then
			return rootPart.Velocity
		end
	else
		local primaryPart = cameraSubject:IsA("Model") and cameraSubject.PrimaryPart

		if primaryPart then
			return primaryPart.Velocity
		end
	end

	return Vector3.new(0, 0, 0)
end

function BaseCamera.GetSubjectRotVelocity(_)
	local currentCamera = workspace.CurrentCamera
	local cameraSubject = currentCamera and currentCamera.CameraSubject

	if not cameraSubject then
		return Vector3.new(0, 0, 0)
	end

	if cameraSubject:IsA("BasePart") then
		return cameraSubject.RotVelocity
	end

	if cameraSubject:IsA("Humanoid") then
		local rootPart = cameraSubject.RootPart

		if rootPart then
			return rootPart.RotVelocity
		end
	else
		local primaryPart = cameraSubject:IsA("Model") and cameraSubject.PrimaryPart

		if primaryPart then
			return primaryPart.RotVelocity
		end
	end

	return Vector3.new(0, 0, 0)
end

function BaseCamera:StepZoom()
	local currentSubjectDistance = self.currentSubjectDistance
	local zoomDelta = CameraInput.getZoomDelta()

	if math.abs(zoomDelta) > 0 then
		local v2

		if zoomDelta > 0 then
			v2 = math.max(
				currentSubjectDistance + zoomDelta * (currentSubjectDistance * 0.5 + 1),
				self.FIRST_PERSON_DISTANCE_THRESHOLD
			)
		else
			v2 = math.max((currentSubjectDistance + zoomDelta) / (1 - zoomDelta * 0.5), 0.5)
		end

		self:SetCameraToSubjectDistance(v2 < self.FIRST_PERSON_DISTANCE_THRESHOLD and 0.5 or v2)
	end

	return ZoomController.GetZoomRadius()
end

function BaseCamera:GetSubjectPosition()
	local lastSubjectPosition = self.lastSubjectPosition
	local currentCamera = game.Workspace.CurrentCamera
	local cameraSubject = currentCamera and currentCamera.CameraSubject

	if not cameraSubject then
		return nil
	end

	if cameraSubject:IsA("Humanoid") then
		local v2 = cameraSubject:GetState() == Enum.HumanoidStateType.Dead

		local part = cameraSubject.RootPart

		part = v2
			and cameraSubject.Parent
			and cameraSubject.Parent:IsA("Model")
			and cameraSubject.Parent:FindFirstChild("Head")
			or part

		if part and part:IsA("BasePart") then
			local v3

			if cameraSubject.RigType == Enum.HumanoidRigType.R15 then
				if cameraSubject.AutomaticScalingEnabled then
					v3 = Vector3.new(0, 1.5, 0)

					if part == cameraSubject.RootPart then
						v3 += Vector3.new(0, cameraSubject.RootPart.Size.Y / 2 - 1, 0)
					end
				else
					v3 = Vector3.new(0, 2, 0)
				end
			else
				v3 = Vector3.new(0, 1.5, 0)
			end

			lastSubjectPosition = part.CFrame.p + part.CFrame:vectorToWorldSpace((v2 and Vector3.new(0, 0, 0) or v3) + cameraSubject.CameraOffset)
		end
	elseif cameraSubject:IsA("VehicleSeat") then
		lastSubjectPosition = cameraSubject.CFrame.p + cameraSubject.CFrame:vectorToWorldSpace(Vector3.new(0, 5, 0))
	elseif cameraSubject:IsA("SkateboardPlatform") then
		lastSubjectPosition = cameraSubject.CFrame.p + Vector3.new(0, 5, 0)
	elseif cameraSubject:IsA("BasePart") then
		lastSubjectPosition = cameraSubject.CFrame.p
	elseif cameraSubject:IsA("Model") then
		if cameraSubject.PrimaryPart then
			lastSubjectPosition = cameraSubject:GetPrimaryPartCFrame().p
		else
			lastSubjectPosition = cameraSubject:GetModelCFrame().p
		end
	end

	self.lastSubject = cameraSubject
	self.lastSubjectPosition = lastSubjectPosition

	return lastSubjectPosition
end

function BaseCamera:OnViewportSizeChanged()
	local viewportSize = game.Workspace.CurrentCamera.ViewportSize
	self.portraitMode = viewportSize.X < viewportSize.Y
	self.isSmallTouchScreen = UserInputService.TouchEnabled and (viewportSize.Y < 500 or viewportSize.X < 700)
end

function BaseCamera:OnCurrentCameraChanged()
	if UserInputService.TouchEnabled then
		if self.viewportSizeChangedConn then
			self.viewportSizeChangedConn:Disconnect()
			self.viewportSizeChangedConn = nil
		end

		local currentCamera = game.Workspace.CurrentCamera

		if currentCamera then
			self:OnViewportSizeChanged()
			self.viewportSizeChangedConn = currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				self:OnViewportSizeChanged()
			end)
		end
	end

	if self.cameraSubjectChangedConn then
		self.cameraSubjectChangedConn:Disconnect()
		self.cameraSubjectChangedConn = nil
	end

	local currentCamera = game.Workspace.CurrentCamera

	if currentCamera then
		self.cameraSubjectChangedConn = currentCamera:GetPropertyChangedSignal("CameraSubject"):Connect(function()
			self:OnNewCameraSubject()
		end)
		self:OnNewCameraSubject()
	end
end

function BaseCamera:OnDynamicThumbstickEnabled()
	if UserInputService.TouchEnabled then
		self.isDynamicThumbstickEnabled = true
	end
end

function BaseCamera:OnDynamicThumbstickDisabled()
	self.isDynamicThumbstickEnabled = false
end

function BaseCamera:OnGameSettingsTouchMovementModeChanged()
	if LocalPlayer.DevTouchMovementMode == Enum.DevTouchMovementMode.UserChoice then
		if
			UserGameSettings.TouchMovementMode == Enum.TouchMovementMode.DynamicThumbstick
			or UserGameSettings.TouchMovementMode == Enum.TouchMovementMode.Default
		then
			self:OnDynamicThumbstickEnabled()
		else
			self:OnDynamicThumbstickDisabled()
		end
	end
end

function BaseCamera:OnDevTouchMovementModeChanged()
	if LocalPlayer.DevTouchMovementMode == Enum.DevTouchMovementMode.DynamicThumbstick then
		self:OnDynamicThumbstickEnabled()
	else
		self:OnGameSettingsTouchMovementModeChanged()
	end
end

function BaseCamera:OnPlayerCameraPropertyChange()
	self:SetCameraToSubjectDistance(self.currentSubjectDistance)
end

function BaseCamera.InputTranslationToCameraAngleChange(_, p, p2)
	return p * p2
end

function BaseCamera:GamepadZoomPress()
	local cameraToSubjectDistance = self:GetCameraToSubjectDistance()

	local v2 = LocalPlayer.CameraMaxZoomDistance

	for i = #self.gamepadZoomLevels, 1, -1 do
		local v3 = self.gamepadZoomLevels[i]

		if v2 < v3 then
			continue
		end

		if v3 < LocalPlayer.CameraMinZoomDistance then
			v3 = LocalPlayer.CameraMinZoomDistance
		end

		if v2 == v3 then
			break
		end

		if v3 + (v2 - v3) / 2 < cameraToSubjectDistance then
			self:SetCameraToSubjectDistance(v3)
			return
		end

		v2 = v3
	end

	self:SetCameraToSubjectDistance(self.gamepadZoomLevels[#self.gamepadZoomLevels])
end

function BaseCamera:Enable(enabled: boolean)
	if self.enabled ~= enabled then
		self.enabled = enabled

		self:OnEnabledChanged()
	end
end

function BaseCamera:OnEnabledChanged()
	LocalPlayer:SetAttribute("FirstPersonCameraEnabled", self.enabled and self.inFirstPerson == true)

	if self.enabled then
		CameraInput.setInputEnabled(true)

		self.gamepadZoomPressConnection = CameraInput.gamepadZoomPress:Connect(function()
			self:GamepadZoomPress()
		end)

		if LocalPlayer.CameraMode == Enum.CameraMode.LockFirstPerson then
			self.currentSubjectDistance = 0.5

			if not self.inFirstPerson then
				self:EnterFirstPerson()
			end
		end

		if self.cameraChangedConn then
			self.cameraChangedConn:Disconnect()
			self.cameraChangedConn = nil
		end

		self.cameraChangedConn = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
			self:OnCurrentCameraChanged()
		end)
		self:OnCurrentCameraChanged()
	else
		CameraInput.setInputEnabled(false)

		if self.gamepadZoomPressConnection then
			self.gamepadZoomPressConnection:Disconnect()
			self.gamepadZoomPressConnection = nil
		end

		self:Cleanup()
	end
end

function BaseCamera:GetEnabled()
	return self.enabled
end

function BaseCamera:Cleanup()
	if self.subjectStateChangedConn then
		self.subjectStateChangedConn:Disconnect()
		self.subjectStateChangedConn = nil
	end

	if self.viewportSizeChangedConn then
		self.viewportSizeChangedConn:Disconnect()
		self.viewportSizeChangedConn = nil
	end

	if self.cameraChangedConn then
		self.cameraChangedConn:Disconnect()
		self.cameraChangedConn = nil
	end

	self.lastCameraTransform = nil
	self.lastSubjectCFrame = nil

	CameraUtils.restoreMouseBehavior()
end

function BaseCamera:UpdateMouseBehavior()
	local v2 = UserGameSettings.ComputerMovementMode == Enum.ComputerMovementMode.ClickToMove

	if self.isCameraToggle and v2 == false then
		CameraUI.setCameraModeToastEnabled(true)
		CameraInput.enableCameraToggleInput()
		CameraToggleStateController(self.inFirstPerson)
	else
		CameraUI.setCameraModeToastEnabled(false)
		CameraInput.disableCameraToggleInput()

		if self.inFirstPerson or self.inMouseLockedMode then
			if self.inFirstPerson then
				CameraUtils.setRotationTypeOverride(Enum.RotationType.CameraRelative)
			end

			CameraUtils.setMouseBehaviorOverride(Enum.MouseBehavior.LockCenter)
		else
			CameraUtils.restoreRotationType()

			if CameraInput.getRotationActivated() then
				CameraUtils.setMouseBehaviorOverride(Enum.MouseBehavior.LockCurrentPosition)
			else
				CameraUtils.restoreMouseBehavior()
			end
		end
	end
end

function BaseCamera:UpdateForDistancePropertyChange()
	self:SetCameraToSubjectDistance(self.currentSubjectDistance)
end

function BaseCamera:SetCameraToSubjectDistance(value: number)
	local currentSubjectDistance = self.currentSubjectDistance

	if LocalPlayer.CameraMode == Enum.CameraMode.LockFirstPerson then
		self.currentSubjectDistance = 0.5

		if not self.inFirstPerson then
			self:EnterFirstPerson()
		end
	else
		local currentSubjectDistance2 = math.clamp(
			value,
			LocalPlayer.CameraMinZoomDistance,
			LocalPlayer.CameraMaxZoomDistance
		)

		if currentSubjectDistance2 < 1 then
			self.currentSubjectDistance = 0.5

			if not self.inFirstPerson then
				self:EnterFirstPerson()
			end
		else
			self.currentSubjectDistance = currentSubjectDistance2

			if self.inFirstPerson then
				self:LeaveFirstPerson()
			end
		end
	end

	ZoomController.SetZoomParameters(self.currentSubjectDistance, (math.sign(value - currentSubjectDistance)))

	return self.currentSubjectDistance
end

function BaseCamera:SetCameraType(cameraType)
	self.cameraType = cameraType
end

function BaseCamera.GetCameraType(p)
	return p.cameraType
end

function BaseCamera:SetCameraMovementMode(cameraMovementMode)
	self.cameraMovementMode = cameraMovementMode
end

function BaseCamera.GetCameraMovementMode(p)
	return p.cameraMovementMode
end

function BaseCamera:SetIsMouseLocked(inMouseLockedMode: boolean)
	self.inMouseLockedMode = inMouseLockedMode
end

function BaseCamera.GetIsMouseLocked(p)
	return p.inMouseLockedMode
end

function BaseCamera.SetMouseLockOffset(_, flag: boolean)
	if flag then
		v.Speed = Settings.OFFSET_TRANSITION_IN_SPEED
		v.Target = Settings.LOCKED_CAMERA_OFFSET
	else
		v.Speed = Settings.OFFSET_TRANSITION_OUT_SPEED
		v.Target = Vector3.new(0, 0, 0)
	end
end

function BaseCamera.GetMouseLockOffset(_)
	return v.Position
end

function BaseCamera.InFirstPerson(p)
	return p.inFirstPerson
end

function BaseCamera:EnterFirstPerson()
	self.inFirstPerson = true

	if self.enabled then
		LocalPlayer:SetAttribute("FirstPersonCameraEnabled", true)
	end

	self:UpdateMouseBehavior()
end

function BaseCamera:LeaveFirstPerson()
	self.inFirstPerson = false

	if self.enabled then
		LocalPlayer:SetAttribute("FirstPersonCameraEnabled", false)
	end

	self:UpdateMouseBehavior()
end

function BaseCamera:GetCameraToSubjectDistance()
	return self.currentSubjectDistance
end

function BaseCamera.GetMeasuredDistanceToFocus(_)
	local currentCamera = game.Workspace.CurrentCamera

	if currentCamera then
		return (currentCamera.CoordinateFrame.p - currentCamera.Focus.p).magnitude
	end

	return nil
end

function BaseCamera:GetCameraLookVector()
	return game.Workspace.CurrentCamera and game.Workspace.CurrentCamera.CFrame.LookVector or Vector3.new(0, 0, 1)
end

function BaseCamera:CalculateNewLookCFrameFromArg(vector3: Vector3?, vector2: Vector2)
	local v2 = vector3 or self:GetCameraLookVector()
	local v3 = math.asin(v2.Y)
	local v4 = math.clamp(vector2.Y, v3 + -1.3962634015954636, v3 + 1.3962634015954636)
	local vector2_2 = Vector2.new(vector2.X, v4)
	local cframe = CFrame.new(Vector3.new(0, 0, 0), v2)
	return CFrame.Angles(0, -vector2_2.X, 0) * cframe * CFrame.Angles(-vector2_2.Y, 0, 0)
end

function BaseCamera:CalculateNewLookVectorFromArg(vector3: Vector3?, vector2: Vector2)
	return self:CalculateNewLookCFrameFromArg(vector3, vector2).LookVector
end

function BaseCamera:CalculateNewLookVectorVRFromArg(vector2: Vector2)
	local unit = ((self:GetSubjectPosition() - game.Workspace.CurrentCamera.CFrame.p) * Vector3.new(1, 0, 1)).unit
	local vector2_2 = Vector2.new(vector2.X, 0)
	local cframe = CFrame.new(Vector3.new(0, 0, 0), unit)
	return ((CFrame.Angles(0, -vector2_2.X, 0) * cframe * CFrame.Angles(-vector2_2.Y, 0, 0)).LookVector * Vector3.new(1, 0, 1)).unit
end

function BaseCamera.GetHumanoid(p)
	local character = LocalPlayer and LocalPlayer.Character

	if not character then
		return nil
	end

	local v2 = p.humanoidCache[LocalPlayer]

	if v2 and v2.Parent == character then
		return v2
	end

	p.humanoidCache[LocalPlayer] = nil
	local humanoid = character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		p.humanoidCache[LocalPlayer] = humanoid
	end

	return humanoid
end

function BaseCamera.GetHumanoidPartToFollow(_, p, p2)
	if p2 ~= Enum.HumanoidStateType.Dead then
		return p.Torso
	end

	local parent = p.Parent

	if parent then
		return parent:FindFirstChild("Head") or p.Torso
	end

	return p.Torso
end

function BaseCamera:OnNewCameraSubject()
	if self.subjectStateChangedConn then
		self.subjectStateChangedConn:Disconnect()
		self.subjectStateChangedConn = nil
	end
end

function BaseCamera.IsInFirstPerson(p)
	return p.inFirstPerson
end

function BaseCamera.Update(_, _)
	error("BaseCamera:Update() This is a virtual function that should never be getting called.", 2)
end

function BaseCamera.GetCameraHeight(p)
	if VRService.VREnabled and not p.inFirstPerson then
		return 0.25881904510252074 * p.currentSubjectDistance
	end

	return 0
end

return BaseCamera