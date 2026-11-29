local GetWeather = {}

function GetWeather.Number(p)
	game.Lighting:GetMinutesAfterMidnight()

	if p == "Sunny" or p == "Clear" then
		return 1
	end

	if p == "Partly Cloudy" then
		return 2
	elseif p == "Mostly Cloudy" then
		return 3
	elseif p == "Cloudy" then
		return 4
	end

	if p == "Flurries" or p == "Freezing Drizzle" or p == "Drizzle" then
		return 5
	end

	if p == "Snow Showers" or p == "Rain / Snow Showers" or p == "Showers" then
		return 6
	end

	if p == "Snow" or p == "Rain / Snow" or p == "Rain" then
		return 7
	end

	if
		p == "Heavy Snow"
		or p == "Heavy Rain / Snow"
		or p == "Heavy Rain"
		or p == "Scattered Thunderstorms"
		or p == "Isolated Thunderstorms"
		or p == "Thunderstorms"
	then
		return 8
	end

	if p == "Strong Thunderstorms" then
		return 9
	end
end

function GetWeather.String(p, p2, p3, p4)
	if p == 1 then
		return if p3 == "Day" then "Sunny" else "Clear"
	end

	if p == 2 then
		return "Partly Cloudy"
	elseif p == 3 then
		return "Mostly Cloudy"
	elseif p == 4 then
		return "Cloudy"
	end

	if p == 5 then
		if p2 < 31 then
			return "Flurries"
		end

		return if p2 < 34 then "Freezing Drizzle" else "Drizzle"
	elseif p == 6 then
		if p4 == 1 then
			return "Isolated Thunderstorms"
		elseif p4 == 2 then
			return "Thunderstorms"
		end

		if p2 < 31 then
			return "Snow Showers"
		end

		return if p2 < 34 then "Rain / Snow Showers" else "Showers"
	elseif p == 7 then
		if p4 == 1 then
			return "Scattered Thunderstorms"
		elseif p4 == 2 then
			return "Thunderstorms"
		end

		if p2 < 31 then
			return "Snow"
		end

		return if p2 < 34 then "Rain / Snow" else "Rain"
	elseif p == 8 then
		if p4 == 1 then
			return "Thunderstorms"
		elseif p4 == 2 then
			return "Thunderstorms"
		end

		if p2 < 31 then
			return "Heavy Snow"
		end

		if p2 < 34 then
			return "Heavy Rain / Snow"
		end

		return "Heavy Rain"
	elseif p == 9 then
		return "Strong Thunderstorms"
	end
end

return GetWeather