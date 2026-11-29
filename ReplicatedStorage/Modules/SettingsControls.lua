local ContextActionService = game:GetService("ContextActionService")
local RehearsalUI = require(script.Parent:WaitForChild("RehearsalUI"))

local v = {
	Keyboard = {
		"<b>Keyboard and mouse</b>",
		"Hold Shift = Run",
		"Hold Left Alt = Walk slowly",
		"Left Ctrl = Toggle shift lock",
		"Hold left click = Play a wind note",
		"Q / E = Lower / raise pitch, or cycle guard moves",
		"R / T = Play softer / louder",
		"Backspace = Switch wind mode or leave pit keyboard",
		"Shift / Ctrl = Black / underlined piano keys",
		"Left click = Perform the selected guard move"
	},
	Gamepad = {
		"<b>Controller</b>",
		"Y = Toggle menu selection",
		"D-pad / A = Navigate / select",
		"Click left stick = Run",
		"X = Toggle shift lock",
		"LT / RT = Previous / next instrument pose",
		"Hold RB = Play a wind note",
		"D-pad ↑ / ↓ = Raise / lower pitch",
		"D-pad ← / → = Play softer / louder",
		"LB = Switch wind mode",
		"B = Leave pit keyboard",
		"LB / RB = Previous / next guard move",
		"RT = Perform the selected guard move"
	},
	Touch = {
		"<b>Touch</b>",
		"Thumbstick = Move",
		"Drag the view = Look around",
		"Sprint / lock buttons = Run / toggle shift lock",
		"Tap a key or pad = Play a note",
		"Hold the field = Play a wind note",
		"Tap the field = Perform the selected guard move"
	}
}

return function(instance)
	local parent = instance.Parent.Parent
	local controls = parent:WaitForChild("Tabs"):WaitForChild("Controls")
	local description = instance:WaitForChild("Description")

	instance.Active = true
	instance.Selectable = true
	instance.ScrollingEnabled = true
	instance.ScrollingDirection = Enum.ScrollingDirection.Y
	instance.AutomaticCanvasSize = Enum.AutomaticSize.Y
	instance.CanvasSize = UDim2.fromOffset(0, 0)
	description.AutomaticSize = Enum.AutomaticSize.Y
	description.Size = UDim2.new(1, -8, 0, 0)
	description.TextWrapped = true
	description.TextScaled = false
	description.RichText = true
	description.Active = false

	local function showGuide()
		local inputKind = RehearsalUI.InputKind()
		local values = { table.concat(v[inputKind], "\n") }

		for _, v2 in { "Keyboard", "Gamepad", "Touch" } do
			if v2 ~= inputKind then
				table.insert(values, table.concat(v[v2], "\n"))
			end
		end

		description.Text = table.concat(values, "\n\n")
		instance.CanvasPosition = Vector2.zero
	end
	instance:GetPropertyChangedSignal("Visible"):Connect(function()
		if instance.Visible then
			showGuide()
		end
	end)
	showGuide()

	controls.NextSelectionRight = instance
	instance.NextSelectionLeft = controls
	instance.NextSelectionUp = instance
	instance.NextSelectionDown = instance

	instance.SelectionGained:Connect(function()
		ContextActionService:BindActionAtPriority("ScrollRehearsalControls", function(_, p, p2)
			if not (instance.Visible and parent.Parent.Visible) then
				return Enum.ContextActionResult.Pass
			end

			if p ~= Enum.UserInputState.Begin then
				return Enum.ContextActionResult.Sink
			end

			local y = instance.AbsoluteWindowSize.Y
			local v2 = math.max(0, instance.AbsoluteCanvasSize.Y - y)
			local v3 = p2.KeyCode == Enum.KeyCode.DPadUp and -1 or 1
			local v4 = math.clamp(instance.CanvasPosition.Y + v3 * y * 0.75, 0, v2)
			instance.CanvasPosition = Vector2.new(0, v4)

			return Enum.ContextActionResult.Sink
		end, false, Enum.ContextActionPriority.High.Value + 1, Enum.KeyCode.DPadUp, Enum.KeyCode.DPadDown)
	end)
	local function unbind()
		ContextActionService:UnbindAction("ScrollRehearsalControls")
	end
	instance.SelectionLost:Connect(unbind)
	instance.Destroying:Once(unbind)
end