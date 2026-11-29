local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RehearsalUI"))

local ConnectionStatus = PlayerGui:WaitForChild("ConnectionStatus")
local ConnectionPing = ConnectionStatus:WaitForChild("ConnectionPing")

local v = true
script.Destroying:Once(function()
	v = false
end)

while v and script.Parent and ConnectionStatus.Parent == PlayerGui do
	local buttons = PlayerGui:FindFirstChild("Buttons")
	ConnectionStatus.Enabled = not buttons or not buttons:IsA("ScreenGui") or buttons.Enabled

	local left = buttons and buttons:FindFirstChild("Left")
	local settings = left and left:FindFirstChild("Settings")
	local connectionPing = settings and settings:FindFirstChild("ConnectionPing")

	if connectionPing then
		connectionPing:Destroy()
	end

	local success, networkPing = pcall(LocalPlayer.GetNetworkPing, LocalPlayer)

	if success then
		if type(networkPing) == "number" and networkPing == networkPing and networkPing >= 0 then
			success = networkPing < 1e999
		else
			success = false
		end
	end

	if success then
		local v2 = math.floor(networkPing * 1000 + 0.5)
		ConnectionPing.Text = (v2 > 9999 and "9999+" or tostring(v2)) .. " ms"
	else
		ConnectionPing.Text = "-- ms"
	end

	local serverRegion = ReplicatedStorage:GetAttribute("ServerRegion")
	ConnectionPing.Text ..= " - " .. ((type(serverRegion) ~= "string" or serverRegion == "") and "Region unknown" or serverRegion)
	task.wait(1)
end