function CloudVisiblity(transparency, transparency2, list, list2, p)
	for i = 1, p * 10 do
		local transparency3 = (list[1].Transparency - transparency) / 2 + transparency + (list[1].Transparency - transparency) / 2 * math.cos(i * 3.141592653589793 / (p * 10))
		local transparency4 = (list2[1].Transparency - transparency2) / 2 + transparency2 + (list2[1].Transparency - transparency2) / 2 * math.cos(i * 3.141592653589793 / (p * 10))

		for _, item in pairs(list) do
			item.Transparency = transparency3
		end

		for _, item in pairs(list2) do
			item.Transparency = transparency4
		end

		wait(0.1)
	end

	for _, item in pairs(list) do
		item.Transparency = transparency
	end

	for _, item in pairs(list2) do
		item.Transparency = transparency2
	end
end

return CloudVisiblity