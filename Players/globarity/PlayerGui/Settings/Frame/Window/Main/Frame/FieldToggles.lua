local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local field = workspace:WaitForChild("Map"):WaitForChild("Field")
local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local color = Color3.fromRGB(245, 245, 245)
local color2 = Color3.fromRGB(150, 154, 152)

for _, child in script.Parent:WaitForChild("Options"):GetChildren() do
	local toggle = child:FindFirstChild("Toggle")

	if not toggle then
		continue
	end

	local child2 = field:FindFirstChild(child.Name:lower())
	local function show(p)
		local toggled = toggle:GetAttribute("Toggled") ~= false
		local v = {
			[child] = {
				BackgroundTransparency = toggled and 0.9 or 0.96
			},
			[child.Line] = {
				BackgroundTransparency = toggled and 0 or 0.7
			}
		}
		local label = child.Label
		local textColor = if toggled then color else color2
		v[label] = { TextColor3 = textColor }
		v[child.Check.Mark] = {
			ImageTransparency = toggled and 0 or 1
		}

		for instance, goal in v do
			if p then
				for k, v2 in goal do
					instance[k] = v2
				end
			else
				TweenService:Create(instance, tweenInfo, goal):Play()
			end
		end

		if child2 then
			local parent = if toggled then field else ReplicatedStorage
			child2.Parent = parent
		end
	end
	toggle.MouseEnter:Connect(function()
		TweenService:Create(child, tweenInfo, { BackgroundTransparency = 0.85 }):Play()
	end)
	toggle.MouseLeave:Connect(function()
		show(false)
	end)
	toggle.Activated:Connect(function()
		toggle:SetAttribute("Toggled", toggle:GetAttribute("Toggled") == false)
		show(false)
	end)
	show(true)
end