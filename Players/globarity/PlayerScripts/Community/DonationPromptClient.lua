local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RehearsalUI = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RehearsalUI"))

local LocalPlayer = Players.LocalPlayer

local donate = workspace:WaitForChild("Whiteboard"):WaitForChild("Board"):WaitForChild("DonationBoard"):WaitForChild("SurfaceGui"):WaitForChild("Donate")

local v = {
	["10"] = 3538457190,
	["50"] = 3538457436,
	["100"] = 3538457601,
	["500"] = 3538457704,
	["1000"] = 3538457828,
	["10000"] = 3538458030
}

local object = setmetatable({}, { __mode = "k" })

local function setupButton(button) -- 2 equivalent calls inferred from this helper
	if object[button] then
		return
	end

	object[button] = true

	button.BackgroundTransparency = 1
	RehearsalUI.BindButtonFeedback(button)

	button.Activated:Connect(function()
		local name = button.Name
		local v2 = v[name]

		if v2 then
			MarketplaceService:PromptProductPurchase(LocalPlayer, v2)
		else
			warn("[DonationBoardClient] No productId mapped for button:", name)
		end
	end)
end

for _, button in ipairs(donate:GetChildren()) do
	if button:IsA("TextButton") or button:IsA("ImageButton") then
		setupButton(button) -- inferred equivalent call
	end
end

donate.ChildAdded:Connect(function(button)
	if button:IsA("TextButton") or button:IsA("ImageButton") then
		setupButton(button) -- inferred equivalent call
	end
end)

print("[DonationBoardClient] Donation buttons + hover hooked.")