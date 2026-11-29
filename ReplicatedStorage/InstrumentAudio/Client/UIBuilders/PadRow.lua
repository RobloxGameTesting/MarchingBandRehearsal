return {
	Build = function(data, data2)
		local bar = data.Bar

		local uiListLayout = Instance.new("UIListLayout")
		uiListLayout.FillDirection = Enum.FillDirection.Horizontal
		uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		uiListLayout.Padding = UDim.new(0, 4)
		uiListLayout.Parent = bar

		for _, action in ipairs(data.Actions) do
			local v = string.format("%s [%s]", action.Label or action.ActionId, action.KeyLabel or "?")
			local pad = data2.MakePad(bar, v)
			data.ActionPads[action.ActionId] = pad

			data2.BindActionPad(data, pad, action.ActionId)
		end

		data2.ResizeBarForCount(bar, #data.Actions)
	end
}