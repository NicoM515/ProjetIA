--!strict
-- Shared PvP Arena & Sanctuary of Eternity Daily Raid Config

local Types = require(script.Parent.Types)

local ArenaRaidConfig = {}

ArenaRaidConfig.MAX_ARENA_TICKETS = 10
ArenaRaidConfig.ARENA_REFILL_GEMS = 50
ArenaRaidConfig.ARENA_REFILL_AMOUNT = 3
ArenaRaidConfig.CHALLENGE_LANTERN_REWARD = 2
ArenaRaidConfig.CHALLENGE_COIN_BONUS = 5
ArenaRaidConfig.MAX_RAID_ATTEMPTS = 3
ArenaRaidConfig.RAID_EXTRA_ATTEMPT_GEMS = 80

export type LeagueDef = {
	id: string,
	name: string,
	minPoints: number,
	colorHex: string,
	dailyCoins: number,
}

ArenaRaidConfig.LEAGUES = {
	{ id = "Bronze", name = "Ligue Bronze", minPoints = 0, colorHex = "#CD7F32", dailyCoins = 40 },
	{ id = "Silver", name = "Ligue Argent", minPoints = 1100, colorHex = "#CBD5E1", dailyCoins = 65 },
	{ id = "Gold", name = "Ligue Or", minPoints = 1300, colorHex = "#FBBF24", dailyCoins = 95 },
	{ id = "Platinum", name = "Ligue Platine", minPoints = 1550, colorHex = "#38BDF8", dailyCoins = 130 },
	{ id = "Diamond", name = "Ligue Diamant", minPoints = 1850, colorHex = "#A855F7", dailyCoins = 175 },
	{ id = "Legend", name = "Ligue Légende", minPoints = 2200, colorHex = "#EF4444", dailyCoins = 240 },
} :: { LeagueDef }

function ArenaRaidConfig.getLeague(points: number): LeagueDef
	local best = ArenaRaidConfig.LEAGUES[1]
	for _, lg in ArenaRaidConfig.LEAGUES do
		if points >= lg.minPoints then
			best = lg
		end
	end
	return best
end

function ArenaRaidConfig.estimateRank(points: number): number
	local p = math.max(800, points)
	return math.max(1, math.floor(320 - (p - 800) * 0.18))
end

export type TierInfo = {
	tierName: string,
	nextTierName: string,
	winsNeeded: number,
	leagueId: string,
	colorHex: string,
	nextColorHex: string,
	badgeKind: "Gold" | "Platinum",
}

local SUB_ROMANS = { "V", "IV", "III", "II", "I" }

function ArenaRaidConfig.getTierInfo(points: number): TierInfo
	local leagues = ArenaRaidConfig.LEAGUES
	local idx = 1
	for i, lg in leagues do
		if points >= lg.minPoints then
			idx = i
		end
	end
	local cur = leagues[idx]
	local nxtLeague = leagues[idx + 1]
	local baseName = string.gsub(cur.name, "^Ligue ", "")
	if not nxtLeague then
		return {
			tierName = `{baseName} I`,
			nextTierName = "Sommet",
			winsNeeded = 1,
			leagueId = cur.id,
			colorHex = cur.colorHex,
			nextColorHex = cur.colorHex,
			badgeKind = "Platinum",
		}
	end

	local span = math.max(50, nxtLeague.minPoints - cur.minPoints)
	local frac = math.clamp((points - cur.minPoints) / span, 0, 0.999)
	local subIdx = math.clamp(math.floor(frac * 5) + 1, 1, 5)
	local tierName = `{baseName} {SUB_ROMANS[subIdx]}`

	local stepPts = span / 5
	local nextThreshold = cur.minPoints + subIdx * stepPts
	local nextTierName = if subIdx < 5
		then `{baseName} {SUB_ROMANS[subIdx + 1]}`
		else `{string.gsub(nxtLeague.name, "^Ligue ", "")} V`
	local nextHex = if subIdx < 5 then cur.colorHex else nxtLeague.colorHex
	local winsNeeded = math.max(1, math.ceil((nextThreshold - points) / 25))
	local badgeKind: "Gold" | "Platinum" = if idx >= 4 then "Platinum" else "Gold"
	return {
		tierName = tierName,
		nextTierName = nextTierName,
		winsNeeded = winsNeeded,
		leagueId = cur.id,
		colorHex = cur.colorHex,
		nextColorHex = nextHex,
		badgeKind = badgeKind,
	}
end

export type ArenaShopItem = {
	id: string,
	name: string,
	desc: string,
	costCoins: number,
	rewardKind: "Shards" | "Charges" | "PetTickets" | "SkillTickets" | "Hammers",
	amount: number,
}

ArenaRaidConfig.ARENA_SHOP = {
	{
		id = "shards_pack",
		name = "20 Éclats de Relique",
		desc = "Débloque et améliore vos Reliques",
		costCoins = 80,
		rewardKind = "Shards",
		amount = 20,
	},
	{
		id = "lamp_pack",
		name = "15 Charges de Lanterne",
		desc = "Invoque 15 équipements supplémentaires",
		costCoins = 60,
		rewardKind = "Charges",
		amount = 15,
	},
	{
		id = "pet_tickets",
		name = "5 Tickets Compagnons",
		desc = "5 tirages au Sanctuaire des Familiers",
		costCoins = 90,
		rewardKind = "PetTickets",
		amount = 5,
	},
	{
		id = "skill_tickets",
		name = "5 Tickets Sorts",
		desc = "5 tirages de Compétences actives",
		costCoins = 90,
		rewardKind = "SkillTickets",
		amount = 5,
	},
	{
		id = "hammers_pack",
		name = "12 Marteaux d'Artéfact",
		desc = "Renforce votre Artéfact divin",
		costCoins = 75,
		rewardKind = "Hammers",
		amount = 12,
	},
} :: { ArenaShopItem }

export type RaidModifierDef = {
	id: string,
	title: string,
	stat: "skill_dmg" | "crit_up" | "combo_up",
	bonusPct: number,
}

ArenaRaidConfig.RAID_MODIFIERS = {
	{ id = "skill_dmg", title = "Dégâts de Compétence subis +25%", stat = "skill_dmg", bonusPct = 25 },
	{ id = "crit_up", title = "Chances de Critique +15%", stat = "crit_up", bonusPct = 15 },
	{ id = "combo_up", title = "Chances de Combo +15%", stat = "combo_up", bonusPct = 15 },
} :: { RaidModifierDef }

function ArenaRaidConfig.getUtcDayKey(): number
	return math.floor(os.time() / 86400)
end

function ArenaRaidConfig.getSecondsUntilReset(): number
	local now = os.time()
	return 86400 - (now % 86400)
end

function ArenaRaidConfig.getDailyModifier(dayKey: number?): RaidModifierDef
	local dk = dayKey or ArenaRaidConfig.getUtcDayKey()
	local idx = (dk % #ArenaRaidConfig.RAID_MODIFIERS) + 1
	return ArenaRaidConfig.RAID_MODIFIERS[idx]
end

export type RaidMilestoneDef = {
	index: number,
	target: number,
	label: string,
	rewardKind: "Gold" | "Charges" | "Shards" | "Gems",
	amount: number,
}

function ArenaRaidConfig.getRaidMilestones(difficulty: number): { RaidMilestoneDef }
	local diff = math.max(1, difficulty)
	local base = math.floor(1200 * (1.42 ^ (diff - 1)))
	local gAmt = math.floor(450 * (1.30 ^ (diff - 1)))
	local cAmt = 6 + diff
	local sAmt = 10 + diff * 2
	local gemAmt = 45 + diff * 10
	return {
		{ index = 1, target = math.floor(base * 0.45), label = `{gAmt} Or`, rewardKind = "Gold", amount = gAmt },
		{ index = 2, target = math.floor(base * 0.90), label = `{cAmt} Lampes`, rewardKind = "Charges", amount = cAmt },
		{ index = 3, target = math.floor(base * 1.55), label = `{sAmt} Éclats`, rewardKind = "Shards", amount = sAmt },
		{ index = 4, target = math.floor(base * 2.35), label = `{gemAmt} Gemmes`, rewardKind = "Gems", amount = gemAmt },
	}
end

local RIVAL_NAMES = {
	"ShroomieE2E06",
	"ShroomieE2907",
	"ShroomieE280D",
	"KaelSpore",
	"LumaChampi",
	"BolexPrime",
	"ShroomKnight",
	"TruffleBlade",
	"Mycelia",
	"AmaniteX",
	"FanziFR",
	"BoletOmbre",
}

local RIVAL_CLASSES = { "warrior", "archer", "mage", "berserker", "sniper", "archmage", "paladin" }

export type ArenaLadderRecord = {
	userId: number,
	name: string,
	heroClass: string,
	level: number,
	power: number,
	points: number,
}

local SLOT_REWARD_PTS = { 18, 24, 30, 38, 48 }
local SLOT_REWARD_COINS = { 12, 18, 24, 32, 42 }

function ArenaRaidConfig.buildOpponentFromRecord(rec: ArenaLadderRecord, slotIdx: number): Types.ArenaOpponent
	local idx = math.clamp(slotIdx, 1, 5)
	return {
		id = `plr_{rec.userId}`,
		name = rec.name,
		heroClass = rec.heroClass,
		level = math.max(1, math.floor(rec.level)),
		power = math.max(50, math.floor(rec.power)),
		points = math.max(800, math.floor(rec.points)),
		rewardPoints = SLOT_REWARD_PTS[idx],
		rewardCoins = SLOT_REWARD_COINS[idx],
		isRealPlayer = true,
		userId = rec.userId,
	}
end

function ArenaRaidConfig.generateOpponents(playerPower: number, playerLevel: number, playerPoints: number): { Types.ArenaOpponent }
	local ratios = { 0.80, 0.92, 1.02, 1.15, 1.30 }
	local list: { Types.ArenaOpponent } = {}
	local basePwr = math.max(120, playerPower)
	local baseLv = math.max(1, playerLevel)
	for i = 1, 5 do
		local n = RIVAL_NAMES[math.random(1, #RIVAL_NAMES)]
		local cls = RIVAL_CLASSES[math.random(1, #RIVAL_CLASSES)]
		local jitter = 0.95 + math.random() * 0.10
		local pwr = math.max(80, math.floor(basePwr * ratios[i] * jitter))
		local lv = math.max(1, math.floor(baseLv * ratios[i]) + math.random(-1, 2))
		local oppPts = math.max(820, playerPoints + (i - 2) * 55 + math.random(-20, 25))
		table.insert(list, {
			id = `opp_{i}_{math.random(1000, 9999)}`,
			name = n,
			heroClass = cls,
			level = lv,
			power = pwr,
			points = oppPts,
			rewardPoints = SLOT_REWARD_PTS[i],
			rewardCoins = SLOT_REWARD_COINS[i],
			isRealPlayer = false,
		})
	end
	return list
end

function ArenaRaidConfig.makeDefaultArena(): Types.ArenaState
	return {
		points = 1000,
		tickets = ArenaRaidConfig.MAX_ARENA_TICKETS,
		maxTickets = ArenaRaidConfig.MAX_ARENA_TICKETS,
		wins = 0,
		losses = 0,
		streak = 0,
		arenaCoins = 40,
		lastResetDay = ArenaRaidConfig.getUtcDayKey(),
		opponents = ArenaRaidConfig.generateOpponents(240, 1, 1000),
		lastLog = nil,
	}
end

function ArenaRaidConfig.reconcileArena(raw: any): Types.ArenaState
	local def = ArenaRaidConfig.makeDefaultArena()
	if typeof(raw) ~= "table" then
		return def
	end
	local opps: { Types.ArenaOpponent } = {}
	if typeof(raw.opponents) == "table" then
		for _, o in raw.opponents do
			if typeof(o) == "table" and typeof(o.name) == "string" and typeof(o.power) == "number" then
				table.insert(opps, {
					id = tostring(o.id or "opp"),
					name = o.name,
					heroClass = tostring(o.heroClass or "warrior"),
					level = math.max(1, math.floor(o.level or 1)),
					power = math.max(50, math.floor(o.power or 200)),
					points = math.max(800, math.floor(o.points or 1000)),
					rewardPoints = math.max(10, math.floor(o.rewardPoints or 20)),
					rewardCoins = math.max(10, math.floor(o.rewardCoins or 15)),
					isRealPlayer = o.isRealPlayer == true,
					userId = if typeof(o.userId) == "number" then math.floor(o.userId) else nil,
				})
			end
		end
	end
	if #opps == 0 then
		opps = def.opponents
	end
	return {
		points = math.max(800, math.floor(raw.points or def.points)),
		tickets = math.clamp(math.floor(raw.tickets or def.tickets), 0, 99),
		maxTickets = ArenaRaidConfig.MAX_ARENA_TICKETS,
		wins = math.max(0, math.floor(raw.wins or 0)),
		losses = math.max(0, math.floor(raw.losses or 0)),
		streak = math.max(0, math.floor(raw.streak or 0)),
		arenaCoins = math.max(0, math.floor(raw.arenaCoins or def.arenaCoins)),
		lastResetDay = math.floor(raw.lastResetDay or def.lastResetDay),
		lastChestDay = if typeof(raw.lastChestDay) == "number" then math.floor(raw.lastChestDay) else nil,
		opponents = opps,
		lastLog = if typeof(raw.lastLog) == "string" then raw.lastLog else nil,
	}
end

function ArenaRaidConfig.makeDefaultRaid(): Types.RaidState
	return {
		attemptsLeft = ArenaRaidConfig.MAX_RAID_ATTEMPTS,
		maxAttempts = ArenaRaidConfig.MAX_RAID_ATTEMPTS,
		difficulty = 1,
		bestDailyDamage = 0,
		totalDamage = 0,
		claimedMilestones = {},
		lastResetDay = ArenaRaidConfig.getUtcDayKey(),
		lastLog = nil,
	}
end

function ArenaRaidConfig.reconcileRaid(raw: any): Types.RaidState
	local def = ArenaRaidConfig.makeDefaultRaid()
	if typeof(raw) ~= "table" then
		return def
	end
	local claimed: { [string]: boolean } = {}
	if typeof(raw.claimedMilestones) == "table" then
		for k, v in raw.claimedMilestones do
			if v == true then
				claimed[tostring(k)] = true
			end
		end
	end
	return {
		attemptsLeft = math.clamp(math.floor(raw.attemptsLeft or def.attemptsLeft), 0, 99),
		maxAttempts = ArenaRaidConfig.MAX_RAID_ATTEMPTS,
		difficulty = math.max(1, math.floor(raw.difficulty or 1)),
		bestDailyDamage = math.max(0, math.floor(raw.bestDailyDamage or 0)),
		totalDamage = math.max(0, math.floor(raw.totalDamage or 0)),
		claimedMilestones = claimed,
		lastResetDay = math.floor(raw.lastResetDay or def.lastResetDay),
		lastLog = if typeof(raw.lastLog) == "string" then raw.lastLog else nil,
	}
end

return ArenaRaidConfig
