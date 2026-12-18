--!strict
-- AwakeningFeatherConfig: Éveil des Classes (6 Sceaux Lv.110->120) & Arbre de Plumes (4 branches)

local Types = require(script.Parent.Types)

local AwakeningFeatherConfig = {}

export type SealDef = {
	index: number,
	name: string,
	reqLevel: number,
	crystalCost: number,
	goldCost: number,
	atkPct: number,
	hpPct: number,
	defPct: number,
}

AwakeningFeatherConfig.MIN_LEVEL = 110
AwakeningFeatherConfig.MAX_LEVEL = 120
AwakeningFeatherConfig.MAX_SEALS = 6
AwakeningFeatherConfig.SCROLLS_PER_CRYSTAL = 20
AwakeningFeatherConfig.CRYSTAL_GEM_COST = 300

AwakeningFeatherConfig.SEALS = {
	{ index = 1, name = "Sceau de l'Écorce", reqLevel = 110, crystalCost = 1, goldCost = 150000, atkPct = 8, hpPct = 10, defPct = 8 },
	{ index = 2, name = "Sceau des Racines", reqLevel = 112, crystalCost = 1, goldCost = 250000, atkPct = 10, hpPct = 12, defPct = 10 },
	{ index = 3, name = "Sceau de la Sève", reqLevel = 114, crystalCost = 1, goldCost = 400000, atkPct = 12, hpPct = 15, defPct = 12 },
	{ index = 4, name = "Sceau des Spores", reqLevel = 116, crystalCost = 1, goldCost = 600000, atkPct = 15, hpPct = 18, defPct = 14 },
	{ index = 5, name = "Sceau de la Couronne", reqLevel = 118, crystalCost = 1, goldCost = 850000, atkPct = 18, hpPct = 22, defPct = 18 },
	{ index = 6, name = "Sceau Céleste", reqLevel = 120, crystalCost = 1, goldCost = 1200000, atkPct = 25, hpPct = 28, defPct = 24 },
} :: { SealDef }

export type AwakeningBonuses = {
	sealsBroken: number,
	awakened: boolean,
	atkPct: number,
	hpPct: number,
	defPct: number,
	skillBonusPct: number,
	palBonusPct: number,
}

function AwakeningFeatherConfig.getAwakeningBonuses(state: Types.AwakeningState?): AwakeningBonuses
	local broken = if state then math.clamp(math.floor(state.sealsBroken or 0), 0, AwakeningFeatherConfig.MAX_SEALS) else 0
	local atkPct, hpPct, defPct = 0, 0, 0
	for i = 1, broken do
		local seal = AwakeningFeatherConfig.SEALS[i]
		if seal then
			atkPct += seal.atkPct
			hpPct += seal.hpPct
			defPct += seal.defPct
		end
	end
	local awakened = broken >= AwakeningFeatherConfig.MAX_SEALS or (if state then state.awakened == true else false)
	if awakened then
		atkPct += 20
		hpPct += 20
		defPct += 15
	end
	return {
		sealsBroken = broken,
		awakened = awakened,
		atkPct = atkPct,
		hpPct = hpPct,
		defPct = defPct,
		skillBonusPct = if awakened then 25 else broken * 3,
		palBonusPct = if awakened then 25 else broken * 3,
	}
end

export type FeatherColor = "blue" | "red" | "green"
export type FeatherBranchId = "Fury" | "Sorcery" | "Archery" | "TamedBeast"

export type FeatherNodeDef = {
	id: string,
	branch: FeatherBranchId,
	branchLabel: string,
	name: string,
	color: FeatherColor,
	maxLevel: number,
	baseCost: number,
	costStep: number,
	reqNodeId: string?,
	statKey: string,
	perLevel: number,
	unit: string,
	colorHex: string,
}

AwakeningFeatherConfig.FEATHER_PACK_GEMS = 120
AwakeningFeatherConfig.FEATHER_PACK_QTY = 15

AwakeningFeatherConfig.FEATHER_NODES = {
	-- Branche 1: Fureur (Warrior / Contre)
	{ id = "fury_atk", branch = "Fury", branchLabel = "Fureur", name = "Tranchant Brutal", color = "blue", maxLevel = 20, baseCost = 5, costStep = 3, statKey = "atkPct", perLevel = 2.5, unit = "% ATK", colorHex = "#EF4444" },
	{ id = "fury_counter", branch = "Fury", branchLabel = "Fureur", name = "Épine de Riposte", color = "green", maxLevel = 20, baseCost = 6, costStep = 3, reqNodeId = "fury_atk", statKey = "counterPct", perLevel = 1.2, unit = "% Contre", colorHex = "#F97316" },
	-- Branche 2: Sorcellerie (Mage / Sorts)
	{ id = "sorc_skill", branch = "Sorcery", branchLabel = "Sorcellerie", name = "Flux Arcanique", color = "blue", maxLevel = 20, baseCost = 5, costStep = 3, statKey = "skillPct", perLevel = 3.0, unit = "% Sorts", colorHex = "#8B5CF6" },
	{ id = "sorc_hp", branch = "Sorcery", branchLabel = "Sorcellerie", name = "Voile Éthéré", color = "red", maxLevel = 20, baseCost = 6, costStep = 3, reqNodeId = "sorc_skill", statKey = "hpPct", perLevel = 2.8, unit = "% PV", colorHex = "#A855F7" },
	-- Branche 3: Archérie (Archer / Combo & Crit)
	{ id = "arch_combo", branch = "Archery", branchLabel = "Archérie", name = "Rafale Plume", color = "blue", maxLevel = 20, baseCost = 5, costStep = 3, statKey = "comboPct", perLevel = 1.2, unit = "% Combo", colorHex = "#10B981" },
	{ id = "arch_critdmg", branch = "Archery", branchLabel = "Archérie", name = "Oeil du Faucon", color = "red", maxLevel = 20, baseCost = 6, costStep = 3, reqNodeId = "arch_combo", statKey = "critDmgPct", perLevel = 4.0, unit = "% Dég.Crit", colorHex = "#22D3EE" },
	-- Branche 4: Bête Apprivoisée (Dompteur / Compagnons & Résistance)
	{ id = "beast_pal", branch = "TamedBeast", branchLabel = "Bête Apprivoisée", name = "Lien Bestial", color = "red", maxLevel = 20, baseCost = 5, costStep = 3, statKey = "palDmgPct", perLevel = 3.5, unit = "% Dég.Pets", colorHex = "#F59E0B" },
	{ id = "beast_res", branch = "TamedBeast", branchLabel = "Bête Apprivoisée", name = "Carapace Sauvage", color = "green", maxLevel = 20, baseCost = 6, costStep = 3, reqNodeId = "beast_pal", statKey = "defPct", perLevel = 3.0, unit = "% DEF", colorHex = "#34D399" },
} :: { FeatherNodeDef }

local nodeById: { [string]: FeatherNodeDef } = {}
for _, node in AwakeningFeatherConfig.FEATHER_NODES do
	nodeById[node.id] = node
end

function AwakeningFeatherConfig.getNodeDef(nodeId: string): FeatherNodeDef?
	return nodeById[nodeId]
end

function AwakeningFeatherConfig.getNodeCost(nodeId: string, currentLevel: number): number
	local node = nodeById[nodeId]
	if not node then
		return 999999
	end
	return node.baseCost + currentLevel * node.costStep
end

export type FeatherBonuses = {
	atkPct: number,
	hpPct: number,
	defPct: number,
	comboPct: number,
	counterPct: number,
	skillPct: number,
	critDmgPct: number,
	palDmgPct: number,
	totalLevels: number,
}

function AwakeningFeatherConfig.getFeatherBonuses(state: Types.FeatherState?): FeatherBonuses
	local out: FeatherBonuses = {
		atkPct = 0,
		hpPct = 0,
		defPct = 0,
		comboPct = 0,
		counterPct = 0,
		skillPct = 0,
		critDmgPct = 0,
		palDmgPct = 0,
		totalLevels = 0,
	}
	if not state or not state.nodes then
		return out
	end
	for _, node in AwakeningFeatherConfig.FEATHER_NODES do
		local lv = math.clamp(math.floor(state.nodes[node.id] or 0), 0, node.maxLevel)
		if lv > 0 then
			out.totalLevels += lv
			local val = lv * node.perLevel
			if node.statKey == "atkPct" then
				out.atkPct += val
			elseif node.statKey == "hpPct" then
				out.hpPct += val
			elseif node.statKey == "defPct" then
				out.defPct += val
			elseif node.statKey == "comboPct" then
				out.comboPct += val
			elseif node.statKey == "counterPct" then
				out.counterPct += val
			elseif node.statKey == "skillPct" then
				out.skillPct += val
			elseif node.statKey == "critDmgPct" then
				out.critDmgPct += val
			elseif node.statKey == "palDmgPct" then
				out.palDmgPct += val
			end
		end
	end
	return out
end

return AwakeningFeatherConfig
