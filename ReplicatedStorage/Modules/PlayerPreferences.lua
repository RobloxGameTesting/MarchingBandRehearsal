local PlayerPreferences = {}

PlayerPreferences.Order = { "FieldOfView", "Instruments", "SpeakerMusic", "Metronome" }
PlayerPreferences.Options = {
	FieldOfView = {
		Label = "Field of view",
		Category = "Graphics",
		Min = 50,
		Max = 100,
		Default = 70,
		Unit = "°"
	},
	Instruments = {
		Label = "Instruments",
		Category = "Audio",
		Min = 0,
		Max = 100,
		Default = 100,
		Unit = "%"
	},
	SpeakerMusic = {
		Label = "Speaker music",
		Category = "Audio",
		Min = 0,
		Max = 100,
		Default = 100,
		Unit = "%"
	},
	Metronome = {
		Label = "Metronome",
		Category = "Audio",
		Min = 0,
		Max = 100,
		Default = 100,
		Unit = "%"
	}
}

function PlayerPreferences.Normalize(p, value)
	local option = PlayerPreferences.Options[p]

	if option and typeof(value) == "number" and value == value and math.abs(value) ~= 1e999 then
		return (math.clamp(math.round(value), option.Min, option.Max))
	end

	return nil
end

local v = {}
function PlayerPreferences.SoundGroup(p)
	if not v[p] then
		local v2 = v
		local SoundService = game:GetService("SoundService")
		v2[p] = SoundService:WaitForChild("Rehearsal" .. p)
	end

	return v[p]
end

return PlayerPreferences