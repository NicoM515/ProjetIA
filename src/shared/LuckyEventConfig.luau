--!strict
-- LuckyEventConfig: Machine à Champignons Chanceux (IMG_4885) & Quêtes de Célébration (IMG_4890)

local Types = require(script.Parent.Types)

local LuckyEventConfig = {}

export type LuckySlotDef = {
	idx: number,
	label: string,
	shortQty: string,
	kind: string,
	amount: number,
	weight: number,
	limit: number?,
	colorHex: string,
}

export type LuckyMilestoneDef = {
	idx: number,
	spinsRequired: number,
	label: string,
	kind: string,
	amount: number,
}

export type CelebrationQuestDef = {
	id: string,
	title: string,
	trackKey: string,
	target: number,
	tokens: number,
	gems: number,
}

LuckyEventConfig.PITY_MAX = 100
LuckyEventConfig.TOKEN_PACK_GEMS = 150
LuckyEventConfig.TOKEN_PACK_QTY = 5

LuckyEventConfig.BOARD_SLOTS = {
	{ idx = 1, label = "Éventail Céleste (+350 💎 & 1 Cristal)", shortQty = "1", kind = "CelestialFan", amount = 1, weight = 12, limit = 1, colorHex = "#EF4444" },
	{ idx = 2, label = "5 Parchemins d'Éveil", shortQty = "5", kind = "AwakenScrolls", amount = 5, weight = 32, limit = 2, colorHex = "#F59E0B" },
	{ idx = 3, label = "500 Fruits Manoir", shortQty = "500", kind = "Fruits", amount = 500, weight = 85, colorHex = "#FACC15" },
	{ idx = 4, label = "1 Clé Donjon", shortQty = "1", kind = "Keys", amount = 1, weight = 65, colorHex = "#22D3EE" },
	{ idx = 5, label = "10 T.Sorts", shortQty = "10", kind = "SkillTickets", amount = 10, weight = 75, colorHex = "#FB7185" },
	{ idx = 6, label = "10 T.Pets", shortQty = "10", kind = "PetTickets", amount = 10, weight = 75, colorHex = "#E879F9" },
	{ idx = 7, label = "20 Marteaux", shortQty = "20", kind = "Hammers", amount = 20, weight = 85, colorHex = "#FBBF24" },
	{ idx = 8, label = "2000 Minerais", shortQty = "2000", kind = "Ores", amount = 2000, weight = 70, colorHex = "#94A3B8" },
	{ idx = 9, label = "800 Minerais", shortQty = "800", kind = "Ores", amount = 800, weight = 100, colorHex = "#94A3B8" },
	{ idx = 10, label = "2 Bombes Mine", shortQty = "2", kind = "Bombs", amount = 2, weight = 90, colorHex = "#F97316" },
	{ idx = 11, label = "500 Minerais", shortQty = "500", kind = "Ores", amount = 500, weight = 110, colorHex = "#CBD5E1" },
	{ idx = 12, label = "10 Pioches Mine", shortQty = "10", kind = "Pickaxes", amount = 10, weight = 95, colorHex = "#38BDF8" },
	{ idx = 13, label = "5 Charges Lanterne", shortQty = "5", kind = "Charges", amount = 5, weight = 95, colorHex = "#A855F7" },
	{ idx = 14, label = "10 000 Or", shortQty = "10K", kind = "Gold", amount = 10000, weight = 115, colorHex = "#FDE047" },
} :: { LuckySlotDef }

LuckyEventConfig.MILESTONES = {
	{ idx = 1, spinsRequired = 10, label = "+180 💎", kind = "Gems", amount = 180 },
	{ idx = 2, spinsRequired = 20, label = "+300 Fruits", kind = "Fruits", amount = 300 },
	{ idx = 3, spinsRequired = 50, label = "+10 Marteaux", kind = "Hammers", amount = 10 },
	{ idx = 4, spinsRequired = 100, label = "+350 💎", kind = "Gems", amount = 350 },
} :: { LuckyMilestoneDef }

LuckyEventConfig.QUESTS = {
	{ id = "lq_login", title = "Se connecter au jeu", trackKey = "login", target = 1, tokens = 2, gems = 60 },
	{ id = "lq_forges", title = "Forger 5 équipements à la Lanterne", trackKey = "forges", target = 5, tokens = 2, gems = 60 },
	{ id = "lq_skills", title = "Tirer 15 fois les Compétences", trackKey = "skillPulls", target = 15, tokens = 2, gems = 60 },
	{ id = "lq_pets", title = "Tirer 15 fois les Acolytes", trackKey = "petPulls", target = 15, tokens = 2, gems = 60 },
	{ id = "lq_kills", title = "Battre 50 ennemis", trackKey = "kills", target = 50, tokens = 2, gems = 60 },
	{ id = "lq_dungeons", title = "Terminer 2 Donjons", trackKey = "dungeonClears", target = 2, tokens = 2, gems = 60 },
} :: { CelebrationQuestDef }

function LuckyEventConfig.makeDefaultState(): Types.LuckyEventState
	return {
		tokens = 8,
		totalSpins = 0,
		pityCount = 0,
		limitedCounts = {},
		claimedMilestones = {},
		claimedQuests = {},
		lastSlotIdx = nil,
		lastPrizeText = nil,
		dailyBonusDay = 0,
	}
end

function LuckyEventConfig.reconcile(raw: any): Types.LuckyEventState
	local def = LuckyEventConfig.makeDefaultState()
	if typeof(raw) ~= "table" then
		return def
	end
	def.tokens = math.max(0, math.floor(raw.tokens or def.tokens))
	def.totalSpins = math.max(0, math.floor(raw.totalSpins or 0))
	def.pityCount = math.max(0, math.floor(raw.pityCount or 0))
	def.dailyBonusDay = math.max(0, math.floor(raw.dailyBonusDay or 0))
	if typeof(raw.lastSlotIdx) == "number" then
		def.lastSlotIdx = math.clamp(math.floor(raw.lastSlotIdx), 1, #LuckyEventConfig.BOARD_SLOTS)
	end
	if typeof(raw.lastPrizeText) == "string" then
		def.lastPrizeText = raw.lastPrizeText
	end
	if typeof(raw.limitedCounts) == "table" then
		for k, v in raw.limitedCounts do
			if typeof(k) == "string" and typeof(v) == "number" then
				def.limitedCounts[k] = math.max(0, math.floor(v))
			end
		end
	end
	if typeof(raw.claimedMilestones) == "table" then
		for k, v in raw.claimedMilestones do
			if typeof(k) == "string" and v == true then
				def.claimedMilestones[k] = true
			end
		end
	end
	if typeof(raw.claimedQuests) == "table" then
		for k, v in raw.claimedQuests do
			if typeof(k) == "string" and v == true then
				def.claimedQuests[k] = true
			end
		end
	end
	return def
end

function LuckyEventConfig.rollSlot(limitedCounts: { [string]: number }, pityCount: number): LuckySlotDef
	if pityCount >= LuckyEventConfig.PITY_MAX - 1 then
		for _, slot in LuckyEventConfig.BOARD_SLOTS do
			if slot.limit then
				local used = limitedCounts[tostring(slot.idx)] or 0
				if used < slot.limit then
					return slot
				end
			end
		end
	end

	local pool: { LuckySlotDef } = {}
	local totalW = 0
	for _, slot in LuckyEventConfig.BOARD_SLOTS do
		local ok = true
		if slot.limit then
			local used = limitedCounts[tostring(slot.idx)] or 0
			if used >= slot.limit then
				ok = false
			end
		end
		if ok then
			table.insert(pool, slot)
			totalW += slot.weight
		end
	end
	if totalW <= 0 then
		return LuckyEventConfig.BOARD_SLOTS[#LuckyEventConfig.BOARD_SLOTS]
	end
	local roll = math.random(1, totalW)
	local acc = 0
	for _, slot in pool do
		acc += slot.weight
		if roll <= acc then
			return slot
		end
	end
	return pool[#pool]
end

return LuckyEventConfig
