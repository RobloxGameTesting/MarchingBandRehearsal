return {
	Build = function(data, p)
		local bar = data.Bar
		bar.Size = UDim2.new(0, 532, 0, 132)

		local content = Instance.new("Frame")
		content.Name = "Content"
		content.BackgroundTransparency = 1
		content.BorderSizePixel = 0
		content.Size = UDim2.new(1, 0, 1, 0)
		content.Parent = bar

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

		local function makePad(frame3, action)
			local v = string.format("%s [%s]", action.Label or action.ActionId, action.KeyLabel or "?")
			local pad = p.MakePad(frame3, v)
			pad.Size = UDim2.new(0, 130, 1, 0)
			data.ActionPads[action.ActionId] = pad

			p.BindActionPad(data, pad, action.ActionId)
		end

		for i, action in ipairs(data.Actions) do
			if i <= 4 then
				makePad(frame, action)
			elseif i <= 8 then
				makePad(frame2, action)
			end
		end
	end
}