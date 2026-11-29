local ContentProvider = game:GetService("ContentProvider")

local set = {}
local GuardAudio = {}

function GuardAudio.attach(p, parent, p2, items)
	local sounds = {}
	local v = {}

	for k, item in items do
		local sound = Instance.new("Sound")
		sound.Name = "Guard" .. p2 .. k
		sound.SoundId = "rbxassetid://" .. tostring(item[1])
		sound.Volume = item[2]
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance = 12
		sound.RollOffMaxDistance = 80
		sound.Parent = parent
		sounds[k] = sound
		table.insert(v, sound)
	end

	if not set[p2] then
		set[p2] = true

		task.defer(function()
			pcall(function()
				ContentProvider:PreloadAsync(v)
			end)
		end)
	end

	return (setmetatable({ sounds = sounds, handle = parent }, p))
end

function GuardAudio:Destroy()
	for _, sound in self.sounds do
		sound:Destroy()
	end
end

function GuardAudio.play(p, p2, timePosition, playbackSpeed): boolean
	local sound = p.sounds[p2]
	local currentCamera = workspace.CurrentCamera

	if
		not sound.IsLoaded
		or currentCamera and (currentCamera.CFrame.Position - p.handle.Position).Magnitude > sound.RollOffMaxDistance
	then
		return false
	end

	sound.PlaybackSpeed = playbackSpeed
	sound:Play()
	sound.TimePosition = timePosition
	return true
end

function GuardAudio.crossed(p, p2, total, p3)
	if p2 < total then
		return nil
	end

	if p3 then
		total += math.floor((p2 - total) / p3) * p3
	end

	return p < total and total or nil
end

return GuardAudio