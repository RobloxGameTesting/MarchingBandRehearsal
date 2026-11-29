local parent = script.Parent
local children = parent.Parent:WaitForChild("LEDs"):GetChildren()
local count = #children

local function Light(peakLevel)
	for _, child in children do
		child.LED.Transparency = tonumber(child.Name) <= math.floor(peakLevel * count) and 0 or 1
	end
end

local RunService = game:GetService("RunService")

RunService.Heartbeat:Connect(function()
	Light(parent.PeakLevel)
end)