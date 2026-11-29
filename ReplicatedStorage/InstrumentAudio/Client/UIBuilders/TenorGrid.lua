return {
	Build = function(object, data)
		local bar = object.Bar
		bar.Size = UDim2.new(0, 492, 0, 132)

		local content = Instance.new("Frame")
		content.Name = "Content"
		content.BackgroundTransparency = 1
		content.BorderSizePixel = 0
		content.Size = UDim2.new(1, 0, 1, 0)
		content.Parent = bar

		object.BankButton = data.MakeBankButton(bar)
		object.BankButton.AnchorPoint = Vector2.new(1, 0)
		object.BankButton.Position = UDim2.new(1, 0, 0, 0)
		data.SetBankButtonColor(object.BankButton, object.Bank or "Hits", object.BankCycleKey)

		object.BankButton.Activated:Connect(function()
			if object:IsEquipped() then
				object:CycleBank()
			end
		end)

		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.Size = UDim2.new(1, 0, 0.5, -2)
		frame.Parent = content

		local frame2 = Instance.new("Frame")
		frame2.BackgroundTransparency = 1
		frame2.Size = UDim2.new(1, 0, 0.5, -2)
		frame2.Position = UDim2.new(0, 0, 0.5, 2)
		frame2.Parent = content

		local function rowLayout(frame3) -- 2 equivalent calls inferred from this helper
			local uiListLayout = Instance.new("UIListLayout")
			uiListLayout.FillDirection = Enum.FillDirection.Horizontal
			uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
			uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			uiListLayout.Padding = UDim.new(0, 4)
			uiListLayout.Parent = frame3
		end

		rowLayout(frame) -- inferred equivalent call
		rowLayout(frame2) -- inferred equivalent call
		local actionsByActionId = {}

		for _, action in ipairs(object.Actions) do
			actionsByActionId[action.ActionId] = action
		end

		local function addPad(frame3, p)
			local v = actionsByActionId[p]

			if not v then
				return
			end

			local displayLabel = object:GetDisplayLabel(p, object.Bank)
			local v2 = string.format("%s [%s]", displayLabel, v.KeyLabel or "?")

			local pad = data.MakePad(frame3, v2)
			pad.Size = UDim2.new(0, 120, 1, 0)
			object.ActionPads[p] = pad

			data.BindActionPad(object, pad, p)
		end

		addPad(frame, "drum2")
		addPad(frame, "drum1")
		addPad(frame2, "drum4")

		addPad(frame2, "spock2")
		addPad(frame2, "spock1")
		addPad(frame2, "drum3")
	end
}