local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local v = {}
local heartbeatConnection = nil

local function listenerPosition() -- 2 equivalent calls inferred from this helper
	local character = Players.LocalPlayer.Character
	local head = character and (character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart"))

	if head then
		return head.Position
	end

	local currentCamera = workspace.CurrentCamera
	return currentCamera and currentCamera.CFrame.Position
end

local function rearAmount(p, p2) -- 2 equivalent calls inferred from this helper
	if not p2 then
		return 0
	end

	local worldCFrame = p.WorldCFrame
	local v2 = p2 - worldCFrame.Position
	local magnitude = v2.Magnitude

	if magnitude < 0.01 then
		return 0
	end

	local v3 = math.clamp((0.5735764363510462 - worldCFrame.LookVector:Dot(v2) / magnitude) / 1.5395022626401142, 0, 1)
	return v3 * v3 * (3 - v3 * 2)
end

local function setResponse(p, p2) -- 2 equivalent calls inferred from this helper
	p.LowGain = -3 * p2
	p.MidGain = -7 * p2
	p.HighGain = -12 * p2
	p.Enabled = p2 > 0
end

local function update(p)
	for k, v2 in v do
		local amount = rearAmount(k, p) -- inferred equivalent call

		if not (amount ~= v2.amount and (amount == 0 or amount == 1 or math.abs(amount - v2.amount) >= 0.005)) then
			continue
		end

		v2.amount = amount

		for k2 in v2.filters do
			setResponse(k2, amount) -- inferred equivalent call
		end
	end
end

return {
	attach = function(parent, p)
		local v2 = v[p]

		if not v2 then
			v2 = { amount = 0, filters = 0 }
			v2.amount = rearAmount(p, listenerPosition()) -- inferred equivalent call
			v2.filters = {}
			v[p] = v2
		end

		local speakerDirectivity = Instance.new("EqualizerSoundEffect")
		speakerDirectivity.Name = "SpeakerDirectivity"
		setResponse(speakerDirectivity, v2.amount) -- inferred equivalent call
		speakerDirectivity.Parent = parent
		v2.filters[speakerDirectivity] = true
		speakerDirectivity.Destroying:Once(function()
			v2.filters[speakerDirectivity] = nil

			if not next(v2.filters) then
				v[p] = nil
			end

			if not next(v) and heartbeatConnection then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
			end
		end)

		if not heartbeatConnection then
			local total = 0
			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				total += dt

				if total >= 0.05 then
					total = 0
					update(listenerPosition()) -- inferred equivalent call
				end
			end)
		end
	end
}