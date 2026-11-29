debug.setmemorycategory("SUCamera")

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local janitor = require(script.Parent.janitor)
local smartraycast = require(script.Parent.smartraycast)
local ForkedPopper = require(script.ForkedPopper)
local ConstrainedSpring = require(script.ConstrainedSpring)
local Vector3Spring = require(script.Vector3Spring)
local CameraShakeInstance = require(script.CameraShakeInstance)
local CameraShakePresets = require(script.CameraShakePresets)

local LocalPlayer = Players.LocalPlayer
local gameSettings = UserSettings().GameSettings

local function isInstrumentAudioGuiActive() -- 2 equivalent calls inferred from this helper
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local instrumentAudioGui = playerGui and playerGui:FindFirstChild("InstrumentAudioGui")
	return instrumentAudioGui ~= nil and instrumentAudioGui:IsA("ScreenGui") and instrumentAudioGui.Enabled
end

local guid = HttpService:GenerateGUID()
local CameraShakeState = CameraShakeInstance.CameraShakeState

local v = 0.5
local v2 = 0.9
local v3 = 0.25

local function SCurveTransform(value: number) -- 2 equivalent calls inferred from this helper
	local v4 = math.clamp(value, -1, 1)

	if v4 >= 0 then
		return v * v4 / (v - v4 + 1)
	end

	return -(v2 * -v4 / (v2 + v4 + 1))
end

local function ToSCurveSpace(p: number) -- 2 equivalent calls inferred from this helper
	return (v3 + 1) * (math.abs(p) * 2 - 1) - v3
end

local function FromSCurveSpace(p: number) -- 2 equivalent calls inferred from this helper
	return p / 2 + 0.5
end

local function GamepadLinearToCurve(gamepadPan)
	local x = math.sign(gamepadPan.X)
	local v4 = math.clamp(x * FromSCurveSpace(SCurveTransform(ToSCurveSpace(math.abs(gamepadPan.X)))), -1, 1) -- inferred equivalent call

	local y = math.sign(gamepadPan.Y)
	return Vector2.new(
		v4,
		(math.clamp(y * FromSCurveSpace(SCurveTransform(ToSCurveSpace(math.abs(gamepadPan.Y)))), -1, 1)) -- inferred equivalent call
	)
end

local goal2 = 12.5

RunService:BindToRenderStep("CoreZoomUpdater", Enum.RenderPriority.Camera.Value + 1, function()
	if game.Workspace.CurrentCamera and game.Workspace.CurrentCamera.CameraType == Enum.CameraType.Custom then
		goal2 = (game.Workspace.CurrentCamera.Focus.Position - game.Workspace.CurrentCamera.CFrame.Position).Magnitude
	end
end)

function CreateMouseIconGui()
	local shiftUnlockedControllerMouseIconUI = Instance.new("ScreenGui")
	shiftUnlockedControllerMouseIconUI.Enabled = false
	shiftUnlockedControllerMouseIconUI.Name = "ShiftUnlockedControllerMouseIconUI"
	shiftUnlockedControllerMouseIconUI.IgnoreGuiInset = true
	shiftUnlockedControllerMouseIconUI.ResetOnSpawn = false

	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 1, 0)
	frame.BackgroundTransparency = 1
	frame.Parent = shiftUnlockedControllerMouseIconUI

	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.Size = UDim2.new(0, 32, 0, 32)
	imageLabel.Position = UDim2.new(0.5, -imageLabel.Size.X.Offset / 2, 0.5, -imageLabel.Size.Y.Offset / 2)
	imageLabel.Parent = frame

	shiftUnlockedControllerMouseIconUI.Parent = LocalPlayer.PlayerGui

	return { Gui = shiftUnlockedControllerMouseIconUI, Frame = frame, Icon = imageLabel }
end

local Src = {}
Src.__index = Src

Src.GCWarn = true
Src.GlobalRaycastChannelName = guid
Src.AutoExcludeChars = true
Src.CameraShakeInstance = CameraShakeInstance
Src.CameraShakePresets = CameraShakePresets
Src.CameraShakeDefaultPosInfluence = Vector3.new(0.15, 0.15, 0.15)
Src.CameraShakeDefaultRotInfluence = Vector3.new(1, 1, 1)

local v4 = {}

function Src.new()
	local self = setmetatable({}, Src)

	self.FOV = 70
	self.PitchLimit = 70
	self.LockedIcon = "rbxasset://textures/MouseLockedCursor.png"
	self.UnlockedIcon = nil
	self.MouseLocked = true
	self.MouseRadsPerPixel = Vector2.new(0.00872664619, 0.00671951752)
	self.GamepadSensitivityModifier = Vector2.new(0.85, 0.65)
	self.TouchSensitivityModifier = Vector2.new(0.01, 0.01)
	self.GamepadLowerKValue = 0.9
	self.GamepadKValue = 0.5
	self.GamepadDeadzone = 0.25
	self.CameraOffset = Vector3.new(1.75, 1.5, 0)
	self.RaycastChannel = nil
	self.ObstructionRange = 6.5
	self.RotateCharacter = true
	self.VelocityOffset = true
	self.AllowVelocityOffsetOnTeleport = false
	self.VelocityOffsetFrequency = 9.5
	self.VelocityOffsetDamping = 0.75
	self.VelocityOffsetVelocityThreshold = 0.45
	self.ZoomLocked = false
	self.StartZoom = 12.5
	self.MaxZoom = 400
	self.MinZoom = 2
	self.ZoomStiffness = 4.5
	self.ZoomSpeedMouse = 1
	self.ZoomSpeedKeyboard = 0.1
	self.ZoomSpeedTouch = 0.04
	self.ZoomSensitivityCurvature = 0.5
	self.ZoomControllerKey = Enum.KeyCode.ButtonR3
	self.ZoomInKeyboardKey = nil
	self.ZoomOutKeyboardKey = nil
	self.TimeUntilCorrectionReversion = 0.8
	self.CorrectionReversionSpeed = 2.5
	self.CorrectionReversion = true
	self.FreeCamMode = false
	self.FreeCamCFrame = CFrame.new()
	self.SyncZoom = false
	self.AdjustedControllerIconDisplay = false

	self._Enabled = false
	self._Pitch = 0
	self._Yaw = 0
	self._CurrentCFrame = CFrame.new()
	self._CollisionRadius = self:_GetCollisionRadius()
	self._ZoomState = "Neutral"
	self._ControllerZoomCycleInverted = false
	self._CurrentInputMethod = self:_GetCurrentInputMethod()
	self._ZoomInKeyDown = false
	self._ZoomOutKeyDown = false
	self._ActiveTouchInputs = {}
	self._LastPinchDiameter = nil
	self._SyncingZoom = false
	self._CharacterOverriden = false
	self._HidingMouseIcon = false

	self._V3SpringConcluded = true
	self._LastFocusPosition = nil
	self._LastRootPartPosition = nil
	self._LastCharacterVelocity = nil
	self._TeleportationThreshold = 500

	self._LastDistanceFromRoot = 0
	self._YAxisCorrectionValues = {
		LastCorrectionReturned = 0,
		LastMangitude = 0,
		Time0Preserved = 0,
		LastCorrection = 0
	}
	self._XAxisCorrectionValues = {
		LastCorrectionReturned = 0,
		LastMangitude = 0,
		Time0Preserved = 0,
		LastCorrection = 0
	}
	self._ZAxisCorrectionValues = {
		LastCorrectionReturned = 0,
		LastMangitude = 0,
		Time0Preserved = 0,
		LastCorrection = 0
	}
	self._ZoomCorrectionValues = {
		LastCorrectionReturned = 0,
		LastMangitude = 0,
		Time0Preserved = 0,
		LastCorrection = 0
	}
	self._CurrentCorrectedZoom = self.StartZoom

	self._GamepadPan = Vector2.new(0, 0)
	self._LastThumbstickTime = 0
	self._LastThumbstickPos = Vector2.new(0, 0)
	self._CurrentGamepadSpeed = 0
	self._LastGamepadVelocity = Vector2.new(0, 0)

	self._Janitor = janitor.new()
	self._ZoomSpring = ConstrainedSpring.new(self.ZoomStiffness, self.StartZoom, self.MinZoom, self.MaxZoom)
	self._Vector3Spring = Vector3Spring.new(self.VelocityOffsetFrequency, self.VelocityOffsetDamping)
	self._CurrentRootPart = nil
	self._CurrentHumanoid = nil
	self._CurrentCamera = nil
	self._CamShakeInstances = {}
	self._CamShakeInstancesToRemove = {}
	self._SavedCursor = UserInputService.MouseIcon
	self._CustomMouseIconGUIInstances = CreateMouseIconGui()
	self._CharacterOverride = nil

	table.insert(v4, self)

	if #v4 > 1 then
		warn("[ShiftUnlocked] There are currently " .. tostring(#v4) .. " SUCameras, there might be a memory leak in your code (Set GCWarn to false to stop this warning from appearing)")
	end

	return self
end

function Src:SetEnabled(enabled: boolean)
	if enabled == self._Enabled then
		return
	end

	if self._Enabled == false then
		if #v4 > 1 then
			for _, v5 in v4 do
				assert(not v5._Enabled, "[ShiftUnlocked] There are more than one SUCameras enabled currently")
			end
		end

		if self.RaycastChannel == nil then
			if smartraycast.GetChannel(self.GlobalRaycastChannelName) == nil then
				smartraycast.CreateChannel(self.GlobalRaycastChannelName, nil, function(p): boolean
					return p.Transparency == 1 or p.CanCollide == false
				end, Enum.RaycastFilterType.Exclude)
			end

			self.RaycastChannel = smartraycast.GetChannel(self.GlobalRaycastChannelName)
		end

		self._SavedCursor = UserInputService.MouseIcon

		ForkedPopper.ActiveSUCamera = self

		ForkedPopper.SetEnabled(true)

		RunService:BindToRenderStep("SUCameraKeyboardZoom", Enum.RenderPriority.Camera.Value - 2, function()
			self:_KeyboardZoomStep()
		end)

		RunService:BindToRenderStep("SUCameraUpdate", Enum.RenderPriority.Camera.Value - 1, function(p)
			self:_Update(p)
		end)

		self._Janitor:Add(UserInputService.InputBegan:Connect(function(input, gameProcessed: boolean)
			self:_OnInputBegun(input, gameProcessed)
		end), "Disconnect")

		self._Janitor:Add(UserInputService.InputEnded:Connect(function(input, gameProcessed: boolean)
			self:_OnInputEnded(input, gameProcessed)
		end), "Disconnect")

		self._Janitor:Add(UserInputService.InputChanged:Connect(function(input, gameProcessed: boolean)
			self:_OnInputChanged(input, gameProcessed)
		end), "Disconnect")

		self._Janitor:Add(
			UserInputService.PointerAction:Connect(function(p: number, vector2: Vector2, p2: number, flag: boolean)
				self:_OnMouseZoomInput(p, vector2, p2, flag)
			end),
			"Disconnect"
		)

		self._Janitor:Add(UserInputService.LastInputTypeChanged:Connect(function(p)
			self:_OnInputTypeChanged(p)
		end), "Disconnect")

		self._Janitor:Add(LocalPlayer.CharacterAdded:Connect(function(character)
			if self._CharacterOverriden == true then
				return
			end

			self:_OnCurrentCharacterChanged(character)
		end), "Disconnect")

		self._Janitor:Add(LocalPlayer.CharacterRemoving:Connect(function()
			if self._CharacterOverriden == true then
				return
			end

			self:_OnCurrentCharacterChanged(nil)
		end), "Disconnect")

		self._Janitor:Add(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
			self:_CurrentCameraChanged(workspace.CurrentCamera)
		end), "Disconnect")

		local raycastChannel = self.RaycastChannel

		if
			self.AutoExcludeChars == true
			and raycastChannel.RaycastParams.FilterType == Enum.RaycastFilterType.Exclude
		then
			local function CharacterAdded(p)
				raycastChannel:AddToFilter(p)
			end

			local function PlayerAdded(p) -- 1 equivalent call inferred from this helper
				self._Janitor:Add(p.CharacterAdded:Connect(CharacterAdded), "Disconnect", (tostring(p.UserId)))
			end

			local function PlayerRemoving(p)
				self._Janitor:Remove((tostring(p.UserId)))
			end

			for _, v5 in Players:GetPlayers() do
				PlayerAdded(v5) -- inferred equivalent call

				if v5.Character then
					raycastChannel:AddToFilter(v5.Character)
				end
			end

			self._Janitor:Add(Players.PlayerAdded:Connect(PlayerAdded), "Disconnect")
			self._Janitor:Add(Players.PlayerRemoving:Connect(PlayerRemoving), "Disconnect")
		end

		if self.SyncZoom == true then
			local v5 = math.clamp(goal2, self.MinZoom, self.MaxZoom)

			self._ZoomSpring.CurrentPos = v5
			self._ZoomSpring.Goal = v5
		else
			self._ZoomSpring.CurrentPos = self.StartZoom
			self._ZoomSpring.Goal = self.StartZoom
		end

		self._ZoomSpring.CurrentVelocity = 0

		self:_OnCurrentCharacterChanged(self._CharacterOverriden == false and LocalPlayer.Character or self._CharacterOverride)

		self:_CurrentCameraChanged(workspace.CurrentCamera)

		local lookVector = self._CurrentCamera.CFrame.LookVector

		self._Yaw = math.atan2(-lookVector.X, -lookVector.Z)
		self._Pitch = math.asin(lookVector.Y)

		self._CurrentInputMethod = self:_GetCurrentInputMethod()
	else
		if self.SyncZoom == true then
			self._SyncingZoom = true
			self._ZoomSpring.Goal = goal2

			while
				self._CurrentRootPart ~= nil
				and self._CurrentCamera ~= nil
				and self._CurrentHumanoid ~= nil
				and math.abs(self._ZoomSpring.CurrentPos - goal2) > 0.5
			do
				RunService.RenderStepped:Wait()
			end

			self._SyncingZoom = false
		end

		RunService:UnbindFromRenderStep("SUCameraUpdate")

		RunService:UnbindFromRenderStep("SUCameraKeyboardZoom")

		ForkedPopper.SetEnabled(false)

		self._Janitor:Cleanup()

		if game.Workspace.CurrentCamera then
			game.Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
		end

		if
			game.Workspace.CurrentCamera
			and LocalPlayer.Character
			and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		then
			game.Workspace.CurrentCamera.CameraSubject = LocalPlayer.Character.Humanoid
		end

		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		UserInputService.MouseIcon = self._SavedCursor

		self._CustomMouseIconGUIInstances.Gui.Enabled = false

		self._Pitch = 0
		self._Yaw = 0
		self._GamepadPan = Vector2.new(0, 0)
		self._LastThumbstickPos = Vector2.new(0, 0)
		self._CurrentGamepadSpeed = 0
		self._LastGamepadVelocity = Vector2.new(0, 0)
		self._ZoomState = "Neutral"
		self._ZoomInKeyDown = false
		self._ZoomOutKeyDown = false
		self._YAxisCorrectionValues = {
			LastCorrectionReturned = 0,
			LastMangitude = 0,
			Time0Preserved = 0,
			LastCorrection = 0
		}
		self._XAxisCorrectionValues = {
			LastCorrectionReturned = 0,
			LastMangitude = 0,
			Time0Preserved = 0,
			LastCorrection = 0
		}
		self._ZAxisCorrectionValues = {
			LastCorrectionReturned = 0,
			LastMangitude = 0,
			Time0Preserved = 0,
			LastCorrection = 0
		}
		self._ZoomCorrectionValues = {
			LastCorrectionReturned = 0,
			LastMangitude = 0,
			Time0Preserved = 0,
			LastCorrection = 0
		}
		self._CurrentCorrectedZoom = self.StartZoom
		self._V3SpringConcluded = true
		self._LastFocusPosition = nil
		self._LastRootPartPosition = nil
		self._LastCharacterVelocity = nil
		self._ControllerZoomCycleInverted = false
		self._ActiveTouchInputs = {}
		self._LastPinchDiameter = nil

		if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
			LocalPlayer.Character.Humanoid.AutoRotate = true
		end

		self._Vector3Spring:Reset((Vector3.new()))

		for k, _ in self._CamShakeInstances do
			self._CamShakeInstances[k] = nil
		end

		local character = self._CharacterOverriden == false and LocalPlayer.Character or self._CharacterOverride

		if character then
			for _, part in character:GetDescendants() do
				if part:IsA("BasePart") then
					part.LocalTransparencyModifier = 0
				end
			end
		end
	end

	self._Enabled = enabled
end

function PercentDiffFromA(p: number, p2: number)
	local v5 = p2 - p

	if v5 <= 0.00001 then
		return 0
	end

	if p == 0 then
		return 1e999
	end

	return (math.round(v5 / p * 100))
end

function Src:_Update(p)
	debug.profilebegin("ShiftUnlockedUpdate")

	self:_ProccessGamepadInput(p)

	if self._CurrentRootPart == nil or self._CurrentCamera == nil or self._CurrentHumanoid == nil then
		return
	end

	if self._HidingMouseIcon == false then
		if self.MouseLocked == true then
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter

			if self.LockedIcon then
				UserInputService.MouseIcon = self.LockedIcon
			else
				UserInputService.MouseIcon = self._SavedCursor
			end
		else
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default

			if self.UnlockedIcon then
				UserInputService.MouseIcon = self.UnlockedIcon
			else
				UserInputService.MouseIcon = self._SavedCursor
			end
		end
	end

	self:_CheckCustomMouseIconGUIIntegrity()

	if self.LockedIcon then
		self._CustomMouseIconGUIInstances.Icon.Image = self.LockedIcon
	end

	if
		self.LockedIcon
		and self.MouseLocked == true
		and UserInputService.MouseIconEnabled
		and (self._CurrentInputMethod == "Touch" or self._CurrentInputMethod == "Gamepad" and self.AdjustedControllerIconDisplay)
	then
		self._CustomMouseIconGUIInstances.Gui.Enabled = true

		UserInputService.MouseIcon = "http://www.roblox.com/asset/?id=116979418511572"
		self._HidingMouseIcon = true
	else
		self._CustomMouseIconGUIInstances.Gui.Enabled = false
		self._HidingMouseIcon = false
	end

	self._ZoomSpring.MinValue = self.MinZoom
	self._ZoomSpring.MaxValue = self.MaxZoom

	self._ZoomSpring.Freq = self.ZoomStiffness

	self._Vector3Spring.Spring.Damping = math.clamp(self.VelocityOffsetDamping, 0, 1)
	self._Vector3Spring.Spring.Frequency = math.clamp(self.VelocityOffsetFrequency, 0.00001, 1e999)

	self._CurrentCamera.FieldOfView = self.FOV

	local position = self._CurrentRootPart.CFrame.Position
	local cframe = CFrame.new(position)

	local cframe2 = CFrame.Angles(0, self._Yaw, 0)
	local cframe3 = CFrame.Angles(self._Pitch, 0, 0)

	local cframe4 = cframe * cframe2

	local vector3 = Vector3.new(self.CameraOffset.X, self.CameraOffset.Y, self.CameraOffset.Z)

	local cframe5 = CFrame.new(vector3.X, 0, 0)
	local cframe6 = CFrame.new(0, vector3.Y, 0)
	local cframe7 = CFrame.new(0, 0, vector3.Z)

	local v5 = cframe2 * cframe5 * (cframe3 * cframe6)

	local v6 = self.FreeCamMode == false and cframe * (v5 * cframe7) or self.FreeCamCFrame

	if self._LastFocusPosition == nil or self._LastRootPartPosition == nil or self._LastCharacterVelocity == nil then
		self._LastFocusPosition = v6.Position
		self._LastRootPartPosition = position
		self._LastCharacterVelocity = Vector3.new()
	end

	local v7 = v6.Position - self._LastFocusPosition
	local lastCharacterVelocity = position - self._LastRootPartPosition

	self._LastFocusPosition = v6.Position
	self._LastRootPartPosition = position

	local v8 = PercentDiffFromA(self._LastCharacterVelocity.Magnitude, lastCharacterVelocity.Magnitude) > self._TeleportationThreshold * (p / (1 / 60))

	if self.FreeCamMode == true then
		self._Vector3Spring:Reset((Vector3.new()))
		self._V3SpringConcluded = true
		v8 = true
	end

	if
		self.VelocityOffset == true
		and v7.Magnitude > self.VelocityOffsetVelocityThreshold
		and lastCharacterVelocity.Magnitude > self.VelocityOffsetVelocityThreshold
		and (v8 == false or self.AllowVelocityOffsetOnTeleport == true)
	then
		self._Vector3Spring:SetGoal(v7 * -1)
		v6 += self._Vector3Spring:Step(p)

		self._V3SpringConcluded = false
	elseif self._V3SpringConcluded == false then
		self._Vector3Spring:SetGoal((Vector3.new()))
		v6 += self._Vector3Spring:Step(p)

		if self._Vector3Spring:GetDisplacement() <= 0.0001 then
			self._V3SpringConcluded = true
		end
	end

	self._LastCharacterVelocity = lastCharacterVelocity

	local total = Vector3.new()
	local total2 = Vector3.new()

	local camShakeInstances = self._CamShakeInstances

	for k, camShakeInstance in camShakeInstances do
		local state = camShakeInstance:GetState()

		if state == CameraShakeState.Inactive and camShakeInstance.DeleteOnInactive then
			self._CamShakeInstancesToRemove[#self._CamShakeInstancesToRemove + 1] = k
		elseif state ~= CameraShakeState.Inactive then
			local v9 = camShakeInstance:_UpdateShake(p)
			total += v9 * camShakeInstance.PositionInfluence
			total2 += v9 * camShakeInstance.RotationInfluence
		end
	end

	for i = #self._CamShakeInstancesToRemove, 1, -1 do
		local v9 = self._CamShakeInstancesToRemove[i]
		table.remove(camShakeInstances, v9)
		self._CamShakeInstancesToRemove[i] = nil
	end

	local v9 = v6 * (CFrame.new(total) * CFrame.Angles(0, math.rad(total2.Y), 0) * CFrame.Angles(math.rad(total2.X), 0, (math.rad(total2.Z))))

	if self.FreeCamMode == true then
		self._CurrentCFrame = v9
		self._CurrentCamera.CFrame = self._CurrentCFrame
		self._CurrentCamera.Focus = v9

		debug.profileend()
	else
		local objectSpace = cframe4:ToObjectSpace(v9)

		local vector3_2 = Vector3.new(position.X, v9.Position.Y, position.Z)
		local v10 = self:_ApplyCorrectionForAxis(
			v9,
			position,
			vector3_2,
			vector3_2 - position,
			p,
			"_YAxisCorrectionValues"
		)

		local position2 = (cframe4 * CFrame.new(objectSpace.X, 0, 0)).Position

		local vector3_3 = Vector3.new(position.X, v10.Position.Y, position.Z)
		local vector3_4 = Vector3.new(position2.X, v10.Position.Y, position2.Z)
		local v11 = self:_ApplyCorrectionForAxis(
			v10,
			vector3_3,
			vector3_4,
			vector3_4 - vector3_3,
			p,
			"_XAxisCorrectionValues"
		)

		local v12 = (cframe4 * CFrame.new(0, 0, objectSpace.Z)).Position - cframe4.Position

		local v13 = v11.Position - v12
		local position3 = v11.Position
		local focus = self:_ApplyCorrectionForAxis(v11, v13, position3, position3 - v13, p, "_ZAxisCorrectionValues")

		local v14 = self._ZoomSpring:Step(p)
		local v15 = focus * CFrame.new(0, 0, v14)

		if
			self._ZoomSpring.Goal == self._ZoomSpring.CurrentPos
			or math.abs(self._ZoomSpring.Goal - self._ZoomSpring.CurrentPos) < 0.0001
		then
			self._ZoomState = "Neutral"
		elseif self._ZoomSpring.Goal > self._ZoomSpring.CurrentPos then
			self._ZoomState = "ZoomingOut"
		elseif self._ZoomSpring.Goal < self._ZoomSpring.CurrentPos then
			self._ZoomState = "ZoomingIn"
		end

		local magnitude = (v15.Position - focus.Position).Magnitude

		local properCorrection = self:_GetProperCorrection(
			p,
			magnitude - ForkedPopper.GetDistance(focus, magnitude),
			magnitude,
			"_ZoomCorrectionValues"
		)
		self._CurrentCFrame = v15 + v15.LookVector.Unit * properCorrection

		self._CurrentCamera.CFrame = self._CurrentCFrame

		self._CurrentCamera.Focus = focus

		self._CurrentCorrectedZoom = v14 - properCorrection

		if self:_IsHumanoidControllable() == true and self.RotateCharacter == true then
			self._CurrentHumanoid.AutoRotate = false
			self._CurrentRootPart.CFrame = cframe2 + self._CurrentRootPart.Position
		end

		self:_HandleCharacterTrasparency()

		debug.profileend()
	end
end

function Src:_GetCollisionRadius()
	if self._CurrentCamera == nil then
		return 0
	end

	local viewportSize = self._CurrentCamera.ViewportSize
	local v5 = viewportSize.X / viewportSize.Y
	local v6 = math.tan((math.rad(self.FOV))) * math.abs(self._CurrentCamera.NearPlaneZ)
	return Vector3.new(v6 * v5, v6, self._CurrentCamera.NearPlaneZ).Magnitude
end

function Src:_GetProperCorrection(p: number, lastCorrection: number, lastMangitude: number, p2: string)
	local properCorrection = self[p2].LastCorrectionReturned
	local lastMangitude2 = self[p2].LastMangitude

	if self[p2].LastCorrection == 0 and lastCorrection == 0 then
		self[p2].Time0Preserved += p
	else
		self[p2].Time0Preserved = 0
	end

	local time0Preserved = self[p2].Time0Preserved

	if lastMangitude < lastMangitude2 then
		properCorrection = math.max(0, properCorrection - (lastMangitude2 - lastMangitude))
	end

	if self.CorrectionReversion == false then
		properCorrection = lastCorrection
	elseif
		self.TimeUntilCorrectionReversion <= time0Preserved
		or p2 == "_ZoomCorrectionValues" and self.TimeUntilCorrectionReversion / 2 < time0Preserved
	then
		if p2 == "_ZoomCorrectionValues" then
			properCorrection = math.max(
				0,
				properCorrection - lastMangitude * p * (self.CorrectionReversionSpeed * 1.75)
			)
		else
			properCorrection = math.max(0, properCorrection - lastMangitude * p * self.CorrectionReversionSpeed)
		end
	elseif properCorrection < lastCorrection then
		properCorrection = lastCorrection
	end

	self[p2].LastCorrectionReturned = properCorrection
	self[p2].LastMangitude = lastMangitude
	self[p2].LastCorrection = lastCorrection

	return properCorrection
end

function Src:_ApplyCorrectionForAxis(cframe: CFrame, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p: number, p2: string)
	local v5 = self.RaycastChannel:Cast(vector3, vector3_3 + vector3_3.Unit * self._CollisionRadius)
	local v6

	if v5 then
		v6 = self:_GetProperCorrection(
			p,
			(v5.Position + v5.Normal * self._CollisionRadius - vector3_2).Magnitude,
			vector3_3.Magnitude,
			p2
		)
	else
		v6 = self:_GetProperCorrection(p, 0, vector3_3.Magnitude, p2)
	end

	return cframe + -vector3_3.Unit * v6
end

local v5 = {
	[Enum.HumanoidStateType.Running] = true,
	[Enum.HumanoidStateType.RunningNoPhysics] = true,
	[Enum.HumanoidStateType.Freefall] = true,
	[Enum.HumanoidStateType.Jumping] = true,
	[Enum.HumanoidStateType.Swimming] = false,
	[Enum.HumanoidStateType.Landed] = true
}

function Src:_IsHumanoidControllable()
	if not self._CurrentHumanoid then
		return false
	end

	return self._CurrentHumanoid.Parent == LocalPlayer.Character and v5[self._CurrentHumanoid:GetState()]
end

function Src:Destroy()
	local index = table.find(v4, self)

	if index == nil then
		return
	end

	self:SetEnabled(false)

	self._Janitor:Destroy()

	for _, customMouseIconGUIInstance in self._CustomMouseIconGUIInstances do
		customMouseIconGUIInstance:Destroy()
	end

	table.remove(v4, index)
end

function Src:SetZoom(goal: number)
	self._ZoomSpring.Goal = goal
end

function Src:ShakeWithInstance(object, flag: boolean?)
	assert(self._Enabled, "Camera must be enabled to shake")

	self._CamShakeInstances[#self._CamShakeInstances + 1] = object

	if flag == true then
		object:StartFadeIn()
	end

	return object
end

function Src:Shake(p: number, p2: number, flag: boolean?, p3: number?, p4: number?, vector3: Vector3?, vector3_2: Vector3?)
	assert(self._Enabled, "Camera must be enabled to shake")

	local v6 = CameraShakeInstance.new(p, p2, p3, p4)

	v6.PositionInfluence = typeof(vector3) == "Vector3" and vector3 or self.CameraShakeDefaultPosInfluence

	v6.RotationInfluence = typeof(vector3_2) == "Vector3" and vector3_2 or self.CameraShakeDefaultRotInfluence

	return self:ShakeWithInstance(v6, flag)
end

function Src:StopShaking(p: number?)
	for _, camShakeInstance in self._CamShakeInstances do
		camShakeInstance:StartFadeOut(p or camShakeInstance.fadeInDuration)
	end
end

function Src:SetCharacter(characterOverride)
	assert(characterOverride ~= nil, "[ShiftUnlocked] Cannot set character because character is nil")
	assert(
		characterOverride:FindFirstChild("Humanoid") ~= nil,
		"[ShiftUnlocked] Cannot set character because character does not have a humanoid"
	)

	if characterOverride == LocalPlayer.Character then
		self._CharacterOverride = nil
		self._CharacterOverriden = false

		self:_OnCurrentCharacterChanged(LocalPlayer.Character)
	else
		self._CharacterOverriden = true
		self._CharacterOverride = characterOverride

		self:_OnCurrentCharacterChanged(characterOverride)
	end
end

function Src:_ApplyInput(p: number, p2: number)
	local cameraYInvertValue = gameSettings:GetCameraYInvertValue()
	local v6 = math.rad((math.clamp(self.PitchLimit, 1, 89.9)))

	self._Yaw += p
	self._Pitch = math.clamp(self._Pitch + p2 * cameraYInvertValue, -v6, v6)
end

function Src:_ProccessGamepadInput(p: number)
	v = self.GamepadKValue
	v2 = self.GamepadLowerKValue
	v3 = self.GamepadDeadzone

	local lastThumbstickPos = GamepadLinearToCurve(self._GamepadPan)

	local v6 = 0
	local now = tick()

	if lastThumbstickPos.X == 0 and lastThumbstickPos.Y == 0 then
		if self._LastThumbstickPos.X == 0 and self._LastThumbstickPos.Y == 0 then
			self._CurrentGamepadSpeed = 0
		end
	else
		local v7 = (now - self._LastThumbstickTime) * 10
		self._CurrentGamepadSpeed += 6 * (v7 ^ 2 / 0.7)

		if self._CurrentGamepadSpeed > 6 then
			self._CurrentGamepadSpeed = 6
		end

		local lastGamepadVelocity = (lastThumbstickPos - self._LastThumbstickPos) / (now - self._LastThumbstickTime)
		local magnitude = (lastGamepadVelocity - self._LastGamepadVelocity).Magnitude

		if magnitude > 12 then
			self._CurrentGamepadSpeed *= 20 / magnitude

			if self._CurrentGamepadSpeed > 6 then
				self._CurrentGamepadSpeed = 6
			end
		end

		v6 = gameSettings.GamepadCameraSensitivity * self._CurrentGamepadSpeed * p
		self._LastGamepadVelocity = lastGamepadVelocity
	end

	self._LastThumbstickPos = lastThumbstickPos
	self._LastThumbstickTime = now

	self:_ApplyInput(
		-lastThumbstickPos.X * v6 * self.GamepadSensitivityModifier.X,
		v6 * lastThumbstickPos.Y * self.GamepadSensitivityModifier.Y
	)
end

function Src:_OnInputChanged(data, flag: boolean)
	if flag == true or self.MouseLocked == false or self.FreeCamMode == true then
		return
	end

	if data.UserInputType == Enum.UserInputType.MouseMovement then
		self:_ApplyInput(-data.Delta.X * self.MouseRadsPerPixel.X, -data.Delta.Y * self.MouseRadsPerPixel.Y)
	elseif data.KeyCode == Enum.KeyCode.Thumbstick2 then
		self._GamepadPan = Vector2.new(data.Position.X, data.Position.Y)
	elseif data.UserInputType == Enum.UserInputType.Touch then
		if #self._ActiveTouchInputs == 1 then
			local v6 = Vector2.new(data.Delta.X, data.Delta.Y) * -1 * self.TouchSensitivityModifier

			self:_ApplyInput(v6.X, v6.Y)
		elseif #self._ActiveTouchInputs == 2 and self.ZoomLocked == false and self._SyncingZoom == false then
			local magnitude = (self._ActiveTouchInputs[1].Position - self._ActiveTouchInputs[2].Position).Magnitude

			if self._LastPinchDiameter then
				self:_ProcessZoomDelta((magnitude - self._LastPinchDiameter) * -1 * self.ZoomSpeedTouch)
			end

			self._LastPinchDiameter = magnitude
		else
			self._LastPinchDiameter = nil
		end
	end
end

function OnDynamicThumbstickFrame(vector2: Vector2): boolean
	local guiObjectsAtPosition = LocalPlayer.PlayerGui:GetGuiObjectsAtPosition(vector2.X, vector2.Y)

	for _, v6 in ipairs(guiObjectsAtPosition) do
		if v6.Name == "DynamicThumbstickFrame" then
			return true
		end
	end

	return false
end

function Src:_OnInputBegun(data, flag: boolean)
	if
		flag == true
		or self.MouseLocked == false
		or self.FreeCamMode == true
		or (data.KeyCode == self.ZoomInKeyboardKey or data.KeyCode == self.ZoomOutKeyboardKey)
		and isInstrumentAudioGuiActive() -- inferred equivalent call
	then
		return
	end

	if data.KeyCode == Enum.KeyCode.Thumbstick2 then
		self._GamepadPan = Vector2.new(data.Position.X, data.Position.Y)
	elseif data.KeyCode == self.ZoomControllerKey then
		self:_OnControllerZoomInput()
	elseif data.KeyCode == self.ZoomInKeyboardKey then
		self._ZoomInKeyDown = true
	elseif data.KeyCode == self.ZoomOutKeyboardKey then
		self._ZoomOutKeyDown = true
	elseif
		data.UserInputType == Enum.UserInputType.Touch
		and OnDynamicThumbstickFrame(Vector2.new(data.Position.X, data.Position.Y)) == false
	then
		self._ActiveTouchInputs[#self._ActiveTouchInputs + 1] = data
	end
end

function Src:_OnInputEnded(p, _: boolean)
	if
		(p.KeyCode == self.ZoomInKeyboardKey or p.KeyCode == self.ZoomOutKeyboardKey)
		and isInstrumentAudioGuiActive() -- inferred equivalent call
	then
		self._ZoomInKeyDown = false
		self._ZoomOutKeyDown = false
	elseif p.KeyCode == Enum.KeyCode.Thumbstick2 then
		self._GamepadPan = Vector2.new(0, 0)
	elseif p.KeyCode == self.ZoomInKeyboardKey then
		self._ZoomInKeyDown = false
	elseif p.KeyCode == self.ZoomOutKeyboardKey then
		self._ZoomOutKeyDown = false
	elseif p.UserInputType == Enum.UserInputType.Touch then
		local index = table.find(self._ActiveTouchInputs, p)

		if index then
			table.remove(self._ActiveTouchInputs, index)
		end

		self._LastPinchDiameter = nil
	end
end

function Src:_KeyboardZoomStep()
	if self.ZoomInKeyboardKey == nil then
		self._ZoomInKeyDown = false
	end

	if self.ZoomOutKeyboardKey == nil then
		self._ZoomOutKeyDown = false
	end

	local v6 = self._ZoomInKeyDown == true and 1 or 0

	local v7 = ((self._ZoomOutKeyDown == true and 1 or 0) - v6) * self.ZoomSpeedKeyboard

	if v7 ~= 0 and self.ZoomLocked == false and self._SyncingZoom == false then
		self:_ProcessZoomDelta(v7)
	end
end

function Src:_OnMouseZoomInput(p: number, _: Vector2, p2: number, flag: boolean)
	if
		flag == true
		or self.ZoomLocked == true
		or self.MouseLocked == false
		or self.FreeCamMode == true
		or self._SyncingZoom == true
	then
		return
	end

	self:_ProcessZoomDelta((-p + p2) * self.ZoomSpeedMouse)
end

function Src:_ProcessZoomDelta(p: number)
	if p ~= 0 and math.abs(self._CurrentCorrectedZoom - self._ZoomSpring.CurrentPos) > 0.0001 then
		self._ZoomSpring.Goal = self._CurrentCorrectedZoom
		self._ZoomSpring.CurrentPos = self._CurrentCorrectedZoom
		self._ZoomSpring.CurrentVelocity = 0
	end

	local goal = self._ZoomSpring.Goal
	local v6

	if p > 0 then
		v6 = goal + p * (1 + goal * self.ZoomSensitivityCurvature)
	else
		v6 = (goal + p) / (1 - p * self.ZoomSensitivityCurvature)
	end

	local goal3 = math.clamp(v6, self.MinZoom, self.MaxZoom)

	self._ZoomSpring.Goal = goal3
end

function Src:_OnControllerZoomInput()
	if self.ZoomLocked == true or self._SyncingZoom == true then
		return
	end

	self.StartZoom = math.clamp(self.StartZoom, self.MinZoom, self.MaxZoom)

	if self.StartZoom == self.MaxZoom and self.StartZoom == self.MinZoom then
		return
	end

	local v6 = {
		self.MinZoom,
		(self.StartZoom - self.MinZoom) / 2,
		self.StartZoom,
		(self.MaxZoom - self.StartZoom) / 2,
		self.MaxZoom
	}

	if self.StartZoom == self.MinZoom then
		table.remove(v6, 1)
		table.remove(v6, 2)
	elseif self.StartZoom - self.MinZoom < 2 then
		table.remove(v6, 2)
	end

	if self.StartZoom == self.MaxZoom then
		table.remove(v6, 4)
		table.remove(v6, 5)
	elseif self.MaxZoom - self.StartZoom < 2 then
		table.remove(v6, 4)
	end

	local v7 = table.find(v6, self._ZoomSpring.Goal)

	if v7 == nil then
		local v8 = math.abs(self._ZoomSpring.Goal - v6[1])
		v7 = 1

		for i = 2, #v6 do
			local v9 = math.abs(self._ZoomSpring.Goal - v6[i])

			if not (v9 < v8) then
				continue
			end

			v7 = i
			v8 = v9
		end
	end

	if v7 == #v6 then
		self._ControllerZoomCycleInverted = true
	elseif v7 == 1 then
		self._ControllerZoomCycleInverted = false
	end

	local goal = self._ControllerZoomCycleInverted and v6[v7 - 1] or v6[v7 + 1]

	if
		math.abs(self._CurrentCorrectedZoom - self._ZoomSpring.CurrentPos) > 0.0001
		and self._CurrentCorrectedZoom < goal
		and v7 ~= 1
	then
		self._ControllerZoomCycleInverted = true

		while self._CurrentCorrectedZoom < goal and goal ~= v6[1] do
			v7 -= 1
			goal = v6[v7]
		end
	end

	self._ZoomSpring.Goal = goal
end

local v6 = {
	[Enum.UserInputType.MouseMovement] = "Mouse&Keyboard",
	[Enum.UserInputType.Keyboard] = "Mouse&Keyboard",
	[Enum.UserInputType.MouseButton1] = "Mouse&Keyboard",
	[Enum.UserInputType.MouseButton2] = "Mouse&Keyboard",
	[Enum.UserInputType.MouseButton3] = "Mouse&Keyboard",
	[Enum.UserInputType.MouseWheel] = "Mouse&Keyboard",
	[Enum.UserInputType.Gyro] = "Touch",
	[Enum.UserInputType.Touch] = "Touch",
	[Enum.UserInputType.Gamepad1] = "Gamepad",
	[Enum.UserInputType.Gamepad2] = "Gamepad",
	[Enum.UserInputType.Gamepad3] = "Gamepad",
	[Enum.UserInputType.Gamepad4] = "Gamepad",
	[Enum.UserInputType.Gamepad5] = "Gamepad",
	[Enum.UserInputType.Gamepad6] = "Gamepad",
	[Enum.UserInputType.Gamepad7] = "Gamepad",
	[Enum.UserInputType.Gamepad8] = "Gamepad"
}

function Src:_OnInputTypeChanged(p)
	if v6[p] then
		self._CurrentInputMethod = v6[p]
	end
end

function Src:_GetCurrentInputMethod()
	return v6[UserInputService:GetLastInputType()]
end

function Src:_OnCurrentCharacterChanged(instance)
	if instance == nil then
		self._CurrentHumanoid = nil
		self._CurrentRootPart = nil
	else
		local humanoid = instance:WaitForChild("Humanoid")
		self._CurrentHumanoid = humanoid
		self._CurrentRootPart = humanoid.RootPart
	end
end

function Src:_CurrentCameraChanged(currentCamera)
	self._CurrentCamera = currentCamera

	if currentCamera ~= nil then
		currentCamera.CameraType = Enum.CameraType.Scriptable
		self._CollisionRadius = self:_GetCollisionRadius()

		self._Janitor:Add(currentCamera:GetPropertyChangedSignal("CameraType"):Connect(function()
			currentCamera.CameraType = Enum.CameraType.Scriptable
		end), "Disconnect", "CameraTypeChanged")

		self._Janitor:Add(currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			self._CollisionRadius = self:_GetCollisionRadius()
		end), "Disconnect", "ViewportSizeChanged")

		self._Janitor:Add(currentCamera:GetPropertyChangedSignal("FieldOfView"):Connect(function()
			self._CollisionRadius = self:_GetCollisionRadius()
		end), "Disconnect", "FieldOfViewChanged")

		self._Janitor:Add(currentCamera:GetPropertyChangedSignal("NearPlaneZ"):Connect(function()
			self._CollisionRadius = self:_GetCollisionRadius()
		end), "Disconnect", "NearPlaneZChanged")
	end
end

function Src:_HandleCharacterTrasparency()
	local currentRootPart = self._CurrentRootPart
	local parent = self._CurrentHumanoid.Parent

	local magnitude = (self._CurrentCFrame.Position - currentRootPart.Position).Magnitude

	if magnitude <= self.ObstructionRange then
		local localTransparencyModifier = math.max(0.5, 1.1 - magnitude / self.ObstructionRange)

		for _, part in parent:GetDescendants() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = localTransparencyModifier
			end
		end
	elseif self._LastDistanceFromRoot <= self.ObstructionRange then
		for _, part in parent:GetDescendants() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = 0
			end
		end
	end

	self._LastDistanceFromRoot = magnitude
end

function Src:_CheckCustomMouseIconGUIIntegrity()
	for _, customMouseIconGUIInstance in self._CustomMouseIconGUIInstances do
		if not customMouseIconGUIInstance:FindFirstAncestorOfClass("PlayerGui") then
			for _, customMouseIconGUIInstance2 in self._CustomMouseIconGUIInstances do
				customMouseIconGUIInstance2:Destroy()
			end

			self._CustomMouseIconGUIInstances = CreateMouseIconGui()
			break
		end
	end
end

return Src