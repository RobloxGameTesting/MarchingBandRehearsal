local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local RehearsalUI = require(ReplicatedStorage.Modules.RehearsalUI)
local CommunityMembership = require(ReplicatedStorage.Modules:WaitForChild("CommunityMembership"))
local TagStyle = require(ReplicatedStorage.Modules.TagStyle)
local ShopCatalog = require(script.Parent.ShopCatalog)
local LocalPlayer = Players.LocalPlayer
local parent = script.Parent
local Text = RehearsalUI.Text
local Muted = RehearsalUI.Muted
local function ownsColors(): boolean -- 1 equivalent call inferred from this helper
	return LocalPlayer:GetAttribute("OwnsInstrumentColors") == true
end

local function cloneRow(instance, name, layoutOrder)
	local clone = instance:Clone()
	clone.Name = name
	clone.LayoutOrder = layoutOrder
	clone.Visible = true
	clone.Parent = instance.Parent

	if clone:IsA("GuiButton") then
		RehearsalUI.BindButtonFeedback(clone)
	end

	for _, button in clone:GetDescendants() do
		if button:IsA("GuiButton") then
			RehearsalUI.BindButtonFeedback(button)
		end
	end

	return clone
end

local function number(value) -- 4 equivalent calls inferred from this helper
	return (tostring((math.floor(value or 0))):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

return {
	Create = function(instance)
		local shop = instance:WaitForChild("Shop")
		local balance = shop.Top.Balance
		local close = shop.Top.Close
		RehearsalUI.BindButtonFeedback(close)
		RehearsalUI.Motion(shop, "Bottom")
		local v = {}
		local v2 = {}

		for _, childName in { "Items", "Tags", "Donations" } do
			v[childName] = shop.Pages:WaitForChild(childName)
			v2[childName] = shop.Tabs:WaitForChild(childName .. "Tab")
			RehearsalUI.BindButtonFeedback(v2[childName])
		end

		local function shopCard(name, data, layoutOrder)
			local row = cloneRow(v.Items.CardTemplate, name, layoutOrder)
			row.Icon.Image = data.Image
			row.Title.Text = data.Name
			row.Description.Text = data.Description
			return {
				button = row.Buy,
				item = data,
				info = nil,
				fetching = false,
				canBuy = false
			}
		end

		local v3 = {
			Speaker = shopCard("Speaker", ShopCatalog.Speaker, 1),
			ColorPack = shopCard("ColorPack", ShopCatalog.ColorPack, 2)
		}

		local v4 = nil

		local function refreshShopButtons()
			for k, v5 in v3 do
				local v6

				if k == "Speaker" then
					v6 = LocalPlayer:GetAttribute("OwnsSpeaker") == true
				else
					v6 = ownsColors() -- inferred equivalent call
				end

				local attribute = LocalPlayer:GetAttribute(k == "Speaker" and "SpeakerPassOwnershipState" or "InstrumentColorOwnershipState")
				local text = "Unavailable"
				local v7 = false

				if v6 then
					text = "Owned"
				elseif v5.item.Id <= 0 then
					text = "Coming soon"
				elseif v4 == k then
					text = "Purchase open..."
				elseif
					k == "Speaker" and LocalPlayer:GetAttribute("OwnsSpeakerLoaded") ~= true
					or attribute == nil
					or attribute == "Loading"
				then
					text = "Checking ownership..."
				elseif attribute == "NotOwned" then
					if v5.fetching then
						text = "Loading price..."
					elseif v5.info and v5.info.IsForSale ~= false and type(v5.info.PriceInRobux) == "number" then
						text = v5.promptFailed and "Try purchase again"
							or "Buy - " .. tostring(v5.info.PriceInRobux) .. " Robux"
						v7 = v4 == nil
					end
				else
					text = "Ownership unavailable"
				end

				v5.canBuy = v7
				v5.button.Text = text
				v5.button.Interactable = v7
				local button = v5.button
				local textColor = if v7 or v6 then Text else Muted
				button.TextColor3 = textColor
			end
		end

		local function loadShopPrices()
			for _, v5 in v3 do
				if v5.item.Id <= 0 or v5.fetching or v5.info then
					continue
				end

				v5.fetching = true
				task.spawn(function()
					local v6

					if v5.item.Kind == "GamePass" then
						v6 = Enum.InfoType.GamePass
					else
						v6 = Enum.InfoType.Product
					end

					local success, productInfoAsync = pcall(
						MarketplaceService.GetProductInfoAsync,
						MarketplaceService,
						v5.item.Id,
						v6
					)
					v5.fetching = false

					if success then
						v5.info = productInfoAsync
					end

					refreshShopButtons()
				end)
			end

			refreshShopButtons()
		end

		for k, v5 in v3 do
			v5.button.Activated:Connect(function()
				refreshShopButtons()

				if not v5.canBuy or v4 then
					return
				end

				v5.promptFailed = false
				v4 = k
				refreshShopButtons()

				if not pcall(function()
					if v5.item.Kind == "GamePass" then
						MarketplaceService:PromptGamePassPurchase(LocalPlayer, v5.item.Id)
					else
						MarketplaceService:PromptProductPurchase(LocalPlayer, v5.item.Id)
					end
				end) then
					v4 = nil
					v5.promptFailed = true
					refreshShopButtons()
				end
			end)
		end

		parent:WaitForChild("SpeakerPurchaseFinished").OnClientEvent:Connect(function()
			if v4 == "Speaker" then
				v4 = nil
			end

			refreshShopButtons()
		end)
		parent:WaitForChild("ColorPurchaseFinished").OnClientEvent:Connect(function()
			if v4 == "ColorPack" then
				v4 = nil
			end

			refreshShopButtons()
		end)

		for _, v5 in {
			"OwnsSpeaker",
			"OwnsSpeakerLoaded",
			"SpeakerPassOwnershipState",
			"OwnsInstrumentColors",
			"InstrumentColorOwnershipState"
		} do
			LocalPlayer:GetAttributeChangedSignal(v5):Connect(function()
				refreshShopButtons()
			end)
		end

		local yourDonations = v.Donations.YourDonations
		local v5 = {}
		local v6 = {}
		local v7 = "Items"

		for k, donation in ShopCatalog.Donations do
			v5[k] = {
				button = cloneRow(v.Donations.Amounts.DonateTemplate, "Donate" .. donation.Amount, k),
				item = donation
			}
		end

		local leaderboardTitle = v.Donations.LeaderboardTitle
		local leaderboard = v.Donations.Leaderboard
		local leaderStatus = v.Donations.LeaderStatus

		local v8 = {}

		if RunService:IsStudio() then
			for i = 1, 50 do
				table.insert(v8, {
					username = string.format("ExampleDonor%02d", i),
					total = i <= 2 and 10000 or math.max(10, 10000 - (i - 2) * 200)
				})
			end
		end

		local function renderLeaders(list, isPreview)
			for _, child in leaderboard:GetChildren() do
				if child:GetAttribute("DonorRow") then
					child:Destroy()
				end
			end

			leaderboard:SetAttribute("IsPreview", isPreview)
			leaderboardTitle.Text = isPreview and "Top 50 donors (preview)" or "Top 50 donors"
			leaderStatus.Visible = #list == 0
			leaderStatus.Text = "No donations yet."
			local total = nil
			local v9 = 0

			for k, item in list do
				if k > 50 then
					break
				end

				if item.total ~= total then
					total = item.total
					v9 = k
				end

				local row = cloneRow(leaderboard.DonorTemplate, "Donor" .. k, k)
				row:SetAttribute("DonorRow", true)
				row.Rank.Text = "#" .. tostring(v9)

				if isPreview then
					row.Avatar.Image = ""
					local label = RehearsalUI.Label(row.Avatar, "Initial", string.char(64 + (k - 1) % 26 + 1), 14)
					label.Size = UDim2.fromScale(1, 1)
					label.TextXAlignment = Enum.TextXAlignment.Center
				else
					row.Avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. item.userId .. "&w=150&h=150"
				end

				row.Username.Text = "@" .. item.username
				row.Amount.Text = number(item.total) .. " R$" -- inferred equivalent call
				local amount = row.Amount
				local textColor

				if v9 == 1 then
					textColor = Color3.fromRGB(255, 219, 112)
				else
					textColor = Text
				end

				amount.TextColor3 = textColor
			end
		end
		local lastTime = 0
		local v9 = false
		local function refreshLeaders()
			if v9 or os.clock() - lastTime < 3 then
				return
			end

			local getDonationLeaders = parent:FindFirstChild("GetDonationLeaders")

			if not getDonationLeaders then
				leaderStatus.Text = "Donors are loading..."
				return
			end

			v9 = true
			lastTime = os.clock()
			task.spawn(function()
				local success, result, v10 = pcall(function()
					return getDonationLeaders:InvokeServer()
				end)
				v9 = false

				if not shop.Parent then
					return
				end

				if success and type(result) == "table" and v10 and v10.ready then
					if #result == 0 and #v8 > 0 then
						renderLeaders(v8, true)
					else
						renderLeaders(result, false)
					end
				elseif #v8 > 0 then
					renderLeaders(v8, true)
				else
					leaderStatus.Text = "Donors are temporarily unavailable. Retrying..."
				end
			end)
		end
		v.Tags.EarningRate.Text = string.format(
			"Earn %d¢ every %d minutes.",
			ShopCatalog.CoinsPerReward,
			ShopCatalog.CoinRewardSeconds / 60
		)
		local tagList = v.Tags.TagList
		local status = v.Tags.Status
		local count = 0

		for _, tag in ShopCatalog.Tags do
			if tag.ShopVisible == false then
				continue
			end

			count += 1
			local row = cloneRow(tagList.RowTemplate, tag.Key, count)
			local preview = row.Preview
			TagStyle.Apply(preview, tag.Key)
			v6[tag.Key] = { item = tag, preview = preview, button = row.Actions.Action }
		end

		local function equippedKey() -- 2 equivalent calls inferred from this helper
			local info = LocalPlayer:FindFirstChild("Info")
			local equippedTag = info and info:FindFirstChild("EquippedTag")
			return equippedTag and equippedTag.Value or ""
		end

		local function refreshExtras()
			balance.Text = not LocalPlayer:GetAttribute("ShopProfileReady") and "...¢"
				or number(LocalPlayer:GetAttribute("Coins")) .. "¢" -- inferred equivalent call
			yourDonations.Text = "Your donations: " .. number(LocalPlayer:GetAttribute("DonationTotal")) .. " R$" -- inferred equivalent call

			for _, v10 in v5 do
				local v11 = v10.info

				if v11 then
					if v10.info.IsForSale == false then
						v11 = false
					else
						v11 = type(v10.info.PriceInRobux) == "number"
					end
				end

				local button = v10.button
				local text

				if v11 then
					text = number(v10.info.PriceInRobux) .. " R$" -- inferred equivalent call
				else
					text = v10.fetching and "Loading..." or "Unavailable"
				end

				button.Text = text
				v10.button.Interactable = v11 and v4 == nil
			end

			for k, v10 in pairs(v6) do
				local item = v10.item
				local v11 = LocalPlayer:GetAttribute("CanUseTag_" .. k) == true
				local shopProfileReady = LocalPlayer:GetAttribute("ShopProfileReady") == true
				v10.button.Interactable = shopProfileReady and not (v10.buying or v10.joining)

				if v11 then
					local button = v10.button
					button.Text = equippedKey() == k and "Unequip" or "Equip" -- inferred equivalent call
				elseif item.RequiresGroup then
					v10.button.Text = v10.joining and "Joining..." or v10.verifying and "Check again" or "Join group"
				elseif item.CoinPrice then
					v10.button.Text = v10.buying and "Buying..." or tostring(item.CoinPrice) .. "¢"
					v10.button.Interactable = shopProfileReady
						and not v10.buying
						and LocalPlayer:GetAttribute("ShopTagChecked_" .. k) == true
				else
					v10.button.Text = item.Key == "TopDonor" and "Top donors only" or "Loading..."
					v10.button.Interactable = false
				end

				if k == "Playtime" then
					TagStyle.Apply(v10.preview, "Playtime")
				end
			end
		end
		local function fetchDonationPrices()
			for _, v10 in v5 do
				if v10.info or v10.fetching then
					continue
				end

				v10.fetching = true
				task.spawn(function()
					local success, productInfoAsync = pcall(
						MarketplaceService.GetProductInfoAsync,
						MarketplaceService,
						v10.item.Id,
						Enum.InfoType.Product
					)
					v10.fetching = false

					if success then
						v10.info = productInfoAsync
					end

					refreshExtras()
				end)
			end

			refreshExtras()
		end

		for _, v10 in v5 do
			v10.button.Activated:Connect(function()
				if v4 or not v10.button.Interactable then
					return
				end

				v4 = "Donation_" .. v10.item.Id
				refreshShopButtons()
				refreshExtras()

				if not pcall(MarketplaceService.PromptProductPurchase, MarketplaceService, LocalPlayer, v10.item.Id) then
					v4 = nil
					refreshShopButtons()
					refreshExtras()
				end
			end)
		end

		for k, v10 in pairs(v6) do
			v10.button.Activated:Connect(function()
				if not v10.button.Interactable then
					return
				end

				if LocalPlayer:GetAttribute("CanUseTag_" .. k) == true then
					local info = ReplicatedStorage.Remotes:FindFirstChild("Info")

					if info then
						info:FireServer("Save", {
							EquippedTag = equippedKey() == k and "" or k -- inferred equivalent call
						})
					end
				elseif v10.item.RequiresGroup then
					if v10.verifying then
						CommunityMembership.RequestMembershipCheck()
						status.Text = "Checking group membership..."
					else
						v10.joining = true
						refreshExtras()
						local promptJoin = CommunityMembership.PromptJoin()
						v10.joining = false

						if
							promptJoin == Enum.GroupMembershipStatus.Joined
							or promptJoin == Enum.GroupMembershipStatus.AlreadyMember
						then
							v10.verifying = LocalPlayer:GetAttribute("CanUseTag_" .. k) ~= true
							status.Text = v10.verifying and "Checking group membership..." or ""
						elseif promptJoin == Enum.GroupMembershipStatus.JoinRequestPending then
							status.Text = "Your group join request is pending."
						elseif promptJoin == nil then
							status.Text = "Couldn't open the group prompt. Try again."
						else
							status.Text = ""
						end

						refreshExtras()
					end
				elseif v10.item.CoinPrice then
					local tagShop = parent:FindFirstChild("TagShop")

					if not tagShop then
						status.Text = "Shop is loading. Try again shortly."
						return
					end

					v10.buying = true
					refreshExtras()
					local success, _, v11 = pcall(function()
						return tagShop:InvokeServer("BuyCoins", k)
					end)
					v10.buying = false
					status.Text = success and (v11 or "") or "Couldn't buy this tag. Please try again."
					refreshExtras()
				end
			end)
			LocalPlayer:GetAttributeChangedSignal("CanUseTag_" .. k):Connect(function()
				if v10.verifying and LocalPlayer:GetAttribute("CanUseTag_" .. k) == true then
					v10.verifying = false

					if status.Text == "Checking group membership..." then
						status.Text = ""
					end
				end

				refreshExtras()
			end)

			for _, v11 in { "ShopTagChecked_", "OwnsShopTag_" } do
				LocalPlayer:GetAttributeChangedSignal(v11 .. k):Connect(refreshExtras)
			end
		end

		MarketplaceService.PromptProductPurchaseFinished:Connect(function(p, p2)
			if p ~= LocalPlayer.UserId then
				return
			end

			if v4 == "Donation_" .. p2 then
				v4 = nil
			end

			refreshShopButtons()
			refreshExtras()
		end)
		parent.ColorPurchaseFinished.OnClientEvent:Connect(refreshExtras)

		for _, v10 in { "Coins", "ShopProfileReady", "DonationTotal", "PlaytimeSeconds" } do
			LocalPlayer:GetAttributeChangedSignal(v10):Connect(refreshExtras)
		end

		task.spawn(function()
			LocalPlayer:WaitForChild("Info"):WaitForChild("EquippedTag"):GetPropertyChangedSignal("Value"):Connect(refreshExtras)
		end)
		local function selectPage(p)
			v7 = p

			for k, v10 in pairs(v) do
				v10.Visible = k == p
				RehearsalUI.Variant(v2[k], k == p and "Selected" or "Neutral")
			end

			status.Text = ""

			if p == "Donations" then
				refreshLeaders()
				fetchDonationPrices()
			end

			refreshExtras()
		end

		for k, v10 in pairs(v2) do
			v10.Activated:Connect(function()
				selectPage(k)
			end)
		end

		task.spawn(function()
			while shop.Parent do
				task.wait(10)

				if shop.Visible and v7 == "Donations" then
					refreshLeaders()
				end
			end
		end)
		selectPage("Items")
		return {
			Frame = shop,
			Close = close,
			Open = function(p)
				if p and v[p] then
					selectPage(p)
				end

				loadShopPrices()
				refreshExtras()

				if v7 == "Donations" then
					refreshLeaders()
					fetchDonationPrices()
				end

				local refreshOwnership = parent:FindFirstChild("RefreshOwnership")

				if refreshOwnership then
					refreshOwnership:FireServer()
				end

				local tagShop = parent:FindFirstChild("TagShop")

				if tagShop then
					task.spawn(function()
						pcall(function()
							tagShop:InvokeServer("Refresh")
						end)
					end)
				end
			end
		}
	end
}