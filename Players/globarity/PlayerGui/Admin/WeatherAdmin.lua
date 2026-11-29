local v = game.ReplicatedStorage.WeatherFunction:InvokeServer()

if v == false or not v then
	script.Parent:Destroy()
	return
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RbxGui = require(ReplicatedStorage:WaitForChild("LoadLibrary"):WaitForChild("RbxGui"))

local Frame = script.Parent.Frame
local v2 = "Sunny"
local weatherDropDownLower, _ = RbxGui.CreateDropDownMenu({
	"Auto",
	"Sunny",
	"Partly Cloudy",
	"Mostly Cloudy",
	"Cloudy",
	"Drizzle",
	"Freezing Drizzle",
	"Flurries",
	"Showers",
	"Rain / Snow Showers",
	"Snow Showers",
	"Rain",
	"Rain / Snow",
	"Snow",
	"Heavy Rain",
	"Heavy Rain / Snow",
	"Heavy Snow",
	"Thunderstorms",
	"Strong Thunderstorms"
}, function(p)
	v2 = p
end)
weatherDropDownLower.Name = "WeatherDropDownLower"
weatherDropDownLower.Position = UDim2.new(0, 12, 0, 48)
weatherDropDownLower.Size = UDim2.new(0, 240, 0, 36)
weatherDropDownLower.Parent = Frame
weatherDropDownLower.Visible = true

Frame.SetWeather.MouseButton1Click:connect(function()
	game.ReplicatedStorage.WeatherResources.Settings.AdminEvent:FireServer("Weather", v2)
end)

Frame.SetTime.MouseButton1Click:connect(function()
	game.ReplicatedStorage.WeatherResources.Settings.AdminEvent:FireServer("Time", Frame.Time.Text)
end)

Frame.Back.MouseButton1Click:connect(function()
	Frame.Visible = false
end)

repeat
	wait()
until game.Players.LocalPlayer ~= nil

game.Players.LocalPlayer:GetMouse().KeyDown:connect(function(p)
	if p == game.ReplicatedStorage.WeatherResources.Settings.AdminHotKey.Value then
		Frame.Visible = true
	end
end)