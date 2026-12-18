--!strict
-- Shared Event Config: Voyage Lointain (IMG_4892)

local Types = require(script.Parent.Types)

local VoyageConfig = {}

export type VoyageMilestoneDef = {
	index: number,
	count: number,
	label: string,
	kind: "Gems" | "Charges" | "PetTickets" | "Mount",
	amount: number,
}

VoyageConfig.MILESTONES = {
	{ index = 1, count = 1, label = "150 💎", kind = "Gems", amount = 150 },
	{ index = 2, count = 3, label = "12 Lampes", kind = "Charges", amount = 12 },
	{ index = 3, count = 5, label = "8 T.Pet", kind = "PetTickets", amount = 8 },
	{ index = 4, count = 10, label = "Cerf Céleste", kind = "Mount", amount = 1 },
} :: { VoyageMilestoneDef }

export type InvestRollOutcome = {
	kind: "Gems" | "Charges" | "Fruits" | "Shards" | "PetTickets",
	amount: number,
	label: string,
}

local ROLL_POOL: { InvestRollOutcome } = {
	{ kind = "Gems", amount = 45, label = "+45 💎" },
	{ kind = "Charges", amount = 6, label = "+6 Lampes" },
	{ kind = "Fruits", amount = 25, label = "+25 Fruits" },
	{ kind = "Shards", amount = 8, label = "+8 Éclats" },
	{ kind = "PetTickets", amount = 3, label = "+3 T.Pet" },
}

function VoyageConfig.getUtcDayKey(): number
	return math.floor(os.time() / 86400)
end

local EPOCH_MON_20H = 4 * 86400 + 20 * 3600
local WEEK_SEC = 7 * 86400

function VoyageConfig.getCurrentWeekKey(): number
	return math.floor((os.time() - EPOCH_MON_20H) / WEEK_SEC)
end

function VoyageConfig.getSecondsUntilMonday20h(): number
	local rem = WEEK_SEC - ((os.time() - EPOCH_MON_20H) % WEEK_SEC)
	return if rem > 0 then rem else WEEK_SEC
end

function VoyageConfig.rollInvestReward(): InvestRollOutcome
	return ROLL_POOL[math.random(1, #ROLL_POOL)]
end

function VoyageConfig.makeDefaultVoyage(): Types.VoyageState
	return {
		coords = 3,
		invested = 0,
		lastDailyDay = 0,
		weekKey = VoyageConfig.getCurrentWeekKey(),
		claimedMilestones = {},
		lastReward = nil,
	}
end

function VoyageConfig.reconcileVoyage(raw: any): Types.VoyageState
	local def = VoyageConfig.makeDefaultVoyage()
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
	local wk = if typeof(raw.weekKey) == "number" then math.floor(raw.weekKey) else VoyageConfig.getCurrentWeekKey()
	return {
		coords = math.max(0, math.floor(if typeof(raw.coords) == "number" then raw.coords else def.coords)),
		invested = math.max(0, math.floor(if typeof(raw.invested) == "number" then raw.invested else 0)),
		lastDailyDay = math.max(0, math.floor(if typeof(raw.lastDailyDay) == "number" then raw.lastDailyDay else 0)),
		weekKey = wk,
		claimedMilestones = claimed,
		lastReward = if typeof(raw.lastReward) == "string" then raw.lastReward else nil,
	}
end

return VoyageConfig
