local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local v = false
local enabledChangedConnection = nil
local function watchPicker(screenGui)
	if not screenGui or screenGui.Name ~= "EquipmentPicker" or not screenGui:IsA("ScreenGui") then
		return
	end

	if enabledChangedConnection then
		enabledChangedConnection:Disconnect()
	end

	local function onToggle() -- 1 equivalent call inferred from this helper
		if screenGui.Enabled then
			v = true
		end
	end
	enabledChangedConnection = screenGui:GetPropertyChangedSignal("Enabled"):Connect(onToggle)
	onToggle() -- inferred equivalent call
end
local childAddedConnection = PlayerGui.ChildAdded:Connect(watchPicker)
watchPicker(PlayerGui:FindFirstChild("EquipmentPicker"))

local function showGuide()
	while LocalPlayer:GetAttribute("CommunityProfileReady") ~= true do
		LocalPlayer:GetAttributeChangedSignal("CommunityProfileReady"):Wait()
	end

	if LocalPlayer:GetAttribute("EquipmentGuideSeen") ~= false then
		return
	end

	local rememberEquipmentGuide = ReplicatedStorage:WaitForChild("RememberEquipmentGuide")
	local Icon = require(ReplicatedStorage:WaitForChild("TopbarPlus"):WaitForChild("Icon"))
	local RehearsalUI = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RehearsalUI"))
	local infoTutorialOverlay = PlayerGui:WaitForChild("InfoTutorialOverlay")
	local guide = infoTutorialOverlay:WaitForChild("Guide")
	local arrow = guide:WaitForChild("Arrow")
	local instruction = guide:WaitForChild("Instruction")
	RehearsalUI.Type(instruction, 15, true)
	RehearsalUI.Panel(instruction)
	arrow.AnchorPoint = Vector2.new(0.5, 0.5)
	arrow.Rotation = 180
	arrow.Size = UDim2.fromOffset(30, 30)

	local function isOnScreen(instance): boolean
		if not instance or instance.AbsoluteSize.X < 2 or instance.AbsoluteSize.Y < 2 then
			return false
		end

		local v2 = instance.AbsolutePosition + instance.AbsoluteSize / 2

		while instance and instance ~= PlayerGui do
			if instance:IsA("GuiObject") then
				if not instance.Visible then
					return false
				end

				if instance.ClipsDescendants then
					local v3 = v2 - instance.AbsolutePosition
					local absoluteSize = instance.AbsoluteSize

					if v3.X < 0 or v3.Y < 0 or v3.X > absoluteSize.X or v3.Y > absoluteSize.Y then
						return false
					end
				end
			elseif instance:IsA("ScreenGui") and not instance.Enabled then
				return false
			end

			instance = instance.Parent
		end

		return instance == PlayerGui
	end

	local function findTarget()
		local icon = Icon.getIcon("EquipmentPicker")

		if not (icon and icon.isEnabled) then
			return
		end

		local instance = icon:getInstance("ClickRegion")

		if isOnScreen(instance) then
			return instance, "Choose your instrument here"
		end

		local iconByUID = Icon.getIconByUID(icon.parentIconUID)

		if not (iconByUID and iconByUID.isAnOverflow) then
			return
		end

		local instance2 = iconByUID:getInstance("IconSpot")

		if isOnScreen(instance2) then
			return instance2, "Find equipment in this menu"
		end

		local instance3 = iconByUID:getInstance("Menu")

		if isOnScreen(instance3) then
			return instance3, "Scroll the top bar to find equipment"
		end
	end

	local function placeHint(): boolean
		if LocalPlayer:GetAttribute("UIHidden") or GuiService.MenuIsOpen then
			return false
		end

		local target, text = findTarget()

		if not target then
			return false
		end

		infoTutorialOverlay.Enabled = true
		local v2 = target.AbsolutePosition - guide.AbsolutePosition
		local absoluteSize = guide.AbsoluteSize
		local absoluteSize2 = target.AbsoluteSize
		local v3 = v2.X + absoluteSize2.X / 2
		local v4 = v2.Y + absoluteSize2.Y

		if absoluteSize.X < 92 or v3 < 0 or absoluteSize.X < v3 or v4 < 0 or v4 + 74 > absoluteSize.Y then
			return false
		end

		local v5 = math.min(254, absoluteSize.X - 16)
		arrow.Position = UDim2.fromOffset(v3, v4 + 18)
		instruction.Text = text
		instruction.Size = UDim2.fromOffset(v5, 36)
		instruction.Position = UDim2.fromOffset(math.clamp(v3 - v5 / 2, 8, absoluteSize.X - v5 - 8), v4 + 35)
		return true
	end

	local total = 0
	local v2 = 0

	while not v and total < 12 do
		local visible = placeHint()

		if guide.Visible and visible then
			total += math.min(v2, 0.25)
		end

		guide.Visible = visible
		v2 = task.wait(0.15)
	end

	guide.Visible = false
	infoTutorialOverlay.Enabled = false
	rememberEquipmentGuide:FireServer()
end

showGuide()
childAddedConnection:Disconnect()

if enabledChangedConnection then
	enabledChangedConnection:Disconnect()
end