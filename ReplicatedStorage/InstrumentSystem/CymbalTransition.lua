local CymbalTransition = {}
CymbalTransition.Normal = 0.36
CymbalTransition.Sticks = CymbalTransition.Normal

function CymbalTransition.IsPlaying(p): boolean
	return p == "Ready" or p == "OpenStance"
end

function CymbalTransition.HasSticks(p)
	return p == "DrumUp" or (p == "DrumDown" or CymbalTransition.IsPlaying(p))
end

function CymbalTransition.GetDuration(p, p2)
	if not p or p == p2 or CymbalTransition.IsPlaying(p) and CymbalTransition.IsPlaying(p2) then
		return 0
	end

	return CymbalTransition.Normal
end

return CymbalTransition