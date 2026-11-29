local class = {}
class.__index = class

local v = {
	"CameraMinZoomDistance",
	"CameraMaxZoomDistance",
	"CameraMode",
	"DevCameraOcclusionMode",
	"DevComputerCameraMode",
	"DevTouchCameraMode",
	"DevComputerMovementMode",
	"DevTouchMovementMode",
	"DevEnableMouseLock"
}

local v2 = {
	"ComputerCameraMovementMode",
	"ComputerMovementMode",
	"ControlMode",
	"GamepadCameraSensitivity",
	"MouseSensitivity",
	"RotationType",
	"TouchCameraMovementMode",
	"TouchMovementMode"
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VRService = game:GetService("VRService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local CameraUtils = require(script:WaitForChild("CameraUtils"))
local CameraInput = require(script:WaitForChild("CameraInput"))

local ClassicCamera = require(script:WaitForChild("ClassicCamera"))
local OrbitalCamera = require(script:WaitForChild("OrbitalCamera"))
local LegacyCamera = require(script:WaitForChild("LegacyCamera"))
local VehicleCamera = require(script:WaitForChild("VehicleCamera"))

local VRCamera = require(script:WaitForChild("VRCamera"))
local VRVehicleCamera = require(script:WaitForChild("VRVehicleCamera"))

local Invisicam = require(script:WaitForChild("Invisicam"))
local Poppercam = require(script:WaitForChild("Poppercam"))

local TransparencyController = require(script:WaitForChild("TransparencyController"))
local SmoothShiftLock = require(script:WaitForChild("SmoothShiftLock"))

local v3 = {}
local activeOcclusionModules = {}

local PlayerScripts = Players.LocalPlayer:WaitForChild("PlayerScripts")

PlayerScripts:RegisterTouchCameraMovementMode(Enum.TouchCameraMovementMode.Default)
PlayerScripts:RegisterTouchCameraMovementMode(Enum.TouchCameraMovementMode.Follow)
PlayerScripts:RegisterTouchCameraMovementMode(Enum.TouchCameraMovementMode.Classic)

PlayerScripts:RegisterComputerCameraMovementMode(Enum.ComputerCameraMovementMode.Default)
PlayerScripts:RegisterComputerCameraMovementMode(Enum.ComputerCameraMovementMode.Follow)
PlayerScripts:RegisterComputerCameraMovementMode(Enum.ComputerCameraMovementMode.Classic)
PlayerScripts:RegisterComputerCameraMovementMode(Enum.ComputerCameraMovementMode.CameraToggle)

function class.new()
	local object = setmetatable({}, class)

	object.activeCameraController = nil
	object.activeOcclusionModule = nil
	object.activeTransparencyController = nil
	object.activeMouseLockController = nil

	object.currentComputerCameraMovementMode = nil

	object.cameraSubjectChangedConn = nil
	object.cameraTypeChangedConn = nil

	for _, v4 in pairs(Players:GetPlayers()) do
		object:OnPlayerAdded(v4)
	end

	Players.PlayerAdded:Connect(function(player)
		object:OnPlayerAdded(player)
	end)

	object.activeTransparencyController = TransparencyController.new()
	object.activeTransparencyController:Enable(true)

	if not UserInputService.TouchEnabled then
		object.activeMouseLockController = SmoothShiftLock.new()
		local bindableToggleEvent = object.activeMouseLockController:GetBindableToggleEvent()

		if bindableToggleEvent then
			bindableToggleEvent:Connect(function()
				object:OnMouseLockToggled()
			end)
		end
	end

	object:ActivateCameraController(object:GetCameraControlChoice())
	object:ActivateOcclusionModule(Players.LocalPlayer.DevCameraOcclusionMode)
	object:OnCurrentCameraChanged()
	RunService:BindToRenderStep("cameraRenderUpdate", Enum.RenderPriority.Camera.Value, function(p)
		object:Update(p)
	end)

	for _, propertyName in pairs(v) do
		Players.LocalPlayer:GetPropertyChangedSignal(propertyName):Connect(function()
			object:OnLocalPlayerCameraPropertyChanged(propertyName)
		end)
	end

	for _, propertyName in pairs(v2) do
		UserGameSettings:GetPropertyChangedSignal(propertyName):Connect(function()
			object:OnUserGameSettingsPropertyChanged(propertyName)
		end)
	end

	game.Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		object:OnCurrentCameraChanged()
	end)

	return object
end

function class:GetCameraMovementModeFromSettings()
	if Players.LocalPlayer.CameraMode == Enum.CameraMode.LockFirstPerson then
		return CameraUtils.ConvertCameraModeEnumToStandard(Enum.ComputerCameraMovementMode.Classic)
	end

	local selected, v4

	if UserInputService.TouchEnabled then
		selected = CameraUtils.ConvertCameraModeEnumToStandard(Players.LocalPlayer.DevTouchCameraMode)
		v4 = CameraUtils.ConvertCameraModeEnumToStandard(UserGameSettings.TouchCameraMovementMode)
	else
		selected = CameraUtils.ConvertCameraModeEnumToStandard(Players.LocalPlayer.DevComputerCameraMode)
		v4 = CameraUtils.ConvertCameraModeEnumToStandard(UserGameSettings.ComputerCameraMovementMode)
	end

	if selected == Enum.DevComputerCameraMovementMode.UserChoice then
		return v4
	end

	return selected
end

function class:ActivateOcclusionModule(occlusionMode)
	local v4

	if occlusionMode == Enum.DevCameraOcclusionMode.Zoom then
		v4 = Poppercam
	elseif occlusionMode == Enum.DevCameraOcclusionMode.Invisicam then
		v4 = Invisicam
	else
		warn("CameraScript ActivateOcclusionModule called with unsupported mode")
		return
	end

	self.occlusionMode = occlusionMode

	if self.activeOcclusionModule and self.activeOcclusionModule:GetOcclusionMode() == occlusionMode then
		if not self.activeOcclusionModule:GetEnabled() then
			self.activeOcclusionModule:Enable(true)
		end
	else
		local activeOcclusionModule = self.activeOcclusionModule

		self.activeOcclusionModule = activeOcclusionModules[v4]

		if not self.activeOcclusionModule then
			self.activeOcclusionModule = v4.new()

			if self.activeOcclusionModule then
				activeOcclusionModules[v4] = self.activeOcclusionModule
			end
		end

		if self.activeOcclusionModule then
			if self.activeOcclusionModule:GetOcclusionMode() ~= occlusionMode then
				warn(
					"CameraScript ActivateOcclusionModule mismatch: ",
					self.activeOcclusionModule:GetOcclusionMode(),
					"~=",
					occlusionMode
				)
			end

			if activeOcclusionModule then
				if activeOcclusionModule == self.activeOcclusionModule then
					warn("CameraScript ActivateOcclusionModule failure to detect already running correct module")
				else
					activeOcclusionModule:Enable(false)
				end
			end

			if occlusionMode == Enum.DevCameraOcclusionMode.Invisicam then
				if Players.LocalPlayer.Character then
					self.activeOcclusionModule:CharacterAdded(Players.LocalPlayer.Character, Players.LocalPlayer)
				end
			else
				for _, v5 in pairs(Players:GetPlayers()) do
					if v5 and v5.Character then
						self.activeOcclusionModule:CharacterAdded(v5.Character, v5)
					end
				end

				self.activeOcclusionModule:OnCameraSubjectChanged(game.Workspace.CurrentCamera.CameraSubject)
			end

			self.activeOcclusionModule:Enable(true)
		end
	end
end

function class:ShouldUseVehicleCamera()
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return false
	end

	local cameraType = currentCamera.CameraType
	local cameraSubject = currentCamera.CameraSubject

	local v4 = cameraType == Enum.CameraType.Custom or cameraType == Enum.CameraType.Follow
	local v5 = cameraSubject and cameraSubject:IsA("VehicleSeat") or false
	local v6 = self.occlusionMode ~= Enum.DevCameraOcclusionMode.Invisicam

	return v5 and v4 and v6
end

function class:ActivateCameraController(p, p2)
	local v4 = nil

	if p2 ~= nil then
		if p2 == Enum.CameraType.Scriptable then
			if self.activeCameraController then
				self.activeCameraController:Enable(false)
				self.activeCameraController = nil
			end

			return
		elseif p2 == Enum.CameraType.Custom then
			p = self:GetCameraMovementModeFromSettings()
		elseif p2 == Enum.CameraType.Track then
			p = Enum.ComputerCameraMovementMode.Classic
		elseif p2 == Enum.CameraType.Follow then
			p = Enum.ComputerCameraMovementMode.Follow
		elseif p2 == Enum.CameraType.Orbital then
			p = Enum.ComputerCameraMovementMode.Orbital
		elseif p2 == Enum.CameraType.Attach or p2 == Enum.CameraType.Watch or p2 == Enum.CameraType.Fixed then
			v4 = LegacyCamera
		else
			warn("CameraScript encountered an unhandled Camera.CameraType value: ", p2)
		end
	end

	if not v4 then
		if VRService.VREnabled then
			v4 = VRCamera
		elseif
			p == Enum.ComputerCameraMovementMode.Classic
			or p == Enum.ComputerCameraMovementMode.Follow
			or p == Enum.ComputerCameraMovementMode.Default
			or p == Enum.ComputerCameraMovementMode.CameraToggle
		then
			v4 = ClassicCamera
		elseif p == Enum.ComputerCameraMovementMode.Orbital then
			v4 = OrbitalCamera
		else
			warn("ActivateCameraController did not select a module.")
			return
		end
	end

	if self:ShouldUseVehicleCamera() then
		if VRService.VREnabled then
			v4 = VRVehicleCamera
		else
			v4 = VehicleCamera
		end
	end

	local activeCameraController

	if v3[v4] then
		activeCameraController = v3[v4]

		if activeCameraController.Reset then
			activeCameraController:Reset()
		end
	else
		activeCameraController = v4.new()
		v3[v4] = activeCameraController
	end

	if self.activeCameraController then
		if self.activeCameraController == activeCameraController then
			if not self.activeCameraController:GetEnabled() then
				self.activeCameraController:Enable(true)
			end
		else
			self.activeCameraController:Enable(false)
			self.activeCameraController = activeCameraController
			self.activeCameraController:Enable(true)
		end
	elseif activeCameraController ~= nil then
		self.activeCameraController = activeCameraController
		self.activeCameraController:Enable(true)
	end

	if self.activeCameraController then
		if p == nil then
			if p2 ~= nil then
				self.activeCameraController:SetCameraType(p2)
			end
		else
			self.activeCameraController:SetCameraMovementMode(p)
		end
	end
end

function class:OnCameraSubjectChanged()
	local currentCamera = workspace.CurrentCamera
	local cameraSubject = currentCamera and currentCamera.CameraSubject

	if self.activeTransparencyController then
		self.activeTransparencyController:SetSubject(cameraSubject)
	end

	if self.activeOcclusionModule then
		self.activeOcclusionModule:OnCameraSubjectChanged(cameraSubject)
	end

	self:ActivateCameraController(nil, currentCamera.CameraType)
end

function class:OnCameraTypeChanged(p)
	if p == Enum.CameraType.Scriptable and UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
		CameraUtils.restoreMouseBehavior()
	end

	self:ActivateCameraController(nil, p)
end

function class:OnCurrentCameraChanged()
	local currentCamera = game.Workspace.CurrentCamera

	if not currentCamera then
		return
	end

	if self.cameraSubjectChangedConn then
		self.cameraSubjectChangedConn:Disconnect()
	end

	if self.cameraTypeChangedConn then
		self.cameraTypeChangedConn:Disconnect()
	end

	self.cameraSubjectChangedConn = currentCamera:GetPropertyChangedSignal("CameraSubject"):Connect(function()
		self:OnCameraSubjectChanged(currentCamera.CameraSubject)
	end)

	self.cameraTypeChangedConn = currentCamera:GetPropertyChangedSignal("CameraType"):Connect(function()
		self:OnCameraTypeChanged(currentCamera.CameraType)
	end)

	self:OnCameraSubjectChanged(currentCamera.CameraSubject)
	self:OnCameraTypeChanged(currentCamera.CameraType)
end

function class:OnLocalPlayerCameraPropertyChanged(p: string)
	if p == "CameraMode" then
		if Players.LocalPlayer.CameraMode == Enum.CameraMode.LockFirstPerson then
			if not self.activeCameraController or self.activeCameraController:GetModuleName() ~= "ClassicCamera" then
				self:ActivateCameraController(CameraUtils.ConvertCameraModeEnumToStandard(Enum.DevComputerCameraMovementMode.Classic))
			end

			if self.activeCameraController then
				self.activeCameraController:UpdateForDistancePropertyChange()
			end
		else
			if Players.LocalPlayer.CameraMode ~= Enum.CameraMode.Classic then
				warn("Unhandled value for property player.CameraMode: ", Players.LocalPlayer.CameraMode)
				return
			end

			local cameraMovementModeFromSettings = self:GetCameraMovementModeFromSettings()
			self:ActivateCameraController(CameraUtils.ConvertCameraModeEnumToStandard(cameraMovementModeFromSettings))
		end
	elseif p == "DevComputerCameraMode" or p == "DevTouchCameraMode" then
		local cameraMovementModeFromSettings = self:GetCameraMovementModeFromSettings()
		self:ActivateCameraController(CameraUtils.ConvertCameraModeEnumToStandard(cameraMovementModeFromSettings))
	elseif p == "DevCameraOcclusionMode" then
		self:ActivateOcclusionModule(Players.LocalPlayer.DevCameraOcclusionMode)
	elseif p == "CameraMinZoomDistance" or p == "CameraMaxZoomDistance" then
		if self.activeCameraController then
			self.activeCameraController:UpdateForDistancePropertyChange()
		end
	elseif p == "DevTouchMovementMode" then
		return
	elseif p == "DevComputerMovementMode" then
		return
	end
end

function class:OnUserGameSettingsPropertyChanged(p: string)
	if p == "ComputerCameraMovementMode" then
		local cameraMovementModeFromSettings = self:GetCameraMovementModeFromSettings()
		self:ActivateCameraController(CameraUtils.ConvertCameraModeEnumToStandard(cameraMovementModeFromSettings))
	end
end

function class:Update(p)
	if self.activeCameraController then
		self.activeCameraController:UpdateMouseBehavior()

		local cframe, focus = self.activeCameraController:Update(p)

		if self.activeOcclusionModule then
			cframe, focus = self.activeOcclusionModule:Update(p, cframe, focus)
		end

		local currentCamera = game.Workspace.CurrentCamera
		currentCamera.CFrame = cframe
		currentCamera.Focus = focus

		if self.activeTransparencyController then
			self.activeTransparencyController:Update(p)
		end

		if CameraInput.getInputEnabled() then
			CameraInput.resetInputForFrameEnd()
		end
	end
end

function class:GetCameraControlChoice()
	local localPlayer = Players.LocalPlayer

	if not localPlayer then
		return
	end

	if UserInputService:GetLastInputType() == Enum.UserInputType.Touch or UserInputService.TouchEnabled then
		if localPlayer.DevTouchCameraMode == Enum.DevTouchCameraMovementMode.UserChoice then
			return CameraUtils.ConvertCameraModeEnumToStandard(UserGameSettings.TouchCameraMovementMode)
		end

		return CameraUtils.ConvertCameraModeEnumToStandard(localPlayer.DevTouchCameraMode)
	else
		if localPlayer.DevComputerCameraMode ~= Enum.DevComputerCameraMovementMode.UserChoice then
			return CameraUtils.ConvertCameraModeEnumToStandard(localPlayer.DevComputerCameraMode)
		end

		local convertCameraModeEnumToStandard = CameraUtils.ConvertCameraModeEnumToStandard(UserGameSettings.ComputerCameraMovementMode)
		return CameraUtils.ConvertCameraModeEnumToStandard(convertCameraModeEnumToStandard)
	end
end

function class:OnCharacterAdded(p, p2)
	if self.activeOcclusionModule then
		self.activeOcclusionModule:CharacterAdded(p, p2)
	end
end

function class:OnCharacterRemoving(p, p2)
	if self.activeOcclusionModule then
		self.activeOcclusionModule:CharacterRemoving(p, p2)
	end
end

function class:OnPlayerAdded(p)
	p.CharacterAdded:Connect(function(character)
		self:OnCharacterAdded(character, p)
	end)
	p.CharacterRemoving:Connect(function(character)
		self:OnCharacterRemoving(character, p)
	end)
end

function class:OnMouseLockToggled()
	if self.activeMouseLockController then
		local isMouseLocked = self.activeMouseLockController:GetIsMouseLocked()

		if self.activeCameraController then
			self.activeCameraController:SetIsMouseLocked(isMouseLocked)
			self.activeCameraController:SetMouseLockOffset(isMouseLocked)
		end
	end
end

class.new()

return {}