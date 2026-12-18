--!strict
-- Gacha for 55 Anime Pets (x1/x10/x35/x100, max 2 slots + 3rd via PetSlot3 GamePass) & 15 Active Skills

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local GameConfig = require(Shared:WaitForChild("GameConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)
local DataService = require(script.Parent.DataService)

local GachaService = {}

local function getGemCost(count: number): number
	if count == 100 then
		return 4800
	elseif count == 35 then
		return 1800
	elseif count == 15 then
		return 800
	elseif count == 10 then
		return 550
	end
	return 60
end

local function spendTicketsOrMixed(profile: Types.PlayerProfile, isPet: boolean, count: number): (boolean, string?)
	local haveTickets = if isPet then profile.petTickets else profile.skillTickets
	if haveTickets >= count then
		if isPet then
			profile.petTickets -= count
		else
			profile.skillTickets -= count
		end
		return true, nil
	end
	if haveTickets > 0 then
		local missing = count - haveTickets
		local gemNeeded = missing * 55
		if profile.gems >= gemNeeded then
			if isPet then
				profile.petTickets = 0
			else
				profile.skillTickets = 0
			end
			profile.gems -= gemNeeded
			return true, nil
		end
		return false, `Pas assez de Tickets ({count}) ou {gemNeeded} 💎 pour compléter !`
	end
	local gemCost = getGemCost(count)
	if profile.gems < gemCost then
		return false, `Pas assez de Tickets ({count}) ou Diamants ({gemCost} 💎) !`
	end
	profile.gems -= gemCost
	return true, nil
end

local function stepBannerOne(banner: Types.GachaBannerState)
	banner.totalPulls += 1
	banner.xp += 1
	while banner.level < GameConfig.MAX_BANNER_LEVEL do
		local needed = GameConfig.BANNER_LEVELS[banner.level].xpRequired
		if banner.xp >= needed then
			banner.xp -= needed
			banner.level += 1
		else
			break
		end
	end
end

local function rollWithBannerAndPity(banner: Types.GachaBannerState, luckBonus: number, secretRateMult: number?): Types.RarityId
	local lv = math.clamp(banner.level, 1, GameConfig.MAX_BANNER_LEVEL)
	local bannerDef = GameConfig.BANNER_LEVELS[lv]
	local pityTarget = GameConfig.getHighestUnlockedBannerRarity(lv)
	local pityOrder = GameConfig.RARITIES[pityTarget].order
	local curPity = (banner.pityCounter or 0) + 1

	local weights = table.clone(bannerDef.weights)
	if secretRateMult and (weights.Secret or 0) > 0 then
		weights.Secret = math.floor(weights.Secret * secretRateMult)
	end

	local rarity: Types.RarityId
	if curPity >= GameConfig.BANNER_PITY_THRESHOLD then
		rarity = pityTarget
		banner.pityCounter = 0
	else
		rarity = GameConfig.rollRarityFromWeights(weights, luckBonus)
		if GameConfig.RARITIES[rarity].order >= pityOrder then
			banner.pityCounter = 0
		else
			banner.pityCounter = curPity
		end
	end

	stepBannerOne(banner)
	return rarity
end

local function rollFromPool<T>(items: { T & { rarity: Types.RarityId } }, rarity: Types.RarityId): T
	local pool: { T } = {}
	for _, entry in items do
		if entry.rarity == rarity then
			table.insert(pool, entry)
		end
	end
	if #pool == 0 then
		local targetOrder = GameConfig.RARITIES[rarity].order
		for idx = #GameConfig.GACHA_RARITY_ORDER, 1, -1 do
			local rName = GameConfig.GACHA_RARITY_ORDER[idx]
			if GameConfig.RARITIES[rName].order <= targetOrder then
				for _, entry in items do
					if entry.rarity == rName then
						table.insert(pool, entry)
					end
				end
				if #pool > 0 then
					break
				end
			end
		end
	end
	if #pool == 0 then
		return items[1]
	end
	return pool[math.random(1, #pool)]
end

local function isValidPullCount(count: number): boolean
	return count == 1 or count == 10 or count == 15 or count == 35 or count == 100
end

function GachaService.summonPets(player: Player, count: number, _bannerIdArg: string?): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	if not isValidPullCount(count) then
		return false, "Quantité invalide."
	end

	local universePool = GameConfig.PETS
	local secretRateMult = 1.0

	local okPay, errPay = spendTicketsOrMixed(profile, true, count)
	if not okPay then
		return false, errPay or "Ressources insuffisantes."
	end

	local startLevel = profile.petBanner.level
	local luckBonus = if DataService.hasPass(profile, "SuperLuck") then 0.25 else 0
	local pulls: { Types.GachaPullResult } = {}

	for _ = 1, count do
		local rarity = rollWithBannerAndPity(profile.petBanner, luckBonus, secretRateMult)
		local pet = rollFromPool(universePool, rarity)
		local existing = profile.ownedPets[pet.id]
		local isNew = existing == nil
		if existing then
			existing.copies += 1
		else
			profile.ownedPets[pet.id] = { level = 1, copies = 0 }
		end
		table.insert(pulls, {
			kind = "Pet",
			id = pet.id,
			name = pet.name,
			rarity = pet.rarity,
			isNew = isNew,
			colorHex = pet.colorHex,
		})
	end

	profile.statsTracker.petPulls += count
	profile.passXp += count
	DataService.advanceQuest(profile, "petPull", count)
	DataService.setLastGachaPulls(player, pulls)
	DataService.updateLeaderstats(player, profile)

	if profile.petBanner.level > startLevel then
		return true, `Invocation Familiers x{count} ! Bannière → Niv.{profile.petBanner.level} !`
	end
	return true, `Invocation Familiers x{count} terminée !`
end

function GachaService.summonSkills(player: Player, count: number): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	if not isValidPullCount(count) then
		return false, "Quantité invalide."
	end

	local okPay, errPay = spendTicketsOrMixed(profile, false, count)
	if not okPay then
		return false, errPay or "Ressources insuffisantes."
	end

	local startLevel = profile.skillBanner.level
	local luckBonus = if DataService.hasPass(profile, "SuperLuck") then 0.25 else 0
	local pulls: { Types.GachaPullResult } = {}

	for _ = 1, count do
		local rarity = rollWithBannerAndPity(profile.skillBanner, luckBonus)
		local sk = rollFromPool(GameConfig.SKILLS, rarity)
		local existing = profile.ownedSkills[sk.id]
		local isNew = existing == nil
		if existing then
			existing.copies += 1
		else
			profile.ownedSkills[sk.id] = { level = 1, copies = 0 }
		end
		table.insert(pulls, {
			kind = "Skill",
			id = sk.id,
			name = sk.name,
			rarity = sk.rarity,
			isNew = isNew,
			colorHex = sk.colorHex,
		})
	end

	profile.statsTracker.skillPulls += count
	profile.passXp += count
	DataService.advanceQuest(profile, "skillPull", count)
	DataService.setLastGachaPulls(player, pulls)
	DataService.updateLeaderstats(player, profile)

	if profile.skillBanner.level > startLevel then
		return true, `Invocation x{count} ! Bannière Sorts → Niv.{profile.skillBanner.level} !`
	end
	return true, `Invocation x{count} Sorts terminée !`
end

function GachaService.freeDailySummon(player: Player, kind: "Pet" | "Skill", _bannerIdArg: string?): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	DataService.syncDailyGacha(profile)

	local count = 15
	local luckBonus = if DataService.hasPass(profile, "SuperLuck") then 0.25 else 0
	local pulls: { Types.GachaPullResult } = {}

	if kind == "Pet" then
		if (profile.freeGachaPetUsed or 0) >= 3 then
			return false, "Tirages gratuits Familiers épuisés aujourd'hui (3/3) !"
		end
		profile.freeGachaPetUsed += 1

		local universePool = GameConfig.PETS
		local secretRateMult = 1.0
		local startLevel = profile.petBanner.level

		for _ = 1, count do
			local rarity = rollWithBannerAndPity(profile.petBanner, luckBonus, secretRateMult)
			local pet = rollFromPool(universePool, rarity)
			local existing = profile.ownedPets[pet.id]
			local isNew = existing == nil
			if existing then
				existing.copies += 1
			else
				profile.ownedPets[pet.id] = { level = 1, copies = 0 }
			end
			table.insert(pulls, {
				kind = "Pet",
				id = pet.id,
				name = pet.name,
				rarity = pet.rarity,
				isNew = isNew,
				colorHex = pet.colorHex,
			})
		end
		profile.statsTracker.petPulls += count
		profile.passXp += count
		DataService.advanceQuest(profile, "petPull", count)
		DataService.setLastGachaPulls(player, pulls)
		DataService.updateLeaderstats(player, profile)
		local left = math.max(0, 3 - profile.freeGachaPetUsed)
		if profile.petBanner.level > startLevel then
			return true, `Tirage gratuit x15 ({left}/3 restants) ! Bannière → Niv.{profile.petBanner.level}`
		end
		return true, `Tirage gratuit Acolytes x15 ! ({left}/3 restants)`
	else
		if (profile.freeGachaSkillUsed or 0) >= 3 then
			return false, "Tirages gratuits Compétences épuisés aujourd'hui (3/3) !"
		end
		profile.freeGachaSkillUsed += 1
		local startLevel = profile.skillBanner.level

		for _ = 1, count do
			local rarity = rollWithBannerAndPity(profile.skillBanner, luckBonus)
			local sk = rollFromPool(GameConfig.SKILLS, rarity)
			local existing = profile.ownedSkills[sk.id]
			local isNew = existing == nil
			if existing then
				existing.copies += 1
			else
				profile.ownedSkills[sk.id] = { level = 1, copies = 0 }
			end
			table.insert(pulls, {
				kind = "Skill",
				id = sk.id,
				name = sk.name,
				rarity = sk.rarity,
				isNew = isNew,
				colorHex = sk.colorHex,
			})
		end
		profile.statsTracker.skillPulls += count
		profile.passXp += count
		DataService.advanceQuest(profile, "skillPull", count)
		DataService.setLastGachaPulls(player, pulls)
		DataService.updateLeaderstats(player, profile)
		local left = math.max(0, 3 - profile.freeGachaSkillUsed)
		if profile.skillBanner.level > startLevel then
			return true, `Tirage gratuit x15 ({left}/3 restants) ! Bannière Sorts → Niv.{profile.skillBanner.level}`
		end
		return true, `Tirage gratuit Compétences x15 ! ({left}/3 restants)`
	end
end

function GachaService.equipPet(player: Player, petId: string): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.ownedPets[petId] then
		return false, "Compagnon non possédé."
	end
	for _, id in profile.equippedPets do
		if id == petId then
			return false, "Déjà dans l'escouade."
		end
	end
	local maxSlots = GameConfig.getUnlockedPetSlots(DataService.hasPass(profile, "PetSlot3"), profile.act, profile.stage)
	if #profile.equippedPets < maxSlots then
		table.insert(profile.equippedPets, petId)
	else
		profile.equippedPets[maxSlots] = petId
	end
	if profile.presets[profile.activePreset] then
		profile.presets[profile.activePreset].pets = table.clone(profile.equippedPets)
	end
	DataService.updateLeaderstats(player, profile)
	local def = GameConfig.getPetDef(petId)
	return true, `{if def then def.name else petId} déployé !`
end

function GachaService.unequipPet(player: Player, petId: string): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	if #profile.equippedPets <= 1 then
		return false, "Gardez au moins 1 Compagnon actif."
	end
	local idx = table.find(profile.equippedPets, petId)
	if idx then
		table.remove(profile.equippedPets, idx)
		if profile.presets[profile.activePreset] then
			profile.presets[profile.activePreset].pets = table.clone(profile.equippedPets)
		end
		DataService.updateLeaderstats(player, profile)
		return true, "Compagnon retiré de l'escouade."
	end
	return false, "Compagnon non équipé."
end

function GachaService.upgradeAllPets(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local upgraded = 0
	for _, entry in profile.ownedPets do
		while entry.copies >= GameConfig.getCopiesRequiredForLevel(entry.level) do
			entry.copies -= GameConfig.getCopiesRequiredForLevel(entry.level)
			entry.level += 1
			upgraded += 1
		end
	end
	if upgraded == 0 then
		return false, "Pas assez de doublons pour améliorer."
	end
	DataService.updateLeaderstats(player, profile)
	return true, `{upgraded} amélioration(s) de Compagnon appliquée(s) !`
end

function GachaService.equipSkill(player: Player, skillId: string): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.ownedSkills[skillId] then
		return false, "Sort non possédé."
	end
	for _, id in profile.equippedSkills do
		if id == skillId then
			return false, "Sort déjà équipé."
		end
	end
	local maxSlots = GameConfig.getUnlockedSkillSlots(profile.act, profile.stage)
	if #profile.equippedSkills < maxSlots then
		table.insert(profile.equippedSkills, skillId)
	else
		profile.equippedSkills[maxSlots] = skillId
	end
	if profile.presets[profile.activePreset] then
		profile.presets[profile.activePreset].skills = table.clone(profile.equippedSkills)
	end
	local def = GameConfig.getSkillDef(skillId)
	return true, `{if def then def.name else skillId} équipé !`
end

function GachaService.unequipSkill(player: Player, skillId: string): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	if #profile.equippedSkills <= 1 then
		return false, "Gardez au moins 1 Sort équipé."
	end
	local idx = table.find(profile.equippedSkills, skillId)
	if idx then
		table.remove(profile.equippedSkills, idx)
		if profile.presets[profile.activePreset] then
			profile.presets[profile.activePreset].skills = table.clone(profile.equippedSkills)
		end
		return true, "Sort retiré."
	end
	return false, "Sort non équipé."
end

function GachaService.upgradeAllSkills(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local upgraded = 0
	for _, entry in profile.ownedSkills do
		while entry.copies >= GameConfig.getCopiesRequiredForLevel(entry.level) do
			entry.copies -= GameConfig.getCopiesRequiredForLevel(entry.level)
			entry.level += 1
			upgraded += 1
		end
	end
	if upgraded == 0 then
		return false, "Pas assez de fragments de Sorts."
	end
	DataService.updateLeaderstats(player, profile)
	return true, `{upgraded} Sort(s) amélioré(s) !`
end

return GachaService
