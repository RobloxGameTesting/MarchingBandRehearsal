wait(1)
print("[Redon Tech Weather System]: Loading PrecipManager, if anything errors please contact support.")
math.randomseed(tick())

local LocalPlayer = game.Players.LocalPlayer
local CurrentCamera = game.Workspace.CurrentCamera
local TweenService = game:GetService("TweenService")

local WeatherResources = game.ReplicatedStorage.WeatherResources
local Current = WeatherResources.Weather.Current
local Parts = WeatherResources.Parts

local v = { 167060276, 236328564, 236328548, 236328533 }
local v2 = { 167060296, 236328809, 236328781, 236328758 }
local v3 = { 167060342, 167060366, 236328734, 236328715, 236328701, 236328669, 236328595 }
local v4

if workspace.Terrain:FindFirstChild("Clouds") then
	v4 = workspace.Terrain.Clouds
else
	v4 = Instance.new("Clouds")
end

local v5 = require(WeatherResources.Modules.PrecipitationHandlers.Rain)
local v6 = require(WeatherResources.Modules.PrecipitationHandlers.Snow)
local v7 = require(WeatherResources.Modules.PrecipitationHandlers.Hail)

v4.Cover = 0.3
v4.Density = 0.5
v4.Parent = workspace.Terrain

function SetPrecip()
	local success, result = pcall(function()
		if Current.Weather.Value == "Drizzle" then
			v5:SetIntensityRatio(0.1)
			v5:Enable()
			v7:Disable()
			v6:Disable()
		elseif Current.Weather.Value == "Showers" then
			v5:SetIntensityRatio(0.2)
			v5:Enable()
			v7:Disable()
			v6:Disable()
		elseif Current.Weather.Value == "Rain" then
			v5:SetIntensityRatio(0.3)
			v5:Enable()
			v7:Disable()
			v6:Disable()
		elseif Current.Weather.Value == "Heavy Rain" or Current.Weather.Value == "Thunderstorms" then
			v5:SetIntensityRatio(0.4)
			v5:Enable()
			v7:Disable()
			v6:Disable()
		elseif Current.Weather.Value == "Strong Thunderstorms" then
			v5:SetIntensityRatio(0.5)
			v5:Enable()
			v7:SetIntensityRatio(0.25)
			v7:Enable()
			v6:Disable()
		elseif Current.Weather.Value == "Flurries" then
			v5:Disable()
			v7:Disable()
			v6:SetIntensityRatio(0.1)
			v6:Enable()
		elseif Current.Weather.Value == "Snow Showers" then
			v5:Disable()
			v7:Disable()
			v6:SetIntensityRatio(0.2)
			v6:Enable()
		elseif Current.Weather.Value == "Snow" then
			v5:Disable()
			v7:Disable()
			v6:SetIntensityRatio(0.3)
			v6:Enable()
		elseif Current.Weather.Value == "Heavy Snow" then
			v5:Disable()
			v7:Disable()
			v6:SetIntensityRatio(0.4)
			v6:Enable()
		elseif Current.Weather.Value == "Freezing Drizzle" then
			v5:SetIntensityRatio(0.1)
			v5:Enable()
			v7:Disable()
			v6:SetIntensityRatio(0.1)
			v6:Enable()
		elseif Current.Weather.Value == "Rain / Snow Showers" then
			v5:SetIntensityRatio(0.2)
			v5:Enable()
			v7:Disable()
			v6:SetIntensityRatio(0.2)
			v6:Enable()
		elseif Current.Weather.Value == "Rain / Snow" then
			v5:SetIntensityRatio(0.3)
			v5:Enable()
			v7:Disable()
			v6:SetIntensityRatio(0.3)
			v6:Enable()
		elseif Current.Weather.Value == "Heavy Rain / Snow" then
			v5:SetIntensityRatio(0.4)
			v5:Enable()
			v7:Disable()
			v6:SetIntensityRatio(0.4)
			v6:Enable()
		else
			v5:Disable()
			v7:Disable()
			v6:Disable()
		end
	end)

	if not success then
		warn(
			"REDON TECH WEATHER SYSTEM HAS RELOADED ITS RAIN MODULES THIS MAY CAUSE LAG PLEASE **REMOVE ACS** TO PREVENT THIS ISSUE | Error: ",
			result
		)

		local precipitationHandlers = WeatherResources.Modules.PrecipitationHandlers
		local clone = precipitationHandlers:Clone()
		precipitationHandlers:Destroy()
		clone.Parent = WeatherResources.Modules

		local Rain = require(clone.Rain)
		v5 = Rain
		local Snow = require(clone.Snow)
		v6 = Snow
		local Hail = require(clone.Hail)
		v7 = Hail
	end
end

function Precipitate()
	if not v4 then
		v4 = Instance.new("Clouds")
		v4.Parent = workspace.Terrain
	end

	wait(1)

	if
		Current.Weather.Value == "Drizzle"
		or Current.Weather.Value == "Showers"
		or Current.Weather.Value == "Rain"
		or Current.Weather.Value == "Heavy Rain"
		or Current.Weather.Value == "Thunderstorms"
		or Current.Weather.Value == "Strong Thunderstorms"
		or Current.Weather.Value == "Flurries"
		or Current.Weather.Value == "Snow Showers"
		or Current.Weather.Value == "Snow"
		or Current.Weather.Value == "Heavy Snow"
		or Current.Weather.Value == "Freezing Drizzle"
		or Current.Weather.Value == "Rain / Snow Showers"
		or Current.Weather.Value == "Rain / Snow"
		or Current.Weather.Value == "Heavy Rain / Snow"
		or Current.Weather.Value == "Cloudy"
	then
		local tweenInfo = TweenInfo.new(5)
		TweenService:Create(v4, tweenInfo, { Cover = 1, Density = 1 }):Play()
	elseif Current.Weather.Value == "Partly Cloudy" then
		local tweenInfo = TweenInfo.new(5)
		TweenService:Create(v4, tweenInfo, { Cover = 0.3, Density = 0.5 }):Play()
	elseif Current.Weather.Value == "Mostly Cloudy" then
		local tweenInfo = TweenInfo.new(5)
		TweenService:Create(v4, tweenInfo, { Cover = 0.5, Density = 0.5 }):Play()
	else
		local tweenInfo = TweenInfo.new(5)
		TweenService:Create(v4, tweenInfo, { Cover = 0, Density = 0 }):Play()
	end

	SetPrecip()
end

local v8 = v5.CollisionMode.Function
v5:SetCollisionMode(v8, function(p): boolean
	return p.Transparency <= 0.97
end)

local v9 = v5.CollisionMode.Function
v6:SetCollisionMode(v9, function(p): boolean
	return p.Transparency <= 0.97
end)

local v10 = v5.CollisionMode.Function
v7:SetCollisionMode(v10, function(p): boolean
	return p.Transparency <= 0.97
end)

SetPrecip()

Precipitate()

Current.Weather.Changed:Connect(Precipitate)

game.Workspace.ChildAdded:Connect(function(child)
	if child.Name == "Lightning" and LocalPlayer.Character:FindFirstChild("Torso") then
		local v11

		if (LocalPlayer.Character.Torso.Position - child:WaitForChild("Lightning").Position).magnitude < 1000 then
			v11 = v[math.random(1, #v)]
		elseif (LocalPlayer.Character.Torso.Position - child:WaitForChild("Lightning").Position).magnitude < 3000 then
			v11 = v2[math.random(1, #v2)]
		else
			v11 = v3[math.random(1, #v3)]
		end

		local sound = Instance.new("Sound")
		sound.Parent = script
		sound.SoundId = "rbxassetid://" .. v11
		sound.Volume = 1
		sound.PlaybackSpeed = 1 + math.random(-2, 2) / 10
		sound:Play()
		wait(20)
		sound:remove()
	end
end)

game.Workspace.Terrain.ChildRemoved:Connect(function(child)
	if child == v4 then
		if LocalPlayer.Character.Humanoid.Health > 0 then
			repeat
				wait(1)
			until LocalPlayer.Character.Humanoid.Health < 0
		end

		v4 = Instance.new(v4)
		v4.Parent = workspace.Terrain

		SetPrecip()
		Precipitate()
	end
end)

SetPrecip()