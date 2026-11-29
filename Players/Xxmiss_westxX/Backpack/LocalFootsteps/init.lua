local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local localFootstepSounds = script:WaitForChild("FootstepSounds")
localFootstepSounds.Name = "_LocalFootstepSounds"
localFootstepSounds.Parent = SoundService

local leafyGrass = localFootstepSounds:FindFirstChild("Leafygrass")

if leafyGrass then
	leafyGrass.Name = "LeafyGrass"
end

local v = nil
local connections = {}
local flag = false

local function stopSound() -- 5 equivalent calls inferred from this helper
	if v then
		v:Stop()
	end

	v = nil
end

local function cleanup()
	if flag then
		return
	end

	flag = true
	stopSound() -- inferred equivalent call

	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end

	table.clear(connections)
	localFootstepSounds:Destroy()
end

table.insert(connections, RunService.Heartbeat:Connect(function()
	if humanoid.Health <= 0 or not character.Parent then
		stopSound() -- inferred equivalent call
	else
		local rootPart = humanoid.RootPart
		local v2 = rootPart
			and Vector3.new(rootPart.AssemblyLinearVelocity.X, 0, rootPart.AssemblyLinearVelocity.Z).Magnitude > 0.5
		local floorMaterial = humanoid.FloorMaterial

		if v2 and floorMaterial ~= Enum.Material.Air then
			local sound = localFootstepSounds:FindFirstChild(floorMaterial.Name)
				or localFootstepSounds:FindFirstChild("Plastic")

			if sound and sound:IsA("Sound") then
				if sound ~= v then
					stopSound() -- inferred equivalent call
					v = sound
					v:Play()
				end

				v.PlaybackSpeed = math.max(humanoid.WalkSpeed / 12, 0.1)
			else
				stopSound() -- inferred equivalent call
			end
		else
			stopSound() -- inferred equivalent call
		end
	end
end))

table.insert(connections, LocalPlayer.CharacterRemoving:Connect(function(character2)
	if character2 == character then
		cleanup()
	end
end))
table.insert(connections, script.Destroying:Connect(cleanup))