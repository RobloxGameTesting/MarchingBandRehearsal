local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local parent = script.Parent

local function refresh() -- 1 equivalent call inferred from this helper
	parent.ImageColor3 = LocalPlayer:GetAttribute("MobileSprintToggled") == true and Color3.fromRGB(10, 160, 248)
		or Color3.new(1, 1, 1)
end

parent.Activated:Connect(function()
	LocalPlayer:SetAttribute("MobileSprintToggled", LocalPlayer:GetAttribute("MobileSprintToggled") ~= true)
end)
LocalPlayer:GetAttributeChangedSignal("MobileSprintToggled"):Connect(refresh)
refresh() -- inferred equivalent call