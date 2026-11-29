local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RehearsalUI = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RehearsalUI"))
local Metronome = require(script.Parent:WaitForChild("Metronome"))
return {
	bind = function(p, instance, callback, callback2)
		local body = p.Body
		local meter = instance:GetAttribute("Meter") or Metronome.DefaultMeter
		local v = table.find(Metronome.Order, meter) or table.find(Metronome.Order, Metronome.DefaultMeter)
		local v2 = instance:GetAttribute("AccentsEnabled") == true
		local v3 = {}
		local v4 = callback()

		local function selection() -- 3 equivalent calls inferred from this helper
			local v5 = Metronome.Order[v]
			local meter2 = Metronome.Meters[v5]
			local v6 = "Accents_" .. v5:gsub("/", "_")
			return v5, meter2, Metronome.maskFor(meter2, instance:GetAttribute(v6)), v6
		end

		local function apply(updateOnly) -- 4 equivalent calls inferred from this helper
			local meter2, _, accentMask = selection() -- inferred equivalent call
			v4 = callback()
			callback2(v4, {
				Meter = meter2,
				AccentsEnabled = v2,
				AccentMask = accentMask,
				UpdateOnly = updateOnly
			})
		end

		local function draw()
			local text, meter2, v5 = selection() -- inferred equivalent call
			body.Meter.Text = text
			body.TempoLabel.Text = "Tempo (10-300 BPM, " .. meter2.unit .. ")"
			body.Accents.Text = v2 and "On" or "Off"
			RehearsalUI.SetSelected(body.Accents, v2)
			body.CountLabel.Visible = v2
			body.Counts.Visible = v2
			local v6 = math.min(6, meter2.counts)
			local v7 = math.ceil(meter2.counts / v6)
			local v8 = not v2 and 0 or (v7 - 1) * 40 + 64
			body.Counts.Size = UDim2.new(1, -20, 0, v7 * 40 - 4)

			for i = 1, 12 do
				local count = body.Counts["Count" .. i]
				count.Visible = i <= meter2.counts

				if not count.Visible then
					continue
				end

				local v9 = (i - 1) % v6
				count.Position = UDim2.new(v9 / v6, v9 * 4 / v6, 0, math.floor((i - 1) / v6) * 40)
				count.Size = UDim2.new(1 / v6, (v6 - 1) * -4 / v6, 0, 36)
				RehearsalUI.SetSelected(count, Metronome.isAccent(v5, i))
			end

			body.VolumeLabel.Position = UDim2.fromOffset(10, v8 + 202)

			for _, v9 in { body.Volume, body.VolumeDown, body.VolumeUp } do
				v9.Position = UDim2.fromOffset(v9.Position.X.Offset, v8 + 222)
			end

			body.Size = UDim2.new(1, 0, 0, v8 + 268)
			p.Size = UDim2.fromOffset(260, v8 + 312)
		end

		local function edit(p2, fn) -- 4 equivalent calls inferred from this helper
			RehearsalUI.BindButtonFeedback(p2)
			p2.Activated:Connect(function()
				fn()
				draw()
				apply(true) -- inferred equivalent call
			end)
		end
		local function changeMeter(p2) -- 2 equivalent calls inferred from this helper
			v = (v - 1 + p2) % #Metronome.Order + 1
			instance:SetAttribute("Meter", Metronome.Order[v])
		end
		local previousMeter = body.PreviousMeter
		local function fn()
			changeMeter(-1) -- inferred equivalent call
		end

		edit(previousMeter, fn) -- inferred equivalent call
		local nextMeter = body.NextMeter
		local function fn2()
			changeMeter(1) -- inferred equivalent call
		end

		edit(nextMeter, fn2) -- inferred equivalent call
		local accents = body.Accents
		local function fn3()
			v2 = not v2
			instance:SetAttribute("AccentsEnabled", v2)
		end

		edit(accents, fn3) -- inferred equivalent call

		for i = 1, 12 do
			local count = body.Counts["Count" .. i]
			local function fn4()
				local _, _, v5, v6 = selection() -- inferred equivalent call
				instance:SetAttribute(v6, (bit32.bxor(v5, 2 ^ (i - 1))))
			end

			edit(count, fn4) -- inferred equivalent call
		end

		RehearsalUI.BindButtonFeedback(body.TapTempo)
		body.TapTempo.Activated:Connect(function()
			local tap = Metronome.tap(v3, os.clock())

			if tap then
				body.BPM.Text = tostring(tap)

				if tap ~= v4 then
					apply(true) -- inferred equivalent call
				end
			end
		end)
		body.BPM.FocusLost:Connect(function()
			table.clear(v3)

			if callback() ~= v4 then
				apply(true) -- inferred equivalent call
			end
		end)
		draw()
		return function()
			apply(false) -- inferred equivalent call
		end
	end
}