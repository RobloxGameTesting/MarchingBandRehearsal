local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Sections = require(script.Parent:WaitForChild("Sections"))
local Tools = ReplicatedStorage:WaitForChild("Tools")

local v = {
	Brass = 1,
	Woodwind = 2,
	Battery = 3,
	Pit = 4,
	["Color Guard"] = 5,
	["Drum Major"] = 6
}
local EquipmentCatalog = {}

function EquipmentCatalog.GetFolderName(value)
	local section = Sections[value]

	if section and not section.IsEmpty then
		return (value:gsub(" ", ""))
	end

	return nil
end

function EquipmentCatalog.GetSections()
	local sections = {}

	for k in Sections do
		local folderName = EquipmentCatalog.GetFolderName(k)
		local folder = folderName and Tools:FindFirstChild(folderName)

		if not (folder and folder:IsA("Folder")) then
			continue
		end

		local tools = {}

		for _, tool in folder:GetChildren() do
			if tool:IsA("Tool") and tool.Archivable then
				table.insert(tools, tool)
			end
		end

		if not (#tools > 0) then
			continue
		end

		table.sort(tools, function(a, b): boolean
			return a.Name < b.Name
		end)
		table.insert(sections, { Name = k, Instruments = tools })
	end

	table.sort(sections, function(a, b): boolean
		local v2 = v[a.Name] or 1e999
		local v3 = v[b.Name] or 1e999

		if v2 == v3 then
			return a.Name < b.Name
		end

		return v2 < v3
	end)

	return sections
end

return EquipmentCatalog