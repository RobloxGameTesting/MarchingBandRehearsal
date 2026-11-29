local UserInputService = game:GetService("UserInputService")
local LocalPlayer = game.Players.LocalPlayer

if UserInputService.TouchEnabled then
	local sprintGUI = LocalPlayer.PlayerGui:WaitForChild("SprintGUI")
	sprintGUI.Enabled = true
end