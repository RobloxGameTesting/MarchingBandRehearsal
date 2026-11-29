local Skins = script.Parent:WaitForChild("Skins")
local definitions = {}

local function add(family, items, region, p)
	for _, childName in items do
		local child = Skins:FindFirstChild(childName)
		local module = child and require(child)
		local hasMetalPresets

		if module == nil or module.Variants.Brass == nil then
			hasMetalPresets = false
		else
			hasMetalPresets = module.Variants.Silver ~= nil
		end

		local default = not hasMetalPresets and "Default" or module.Default
		local defaultColor

		if hasMetalPresets then
			defaultColor = module.Variants[default].Tints[module.DefaultGroup or "BrassMetal"]
		else
			defaultColor = Color3.fromHex(p)
		end

		definitions[childName] = {
			Id = childName,
			Family = family,
			Region = region,
			Skin = module,
			HasMetalPresets = hasMetalPresets,
			Default = default,
			DefaultColor = defaultColor,
			DisplayName = childName:gsub("(%l)(%u)", "%1 %2"):gsub("(%a)(%d)", "%1 %2")
		}
	end
end

add("Brass", {
	"Baritone",
	"BassTrombone",
	"Contra",
	"Cornet",
	"FrenchHorn",
	"F-Trombone",
	"Mellophone",
	"Sousaphone",
	"Trombone",
	"Trumpet",
	"Tuba",
	"ConcertEuphonium"
}, "body", "efcb75")

add(
	"Woodwind",
	{
		"AltoSaxophone",
		"BaritoneSaxophone",
		"Flute",
		"PiccoloFlute",
		"SopranoSaxophone",
		"TenorSaxophone"
	},
	"body",
	"d6b167"
)
add("Woodwind", { "Clarinet", "BassClarinet" }, "body", "111111")
add("Woodwind", { "Oboe" }, "body", "1b2a35")
add("Woodwind", { "Bassoon" }, "body", "3e211e")
add("Battery", { "SnareDrum" }, "shell", "2b2b2b")
add("Battery", { "TenorDrums" }, "shells", "222020")
add("Battery", { "BassDrum1", "BassDrum2", "BassDrum3", "BassDrum4", "BassDrum5" }, "shell", "0f0f0f")
add("Battery", { "MarchingCymbals" }, "cymbals", "c6a252")
add("Pit", { "Marimba" }, "bars / keys", "673e2c")
add("Pit", { "Xylophone" }, "bars / keys", "9e6043")
add("Pit", { "Vibraphone" }, "bars / keys", "d9d9d9")
add("Pit", { "Glockenspiel" }, "bars / keys", "cacbd1")
local InstrumentColors = {}

for k, v in definitions do
	if not (v.Family == "Battery" and k ~= "MarchingCymbals") then
		continue
	end

	local v2 = k == "SnareDrum"
	local v3 = k == "TenorDrums"
	v.Regions = {
		{ Id = "Main", Name = "Shell", DefaultColor = v.DefaultColor },
		{
			Id = "Rims",
			Name = "Rims",
			DefaultColor = Color3.fromHex(v3 and "1b2a35" or v2 and "222020" or "0f0f0f")
		},
		{
			Id = "Heads",
			Name = "Heads",
			DefaultColor = Color3.fromHex(v3 and "4c4c4c" or v2 and "f8f8f8" or "000000")
		},
		{
			Id = "Lugs",
			Name = "Lugs",
			DefaultColor = Color3.fromHex(v3 and "1b2a35" or v2 and "a19f9f" or "000000")
		}
	}
end

InstrumentColors.Definitions = definitions
function InstrumentColors.GetDefinition(value)
	if type(value) == "string" then
		return definitions[value]
	end

	return nil
end

function InstrumentColors.GetRegion(p, p2)
	for _, v in p.Regions or {} do
		if v.Id == p2 then
			return v
		end
	end

	return nil
end

function InstrumentColors.ColorAttribute(p)
	if p and p ~= "Main" then
		return "DrumColor" .. p
	end

	return "CustomColor"
end

function InstrumentColors.GetPresetColor(p, p2)
	local v = p.Skin and p.Skin.Variants[p2]

	if v then
		return v.Tints[p.Skin.DefaultGroup or "BrassMetal"]
	end

	return p.DefaultColor
end

function InstrumentColors.ValidColor(data): boolean
	if typeof(data) ~= "Color3" then
		return false
	end

	for _, v in { data.R, data.G, data.B } do
		if v ~= v or v < 0 or v > 1 then
			return false
		end
	end

	return true
end

function InstrumentColors.GetPlayerTarget(player)
	if player.Character then
		for _, tool in player.Character:GetChildren() do
			if tool:IsA("Tool") then
				if InstrumentColors.GetDefinition(tool:GetAttribute("InstrumentId")) then
					return tool
				end

				return nil
			end
		end
	end

	for _, model in workspace:GetChildren() do
		if not (model:IsA("Model") and model:GetAttribute("OwnerUserId") == player.UserId) then
			continue
		end

		local definition = InstrumentColors.GetDefinition(model:GetAttribute("InstrumentId"))

		if definition and definition.Family == "Pit" then
			return model
		end
	end

	return nil
end

local function regionFor(part, data): nil | string
	if
		data.Id == "TenorDrums"
		and part:IsA("Part")
		and part.Shape == Enum.PartType.Cylinder
		and part.Transparency == 1
		and part:FindFirstChildWhichIsA("Decal")
	then
		return "Heads"
	end

	if part.Transparency >= 1 or part.Name == "Handle" or part.Name == "PickupHandle" or part.Name == "PlayPoint" then
		return nil
	end

	if data.HasMetalPresets then
		if not part:HasTag("InstrumentMetal") then
			return nil
		end

		if part:GetAttribute("MetalGroup") == "SilverAccent" then
			return "Accent"
		end

		return "Main"
	else
		local id = data.Id
		local lower = part.Color:ToHex():lower()

		if data.Family == "Pit" then
			if id == "Marimba" then
				if lower == "673e2c" and part.Material == Enum.Material.Wood then
					return "Main"
				end

				return nil
			elseif id == "Xylophone" then
				if lower == "9e6043" and part.Material == Enum.Material.Wood then
					return "Main"
				end

				return nil
			elseif id == "Vibraphone" then
				if lower == "d9d9d9" and part.Material == Enum.Material.Metal then
					return "Main"
				end

				return nil
			elseif id == "Glockenspiel" then
				if lower == "cacbd1" and part:IsA("UnionOperation") then
					return "Main"
				end

				return nil
			end
		elseif id == "BassTrombone" then
			local flag = false

			for _, decal in part:GetChildren() do
				if not (decal:IsA("Decal") and decal.Transparency < 1) then
					continue
				end

				local lower2 = decal.Color3:ToHex():lower()

				if lower2 == "e6c171" or lower2 == "dcb86b" or lower2 == "e9b28d" then
					return "Main"
				end

				flag = true
			end

			if flag then
				return nil
			end

			if
				part.Name == "TriggerPart"
				and part.Material == Enum.Material.Foil
				and (lower == "a7a091" or lower == "cabfa3")
				or (lower == "efcb75" or lower == "ffd67d")
			then
				return "Main"
			end

			return nil
		elseif id == "Bassoon" then
			if part.Name == "Joint 1" or part.Name == "Joint 2" or part.Name == "Boot joint" then
				return "Main"
			end

			return nil
		elseif id == "BassClarinet" then
			if part.Name == "Bass_Clarinet_31" then
				return "Main"
			end

			return nil
		elseif id == "Oboe" then
			if part.Name == "Oboe_Base" then
				return "Main"
			end

			return nil
		elseif id == "Clarinet" then
			if part:IsA("UnionOperation") and part.Size.Magnitude > 2 or part:IsA("MeshPart") and lower == "111111" then
				return "Main"
			end

			return nil
		elseif id == "MarchingCymbals" then
			if part.Name == "LeftCymbal" or part.Name == "RightCymbal" then
				return "Main"
			end

			return nil
		elseif id == "SnareDrum" then
			if part:IsA("UnionOperation") then
				if lower == "2b2b2b" and part.Size.X > 1 then
					return "Main"
				end

				if lower == "222020" then
					return "Rims"
				end
			elseif part:IsA("Part") then
				if part.Shape == Enum.PartType.Cylinder and (lower == "f8f8f8" or lower == "4c4c4c") then
					return "Heads"
				end

				if lower == "a19f9f" and part.Material == Enum.Material.Metal then
					return "Lugs"
				end
			end
		elseif id == "TenorDrums" then
			if part:HasTag("TenorDrumLug") then
				return "Lugs"
			end

			if part:IsA("UnionOperation") and lower == "222020" then
				return "Main"
			end

			if
				part:IsA("UnionOperation")
				and lower == "1b2a35"
				and part.Material == Enum.Material.Glass
				and part.Size.Y > 0.5
			then
				return "Rims"
			end
		elseif id:match("^BassDrum") then
			if part:IsA("UnionOperation") and lower == "0f0f0f" then
				return "Main"
			end

			if part:IsA("Part") and lower == "000000" and part.Material == Enum.Material.Metal then
				if part.Shape == Enum.PartType.Cylinder and part.Size.Y > part.Size.X then
					return "Heads"
				end

				return "Lugs"
			end
		end

		return nil
	end
end

local function save(instance, attributeName, p) -- 15 equivalent calls inferred from this helper
	if instance:GetAttribute(attributeName) == nil then
		instance:SetAttribute(attributeName, p)
	end
end

function InstrumentColors.Prepare(folder, p)
	local definition = InstrumentColors.GetDefinition(p)

	if not definition then
		return 0
	end

	if
		folder:GetAttribute("InstrumentColorsPrepared")
		and (not definition.Regions or folder:GetAttribute("DrumRegionsPrepared") == 2)
	then
		return folder:GetAttribute("InstrumentColorPartCount") or 0
	end

	local count = 0

	for _, part in folder:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		local instrumentColorRegion = part:GetAttribute("InstrumentColorRegion") or regionFor(part, definition)

		if p == "TenorDrums" and instrumentColorRegion == "Lugs" and not part:HasTag("TenorDrumLug") then
			part.Color = part:GetAttribute("ColorDefault") or part.Color
			part:SetAttribute("InstrumentColorRegion", nil)
		elseif instrumentColorRegion then
			part:SetAttribute("InstrumentColorRegion", instrumentColorRegion)
			save(part, "ColorDefault", part.Color) -- inferred equivalent call

			if instrumentColorRegion == "Heads" and p == "TenorDrums" then
				save(part, "DrumHeadSize", part.Size) -- inferred equivalent call
			end

			if instrumentColorRegion == "Heads" and p == "SnareDrum" then
				local decal = part:FindFirstChildWhichIsA("Decal")

				if decal and decal.Face == Enum.NormalId.Right then
					save(part, "SnareHeadTransparency", part.Transparency) -- inferred equivalent call
					save(part, "ColorDefaultMaterial", part.Material.Name) -- inferred equivalent call
					save(decal, "ColorDefaultTransparency", decal.Transparency) -- inferred equivalent call
				end
			end

			if definition.Regions and instrumentColorRegion ~= "Main" then
				if part:IsA("UnionOperation") then
					save(part, "ColorDefaultUsePartColor", part.UsePartColor) -- inferred equivalent call
				end
			else
				save(part, "ColorDefaultMaterial", part.Material.Name) -- inferred equivalent call
				save(part, "ColorDefaultMaterialVariant", part.MaterialVariant) -- inferred equivalent call

				if part:IsA("UnionOperation") then
					save(part, "ColorDefaultUsePartColor", part.UsePartColor) -- inferred equivalent call
				end

				if part:IsA("MeshPart") then
					save(part, "ColorDefaultTexture", part.TextureID) -- inferred equivalent call
				end

				for _, descendant in part:GetDescendants() do
					if descendant:FindFirstAncestorWhichIsA("BasePart") ~= part then
						continue
					end

					if descendant:IsA("Decal") then
						save(descendant, "ColorDefault", descendant.Color3) -- inferred equivalent call
					elseif descendant:IsA("SpecialMesh") then
						save(descendant, "ColorDefaultTexture", descendant.TextureId) -- inferred equivalent call
						save(descendant, "ColorDefaultVertex", descendant.VertexColor) -- inferred equivalent call
					elseif descendant:IsA("SurfaceAppearance") then
						save(descendant, "ColorDefault", descendant.Color) -- inferred equivalent call
					end
				end

				if instrumentColorRegion == "Main" then
					count += 1
				end
			end
		end
	end

	folder:SetAttribute("InstrumentColorPartCount", count)

	if definition.Regions then
		folder:SetAttribute("DrumRegionsPrepared", 2)
	end

	folder:SetAttribute("InstrumentColorsPrepared", true)
	return count
end

local function restore(part)
	part.Color = part:GetAttribute("ColorDefault")
	part.Material = Enum.Material[part:GetAttribute("ColorDefaultMaterial")]
	part.MaterialVariant = part:GetAttribute("ColorDefaultMaterialVariant") or ""

	if part:IsA("UnionOperation") then
		part.UsePartColor = part:GetAttribute("ColorDefaultUsePartColor")
	end

	if part:IsA("MeshPart") then
		part.TextureID = part:GetAttribute("ColorDefaultTexture")
	end

	for _, descendant in part:GetDescendants() do
		if descendant:FindFirstAncestorWhichIsA("BasePart") ~= part then
			continue
		end

		local colorDefault = descendant:GetAttribute("ColorDefault")

		if descendant:IsA("Decal") and colorDefault then
			descendant.Color3 = colorDefault
		elseif descendant:IsA("SpecialMesh") and descendant:GetAttribute("ColorDefaultTexture") ~= nil then
			descendant.TextureId = descendant:GetAttribute("ColorDefaultTexture")
			descendant.VertexColor = descendant:GetAttribute("ColorDefaultVertex")
		elseif descendant:IsA("SurfaceAppearance") and colorDefault then
			descendant.Color = colorDefault
		end
	end
end

local function tint(folder, color, p, p2)
	local v = false

	for _, descendant in folder:GetDescendants() do
		if descendant:FindFirstAncestorWhichIsA("BasePart") ~= folder then
			continue
		end

		if descendant:IsA("Decal") then
			descendant.Color3 = color
			v = true
		elseif p and descendant:IsA("SpecialMesh") then
			descendant.TextureId = ""
			descendant.VertexColor = Vector3.new(1, 1, 1)
		elseif p and descendant:IsA("SurfaceAppearance") then
			descendant.Color = color
		end
	end

	if p or not v then
		folder.Color = color

		if folder:IsA("UnionOperation") then
			folder.UsePartColor = true
		end

		if p2 then
			folder.Material = Enum.Material.Metal
		end
	end

	if p then
		folder.MaterialVariant = ""

		if folder:IsA("MeshPart") then
			folder.TextureID = ""
		end
	end
end

local v = nil
local function applyBassRims(part, color): boolean
	if color and not v then
		for _, part2 in game.ReplicatedStorage.Tools.Battery.TenorDrums:GetDescendants() do
			if part2:IsA("UnionOperation") and regionFor(part2, definitions.TenorDrums) == "Rims" then
				v = part2
				break
			end
		end

		if not v then
			return false
		end
	end

	for _, v2 in { -1, 1 } do
		local name = v2 == -1 and "CustomRimLeft" or "CustomRimRight"
		local v3 = part:FindFirstChild(name)

		if color then
			if not v3 then
				v3 = v:Clone()
				v3:ClearAllChildren()

				for k in v3:GetAttributes() do
					v3:SetAttribute(k, nil)
				end

				v3.Name = name
				v3.Anchored = false
				v3.Massless = true
				v3.CanCollide = false
				v3.CanTouch = false
				v3.CanQuery = false
				v3.Material = part.Material
				v3.MaterialVariant = ""
				v3.UsePartColor = true
				local v4 = part.Size.X * 0.04
				v3.Size = Vector3.new(v4, part.Size.Y * 1.005, part.Size.Z * 1.005)
				v3.CFrame = part.CFrame * CFrame.new(v2 * ((part.Size.X - v4) / 2 + 0.003), 0, 0)
				local weldConstraint = Instance.new("WeldConstraint")
				weldConstraint.Part0 = part
				weldConstraint.Part1 = v3
				weldConstraint.Parent = v3
				v3.Parent = part
			end

			v3.Color = color
		elseif v3 then
			v3:Destroy()
		end
	end

	return true
end

local function applyDrumPart(part, p)
	part.Color = p or part:GetAttribute("ColorDefault")

	if part:IsA("UnionOperation") then
		part.UsePartColor = p ~= nil or part:GetAttribute("ColorDefaultUsePartColor")
	end

	local snareHeadTransparency = part:GetAttribute("SnareHeadTransparency")

	if snareHeadTransparency ~= nil then
		save(part, "SnareHeadReflectance", part.Reflectance) -- inferred equivalent call
		part.Reflectance = p and 0 or part:GetAttribute("SnareHeadReflectance")
		part.Transparency = p and 0 or snareHeadTransparency
		local material

		if p then
			material = Enum.Material.SmoothPlastic
		else
			material = Enum.Material[part:GetAttribute("ColorDefaultMaterial")]
		end

		part.Material = material
		local decal = part:FindFirstChildWhichIsA("Decal")

		if decal then
			decal.Transparency = p and 1 or decal:GetAttribute("ColorDefaultTransparency")
		end
	end

	local size = part:GetAttribute("DrumHeadSize")

	if size then
		if p then
			size = Vector3.new(size.X, size.Y * 0.89, size.Z * 0.89)
		end

		part.Size = size
		part.Transparency = p and 0 or 1
	end
end

function InstrumentColors.Apply(folder, value, skinId, color, value2): boolean
	local definition = InstrumentColors.GetDefinition(value)

	if not definition or value2 ~= nil and not InstrumentColors.GetRegion(definition, value2) then
		return false
	end

	if skinId == "Default" then
		skinId = definition.Default
	end

	local v2 = definition.Skin and definition.Skin.Variants[skinId]

	if skinId == "Custom" then
		if not InstrumentColors.ValidColor(color) then
			return false
		end
	elseif skinId ~= "Default" and not v2 then
		return false
	end

	if InstrumentColors.Prepare(folder, value) == 0 then
		return false
	end

	local v3 = definition.Regions and (value2 or "Main")
	local v4

	if skinId == "Custom" then
		v4 = color
	end

	for _, part in folder:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		local instrumentColorRegion = part:GetAttribute("InstrumentColorRegion")

		if not instrumentColorRegion then
			continue
		end

		if v3 then
			if
				v3 == "Rims"
				and instrumentColorRegion == "Main"
				and value:match("^BassDrum")
				and not applyBassRims(part, v4)
			then
				return false
			end

			if instrumentColorRegion ~= v3 then
				continue
			end

			if instrumentColorRegion ~= "Main" then
				applyDrumPart(part, v4)
				continue
			end
		end

		restore(part)

		if skinId == "Custom" and instrumentColorRegion == "Main" then
			tint(part, color, true, definition.HasMetalPresets or value == "MarchingCymbals")
		else
			local v5 = v2 or definition.Skin and definition.Skin.Variants[definition.Default]
			local metalGroup = part:GetAttribute("MetalGroup")
				or definition.Skin and definition.Skin.DefaultGroup
				or "BrassMetal"
			local color2 = v5 and v5.Tints[metalGroup]

			if color2 then
				tint(part, color2, instrumentColorRegion == "Main" and skinId ~= definition.Default, true)
			end
		end
	end

	folder:SetAttribute(InstrumentColors.ColorAttribute(v3), v4)

	if not v3 or v3 == "Main" then
		folder:SetAttribute("SkinId", skinId)
	end

	return true
end

return InstrumentColors