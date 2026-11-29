local Players = game:GetService("Players")

local function muteFootsteps(child)
	if child.Name ~= "Running" or not (child:IsA("Sound") or child:IsA("AudioPlayer")) then
		return
	end

	child.Volume = 0

	child:GetPropertyChangedSignal("Volume"):Connect(function()
		if child.Volume ~= 0 then
			child.Volume = 0
		end
	end)
end

local function watchRoot(part)
	if part.Name ~= "HumanoidRootPart" or not part:IsA("BasePart") then
		return
	end

	part.ChildAdded:Connect(muteFootsteps)

	for _, child in part:GetChildren() do
		muteFootsteps(child)
	end
end

local function watchCharacter(character) -- 1 equivalent call inferred from this helper
	character.ChildAdded:Connect(watchRoot)
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

	if humanoidRootPart then
		watchRoot(humanoidRootPart)
	end
end

local function watchPlayer(player) -- 1 equivalent call inferred from this helper
	player.CharacterAdded:Connect(watchCharacter)

	if player.Character then
		watchCharacter(player.Character) -- inferred equivalent call
	end
end

Players.PlayerAdded:Connect(watchPlayer)

for _, v in Players:GetPlayers() do
	watchPlayer(v) -- inferred equivalent call
end