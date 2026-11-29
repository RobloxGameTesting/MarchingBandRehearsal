local settings = game.ReplicatedStorage:WaitForChild("WeatherResources"):WaitForChild("Settings")

function Description(p, p2, p3, p4)
	local v = {
		"N",
		"NNW",
		"NW",
		"WNW",
		"W",
		"WSW",
		"SW",
		"SSW",
		"S",
		"SSE",
		"SE",
		"ESE",
		"E",
		"ENE",
		"NE",
		"NNE"
	}

	local v2 = nil
	local v3

	if p2 == "Sunny" then
		v3 = "Abundant sunshine."
	elseif p2 == "Clear" then
		v3 = "Clear skies."
	elseif p2 == "Partly Cloudy" then
		v3 = "Partly cloudy skies."
	elseif p2 == "Mostly Cloudy" then
		v3 = "Mostly cloudy skies."
	elseif p2 == "Cloudy" then
		v3 = "Mainly cloudy."
	elseif p2 == "Drizzle" then
		v3 = p4 < 32 and "Slight chance of flurries changing into a drizzle."
			or p4 < 34 and "Slight chance of a freezing drizzle changing into a drizzle."
			or "Mainly cloudy with a slight chance of drizzle."
	elseif p2 == "Freezing Drizzle" then
		v3 = p4 < 32 and "Slight chance of flurries changing into a freezing drizzle."
			or p4 < 34 and "Mainly cloudy with a slight chance of freezing drizzle."
			or "Slight chance of a drizzle changing into a freezing drizzle."
	elseif p2 == "Flurries" then
		v3 = p4 < 32 and "Mainly cloudy with a slight chance of flurries."
			or p4 < 34 and "Mainly cloudy with a slight chance of a freezing drizzle changing into flurries."
			or "Mainly cloudy with a slight change of a drizzle changing into flurries."
	elseif p2 == "Showers" then
		v3 = p4 < 32 and "Mainly cloudy with a chance of snow showers changing into rain showers."
			or p4 < 34 and "Mainly cloudy with a chance of a wintry mix changing into rain showers."
			or "Mainly cloudy with a chance of rain showers."
	elseif p2 == "Rain / Snow Showers" then
		v3 = p4 < 32 and "Mainly cloudy with a chance of snow showers changing into a wintry mix."
			or p4 < 34 and "Mainly cloudy with a chance of a wintry mix."
			or "Mainly cloudy with a chance of rain showers changing into a wintry mix."
	elseif p2 == "Snow Showers" then
		v3 = p4 < 32 and "Mainly cloudy with a chance of snow showers."
			or p4 < 34 and "Mainly cloudy with a chance of a wintry mix changing into snow showers."
			or "Mainly cloudy with a chance of rain showers changing into snow showers."
	elseif p2 == "Rain" then
		v3 = p4 < 32 and "Mainly cloudy with snow changing into all rain."
			or p4 < 34 and "Mainly cloudy with a wintry mix changing into rain."
			or "Mainly cloudy with a steady rain."
	elseif p2 == "Rain / Snow" then
		v3 = p4 < 32 and "Mainly cloudy with snow changing into a wintry mix."
			or p4 < 34 and "Mainly cloudy with a steady wintry mix."
			or "Mainly cloudy with rain changing into a wintry mix."
	elseif p2 == "Snow" then
		v3 = p4 < 32 and "Mainly cloudy with a steady snow."
			or p4 < 34 and "Mainly cloudy with a wintry mix changing into snow."
			or "Mainly cloudy with rain changing into all snow."
	elseif p2 == "Heavy Rain" then
		v3 = p4 < 32 and "Mainly cloudy with snow changing into all rain. Rain and snow may be heavy at times."
			or p4 < 34 and "Mainly cloudy with a wintry mix changing into rain. Rain and snow may be heavy at times."
			or "Mainly cloudy with a steady rain. Rain may be heavy at times."
	elseif p2 == "Heavy Rain / Snow" then
		v3 = p4 < 32 and "Mainly cloudy with snow changing into a wintry mix. Rain and snow may be heavy at times."
			or p4 < 34 and "Mainly cloudy with a steady wintry mix. Rain and snow may be heavy at times."
			or "Mainly cloudy with rain changing into a wintry mix. Rain and snow may be heavy at times."
	elseif p2 == "Heavy Snow" then
		v3 = p4 < 32 and "Mainly cloudy with a steady snow. Snow may be heavy at times."
			or p4 < 34 and "Mainly cloudy with a wintry mix changing into snow. Rain and snow may be heavy at times."
			or "Mainly cloudy with rain changing into all snow. Rain and snow may be heavy at times."
	elseif p2 == "Isolated Thunderstorms" then
		v3 = "Variable clouds with a slight chance of a thunderstorm."
	elseif p2 == "Scattered Thunderstorms" then
		v3 = "Variable clouds with a chance of a scattered thunderstorm."
	elseif p2 == "Thunderstorms" then
		v3 = "Cloudy with thunderstorms."
	elseif p2 == "Strong Thunderstorms" then
		v3 = "Cloudy with strong thunderstorms.  Storms may contain heavy rain, gusty winds, and hail."
	else
		v3 = "ERROR 404: THIS WEATHER DOESN'T EXIST LOL."
	end

	if p == "Day" then
		if settings.UseMetric.Value then
			v2 = " High " .. tostring((math.floor(5 / 9 * (p4 - 32)))) .. "*C."
		else
			v2 = " High " .. tostring(p4) .. "*F."
		end

		if p4 > 95 then
			v2 = " Hot. " .. v2
		elseif p4 < 25 then
			v2 = " Cold. " .. v2
		end
	elseif p == "Night" then
		if settings.UseMetric.Value then
			v2 = " Low " .. tostring((math.floor(5 / 9 * (p4 - 32)))) .. "*C."
		else
			v2 = " Low " .. tostring(p4) .. "*F."
		end

		if p4 > 95 then
			v2 = " Hot. " .. v2
		elseif p4 < 25 then
			v2 = " Cold. " .. v2
		end
	end

	local v4 = math.random(0, 4) * 5
	local v5

	if settings.UseMetric.Value then
		v5 = " Winds " .. v[math.random(1, #v)] .. " at " .. tostring((math.floor(v4 * 1.609))) .. " to " .. tostring(math.floor(v4 * 1.609) + 10) .. " kph."
	else
		v5 = " Winds " .. v[math.random(1, #v)] .. " at " .. v4 .. " to " .. v4 + 10 .. " mph."
	end

	return v3 .. v2 .. v5 .. " Chance of precipitation " .. p3 .. "%."
end

return Description