--!strict
-- Shared Relics / Connexion Spirituelle Config (6 Slots x 2 Relics, Active + 25% Collection Passive)

local Types = require(script.Parent.Types)

local RelicConfig = {}

RelicConfig.UNLOCK_COST = 25
RelicConfig.MAX_LEVEL = 20
RelicConfig.SHARD_PACK_GEMS = 300
RelicConfig.SHARD_PACK_AMOUNT = 45

RelicConfig.SLOTS = {
	{ id = "Mask", label = "Masque", colorHex = "#EF4444" },
	{ id = "Fossil", label = "Fossile", colorHex = "#F59E0B" },
	{ id = "Treasure", label = "Trésor", colorHex = "#10B981" },
	{ id = "Book", label = "Grimoire", colorHex = "#3B82F6" },
	{ id = "Statue", label = "Statue", colorHex = "#8B5CF6" },
	{ id = "Necklace", label = "Collier", colorHex = "#EC4899" },
} :: { { id: Types.RelicSlot, label: string, colorHex: string } }

export type RelicDef = {
	id: string,
	slot: Types.RelicSlot,
	name: string,
	rarity: Types.RarityId,
	statA: "atkPct" | "hpPct" | "defPct" | "critPct" | "comboPct" | "counterPct" | "dodgePct" | "skillDmgPct" | "stunPct" | "goldPct",
	baseA: number,
	stepA: number,
	statB: "atkPct" | "hpPct" | "defPct" | "critPct" | "comboPct" | "counterPct" | "dodgePct" | "skillDmgPct" | "stunPct" | "goldPct",
	baseB: number,
	stepB: number,
	desc: string,
}

RelicConfig.RELICS = {
	{
		id = "mask_crit",
		slot = "Mask",
		name = "Masque du Démon",
		rarity = "Epic",
		statA = "critPct",
		baseA = 4,
		stepA = 0.8,
		statB = "atkPct",
		baseB = 6,
		stepB = 2.5,
		desc = "Augmente Crit % et ATQ %.",
	},
	{
		id = "mask_dodge",
		slot = "Mask",
		name = "Masque d'Ombre",
		rarity = "Legendary",
		statA = "dodgePct",
		baseA = 3.5,
		stepA = 0.7,
		statB = "atkPct",
		baseB = 8,
		stepB = 3.0,
		desc = "Esquive furtive et ATQ accrue.",
	},
	{
		id = "fossil_combo",
		slot = "Fossil",
		name = "Fossile Cerf-Volant",
		rarity = "Epic",
		statA = "comboPct",
		baseA = 4,
		stepA = 0.8,
		statB = "hpPct",
		baseB = 7,
		stepB = 3.0,
		desc = "Relance des attaques combo + PV.",
	},
	{
		id = "fossil_counter",
		slot = "Fossil",
		name = "Griffe Ancestrale",
		rarity = "Legendary",
		statA = "counterPct",
		baseA = 4.5,
		stepA = 0.9,
		statB = "defPct",
		baseB = 8,
		stepB = 3.0,
		desc = "Renforce Contre-Attaque et DEF.",
	},
	{
		id = "treasure_lamp",
		slot = "Treasure",
		name = "Boîte de Lanterne",
		rarity = "Epic",
		statA = "goldPct",
		baseA = 12,
		stepA = 4,
		statB = "hpPct",
		baseB = 6,
		stepB = 2.5,
		desc = "+Or des combats & PV globaux.",
	},
	{
		id = "treasure_crown",
		slot = "Treasure",
		name = "Calice Royal",
		rarity = "Mythic",
		statA = "atkPct",
		baseA = 10,
		stepA = 3.5,
		statB = "goldPct",
		baseB = 15,
		stepB = 4.5,
		desc = "Trésor mythique ATQ + Or.",
	},
	{
		id = "book_arcane",
		slot = "Book",
		name = "Grimoire Foudroyant",
		rarity = "Epic",
		statA = "skillDmgPct",
		baseA = 12,
		stepA = 4,
		statB = "critPct",
		baseB = 2.5,
		stepB = 0.5,
		desc = "Amplifie dégâts des sorts + Crit.",
	},
	{
		id = "book_stun",
		slot = "Book",
		name = "Codex du Tonnerre",
		rarity = "Mythic",
		statA = "stunPct",
		baseA = 4,
		stepA = 0.6,
		statB = "skillDmgPct",
		baseB = 15,
		stepB = 4.5,
		desc = "Étourdissement & explosion de sorts.",
	},
	{
		id = "statue_titan",
		slot = "Statue",
		name = "Idole du Bastion",
		rarity = "Epic",
		statA = "hpPct",
		baseA = 10,
		stepA = 3.5,
		statB = "defPct",
		baseB = 8,
		stepB = 3,
		desc = "Solidité colossale PV + DEF.",
	},
	{
		id = "statue_wrath",
		slot = "Statue",
		name = "Totem Berserk",
		rarity = "Mythic",
		statA = "atkPct",
		baseA = 12,
		stepA = 4,
		statB = "comboPct",
		baseB = 3.5,
		stepB = 0.7,
		desc = "Fureur offensif ATQ + Combo.",
	},
	{
		id = "neck_harmony",
		slot = "Necklace",
		name = "Collier d'Émeraude",
		rarity = "Legendary",
		statA = "atkPct",
		baseA = 8,
		stepA = 3,
		statB = "hpPct",
		baseB = 10,
		stepB = 3.5,
		desc = "Équilibre parfait ATQ + PV.",
	},
	{
		id = "neck_astral",
		slot = "Necklace",
		name = "Cœur Céleste",
		rarity = "Mythic",
		statA = "comboPct",
		baseA = 5,
		stepA = 0.8,
		statB = "skillDmgPct",
		baseB = 14,
		stepB = 4,
		desc = "Relique céleste Combo + Sorts.",
	},
} :: { RelicDef }

local RELIC_BY_ID: { [string]: RelicDef } = {}
for _, r in RelicConfig.RELICS do
	RELIC_BY_ID[r.id] = r
end

RelicConfig.STAT_NAMES = {
	atkPct = "ATQ",
	hpPct = "PV",
	defPct = "DEF",
	critPct = "Crit",
	comboPct = "Combo",
	counterPct = "Contre",
	dodgePct = "Esquive",
	skillDmgPct = "Sorts",
	stunPct = "Étourdir",
	goldPct = "Or",
} :: { [string]: string }

function RelicConfig.getRelicDef(id: string): RelicDef?
	return RELIC_BY_ID[id]
end

function RelicConfig.getUpgradeCost(currentLevel: number): number
	return 15 + currentLevel * 10
end

function RelicConfig.makeDefaultRelics(): Types.RelicState
	return {
		shards = 60,
		owned = {
			mask_crit = 1,
			treasure_lamp = 1,
		},
		equipped = {
			Mask = "mask_crit",
			Treasure = "treasure_lamp",
		},
	}
end

function RelicConfig.reconcileRelics(raw: any): Types.RelicState
	local def = RelicConfig.makeDefaultRelics()
	if typeof(raw) ~= "table" then
		return def
	end
	local shards = math.max(0, math.floor(raw.shards or def.shards))
	local cleanOwned: { [string]: number } = {}
	if typeof(raw.owned) == "table" then
		for k, v in raw.owned do
			if typeof(k) == "string" and RELIC_BY_ID[k] and typeof(v) == "number" then
				cleanOwned[k] = math.clamp(math.floor(v), 1, RelicConfig.MAX_LEVEL)
			end
		end
	end
	if next(cleanOwned) == nil then
		cleanOwned = table.clone(def.owned)
	end
	local cleanEq: { [string]: string } = {}
	if typeof(raw.equipped) == "table" then
		for slot, rid in raw.equipped do
			if typeof(slot) == "string" and typeof(rid) == "string" and RELIC_BY_ID[rid] and RELIC_BY_ID[rid].slot == slot and cleanOwned[rid] then
				cleanEq[slot] = rid
			end
		end
	end
	return {
		shards = shards,
		owned = cleanOwned,
		equipped = cleanEq,
	}
end

export type RelicBonuses = {
	atkPct: number,
	hpPct: number,
	defPct: number,
	critPct: number,
	comboPct: number,
	counterPct: number,
	dodgePct: number,
	skillDmgPct: number,
	stunPct: number,
	goldPct: number,
}

function RelicConfig.computeRelicBonuses(relics: Types.RelicState?): RelicBonuses
	local b: RelicBonuses = {
		atkPct = 0,
		hpPct = 0,
		defPct = 0,
		critPct = 0,
		comboPct = 0,
		counterPct = 0,
		dodgePct = 0,
		skillDmgPct = 0,
		stunPct = 0,
		goldPct = 0,
	}
	if not relics or not relics.owned then
		return b
	end
	local bAny: { [string]: number } = b :: any
	for rid, lv in relics.owned do
		local def = RELIC_BY_ID[rid]
		if def then
			local isEq = relics.equipped and relics.equipped[def.slot] == rid
			local mult = if isEq then 1.0 else 0.25
			local valA = (def.baseA + (lv - 1) * def.stepA) * mult
			local valB = (def.baseB + (lv - 1) * def.stepB) * mult
			bAny[def.statA] = (bAny[def.statA] or 0) + valA
			bAny[def.statB] = (bAny[def.statB] or 0) + valB
		end
	end
	return b
end

return RelicConfig
