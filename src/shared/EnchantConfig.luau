--!strict
-- Flame Temple Artifact Enchantment Wheel & 6-Slot Seal Stones (Runes) Config (IMG_4932)

local Types = require(script.Parent.Types)

local EnchantConfig = {}

export type RarityInfo = {
	id: Types.RuneRarityId,
	label: string,
	hex: string,
	mult: number,
	maxLevel: number,
	subCount: number,
	dismantleEssence: number,
}

export type SetDef = {
	id: Types.RuneSetId,
	name: string,
	shortTag: string,
	hex: string,
	statKey: Types.RuneStatKey,
	bonus2Pct: number,
	bonus4Pct: number,
	desc: string,
}

export type StatMeta = {
	key: Types.RuneStatKey,
	label: string,
	isPct: boolean,
	baseMain: number,
	perLvMain: number,
	baseSub: number,
}

EnchantConfig.MAX_BAG = 60

EnchantConfig.RARITIES = {
	Green = {
		id = "Green",
		label = "Verdoyante",
		hex = "#22C55E",
		mult = 1.0,
		maxLevel = 5,
		subCount = 1,
		dismantleEssence = 15,
	},
	Blue = {
		id = "Blue",
		label = "Saphir",
		hex = "#3B82F6",
		mult = 1.55,
		maxLevel = 10,
		subCount = 2,
		dismantleEssence = 40,
	},
	Purple = {
		id = "Purple",
		label = "Épique",
		hex = "#A855F7",
		mult = 2.35,
		maxLevel = 15,
		subCount = 3,
		dismantleEssence = 100,
	},
	UR = {
		id = "UR",
		label = "Flamme UR",
		hex = "#F59E0B",
		mult = 3.6,
		maxLevel = 20,
		subCount = 4,
		dismantleEssence = 260,
	},
} :: { [Types.RuneRarityId]: RarityInfo }

EnchantConfig.SETS = {
	{
		id = "FlameFury",
		name = "Fureur des Flammes",
		shortTag = "Fureur",
		hex = "#EF4444",
		statKey = "critDmgPct",
		bonus2Pct = 5,
		bonus4Pct = 15,
		desc = "2pc : +5% Dégâts Critiques  |  4pc : +15% Dégâts Critiques",
	},
	{
		id = "IronBastion",
		name = "Bastion de Fer",
		shortTag = "Bastion",
		hex = "#38BDF8",
		statKey = "dmgResPct",
		bonus2Pct = 5,
		bonus4Pct = 15,
		desc = "2pc : +5% Résistance aux Dégâts  |  4pc : +15% Résistance aux Dégâts",
	},
	{
		id = "WindSwift",
		name = "Souffle d'Éole",
		shortTag = "Éole",
		hex = "#22C55E",
		statKey = "comboDmgPct",
		bonus2Pct = 5,
		bonus4Pct = 15,
		desc = "2pc : +5% Dégâts de Combo  |  4pc : +15% Dégâts de Combo",
	},
	{
		id = "ArcaneSurge",
		name = "Onde Arcanique",
		shortTag = "Arcane",
		hex = "#A855F7",
		statKey = "skillDmgPct",
		bonus2Pct = 5,
		bonus4Pct = 15,
		desc = "2pc : +5% Dégâts de Compétence  |  4pc : +15% Dégâts de Compétence",
	},
	{
		id = "BeastBond",
		name = "Égide d'Acolyte",
		shortTag = "Acolyte",
		hex = "#F59E0B",
		statKey = "palDmgResPct",
		bonus2Pct = 5,
		bonus4Pct = 15,
		desc = "2pc : +5% Réd. Dégâts d'Acolyte  |  4pc : +15% Réd. Dégâts d'Acolyte",
	},
} :: { SetDef }

EnchantConfig.STAT_META = {
	hpFlat = { key = "hpFlat", label = "PV", isPct = false, baseMain = 180, perLvMain = 55, baseSub = 45 },
	atkFlat = { key = "atkFlat", label = "ATQ", isPct = false, baseMain = 22, perLvMain = 7, baseSub = 6 },
	defFlat = { key = "defFlat", label = "DEF", isPct = false, baseMain = 8, perLvMain = 3, baseSub = 2.5 },
	skillDmgPct = { key = "skillDmgPct", label = "Dégâts de compétence", isPct = true, baseMain = 3.2, perLvMain = 1.15, baseSub = 1.1 },
	critDmgPct = { key = "critDmgPct", label = "Bonus de dégâts critiques", isPct = true, baseMain = 4.0, perLvMain = 1.4, baseSub = 1.4 },
	comboDmgPct = { key = "comboDmgPct", label = "Dégâts de Combo", isPct = true, baseMain = 3.4, perLvMain = 1.2, baseSub = 1.2 },
	counterDmgPct = { key = "counterDmgPct", label = "Dégâts de Contre", isPct = true, baseMain = 3.4, perLvMain = 1.2, baseSub = 1.2 },
	dmgResPct = { key = "dmgResPct", label = "Résistance aux dégâts", isPct = true, baseMain = 1.8, perLvMain = 0.65, baseSub = 0.6 },
	palDmgResPct = { key = "palDmgResPct", label = "Réduction des dégâts d'Acolyte", isPct = true, baseMain = 2.0, perLvMain = 0.7, baseSub = 0.6 },
} :: { [Types.RuneStatKey]: StatMeta }

local RANDOM_SLOT_4_6_KEYS: { Types.RuneStatKey } = {
	"skillDmgPct",
	"critDmgPct",
	"comboDmgPct",
	"counterDmgPct",
	"dmgResPct",
	"palDmgResPct",
}

local ALL_SUB_KEYS: { Types.RuneStatKey } = {
	"hpFlat",
	"atkFlat",
	"defFlat",
	"skillDmgPct",
	"critDmgPct",
	"comboDmgPct",
	"counterDmgPct",
	"dmgResPct",
	"palDmgResPct",
}

local FIXED_SLOT_MAIN: { [number]: Types.RuneStatKey } = {
	[1] = "hpFlat",
	[2] = "atkFlat",
	[3] = "defFlat",
}

function EnchantConfig.getSetDef(id: string): SetDef
	for _, s in EnchantConfig.SETS do
		if s.id == id then
			return s
		end
	end
	return EnchantConfig.SETS[1]
end

function EnchantConfig.getFixedMainKey(slot: number): Types.RuneStatKey?
	return FIXED_SLOT_MAIN[slot]
end

function EnchantConfig.formatStatValue(key: Types.RuneStatKey, val: number): string
	local meta = EnchantConfig.STAT_META[key]
	if meta and meta.isPct then
		local rounded = math.floor(val * 100 + 0.5) / 100
		if math.abs(rounded - math.floor(rounded)) < 0.01 then
			return `+{math.floor(rounded)}%`
		end
		return `+{string.format("%.2f", rounded):gsub("0+$", ""):gsub("%.$", "")}%`
	end
	return `+{math.floor(val + 0.5)}`
end

function EnchantConfig.getMainValueAtLevel(key: Types.RuneStatKey, rarity: Types.RuneRarityId, level: number): number
	local meta = EnchantConfig.STAT_META[key] or EnchantConfig.STAT_META.hpFlat
	local rInfo = EnchantConfig.RARITIES[rarity] or EnchantConfig.RARITIES.Green
	local lv = math.max(1, level)
	local raw = (meta.baseMain + (lv - 1) * meta.perLvMain) * rInfo.mult
	if meta.isPct then
		return math.floor(raw * 100 + 0.5) / 100
	end
	return math.floor(raw + 0.5)
end

function EnchantConfig.getUpgradeCost(level: number): number
	return 20 + math.max(1, level) * 18
end

function EnchantConfig.getDismantleEssence(rune: Types.RuneItem): number
	local rInfo = EnchantConfig.RARITIES[rune.rarity] or EnchantConfig.RARITIES.Green
	return rInfo.dismantleEssence + math.max(0, rune.level - 1) * 12
end

local function rollRarity(tierBonus: number?): Types.RuneRarityId
	local bonus = math.clamp(tierBonus or 0, 0, 8)
	local r = math.random() * 100
	local urChance = 2.0 + bonus * 1.1
	local purpleChance = 20.0 + bonus * 2.5
	local blueChance = 42.0
	if r < urChance then
		return "UR"
	elseif r < urChance + purpleChance then
		return "Purple"
	elseif r < urChance + purpleChance + blueChance then
		return "Blue"
	end
	return "Green"
end

function EnchantConfig.rollRune(uidNum: number, forcedSlot: number?, tierBonus: number?, forcedRarity: Types.RuneRarityId?): Types.RuneItem
	local slot = if forcedSlot and forcedSlot >= 1 and forcedSlot <= 6 then forcedSlot else math.random(1, 6)
	local rarity = forcedRarity or rollRarity(tierBonus)
	local rInfo = EnchantConfig.RARITIES[rarity]
	local setDef = EnchantConfig.SETS[math.random(1, #EnchantConfig.SETS)]
	local mainKey: Types.RuneStatKey = FIXED_SLOT_MAIN[slot]
		or RANDOM_SLOT_4_6_KEYS[math.random(1, #RANDOM_SLOT_4_6_KEYS)]
	local mainValue = EnchantConfig.getMainValueAtLevel(mainKey, rarity, 1)

	local subs: { Types.RuneSubStat } = {}
	local used: { [string]: boolean } = { [mainKey] = true }
	for _ = 1, rInfo.subCount do
		local pool: { Types.RuneStatKey } = {}
		for _, k in ALL_SUB_KEYS do
			if not used[k] then
				table.insert(pool, k)
			end
		end
		if #pool == 0 then
			break
		end
		local k = pool[math.random(1, #pool)]
		used[k] = true
		local meta = EnchantConfig.STAT_META[k]
		local rawVal = meta.baseSub * rInfo.mult * (0.85 + math.random() * 0.35)
		local val = if meta.isPct then (math.floor(rawVal * 100 + 0.5) / 100) else math.floor(rawVal + 0.5)
		table.insert(subs, { key = k, value = val })
	end

	return {
		uid = `r_{uidNum}`,
		slot = slot,
		rarity = rarity,
		setId = setDef.id,
		level = 1,
		mainKey = mainKey,
		mainValue = mainValue,
		subs = subs,
		locked = false,
	}
end

function EnchantConfig.createStarterState(): Types.EnchantState
	local bag: { Types.RuneItem } = {
		{
			uid = "r_1",
			slot = 1,
			rarity = "Green",
			setId = "ArcaneSurge",
			level = 1,
			mainKey = "hpFlat",
			mainValue = EnchantConfig.getMainValueAtLevel("hpFlat", "Green", 1),
			subs = {
				{ key = "palDmgResPct", value = 0.6 },
			},
			locked = false,
		},
		{
			uid = "r_2",
			slot = 2,
			rarity = "Green",
			setId = "FlameFury",
			level = 1,
			mainKey = "atkFlat",
			mainValue = EnchantConfig.getMainValueAtLevel("atkFlat", "Green", 1),
			subs = {
				{ key = "skillDmgPct", value = 1.1 },
			},
			locked = false,
		},
	}

	return {
		equipped = {
			["1"] = "r_1",
			["2"] = "r_2",
		},
		bag = bag,
		essence = 80,
		sealStones = 6,
		nextUid = 3,
	}
end

export type ComputedEnchantBonuses = {
	totals: { [Types.RuneStatKey]: number },
	setCounts: { [Types.RuneSetId]: number },
	activeSets: { { def: SetDef, count: number, bonusPct: number } },
	displayLines: { { key: Types.RuneStatKey, label: string, valueText: string } },
}

local DISPLAY_ORDER: { Types.RuneStatKey } = {
	"hpFlat",
	"palDmgResPct",
	"defFlat",
	"skillDmgPct",
	"critDmgPct",
	"atkFlat",
	"comboDmgPct",
	"counterDmgPct",
	"dmgResPct",
}

function EnchantConfig.computeBonuses(enchant: Types.EnchantState?): ComputedEnchantBonuses
	local totals: { [Types.RuneStatKey]: number } = {
		hpFlat = 0,
		atkFlat = 0,
		defFlat = 0,
		skillDmgPct = 0,
		critDmgPct = 0,
		comboDmgPct = 0,
		counterDmgPct = 0,
		dmgResPct = 0,
		palDmgResPct = 0,
	}
	local setCounts: { [Types.RuneSetId]: number } = {
		FlameFury = 0,
		IronBastion = 0,
		WindSwift = 0,
		ArcaneSurge = 0,
		BeastBond = 0,
	}

	if enchant then
		local byUid: { [string]: Types.RuneItem } = {}
		for _, item in enchant.bag do
			byUid[item.uid] = item
		end
		for _, uid in enchant.equipped do
			local rune = byUid[uid]
			if rune then
				totals[rune.mainKey] = (totals[rune.mainKey] or 0) + rune.mainValue
				for _, sub in rune.subs do
					totals[sub.key] = (totals[sub.key] or 0) + sub.value
				end
				setCounts[rune.setId] = (setCounts[rune.setId] or 0) + 1
			end
		end
	end

	local activeSets: { { def: SetDef, count: number, bonusPct: number } } = {}
	for _, sDef in EnchantConfig.SETS do
		local c = setCounts[sDef.id] or 0
		local bonusPct = 0
		if c >= 4 then
			bonusPct = sDef.bonus2Pct + sDef.bonus4Pct
		elseif c >= 2 then
			bonusPct = sDef.bonus2Pct
		end
		if bonusPct > 0 then
			totals[sDef.statKey] = (totals[sDef.statKey] or 0) + bonusPct
			table.insert(activeSets, { def = sDef, count = c, bonusPct = bonusPct })
		end
	end

	local displayLines: { { key: Types.RuneStatKey, label: string, valueText: string } } = {}
	for _, k in DISPLAY_ORDER do
		local v = totals[k] or 0
		if v > 0 then
			local meta = EnchantConfig.STAT_META[k]
			table.insert(displayLines, {
				key = k,
				label = meta.label,
				valueText = EnchantConfig.formatStatValue(k, v),
			})
		end
	end

	return {
		totals = totals,
		setCounts = setCounts,
		activeSets = activeSets,
		displayLines = displayLines,
	}
end

return EnchantConfig
