local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerPreferences = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("PlayerPreferences"))
local SoundPool = {}
SoundPool.__index = SoundPool
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")
local BatterySampleStarts = require(script.Parent:WaitForChild("BatterySampleStarts"))
local InstrumentSampleStarts = require(script.Parent:WaitForChild("InstrumentSampleStarts"))
local Drums = require(script.Parent.Parent:WaitForChild("SoundLibrary"):WaitForChild("Drums"))

local tweenInfo = TweenInfo.new(0.43, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.42)
local buzzSet = {}

for _, buzz in pairs(Drums.TenorDrums.Buzzes) do
	buzzSet[buzz] = true
end

local v = {}
local function cancelFade(p) -- 4 equivalent calls inferred from this helper
	local v2 = v[p]

	if v2 then
		v[p] = nil
		v2:Cancel()
		v2:Destroy()
	end
end

task.defer(function()
	local batteryAudioCache = Instance.new("Folder")
	batteryAudioCache.Name = "BatteryAudioCache"
	batteryAudioCache.Parent = game:GetService("SoundService")
	local v2 = {}

	for k in pairs(BatterySampleStarts) do
		local sound = Instance.new("Sound")
		sound.SoundId = k
		sound.Volume = 0
		sound.Parent = batteryAudioCache
		v2[#v2 + 1] = sound
	end

	local success, result = pcall(function()
		ContentProvider:PreloadAsync(v2)
	end)

	if not success then
		warn("[Battery audio] Preload failed:", result)
	end
end)

local set = {}
local frontEnsembleAudioCache = nil
function SoundPool.PreloadPitchedSet(p, list)
	if set[p] then
		return
	end

	set[p] = true
	task.defer(function()
		if not frontEnsembleAudioCache then
			frontEnsembleAudioCache = Instance.new("Folder")
			frontEnsembleAudioCache.Name = "FrontEnsembleAudioCache"
			frontEnsembleAudioCache.Parent = game:GetService("SoundService")
		end

		local v2 = {}

		for _, item in ipairs(list) do
			local soundId = p[item.NoteId]

			if not soundId then
				continue
			end

			local sound = Instance.new("Sound")
			sound.SoundId = soundId
			sound.Volume = 0
			sound.Parent = frontEnsembleAudioCache
			table.insert(v2, sound)
		end

		local success, result = pcall(function()
			ContentProvider:PreloadAsync(v2)
		end)

		if not success then
			warn("[Pit audio] Preload failed:", result)
		end
	end)
end

local InverseTapered = Enum.RollOffMode.InverseTapered

function SoundPool.new()
	return (setmetatable({ pools = {} }, SoundPool))
end

local function makeSound(parent, soundId: string) -- 2 equivalent calls inferred from this helper
	local sound = Instance.new("Sound")
	sound.SoundGroup = PlayerPreferences.SoundGroup("Instruments")
	sound.SoundId = soundId
	sound.Volume = 10
	sound.RollOffMode = InverseTapered
	sound.RollOffMaxDistance = 250
	sound.EmitterSize = 25
	sound.PlaybackSpeed = 1
	sound.Parent = parent
	return sound
end

function SoundPool:Prepare(p: string, parent, soundId: string, value: number?, p2: number?)
	local v2 = value or 8

	local v3 = self.pools[p]

	if v3 and v3.parent ~= parent then
		self:Remove(p)
		v3 = nil
	end

	if v3 then
		return v3
	end

	v3 = {
		idx = 1,
		sounds = {},
		parent = parent,
		maxSize = math.max(v2, p2 or v2),
		sequence = 0,
		lastUsed = {}
	}

	self.pools[p] = v3

	for _ = 1, v2 do
		local sounds = v3.sounds
		table.insert(sounds, makeSound(parent, soundId)) -- inferred equivalent call
	end

	return v3
end

function SoundPool:Get(p: string, parent, soundId: string, p2: number?, p3: number?)
	local v2 = self:Prepare(p, parent, soundId, p2, p3)
	local count = #v2.sounds
	local v3 = nil
	local v4 = nil

	for i = 0, count - 1 do
		local v5 = (v2.idx + i - 1) % count + 1
		local v6 = v2.sounds[v5]

		if v6.Parent ~= parent then
			cancelFade(v6) -- inferred equivalent call
			v6:Destroy()
			v6 = Instance.new("Sound")
			v6.SoundGroup = PlayerPreferences.SoundGroup("Instruments")
			v6.SoundId = soundId
			v6.Volume = 10
			v6.RollOffMode = InverseTapered
			v6.RollOffMaxDistance = 250
			v6.EmitterSize = 25
			v6.PlaybackSpeed = 1
			v6.Parent = parent

			v2.sounds[v5] = v6
			v2.lastUsed[v5] = nil
		end

		if v6.Playing then
			if not v4 or (v2.lastUsed[v5] or 0) < (v2.lastUsed[v4] or 0) then
				v4 = v5
			end
		else
			v3 = v5
			break
		end
	end

	if not v3 then
		if count < v2.maxSize then
			v3 = count + 1
			local sounds = v2.sounds
			sounds[v3] = makeSound(parent, soundId) -- inferred equivalent call
		else
			v3 = v4
		end
	end

	local sound = v2.sounds[v3]
	v2.idx = v3 % #v2.sounds + 1
	v2.sequence += 1
	v2.lastUsed[v3] = v2.sequence
	cancelFade(sound) -- inferred equivalent call

	if sound.Playing then
		sound:Stop()
	end

	if sound.SoundId ~= soundId then
		sound.SoundId = soundId
	end

	return sound
end

local function fadeOut(instance, tweenInfo2)
	local tween = TweenService:Create(instance, tweenInfo2, { Volume = 0 })
	v[instance] = tween
	tween.Completed:Once(function()
		if v[instance] ~= tween then
			return
		end

		v[instance] = nil

		if instance.Parent then
			instance:Stop()
		end

		tween:Destroy()
	end)
	tween:Play()
end

local function dampVibraphone(p, p2, p3)
	cancelFade(p) -- inferred equivalent call

	if p2 >= 1 then
		return
	end

	local v2 = math.min(12, 0.14 / (1 - p2) ^ 2)
	fadeOut(p, TweenInfo.new(v2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, p3))
end

function SoundPool.SetPedalDepth(_, instance, p)
	for _, sound in instance:GetChildren() do
		if sound:IsA("Sound") and sound.Playing then
			dampVibraphone(sound, p, 0)
		end
	end
end

function SoundPool:Play(p: string, p2, p3: string, value: number?, p4: number?, p5: number?, value2: number?, p6: number?)
	local v2 = self:Get(p, p2, p3, p4, p5)
	v2.Volume = value2 or 10
	v2.PlaybackSpeed = value or 1
	v2.TimePosition = BatterySampleStarts[p3] or InstrumentSampleStarts[p3] or 0
	v2:Play()

	if p6 ~= nil then
		dampVibraphone(v2, p6, 0.018)
	elseif buzzSet[p3] then
		fadeOut(v2, tweenInfo)
	end
end

local function destroyEntry(pool)
	if not pool then
		return
	end

	for _, sound in ipairs(pool.sounds) do
		cancelFade(sound) -- inferred equivalent call
		sound:Destroy()
	end

	table.clear(pool.sounds)
end

function SoundPool:Remove(p: string)
	local pool = self.pools[p]

	if not pool then
		return
	end

	destroyEntry(pool)
	self.pools[p] = nil
end

function SoundPool:RemovePrefix(list: string)
	local v2 = {}

	for k in pairs(self.pools) do
		if string.sub(k, 1, #list) == list then
			table.insert(v2, k)
		end
	end

	for _, v3 in ipairs(v2) do
		self:Remove(v3)
	end
end

function SoundPool:Destroy()
	for _, pool in pairs(self.pools) do
		destroyEntry(pool)
	end

	table.clear(self.pools)
end

return SoundPool