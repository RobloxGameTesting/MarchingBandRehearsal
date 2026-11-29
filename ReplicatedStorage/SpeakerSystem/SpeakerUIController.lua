local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("GuiService")
game:GetService("UserInputService")
local RehearsalUI = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RehearsalUI"))
return {
	Init = function(data)
		local player = data.Player

		local speakerMuteUI = player:WaitForChild("PlayerGui"):WaitForChild("SpeakerMuteUI")
		local mutePanelToggle = speakerMuteUI:WaitForChild("MutePanelToggle")
		local mutePanel = speakerMuteUI:WaitForChild("MutePanel")
		local playersTab = mutePanel.Tabs.PlayersTab
		local speakersTab = mutePanel.Tabs.SpeakersTab
		local list = mutePanel.List
		local rowTemplate = list.RowTemplate
		local empty = mutePanel.Empty
		local bulkOff = mutePanel.Bulk.BulkOff
		local bulkOn = mutePanel.Bulk.BulkOn
		RehearsalUI.AutoScale(mutePanelToggle)
		RehearsalUI.AutoScale(mutePanel)
		RehearsalUI.Motion(mutePanel, "Right")

		local v = "Players"
		local v2 = false
		local v3 = 0
		local v4 = {}

		local function speaker() -- 2 equivalent calls inferred from this helper
			return data.Controllers and data.Controllers.Speaker
		end
		local function visibility() -- 1 equivalent call inferred from this helper
			return data.Controllers and data.Controllers.Visibility
		end
		local function refreshVisuals(p) -- 1 equivalent call inferred from this helper
			local v5 = speaker() -- inferred equivalent call

			if not v5 then
				return
			end

			v5.RefreshDroppedPromptText(p)
			v5.RefreshHeldPromptText(p)
			v5.SetDroppedMutedVisual(p)
			v5.EnsureHeldHighlight(p)
		end
		local function setMuted(userId, p)
			local v5 = speaker() -- inferred equivalent call

			if not v5 then
				return
			end

			if p then
				data.Unmuted[userId] = false
				v5.StopMusic(userId)
				v5.StopMetro(userId)
			elseif not data.IsHidden(userId) then
				data.Unmuted[userId] = true
				v5.RequestSyncFor(userId)
			end

			refreshVisuals(userId) -- inferred equivalent call
		end
		local function setHidden(userId, p) -- 3 equivalent calls inferred from this helper
			local v5 = visibility() -- inferred equivalent call

			if v5 then
				v5.SetHiddenForUserId(userId, p)
			end
		end

		local function fn()
			for _, child in ipairs(list:GetChildren()) do
				if child:GetAttribute("PlayerRow") then
					child:Destroy()
				end
			end

			local v5 = v == "Speakers"
			bulkOff.Text = v5 and "Mute all" or "Hide all"
			bulkOn.Text = v5 and "Unmute all" or "Show all"
			RehearsalUI.Variant(speakersTab, v5 and "Selected" or "Neutral")
			RehearsalUI.Variant(playersTab, v5 and "Neutral" or "Selected")
			local v6 = {}

			for _, v7 in ipairs(Players:GetPlayers()) do
				if v7 ~= player then
					table.insert(v6, v7)
				end
			end

			table.sort(v6, function(a, b): boolean
				return a.DisplayName:lower() < b.DisplayName:lower()
			end)
			empty.Visible = #v6 == 0

			for i, v7 in ipairs(v6) do
				local isHidden = data.IsHidden(v7.UserId)
				local canHear = data.CanHear(v7.UserId)
				local clone = rowTemplate:Clone()
				clone.Name = "Player_" .. v7.UserId
				clone.LayoutOrder = i
				clone:SetAttribute("PlayerRow", true)
				clone.Visible = true
				local avatar = clone.Avatar
				task.spawn(function()
					local image = data.ThumbCache[v7.UserId]

					if not image then
						local success, userThumbnailAsync = pcall(
							Players.GetUserThumbnailAsync,
							Players,
							v7.UserId,
							Enum.ThumbnailType.HeadShot,
							Enum.ThumbnailSize.Size48x48
						)

						if success then
							data.ThumbCache[v7.UserId] = userThumbnailAsync
							image = userThumbnailAsync
						end
					end

					if avatar.Parent and image then
						avatar.Image = image
					end
				end)
				clone.PlayerName.Text = v7.DisplayName
				local status = clone.Status
				status.Text = v5 and (canHear and "Speaker on" or "Speaker off")
					or isHidden and "Hidden and muted"
					or canHear and "Visible"
					or "Visible, speaker muted"

				local action = clone.Action
				local v8

				if v5 then
					v8 = not canHear or not v5 and isHidden
				else
					v8 = not v5 and isHidden
				end

				RehearsalUI.Variant(action, v8 and "Danger" or "Neutral")
				action.Icon.Image = v5 and "rbxassetid://132184857785920" or "rbxassetid://79793058262726"
				action.Icon.ImageTransparency = v5 and isHidden and 0.6 or 0
				action:SetAttribute(
					"ActionLabel",
					v5 and (canHear and "Mute" or "Unmute") or isHidden and "Show" or "Hide"
				)
				clone.Parent = list
				action.Activated:Connect(function()
					if v5 then
						if data.IsHidden(v7.UserId) then
							status.Text = "Hidden players stay muted"
							return
						end

						setMuted(v7.UserId, data.CanHear(v7.UserId))
					else
						if os.clock() < (v4[v7.UserId] or 0) then
							return
						end

						v4[v7.UserId] = os.clock() + 1.5
						setHidden(v7.UserId, not data.IsHidden(v7.UserId)) -- inferred equivalent call
					end

					fn()
				end)
			end
		end
		local function expand(visible)
			mutePanel.Visible = visible
			local TweenService = game:GetService("TweenService")
			TweenService:Create(
				mutePanelToggle.Chevron,
				TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{
					Rotation = visible and -90 or 90
				}
			):Play()

			if visible then
				v = "Players"
				fn()
			end
		end
		mutePanelToggle.Activated:Connect(function()
			expand(not mutePanel.Visible)
		end)
		mutePanel.Top.Close.Activated:Connect(function()
			expand(false)
		end)
		speakersTab.Activated:Connect(function()
			v = "Speakers"
			fn()
		end)
		playersTab.Activated:Connect(function()
			v = "Players"
			fn()
		end)
		local function bulk(p)
			if v == "Players" then
				if os.clock() < v3 then
					return
				end

				v3 = os.clock() + 3
				v2 = not p
			end

			for _, v5 in ipairs(Players:GetPlayers()) do
				if v5 == player then
					continue
				end

				if v == "Speakers" then
					setMuted(v5.UserId, not p)
				else
					setHidden(v5.UserId, not p) -- inferred equivalent call
				end
			end

			fn()
		end
		bulkOff.Activated:Connect(function()
			bulk(false)
		end)
		bulkOn.Activated:Connect(function()
			bulk(true)
		end)
		local muteUI = data.MuteUI
		local muteUI2 = data.MuteUI
		muteUI.gui = speakerMuteUI
		muteUI2.frame = mutePanel
		local muteUI3 = data.MuteUI
		local muteUI4 = data.MuteUI
		muteUI3.list = list
		muteUI4.toggle = mutePanelToggle
		data.MuteUI.rebuild = fn
		function data.MuteUI.refreshBottom()
			if mutePanel.Visible then
				fn()
			end
		end
		local function resize() -- 1 equivalent call inferred from this helper
			mutePanelToggle.Position = UDim2.new(1, -12, 0.5, 0)

			if not mutePanel.Visible then
				mutePanel.Position = UDim2.new(1, -(12 + mutePanelToggle.AbsoluteSize.X + 4), 0.5, 0)
			end
		end
		mutePanelToggle:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
		speakerMuteUI:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
		player:GetAttributeChangedSignal("UIHidden"):Connect(function()
			speakerMuteUI.Enabled = player:GetAttribute("UIHidden") ~= true
		end)
		Players.PlayerAdded:Connect(function(player2)
			task.defer(function()
				if v2 and player2 ~= player then
					setHidden(player2.UserId, true) -- inferred equivalent call
				end

				fn()
			end)
		end)
		Players.PlayerRemoving:Connect(function(player2)
			v4[player2.UserId] = nil
			task.defer(fn)
		end)
		task.defer(fn)
		resize() -- inferred equivalent call
		speakerMuteUI.Enabled = player:GetAttribute("UIHidden") ~= true
	end
}