function SetLights(enabled, items, items2)
	for _, item in pairs(items) do
		for _, child in pairs(item:GetChildren()) do
			if child.Name ~= "Light" then
				continue
			end

			if child:FindFirstChild("PointLight") then
				child.PointLight.Enabled = enabled
			end

			if enabled == true then
				child.FakeLight.Material = Enum.Material.Neon
			else
				child.FakeLight.Material = Enum.Material.SmoothPlastic
			end
		end
	end

	for _, item in pairs(items2) do
		for _, child in pairs(item:GetChildren()) do
			if child.Name ~= "Sign" then
				continue
			end

			if child:FindFirstChild("Light1") then
				child.Light1.DL.Enabled = enabled
			end

			if child:FindFirstChild("Light2") then
				child.Light2.DL.Enabled = enabled
			end
		end
	end
end

return SetLights