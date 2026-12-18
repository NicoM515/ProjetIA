--!strict
-- Clans / Guilde Service: Check-In, Donations, Flame Cavern Boss & Clan Shop

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local ClanConfig = require(Shared:WaitForChild("ClanConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)

local DataService = require(script.Parent.DataService)

local ClanService = {}

local onStartClanBossFight: ((player: Player) -> ())? = nil

function ClanService.setClanBossCombatStarter(fn: (player: Player) -> ())
	onStartClanBossFight = fn
end

local function addClanXp(clan: Types.ClanState, xp: number): boolean
	clan.clanXp += xp
	local leveled = false
	while clan.clanLevel < ClanConfig.MAX_CLAN_LEVEL do
		local need = ClanConfig.getXpForLevel(clan.clanLevel)
		if clan.clanXp >= need then
			clan.clanXp -= need
			clan.clanLevel += 1
			leveled = true
		else
			break
		end
	end
	return leveled
end

function ClanService.checkDailyReset(profile: Types.PlayerProfile)
	if not profile.clan then
		return
	end
	local today = math.floor(os.time() / 86400)
	if profile.clan.lastResetDay ~= today then
		profile.clan.donatesLeft = ClanConfig.MAX_DAILY_DONATES
		profile.clan.bossAttemptsLeft = ClanConfig.MAX_BOSS_ATTEMPTS
		profile.clan.dailyBossDamage = 0
		profile.clan.claimedLavaChests = {}
		profile.clan.lastResetDay = today
		if profile.clan.members[1] then
			profile.clan.members[1].donatedToday = 0
		end
	end
end

function ClanService.cycleClanName(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.clan then
		return false, "Profil introuvable."
	end
	local names = ClanConfig.PRESET_CLAN_NAMES
	local curIdx = table.find(names, profile.clan.clanName) or 1
	local nextIdx = (curIdx % #names) + 1
	profile.clan.clanName = names[nextIdx]
	return true, `Clan renommé : {profile.clan.clanName} !`
end

function ClanService.dailyCheckIn(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.clan then
		return false, "Profil introuvable."
	end
	ClanService.checkDailyReset(profile)
	local today = math.floor(os.time() / 86400)
	if profile.clan.checkedInDay == today then
		return false, "Pointage au Feu de Camp déjà effectué aujourd'hui !"
	end
	profile.clan.checkedInDay = today
	profile.clan.clanCoins += ClanConfig.CHECKIN_COINS
	profile.gems += ClanConfig.CHECKIN_GEMS
	local leveled = addClanXp(profile.clan, ClanConfig.CHECKIN_XP)
	local msg = `Feu de Camp : +{ClanConfig.CHECKIN_COINS} Pièces Clan, +{ClanConfig.CHECKIN_GEMS} 💎 !`
	if leveled then
		msg = msg .. ` • Clan Niv.{profile.clan.clanLevel} !`
	end
	profile.clan.lastLog = msg
	DataService.updateLeaderstats(player, profile)
	return true, msg
end

function ClanService.donate(player: Player, mode: string): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.clan then
		return false, "Profil introuvable."
	end
	ClanService.checkDailyReset(profile)
	local clan = profile.clan
	if clan.donatesLeft < 1 then
		return false, "Plus de dons de Clan disponibles aujourd'hui !"
	end

	local xpGain = 25
	local coinGain = 35
	if mode == "Gems" then
		if profile.gems < ClanConfig.DONATE_GEM_COST then
			return false, `Il faut {ClanConfig.DONATE_GEM_COST} 💎 !`
		end
		profile.gems -= ClanConfig.DONATE_GEM_COST
		xpGain = 65
		coinGain = 90
	else
		if profile.gold < ClanConfig.DONATE_GOLD_COST then
			return false, `Il faut {ClanConfig.DONATE_GOLD_COST} Or !`
		end
		profile.gold -= ClanConfig.DONATE_GOLD_COST
	end

	clan.donatesLeft -= 1
	clan.clanCoins += coinGain
	if clan.members[1] then
		clan.members[1].donatedToday += 1
		clan.members[1].power = DataService.computeStats(profile).power
	end
	local leveled = addClanXp(clan, xpGain)
	local msg = `Don au Clan : +{coinGain} Pièces, +{xpGain} EXP`
	if leveled then
		msg = msg .. ` • Clan Niv.{clan.clanLevel} !`
	end
	clan.lastLog = msg
	DataService.updateLeaderstats(player, profile)
	return true, msg
end

function ClanService.attackClanBoss(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.clan then
		return false, "Profil introuvable."
	end
	ClanService.checkDailyReset(profile)
	local clan = profile.clan
	if clan.bossAttemptsLeft < 1 then
		return false, "Plus d'essais à la Caverne des Flammes aujourd'hui !"
	end

	clan.bossAttemptsLeft -= 1
	if onStartClanBossFight then
		onStartClanBossFight(player)
		return true, "Combat contre le Colosse des Flammes lancé !"
	end

	local stats = DataService.computeStats(profile)
	local dmg = math.max(180, math.floor(stats.atk * 18))
	local res = ClanService.resolveClanBossFight(player, dmg, dmg >= clan.bossHp)
	return true, `{res.title} — {res.rewardText}`
end

function ClanService.resolveClanBossFight(player: Player, dmg: number, _killedFlag: boolean?): Types.CombatResultInfo
	local profile = DataService.getProfile(player)
	if not profile or not profile.clan then
		return {
			mode = "ClanBoss",
			won = false,
			title = "CAVERNE DES FLAMMES",
			subtitle = "Profil introuvable",
			rewardText = "",
			canRetry = false,
			canNext = false,
		}
	end
	local clan = profile.clan
	local dealt = math.max(100, math.floor(dmg))
	clan.dailyBossDamage += dealt
	clan.bestBossDamage = math.max(clan.bestBossDamage or 0, dealt)
	clan.bossHp = math.max(0, clan.bossHp - dealt)

	local killed = clan.bossHp <= 0
	local msg: string
	if killed then
		clan.clanCoins += 120
		profile.gems += 100
		if profile.relics then
			profile.relics.shards += 8
		end
		addClanXp(clan, 80)
		local clearedLv = clan.bossLevel
		clan.bossLevel += 1
		clan.bossMaxHp = ClanConfig.getBossMaxHp(clan.bossLevel)
		clan.bossHp = clan.bossMaxHp
		msg = `Colosse Niv.{clearedLv} vaincu ({dealt} DMG) ! +120 Pièces, +100 💎, +8 Éclats !`
	else
		clan.clanCoins += 45
		profile.gold += 250
		msg = `Caverne : {dealt} DMG infligés au Colosse ! +45 Pièces, +250 Or`
	end
	clan.lastLog = msg
	DataService.updateLeaderstats(player, profile)
	return {
		mode = "ClanBoss",
		won = true,
		title = if killed then "COLOSSE DE CLAN VAINCU !" else "ASSAUT SUR LE COLOSSE !",
		subtitle = `Dégâts infligés : {dealt}  •  Essais restants : {clan.bossAttemptsLeft}`,
		rewardText = msg,
		canRetry = clan.bossAttemptsLeft > 0,
		canNext = killed and clan.bossAttemptsLeft > 0,
	}
end

function ClanService.raidClanBoss(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.clan then
		return false, "Profil introuvable."
	end
	ClanService.checkDailyReset(profile)
	local clan = profile.clan
	local best = clan.bestBossDamage or 0
	if best <= 0 then
		return false, "Faites d'abord un combat Défi pour enregistrer votre record de dégâts !"
	end
	if clan.bossAttemptsLeft < 1 then
		return false, "Plus d'essais à la Caverne des Flammes aujourd'hui !"
	end
	clan.bossAttemptsLeft -= 1
	local res = ClanService.resolveClanBossFight(player, best, best >= clan.bossHp)
	return true, `Raid express ({best} DMG) : {res.rewardText}`
end

function ClanService.claimLavaChest(player: Player, chestId: string): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.clan then
		return false, "Profil introuvable."
	end
	ClanService.checkDailyReset(profile)
	local clan = profile.clan
	if not clan.claimedLavaChests then
		clan.claimedLavaChests = {}
	end
	local claimed = clan.claimedLavaChests :: { [string]: boolean }
	if claimed[chestId] then
		return false, "Coffre de lave déjà récupéré !"
	end
	local target: ClanConfig.LavaChestMilestone? = nil
	for _, mc in ClanConfig.LAVA_CHESTS do
		if mc.id == chestId then
			target = mc
			break
		end
	end
	if not target then
		return false, "Coffre introuvable."
	end
	if clan.dailyBossDamage < target.threshold then
		return false, `Atteignez {target.threshold} dégâts du jour pour ouvrir ce coffre !`
	end
	claimed[chestId] = true
	clan.clanCoins += target.coins
	profile.gems += target.gems
	if profile.relics then
		profile.relics.shards += target.shards
	end
	DataService.updateLeaderstats(player, profile)
	return true, `Coffre de Lave {target.label} : +{target.coins} Pièces Clan, +{target.gems} 💎, +{target.shards} Éclats !`
end

function ClanService.buyShopItem(player: Player, itemId: string): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.clan then
		return false, "Profil introuvable."
	end
	local chosen: ClanConfig.ClanShopItem? = nil
	for _, it in ClanConfig.CLAN_SHOP do
		if it.id == itemId then
			chosen = it
			break
		end
	end
	if not chosen then
		return false, "Article introuvable."
	end
	if profile.clan.clanCoins < chosen.costCoins then
		return false, `Il faut {chosen.costCoins} Pièces de Clan !`
	end
	profile.clan.clanCoins -= chosen.costCoins
	if chosen.rewardKind == "Shards" and profile.relics then
		profile.relics.shards += chosen.amount
	elseif chosen.rewardKind == "Charges" then
		profile.lanternCharges += chosen.amount
	elseif chosen.rewardKind == "PetTickets" then
		profile.petTickets += chosen.amount
	elseif chosen.rewardKind == "SkillTickets" then
		profile.skillTickets += chosen.amount
	elseif chosen.rewardKind == "Hammers" then
		profile.hammers += chosen.amount
	elseif chosen.rewardKind == "Pickaxes" and profile.manor then
		profile.manor.pickaxes += chosen.amount
	end
	DataService.updateLeaderstats(player, profile)
	return true, `{chosen.name} acheté !`
end

return ClanService
