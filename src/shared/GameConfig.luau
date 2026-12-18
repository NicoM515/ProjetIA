--!strict
-- Global Rebalanced RPG Config:
-- 10 Rarities, Multi-Step Forge (1-20, minimal drop rates), 55 Anime Pets, 28 Classes (6 Tiers), Slow Battle Pass, Balanced Mobs

local AnimePetsConfig = require(script.Parent.AnimePetsConfig)
local Types = require(script.Parent.Types)

export type RarityInfo = {
	id: Types.RarityId,
	order: number,
	name: string,
	color: Color3,
	colorHex: string,
	statMult: number,
	subStatSlots: number,
	smeltGold: number,
	smeltXp: number,
}

export type SlotInfo = {
	id: Types.GearSlot,
	label: string,
	category: "Set" | "Extra",
	atkWeight: number,
	hpWeight: number,
	defWeight: number,
	critBase: number,
	comboBase: number,
}

export type SubStatDef = {
	id: Types.SubStatKind,
	label: string,
	baseVal: number,
	perOrder: number,
}

export type OddsEntry = {
	rarity: Types.RarityId,
	name: string,
	colorHex: string,
	pct: number,
}

export type LanternLevelDef = {
	stepsRequired: number,
	forgesPerStep: number,
	goldPerStep: number,
	weights: { [string]: number },
}

export type MilestoneTrackDef = {
	id: string,
	title: string,
	verb: string,
	baseTarget: number,
	targetGrowth: number,
}

export type MilestoneTierDef = {
	target: number,
	reward: Types.RewardBundle,
	rewardText: string,
}

local GameConfig = {}

GameConfig.MAX_LANTERN_CAP = 35
GameConfig.LANTERN_REGEN_SECONDS = 5
GameConfig.KEY_REGEN_SECONDS = 120
GameConfig.MAX_KEY_CAP = 5
GameConfig.OFFLINE_CAP_SECONDS = 8 * 3600
GameConfig.OFFLINE_MIN_SECONDS = 60
GameConfig.MAX_LANTERN_LEVEL = 20
GameConfig.MAX_BANNER_LEVEL = 15
GameConfig.QUEST_STACK_UNLOCK_INDEX = 4
GameConfig.BANNER_PITY_THRESHOLD = 100
GameConfig.STAGES_PER_ACT = 10
GameConfig.WAVES_PER_STAGE = 5

GameConfig.GEAR_RARITY_ORDER = {
	"Common",
	"Uncommon",
	"Rare",
	"Epic",
	"Legendary",
	"Mythic",
	"Immortal",
	"Supreme",
	"Eternal",
	"Celestial",
	"Divine",
	"Cosmic",
} :: { Types.RarityId }

GameConfig.GACHA_RARITY_ORDER = {
	"Common",
	"Uncommon",
	"Rare",
	"Epic",
	"Legendary",
	"Mythic",
	"Secret",
} :: { Types.RarityId }

GameConfig.RARITY_ORDER = {
	"Common",
	"Uncommon",
	"Rare",
	"Epic",
	"Legendary",
	"Mythic",
	"Immortal",
	"Supreme",
	"Eternal",
	"Celestial",
	"Divine",
	"Cosmic",
	"Secret",
} :: { Types.RarityId }

-- 12 Equipment Rarities + Secret Gacha Rarity (order 13 sorts Secrets at the top!)
GameConfig.RARITIES = {
	Common = { id = "Common", order = 1, name = "Commun", color = Color3.fromHex("#9CA8B8"), colorHex = "#9CA8B8", statMult = 1.0, subStatSlots = 0, smeltGold = 8, smeltXp = 4 },
	Uncommon = { id = "Uncommon", order = 2, name = "Peu commun", color = Color3.fromHex("#49C96D"), colorHex = "#49C96D", statMult = 1.38, subStatSlots = 0, smeltGold = 16, smeltXp = 7 },
	Rare = { id = "Rare", order = 3, name = "Rare", color = Color3.fromHex("#3C9BFF"), colorHex = "#3C9BFF", statMult = 1.95, subStatSlots = 1, smeltGold = 34, smeltXp = 12 },
	Epic = { id = "Epic", order = 4, name = "Épique", color = Color3.fromHex("#B45CFF"), colorHex = "#B45CFF", statMult = 2.85, subStatSlots = 1, smeltGold = 72, smeltXp = 20 },
	Legendary = { id = "Legendary", order = 5, name = "Légendaire", color = Color3.fromHex("#FFAD28"), colorHex = "#FFAD28", statMult = 4.25, subStatSlots = 2, smeltGold = 150, smeltXp = 35 },
	Mythic = { id = "Mythic", order = 6, name = "Mythique", color = Color3.fromHex("#FF4B5C"), colorHex = "#FF4B5C", statMult = 6.40, subStatSlots = 2, smeltGold = 320, smeltXp = 65 },
	Immortal = { id = "Immortal", order = 7, name = "Immortel", color = Color3.fromHex("#E84393"), colorHex = "#E84393", statMult = 9.60, subStatSlots = 2, smeltGold = 680, smeltXp = 120 },
	Supreme = { id = "Supreme", order = 8, name = "Suprême", color = Color3.fromHex("#FF6E40"), colorHex = "#FF6E40", statMult = 14.4, subStatSlots = 2, smeltGold = 1450, smeltXp = 220 },
	Eternal = { id = "Eternal", order = 9, name = "Éternel", color = Color3.fromHex("#2DF0E6"), colorHex = "#2DF0E6", statMult = 21.5, subStatSlots = 3, smeltGold = 3100, smeltXp = 400 },
	Celestial = { id = "Celestial", order = 10, name = "Céleste", color = Color3.fromHex("#FFF07A"), colorHex = "#FFF07A", statMult = 32.0, subStatSlots = 3, smeltGold = 6500, smeltXp = 750 },
	Divine = { id = "Divine", order = 11, name = "Divin", color = Color3.fromHex("#A5F3FC"), colorHex = "#A5F3FC", statMult = 48.0, subStatSlots = 3, smeltGold = 13500, smeltXp = 1400 },
	Cosmic = { id = "Cosmic", order = 12, name = "Cosmique", color = Color3.fromHex("#F472B6"), colorHex = "#F472B6", statMult = 72.0, subStatSlots = 4, smeltGold = 28000, smeltXp = 2600 },
	Secret = { id = "Secret", order = 13, name = "Secret", color = Color3.fromHex("#FF2E93"), colorHex = "#FF2E93", statMult = 42.0, subStatSlots = 3, smeltGold = 9000, smeltXp = 1000 },
} :: { [Types.RarityId]: RarityInfo }

GameConfig.SLOTS = {
	"Weapon",
	"Helmet",
	"Armor",
	"Shield",
	"Gloves",
	"Boots",
	"Ring",
	"Amulet",
	"Belt",
	"Cloak",
} :: { Types.GearSlot }

GameConfig.SET_SLOTS = {
	"Weapon",
	"Helmet",
	"Armor",
	"Shield",
} :: { Types.GearSlot }

GameConfig.SLOT_INFO = {
	Weapon = { id = "Weapon", label = "Lame", category = "Set", atkWeight = 1.70, hpWeight = 0.25, defWeight = 0.15, critBase = 4, comboBase = 2 },
	Helmet = { id = "Helmet", label = "Heaume", category = "Set", atkWeight = 0.45, hpWeight = 1.30, defWeight = 0.90, critBase = 2, comboBase = 1 },
	Armor = { id = "Armor", label = "Armure", category = "Set", atkWeight = 0.35, hpWeight = 1.65, defWeight = 1.15, critBase = 1, comboBase = 1 },
	Shield = { id = "Shield", label = "Égide", category = "Set", atkWeight = 0.35, hpWeight = 1.25, defWeight = 1.35, critBase = 1, comboBase = 2 },
	Gloves = { id = "Gloves", label = "Gants", category = "Extra", atkWeight = 1.05, hpWeight = 0.55, defWeight = 0.40, critBase = 3, comboBase = 5 },
	Boots = { id = "Boots", label = "Bottes", category = "Extra", atkWeight = 0.65, hpWeight = 0.95, defWeight = 0.55, critBase = 2, comboBase = 4 },
	Ring = { id = "Ring", label = "Anneau", category = "Extra", atkWeight = 1.18, hpWeight = 0.45, defWeight = 0.30, critBase = 6, comboBase = 3 },
	Amulet = { id = "Amulet", label = "Amulette", category = "Extra", atkWeight = 0.95, hpWeight = 0.95, defWeight = 0.55, critBase = 4, comboBase = 4 },
	Belt = { id = "Belt", label = "Ceinture", category = "Extra", atkWeight = 0.70, hpWeight = 1.25, defWeight = 0.85, critBase = 3, comboBase = 3 },
	Cloak = { id = "Cloak", label = "Cape", category = "Extra", atkWeight = 0.90, hpWeight = 1.05, defWeight = 0.75, critBase = 4, comboBase = 5 },
} :: { [Types.GearSlot]: SlotInfo }

GameConfig.SLOT_PREFIXES = {
	"Bois",
	"Fer",
	"Saphir",
	"Runique",
	"Solaire",
	"Draconique",
	"Immortel",
	"Suprême",
	"Éternel",
	"Céleste",
	"Divin",
	"Cosmique",
}

-- 96 Distinct Named Equipment Pieces (8 Slots x 12 Tiers)
GameConfig.SLOT_ITEM_NAMES = {
	Weapon = { "Gourdin de Chêne", "Dague d'Acier", "Épée Saphir", "Lame Runique", "Sabre Solaire", "Tranche-Dragon", "Katana Immortel", "Espadon Suprême", "Faux Éternelle", "Lame Céleste", "Excalibur Divine", "Lame du Néant" },
	Helmet = { "Capuche Champi", "Casque de Fer", "Heaume Azur", "Couronne Runique", "Cimier Solaire", "Heaume Draconique", "Diadème Immortel", "Tiare Suprême", "Masque Éternel", "Auréole Céleste", "Couronne Divine", "Visière Cosmique" },
	Armor = { "Tunique Cuir", "Cotte d'Acier", "Cuirasse Saphir", "Plastron Runique", "Armure Solaire", "Écailles Dragon", "Garde Immortelle", "Harnois Suprême", "Manteau Éternel", "Robe Céleste", "Égide Divine", "Armure Astrale" },
	Shield = { "Rondache Bois", "Targe de Fer", "Pavois Saphir", "Égide Runique", "Rempart Solaire", "Écu Draconique", "Mur Immortel", "Bastion Suprême", "Barrière Éternelle", "Sceau Céleste", "Bouclier Divin", "Astre Protecteur" },
	Gloves = { "Moufles Cuir", "Gantelets Fer", "Gants Saphir", "Poignes Runiques", "Poings Solaires", "Griffes Dragon", "Gants Immortels", "Saisies Suprêmes", "Mitaines Éternelles", "Gantelets Célestes", "Gants Divins", "Étreinte Cosmique" },
	Boots = { "Sandales Bois", "Bottes d'Acier", "Grèves Saphir", "Bottes Runiques", "Pas Solaires", "Serres Dragon", "Foulées Immortelles", "Bottes Suprêmes", "Pas Éternels", "Ailes aux Pieds", "Grèves Divines", "Marche Stellaire" },
	Ring = { "Bague Bronze", "Anneau d'Acier", "Chevalière Saphir", "Sceau Runique", "Anneau Solaire", "Œil de Dragon", "Bague Immortelle", "Alliance Suprême", "Boucle Éternelle", "Cercle Céleste", "Anneau Divin", "Orbe d'Éternité" },
	Amulet = { "Pendentif Feuille", "Talisman Fer", "Joyau Saphir", "Relique Runique", "Cœur Solaire", "Croc de Dragon", "Pendentif Immortel", "Sceau Suprême", "Médaillon Éternel", "Astre Céleste", "Relique Divine", "Cœur du Cosmos" },
	Belt = { "Sangle Cuir", "Ceinturon Fer", "Boucle Saphir", "Ceinture Runique", "Écharpe Solaire", "Sangle Draconique", "Ceinture Immortelle", "Boucle Suprême", "Cordon Éternel", "Ceinturon Céleste", "Sceau Divin", "Orbe Ceintré" },
	Cloak = { "Châle Mousse", "Manteau Fer", "Cape Azur", "Voile Runique", "Cape Solaire", "Ailes Draconiques", "Manteau Immortel", "Cape Suprême", "Linceul Éternel", "Voile Céleste", "Manteau Divin", "Étole Cosmique" },
} :: { [Types.GearSlot]: { string } }

GameConfig.SUBSTAT_INFO = {
	{ id = "critPct", label = "Crit", baseVal = 1.5, perOrder = 1.2 },
	{ id = "comboPct", label = "Combo", baseVal = 1.5, perOrder = 1.2 },
	{ id = "counterPct", label = "Contre", baseVal = 1.5, perOrder = 1.1 },
	{ id = "dodgePct", label = "Esquive", baseVal = 1.2, perOrder = 0.85 },
	{ id = "skillDmgPct", label = "Dégâts Sorts", baseVal = 3.0, perOrder = 2.4 },
	{ id = "regenPct", label = "Régén", baseVal = 0.4, perOrder = 0.3 },
	{ id = "stunPct", label = "Étourdissement", baseVal = 1.0, perOrder = 0.75 },
} :: { SubStatDef }

function GameConfig.getSubStatLabel(stat: Types.SubStatKind): string
	for _, s in GameConfig.SUBSTAT_INFO do
		if s.id == stat then
			return s.label
		end
	end
	return stat
end

function GameConfig.computeSetBonus(equipped: { [string]: Types.GearItem }): Types.SetBonusInfo
	local rareOrAbove = 0
	local epicOrAbove = 0
	local legOrAbove = 0
	local mythicOrAbove = 0
	local immortalOrAbove = 0
	local eternalOrAbove = 0

	for _, slot in GameConfig.SET_SLOTS do
		local item = equipped[slot]
		if item then
			local order = GameConfig.RARITIES[item.rarity].order
			if order >= 3 then
				rareOrAbove += 1
			end
			if order >= 4 then
				epicOrAbove += 1
			end
			if order >= 5 then
				legOrAbove += 1
			end
			if order >= 6 then
				mythicOrAbove += 1
			end
			if order >= 7 then
				immortalOrAbove += 1
			end
			if order >= 9 then
				eternalOrAbove += 1
			end
		end
	end

	if eternalOrAbove >= 4 then
		return { tierLabel = "Set Éternel (4/4): +120% ATK, +70% PV, +22% CRIT/COMBO, +50% Or", piecesMatched = 4, atkMultBonus = 1.20, hpMultBonus = 0.70, critBonus = 22, comboBonus = 22, goldMultBonus = 0.50 }
	elseif immortalOrAbove >= 4 then
		return { tierLabel = "Set Immortel (4/4): +85% ATK, +45% PV, +18% CRIT/COMBO, +40% Or", piecesMatched = 4, atkMultBonus = 0.85, hpMultBonus = 0.45, critBonus = 18, comboBonus = 18, goldMultBonus = 0.40 }
	elseif mythicOrAbove >= 4 then
		return { tierLabel = "Set Mythique (4/4): +60% ATK, +32% PV, +15% CRIT/COMBO, +30% Or", piecesMatched = 4, atkMultBonus = 0.60, hpMultBonus = 0.32, critBonus = 15, comboBonus = 15, goldMultBonus = 0.30 }
	elseif legOrAbove >= 4 then
		return { tierLabel = "Set Légendaire (4/4): +40% ATK, +22% PV, +12% CRIT/COMBO, +25% Or", piecesMatched = 4, atkMultBonus = 0.40, hpMultBonus = 0.22, critBonus = 12, comboBonus = 12, goldMultBonus = 0.25 }
	elseif epicOrAbove >= 4 then
		return { tierLabel = "Set Épique (4/4): +22% ATK, +12% CRIT, +8% COMBO", piecesMatched = 4, atkMultBonus = 0.22, hpMultBonus = 0, critBonus = 12, comboBonus = 8, goldMultBonus = 0 }
	elseif rareOrAbove >= 2 then
		return { tierLabel = `Set Runique ({rareOrAbove}/4): +12% ATK, +6% COMBO`, piecesMatched = rareOrAbove, atkMultBonus = 0.12, hpMultBonus = 0, critBonus = 0, comboBonus = 6, goldMultBonus = 0 }
	end

	return {
		tierLabel = `Set Armure ({rareOrAbove}/2 Rare+ pour +12% ATK)`,
		piecesMatched = rareOrAbove,
		atkMultBonus = 0,
		hpMultBonus = 0,
		critBonus = 0,
		comboBonus = 0,
		goldMultBonus = 0,
	}
end

-- Multi-Step Magic Lantern / Forge Table (Levels 1..20, weights out of 100,000 = 0.001% precision!)
-- Each level requires `stepsRequired` upgrades; each step requires BOTH `forgesPerStep` items forged AND `goldPerStep` Gold.
-- Multi-Step Magic Lantern / Forge Table (Levels 1..20, weights out of 1,000,000 = 0.0001% precision!)
-- Strict exponential rarity tail: upgrading Forge gives an immediate noticeable jump while top tiers stay brutally rare.
GameConfig.LANTERN_LEVELS = {
	[1] = { stepsRequired = 2, forgesPerStep = 8, goldPerStep = 180, weights = { Common = 900000, Uncommon = 100000 } },
	[2] = { stepsRequired = 2, forgesPerStep = 12, goldPerStep = 420, weights = { Common = 780000, Uncommon = 200000, Rare = 20000 } },
	[3] = { stepsRequired = 3, forgesPerStep = 16, goldPerStep = 900, weights = { Common = 650000, Uncommon = 290000, Rare = 56000, Epic = 4000 } },
	[4] = { stepsRequired = 3, forgesPerStep = 22, goldPerStep = 1850, weights = { Common = 530000, Uncommon = 340000, Rare = 115000, Epic = 15000 } },
	[5] = { stepsRequired = 4, forgesPerStep = 28, goldPerStep = 3600, weights = { Common = 420000, Uncommon = 365000, Rare = 180000, Epic = 35000 } },
	[6] = { stepsRequired = 4, forgesPerStep = 36, goldPerStep = 6800, weights = { Common = 330000, Uncommon = 360000, Rare = 240000, Epic = 66000, Legendary = 4000 } },
	[7] = { stepsRequired = 5, forgesPerStep = 45, goldPerStep = 12500, weights = { Common = 250000, Uncommon = 335000, Rare = 295000, Epic = 108000, Legendary = 12000 } },
	[8] = { stepsRequired = 5, forgesPerStep = 56, goldPerStep = 22000, weights = { Common = 185000, Uncommon = 300000, Rare = 335000, Epic = 155000, Legendary = 25000 } },
	[9] = { stepsRequired = 6, forgesPerStep = 68, goldPerStep = 38000, weights = { Common = 135000, Uncommon = 260000, Rare = 355000, Epic = 204000, Legendary = 44000, Mythic = 2000 } },
	[10] = { stepsRequired = 6, forgesPerStep = 80, goldPerStep = 64000, weights = { Common = 95000, Uncommon = 220000, Rare = 360000, Epic = 250000, Legendary = 70000, Mythic = 5000 } },
	[11] = { stepsRequired = 6, forgesPerStep = 94, goldPerStep = 105000, weights = { Common = 65000, Uncommon = 180000, Rare = 350000, Epic = 295000, Legendary = 100000, Mythic = 10000 } },
	[12] = { stepsRequired = 7, forgesPerStep = 110, goldPerStep = 170000, weights = { Common = 40000, Uncommon = 145000, Rare = 330000, Epic = 330000, Legendary = 135000, Mythic = 19000, Immortal = 1000 } },
	[13] = { stepsRequired = 7, forgesPerStep = 126, goldPerStep = 270000, weights = { Common = 20000, Uncommon = 115000, Rare = 305000, Epic = 355000, Legendary = 172000, Mythic = 30500, Immortal = 2500 } },
	[14] = { stepsRequired = 7, forgesPerStep = 142, goldPerStep = 420000, weights = { Common = 10000, Uncommon = 88000, Rare = 275000, Epic = 368000, Legendary = 210000, Mythic = 43500, Immortal = 5200, Supreme = 300 } },
	[15] = { stepsRequired = 7, forgesPerStep = 160, goldPerStep = 650000, weights = { Common = 0, Uncommon = 65000, Rare = 245000, Epic = 370000, Legendary = 248000, Mythic = 61000, Immortal = 10100, Supreme = 900 } },
	[16] = { stepsRequired = 8, forgesPerStep = 175, goldPerStep = 980000, weights = { Uncommon = 45000, Rare = 215000, Epic = 365000, Legendary = 275000, Mythic = 80000, Immortal = 17800, Supreme = 2000, Eternal = 200 } },
	[17] = { stepsRequired = 8, forgesPerStep = 190, goldPerStep = 1450000, weights = { Uncommon = 25000, Rare = 185000, Epic = 355000, Legendary = 305000, Mythic = 98000, Immortal = 27500, Supreme = 4000, Eternal = 500 } },
	[18] = { stepsRequired = 8, forgesPerStep = 205, goldPerStep = 2100000, weights = { Uncommon = 12000, Rare = 155000, Epic = 340000, Legendary = 328000, Mythic = 117000, Immortal = 39000, Supreme = 7800, Eternal = 1100, Celestial = 100 } },
	[19] = { stepsRequired = 8, forgesPerStep = 220, goldPerStep = 3000000, weights = { Rare = 125000, Epic = 320000, Legendary = 350000, Mythic = 135000, Immortal = 53000, Supreme = 13500, Eternal = 2900, Celestial = 550, Divine = 50 } },
	[20] = { stepsRequired = 0, forgesPerStep = 0, goldPerStep = 0, weights = { Rare = 90000, Epic = 290000, Legendary = 365000, Mythic = 155000, Immortal = 72000, Supreme = 22000, Eternal = 5120, Celestial = 700, Divine = 150, Cosmic = 30 } },
} :: { [number]: LanternLevelDef }

-- Global Summon Banner Drop Table (Levels 1..15, slower leveling, weights out of 1,000,000 -> Secret unlocks Lv.8 & stays ultra rare!)
GameConfig.BANNER_LEVELS = {
	[1] = { xpRequired = 60, weights = { Common = 860000, Uncommon = 135000, Rare = 5000 } },
	[2] = { xpRequired = 140, weights = { Common = 760000, Uncommon = 215000, Rare = 22500, Epic = 2500 } },
	[3] = { xpRequired = 260, weights = { Common = 660000, Uncommon = 275000, Rare = 57000, Epic = 8000 } },
	[4] = { xpRequired = 420, weights = { Common = 560000, Uncommon = 315000, Rare = 105000, Epic = 18500, Legendary = 1500 } },
	[5] = { xpRequired = 650, weights = { Common = 460000, Uncommon = 335000, Rare = 165000, Epic = 36000, Legendary = 4000 } },
	[6] = { xpRequired = 950, weights = { Common = 370000, Uncommon = 330000, Rare = 225000, Epic = 64200, Legendary = 10000, Mythic = 800 } },
	[7] = { xpRequired = 1400, weights = { Common = 290000, Uncommon = 310000, Rare = 270000, Epic = 108000, Legendary = 20000, Mythic = 2000 } },
	[8] = { xpRequired = 2000, weights = { Common = 220000, Uncommon = 280000, Rare = 300000, Epic = 159850, Legendary = 36000, Mythic = 4000, Secret = 150 } },
	[9] = { xpRequired = 2800, weights = { Common = 160000, Uncommon = 240000, Rare = 315000, Epic = 217750, Legendary = 59000, Mythic = 8000, Secret = 250 } },
	[10] = { xpRequired = 3900, weights = { Common = 110000, Uncommon = 200000, Rare = 315000, Epic = 272600, Legendary = 88000, Mythic = 14000, Secret = 400 } },
	[11] = { xpRequired = 5300, weights = { Common = 75000, Uncommon = 160000, Rare = 300000, Epic = 315400, Legendary = 127000, Mythic = 22000, Secret = 600 } },
	[12] = { xpRequired = 7200, weights = { Common = 45000, Uncommon = 125000, Rare = 275000, Epic = 350200, Legendary = 171000, Mythic = 33000, Secret = 800 } },
	[13] = { xpRequired = 9600, weights = { Common = 25000, Uncommon = 95000, Rare = 245000, Epic = 367000, Legendary = 219000, Mythic = 48000, Secret = 1000 } },
	[14] = { xpRequired = 13000, weights = { Common = 10000, Uncommon = 70000, Rare = 210000, Epic = 374750, Legendary = 268000, Mythic = 66000, Secret = 1250 } },
	[15] = { xpRequired = 9999999, weights = { Common = 0, Uncommon = 50000, Rare = 175000, Epic = 368500, Legendary = 315000, Mythic = 90000, Secret = 1500 } },
}

local function extractOdds(weights: { [string]: number }): { OddsEntry }
	local out: { OddsEntry } = {}
	local total = 0
	for _, r in GameConfig.RARITY_ORDER do
		total += (weights[r] or 0)
	end
	if total <= 0 then
		return out
	end
	for _, r in GameConfig.RARITY_ORDER do
		local w = weights[r] or 0
		if w > 0 then
			local info = GameConfig.RARITIES[r]
			table.insert(out, {
				rarity = r,
				name = info.name,
				colorHex = info.colorHex,
				pct = math.floor((w / total) * 100000 + 0.5) / 1000,
			})
		end
	end
	return out
end

function GameConfig.formatOddsPct(pct: number): string
	if pct < 0.01 then
		return string.format("%.4f%%", pct)
	elseif pct < 0.1 then
		return string.format("%.3f%%", pct)
	end
	return string.format("%.2f%%", pct)
end

function GameConfig.getBannerOdds(level: number, secretRateMult: number?): { OddsEntry }
	local lv = math.clamp(level, 1, GameConfig.MAX_BANNER_LEVEL)
	local baseW = table.clone(GameConfig.BANNER_LEVELS[lv].weights)
	if secretRateMult and (baseW.Secret or 0) > 0 then
		baseW.Secret = math.floor(baseW.Secret * secretRateMult)
	end
	return extractOdds(baseW)
end

function GameConfig.getLanternOdds(level: number): { OddsEntry }
	local lv = math.clamp(level, 1, GameConfig.MAX_LANTERN_LEVEL)
	return extractOdds(GameConfig.LANTERN_LEVELS[lv].weights)
end

function GameConfig.getHighestUnlockedBannerRarity(level: number): Types.RarityId
	local lv = math.clamp(level, 1, GameConfig.MAX_BANNER_LEVEL)
	local weights = GameConfig.BANNER_LEVELS[lv].weights
	local best: Types.RarityId = "Rare"
	for _, r in { "Rare", "Epic", "Legendary", "Mythic" } :: { Types.RarityId } do
		if (weights[r] or 0) > 0 then
			best = r
		end
	end
	return best
end

GameConfig.BIOMES = {
	{ index = 1, name = "Prairies d'Émeraude", skyHex = "#6EC7FF", accentHex = "#48C774", grassHex = "#57B947", waterHex = "#2EAEDB", stoneHex = "#D8C9A3", foliageHex = "#3E9F4C" },
	{ index = 2, name = "Forêt d'Automne", skyHex = "#F7C37E", accentHex = "#E87A35", grassHex = "#B3923C", waterHex = "#41999E", stoneHex = "#B89B7D", foliageHex = "#DF6B27" },
	{ index = 3, name = "Citadelle des Abysses", skyHex = "#4EA9E8", accentHex = "#3D9BFF", grassHex = "#3B9C88", waterHex = "#1E78C8", stoneHex = "#8FA7CE", foliageHex = "#2BB39E" },
	{ index = 4, name = "Ruines de Magma", skyHex = "#F28B50", accentHex = "#FF5B3B", grassHex = "#6E5348", waterHex = "#FF6D24", stoneHex = "#9B7B6B", foliageHex = "#CC4729" },
	{ index = 5, name = "Sanctuaire Céleste", skyHex = "#93DFFF", accentHex = "#FFB636", grassHex = "#88D17B", waterHex = "#52E2FF", stoneHex = "#EDE4CF", foliageHex = "#F5C445" },
} :: { Types.BiomeDef }

GameConfig.DIFFICULTIES = {
	"Normal",
	"Difficile",
	"Cauchemar",
	"Enfer",
	"Abysse",
	"Apocalypse",
}

function GameConfig.getDifficultyLabel(act: number): string
	local diffIdx = math.floor((math.max(1, act) - 1) / 10) + 1
	if diffIdx <= #GameConfig.DIFFICULTIES then
		return GameConfig.DIFFICULTIES[diffIdx]
	end
	return `Apocalypse+{diffIdx - #GameConfig.DIFFICULTIES}`
end

local BIOME_MOBS = {
	[1] = { "Radis Farceur", "Gluant Vert", "Scaracolle", "Lutin des Bois" },
	[2] = { "Renard d'Ambre", "Citrouille Garde", "Courge Épineuse", "Spectre Feuillu" },
	[3] = { "Crabe Saphir", "Méduse Runique", "Gardien Corail", "Nautilus Doré" },
	[4] = { "Diablotin Braise", "Slime Basalte", "Golem Cendre", "Pyro-Chevalier" },
	[5] = { "Chérubin d'Or", "Séraphin Nuage", "Sentinelle Ailée", "Titan Astral" },
}

local BIOME_BOSSES = {
	[1] = { name = "Roi Champignon Géant", color = "#DF4949", taunt = "Gare à mes spores !" },
	[2] = { name = "Sylvestre d'Automne", color = "#E67222", taunt = "L'automne vous engloutira !" },
	[3] = { name = "Léviathan des Abysses", color = "#3580EE", taunt = "Les flots gardent ces ruines !" },
	[4] = { name = "Seigneur Magma Ignis", color = "#F24432", taunt = "Brûlez dans ma forge !" },
	[5] = { name = "Archange de Lumière", color = "#F4B428", taunt = "Prouvez votre valeur !" },
}

function GameConfig.getBiomeDef(act: number): Types.BiomeDef
	local idx = ((math.max(1, act) - 1) % #GameConfig.BIOMES) + 1
	return GameConfig.BIOMES[idx]
end

-- Smoothed yet genuinely dangerous mob/boss progression curve
function GameConfig.getActStageConfig(act: number, stage: number, wave: number): {
	biome: Types.BiomeDef,
	difficultyLabel: string,
	actName: string,
	isBoss: boolean,
	enemyName: string,
	enemyTaunt: string?,
	enemyColorHex: string,
	enemyHp: number,
	enemyAtk: number,
	enemyDef: number,
	goldDrop: number,
	xpDrop: number,
	bossSeconds: number,
}
	local biome = GameConfig.getBiomeDef(act)
	local diffLabel = GameConfig.getDifficultyLabel(act)
	local localAct = ((math.max(1, act) - 1) % 10) + 1
	local stepIndex = (act - 1) * GameConfig.STAGES_PER_ACT + stage
	local diffTier = math.floor((math.max(1, act) - 1) / 10)
	local isBoss = wave >= GameConfig.WAVES_PER_STAGE

	local hpScale = math.pow(1.15, stepIndex - 1) * math.pow(1.38, diffTier) * (1 + (wave - 1) * 0.08)
	local atkScale = math.pow(1.13, stepIndex - 1) * math.pow(1.32, diffTier)
	local baseHp = math.floor(75 * hpScale)
	local baseAtk = math.floor(18 * atkScale)
	local baseDef = math.floor(3 * math.pow(1.09, stepIndex - 1) * math.pow(1.22, diffTier))
	local goldDrop = math.floor(8 * math.pow(1.10, stepIndex - 1) * math.pow(1.25, diffTier))
	local xpDrop = math.floor(5 * math.pow(1.07, stepIndex - 1))

	local stageTitle = `{diffLabel} • Acte {localAct} • {stage}/{GameConfig.STAGES_PER_ACT}`

	if isBoss then
		local boss = BIOME_BOSSES[biome.index]
		return {
			biome = biome,
			difficultyLabel = diffLabel,
			actName = stageTitle,
			isBoss = true,
			enemyName = `{boss.name} ({act}-{stage})`,
			enemyTaunt = boss.taunt,
			enemyColorHex = boss.color,
			enemyHp = math.floor(baseHp * 2.45),
			enemyAtk = math.floor(baseAtk * 1.45),
			enemyDef = math.floor(baseDef * 1.20),
			goldDrop = math.floor(goldDrop * 3.5),
			xpDrop = math.floor(xpDrop * 3.0),
			bossSeconds = 35,
		}
	end

	local mobPool = BIOME_MOBS[biome.index]
	local mobName = mobPool[((wave + stage - 2) % #mobPool) + 1]
	return {
		biome = biome,
		difficultyLabel = diffLabel,
		actName = stageTitle,
		isBoss = false,
		enemyName = mobName,
		enemyTaunt = nil,
		enemyColorHex = biome.accentHex,
		enemyHp = baseHp,
		enemyAtk = baseAtk,
		enemyDef = baseDef,
		goldDrop = goldDrop,
		xpDrop = xpDrop,
		bossSeconds = 0,
	}
end

function GameConfig.getCopiesRequiredForLevel(level: number): number
	return math.min(30, 2 + level + math.floor(level * level * 0.22))
end

-- Up to 5 Companion slots (matching LoM Acolytes):
-- Base 3 slots at start (lively LoM 3-companion trio!), 4th at Act 2-1, 5th at Act 3-3, +1 extra with PetSlot3 GamePass (up to 5!)
function GameConfig.getUnlockedPetSlots(hasPetSlot3: boolean, act: number?, stage: number?): number
	local curAct = act or 1
	local curStage = stage or 1
	local base = 3
	if curAct >= 2 then
		base = 4
	end
	if curAct >= 3 and curStage >= 3 then
		base = 5
	end
	if hasPetSlot3 then
		base = math.min(5, base + 1)
	end
	return base
end

function GameConfig.computeOwnedCollectionBonusPct(ownedMap: { [string]: Types.OwnedEntry }, defsList: { any }): number
	local total = 0
	for _, def in defsList do
		local entry = ownedMap[def.id]
		if entry then
			total += (def.ownedAtkBonus or 1) * (1 + (entry.level - 1) * 0.20)
		end
	end
	return math.floor(total * 10) / 10
end

GameConfig.ARTIFACTS = {
	{
		id = "ice_lance",
		name = "Lance Magique de Glace",
		subtitle = "Relique Cristalline Boréale",
		rarity = "Mythic",
		artKey = "ice_lance",
		primaryHex = "#38BDF8",
		accentHex = "#FBBF24",
		baseStatPct = 18,
		perLevelStatPct = 8,
		passiveName = "Vent & Ombre Percés",
		passiveDesc = "Frappe givrante périodique + bonus Crit.",
		passiveStat = "critPct",
		passiveBase = 6,
		passivePer5Lv = 3,
		unlockCostGems = 0,
	},
	{
		id = "solar_scepter",
		name = "Sceptre Solaire Royal",
		subtitle = "Relique de Lumière Ardente",
		rarity = "Supreme",
		artKey = "solar_scepter",
		primaryHex = "#F59E0B",
		accentHex = "#FEF08A",
		baseStatPct = 28,
		perLevelStatPct = 11,
		passiveName = "Flamme du Phénix",
		passiveDesc = "Ondes solaires amplifiant les Sorts.",
		passiveStat = "skillDmgPct",
		passiveBase = 14,
		passivePer5Lv = 6,
		unlockCostGems = 600,
	},
	{
		id = "abyss_scythe",
		name = "Faux des Abysses Éternels",
		subtitle = "Relique Occulte Ultime",
		rarity = "Secret",
		artKey = "abyss_scythe",
		primaryHex = "#D946EF",
		accentHex = "#2DF0E6",
		baseStatPct = 42,
		perLevelStatPct = 15,
		passiveName = "Moisson d'Éclair",
		passiveDesc = "Déchaîne des combos foudroyants.",
		passiveStat = "comboPct",
		passiveBase = 10,
		passivePer5Lv = 4,
		unlockCostGems = 1500,
	},
} :: { Types.ArtifactDef }

function GameConfig.getArtifactDef(id: string): Types.ArtifactDef?
	for _, a in GameConfig.ARTIFACTS do
		if a.id == id then
			return a
		end
	end
	return nil
end

function GameConfig.getArtifactHammerCost(level: number): number
	return math.floor(10 + level * 6 + level * level * 0.8)
end

function GameConfig.getUnlockedSkillSlots(act: number, stage: number): number
	if act >= 2 or stage >= 6 then
		return 5
	elseif stage >= 3 then
		return 4
	end
	return 3
end

-- Re-export 28 Authentic Anime Companions + Cosmetics + Featured Rotation
GameConfig.ANIME_ORDER = AnimePetsConfig.ANIME_ORDER
GameConfig.ANIME_LABELS = AnimePetsConfig.ANIME_LABELS
GameConfig.BANNER_META = AnimePetsConfig.BANNER_META
GameConfig.PETS = AnimePetsConfig.PETS
GameConfig.MOUNT_SKINS = AnimePetsConfig.MOUNT_SKINS
GameConfig.WING_SKINS = AnimePetsConfig.WING_SKINS
GameConfig.HERO_AURAS = AnimePetsConfig.HERO_AURAS
GameConfig.PET_SKINS = AnimePetsConfig.PET_SKINS
GameConfig.getPetDef = AnimePetsConfig.getPetDef
GameConfig.getMountSkinDef = AnimePetsConfig.getMountSkinDef
GameConfig.getWingSkinDef = AnimePetsConfig.getWingSkinDef
GameConfig.getHeroAuraDef = AnimePetsConfig.getHeroAuraDef
GameConfig.getPetSkinDef = AnimePetsConfig.getPetSkinDef
GameConfig.getPetsForBanner = AnimePetsConfig.getPetsForBanner
GameConfig.getFeaturedBannerInfo = AnimePetsConfig.getFeaturedBannerInfo

-- 28 Legend-of-Mushroom Inspired Active Abilities (Burst, Heal/Shield, Invincible, Haste, Stun, Frost, Berserk)
GameConfig.SKILLS = {
	-- Common (4)
	{ id = "slash_wave", name = "Onde Tranchante", shortTag = "ONDE", rarity = "Common", colorHex = "#8FA8C8", cooldown = 4, kind = "Cyclone", basePower = 1.75, perLevel = 0.22, ownedAtkBonus = 1.0, description = "Entaille rapide sur l'ennemi." },
	{ id = "spore_pop", name = "Bombe Gluante", shortTag = "GLUE", rarity = "Common", colorHex = "#57C96F", cooldown = 5, kind = "Frost", basePower = 1.95, perLevel = 0.25, ownedAtkBonus = 1.0, description = "Projectile collant qui ralentit l'ennemi." },
	{ id = "kunai_rafale", name = "Brise Légère", shortTag = "BRISE", rarity = "Common", colorHex = "#38BDF8", cooldown = 6, kind = "Haste", basePower = 1.45, perLevel = 0.20, ownedAtkBonus = 1.0, description = "Vitesse d'ATQ +45% (6s) + dégâts vent." },
	{ id = "kienzan_disc", name = "Disque Sylvestre", shortTag = "DISQUE", rarity = "Common", colorHex = "#F59E0B", cooldown = 5, kind = "Cyclone", basePower = 2.05, perLevel = 0.26, ownedAtkBonus = 1.0, description = "Lame rotative tranchante." },

	-- Uncommon (4)
	{ id = "frost_shard", name = "Givre Perçant", shortTag = "GIVRE", rarity = "Uncommon", colorHex = "#4BC8FF", cooldown = 6, kind = "Frost", basePower = 2.40, perLevel = 0.30, ownedAtkBonus = 1.8, description = "Éclat glacé qui brise l'ennemi." },
	{ id = "battle_roar", name = "Cri de Guerre", shortTag = "CRI", rarity = "Uncommon", colorHex = "#F5A638", cooldown = 9, kind = "Berserk", basePower = 1.55, perLevel = 0.22, ownedAtkBonus = 1.8, description = "Booste +65% ATQ pendant 6s." },
	{ id = "gomu_pistol", name = "Bombe Durian", shortTag = "DURIAN", rarity = "Uncommon", colorHex = "#FB7185", cooldown = 6, kind = "Meteor", basePower = 2.35, perLevel = 0.28, ownedAtkBonus = 1.8, description = "Fruit épineux explosif." },
	{ id = "chidori_spark", name = "Nuée Étourdis.", shortTag = "ÉTOUR.", rarity = "Uncommon", colorHex = "#A855F7", cooldown = 7, kind = "Stun", basePower = 2.15, perLevel = 0.28, ownedAtkBonus = 1.8, description = "Étourdit l'ennemi (2.5s) + dégâts." },

	-- Rare (5)
	{ id = "thunder_arc", name = "Éclair Céleste", shortTag = "ÉCLAIR", rarity = "Rare", colorHex = "#FACC15", cooldown = 6, kind = "Lightning", basePower = 2.95, perLevel = 0.36, ownedAtkBonus = 3.0, description = "Foudre fulgurante sur la cible." },
	{ id = "cyclone", name = "Bourrasque Sauvage", shortTag = "VENT", rarity = "Rare", colorHex = "#4ED9B8", cooldown = 7, kind = "Haste", basePower = 2.60, perLevel = 0.32, ownedAtkBonus = 3.0, description = "Vitesse d'ATQ +45% (6s) + rafale." },
	{ id = "aegis", name = "Bouclier Champi", shortTag = "BOUCL.", rarity = "Rare", colorHex = "#5EE0FF", cooldown = 11, kind = "HealShield", basePower = 0.28, perLevel = 0.03, ownedAtkBonus = 3.0, description = "Soin + Bouclier protecteur." },
	{ id = "rasengan", name = "Orbe Doré", shortTag = "ORBE", rarity = "Rare", colorHex = "#60A5FA", cooldown = 6, kind = "Nova", basePower = 3.15, perLevel = 0.38, ownedAtkBonus = 3.0, description = "Explosion d'énergie dorée." },
	{ id = "water_wheel", name = "Éveil de la Nature", shortTag = "NATURE", rarity = "Rare", colorHex = "#2DD4BF", cooldown = 10, kind = "HealShield", basePower = 0.32, perLevel = 0.035, ownedAtkBonus = 3.0, description = "Régénération naturelle + Bouclier." },

	-- Epic (5)
	{ id = "meteor", name = "Pluie de Météores", shortTag = "MÉTÉORE", rarity = "Epic", colorHex = "#FF6D3B", cooldown = 8, kind = "Meteor", basePower = 4.20, perLevel = 0.52, ownedAtkBonus = 5.0, description = "Impact flamboyant colossal." },
	{ id = "overdrive", name = "Fureur Berserk", shortTag = "FUREUR", rarity = "Epic", colorHex = "#E11D48", cooldown = 9, kind = "Berserk", basePower = 4.35, perLevel = 0.54, ownedAtkBonus = 5.0, description = "+65% ATQ (6s) + Frappe critique." },
	{ id = "diable_jambe", name = "Bombe Fumigène", shortTag = "FUMÉE", rarity = "Epic", colorHex = "#FDE047", cooldown = 12, kind = "Invincible", basePower = 2.60, perLevel = 0.30, ownedAtkBonus = 5.0, description = "INVINCIBLE (3s) + esquive totale." },
	{ id = "shadow_arise", name = "Éblouissement", shortTag = "ÉBLOU.", rarity = "Epic", colorHex = "#8B5CF6", cooldown = 9, kind = "Stun", basePower = 3.85, perLevel = 0.48, ownedAtkBonus = 5.0, description = "Étourdit l'ennemi (2.5s) + choc." },
	{ id = "hinokami_dance", name = "Tempête Solaire", shortTag = "SOLAIRE", rarity = "Epic", colorHex = "#FB7185", cooldown = 8, kind = "Cyclone", basePower = 4.50, perLevel = 0.56, ownedAtkBonus = 5.0, description = "Tourbillon de flammes solaires." },

	-- Legendary (4)
	{ id = "star_nova", name = "Hâte Stellaire", shortTag = "HÂTE+", rarity = "Legendary", colorHex = "#38BDF8", cooldown = 9, kind = "Haste", basePower = 4.90, perLevel = 0.62, ownedAtkBonus = 8.5, description = "Vitesse d'ATQ +45% (6s) + Rayon astral." },
	{ id = "heaven_judgement", name = "Foudre Souveraine", shortTag = "FOUDRE", rarity = "Legendary", colorHex = "#FFE24A", cooldown = 10, kind = "Lightning", basePower = 6.00, perLevel = 0.74, ownedAtkBonus = 8.5, description = "Dragon de foudre céleste." },
	{ id = "rengoku_ninth", name = "Faucheuse Nocturne", shortTag = "FAUCH.", rarity = "Legendary", colorHex = "#FF6B2B", cooldown = 9, kind = "Meteor", basePower = 5.90, perLevel = 0.72, ownedAtkBonus = 8.5, description = "Frappe exécutrice ardente." },
	{ id = "divine_departure", name = "Piège du Monde", shortTag = "PIÈGE", rarity = "Legendary", colorHex = "#EF4444", cooldown = 10, kind = "Stun", basePower = 5.60, perLevel = 0.68, ownedAtkBonus = 8.5, description = "Entrave & étourdit (2.5s) + dégâts." },

	-- Mythic (3)
	{ id = "amaterasu_blaze", name = "Flammes Éternelles", shortTag = "FLAMME", rarity = "Mythic", colorHex = "#FF3B5C", cooldown = 10, kind = "Meteor", basePower = 7.80, perLevel = 0.95, ownedAtkBonus = 14.0, description = "Brasier draconique inexorable." },
	{ id = "rika_pure_love", name = "Désarmement Astral", shortTag = "ASTRAL", rarity = "Mythic", colorHex = "#C084FC", cooldown = 11, kind = "Nova", basePower = 8.20, perLevel = 1.00, ownedAtkBonus = 14.0, description = "Déflagration stellaire maximale." },
	{ id = "eternal_sanctuary", name = "Sanctuaire Régénérant", shortTag = "SANCT.", rarity = "Mythic", colorHex = "#2DF0E6", cooldown = 12, kind = "HealShield", basePower = 0.44, perLevel = 0.05, ownedAtkBonus = 14.0, description = "Soin majeur + Bouclier divin." },

	-- Secret (3)
	{ id = "domain_void", name = "Égide Immortelle", shortTag = "IMMORT.", rarity = "Secret", colorHex = "#FDE047", cooldown = 13, kind = "Invincible", basePower = 4.50, perLevel = 0.50, ownedAtkBonus = 22.0, description = "IMMORTEL • Invincible (4s) + Bouclier." },
	{ id = "kamehameha_ui", name = "Assaut Éclair Divin", shortTag = "BLITZ", rarity = "Secret", colorHex = "#A5F3FC", cooldown = 10, kind = "Haste", basePower = 9.80, perLevel = 1.20, ownedAtkBonus = 22.0, description = "IMMORTEL • Vitesse +45% (6s) & Foudre." },
	{ id = "bajrang_gun", name = "Chute Lune Cramoisie", shortTag = "LUNE", rarity = "Secret", colorHex = "#FF2E93", cooldown = 12, kind = "Meteor", basePower = 12.0, perLevel = 1.45, ownedAtkBonus = 22.0, description = "IMMORTEL • Impact lunaire colossal." },
} :: { Types.SkillDef }

function GameConfig.getSkillDef(id: string): Types.SkillDef?
	for _, s in GameConfig.SKILLS do
		if s.id == id then
			return s
		end
	end
	return nil
end

-- 5 Keyed Dungeons (IMG_4904: Porte d'Abîme + 4 Keyed Dungeons)
GameConfig.DUNGEONS = {
	{ id = "AbyssGate", name = "Porte d'Abîme", subtitle = "Boss Cerbère Inter-Serveurs", accentHex = "#8B5CF6", bossName = "Trio Cerbère Abyssal", bossColorHex = "#7C3AED", rewardKind = "Abyss", rewardSummary = "Diamants, Fruits & Pierres de Sceau" },
	{ id = "GoldMine", name = "Mine d'Or des Gobelins", subtitle = "Chasse au Voleur d'Or", accentHex = "#FFAD28", bossName = "Roi Gobelin Doré", bossColorHex = "#F5A623", rewardKind = "Gold", rewardSummary = "Gros pactole d'Or évolutif" },
	{ id = "LanternRuins", name = "Ruines de la Lanterne", subtitle = "Gardien des Charges", accentHex = "#FF7838", bossName = "Gardien de Braise", bossColorHex = "#E85630", rewardKind = "Charges", rewardSummary = "Charges de Lanterne massives" },
	{ id = "PetSanctum", name = "Sanctuaire Compagnons", subtitle = "Tickets d'Invocation Gacha", accentHex = "#48C774", bossName = "Ancien Totem Sylvestre", bossColorHex = "#3CB868", rewardKind = "Tickets", rewardSummary = "Tickets Compagnons & Sorts" },
	{ id = "RelicTower", name = "Relique de Flamme", subtitle = "Diamants & Runes du Temple", accentHex = "#B45CFF", bossName = "Archimage Chromatique", bossColorHex = "#A24AEF", rewardKind = "Relic", rewardSummary = "Diamants, Pierres & Équipement" },
} :: { Types.DungeonDef }

function GameConfig.getDungeonDef(id: Types.DungeonId): Types.DungeonDef?
	for _, d in GameConfig.DUNGEONS do
		if d.id == id then
			return d
		end
	end
	return nil
end

local DUNGEON_RATES: { [Types.DungeonId]: { hpRate: number, atkRate: number } } = {
	AbyssGate = { hpRate = 1.36, atkRate = 1.22 },
	GoldMine = { hpRate = 1.26, atkRate = 1.16 },
	LanternRuins = { hpRate = 1.28, atkRate = 1.17 },
	PetSanctum = { hpRate = 1.30, atkRate = 1.18 },
	RelicTower = { hpRate = 1.34, atkRate = 1.20 },
}

function GameConfig.getDungeonBossConfig(id: Types.DungeonId, tier: number): {
	name: string,
	colorHex: string,
	hp: number,
	atk: number,
	def: number,
	recommendedPower: number,
	rewardText: string,
}
	local def = GameConfig.getDungeonDef(id) :: Types.DungeonDef
	local rates = DUNGEON_RATES[id] or { hpRate = 1.28, atkRate = 1.18 }
	local scale = math.pow(rates.hpRate, tier - 1)
	local hp = math.floor(190 * scale)
	local atk = math.floor(18 * math.pow(rates.atkRate, tier - 1))
	local bossDef = math.floor(5 * math.pow(1.16, tier - 1))
	local recPower = math.floor(165 * math.pow(rates.hpRate - 0.04, tier - 1))

	local rewardText = ""
	if id == "AbyssGate" then
		rewardText = `+{65 + (tier - 1) * 18} 💎, +{45 + tier * 15} Fruits & +{1 + math.floor(tier / 2)} Pierres`
	elseif id == "GoldMine" then
		rewardText = `{math.floor(320 * math.pow(1.26, tier - 1))} Or`
	elseif id == "LanternRuins" then
		rewardText = `+{10 + (tier - 1) * 3} Charges de Lanterne`
	elseif id == "PetSanctum" then
		local tCount = 4 + (tier - 1) * 2
		rewardText = `+{tCount} T.Pets & +{tCount} T.Sorts`
	else
		local gems = 40 + (tier - 1) * 12
		rewardText = `+{gems} 💎 + Relique Rare+`
	end

	return {
		name = `{def.bossName} (P.{tier})`,
		colorHex = def.bossColorHex,
		hp = hp,
		atk = atk,
		def = bossDef,
		recommendedPower = recPower,
		rewardText = rewardText,
	}
end

-- Guided Onboarding (1..3) -> Auto-Stack Infinite Quests (#4+)
export type QuestTemplate = {
	kind: "forge" | "kill" | "petPull" | "skillPull" | "dungeon",
	target: number,
	label: string,
	reward: Types.RewardBundle,
	rewardText: string,
}

local ONBOARDING_QUESTS: { QuestTemplate } = {
	{ kind = "forge", target = 4, label = "Forger 4 équipements à la Lanterne", reward = { gold = 140, gems = 25 }, rewardText = "+140 Or & 25 💎" },
	{ kind = "kill", target = 6, label = "Vaincre 6 monstres d'Acte", reward = { lanternCharges = 8, petTickets = 4 }, rewardText = "+8 Charges & 4 T.Pets" },
	{ kind = "petPull", target = 5, label = "Invoquer 5 Compagnons Animés", reward = { skillTickets = 5, gems = 35 }, rewardText = "+5 T.Sorts & 35 💎" },
	{ kind = "skillPull", target = 5, label = "Invoquer 5 Sorts actifs", reward = { gold = 260, lanternCharges = 10 }, rewardText = "+260 Or & 10 Charges" },
	{ kind = "forge", target = 8, label = "Forger 8 nouveaux équipements", reward = { gems = 45, petTickets = 5 }, rewardText = "+45 💎 & 5 T.Pets" },
	{ kind = "dungeon", target = 1, label = "Vaincre 1 Boss de Donjon", reward = { gems = 55, lanternCharges = 12 }, rewardText = "+55 💎 & 12 Charges" },
	{ kind = "kill", target = 15, label = "Terrasser 15 monstres", reward = { petTickets = 6, skillTickets = 6 }, rewardText = "+6 T.Pets & 6 T.Sorts" },
	{ kind = "forge", target = 12, label = "Forger 12 objets supplémentaires", reward = { gold = 520, gems = 60 }, rewardText = "+520 Or & 60 💎" },
}

function GameConfig.getQuestTemplate(index: number): QuestTemplate
	if index <= #ONBOARDING_QUESTS then
		return ONBOARDING_QUESTS[index]
	end
	local cycle = (index - #ONBOARDING_QUESTS - 1) % 5
	local mult = 1 + math.floor((index - 1) / 5)
	local gemAmt = math.min(80, 25 + mult * 5)
	if cycle == 0 then
		local t = 8 + mult * 4
		return { kind = "kill", target = t, label = `Vaincre {t} monstres en Histoire`, reward = { gems = gemAmt, lanternCharges = 8 }, rewardText = `+{gemAmt} 💎 & 8 Charges` }
	elseif cycle == 1 then
		local t = 6 + mult * 3
		return { kind = "forge", target = t, label = `Forger {t} objets à la Lanterne`, reward = { petTickets = 4, gems = gemAmt }, rewardText = `+4 T.Pets & {gemAmt} 💎` }
	elseif cycle == 2 then
		local t = 5 + mult
		return { kind = "petPull", target = t, label = `Invoquer {t} Compagnons`, reward = { skillTickets = 4, gold = 240 * mult }, rewardText = `+4 T.Sorts & {240 * mult} Or` }
	elseif cycle == 3 then
		local t = 5 + mult
		return { kind = "skillPull", target = t, label = `Invoquer {t} Sorts actifs`, reward = { lanternCharges = 10, gems = gemAmt }, rewardText = `+10 Charges & {gemAmt} 💎` }
	else
		local t = math.max(1, math.min(3, math.floor(mult / 2) + 1))
		return { kind = "dungeon", target = t, label = `Terminer {t} Donjon(s)`, reward = { gems = gemAmt + 15, lanternCharges = 10 }, rewardText = `+{gemAmt + 15} 💎 & 10 Charges` }
	end
end

-- 6 Parallel Cumulative Milestone Tracks
GameConfig.MILESTONE_TRACKS = {
	{ id = "kills", title = "Chasseur de Monstres", verb = "ennemis vaincus", baseTarget = 30, targetGrowth = 1.50 },
	{ id = "forges", title = "Maître Forgeron", verb = "forges effectuées", baseTarget = 25, targetGrowth = 1.48 },
	{ id = "petPulls", title = "Invocateur d'Animés", verb = "invocations Pets", baseTarget = 20, targetGrowth = 1.45 },
	{ id = "skillPulls", title = "Archimage des Sorts", verb = "invocations Sorts", baseTarget = 20, targetGrowth = 1.45 },
	{ id = "dungeonClears", title = "Conquérant des Donjons", verb = "donjons terminés", baseTarget = 3, targetGrowth = 1.48 },
	{ id = "stages", title = "Conquête des Actes", verb = "stages franchis", baseTarget = 10, targetGrowth = 1.40 },
} :: { MilestoneTrackDef }

function GameConfig.getMilestoneTierDef(trackId: string, tier: number): MilestoneTierDef
	local def: MilestoneTrackDef? = nil
	for _, m in GameConfig.MILESTONE_TRACKS do
		if m.id == trackId then
			def = m
			break
		end
	end
	local base = if def then def.baseTarget else 25
	local growth = if def then def.targetGrowth else 1.45
	local target = math.floor(base * math.pow(growth, math.max(0, tier - 1)))
	local gems = math.min(110, 20 + tier * 10)
	if trackId == "kills" then
		local gold = 220 * tier
		return { target = target, reward = { gems = gems, gold = gold }, rewardText = `+{gems} 💎 & {gold} Or` }
	elseif trackId == "forges" then
		return { target = target, reward = { gems = gems, lanternCharges = 10 + tier * 2 }, rewardText = `+{gems} 💎 & {10 + tier * 2} Chg` }
	elseif trackId == "petPulls" then
		return { target = target, reward = { gems = gems, petTickets = 4 + tier }, rewardText = `+{gems} 💎 & {4 + tier} T.Pets` }
	elseif trackId == "skillPulls" then
		return { target = target, reward = { gems = gems, skillTickets = 4 + tier }, rewardText = `+{gems} 💎 & {4 + tier} T.Sorts` }
	elseif trackId == "dungeonClears" then
		return { target = target, reward = { gems = gems + 15, keys = 1 }, rewardText = `+{gems + 15} 💎 & +1 Clé` }
	else
		return { target = target, reward = { gems = gems + 20, petTickets = 3, skillTickets = 3 }, rewardText = `+{gems + 20} 💎 & 3 T.P/S` }
	end
end

-- 30-Tier Seasonal Battle Pass (IMG_4952 + 20 Extra Repeat Chests post-30)
GameConfig.PASS_EXTRA_STEP_XP = 100
GameConfig.PASS_EXTRA_MAX = 20
GameConfig.BATTLE_PASS_TIERS = {} :: { Types.PassTierDef }
for tier = 1, 30 do
	local freeReward: Types.RewardBundle = {
		gold = 220 * tier,
		lanternCharges = if tier % 2 == 1 then 8 + tier else nil,
		petTickets = if tier == 30 then 15 elseif tier % 2 == 0 then 3 + math.floor(tier / 4) else nil,
		gems = if tier == 30 then 250 elseif tier % 5 == 0 then 80 + tier * 3 else nil,
	}
	local premiumReward: Types.RewardBundle = {
		gems = if tier == 30 then 600 else 70 + tier * 15,
		petTickets = if tier == 30 then 20 else 4,
		skillTickets = if tier == 30 then 20 else 4,
		keys = if tier % 3 == 0 then 2 else nil,
	}
	table.insert(GameConfig.BATTLE_PASS_TIERS, {
		tier = tier,
		xpRequired = math.floor(90 * tier + 22 * tier * tier),
		freeReward = freeReward,
		premiumReward = premiumReward,
		freePetId = if tier == 20 then "itachi" else nil,
		premiumPetId = if tier == 20 then "luffy_g5" else nil,
	})
end

function GameConfig.rollRarityFromWeights(weights: { [string]: number }, luckBonus: number?): Types.RarityId
	local bonus = luckBonus or 0
	local total = 0
	local adjusted: { [Types.RarityId]: number } = {}
	for _, r in GameConfig.RARITY_ORDER do
		local w = weights[r] or 0
		if w > 0 and GameConfig.RARITIES[r].order >= 3 then
			w = math.floor(w * (1 + bonus))
		end
		adjusted[r] = w
		total += w
	end
	if total <= 0 then
		return "Common"
	end
	local roll = math.random(1, total)
	local acc = 0
	for _, r in GameConfig.RARITY_ORDER do
		acc += adjusted[r]
		if roll <= acc then
			return r
		end
	end
	return "Common"
end

-- 28 Hero Classes on 6 Tiers (Guerrier = Tank/Contre, Archer = Esquive/Combo/Vitesse, Mage = Sorts/Crit)
GameConfig.CLASSES = {
	-- Tier 1 (Lv.1)
	{ id = "novice", name = "Champi Novice", branch = "Novice", tier = 1, parentId = nil, minLevel = 1, goldCost = 0, colorHex = "#9CA8B8", description = "Aventurier polyvalent. Choisissez Guerrier, Archer ou Mage au Niv.15.", passiveKind = "None", passiveName = "Cœur Vaillant", passiveDesc = "Équilibre toutes les statistiques de base.", atkMult = 1.0, hpMult = 1.0, defMult = 1.0, critBonus = 0, comboBonus = 0, counterBonus = 0, dodgeBonus = 0, critDmgBonus = 0, skillDmgMult = 1.0, atkSpeedMult = 1.0, skillCdMult = 1.0 },

	-- Tier 2 (Lv.15 - 500 Or)
	{ id = "warrior", name = "Guerrier Champi", branch = "Warrior", tier = 2, parentId = "novice", minLevel = 15, goldCost = 500, colorHex = "#FF6B57", description = "+30% PV, +35% DEF, +14% Contre", passiveKind = "CounterWave", passiveName = "Riposte Lourde", passiveDesc = "Les contre-attaques infligent +35% dégâts.", atkMult = 1.12, hpMult = 1.30, defMult = 1.35, critBonus = 2, comboBonus = 0, counterBonus = 14, dodgeBonus = 2, critDmgBonus = 0.05, skillDmgMult = 1.05, atkSpeedMult = 1.02, skillCdMult = 0.98 },
	{ id = "archer", name = "Archer Champi", branch = "Archer", tier = 2, parentId = "novice", minLevel = 15, goldCost = 500, colorHex = "#49C96D", description = "+10% Esquive, +20% Vitesse, +14% Combo", passiveKind = "RapidCombo", passiveName = "Salve Rapide", passiveDesc = "30% de chance de double combo rapide.", atkMult = 1.16, hpMult = 1.04, defMult = 1.0, critBonus = 6, comboBonus = 14, counterBonus = 0, dodgeBonus = 10, critDmgBonus = 0.10, skillDmgMult = 1.05, atkSpeedMult = 1.20, skillCdMult = 0.96 },
	{ id = "mage", name = "Mage Champi", branch = "Mage", tier = 2, parentId = "novice", minLevel = 15, goldCost = 500, colorHex = "#5A9BFF", description = "+42% Sorts, +10% Crit, -14% CD", passiveKind = "ArcaneEcho", passiveName = "Écho Arcanique", passiveDesc = "25% de chance d'amplifier un sort (+45%).", atkMult = 1.10, hpMult = 1.08, defMult = 1.04, critBonus = 10, comboBonus = 0, counterBonus = 0, dodgeBonus = 3, critDmgBonus = 0.14, skillDmgMult = 1.42, atkSpeedMult = 1.04, skillCdMult = 0.86 },

	-- Tier 3 (Lv.30 - 3,000 Or)
	{ id = "berserker", name = "Berserker Hache", branch = "Warrior", tier = 3, parentId = "warrior", minLevel = 30, goldCost = 3000, colorHex = "#FF3B5C", description = "+38% ATK, +22% Contre, +14% Crit", passiveKind = "CounterWave", passiveName = "Fureur Sanglante", passiveDesc = "Ripostes +35% dégâts & pression.", atkMult = 1.38, hpMult = 1.42, defMult = 1.38, critBonus = 14, comboBonus = 0, counterBonus = 22, dodgeBonus = 4, critDmgBonus = 0.20, skillDmgMult = 1.15, atkSpeedMult = 1.10, skillCdMult = 0.94 },
	{ id = "paladin", name = "Paladin Sacré", branch = "Warrior", tier = 3, parentId = "warrior", minLevel = 30, goldCost = 3000, colorHex = "#FFAD28", description = "+65% PV, +65% DEF, Bouclier auto", passiveKind = "AegisGuard", passiveName = "Égide Sacrée", passiveDesc = "Bouclier de 6% PV max tous les 4 coups subis.", atkMult = 1.24, hpMult = 1.65, defMult = 1.65, critBonus = 6, comboBonus = 6, counterBonus = 20, dodgeBonus = 4, critDmgBonus = 0.10, skillDmgMult = 1.20, atkSpeedMult = 1.04, skillCdMult = 0.90 },
	{ id = "crossbow", name = "Arbalétrier Plume", branch = "Archer", tier = 3, parentId = "archer", minLevel = 30, goldCost = 3000, colorHex = "#2EE6A8", description = "+16% Esquive, +34% Vitesse, +26% Combo", passiveKind = "RapidCombo", passiveName = "Pluie de Carreaux", passiveDesc = "30% de double combo instantané.", atkMult = 1.28, hpMult = 1.14, defMult = 1.08, critBonus = 10, comboBonus = 26, counterBonus = 0, dodgeBonus = 16, critDmgBonus = 0.15, skillDmgMult = 1.15, atkSpeedMult = 1.34, skillCdMult = 0.92 },
	{ id = "sniper", name = "Tireur d'Élite", branch = "Archer", tier = 3, parentId = "archer", minLevel = 30, goldCost = 3000, colorHex = "#FFD147", description = "+18% Esquive, +24% Crit, Perce-DEF", passiveKind = "LethalCrit", passiveName = "Tir Perforant", passiveDesc = "Critiques ignorent 50% DEF ennemie.", atkMult = 1.36, hpMult = 1.12, defMult = 1.08, critBonus = 24, comboBonus = 12, counterBonus = 0, dodgeBonus = 18, critDmgBonus = 0.35, skillDmgMult = 1.20, atkSpeedMult = 1.22, skillCdMult = 0.92 },
	{ id = "prophet", name = "Prophète Astral", branch = "Mage", tier = 3, parentId = "mage", minLevel = 30, goldCost = 3000, colorHex = "#B45CFF", description = "+82% Sorts, +16% Crit, -26% CD", passiveKind = "ArcaneEcho", passiveName = "Résonance Astrale", passiveDesc = "25% d'amplification sort (+45%).", atkMult = 1.24, hpMult = 1.22, defMult = 1.15, critBonus = 16, comboBonus = 4, counterBonus = 0, dodgeBonus = 5, critDmgBonus = 0.22, skillDmgMult = 1.82, atkSpeedMult = 1.08, skillCdMult = 0.74 },
	{ id = "pyromancer", name = "Pyromancien Solaire", branch = "Mage", tier = 3, parentId = "mage", minLevel = 30, goldCost = 3000, colorHex = "#FF6E40", description = "+72% Sorts, +20% Crit, Brûlure", passiveKind = "SolarBurn", passiveName = "Braise Solaire", passiveDesc = "Brûle la cible selon Dégâts Sorts.", atkMult = 1.30, hpMult = 1.18, defMult = 1.12, critBonus = 20, comboBonus = 4, counterBonus = 0, dodgeBonus = 5, critDmgBonus = 0.30, skillDmgMult = 1.72, atkSpeedMult = 1.10, skillCdMult = 0.78 },

	-- Tier 4 (Lv.50 - 15,000 Or)
	{ id = "warlord", name = "Seigneur de Guerre", branch = "Warrior", tier = 4, parentId = "berserker", minLevel = 50, goldCost = 15000, colorHex = "#E11D48", description = "+72% ATK, +30% Contre, +20% Crit", passiveKind = "CounterWave", passiveName = "Choc de Bataille", passiveDesc = "Ripostes amplifiées +35% & Crit lourd.", atkMult = 1.72, hpMult = 1.70, defMult = 1.60, critBonus = 20, comboBonus = 4, counterBonus = 30, dodgeBonus = 6, critDmgBonus = 0.35, skillDmgMult = 1.30, atkSpeedMult = 1.18, skillCdMult = 0.88 },
	{ id = "templar", name = "Templier Céleste", branch = "Warrior", tier = 4, parentId = "paladin", minLevel = 50, goldCost = 15000, colorHex = "#F59E0B", description = "+115% PV, +110% DEF, Rempart", passiveKind = "AegisGuard", passiveName = "Bastion Béni", passiveDesc = "Bouclier périodique 6% PV max.", atkMult = 1.48, hpMult = 2.15, defMult = 2.10, critBonus = 10, comboBonus = 10, counterBonus = 28, dodgeBonus = 6, critDmgBonus = 0.20, skillDmgMult = 1.38, atkSpeedMult = 1.10, skillCdMult = 0.84 },
	{ id = "windrunner", name = "Coureur des Vents", branch = "Archer", tier = 4, parentId = "crossbow", minLevel = 50, goldCost = 15000, colorHex = "#10B981", description = "+22% Esquive, +50% Vit, +36% Combo", passiveKind = "RapidCombo", passiveName = "Rafale Tempête", passiveDesc = "Double combo fréquent très rapide.", atkMult = 1.58, hpMult = 1.35, defMult = 1.25, critBonus = 16, comboBonus = 36, counterBonus = 0, dodgeBonus = 22, critDmgBonus = 0.28, skillDmgMult = 1.30, atkSpeedMult = 1.50, skillCdMult = 0.86 },
	{ id = "deadeye", name = "Œil de Faucon", branch = "Archer", tier = 4, parentId = "sniper", minLevel = 50, goldCost = 15000, colorHex = "#FACC15", description = "+24% Esquive, +34% Crit, +55% CritDMG", passiveKind = "LethalCrit", passiveName = "Exécution Fatale", passiveDesc = "Crits percent 50% DEF adverse.", atkMult = 1.68, hpMult = 1.32, defMult = 1.22, critBonus = 34, comboBonus = 18, counterBonus = 0, dodgeBonus = 24, critDmgBonus = 0.55, skillDmgMult = 1.35, atkSpeedMult = 1.34, skillCdMult = 0.86 },
	{ id = "chronomancer", name = "Chronomancien", branch = "Mage", tier = 4, parentId = "prophet", minLevel = 50, goldCost = 15000, colorHex = "#A855F7", description = "+130% Sorts, +22% Crit, -35% CD", passiveKind = "ArcaneEcho", passiveName = "Distorsion Temporelle", passiveDesc = "Sorts fréquents avec Écho +45%.", atkMult = 1.48, hpMult = 1.48, defMult = 1.36, critBonus = 22, comboBonus = 8, counterBonus = 0, dodgeBonus = 7, critDmgBonus = 0.35, skillDmgMult = 2.30, atkSpeedMult = 1.16, skillCdMult = 0.65 },
	{ id = "archmage", name = "Archimage Ignis", branch = "Mage", tier = 4, parentId = "pyromancer", minLevel = 50, goldCost = 15000, colorHex = "#FB7185", description = "+120% Sorts, +28% Crit, Brûlure", passiveKind = "SolarBurn", passiveName = "Cœur de Magma", passiveDesc = "Brûlure solaire sur chaque coup.", atkMult = 1.58, hpMult = 1.44, defMult = 1.32, critBonus = 28, comboBonus = 8, counterBonus = 0, dodgeBonus = 7, critDmgBonus = 0.48, skillDmgMult = 2.20, atkSpeedMult = 1.18, skillCdMult = 0.70 },

	-- Tier 5 (Lv.75 - 65,000 Or)
	{ id = "titan_slayer", name = "Pourfendeur Titans", branch = "Warrior", tier = 5, parentId = "warlord", minLevel = 75, goldCost = 65000, colorHex = "#BE123C", description = "+125% ATK, +38% Contre, +26% Crit", passiveKind = "CounterWave", passiveName = "Fendeur d'Acier", passiveDesc = "Ripostes dévastatrices +35%.", atkMult = 2.25, hpMult = 2.15, defMult = 1.95, critBonus = 26, comboBonus = 8, counterBonus = 38, dodgeBonus = 8, critDmgBonus = 0.55, skillDmgMult = 1.55, atkSpeedMult = 1.26, skillCdMult = 0.82 },
	{ id = "aegis_sovereign", name = "Souverain Égide", branch = "Warrior", tier = 5, parentId = "templar", minLevel = 75, goldCost = 65000, colorHex = "#D97706", description = "+180% PV, +175% DEF, Bouclier", passiveKind = "AegisGuard", passiveName = "Forteresse Vivante", passiveDesc = "Bouclier protecteur régulier.", atkMult = 1.88, hpMult = 2.80, defMult = 2.75, critBonus = 14, comboBonus = 14, counterBonus = 36, dodgeBonus = 8, critDmgBonus = 0.35, skillDmgMult = 1.65, atkSpeedMult = 1.16, skillCdMult = 0.78 },
	{ id = "tempest_phantom", name = "Fantôme Tempête", branch = "Archer", tier = 5, parentId = "windrunner", minLevel = 75, goldCost = 65000, colorHex = "#06B6D4", description = "+28% Esquive, +68% Vit, +44% Combo", passiveKind = "RapidCombo", passiveName = "Mirage Éclair", passiveDesc = "Enchaînements fulgurants.", atkMult = 2.05, hpMult = 1.65, defMult = 1.50, critBonus = 22, comboBonus = 44, counterBonus = 0, dodgeBonus = 28, critDmgBonus = 0.45, skillDmgMult = 1.55, atkSpeedMult = 1.68, skillCdMult = 0.80 },
	{ id = "astral_marksman", name = "Chasseur Astral", branch = "Archer", tier = 5, parentId = "deadeye", minLevel = 75, goldCost = 65000, colorHex = "#EAB308", description = "+30% Esquive, +42% Crit, +80% CritDMG", passiveKind = "LethalCrit", passiveName = "Flèche Stellaire", passiveDesc = "Crits percent 50% DEF ennemie.", atkMult = 2.15, hpMult = 1.60, defMult = 1.48, critBonus = 42, comboBonus = 24, counterBonus = 0, dodgeBonus = 30, critDmgBonus = 0.80, skillDmgMult = 1.60, atkSpeedMult = 1.45, skillCdMult = 0.80 },
	{ id = "time_weaver", name = "Tisseur Temps", branch = "Mage", tier = 5, parentId = "chronomancer", minLevel = 75, goldCost = 65000, colorHex = "#8B5CF6", description = "+200% Sorts, +28% Crit, -42% CD", passiveKind = "ArcaneEcho", passiveName = "Boucle Infinie", passiveDesc = "Échos arcaniques à +45%.", atkMult = 1.88, hpMult = 1.82, defMult = 1.65, critBonus = 28, comboBonus = 12, counterBonus = 0, dodgeBonus = 9, critDmgBonus = 0.50, skillDmgMult = 3.00, atkSpeedMult = 1.24, skillCdMult = 0.58 },
	{ id = "solar_emperor", name = "Empereur Solaire", branch = "Mage", tier = 5, parentId = "archmage", minLevel = 75, goldCost = 65000, colorHex = "#F97316", description = "+185% Sorts, +36% Crit, Brûlure", passiveKind = "SolarBurn", passiveName = "Couronne Solaire", passiveDesc = "Brûlures solaires massives.", atkMult = 2.00, hpMult = 1.78, defMult = 1.60, critBonus = 36, comboBonus = 12, counterBonus = 0, dodgeBonus = 9, critDmgBonus = 0.68, skillDmgMult = 2.85, atkSpeedMult = 1.26, skillCdMult = 0.62 },

	-- Tier 6 (Lv.100 - 250,000 Or — Ascension Ultime)
	{ id = "god_of_war", name = "Dieu de Guerre", branch = "Warrior", tier = 6, parentId = "titan_slayer", minLevel = 100, goldCost = 250000, colorHex = "#FF2E63", description = "+200% ATK, +46% Contre, +34% Crit", passiveKind = "CounterWave", passiveName = "Colère Divine", passiveDesc = "Ripostes divines implacables.", atkMult = 3.00, hpMult = 2.75, defMult = 2.45, critBonus = 34, comboBonus = 12, counterBonus = 46, dodgeBonus = 10, critDmgBonus = 0.85, skillDmgMult = 1.90, atkSpeedMult = 1.36, skillCdMult = 0.76 },
	{ id = "immortal_bastion", name = "Citadelle Immort.", branch = "Warrior", tier = 6, parentId = "aegis_sovereign", minLevel = 100, goldCost = 250000, colorHex = "#FACC15", description = "+265% PV, +260% DEF, Bouclier", passiveKind = "AegisGuard", passiveName = "Sanctuaire Absolu", passiveDesc = "Bouclier constant & défense.", atkMult = 2.40, hpMult = 3.65, defMult = 3.60, critBonus = 18, comboBonus = 18, counterBonus = 45, dodgeBonus = 10, critDmgBonus = 0.55, skillDmgMult = 2.00, atkSpeedMult = 1.24, skillCdMult = 0.72 },
	{ id = "celestial_gale", name = "Ouragan Céleste", branch = "Archer", tier = 6, parentId = "tempest_phantom", minLevel = 100, goldCost = 250000, colorHex = "#22D3EE", description = "+36% Esquive, +88% Vit, +54% Combo", passiveKind = "RapidCombo", passiveName = "Vitesse Lumière", passiveDesc = "Combo infini ultra rapide.", atkMult = 2.75, hpMult = 2.10, defMult = 1.90, critBonus = 28, comboBonus = 54, counterBonus = 0, dodgeBonus = 36, critDmgBonus = 0.70, skillDmgMult = 1.90, atkSpeedMult = 1.88, skillCdMult = 0.74 },
	{ id = "void_piercer", name = "Perce-Néant", branch = "Archer", tier = 6, parentId = "astral_marksman", minLevel = 100, goldCost = 250000, colorHex = "#FFF07A", description = "+38% Esquive, +52% Crit, +110% CritDMG", passiveKind = "LethalCrit", passiveName = "Jugement du Néant", passiveDesc = "Perce 50% DEF sur chaque crit.", atkMult = 2.90, hpMult = 2.00, defMult = 1.85, critBonus = 52, comboBonus = 30, counterBonus = 0, dodgeBonus = 38, critDmgBonus = 1.10, skillDmgMult = 1.95, atkSpeedMult = 1.58, skillCdMult = 0.74 },
	{ id = "eternal_oracle", name = "Oracle Éternel", branch = "Mage", tier = 6, parentId = "time_weaver", minLevel = 100, goldCost = 250000, colorHex = "#C084FC", description = "+295% Sorts, +38% Crit, -48% CD", passiveKind = "ArcaneEcho", passiveName = "Omniscience", passiveDesc = "Sorts quasi-continus +45%.", atkMult = 2.45, hpMult = 2.30, defMult = 2.05, critBonus = 38, comboBonus = 16, counterBonus = 0, dodgeBonus = 12, critDmgBonus = 0.75, skillDmgMult = 3.95, atkSpeedMult = 1.32, skillCdMult = 0.52 },
	{ id = "nova_deity", name = "Déité Supernova", branch = "Mage", tier = 6, parentId = "solar_emperor", minLevel = 100, goldCost = 250000, colorHex = "#FF6E40", description = "+275% Sorts, +46% Crit, Supernova", passiveKind = "SolarBurn", passiveName = "Feu Cosmique", passiveDesc = "Incinère chaque frappe.", atkMult = 2.65, hpMult = 2.25, defMult = 2.00, critBonus = 46, comboBonus = 16, counterBonus = 0, dodgeBonus = 12, critDmgBonus = 1.00, skillDmgMult = 3.75, atkSpeedMult = 1.35, skillCdMult = 0.56 },

	-- === Branche Dompteur / Tamer (IMG_4902) ===
	{ id = "tamer", name = "Dompteur", branch = "Tamer", tier = 2, parentId = "novice", minLevel = 15, goldCost = 800, colorHex = "#10B981", description = "+18% ATK, +28% Dég.Compagnons", passiveKind = "BeastTamer", passiveName = "Lien Sauvage", passiveDesc = "Renforce vos compagnons de 28% et restaure 1% PV.", atkMult = 1.18, hpMult = 1.24, defMult = 1.18, critBonus = 7, comboBonus = 10, counterBonus = 6, dodgeBonus = 8, critDmgBonus = 0.15, skillDmgMult = 1.20, atkSpeedMult = 1.15, skillCdMult = 0.94 },
	{ id = "spirit_channeler", name = "Canaliseur d'Esprits", branch = "Tamer", tier = 3, parentId = "tamer", minLevel = 30, goldCost = 3500, colorHex = "#22D3EE", description = "+42% ATK, +50% Dég.Pets, +14% Combo", passiveKind = "BeastTamer", passiveName = "Choeur Spirituel", passiveDesc = "Compagnons +50% dégâts & frappes bonus.", atkMult = 1.42, hpMult = 1.48, defMult = 1.36, critBonus = 12, comboBonus = 14, counterBonus = 10, dodgeBonus = 12, critDmgBonus = 0.25, skillDmgMult = 1.45, atkSpeedMult = 1.24, skillCdMult = 0.88 },
	{ id = "soul_hunter", name = "Chasseur d'Âmes", branch = "Tamer", tier = 4, parentId = "spirit_channeler", minLevel = 50, goldCost = 18000, colorHex = "#A855F7", description = "+85% ATK, +80% Dég.Pets, Lanterne Spirituelle", passiveKind = "BeastTamer", passiveName = "Chasse Spectrale", passiveDesc = "Compagnons +80% dégâts & drain d'âme.", atkMult = 1.85, hpMult = 1.80, defMult = 1.65, critBonus = 18, comboBonus = 20, counterBonus = 14, dodgeBonus = 16, critDmgBonus = 0.40, skillDmgMult = 1.85, atkSpeedMult = 1.32, skillCdMult = 0.82 },
	{ id = "beastsoul_master", name = "Maître Âme-Bête", branch = "Tamer", tier = 5, parentId = "soul_hunter", minLevel = 75, goldCost = 75000, colorHex = "#34D399", description = "+125% ATK, +115% Dég.Pets, Fureur Meute", passiveKind = "BeastTamer", passiveName = "Appel de la Meute", passiveDesc = "Compagnons +115% dégâts & vitesse +15%.", atkMult = 2.25, hpMult = 2.15, defMult = 1.95, critBonus = 24, comboBonus = 26, counterBonus = 18, dodgeBonus = 20, critDmgBonus = 0.58, skillDmgMult = 2.25, atkSpeedMult = 1.42, skillCdMult = 0.76 },
	{ id = "beastmaster", name = "Roi des Bêtes", branch = "Tamer", tier = 6, parentId = "beastsoul_master", minLevel = 100, goldCost = 250000, colorHex = "#F59E0B", description = "+165% ATK, +160% Dég.Pets, Souverain Meute", passiveKind = "BeastTamer", passiveName = "Pacte Souverain", passiveDesc = "Compagnons +160% dégâts & soin 3%/proc.", atkMult = 2.65, hpMult = 2.50, defMult = 2.20, critBonus = 32, comboBonus = 34, counterBonus = 24, dodgeBonus = 24, critDmgBonus = 0.80, skillDmgMult = 2.75, atkSpeedMult = 1.52, skillCdMult = 0.70 },
} :: { Types.ClassDef }

local classById: { [string]: Types.ClassDef } = {}
for _, c in GameConfig.CLASSES do
	classById[c.id] = c
end

function GameConfig.getClassDef(id: Types.ClassId): Types.ClassDef
	return classById[id] or GameConfig.CLASSES[1]
end

function GameConfig.isValidClassId(id: string): boolean
	return classById[id] ~= nil
end

function GameConfig.getClassChildren(id: Types.ClassId): { Types.ClassDef }
	local out: { Types.ClassDef } = {}
	for _, c in GameConfig.CLASSES do
		if c.parentId == id then
			table.insert(out, c)
		end
	end
	return out
end

function GameConfig.getClassAncestors(id: Types.ClassId): { Types.ClassDef }
	local chain: { Types.ClassDef } = {}
	local cur: Types.ClassDef? = classById[id]
	while cur and cur.parentId do
		local parent = classById[cur.parentId]
		if not parent then
			break
		end
		table.insert(chain, 1, parent)
		cur = parent
	end
	return chain
end

function GameConfig.getAvailablePromotions(currentId: Types.ClassId, level: number): { Types.ClassDef }
	local out: { Types.ClassDef } = {}
	for _, c in GameConfig.CLASSES do
		if c.parentId == currentId and level >= c.minLevel then
			table.insert(out, c)
		end
	end
	return out
end

return GameConfig
