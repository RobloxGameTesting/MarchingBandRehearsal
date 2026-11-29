local BassTransition = {}
BassTransition.Normal = 0.32
BassTransition.Sticks = 0.78

function BassTransition.IsPlaying(p): boolean
	return p == "Ready" or p == "OpenStance"
end

function BassTransition.HasSticks(p)
	return p == "SticksOut" or BassTransition.IsPlaying(p)
end

function BassTransition.GetDuration(p, p2)
	if not p or p == p2 or BassTransition.IsPlaying(p) and BassTransition.IsPlaying(p2) then
		return 0
	end

	if BassTransition.HasSticks(p) == BassTransition.HasSticks(p2) then
		return BassTransition.Normal
	end

	return BassTransition.Sticks
end

return BassTransition