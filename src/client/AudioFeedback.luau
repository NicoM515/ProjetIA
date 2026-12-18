--!strict
-- Client Audio Feedback Manager (Legend of Mushroom Game-Feel SFX + Mute Toggle)

local SoundService = game:GetService("SoundService")

local AudioFeedback = {}

export type SoundKind = "Hit" | "Crit" | "Spell" | "Forge" | "RareDrop" | "Victory" | "Click"

type SoundSpec = {
	id: string,
	volume: number,
	pitchMin: number,
	pitchMax: number,
	cooldown: number,
}

local SOUND_SPECS: { [SoundKind]: SoundSpec } = {
	Hit = { id = "rbxassetid://106888836265705", volume = 0.28, pitchMin = 0.93, pitchMax = 1.08, cooldown = 0.09 },
	Crit = { id = "rbxassetid://72942854786548", volume = 0.42, pitchMin = 1.04, pitchMax = 1.14, cooldown = 0.12 },
	Spell = { id = "rbxassetid://101785500992899", volume = 0.38, pitchMin = 0.96, pitchMax = 1.05, cooldown = 0.18 },
	Forge = { id = "rbxassetid://101847177288753", volume = 0.36, pitchMin = 0.95, pitchMax = 1.08, cooldown = 0.10 },
	RareDrop = { id = "rbxassetid://4612374036", volume = 0.45, pitchMin = 1.00, pitchMax = 1.00, cooldown = 0.15 },
	Victory = { id = "rbxassetid://139651791574775", volume = 0.48, pitchMin = 1.00, pitchMax = 1.00, cooldown = 0.40 },
	Click = { id = "rbxassetid://110948579458469", volume = 0.30, pitchMin = 0.98, pitchMax = 1.04, cooldown = 0.05 },
}

local sfxGroup: SoundGroup? = nil
local lastPlayedAt: { [SoundKind]: number } = {}
local isMutedFlag = false
local rng = Random.new()

local function getGroup(): SoundGroup
	if sfxGroup and sfxGroup.Parent then
		return sfxGroup
	end
	local existing = SoundService:FindFirstChild("PixelForgeSFX")
	if existing and existing:IsA("SoundGroup") then
		sfxGroup = existing
		return existing
	end
	local grp = Instance.new("SoundGroup")
	grp.Name = "PixelForgeSFX"
	grp.Volume = if isMutedFlag then 0 else 1
	grp.Parent = SoundService
	sfxGroup = grp
	return grp
end

function AudioFeedback.isMuted(): boolean
	return isMutedFlag
end

function AudioFeedback.setMuted(muted: boolean)
	isMutedFlag = muted
	local grp = getGroup()
	grp.Volume = if muted then 0 else 1
end

function AudioFeedback.toggleMute(): boolean
	AudioFeedback.setMuted(not isMutedFlag)
	return isMutedFlag
end

function AudioFeedback.play(kind: SoundKind, pitchScale: number?)
	if isMutedFlag then
		return
	end
	local spec = SOUND_SPECS[kind]
	if not spec or spec.id == "" then
		return
	end

	local now = os.clock()
	local prev = lastPlayedAt[kind] or 0
	if now - prev < spec.cooldown then
		return
	end
	lastPlayedAt[kind] = now

	local grp = getGroup()
	local snd = Instance.new("Sound")
	snd.SoundId = spec.id
	snd.Volume = spec.volume
	local basePitch = if spec.pitchMax > spec.pitchMin then rng:NextNumber(spec.pitchMin, spec.pitchMax) else spec.pitchMin
	snd.PlaybackSpeed = basePitch * (pitchScale or 1)
	snd.SoundGroup = grp
	snd.Parent = grp
	snd:Play()

	local cleaned = false
	local function cleanup()
		if cleaned then
			return
		end
		cleaned = true
		if snd.Parent then
			snd:Destroy()
		end
	end

	snd.Ended:Connect(cleanup)
	task.delay(6, cleanup)
end

return AudioFeedback
