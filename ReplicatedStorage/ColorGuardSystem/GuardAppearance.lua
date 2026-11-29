local Config = require(script.Parent:WaitForChild("Config"))
local GuardAppearance = {}
local v = {
	Flag = {
		Id = "Flag",
		DisplayName = "Flag",
		Regions = {
			{ Id = "Silk", Name = "Silk" },
			{ Id = "Pole", Name = "Pole" },
			{ Id = "Tape", Name = "Tape" }
		}
	},
	Rifle = {
		Id = "Rifle",
		DisplayName = "Rifle",
		Regions = {
			{ Id = "Body", Name = "Body" },
			{ Id = "Trim", Name = "Trim" },
			{ Id = "Tape", Name = "Tape" }
		}
	},
	Saber = {
		Id = "Saber",
		DisplayName = "Saber",
		Regions = {
			{ Id = "Finish", Name = "Blade tape" }
		}
	}
}

function GuardAppearance.GetDefinition(p)
	local v2 = Config.Get(p)
	return v2 and v[v2.Type] or nil
end

function GuardAppearance.GetPlayerTarget(player)
	if not player.Character then
		return nil
	end

	for _, child in player.Character:GetChildren() do
		if GuardAppearance.GetDefinition(child) then
			return child
		end
	end

	return nil
end

function GuardAppearance.ValidRegion(p, value): boolean
	if not p or type(value) ~= "string" then
		return false
	end

	for _, region in p.Regions do
		if region.Id == value then
			return true
		end
	end

	return false
end

function GuardAppearance.ValidColor(data): boolean
	if typeof(data) ~= "Color3" then
		return false
	end

	for _, v2 in { data.R, data.G, data.B } do
		if v2 ~= v2 or v2 < 0 or v2 > 1 then
			return false
		end
	end

	return true
end

local function regionFor(part, definition)
	if part.Transparency >= 1 or part.Name == "Handle" then
		return nil
	end

	local guardColorRegion = part:GetAttribute("GuardColorRegion")

	if GuardAppearance.ValidRegion(definition, guardColorRegion) then
		return guardColorRegion
	end

	if definition.Id == "Flag" then
		if part.Name == "Silk" or part.Name == "SilkSleeve" then
			return "Silk"
		end

		if part.Name == "AluminumPole" then
			return "Pole"
		end

		if part.Name == "GripTape" then
			return "Tape"
		end
	elseif definition.Id == "Rifle" then
		if part:IsA("UnionOperation") then
			return "Body"
		end

		if part.Name == "Part" then
			if part.Color.R < 0.2 and part.Color.G < 0.2 and part.Color.B < 0.2 then
				return "Trim"
			end

			return "Body"
		end
	elseif definition.Id == "Saber" and part.Name == "P-saebr" then
		return "Finish"
	end

	return nil
end

function GuardAppearance.Prepare(folder)
	local definition = GuardAppearance.GetDefinition(folder)

	if not definition then
		return nil
	end

	if folder:GetAttribute("GuardAppearancePrepared") then
		return definition
	end

	for _, part in folder:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		local v2 = regionFor(part, definition)

		if not v2 then
			continue
		end

		part:SetAttribute("GuardColorRegion", v2)
		part:SetAttribute("GuardDefaultColor", part.Color)

		if part:IsA("UnionOperation") then
			part:SetAttribute("GuardDefaultUsePartColor", part.UsePartColor)
		end

		for _, surfaceAppearance in part:GetChildren() do
			if surfaceAppearance:IsA("SurfaceAppearance") then
				surfaceAppearance:SetAttribute("GuardDefaultSurfaceColor", surfaceAppearance.Color)
			end
		end
	end

	folder:SetAttribute("GuardAppearancePrepared", true)
	return definition
end

function GuardAppearance.GetColor(folder, p, p2)
	if not p2 then
		local attribute = folder:GetAttribute("GuardColor" .. p)

		if GuardAppearance.ValidColor(attribute) then
			return attribute
		end
	end

	local definition = GuardAppearance.GetDefinition(folder)

	if definition then
		for _, part in folder:GetDescendants() do
			if part:IsA("BasePart") and (part:GetAttribute("GuardColorRegion") or regionFor(part, definition)) == p then
				return part:GetAttribute("GuardDefaultColor") or part.Color
			end
		end
	end

	return Color3.new(1, 1, 1)
end

function GuardAppearance.Apply(folder, p, p2)
	local definition = GuardAppearance.GetDefinition(folder)

	if not GuardAppearance.ValidRegion(definition, p) or p2 ~= nil and not GuardAppearance.ValidColor(p2) then
		return false
	end

	GuardAppearance.Prepare(folder)
	local flag = false

	for _, part in folder:GetDescendants() do
		if not (part:IsA("BasePart") and part:GetAttribute("GuardColorRegion") == p) then
			continue
		end

		part.Color = p2 or part:GetAttribute("GuardDefaultColor")

		if part:IsA("UnionOperation") then
			part.UsePartColor = p2 and true or part:GetAttribute("GuardDefaultUsePartColor")
		end

		for _, surfaceAppearance in part:GetChildren() do
			if surfaceAppearance:IsA("SurfaceAppearance") then
				surfaceAppearance.Color = p2 or surfaceAppearance:GetAttribute("GuardDefaultSurfaceColor")
			end
		end

		flag = true
	end

	if flag then
		folder:SetAttribute("GuardColor" .. p, p2)
	end

	return flag
end

return GuardAppearance