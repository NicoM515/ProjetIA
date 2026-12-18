--!strict
-- Accessible Monetization Config: Free Auto-Forge, 3rd Pet Slot GamePass, Starter & Anime Bundles, Warp/Pet Skins, F2P Market

local Types = require(script.Parent.Types)

export type GamePassDef = {
	key: string,
	id: number,
	title: string,
	description: string,
	robux: number,
	badge: string?,
	iconKind: string,
	accentHex: string,
}

export type DevProductDef = {
	key: string,
	id: number,
	title: string,
	description: string,
	robux: number,
	badge: string?,
	oneTime: boolean?,
	category: "Bundle" | "Gems",
	artKind: string,
	accentHex: string,
	previewPetId: string?,
	previewMountId: string?,
	previewPetSkinId: string?,
	previewWingId: string?,
	previewAuraId: string?,
	rewards: Types.RewardBundle,
}

export type F2PMarketItem = {
	key: string,
	title: string,
	description: string,
	currency: "Gold" | "Gems",
	cost: number,
	iconKind: string,
	accentHex: string,
	rewards: Types.RewardBundle,
	goldBoostSeconds: number?,
	xpBoostSeconds: number?,
}

local MonetizationConfig = {}

-- Auto-Forge is 100% FREE.
-- GamePasses are accessible and clear; PetSlot3 unlocks the 3rd companion slot!
MonetizationConfig.GAMEPASSES = {
	PetSlot3 = {
		key = "PetSlot3",
		id = 0,
		title = "+1 Slot Compagnon Bonus",
		description = "Ajoute +1 emplacement de compagnon actif supplémentaire (jusqu'à 5) !",
		robux = 149,
		badge = "ESSENTIEL",
		iconKind = "SlotPlus",
		accentHex = "#48C774",
	},
	Speed2x = {
		key = "Speed2x",
		id = 0,
		title = "Vitesse x2",
		description = "Combat, auto-forge et rechargement des sorts 2x plus rapides.",
		robux = 129,
		badge = "POPULAIRE",
		iconKind = "BoltSpeed",
		accentHex = "#38BDF8",
	},
	SuperLuck = {
		key = "SuperLuck",
		id = 0,
		title = "Chance Animé +25%",
		description = "+25% chances d'obtenir des raretés Rare+ à la Forge et aux Bannières.",
		robux = 179,
		iconKind = "CloverLuck",
		accentHex = "#A855F7",
	},
	Vip = {
		key = "Vip",
		id = 0,
		title = "Privilège VIP Royal",
		description = "+35% Or, +2 Clés Donjon + Monture Nuage Kinto-Un & Ailes Sylvestres !",
		robux = 249,
		badge = "VIP",
		iconKind = "CrownVip",
		accentHex = "#F5A623",
	},
	BattlePassPremium = {
		key = "BattlePassPremium",
		id = 0,
		title = "Pass Saison 1 Premium",
		description = "Débloque les 30 paliers dorés + récompenses exclusives & coffres bonus.",
		robux = 249,
		badge = "SAISON 1",
		iconKind = "Pass",
		accentHex = "#E84393",
	},
} :: { [string]: GamePassDef }

MonetizationConfig.GAMEPASS_ORDER = { "PetSlot3", "Speed2x", "SuperLuck", "Vip", "BattlePassPremium" }

MonetizationConfig.DEV_PRODUCTS = {
	StarterBundle = {
		key = "StarterBundle",
		id = 0,
		title = "Pack Nouveau Départ",
		description = "Yuji Itadori (Épique) + Ailes Séraphiques + 300 💎 + 25 Charges + 10 T.Comp + 2 Clés.",
		robux = 49,
		badge = "VALEUR x10",
		oneTime = true,
		category = "Bundle",
		artKind = "StarterChest",
		accentHex = "#FF6B57",
		previewPetId = "yuji",
		rewards = { gems = 300, lanternCharges = 25, petTickets = 10, skillTickets = 10, keys = 2, petIds = { "yuji" }, wingSkinId = "wing_angel" },
	},
	AnimeSquadBundle = {
		key = "AnimeSquadBundle",
		id = 0,
		title = "Pack Escouade Animé",
		description = "Vegeta Blue (Légendaire) + Zoro (Rare) + 600 💎 + 20 T.Comp.",
		robux = 119,
		badge = "POPULAIRE",
		oneTime = true,
		category = "Bundle",
		artKind = "AnimeBanner",
		accentHex = "#34A853",
		previewPetId = "vegeta",
		rewards = { gems = 600, petTickets = 20, petIds = { "vegeta", "zoro" } },
	},
	CosmeticRoyalBundle = {
		key = "CosmeticRoyalBundle",
		id = 0,
		title = "Coffret Cosmétique Royal",
		description = "Monture Portail Warp + Ailes du Monarque + Aura Occulte + Skin Pet Occulte + 500 💎.",
		robux = 149,
		badge = "COSMÉTIQUE",
		oneTime = true,
		category = "Bundle",
		artKind = "WarpPortalBox",
		accentHex = "#D946EF",
		previewMountId = "mount_warp_portal",
		previewPetSkinId = "pskin_cursed",
		previewWingId = "wing_monarch",
		previewAuraId = "aura_cursed",
		rewards = { gems = 500, mountSkinId = "mount_warp_portal", petSkinId = "pskin_cursed", wingSkinId = "wing_monarch", heroAuraId = "aura_cursed" },
	},
	DungeonKeysPack = {
		key = "DungeonKeysPack",
		id = 0,
		title = "Coffre du Conquérant",
		description = "+5 Clés de chaque Donjon + 400 💎 + 30 Charges de Lanterne.",
		robux = 89,
		badge = "DONJONS",
		category = "Bundle",
		artKind = "DungeonChest",
		accentHex = "#FF9E22",
		rewards = { gems = 400, lanternCharges = 30, keys = 5 },
	},
	SecretHunterBundle = {
		key = "SecretHunterBundle",
		id = 0,
		title = "Pack Chasseur Secret",
		description = "1 000 💎 + 45 T.Compagnons + 35 T.Sorts (bannières rotatives & Secret x2.5).",
		robux = 199,
		badge = "SECRET",
		category = "Bundle",
		artKind = "SummonCrate",
		accentHex = "#FF2E93",
		rewards = { gems = 1000, petTickets = 45, skillTickets = 35 },
	},
	GemsTiny = {
		key = "GemsTiny",
		id = 0,
		title = "Poignée de 150 Diamants",
		description = "150 💎 rapides pour tirages & améliorations.",
		robux = 19,
		category = "Gems",
		artKind = "GemPileSmall",
		accentHex = "#60A5FA",
		rewards = { gems = 150 },
	},
	GemsSmall = {
		key = "GemsSmall",
		id = 0,
		title = "Bourse de 500 Diamants",
		description = "500 💎 instantanés pour invocations & skins.",
		robux = 59,
		category = "Gems",
		artKind = "GemPileSmall",
		accentHex = "#38BDF8",
		rewards = { gems = 500 },
	},
	GemsMedium = {
		key = "GemsMedium",
		id = 0,
		title = "Sacoche de 1 400 Diamants",
		description = "1 400 💎 (+15% bonus inclus).",
		robux = 149,
		badge = "+15%",
		category = "Gems",
		artKind = "GemPileMed",
		accentHex = "#0EA5E9",
		rewards = { gems = 1400 },
	},
	GemsRoyal = {
		key = "GemsRoyal",
		id = 0,
		title = "Coffre de 3 600 Diamants",
		description = "3 600 💎 (+35% bonus royal inclus).",
		robux = 349,
		badge = "+35%",
		category = "Gems",
		artKind = "GemPileRoyal",
		accentHex = "#0284C7",
		rewards = { gems = 3600 },
	},
	GemsCart = {
		key = "GemsCart",
		id = 0,
		title = "Chariot de 7 500 Diamants",
		description = "7 500 💎 (+50% bonus marchand inclus).",
		robux = 699,
		badge = "+50%",
		category = "Gems",
		artKind = "GemPileRoyal",
		accentHex = "#0369A1",
		rewards = { gems = 7500 },
	},
	GemsVault = {
		key = "GemsVault",
		id = 0,
		title = "Trésor Royal de 16 000 Diamants",
		description = "16 000 💎 (+75% méga bonus inclus).",
		robux = 1399,
		badge = "+75%",
		category = "Gems",
		artKind = "GemPileRoyal",
		accentHex = "#1D4ED8",
		rewards = { gems = 16000 },
	},
} :: { [string]: DevProductDef }

MonetizationConfig.DEV_PRODUCT_ORDER = {
	"StarterBundle",
	"AnimeSquadBundle",
	"CosmeticRoyalBundle",
	"DungeonKeysPack",
	"SecretHunterBundle",
	"GemsTiny",
	"GemsSmall",
	"GemsMedium",
	"GemsRoyal",
	"GemsCart",
	"GemsVault",
}

export type WeeklyDailyGiftDef = {
	day: number,
	title: string,
	rewards: Types.RewardBundle,
}

MonetizationConfig.WEEKLY_DAILY_GIFTS = {
	{ day = 1, title = "Jour 1", rewards = { gems = 150, lanternCharges = 5, petTickets = 3 } },
	{ day = 2, title = "Jour 2", rewards = { gems = 200, lanternCharges = 8, skillTickets = 4 } },
	{ day = 3, title = "Jour 3", rewards = { gems = 250, petTickets = 6, skillTickets = 4 } },
	{ day = 4, title = "Jour 4", rewards = { gems = 300, lanternCharges = 12, keys = 2 } },
	{ day = 5, title = "Jour 5", rewards = { gems = 400, petTickets = 10, skillTickets = 8 } },
	{ day = 6, title = "Jour 6", rewards = { gems = 550, lanternCharges = 20, keys = 3 } },
	{ day = 7, title = "Jour 7 • Grand Coffre", rewards = { gems = 1000, lanternCharges = 35, petTickets = 15, skillTickets = 15, keys = 5 } },
} :: { WeeklyDailyGiftDef }

export type ForeverPackStepDef = {
	step: number,
	isFree: boolean,
	robux: number,
	productKey: string?,
	title: string,
	badge: string?,
	rewards: Types.RewardBundle,
}

MonetizationConfig.FOREVER_PACK_MAX_STEP = 100
MonetizationConfig.FOREVER_PACK_PRODUCTS = {
	ForeverPack_29 = { key = "ForeverPack_29", id = 0, robux = 29, title = "Défilé • Débloque 3 récompenses" },
	ForeverPack_49 = { key = "ForeverPack_49", id = 0, robux = 49, title = "Défilé • Débloque 3 récompenses" },
	ForeverPack_99 = { key = "ForeverPack_99", id = 0, robux = 99, title = "Défilé • Débloque 3 récompenses" },
	ForeverPack_149 = { key = "ForeverPack_149", id = 0, robux = 149, title = "Défilé • Débloque 3 récompenses" },
	ForeverPack_199 = { key = "ForeverPack_199", id = 0, robux = 199, title = "Défilé • Débloque 3 récompenses" },
} :: { [string]: { key: string, id: number, robux: number, title: string } }

local foreverSteps: { ForeverPackStepDef } = {}
for i = 1, MonetizationConfig.FOREVER_PACK_MAX_STEP do
	local posInCycle = ((i - 1) % 5) + 1
	local isFree = (posInCycle == 1 or posInCycle == 2)
	local isGate = (posInCycle == 3)
	local robuxCost = 0
	local prodKey: string? = nil
	if isGate then
		if i <= 20 then
			robuxCost = 29
		elseif i <= 40 then
			robuxCost = 49
		elseif i <= 60 then
			robuxCost = 99
		elseif i <= 80 then
			robuxCost = 149
		else
			robuxCost = 199
		end
		prodKey = `ForeverPack_{robuxCost}`
	end

	local tierScale = 1 + math.floor((i - 1) / 10) * 0.45
	local rewards: Types.RewardBundle
	local title: string
	local badge: string? = nil

	if i == 30 then
		rewards = { gems = 1200, petTickets = 25, wingSkinId = "wing_eternal_seraph" }
		title = "Ailes Séraphin Éternel"
		badge = "EXCLUSIF"
	elseif i == 60 then
		rewards = { gems = 2500, skillTickets = 35, heroAuraId = "aura_primordial_crown" }
		title = "Aura Couronne Primordiale"
		badge = "EXCLUSIF"
	elseif i == 100 then
		rewards = { gems = 6000, petTickets = 60, skillTickets = 60, keys = 10, mountSkinId = "mount_astral_throne" }
		title = "Trône Astral Éternel"
		badge = "ULTIME"
	elseif i % 5 == 0 then
		local g = math.floor(180 * tierScale)
		local t = math.floor(5 + i * 0.25)
		rewards = { gems = g, petTickets = t, skillTickets = t }
		title = `{g} Diam. + {t} T.`
	elseif i % 4 == 0 then
		local chg = math.floor(12 * tierScale)
		local k = math.max(1, math.floor(i / 25) + 1)
		rewards = { lanternCharges = chg, keys = k }
		title = `{chg} Lampes + {k} Clés`
	elseif isGate then
		local g = math.floor(240 * tierScale)
		local chg = math.floor(15 * tierScale)
		rewards = { gems = g, lanternCharges = chg }
		title = `{g} Diam. + {chg} Lampes`
	elseif i % 2 == 1 then
		local g = math.floor(65 * tierScale)
		rewards = { gems = g }
		title = `{g} Diamants`
	else
		local pt = math.max(2, math.floor(2 + i * 0.14))
		rewards = { petTickets = pt, skillTickets = pt }
		title = `{pt} T.Pet + {pt} T.Sort`
	end

	table.insert(foreverSteps, {
		step = i,
		isFree = isFree,
		robux = robuxCost,
		productKey = prodKey,
		title = title,
		badge = badge,
		rewards = rewards,
	})
end
MonetizationConfig.FOREVER_PACK_STEPS = foreverSteps

MonetizationConfig.F2P_MARKET = {
	{
		key = "BuyChargesGold",
		title = "10 Charges de Lanterne",
		description = "De quoi forger 10 équipements sans attendre.",
		currency = "Gold",
		cost = 450,
		iconKind = "LanternIcon",
		accentHex = "#FF8429",
		rewards = { lanternCharges = 10 },
	},
	{
		key = "BuyPetTickets10",
		title = "10 Tickets Familiers",
		description = "Invocation x10 à la bannière Familiers.",
		currency = "Gems",
		cost = 550,
		iconKind = "PetTicket",
		accentHex = "#48C774",
		rewards = { petTickets = 10 },
	},
	{
		key = "BuySkillTickets10",
		title = "10 Tickets Sorts",
		description = "Invocation x10 à la bannière Sorts.",
		currency = "Gems",
		cost = 550,
		iconKind = "SkillTicket",
		accentHex = "#5AB5FF",
		rewards = { skillTickets = 10 },
	},
	{
		key = "BuyAllKeys2",
		title = "+2 Clés de chaque Donjon",
		description = "Recharge les 4 donjons instantanément.",
		currency = "Gems",
		cost = 260,
		iconKind = "DungeonKey",
		accentHex = "#FFAD28",
		rewards = { keys = 2 },
	},
	{
		key = "BuyGoldBoost",
		title = "Booster Or x2 (15 min)",
		description = "Double tout l'Or gagné pendant 15 minutes.",
		currency = "Gems",
		cost = 140,
		iconKind = "GoldCoin",
		accentHex = "#FFE066",
		rewards = {},
		goldBoostSeconds = 900,
	},
	{
		key = "BuyXpBoost",
		title = "Booster XP x2 (15 min)",
		description = "Double toute l'XP Héros gagnée pendant 15 minutes.",
		currency = "Gems",
		cost = 140,
		iconKind = "BoltSpeed",
		accentHex = "#38BDF8",
		rewards = {},
		xpBoostSeconds = 900,
	},
} :: { F2PMarketItem }

function MonetizationConfig.getPassById(id: number): GamePassDef?
	if id == 0 then
		return nil
	end
	for _, p in MonetizationConfig.GAMEPASSES do
		if p.id == id then
			return p
		end
	end
	return nil
end

function MonetizationConfig.getProductById(id: number): DevProductDef?
	if id == 0 then
		return nil
	end
	for _, prod in MonetizationConfig.DEV_PRODUCTS do
		if prod.id == id then
			return prod
		end
	end
	return nil
end

function MonetizationConfig.getF2PItem(key: string): F2PMarketItem?
	for _, item in MonetizationConfig.F2P_MARKET do
		if item.key == key then
			return item
		end
	end
	return nil
end

return MonetizationConfig
