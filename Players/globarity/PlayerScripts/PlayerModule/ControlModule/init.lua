local class = {}
class.__index = class

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local VRService = game:GetService("VRService")

local Keyboard = require(script:WaitForChild("Keyboard"))
local Gamepad = require(script:WaitForChild("Gamepad"))
local DynamicThumbstick = require(script:WaitForChild("DynamicThumbstick"))

local success, result = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserHideControlsWhenMenuOpen")
end)

local v = success and result

local success2, result2 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserDynamicThumbstickSafeAreaUpdate")
end)

local v2 = success2 and result2

local TouchThumbstick = require(script:WaitForChild("TouchThumbstick"))

local ClickToMoveController = require(script:WaitForChild("ClickToMoveController"))
local TouchJump = require(script:WaitForChild("TouchJump"))

local VehicleController = require(script:WaitForChild("VehicleController"))

local value = Enum.ContextActionPriority.Medium.Value

local v3 = {
	[Enum.TouchMovementMode.DPad] = DynamicThumbstick,
	[Enum.DevTouchMovementMode.DPad] = DynamicThumbstick,
	[Enum.TouchMovementMode.Thumbpad] = DynamicThumbstick,
	[Enum.DevTouchMovementMode.Thumbpad] = DynamicThumbstick,
	[Enum.TouchMovementMode.Thumbstick] = TouchThumbstick,
	[Enum.DevTouchMovementMode.Thumbstick] = TouchThumbstick,
	[Enum.TouchMovementMode.DynamicThumbstick] = DynamicThumbstick,
	[Enum.DevTouchMovementMode.DynamicThumbstick] = DynamicThumbstick,
	[Enum.TouchMovementMode.ClickToMove] = ClickToMoveController,
	[Enum.DevTouchMovementMode.ClickToMove] = ClickToMoveController,
	[Enum.TouchMovementMode.Default] = DynamicThumbstick,
	[Enum.ComputerMovementMode.Default] = Keyboard,
	[Enum.ComputerMovementMode.KeyboardMouse] = Keyboard,
	[Enum.DevComputerMovementMode.KeyboardMouse] = Keyboard,
	[Enum.DevComputerMovementMode.Scriptable] = nil,
	[Enum.ComputerMovementMode.ClickToMove] = ClickToMoveController,
	[Enum.DevComputerMovementMode.ClickToMove] = ClickToMoveController
}

local v4 = {
	[Enum.UserInputType.Keyboard] = Keyboard,
	[Enum.UserInputType.MouseButton1] = Keyboard,
	[Enum.UserInputType.MouseButton2] = Keyboard,
	[Enum.UserInputType.MouseButton3] = Keyboard,
	[Enum.UserInputType.MouseWheel] = Keyboard,
	[Enum.UserInputType.MouseMovement] = Keyboard,
	[Enum.UserInputType.Gamepad1] = Gamepad,
	[Enum.UserInputType.Gamepad2] = Gamepad,
	[Enum.UserInputType.Gamepad3] = Gamepad,
	[Enum.UserInputType.Gamepad4] = Gamepad
}

local v5 = nil

function class.new()
	local object = setmetatable({}, class)

	object.controllers = {}

	object.activeControlModule = nil
	object.activeController = nil
	object.touchJumpController = nil
	object.moveFunction = Players.LocalPlayer.Move
	object.humanoid = nil
	object.lastInputType = Enum.UserInputType.None
	object.controlsEnabled = true

	object.humanoidSeatedConn = nil
	object.vehicleController = nil

	object.touchControlFrame = nil
	object.currentTorsoAngle = 0

	if v then
		GuiService.MenuOpened:Connect(function()
			if object.touchControlFrame and object.touchControlFrame.Visible then
				object.touchControlFrame.Visible = false
			end
		end)

		GuiService.MenuClosed:Connect(function()
			if object.touchControlFrame then
				object.touchControlFrame.Visible = true
			end
		end)
	end

	object.vehicleController = VehicleController.new(value)

	Players.LocalPlayer.CharacterAdded:Connect(function(character)
		object:OnCharacterAdded(character)
	end)
	Players.LocalPlayer.CharacterRemoving:Connect(function(character)
		object:OnCharacterRemoving(character)
	end)

	if Players.LocalPlayer.Character then
		object:OnCharacterAdded(Players.LocalPlayer.Character)
	end

	RunService:BindToRenderStep("ControlScriptRenderstep", Enum.RenderPriority.Input.Value, function(p)
		object:OnRenderStepped(p)
	end)

	UserInputService.LastInputTypeChanged:Connect(function(p)
		object:OnLastInputTypeChanged(p)
	end)

	UserGameSettings:GetPropertyChangedSignal("TouchMovementMode"):Connect(function()
		object:OnTouchMovementModeChange()
	end)
	Players.LocalPlayer:GetPropertyChangedSignal("DevTouchMovementMode"):Connect(function()
		object:OnTouchMovementModeChange()
	end)

	UserGameSettings:GetPropertyChangedSignal("ComputerMovementMode"):Connect(function()
		object:OnComputerMovementModeChange()
	end)
	Players.LocalPlayer:GetPropertyChangedSignal("DevComputerMovementMode"):Connect(function()
		object:OnComputerMovementModeChange()
	end)

	object.playerGui = nil
	object.touchGui = nil
	object.playerGuiAddedConn = nil

	GuiService:GetPropertyChangedSignal("TouchControlsEnabled"):Connect(function()
		object:UpdateTouchGuiVisibility()
		object:UpdateActiveControlModuleEnabled()
	end)

	if not UserInputService.TouchEnabled then
		object:OnLastInputTypeChanged(UserInputService:GetLastInputType())

		return object
	end

	object.playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")

	if not object.playerGui then
		object.playerGuiAddedConn = Players.LocalPlayer.ChildAdded:Connect(function(playerGui)
			if playerGui:IsA("PlayerGui") then
				object.playerGui = playerGui
				object:CreateTouchGuiContainer()
				object.playerGuiAddedConn:Disconnect()
				object.playerGuiAddedConn = nil
				object:OnLastInputTypeChanged(UserInputService:GetLastInputType())
			end
		end)
		return object
	end

	object:CreateTouchGuiContainer()
	object:OnLastInputTypeChanged(UserInputService:GetLastInputType())
	return object
end

function class:GetMoveVector()
	if self.activeController then
		return self.activeController:GetMoveVector()
	end

	return Vector3.new(0, 0, 0)
end

local function NormalizeAngle(p) -- 4 equivalent calls inferred from this helper
	local angle = (p + 12.566370614359172) % 6.283185307179586

	if angle > 3.141592653589793 then
		angle -= 6.283185307179586
	end

	return angle
end

local function AverageAngle(p, p2) -- 1 equivalent call inferred from this helper
	return NormalizeAngle(p + NormalizeAngle(p2 - p) / 2) -- inferred equivalent call
end

function class:GetEstimatedVRTorsoFrame()
	local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
	local _, v6, _ = userCFrame:ToEulerAnglesYXZ()
	local currentTorsoAngle = -v6

	if
		VRService:GetUserCFrameEnabled(Enum.UserCFrame.RightHand)
		and VRService:GetUserCFrameEnabled(Enum.UserCFrame.LeftHand)
	then
		local userCFrame2 = VRService:GetUserCFrame(Enum.UserCFrame.LeftHand)
		local userCFrame3 = VRService:GetUserCFrame(Enum.UserCFrame.RightHand)

		local v7 = userCFrame.Position - userCFrame2.Position
		local v8 = userCFrame.Position - userCFrame3.Position
		local averageAngle = AverageAngle(-math.atan2(v7.X, v7.Z), -math.atan2(v8.X, v8.Z)) -- inferred equivalent call

		local angle = NormalizeAngle(currentTorsoAngle - self.currentTorsoAngle) -- inferred equivalent call
		local v9
		local angle2 = NormalizeAngle(averageAngle - self.currentTorsoAngle) -- inferred equivalent call

		if angle2 > -1.5707963267948966 then
			v9 = angle2 < 1.5707963267948966
		else
			v9 = false
		end

		if not v9 then
			angle2 = angle
		end

		local v10 = math.min(angle2, angle)
		local v11 = math.max(angle2, angle)

		local v12 = 0

		if v10 > 0 then
			v12 = v10
		elseif v11 < 0 then
			v12 = v11
		end

		self.currentTorsoAngle = v12 + self.currentTorsoAngle
	else
		self.currentTorsoAngle = currentTorsoAngle
	end

	return CFrame.new(userCFrame.Position) * CFrame.fromEulerAnglesYXZ(0, -self.currentTorsoAngle, 0)
end

function class.GetActiveController(p)
	return p.activeController
end

function class:UpdateActiveControlModuleEnabled()
	local function fn()
		if self.activeControlModule == ClickToMoveController then
			self.activeController:Enable(
				true,
				Players.LocalPlayer.DevComputerMovementMode == Enum.DevComputerMovementMode.UserChoice,
				self.touchJumpController
			)
		elseif self.touchControlFrame then
			self.activeController:Enable(true, self.touchControlFrame)
		else
			self.activeController:Enable(true)
		end
	end

	if not self.activeController then
		return
	end

	if
		self.controlsEnabled
		and (GuiService.TouchControlsEnabled or not UserInputService.TouchEnabled or self.activeControlModule ~= ClickToMoveController and self.activeControlModule ~= TouchThumbstick and self.activeControlModule ~= DynamicThumbstick)
	then
		fn()
		return
	end

	local function fn2() -- 1 equivalent call inferred from this helper
		self.activeController:Enable(false)

		if self.moveFunction then
			self.moveFunction(Players.LocalPlayer, Vector3.new(0, 0, 0), true)
		end
	end

	fn2() -- inferred equivalent call
end

function class:Enable(flag: boolean?)
	self.controlsEnabled = flag == nil or flag

	if not self.activeController then
		return
	end

	self:UpdateActiveControlModuleEnabled()
end

function class:Disable()
	self.controlsEnabled = false

	self:UpdateActiveControlModuleEnabled()
end

function class:SelectComputerMovementModule()
	if not (UserInputService.KeyboardEnabled or UserInputService.GamepadEnabled) then
		return nil, false
	end

	local devComputerMovementMode = Players.LocalPlayer.DevComputerMovementMode
	local v6

	if devComputerMovementMode == Enum.DevComputerMovementMode.UserChoice then
		v6 = v4[v5]

		if UserGameSettings.ComputerMovementMode == Enum.ComputerMovementMode.ClickToMove and v6 == Keyboard then
			v6 = ClickToMoveController
		end
	else
		v6 = v3[devComputerMovementMode]

		if not v6 and devComputerMovementMode ~= Enum.DevComputerMovementMode.Scriptable then
			warn("No character control module is associated with DevComputerMovementMode ", devComputerMovementMode)
		end
	end

	if v6 then
		return v6, true
	end

	if devComputerMovementMode == Enum.DevComputerMovementMode.Scriptable then
		return nil, true
	end

	return nil, false
end

function class:SelectTouchModule()
	if not UserInputService.TouchEnabled then
		return nil, false
	end

	local devTouchMovementMode = Players.LocalPlayer.DevTouchMovementMode
	local v6

	if devTouchMovementMode == Enum.DevTouchMovementMode.UserChoice then
		v6 = v3[UserGameSettings.TouchMovementMode]

		return v6, true
	end

	if devTouchMovementMode == Enum.DevTouchMovementMode.Scriptable then
		return nil, true
	end

	v6 = v3[devTouchMovementMode]

	return v6, true
end

local function getGamepadRightThumbstickPosition()
	local gamepadState = UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1)

	for _, v6 in pairs(gamepadState) do
		if v6.KeyCode == Enum.KeyCode.Thumbstick2 then
			return v6.Position
		end
	end

	return Vector3.new(0, 0, 0)
end

function class:calculateRawMoveVector(object, vector3: Vector3)
	local currentCamera = Workspace.CurrentCamera

	if not currentCamera then
		return vector3
	end

	local cframe = currentCamera.CFrame

	if VRService.VREnabled and object.RootPart then
		VRService:GetUserCFrame(Enum.UserCFrame.Head)

		local estimatedVRTorsoFrame = self:GetEstimatedVRTorsoFrame()

		if (currentCamera.Focus.Position - cframe.Position).Magnitude < 3 then
			cframe *= estimatedVRTorsoFrame
		else
			cframe = currentCamera.CFrame * (estimatedVRTorsoFrame.Rotation + estimatedVRTorsoFrame.Position * currentCamera.HeadScale)
		end
	end

	if object:GetState() == Enum.HumanoidStateType.Swimming then
		if not VRService.VREnabled then
			return cframe:VectorToWorldSpace(vector3)
		end

		local vector3_2 = Vector3.new(vector3.X, 0, vector3.Z)

		if vector3_2.Magnitude < 0.01 then
			return Vector3.new(0, 0, 0)
		end

		local v6 = -getGamepadRightThumbstickPosition().Y * 1.3962634015954636
		local v7 = math.atan2(-vector3_2.X, -vector3_2.Z)
		local _, v8, _ = cframe:ToEulerAnglesYXZ()
		local v9 = v7 + v8
		return CFrame.fromEulerAnglesYXZ(v6, v9, 0).LookVector
	else
		local _, _, _, v6, v7, v8, _, _, v9, _, _, v10 = cframe:GetComponents()

		if v9 < 1 and v9 > -1 then
			v6 = v10
		else
			v8 = -v7 * math.sign(v9)
		end

		local v11 = math.sqrt(v6 * v6 + v8 * v8)
		return (Vector3.new((v6 * vector3.X + v8 * vector3.Z) / v11, 0, (v6 * vector3.Z - v8 * vector3.X) / v11))
	end
end

function class:OnRenderStepped(p)
	if self.activeController and self.activeController.enabled and self.humanoid then
		self.activeController:OnRenderStepped(p)

		local moveVector = self.activeController:GetMoveVector()
		local v6 = self.activeController:IsMoveVectorCameraRelative()

		local clickToMoveController = self:GetClickToMoveController()

		if self.activeController ~= clickToMoveController then
			if moveVector.magnitude > 0 then
				clickToMoveController:CleanupPath()
			else
				clickToMoveController:OnRenderStepped(p)
				moveVector = clickToMoveController:GetMoveVector()
				v6 = clickToMoveController:IsMoveVectorCameraRelative()
			end
		end

		if self.vehicleController then
			local _
			moveVector, _ = self.vehicleController:Update(moveVector, v6, self.activeControlModule == Gamepad)
		end

		if v6 then
			moveVector = self:calculateRawMoveVector(self.humanoid, moveVector)
		end

		self.moveFunction(Players.LocalPlayer, moveVector, false)

		self.humanoid.Jump = self.activeController:GetIsJumping()
			or self.touchJumpController and self.touchJumpController:GetIsJumping()
	end
end

function class:OnHumanoidSeated(flag: boolean, vehicleSeat)
	if flag then
		if vehicleSeat and vehicleSeat:IsA("VehicleSeat") then
			if not self.vehicleController then
				self.vehicleController = self.vehicleController.new(value)
			end

			self.vehicleController:Enable(true, vehicleSeat)
		end
	elseif self.vehicleController then
		self.vehicleController:Enable(false, vehicleSeat)
	end
end

function class:OnCharacterAdded(instance)
	self.humanoid = instance:FindFirstChildOfClass("Humanoid")

	while not self.humanoid do
		instance.ChildAdded:wait()
		self.humanoid = instance:FindFirstChildOfClass("Humanoid")
	end

	self:UpdateTouchGuiVisibility()

	if self.humanoidSeatedConn then
		self.humanoidSeatedConn:Disconnect()
		self.humanoidSeatedConn = nil
	end

	self.humanoidSeatedConn = self.humanoid.Seated:Connect(function(p, p2)
		self:OnHumanoidSeated(p, p2)
	end)
end

function class:OnCharacterRemoving(_)
	self.humanoid = nil

	self:UpdateTouchGuiVisibility()
end

function class:UpdateTouchGuiVisibility()
	if self.touchGui then
		local touchControlsEnabled = self.humanoid and GuiService.TouchControlsEnabled
		self.touchGui.Enabled = touchControlsEnabled and true or false
	end
end

function class:SwitchToController(activeControlModule)
	if activeControlModule then
		if not self.controllers[activeControlModule] then
			self.controllers[activeControlModule] = activeControlModule.new(value)
		end

		if self.activeController ~= self.controllers[activeControlModule] then
			if self.activeController then
				self.activeController:Enable(false)
			end

			self.activeController = self.controllers[activeControlModule]
			self.activeControlModule = activeControlModule

			if
				self.touchControlFrame
				and (self.activeControlModule == ClickToMoveController or self.activeControlModule == TouchThumbstick or self.activeControlModule == DynamicThumbstick)
			then
				if not self.controllers[TouchJump] then
					self.controllers[TouchJump] = TouchJump.new()
				end

				self.touchJumpController = self.controllers[TouchJump]
				self.touchJumpController:Enable(true, self.touchControlFrame)
			elseif self.touchJumpController then
				self.touchJumpController:Enable(false)
			end

			self:UpdateActiveControlModuleEnabled()
		end
	else
		if self.activeController then
			self.activeController:Enable(false)
		end

		self.activeController = nil
		self.activeControlModule = nil
	end
end

function class:OnLastInputTypeChanged(p)
	if v5 == p then
		warn("LastInputType Change listener called with current type.")
	end

	v5 = p

	if v5 == Enum.UserInputType.Touch then
		local touchModule, v6 = self:SelectTouchModule()

		if v6 then
			while not self.touchControlFrame do
				wait()
			end

			self:SwitchToController(touchModule)
		end
	elseif v4[v5] ~= nil then
		local computerMovementModule = self:SelectComputerMovementModule()

		if computerMovementModule then
			self:SwitchToController(computerMovementModule)
		end
	end

	self:UpdateTouchGuiVisibility()
end

function class:OnComputerMovementModeChange()
	local computerMovementModule, v6 = self:SelectComputerMovementModule()

	if v6 then
		self:SwitchToController(computerMovementModule)
	end
end

function class:OnTouchMovementModeChange()
	local touchModule, v6 = self:SelectTouchModule()

	if v6 then
		while not self.touchControlFrame do
			wait()
		end

		self:SwitchToController(touchModule)
	end
end

function class:CreateTouchGuiContainer()
	if self.touchGui then
		self.touchGui:Destroy()
	end

	self.touchGui = Instance.new("ScreenGui")
	self.touchGui.Name = "TouchGui"
	self.touchGui.ResetOnSpawn = false
	self.touchGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	self:UpdateTouchGuiVisibility()

	if v2 then
		self.touchGui.ClipToDeviceSafeArea = false
	end

	self.touchControlFrame = Instance.new("Frame")
	self.touchControlFrame.Name = "TouchControlFrame"
	self.touchControlFrame.Size = UDim2.new(1, 0, 1, 0)
	self.touchControlFrame.BackgroundTransparency = 1
	self.touchControlFrame.Parent = self.touchGui

	self.touchGui.Parent = self.playerGui
end

function class:GetClickToMoveController()
	if not self.controllers[ClickToMoveController] then
		self.controllers[ClickToMoveController] = ClickToMoveController.new(value)
	end

	return self.controllers[ClickToMoveController]
end

return class.new()