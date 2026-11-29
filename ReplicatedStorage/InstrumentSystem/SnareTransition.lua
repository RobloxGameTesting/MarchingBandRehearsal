local SnareTransition = {}
SnareTransition.Normal = 0.32
SnareTransition.Sticks = 0.78
SnareTransition.FoldAndSticks = 1.02

function SnareTransition.IsPlaying(p): boolean
	return p == "Ready" or p == "OpenStance"
end

function SnareTransition.HasSticks(p)
	return p == "SticksOut" or SnareTransition.IsPlaying(p)
end

function SnareTransition.GetDuration(p, p2)
	if not p or p == p2 or SnareTransition.IsPlaying(p) and SnareTransition.IsPlaying(p2) then
		return 0
	end

	if SnareTransition.HasSticks(p) == SnareTransition.HasSticks(p2) then
		return SnareTransition.Normal
	end

	return (p == "DrumUp" or p2 == "DrumUp") and SnareTransition.FoldAndSticks or SnareTransition.Sticks
end

return SnareTransition