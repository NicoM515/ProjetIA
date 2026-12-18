--!strict
-- Shared Manor Hub Configuration & Pure Bonus Calculation (Farm, Mine, Prayer Statue, Tech Park)

local Types = require(script.Parent.Types)

local ManorConfig = {}

ManorConfig.FARM_PLOT_COUNT = 6
ManorConfig.MINE_ROWS = 5
ManorConfig.MINE_COLS = 6
ManorConfig.MAX_PICKAXES = 50
ManorConfig.PICKAXE_REGEN_SEC = 60
ManorConfig.MAX_TECH_LEVEL = 20

export type SeedDef = {
	id: string,
	name: string,
	duration: number,
	fruits: number,
	gold: number,
	lanternCharges: number,
	gems: number,
	colorHex: string,
}

ManorConfig.SEEDS = {
	{
		id = "radish",
		name = "Radis Magique",
		duration = 15,
		fruits = 8,
		gold = 75,
		lanternCharges = 1,
		gems = 0,
		colorHex = "#FFB92E",
	},
	{
		id = "berry",
		name = "Baie Émeraude",
		duration = 45,
		fruits = 20,
		gold = 180,
		lanternCharges = 2,
		gems = 4,
		colorHex = "#34D399",
	},
	{
		id = "pumpkin",
		name = "Citrouille Royale",
		duration = 90,
		fruits = 40,
		gold = 420,
		lanternCharges = 4,
		gems = 10,
		colorHex = "#C084FC",
	},
} :: { SeedDef }

ManorConfig.MAX_DAILY_STEALS = 5
ManorConfig.WORK_DURATION_SEC = 60
ManorConfig.WORK_REWARD_FRUITS = 35
ManorConfig.WORK_REWARD_PICKAXES = 2

export type NeighborFarmDef = {
	name: string,
	scarecrowLevel: number,
	fruitsStock: number,
}

ManorConfig.NPC_FARM_NEIGHBORS = {
	{ name = "Ferme de Mycelia", scarecrowLevel = 1, fruitsStock = 65 },
	{ name = "Jardin de Spore", scarecrowLevel = 2, fruitsStock = 85 },
	{ name = "Potager Amanite", scarecrowLevel = 3, fruitsStock = 110 },
	{ name = "Verger FanziFR", scarecrowLevel = 4, fruitsStock = 140 },
	{ name = "Domaine Bolex", scarecrowLevel = 5, fruitsStock = 175 },
} :: { NeighborFarmDef }

function ManorConfig.getSeedDef(seedId: string?): SeedDef?
	if not seedId then
		return nil
	end
	for _, s in ManorConfig.SEEDS do
		if s.id == seedId then
			return s
		end
	end
	return nil
end

export type TechNodeDef = {
	id: string,
	name: string,
	stat: "atkPct" | "hpPct" | "critPct" | "atkSpeedPct" | "goldPct" | "skillDmgPct",
	perLevel: number,
	baseOre: number,
	oreStep: number,
	baseGold: number,
	goldStep: number,
	desc: string,
}

ManorConfig.TECH_NODES = {
	{
		id = "tech_atk",
		name = "Forge Atomique",
		stat = "atkPct",
		perLevel = 4,
		baseOre = 6,
		oreStep = 4,
		baseGold = 120,
		goldStep = 80,
		desc = "+4% ATQ globale / niv.",
	},
	{
		id = "tech_hp",
		name = "Serre Vitale",
		stat = "hpPct",
		perLevel = 5,
		baseOre = 6,
		oreStep = 4,
		baseGold = 120,
		goldStep = 80,
		desc = "+5% PV globaux / niv.",
	},
	{
		id = "tech_crit",
		name = "Optique Précision",
		stat = "critPct",
		perLevel = 1.5,
		baseOre = 8,
		oreStep = 5,
		baseGold = 180,
		goldStep = 100,
		desc = "+1.5% Critique / niv.",
	},
	{
		id = "tech_speed",
		name = "Turbine Mycélium",
		stat = "atkSpeedPct",
		perLevel = 2,
		baseOre = 8,
		oreStep = 5,
		baseGold = 180,
		goldStep = 100,
		desc = "+2% Vitesse d'attaque / niv.",
	},
	{
		id = "tech_gold",
		name = "Alchimie Dorée",
		stat = "goldPct",
		perLevel = 6,
		baseOre = 5,
		oreStep = 3,
		baseGold = 100,
		goldStep = 70,
		desc = "+6% Or des combats / niv.",
	},
	{
		id = "tech_skill",
		name = "Réacteur Astral",
		stat = "skillDmgPct",
		perLevel = 5,
		baseOre = 8,
		oreStep = 5,
		baseGold = 200,
		goldStep = 120,
		desc = "+5% Dégâts des Sorts / niv.",
	},
} :: { TechNodeDef }

function ManorConfig.getTechDef(techId: string): TechNodeDef?
	for _, t in ManorConfig.TECH_NODES do
		if t.id == techId then
			return t
		end
	end
	return nil
end

function ManorConfig.getTechCost(def: TechNodeDef, currentLevel: number): (number, number)
	local oreCost = def.baseOre + currentLevel * def.oreStep
	local goldCost = def.baseGold + currentLevel * def.goldStep
	return oreCost, goldCost
end

function ManorConfig.getScarecrowCost(level: number): number
	return 15 + (level - 1) * 14
end

function ManorConfig.getPrayCost(lockedCount: number): number
	return 10 + lockedCount * 5
end

function ManorConfig.getStatueXpNeeded(level: number): number
	return 40 + (level - 1) * 25
end

export type PrayerGradeDef = {
	id: string,
	order: number,
	hex: string,
	bgHex: string,
	mult: number,
	minStatueLv: number,
}

ManorConfig.PRAYER_GRADES = {
	{ id = "B", order = 1, hex = "#D8B4FE", bgHex = "#EFE2CA", mult = 1.0, minStatueLv = 1 },
	{ id = "A", order = 2, hex = "#FDE047", bgHex = "#F5E6C8", mult = 1.45, minStatueLv = 1 },
	{ id = "S", order = 3, hex = "#FB923C", bgHex = "#F59E0B", mult = 2.15, minStatueLv = 1 },
	{ id = "SS", order = 4, hex = "#F97316", bgHex = "#EA580C", mult = 3.0, minStatueLv = 2 },
	{ id = "SSS", order = 5, hex = "#EF4444", bgHex = "#DC2626", mult = 4.1, minStatueLv = 3 },
	{ id = "SSS+", order = 6, hex = "#EC4899", bgHex = "#BE185D", mult = 5.4, minStatueLv = 5 },
} :: { PrayerGradeDef }

function ManorConfig.getGradeInfo(gradeId: string?): PrayerGradeDef
	for _, g in ManorConfig.PRAYER_GRADES do
		if g.id == gradeId then
			return g
		end
	end
	return ManorConfig.PRAYER_GRADES[1]
end

function ManorConfig.gradeFromRarity(rarity: string?): string
	if rarity == "Rare" then
		return "A"
	elseif rarity == "Epic" then
		return "S"
	elseif rarity == "Legendary" then
		return "SS"
	elseif rarity == "Mythic" then
		return "SSS"
	end
	return "B"
end

ManorConfig.STAT_LABELS = {
	atkPct = "ATQ",
	hpPct = "PV",
	defPct = "DEF",
	critPct = "Crit",
	comboPct = "Combo",
	skillDmgPct = "Sorts",
} :: { [string]: string }

export type ManorBonuses = {
	atkPct: number,
	hpPct: number,
	defPct: number,
	critPct: number,
	comboPct: number,
	skillDmgPct: number,
	atkSpeedBonus: number,
	goldPct: number,
	harvestMult: number,
}

function ManorConfig.countReadyCrops(manor: Types.ManorState?, nowUnix: number?): number
	if not manor or not manor.farmPlots then
		return 0
	end
	local now = nowUnix or os.time()
	local ready = 0
	for _, plot in manor.farmPlots do
		if plot.seedId and (now - plot.plantedAt) >= plot.duration then
			ready += 1
		end
	end
	return ready
end

function ManorConfig.computeManorBonuses(manor: Types.ManorState?): ManorBonuses
	local b: ManorBonuses = {
		atkPct = 0,
		hpPct = 0,
		defPct = 0,
		critPct = 0,
		comboPct = 0,
		skillDmgPct = 0,
		atkSpeedBonus = 0,
		goldPct = 0,
		harvestMult = 1,
	}
	if not manor then
		return b
	end

	-- 1. Scarecrow bonus: +2% ATK, +2% DEF, +10% harvest per level
	local scLv = math.max(1, manor.scarecrowLevel or 1)
	b.atkPct += scLv * 2
	b.defPct += scLv * 2
	b.harvestMult = 1 + (scLv - 1) * 0.10

	-- 2. Prayer Statue Blessings (5 slots)
	if manor.blessings then
		for _, bl in manor.blessings do
			if bl.value > 0 then
				if bl.stat == "atkPct" then
					b.atkPct += bl.value
				elseif bl.stat == "hpPct" then
					b.hpPct += bl.value
				elseif bl.stat == "defPct" then
					b.defPct += bl.value
				elseif bl.stat == "critPct" then
					b.critPct += bl.value
				elseif bl.stat == "comboPct" then
					b.comboPct += bl.value
				elseif bl.stat == "skillDmgPct" then
					b.skillDmgPct += bl.value
				end
			end
		end
	end

	-- 3. Tech Park nodes
	if manor.techLevels then
		for _, tDef in ManorConfig.TECH_NODES do
			local lv = math.max(0, manor.techLevels[tDef.id] or 0)
			if lv > 0 then
				local gain = lv * tDef.perLevel
				if tDef.stat == "atkPct" then
					b.atkPct += gain
				elseif tDef.stat == "hpPct" then
					b.hpPct += gain
				elseif tDef.stat == "critPct" then
					b.critPct += gain
				elseif tDef.stat == "atkSpeedPct" then
					b.atkSpeedBonus += gain / 100
				elseif tDef.stat == "goldPct" then
					b.goldPct += gain
				elseif tDef.stat == "skillDmgPct" then
					b.skillDmgPct += gain
				end
			end
		end
	end

	return b
end

function ManorConfig.generateMineGrid(depth: number): { { string } }
	local grid: { { string } } = {}
	local crystalChance = math.min(24, 10 + math.floor(depth / 3))
	local oreChance = math.min(42, 24 + math.floor(depth / 4))
	local rockChance = math.min(34, 18 + math.floor(depth / 5))
	for r = 1, ManorConfig.MINE_ROWS do
		local row: { string } = {}
		for c = 1, ManorConfig.MINE_COLS do
			if r == 1 and (c == 3 or c == 4) then
				table.insert(row, "Empty")
			else
				local roll = math.random(1, 100)
				if r >= 4 and roll <= 5 then
					table.insert(row, "GemChest")
				elseif roll <= crystalChance then
					table.insert(row, "Crystal")
				elseif roll <= crystalChance + oreChance then
					table.insert(row, "Ore")
				elseif roll <= crystalChance + oreChance + rockChance then
					table.insert(row, "Rock")
				else
					table.insert(row, "Dirt")
				end
			end
		end
		table.insert(grid, row)
	end
	return grid
end

function ManorConfig.makeDefaultManor(): Types.ManorState
	local now = os.time()
	local plots: { Types.ManorPlot } = {}
	for i = 1, ManorConfig.FARM_PLOT_COUNT do
		if i <= 2 then
			-- 2 starter plots already ripe for instant harvest!
			table.insert(plots, { seedId = "radish", plantedAt = now - 60, duration = 15 })
		else
			table.insert(plots, { seedId = nil, plantedAt = 0, duration = 0 })
		end
	end

	return {
		fruits = 30,
		ores = 24,
		pickaxes = 25,
		drills = 3,
		bombs = 3,
		lastPickaxeRegenUnix = now,
		scarecrowLevel = 1,
		farmPlots = plots,
		mineDepth = 1,
		mineGrid = ManorConfig.generateMineGrid(1),
		statueLevel = 1,
		statueXp = 0,
		blessings = {
			{ stat = "atkPct", rarity = "Common", value = 4, locked = false },
			{ stat = "hpPct", rarity = "Common", value = 5, locked = false },
			{ stat = "critPct", rarity = "Common", value = 0, locked = false },
			{ stat = "defPct", rarity = "Common", value = 0, locked = false },
			{ stat = "skillDmgPct", rarity = "Common", value = 0, locked = false },
		},
		techLevels = {
			tech_atk = 0,
			tech_hp = 0,
			tech_crit = 0,
			tech_speed = 0,
			tech_gold = 0,
			tech_skill = 0,
		},
		stealsLeft = ManorConfig.MAX_DAILY_STEALS,
		lastFarmSocialDay = math.floor(now / 86400),
		workEndUnix = 0,
		workTargetName = nil,
		workRewardFruits = 0,
		farmLog = {},
	}
end

function ManorConfig.reconcileManor(raw: any): Types.ManorState
	local def = ManorConfig.makeDefaultManor()
	if typeof(raw) ~= "table" then
		return def
	end
	local m = table.clone(def) :: any
	m.fruits = math.max(0, math.floor(raw.fruits or def.fruits))
	m.ores = math.max(0, math.floor(raw.ores or def.ores))
	m.pickaxes = math.clamp(math.floor(raw.pickaxes or def.pickaxes), 0, ManorConfig.MAX_PICKAXES)
	m.drills = math.max(0, math.floor(raw.drills or def.drills))
	m.bombs = math.max(0, math.floor(raw.bombs or def.bombs))
	m.lastPickaxeRegenUnix = if typeof(raw.lastPickaxeRegenUnix) == "number" then raw.lastPickaxeRegenUnix else def.lastPickaxeRegenUnix
	m.scarecrowLevel = math.max(1, math.floor(raw.scarecrowLevel or 1))
	m.mineDepth = math.max(1, math.floor(raw.mineDepth or 1))
	m.statueLevel = math.max(1, math.floor(raw.statueLevel or 1))
	m.statueXp = math.max(0, math.floor(raw.statueXp or 0))

	if typeof(raw.farmPlots) == "table" and #raw.farmPlots == ManorConfig.FARM_PLOT_COUNT then
		local cleanPlots: { Types.ManorPlot } = {}
		for i = 1, ManorConfig.FARM_PLOT_COUNT do
			local rp = raw.farmPlots[i]
			if typeof(rp) == "table" and (rp.seedId == nil or ManorConfig.getSeedDef(rp.seedId)) then
				table.insert(cleanPlots, {
					seedId = rp.seedId,
					plantedAt = math.floor(rp.plantedAt or 0),
					duration = math.floor(rp.duration or 0),
				})
			else
				table.insert(cleanPlots, { seedId = nil, plantedAt = 0, duration = 0 })
			end
		end
		m.farmPlots = cleanPlots
	end

	if typeof(raw.mineGrid) == "table" and #raw.mineGrid == ManorConfig.MINE_ROWS then
		m.mineGrid = raw.mineGrid
	end

	if typeof(raw.blessings) == "table" and #raw.blessings == 5 then
		local cleanB: { Types.ManorBlessing } = {}
		for i = 1, 5 do
			local rb = raw.blessings[i]
			if typeof(rb) == "table" then
				local gr = if typeof(rb.grade) == "string" then rb.grade else ManorConfig.gradeFromRarity(rb.rarity)
				local pct = if typeof(rb.rollPct) == "number" then math.clamp(math.floor(rb.rollPct), 1, 100) else 65
				table.insert(cleanB, {
					stat = tostring(rb.stat or "atkPct"),
					rarity = (rb.rarity or "Common") :: Types.RarityId,
					value = tonumber(rb.value) or 0,
					locked = rb.locked == true,
					grade = gr,
					rollPct = pct,
				})
			else
				table.insert(cleanB, { stat = "atkPct", rarity = "Common", value = 0, locked = false, grade = "B", rollPct = 50 })
			end
		end
		m.blessings = cleanB
	end

	local cleanTech: { [string]: number } = {}
	local rawTech = if typeof(raw.techLevels) == "table" then raw.techLevels else {}
	for _, tDef in ManorConfig.TECH_NODES do
		cleanTech[tDef.id] = math.clamp(math.floor(rawTech[tDef.id] or 0), 0, ManorConfig.MAX_TECH_LEVEL)
	end
	m.techLevels = cleanTech
	m.stealsLeft = math.clamp(math.floor(raw.stealsLeft or ManorConfig.MAX_DAILY_STEALS), 0, ManorConfig.MAX_DAILY_STEALS)
	m.lastFarmSocialDay = math.floor(raw.lastFarmSocialDay or def.lastFarmSocialDay)
	m.workEndUnix = math.max(0, math.floor(raw.workEndUnix or 0))
	m.workTargetName = if typeof(raw.workTargetName) == "string" then raw.workTargetName else nil
	m.workRewardFruits = math.max(0, math.floor(raw.workRewardFruits or 0))
	local cleanLog: { string } = {}
	if typeof(raw.farmLog) == "table" then
		for i = 1, math.min(12, #raw.farmLog) do
			if typeof(raw.farmLog[i]) == "string" then
				table.insert(cleanLog, raw.farmLog[i])
			end
		end
	end
	m.farmLog = cleanLog

	return m :: Types.ManorState
end

return ManorConfig
