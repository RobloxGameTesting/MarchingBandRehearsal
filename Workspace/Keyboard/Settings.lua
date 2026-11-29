Piano = script.Parent
Box = Piano.Keys.KeyBox
return {
	PianoSoundRange = 75,
	KeyAesthetics = true,
	PianoSounds = { "233836579", "233844049", "233845680", "233852841", "233854135", "233856105" },
	["SoundSource"] = Box,
	CameraCFrame = CFrame.new((Box.CFrame * CFrame.new(0, 5, 3)).p, (Box.CFrame * CFrame.new(0, 1, 1)).p)
}