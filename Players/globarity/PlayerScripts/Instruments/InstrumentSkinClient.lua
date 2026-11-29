local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local InstrumentSystem = ReplicatedStorage:WaitForChild("InstrumentSystem")
local SkinRemote = InstrumentSystem:WaitForChild("SkinRemote")
local InstrumentColors = require(InstrumentSystem:WaitForChild("InstrumentColors"))

local function getEquippedInstrumentTool()
	local character = LocalPlayer.Character

	if not character then
		return nil
	end

	for _, tool in ipairs(character:GetChildren()) do
		if tool:IsA("Tool") and type(tool:GetAttribute("InstrumentId")) == "string" then
			return tool
		end
	end

	return nil
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or input.UserInputType ~= Enum.UserInputType.Keyboard or input.KeyCode ~= Enum.KeyCode.Z then
		return
	end

	local equippedInstrumentTool = getEquippedInstrumentTool()

	if not equippedInstrumentTool then
		return
	end

	local definition = InstrumentColors.GetDefinition(equippedInstrumentTool:GetAttribute("InstrumentId"))

	if definition and definition.HasMetalPresets then
		SkinRemote:FireServer(
			equippedInstrumentTool:GetAttribute("SkinId") == "Silver" and "Brass" or "Silver",
			nil,
			equippedInstrumentTool
		)
	end
end)