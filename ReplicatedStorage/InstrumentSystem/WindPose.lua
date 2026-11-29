local ReplicatedStorage = game:GetService("ReplicatedStorage")
local configs = ReplicatedStorage:WaitForChild("InstrumentAudio"):WaitForChild("Configs")
local Configs = script.Parent:WaitForChild("Configs")
local WindPose = { SettleTime = 0.18 }
local v = {}
local v2 = { Up = true, ToBox = true, Playing = true }

function WindPose.GetConfig(childName)
	if type(childName) ~= "string" then
		return nil
	end

	if v[childName] ~= nil then
		return v[childName] or nil
	end

	local child = configs:FindFirstChild(childName)
	local v3 = Configs:FindFirstChild(childName)

	if child then
		if v3 then
			local module = require(child)

			if module.PlayType == "WindSustain" then
				v3 = require(v3)
			else
				v3 = false
			end
		end
	else
		v3 = child
	end

	v[childName] = v3 or false
	return v3 or nil
end

function WindPose.IsPlayingGrip(p, value): boolean
	if not p or type(value) ~= "string" or not v2[value] then
		return false
	end

	if not p.Grips or typeof(p.Grips[value]) ~= "CFrame" then
		return false
	end

	for _, v3 in p.Poses or {} do
		if v3.grip == value then
			return true
		end
	end

	return false
end

function WindPose.CanPlay(tool, p): boolean
	if not (tool and tool:IsA("Tool")) then
		return false
	end

	local config = WindPose.GetConfig(tool:GetAttribute("InstrumentId"))
	local parent = tool.Parent
	local humanoid = parent and parent:FindFirstChildOfClass("Humanoid")

	if
		not humanoid
		or humanoid.Health <= 0
		or (tool:GetAttribute("WindReady") ~= true or not WindPose.IsPlayingGrip(config, tool:GetAttribute("WindPose")))
	then
		return false
	end

	local windReadyAt = tool:GetAttribute("WindReadyAt")

	if
		type(windReadyAt) ~= "number"
		or windReadyAt ~= windReadyAt
		or windReadyAt <= 0
		or windReadyAt == 1e999
		or workspace:GetServerTimeNow() < windReadyAt
	then
		return false
	end

	if
		p
		and (tool:GetAttribute("WindLocalReady") ~= true or not WindPose.IsPlayingGrip(
			config,
			tool:GetAttribute("WindLocalPose")
		))
	then
		return false
	end

	return true
end

return WindPose