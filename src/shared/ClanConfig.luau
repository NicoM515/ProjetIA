--!strict
-- Shared Clans / Guilde Config (IMG_4924: Check-In, Donations, Flame Cave Boss, Clan Shop)

local Types = require(script.Parent.Types)

local ClanConfig = {}

ClanConfig.MAX_CLAN_LEVEL = 20
ClanConfig.MAX_DAILY_DONATES = 5
ClanConfig.MAX_BOSS_ATTEMPTS = 2
ClanConfig.DONATE_GOLD_COST = 250
ClanConfig.DONATE_GEM_COST = 40
ClanConfig.CHECKIN_COINS = 60
ClanConfig.CHECKIN_GEMS = 80
ClanConfig.CHECKIN_XP = 30

export type LavaChestMilestone = {
	id: string,
	threshold: number,
	label: string,
	coins: number,
	gems: number,
	shards: number,
}

ClanConfig.LAVA_CHESTS = {
	{ id = "lava_1", threshold = 600, label = "600 DMG", coins = 40, gems = 40, shards = 3 },
	{ id = "lava_2", threshold = 2200, label = "2.2K DMG", coins = 80, gems = 80, shards = 6 },
	{ id = "lava_3", threshold = 6000, label = "6.0K DMG", coins = 140, gems = 140, shards = 12 },
} :: { LavaChestMilestone }

ClanConfig.PRESET_CLAN_NAMES = {
	"Ordre Champi",
	"Les Amanites",
	"Légion Spore",
	"Garde Émeraude",
	"Raiders FR",
}

function ClanConfig.getXpForLevel(lv: number): number
	return 120 + math.max(0, lv - 1) * 90
end

function ClanConfig.getBossMaxHp(bossLv: number): number
	return math.floor(3000 * (1.45 ^ math.max(0, bossLv - 1)))
end

export type ClanBonuses = {
	atkPct: number,
	hpPct: number,
	goldPct: number,
}

function ClanConfig.computeClanBonuses(clan: Types.ClanState?): ClanBonuses
	local lv = if clan then math.clamp(clan.clanLevel or 1, 1, ClanConfig.MAX_CLAN_LEVEL) else 1
	return {
		atkPct = lv * 3,
		hpPct = lv * 3,
		goldPct = lv * 2,
	}
end

export type ClanShopItem = {
	id: string,
	name: string,
	desc: string,
	costCoins: number,
	rewardKind: "Shards" | "Charges" | "PetTickets" | "SkillTickets" | "Hammers" | "Pickaxes",
	amount: number,
}

ClanConfig.CLAN_SHOP = {
	{
		id = "clan_shards",
		name = "25 Éclats de Relique",
		desc = "Renforce vos Reliques spirituelles",
		costCoins = 110,
		rewardKind = "Shards",
		amount = 25,
	},
	{
		id = "clan_lamps",
		name = "20 Charges de Lanterne",
		desc = "Forgez 20 équipements supplémentaires",
		costCoins = 90,
		rewardKind = "Charges",
		amount = 20,
	},
	{
		id = "clan_pets",
		name = "6 Tickets Compagnons",
		desc = "6 tirages au Sanctuaire des Familiers",
		costCoins = 120,
		rewardKind = "PetTickets",
		amount = 6,
	},
	{
		id = "clan_skills",
		name = "6 Tickets Sorts",
		desc = "6 tirages de Compétences actives",
		costCoins = 120,
		rewardKind = "SkillTickets",
		amount = 6,
	},
	{
		id = "clan_hammers",
		name = "15 Marteaux d'Artéfact",
		desc = "Améliore votre Artéfact sacré",
		costCoins = 100,
		rewardKind = "Hammers",
		amount = 15,
	},
	{
		id = "clan_picks",
		name = "15 Pioches de Mine",
		desc = "Explorez les profondeurs du Manoir",
		costCoins = 85,
		rewardKind = "Pickaxes",
		amount = 15,
	},
} :: { ClanShopItem }

local DEFAULT_ROSTER: { Types.ClanMember } = {
	{ name = "Vous (Chef)", role = "Chef", power = 290, donatedToday = 0 },
	{ name = "FanziFR", role = "Officier", power = 1480, donatedToday = 5 },
	{ name = "KaelSpore", role = "Vétéran", power = 1120, donatedToday = 4 },
	{ name = "LumaChampi", role = "Membre", power = 860, donatedToday = 3 },
	{ name = "Mycelia", role = "Membre", power = 640, donatedToday = 2 },
	{ name = "AmaniteX", role = "Recrue", power = 410, donatedToday = 1 },
}

function ClanConfig.makeDefaultClan(): Types.ClanState
	local bMax = ClanConfig.getBossMaxHp(1)
	local members: { Types.ClanMember } = {}
	for _, m in DEFAULT_ROSTER do
		table.insert(members, table.clone(m))
	end
	return {
		clanName = ClanConfig.PRESET_CLAN_NAMES[1],
		clanLevel = 1,
		clanXp = 0,
		clanCoins = 80,
		donatesLeft = ClanConfig.MAX_DAILY_DONATES,
		checkedInDay = 0,
		bossAttemptsLeft = ClanConfig.MAX_BOSS_ATTEMPTS,
		bossLevel = 1,
		bossHp = bMax,
		bossMaxHp = bMax,
		dailyBossDamage = 0,
		bestBossDamage = 0,
		claimedLavaChests = {},
		lastResetDay = math.floor(os.time() / 86400),
		members = members,
		lastLog = nil,
	}
end

function ClanConfig.reconcileClan(raw: any): Types.ClanState
	local def = ClanConfig.makeDefaultClan()
	if typeof(raw) ~= "table" then
		return def
	end
	local bLv = math.max(1, math.floor(raw.bossLevel or 1))
	local bMax = ClanConfig.getBossMaxHp(bLv)
	local members: { Types.ClanMember } = {}
	if typeof(raw.members) == "table" and #raw.members > 0 then
		for _, m in raw.members do
			if typeof(m) == "table" and typeof(m.name) == "string" then
				table.insert(members, {
					name = m.name,
					role = tostring(m.role or "Membre"),
					power = math.max(100, math.floor(m.power or 200)),
					donatedToday = math.max(0, math.floor(m.donatedToday or 0)),
				})
			end
		end
	end
	if #members == 0 then
		members = def.members
	end
	return {
		clanName = if typeof(raw.clanName) == "string" and raw.clanName ~= "" then raw.clanName else def.clanName,
		clanLevel = math.clamp(math.floor(raw.clanLevel or 1), 1, ClanConfig.MAX_CLAN_LEVEL),
		clanXp = math.max(0, math.floor(raw.clanXp or 0)),
		clanCoins = math.max(0, math.floor(raw.clanCoins or def.clanCoins)),
		donatesLeft = math.clamp(math.floor(raw.donatesLeft or def.donatesLeft), 0, 99),
		checkedInDay = math.max(0, math.floor(raw.checkedInDay or 0)),
		bossAttemptsLeft = math.clamp(math.floor(raw.bossAttemptsLeft or def.bossAttemptsLeft), 0, 99),
		bossLevel = bLv,
		bossHp = math.clamp(math.floor(raw.bossHp or bMax), 1, bMax),
		bossMaxHp = bMax,
		dailyBossDamage = math.max(0, math.floor(raw.dailyBossDamage or 0)),
		bestBossDamage = math.max(0, math.floor(raw.bestBossDamage or 0)),
		claimedLavaChests = if typeof(raw.claimedLavaChests) == "table" then table.clone(raw.claimedLavaChests) else {},
		lastResetDay = math.floor(raw.lastResetDay or def.lastResetDay),
		members = members,
		lastLog = if typeof(raw.lastLog) == "string" then raw.lastLog else nil,
	}
end

return ClanConfig
