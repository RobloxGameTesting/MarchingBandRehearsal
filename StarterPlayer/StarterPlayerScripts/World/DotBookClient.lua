local RunService = game:GetService("RunService")

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DotBook = ReplicatedStorage:WaitForChild("DotBook")
local Field = require(DotBook:WaitForChild("Field"))

if not Field.enabled then
	return
end

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local FieldChart = require(DotBook:WaitForChild("FieldChart"))
local Panel = require(DotBook:WaitForChild("Panel"))
local DrillCard = require(DotBook:WaitForChild("DrillCard"))
local SheetDrafts = require(DotBook:WaitForChild("SheetDrafts"))
local SheetMarkers = require(DotBook:WaitForChild("SheetMarkers"))
local Book = DotBook:WaitForChild("Book")

local v = "closed"
local dotsVisible = false
local hashMode = "hs"
local stepSize = Field.fineStep
local dotBook = nil
local v2 = nil
local v3 = nil
local v4 = nil
local v5 = false
local v6 = {}
local v7 = nil
local v8 = SheetMarkers.new(Field)
local connections = {}

local function setMode(p)
	if v == "placing" and p ~= v then
		for _, connection in connections do
			connection:Disconnect()
		end

		table.clear(connections)
		v8:setPreview(nil)
	end

	v = p
end

local vector2s = {
	[Enum.KeyCode.Left] = Vector2.new(-1, 0),
	[Enum.KeyCode.Right] = Vector2.new(1, 0),
	[Enum.KeyCode.Up] = Vector2.new(0, 1),
	[Enum.KeyCode.Down] = Vector2.new(0, -1)
}

local v9 = false
local function setKeyboardEditing(p) -- 1 equivalent call inferred from this helper
	if v9 == p then
		return
	end

	v9 = p

	if p then
		ContextActionService:BindActionAtPriority("DotBookNudge", function(_, p2, p3)
			if GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() then
				return Enum.ContextActionResult.Pass
			end

			local v10 = p2 == Enum.UserInputState.Begin and vector2s[p3.KeyCode]

			if v10 then
				v6.nudge(v10.X, v10.Y)
			end

			return Enum.ContextActionResult.Sink
		end, false, Enum.ContextActionPriority.High.Value + 1, Enum.KeyCode.Left, Enum.KeyCode.Right, Enum.KeyCode.Up, Enum.KeyCode.Down)
	else
		ContextActionService:UnbindAction("DotBookNudge")
	end
end

local function refresh()
	local current = v7:current()
	local sets = current.sets
	local index = current.index
	local set = sets[index]
	local set2 = sets[index + 1]
	local dot = set.dot
	local dot2 = set2 and set2.dot
	local v10 = LocalPlayer:GetAttribute("UIHidden") ~= true

	if v == "placing" and #sets >= SheetDrafts.maxSets then
		setMode("editor")
	end

	local v11 = v == "editor"
	setKeyboardEditing(v11 and v10)

	if dotsVisible then
		v8:show(sets, index, current.edit)
	else
		v8:hide()
	end

	if v2 then
		v2:update({
			index = index,
			total = #sets,
			currentSet = set,
			hashMode = hashMode,
			stepSize = stepSize,
			hasDot = dot ~= nil,
			coordinates = dot and Field.describe(dot, hashMode),
			editorOpen = v11 and v10,
			placing = v == "placing" and v10,
			dotsVisible = dotsVisible,
			slot = v7.active,
			slots = v7.slots,
			saveStatus = v7:status(),
			canSave = v7.phase == "ready" and current.dirty and not current.saving,
			canClear = v7:canClear(),
			canAdd = #sets < SheetDrafts.maxSets,
			canRetryLoad = v7.phase == "unavailable",
			hasConflict = current.conflict ~= nil and not current.saving
		})

		if v11 then
			local set3 = sets[index - 1]
			v3:setDots(dot, set3 and set3.dot, dot2)
		end

		if v4 then
			v4.gui.DisplayOrder = v2.gui.DisplayOrder + 1
			v4:update(v5 and v10, v7.active, sets, current.edit, hashMode)
		end
	end
end

v7 = SheetDrafts.new(function(...)
	local sheets = DotBook:FindFirstChild("Sheets") or DotBook:WaitForChild("Sheets", 8)

	if not sheets then
		return { ok = false, code = "unavailable" }
	end

	local v10 = sheets:InvokeServer(...)

	for i = 1, 3 do
		if not v10 or v10.code ~= "busy" then
			break
		end

		task.wait(i * 0.8)
		v10 = sheets:InvokeServer(...)
	end

	return v10
end, refresh)

local function place(dot) -- 2 equivalent calls inferred from this helper
	local current = v7:current()

	if current.sets[current.index].dot ~= dot then
		current.sets[current.index].dot = dot
		v7:markEdited()
	end

	refresh()
end

local function openEditor()
	if not v2 then
		v2 = Panel.new(PlayerGui, v6)
		v3 = FieldChart.new(v2.chartHost, Field, function(p, p2)
			if v == "editor" then
				place(Field.snap(Vector2.new(p, p2), stepSize)) -- inferred equivalent call
			end
		end)
		v3:setHashMode(hashMode)
	end

	setMode("editor")
	refresh()

	if v7.phase == "new" then
		v7:load()
	end
end

local function unequip() -- 1 equivalent call inferred from this helper
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if humanoid and dotBook and dotBook.Parent == character then
		humanoid:UnequipTools()
	end
end

function v6.toggleDots()
	if v ~= "editor" then
		return
	end

	dotsVisible = not dotsVisible
	refresh()
end

function v6.close()
	setMode("closed")
	refresh()
	unequip() -- inferred equivalent call
end

function v6.viewDrillSheet()
	if v ~= "editor" then
		return
	end

	if not v4 then
		v4 = DrillCard.new(PlayerGui, function()
			v5 = false
			refresh()
		end)
	end

	v5 = true
	v6.close()
end

function v6.finishPlacement()
	if v == "placing" then
		openEditor()
	end
end

function v6.select(p)
	local current = v7:current()
	current.index = math.clamp(current.index + p, 1, #current.sets)
	refresh()
end

function v6:setCounts(counts): boolean
	local current = v7:current()

	if
		v ~= "editor"
		or current.index == 1
		or current.sets[current.index] ~= self
		or not self.dot
		or not counts
		or counts < 1
		or counts > 128
		or counts % 1 ~= 0
	then
		return false
	end

	if counts ~= self.counts then
		self.counts = counts
		v7:markEdited()
		refresh()
	end

	return true
end

function v6.add()
	local current = v7:current()
	local dot = current.sets[current.index].dot

	if not dot or #current.sets >= SheetDrafts.maxSets then
		return
	end

	current.index += 1
	table.insert(current.sets, current.index, { counts = 8, dot = dot })
	v7:markEdited()
	refresh()
end

function v6.remove()
	local current = v7:current()
	local sets = current.sets
	local index = current.index

	if #sets == 1 then
		if not sets[1].dot then
			return
		end

		sets[1].dot = nil
	else
		table.remove(sets, index)
		current.index = math.min(index, #sets)
		sets[1].counts = 0
	end

	v7:markEdited()
	refresh()
end

function v6.toggleHashes()
	hashMode = hashMode == "hs" and "college" or "hs"
	v3:setHashMode(hashMode)
	refresh()
end

function v6:zoomBy()
	v3:zoomBy(self)
end

function v6.fitChart()
	v3:fit()
end

function v6.toggleStepSize()
	stepSize = stepSize ~= 1 and 1 or Field.fineStep
	refresh()
end

function v6.nudge(p, p2)
	local current = v7:current()
	local dot = current.sets[current.index].dot

	if dot then
		place(Field.nudge(dot, p * stepSize, p2 * stepSize)) -- inferred equivalent call
	end
end

function v6.switchSlot(active)
	if not v7.slots[active] then
		return
	end

	v7.active = active
	refresh()
end

function v6.saveSheet()
	v7:save()
end

function v6.clearSheet()
	if v == "editor" then
		v7:clear()
	end
end

function v6.useSaved()
	v7:useSaved()
end

function v6.retryLoad()
	v7:load()
end

function v6.placeDots()
	if v ~= "editor" or #v7:current().sets >= SheetDrafts.maxSets then
		return
	end

	setMode("placing")
	refresh()
	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = { LocalPlayer.Character }
	local v10 = nil

	local function turfDot(p)
		local currentCamera = workspace.CurrentCamera

		if
			not currentCamera
			or v ~= "placing"
			or dotBook.Parent ~= LocalPlayer.Character
			or GuiService.MenuIsOpen
			or UserInputService:GetFocusedTextBox()
			or LocalPlayer:GetAttribute("UIHidden")
		then
			return nil
		end

		for _, v11 in PlayerGui:GetGuiObjectsAtPosition(p.X, p.Y) do
			if v11.Active then
				return nil
			end
		end

		local screenPointToRay = currentCamera:ScreenPointToRay(p.X, p.Y)
		local raycastResult = workspace:Raycast(
			screenPointToRay.Origin,
			screenPointToRay.Direction * 2048,
			raycastParams
		)

		if
			not raycastResult
			or raycastResult.Normal.Y < 0.9
			or math.abs(raycastResult.Position.Y - Field.turfHeight) > 0.3
		then
			return nil
		end

		local v11 = Field.fromWorld(raycastResult.Position)
		return v11 and Field.snap(v11, stepSize)
	end

	local function commit(p)
		local dot = turfDot(p)

		if not dot then
			return
		end

		local current = v7:current()

		if current.sets[1].dot then
			if #current.sets >= SheetDrafts.maxSets then
				return
			end

			table.insert(current.sets, { counts = 8, dot = dot })
		else
			current.sets[1].dot = dot
		end

		current.index = #current.sets
		v7:markEdited()
		dotsVisible = true
		v8:setPreview(nil)
		refresh()
	end

	table.insert(connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			commit(input.Position)
		elseif input.UserInputType == Enum.UserInputType.Touch then
			v10 = input
		end
	end))
	table.insert(connections, UserInputService.InputEnded:Connect(function(input)
		if input == v10 then
			v10 = nil
		end
	end))

	table.insert(connections, UserInputService.TouchTap:Connect(function(list, p)
		if not p and #list == 1 then
			commit(list[1])
		end
	end))
	table.insert(connections, RunService.RenderStepped:Connect(function()
		local v11 = nil

		if v10 then
			v11 = v10.Position
		elseif UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
			v11 = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
		end

		v8:setPreview(v11 and turfDot(v11))
	end))
end

local v10 = {
	["Left Shoulder"] = CFrame.Angles(0, -0.7330382858376184, 0) * CFrame.Angles(1.1519173063162575, 0, 0),
	["Right Shoulder"] = CFrame.Angles(0, 0.6457718232379019, 0) * CFrame.Angles(1.8325957145940461, 0, 0)
}

local cframe = CFrame.Angles(-0.2617993877991494, 0, 0)

local function equipWritingPose(p)
	local parent = p.Parent

	if parent ~= LocalPlayer.Character or not parent then
		return
	end

	local transforms = {}
	local transforms2 = {}
	local function write(p2, transform) -- 2 equivalent calls inferred from this helper
		transforms[p2] = p2.Transform
		p2.Transform = transform
		transforms2[p2] = p2.Transform
	end
	local function restore()
		for k, v11 in transforms2 do
			if k.Parent and k.Transform == v11 then
				k.Transform = transforms[k]
			end
		end

		table.clear(transforms2)
		table.clear(transforms)
	end
	local preAnimationConnection = RunService.PreAnimation:Connect(restore)
	local preSimulationConnection = RunService.PreSimulation:Connect(function()
		if p.Parent ~= parent then
			return
		end

		local torso = parent:FindFirstChild("Torso")

		if not torso then
			return
		end

		for childName, v11 in v10 do
			local motor6D = torso:FindFirstChild(childName)

			if motor6D and motor6D:IsA("Motor6D") and motor6D.Part0 == torso and motor6D.Part1 then
				write(motor6D, motor6D.C0.Rotation:Inverse() * v11 * motor6D.C1.Rotation) -- inferred equivalent call
			end
		end

		local neck = torso:FindFirstChild("Neck")

		if neck and neck:IsA("Motor6D") and neck.Part0 == torso and neck.Part1 then
			local rotation = neck.C0.Rotation
			write(neck, rotation:Inverse() * cframe * rotation * neck.Transform) -- inferred equivalent call
		end
	end)
	return function()
		preAnimationConnection:Disconnect()
		preSimulationConnection:Disconnect()
		restore()
	end
end

local function giveBook()
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")

	if
		not (backpack and LocalPlayer.Character)
		or dotBook and (dotBook.Parent == backpack or dotBook.Parent == LocalPlayer.Character)
	then
		return
	end

	if dotBook then
		dotBook:Destroy()
	end

	dotBook = Book:Clone()
	dotBook.Name = "Dot Book"
	dotBook.CanBeDropped = false
	local v11 = dotBook
	local v12 = nil
	local function release() -- 2 equivalent calls inferred from this helper
		if v12 then
			v12()
			v12 = nil
		end
	end
	v11.Destroying:Once(release)
	v11.Equipped:Connect(function()
		release() -- inferred equivalent call
		v12 = equipWritingPose(v11)
		openEditor()
	end)
	v11.Unequipped:Connect(function()
		release() -- inferred equivalent call

		if v == "editor" or v == "placing" then
			setMode("closed")
			refresh()
		end
	end)
	dotBook.Parent = backpack
end

LocalPlayer.ChildAdded:Connect(function(backpack)
	if backpack:IsA("Backpack") then
		task.defer(giveBook)
	end
end)
LocalPlayer.CharacterAdded:Connect(function()
	task.defer(giveBook)
end)
LocalPlayer.CharacterRemoving:Connect(function()
	setMode("closed")
	refresh()
end)
LocalPlayer:GetAttributeChangedSignal("UIHidden"):Connect(refresh)
script.Destroying:Connect(function()
	setMode("closed")
	setKeyboardEditing(false) -- inferred equivalent call

	if dotBook then
		dotBook:Destroy()
	end

	if v3 then
		v3:destroy()
	end

	if v2 then
		v2:destroy()
	end

	if v4 then
		v4.gui:Destroy()
	end

	v8:destroy()
end)
giveBook()