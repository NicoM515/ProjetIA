--!strict
-- Shared Config: Traversée de la Porte d'Abîme (Boss Mondial Inter-Joueurs, IMG_4910)

local Types = require(script.Parent.Types)

local WorldBossConfig = {}

WorldBossConfig.MAX_DAILY_ATTEMPTS = 2
WorldBossConfig.FIRST_PARTICIPATION_GEMS = 150
WorldBossConfig.FIRST_PARTICIPATION_FRUITS = 25
WorldBossConfig.FIGHT_DURATION_SEC = 15

export type DailyPreference = {
	stat: "skill_dmg" | "crit_dmg" | "pal_dmg",
	title: string,
	label: string,
	bonusPct: number,
}

WorldBossConfig.DAILY_PREFERENCES = {
	{
		stat = "skill_dmg",
		title = "Dégâts de compétence +20%",
		label = "Dégâts de compétence subis par Cerbère +20%",
		bonusPct = 20,
	},
	{
		stat = "crit_dmg",
		title = "Dégâts Critiques +25%",
		label = "Coups critiques subis par Cerbère +25%",
		bonusPct = 25,
	},
	{
		stat = "pal_dmg",
		title = "Dégâts des Compagnons +30%",
		label = "Attaques des compagnons subies par Cerbère +30%",
		bonusPct = 30,
	},
} :: { DailyPreference }

export type ServerChestMilestone = {
	id: string,
	threshold: number,
	label: string,
	gems: number,
	charges: number,
	shards: number,
	feathers: number,
}

WorldBossConfig.SERVER_CHESTS = {
	{
		id = "wb_c1",
		threshold = 2500,
		label = "2.5K",
		gems = 100,
		charges = 5,
		shards = 0,
		feathers = 0,
	},
	{
		id = "wb_c2",
		threshold = 10000,
		label = "10K",
		gems = 180,
		charges = 0,
		shards = 10,
		feathers = 0,
	},
	{
		id = "wb_c3",
		threshold = 25000,
		label = "25K",
		gems = 300,
		charges = 0,
		shards = 0,
		feathers = 15,
	},
} :: { ServerChestMilestone }

function WorldBossConfig.getUtcDayKey(): number
	return math.floor(os.time() / 86400)
end

function WorldBossConfig.getDailyPreference(dayKey: number?): DailyPreference
	local d = dayKey or WorldBossConfig.getUtcDayKey()
	local idx = (d % #WorldBossConfig.DAILY_PREFERENCES) + 1
	return WorldBossConfig.DAILY_PREFERENCES[idx]
end

function WorldBossConfig.getChestById(chestId: string): ServerChestMilestone?
	for _, c in WorldBossConfig.SERVER_CHESTS do
		if c.id == chestId then
			return c
		end
	end
	return nil
end

function WorldBossConfig.makeDefaultWorldBoss(): Types.WorldBossState
	return {
		attemptsLeft = WorldBossConfig.MAX_DAILY_ATTEMPTS,
		maxAttempts = WorldBossConfig.MAX_DAILY_ATTEMPTS,
		dailyDamage = 0,
		bestDamage = 0,
		firstParticipationDay = 0,
		claimedServerChests = {},
		lastResetDay = WorldBossConfig.getUtcDayKey(),
		lastLog = nil,
	}
end

function WorldBossConfig.reconcileWorldBoss(raw: any): Types.WorldBossState
	local def = WorldBossConfig.makeDefaultWorldBoss()
	if typeof(raw) ~= "table" then
		return def
	end
	local claimed: { [string]: boolean } = {}
	if typeof(raw.claimedServerChests) == "table" then
		for k, v in raw.claimedServerChests do
			if v == true and typeof(k) == "string" then
				claimed[k] = true
			end
		end
	end
	return {
		attemptsLeft = math.clamp(math.floor(raw.attemptsLeft or def.attemptsLeft), 0, WorldBossConfig.MAX_DAILY_ATTEMPTS),
		maxAttempts = WorldBossConfig.MAX_DAILY_ATTEMPTS,
		dailyDamage = math.max(0, math.floor(raw.dailyDamage or 0)),
		bestDamage = math.max(0, math.floor(raw.bestDamage or 0)),
		firstParticipationDay = math.max(0, math.floor(raw.firstParticipationDay or 0)),
		claimedServerChests = claimed,
		lastResetDay = math.floor(raw.lastResetDay or def.lastResetDay),
		lastLog = if typeof(raw.lastLog) == "string" then raw.lastLog else nil,
	}
end

return WorldBossConfig
