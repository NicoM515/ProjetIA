--!strict
-- Multi-Step Lantern Forging (Lv.1-20), FREE Auto-Forge (Never auto-equips!), F2P Market & Battle Pass

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local GameConfig = require(Shared:WaitForChild("GameConfig") :: ModuleScript)
local MonetizationConfig = require(Shared:WaitForChild("MonetizationConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)
local DataService = require(script.Parent.DataService)

local ForgeService = {}

local function rollDistinctSubStats(slotCount: number, rarityOrder: number): ({ Types.GearSubStat }, { [string]: number })
	local list: { Types.GearSubStat } = {}
	local bonusMap: { [string]: number } = {
		critPct = 0,
		comboPct = 0,
		counterPct = 0,
		dodgePct = 0,
		skillDmgPct = 0,
		regenPct = 0,
		stunPct = 0,
	}
	if slotCount <= 0 then
		return list, bonusMap
	end

	local pool = table.clone(GameConfig.SUBSTAT_INFO)
	for _ = 1, math.min(slotCount, #pool) do
		local pickIdx = math.random(1, #pool)
		local def = table.remove(pool, pickIdx) :: GameConfig.SubStatDef
		local rawVal = def.baseVal + math.max(0, rarityOrder - 2) * def.perOrder * (0.85 + math.random() * 0.30)
		local val = if def.id == "regenPct" or def.id == "stunPct"
			then math.floor(rawVal * 10) / 10
			else math.max(1, math.floor(rawVal))
		table.insert(list, { stat = def.id, value = val })
		bonusMap[def.id] = (bonusMap[def.id] or 0) + val
	end

	return list, bonusMap
end

local function generateGear(profile: Types.PlayerProfile, slotOverride: Types.GearSlot?, minRarityOrder: number?): Types.GearItem
	local lvlDef = GameConfig.LANTERN_LEVELS[math.clamp(profile.lanternLevel, 1, GameConfig.MAX_LANTERN_LEVEL)]
	local luckBonus = if DataService.hasPass(profile, "SuperLuck") then 0.25 else 0
	local rarity = GameConfig.rollRarityFromWeights(lvlDef.weights, luckBonus)

	if minRarityOrder and GameConfig.RARITIES[rarity].order < minRarityOrder then
		rarity = GameConfig.RARITY_ORDER[math.clamp(minRarityOrder, 1, #GameConfig.RARITY_ORDER)]
	end

	local slot = slotOverride or GameConfig.SLOTS[math.random(1, #GameConfig.SLOTS)]
	local slotInfo = GameConfig.SLOT_INFO[slot]
	local rInfo = GameConfig.RARITIES[rarity]

	local itemLevel = math.max(1, profile.level + math.floor((profile.act - 1) * 2 + profile.stage * 0.25))
	local baseScale = (1 + (itemLevel - 1) * 0.16) * rInfo.statMult
	local jitter = 0.90 + math.random() * 0.20

	local atk = math.max(1, math.floor(9 * slotInfo.atkWeight * baseScale * jitter))
	local hp = math.max(4, math.floor(34 * slotInfo.hpWeight * baseScale * jitter))
	local def = math.max(1, math.floor(4 * slotInfo.defWeight * baseScale * jitter))

	local subStats, bonusMap = rollDistinctSubStats(rInfo.subStatSlots, rInfo.order)
	local critPct = math.floor(slotInfo.critBase + math.max(0, rInfo.order - 2) * 1.2 + (bonusMap.critPct or 0))
	local comboPct = math.floor(slotInfo.comboBase + math.max(0, rInfo.order - 2) * 1.2 + (bonusMap.comboPct or 0))
	local counterPct = bonusMap.counterPct or 0
	local dodgePct = bonusMap.dodgePct or 0
	local skillDmgPct = bonusMap.skillDmgPct or 0
	local regenPct = bonusMap.regenPct or 0
	local stunPct = bonusMap.stunPct or 0

	local power = math.floor(
		atk * 2.4
			+ hp * 0.42
			+ def * 1.5
			+ critPct * 4
			+ comboPct * 4
			+ counterPct * 3
			+ dodgePct * 3
			+ skillDmgPct * 2
			+ stunPct * 4
	)

	local nameList = GameConfig.SLOT_ITEM_NAMES[slot]
	local itemName = if nameList and nameList[rInfo.order]
		then nameList[rInfo.order]
		else `{slotInfo.label} {GameConfig.SLOT_PREFIXES[math.clamp(rInfo.order, 1, #GameConfig.SLOT_PREFIXES)]}`
	return {
		id = HttpService:GenerateGUID(false),
		slot = slot,
		rarity = rarity,
		name = itemName,
		level = itemLevel,
		atk = atk,
		hp = hp,
		def = def,
		critPct = critPct,
		comboPct = comboPct,
		counterPct = counterPct,
		dodgePct = dodgePct,
		skillDmgPct = skillDmgPct,
		regenPct = regenPct,
		stunPct = stunPct,
		subStats = subStats,
		power = power,
	}
end

local function smeltItem(profile: Types.PlayerProfile, item: Types.GearItem): (number, number, boolean)
	local rInfo = GameConfig.RARITIES[item.rarity]
	local goldGain = rInfo.smeltGold + math.floor(item.level * 1.5)
	local xpGain = rInfo.smeltXp + math.floor(item.level * 0.8)
	profile.gold += goldGain
	profile.lanternXp += xpGain
	local leveled = DataService.addPlayerXp(profile, xpGain)
	return goldGain, xpGain, leveled
end

function ForgeService.grantDungeonRelicDrop(player: Player, tier: number): Types.GearItem
	local profile = DataService.getProfile(player) :: Types.PlayerProfile
	local minOrder = math.clamp(2 + math.floor((tier + 1) / 2), 3, 10)
	local item = generateGear(profile, nil, minOrder)
	profile.pendingGear = item
	return item
end

local function itemHasSubStat(item: Types.GearItem, statKey: string): boolean
	if statKey == "Any" or statKey == "" then
		return true
	end
	if item.subStats then
		for _, s in item.subStats do
			if s.stat == statKey then
				return true
			end
		end
	end
	return false
end

local function matchesAutoFilter(profile: Types.PlayerProfile, item: Types.GearItem): boolean
	local cfg = profile.autoForgeConfig
	local rOrder = GameConfig.RARITIES[item.rarity].order
	if rOrder < cfg.minRarityOrder then
		return false
	end
	local cur = profile.equipped[item.slot]
	if cur == nil then
		return true
	end
	if cfg.stopOnPowerUp and item.power > cur.power then
		return true
	end
	local f1Active = cfg.filter1Enabled and (cfg.filter1StatA ~= "Any" or cfg.filter1StatB ~= "Any")
	local f2Active = cfg.filter2Enabled and (cfg.filter2StatA ~= "Any" or cfg.filter2StatB ~= "Any")
	if not f1Active and not f2Active then
		return true
	end
	if f1Active and itemHasSubStat(item, cfg.filter1StatA) and itemHasSubStat(item, cfg.filter1StatB) then
		return true
	end
	if f2Active and itemHasSubStat(item, cfg.filter2StatA) and itemHasSubStat(item, cfg.filter2StatB) then
		return true
	end
	return false
end

function ForgeService.forgeOnce(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	if profile.pendingGear ~= nil then
		return false, "Équipez ou vendez l'objet en attente d'abord !"
	end
	if profile.lanternCharges < 1 then
		return false, "Plus de Charges de Lanterne !"
	end

	local count = math.clamp(profile.autoForgeConfig.batchCount or 1, 1, math.min(5, profile.lanternCharges))
	local rolled: { Types.GearItem } = {}
	for _ = 1, count do
		profile.lanternCharges -= 1
		profile.statsTracker.forges += 1
		profile.lanternStepForges += 1
		profile.passXp += 2
		DataService.advanceQuest(profile, "forge", 1)
		table.insert(rolled, generateGear(profile))
	end

	local bestMatched: Types.GearItem? = nil
	for _, it in rolled do
		if matchesAutoFilter(profile, it) then
			if not bestMatched or it.power > bestMatched.power then
				bestMatched = it
			end
		end
	end

	local keep = bestMatched
	local smeltGold = 0
	local smeltXp = 0
	local smeltCount = 0
	for _, it in rolled do
		if it ~= keep then
			local g, x = smeltItem(profile, it)
			smeltGold += g
			smeltXp += x
			smeltCount += 1
		end
	end
	if smeltCount > 0 then
		DataService.setLastAutoSmelt(player, smeltGold, smeltXp, smeltCount)
	end

	if keep then
		profile.pendingGear = keep
		DataService.updateLeaderstats(player, profile)
		local rInfo = GameConfig.RARITIES[keep.rarity]
		return true, `Forgé (x{count}) : [{rInfo.name}] {keep.name} (PWR {keep.power})`
	end
	DataService.updateLeaderstats(player, profile)
	return true, `Forgé (x{count}) : {smeltCount} objet(s) sous le filtre vendu(s) (+{smeltGold} Or) !`
end

function ForgeService.equipPending(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.pendingGear then
		return false, "Aucun objet à équiper."
	end
	local pending = profile.pendingGear
	local oldItem = profile.equipped[pending.slot]
	profile.equipped[pending.slot] = pending
	profile.pendingGear = nil

	local msg = `Équipé : {pending.name}!`
	if oldItem then
		local goldGain, xpGain, leveled = smeltItem(profile, oldItem)
		local lvlTxt = if leveled then ` (Niv.{profile.level}!)` else ""
		msg = `Équipé : {pending.name} (+{goldGain} Or, +{xpGain} XP{lvlTxt})`
	end
	DataService.updateLeaderstats(player, profile)
	return true, msg
end

function ForgeService.smeltPending(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.pendingGear then
		return false, "Aucun objet à fondre."
	end
	local pending = profile.pendingGear
	profile.pendingGear = nil
	local goldGain, xpGain, leveled = smeltItem(profile, pending)
	DataService.updateLeaderstats(player, profile)
	local lvlTxt = if leveled then ` (Niv.{profile.level}!)` else ""
	return true, `Fondu : +{goldGain} Or & +{xpGain} XP{lvlTxt}`
end

function ForgeService.upgradeLantern(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	if profile.lanternLevel >= GameConfig.MAX_LANTERN_LEVEL then
		return false, "Forge déjà au niveau maximum !"
	end
	local lvlDef = GameConfig.LANTERN_LEVELS[profile.lanternLevel]
	if profile.lanternStepForges < lvlDef.forgesPerStep then
		return false, `Forgez encore {lvlDef.forgesPerStep - profile.lanternStepForges} objet(s) ({profile.lanternStepForges}/{lvlDef.forgesPerStep}).`
	end
	if profile.gold < lvlDef.goldPerStep then
		return false, `Il faut {lvlDef.goldPerStep} Or pour valider ce palier.`
	end

	profile.gold -= lvlDef.goldPerStep
	profile.lanternStepForges -= lvlDef.forgesPerStep
	profile.lanternStep += 1

	if profile.lanternStep >= lvlDef.stepsRequired then
		profile.lanternLevel += 1
		profile.lanternStep = 0
		DataService.updateLeaderstats(player, profile)
		return true, `Lanterne améliorée au Niv.{profile.lanternLevel} !`
	end

	DataService.updateLeaderstats(player, profile)
	return true, `Palier Forge {profile.lanternStep}/{lvlDef.stepsRequired} validé !`
end

-- Auto-Forge is 100% FREE for all players and NEVER auto-equips!
function ForgeService.toggleAutoForge(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	profile.autoForgeEnabled = not profile.autoForgeEnabled
	return true, if profile.autoForgeEnabled then "Auto-Forge activée (Gratuit)" else "Auto-Forge en pause"
end

function ForgeService.setAutoSellOrder(player: Player, order: number): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local clamped = math.clamp(math.floor(order), 1, 12)
	profile.autoSellBelowOrder = clamped
	profile.autoForgeConfig.minRarityOrder = clamped
	local rId = GameConfig.RARITY_ORDER[clamped]
	local rName = GameConfig.RARITIES[rId].name
	return true, `Auto-Allumer : {rName}+`
end

function ForgeService.setAutoForgeConfig(player: Player, rawCfg: any): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or typeof(rawCfg) ~= "table" then
		return false, "Configuration invalide."
	end
	local cfg = profile.autoForgeConfig
	if typeof(rawCfg.minRarityOrder) == "number" then
		cfg.minRarityOrder = math.clamp(math.floor(rawCfg.minRarityOrder), 1, 12)
		profile.autoSellBelowOrder = cfg.minRarityOrder
	end
	if typeof(rawCfg.filter1Enabled) == "boolean" then
		cfg.filter1Enabled = rawCfg.filter1Enabled
	end
	if typeof(rawCfg.filter2Enabled) == "boolean" then
		cfg.filter2Enabled = rawCfg.filter2Enabled
	end
	if typeof(rawCfg.filter1StatA) == "string" then
		cfg.filter1StatA = rawCfg.filter1StatA
	end
	if typeof(rawCfg.filter1StatB) == "string" then
		cfg.filter1StatB = rawCfg.filter1StatB
	end
	if typeof(rawCfg.filter2StatA) == "string" then
		cfg.filter2StatA = rawCfg.filter2StatA
	end
	if typeof(rawCfg.filter2StatB) == "string" then
		cfg.filter2StatB = rawCfg.filter2StatB
	end
	if typeof(rawCfg.batchCount) == "number" then
		cfg.batchCount = math.clamp(math.floor(rawCfg.batchCount), 1, 5)
	end
	if typeof(rawCfg.stopOnPowerUp) == "boolean" then
		cfg.stopOnPowerUp = rawCfg.stopOnPowerUp
	end
	return true, "Paramètres Auto-Allumer enregistrés !"
end

local function grantPassTier(profile: Types.PlayerProfile, tierDef: Types.PassTierDef, isPremium: boolean): boolean
	local key = tostring(tierDef.tier)
	if profile.passXp < tierDef.xpRequired then
		return false
	end
	if isPremium then
		if not profile.passPremium or profile.claimedPremiumPass[key] then
			return false
		end
		profile.claimedPremiumPass[key] = true
		DataService.applyBundle(profile, tierDef.premiumReward)
		if tierDef.premiumPetId then
			local pet = profile.ownedPets[tierDef.premiumPetId]
			if pet then
				pet.copies += 2
			else
				profile.ownedPets[tierDef.premiumPetId] = { level = 1, copies = 0 }
			end
		end
		return true
	else
		if profile.claimedFreePass[key] then
			return false
		end
		profile.claimedFreePass[key] = true
		DataService.applyBundle(profile, tierDef.freeReward)
		if tierDef.freePetId then
			local pet = profile.ownedPets[tierDef.freePetId]
			if pet then
				pet.copies += 1
			else
				profile.ownedPets[tierDef.freePetId] = { level = 1, copies = 0 }
			end
		end
		return true
	end
end

function ForgeService.claimPassTier(player: Player, tier: number, isPremium: boolean): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local def = GameConfig.BATTLE_PASS_TIERS[tier]
	if not def then
		return false, "Palier invalide."
	end
	if grantPassTier(profile, def, isPremium) then
		DataService.updateLeaderstats(player, profile)
		return true, `Palier {tier} réclamé !`
	end
	return false, "Palier indisponible."
end

function ForgeService.claimAllPass(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local count = 0
	for _, tierDef in GameConfig.BATTLE_PASS_TIERS do
		if grantPassTier(profile, tierDef, false) then
			count += 1
		end
		if grantPassTier(profile, tierDef, true) then
			count += 1
		end
	end
	if count == 0 then
		return false, "Aucune récompense prête à réclamer."
	end
	DataService.updateLeaderstats(player, profile)
	return true, `{count} récompense(s) du Pass S1 réclamée(s) !`
end

function ForgeService.claimPassExtraChest(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local maxTier = GameConfig.BATTLE_PASS_TIERS[#GameConfig.BATTLE_PASS_TIERS]
	if not maxTier or profile.passXp < maxTier.xpRequired then
		return false, "Atteignez le rang 30 du Passe d'abord !"
	end
	local earned = math.min(GameConfig.PASS_EXTRA_MAX, math.floor((profile.passXp - maxTier.xpRequired) / GameConfig.PASS_EXTRA_STEP_XP))
	local claimed = profile.passExtraClaimed or 0
	if earned <= claimed then
		return false, "Accumulez 100 XP de Passe par coffre supplémentaire !"
	end
	local qty = earned - claimed
	profile.passExtraClaimed = earned
	profile.gems += qty * 50
	profile.petTickets += qty * 3
	profile.skillTickets += qty * 3
	DataService.updateLeaderstats(player, profile)
	return true, `{qty} Grand(s) Coffre(s) Pass S1 : +{qty * 50} 💎, +{qty * 3} T.Pets & T.Sorts !`
end

function ForgeService.buyF2PItem(player: Player, itemKey: string): (boolean, string)
	local profile = DataService.getProfile(player)
	local item = MonetizationConfig.getF2PItem(itemKey)
	if not profile or not item then
		return false, "Article invalide."
	end
	local actualCost = if item.key == "BuyChargesGold"
		then math.floor(item.cost * (1.85 ^ math.max(0, profile.lanternLevel - 1)))
		else item.cost
	if item.currency == "Gold" then
		if profile.gold < actualCost then
			return false, `Il faut {actualCost} Or.`
		end
		profile.gold -= actualCost
	else
		if profile.gems < actualCost then
			return false, `Il faut {actualCost} 💎.`
		end
		profile.gems -= actualCost
	end
	DataService.applyBundle(profile, item.rewards)
	if item.goldBoostSeconds then
		profile.goldBoostUntil = math.max(os.time(), profile.goldBoostUntil) + item.goldBoostSeconds
	end
	if item.xpBoostSeconds then
		profile.xpBoostUntil = math.max(os.time(), profile.xpBoostUntil or 0) + item.xpBoostSeconds
	end
	DataService.updateLeaderstats(player, profile)
	return true, `Acheté : {item.title} !`
end

function ForgeService.startBackgroundLoops()
	task.spawn(function()
		while true do
			task.wait(GameConfig.LANTERN_REGEN_SECONDS)
			for _, player in Players:GetPlayers() do
				local profile = DataService.getProfile(player)
				if profile and profile.lanternCharges < GameConfig.MAX_LANTERN_CAP then
					profile.lanternCharges += 1
					DataService.syncPlayer(player)
				end
			end
		end
	end)

	local lastAutoAt: { [Player]: number } = {}
	task.spawn(function()
		while true do
			task.wait(0.35)
			local now = os.clock()
			for _, player in Players:GetPlayers() do
				local profile = DataService.getProfile(player)
				if profile and profile.autoForgeEnabled and profile.lanternCharges >= 1 and profile.pendingGear == nil then
					local interval = if DataService.hasPass(profile, "Speed2x") then 0.45 else 0.85
					if now - (lastAutoAt[player] or 0) < interval then
						continue
					end
					lastAutoAt[player] = now

					local batch = math.clamp(profile.autoForgeConfig.batchCount or 1, 1, math.min(5, profile.lanternCharges))
					local bestMatch: Types.GearItem? = nil
					local smeltGold = 0
					local smeltXp = 0
					local smeltCount = 0

					for _ = 1, batch do
						profile.lanternCharges -= 1
						profile.statsTracker.forges += 1
						profile.lanternStepForges += 1
						profile.passXp += 2
						DataService.advanceQuest(profile, "forge", 1)

						local item = generateGear(profile)
						if matchesAutoFilter(profile, item) then
							if not bestMatch then
								bestMatch = item
							elseif item.power > bestMatch.power then
								local g, x = smeltItem(profile, bestMatch)
								smeltGold += g
								smeltXp += x
								smeltCount += 1
								bestMatch = item
							else
								local g, x = smeltItem(profile, item)
								smeltGold += g
								smeltXp += x
								smeltCount += 1
							end
						else
							local g, x = smeltItem(profile, item)
							smeltGold += g
							smeltXp += x
							smeltCount += 1
						end
					end

					if smeltCount > 0 then
						DataService.setLastAutoSmelt(player, smeltGold, smeltXp, smeltCount)
					end

					if bestMatch then
						-- Never auto-equip: present to player so they choose Équiper or Vendre!
						profile.pendingGear = bestMatch
						DataService.updateLeaderstats(player, profile)
						local rName = GameConfig.RARITIES[bestMatch.rarity].name
						DataService.syncPlayer(player, `Auto-Allumer : [{rName}] {bestMatch.name} !`)
					else
						DataService.updateLeaderstats(player, profile)
						DataService.syncPlayer(player)
					end
				end
			end
		end
	end)
end

return ForgeService
