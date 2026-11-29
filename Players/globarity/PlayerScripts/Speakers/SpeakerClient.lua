local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local v = {}
local function isArmJoint(motor6D) -- 2 equivalent calls inferred from this helper
	return motor6D:IsA("Motor6D")
		and (motor6D.Name:find("Shoulder") or motor6D.Name:find("Elbow") or motor6D.Name:find("Wrist"))
end

local function watchCarryCharacter(folder)
	local descendants = {}
	v[folder] = descendants

	for _, descendant in folder:GetDescendants() do
		if isArmJoint(descendant) then -- inferred equivalent call
			table.insert(descendants, descendant)
		end
	end

	local descendantAddedConnection = folder.DescendantAdded:Connect(function(descendant)
		if isArmJoint(descendant) then -- inferred equivalent call
			table.insert(descendants, descendant)
		end
	end)
	folder.AncestryChanged:Connect(function(_, parent)
		if not parent then
			v[folder] = nil
			descendantAddedConnection:Disconnect()
		end
	end)
end
local function watchCarryPlayer(player) -- 1 equivalent call inferred from this helper
	player.CharacterAdded:Connect(watchCarryCharacter)

	if player.Character then
		watchCarryCharacter(player.Character)
	end
end
Players.PlayerAdded:Connect(watchCarryPlayer)

for _, v2 in Players:GetPlayers() do
	watchCarryPlayer(v2) -- inferred equivalent call
end

RunService.PreSimulation:Connect(function()
	for _, v2 in v do
		for _, v3 in v2 do
			if v3.Parent and v3:GetAttribute("SpeakerCarryJoint") then
				v3.Transform = CFrame.identity
			end
		end
	end
end)

local LocalPlayer = Players.LocalPlayer
local function clearToolUI()
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

	if playerGui then
		for _, child in playerGui:GetChildren() do
			if child.Name == "SpeakerToolUI" then
				child:Destroy()
			end
		end
	end
end
local function watchToolUI(character) -- 1 equivalent call inferred from this helper
	character.ChildRemoved:Connect(function(tool)
		if tool:IsA("Tool") and tool.Name == "Speaker" then
			task.defer(function()
				if not character:FindFirstChild("Speaker") then
					clearToolUI()
				end
			end)
		end
	end)
	character:WaitForChild("Humanoid").Died:Connect(clearToolUI)
end
LocalPlayer.CharacterAdded:Connect(watchToolUI)
LocalPlayer.CharacterRemoving:Connect(clearToolUI)

if LocalPlayer.Character then
	watchToolUI(LocalPlayer.Character) -- inferred equivalent call
end

local SpeakerSystem = ReplicatedStorage:WaitForChild("SpeakerSystem")

local SpeakerController = require(SpeakerSystem:WaitForChild("SpeakerController"))
local VisibilityController = require(SpeakerSystem:WaitForChild("VisibilityController"))
local SpeakerUIController = require(SpeakerSystem:WaitForChild("SpeakerUIController"))

local Remotes = SpeakerSystem:WaitForChild("Remotes")
local Assets = SpeakerSystem:FindFirstChild("Assets")
local RequestPickup = Remotes:WaitForChild("RequestPickup")

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if
		input.KeyCode ~= Enum.KeyCode.F
		or gameProcessed
		or (UserInputService:GetFocusedTextBox() or GuiService.MenuIsOpen)
	then
		return
	end

	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if humanoid and not (humanoid.Health <= 0 or character:FindFirstChildOfClass("Tool")) then
		RequestPickup:FireServer()
	end
end)

local v2 = {
	["Player"] = LocalPlayer,
	System = SpeakerSystem,
	Remotes = Remotes,
	Assets = Assets,
	Unmuted = {},
	HiddenPlayer = {},
	SavedSoundVolumes = {},
	SuppressedPrompts = {},
	KnownState = {},
	KnownParent = {},
	ActiveMusic = {},
	ActiveMetro = {},
	DroppedPromptByOwner = {},
	DroppedHighlightByOwner = {},
	HeldPromptByOwner = {},
	HeldHighlightByOwner = {},
	ThumbCache = {},
	MuteUI = {
		gui = nil,
		frame = nil,
		title = nil,
		list = nil,
		toggle = nil,
		rebuild = nil,
		refreshBottom = nil
	},
	NoCollideFolders = {},
	NoCollideEnabled = {},
	NoCollideLastBuild = {},
	NO_COLLIDE_REBUILD_COOLDOWN = 0.5,
	Controllers = {}
}

function v2.IsHidden(p: number): boolean
	return p ~= LocalPlayer.UserId and v2.HiddenPlayer[p] == true
end

function v2.CanHear(p: number): boolean
	return p == LocalPlayer.UserId or not v2.IsHidden(p) and v2.Unmuted[p] ~= false
end

VisibilityController.Init(v2)
SpeakerController.Init(v2)
SpeakerUIController.Init(v2)

v2.Controllers.Visibility = VisibilityController
v2.Controllers.Speaker = SpeakerController
v2.Controllers.UI = SpeakerUIController

print("SPEAKERCLIENT RUNNING ON:", LocalPlayer.Name, "SCRIPT:", script:GetFullName())

ReplicatedStorage:WaitForChild("HidePlayerRequest").Event:Connect(function(p, p2)
	VisibilityController.SetHiddenForUserId(p, p2)

	if v2.MuteUI and v2.MuteUI.rebuild then
		v2.MuteUI.rebuild()
	end
end)