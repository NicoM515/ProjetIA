--!strict
-- WorldBossService: Traversée de la Porte d'Abîme (Boss Mondial Serveur, IMG_4910)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)
local WorldBossConfig = require(Shared:WaitForChild("WorldBossConfig") :: ModuleScript)

local DataService = require(script.Parent.DataService)

local WorldBossService = {}

local onStartWorldBossFight: ((player: Player) -> ())? = nil

-- Server-wide World Boss tally (seeded with NPC champions, updated live by real players)
local serverResetDay = WorldBossConfig.getUtcDayKey()
local serverBonusDamage = 3200
local npcBaselineEntries: { Types.WorldBossLeaderEntry } = {
	{ name = "FanziFR", power = 1480, damage = 1450 },
	{ name = "KaelSpore", power = 1120, damage = 980 },
	{ name = "BolexPrime", power = 890, damage = 770 },
}
local playerDamageMap: { [number]: { name: string, power: number, heroClass: string, damage: number } } = {}

local function ensureServerDayReset()
	local today = WorldBossConfig.getUtcDayKey()
	if serverResetDay ~= today then
		serverResetDay = today
		serverBonusDamage = 3200
		table.clear(playerDamageMap)
	end
end

function WorldBossService.setWorldBossCombatStarter(fn: (player: Player) -> ())
	onStartWorldBossFight = fn
end

function WorldBossService.checkDailyReset(profile: Types.PlayerProfile)
	if not profile.worldBoss then
		profile.worldBoss = WorldBossConfig.makeDefaultWorldBoss()
	end
	local wb = profile.worldBoss :: Types.WorldBossState
	local today = WorldBossConfig.getUtcDayKey()
	if wb.lastResetDay ~= today then
		wb.attemptsLeft = WorldBossConfig.MAX_DAILY_ATTEMPTS
		wb.dailyDamage = 0
		wb.claimedServerChests = {}
		wb.lastResetDay = today
	end
end

function WorldBossService.recordPlayerPresence(player: Player, profile: Types.PlayerProfile, pwr: number)
	ensureServerDayReset()
	WorldBossService.checkDailyReset(profile)
	local wb = profile.worldBoss :: Types.WorldBossState
	local existing = playerDamageMap[player.UserId]
	local prevDmg = if existing then existing.damage else wb.dailyDamage
	playerDamageMap[player.UserId] = {
		name = player.Name,
		power = pwr,
		heroClass = profile.heroClass or "novice",
		damage = math.max(prevDmg, wb.dailyDamage),
	}
end

function WorldBossService.getServerSummary(): Types.WorldBossServerSummary
	ensureServerDayReset()
	local totalDmg = serverBonusDamage
	local lb: { Types.WorldBossLeaderEntry } = {}
	for _, nEnt in npcBaselineEntries do
		table.insert(lb, table.clone(nEnt))
	end

	local strongName = "FanziFR"
	local strongPwr = 1480
	local strongClass = "swordmaster"
	local activeCount = #Players:GetPlayers()

	for _, rec in playerDamageMap do
		totalDmg += rec.damage
		if rec.power > strongPwr then
			strongPwr = rec.power
			strongName = rec.name
			strongClass = rec.heroClass
		end
		table.insert(lb, {
			name = rec.name,
			power = rec.power,
			damage = rec.damage,
		})
	end

	table.sort(lb, function(a, b)
		return a.damage > b.damage
	end)
	while #lb > 8 do
		table.remove(lb)
	end

	return {
		serverTotalDamage = totalDmg,
		activePlayers = math.max(1, activeCount),
		strongestName = strongName,
		strongestPower = strongPwr,
		strongestHeroClass = strongClass,
		leaderboard = lb,
	}
end

function WorldBossService.challengeWorldBoss(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	WorldBossService.checkDailyReset(profile)
	local wb = profile.worldBoss :: Types.WorldBossState
	if wb.attemptsLeft < 1 then
		return false, "Plus de défis disponibles aujourd'hui sur la Porte d'Abîme !"
	end
	wb.attemptsLeft -= 1
	if onStartWorldBossFight then
		onStartWorldBossFight(player)
		return true, "Traversée de la Porte d'Abîme lancée !"
	end
	local stats = DataService.computeStats(profile)
	local res = WorldBossService.resolveWorldBossFight(player, math.max(250, stats.atk * 14))
	return true, res.rewardText
end

function WorldBossService.resolveWorldBossFight(player: Player, dmg: number): Types.CombatResultInfo
	local profile = DataService.getProfile(player)
	if not profile then
		return {
			mode = "WorldBoss",
			won = false,
			title = "PORTE D'ABÎME",
			subtitle = "Profil introuvable",
			rewardText = "",
			canRetry = false,
			canNext = false,
		}
	end
	ensureServerDayReset()
	WorldBossService.checkDailyReset(profile)
	local wb = profile.worldBoss :: Types.WorldBossState
	local dealt = math.max(120, math.floor(dmg))
	wb.dailyDamage += dealt
	if dealt > wb.bestDamage then
		wb.bestDamage = dealt
	end

	local pwr = DataService.computeStats(profile).power
	local prevEntry = playerDamageMap[player.UserId]
	local prevDmg = if prevEntry then prevEntry.damage else 0
	if wb.dailyDamage > prevDmg then
		playerDamageMap[player.UserId] = {
			name = player.Name,
			power = pwr,
			heroClass = profile.heroClass or "novice",
			damage = wb.dailyDamage,
		}
	end

	local today = WorldBossConfig.getUtcDayKey()
	local firstBonusText = ""
	if wb.firstParticipationDay ~= today then
		wb.firstParticipationDay = today
		profile.gems += WorldBossConfig.FIRST_PARTICIPATION_GEMS
		profile.manor.fruits += WorldBossConfig.FIRST_PARTICIPATION_FRUITS
		firstBonusText = ` + {WorldBossConfig.FIRST_PARTICIPATION_GEMS} 💎 & +{WorldBossConfig.FIRST_PARTICIPATION_FRUITS} Fruits (1ère participation) !`
	else
		local bonusGems = 40
		profile.gems += bonusGems
		firstBonusText = ` + {bonusGems} 💎`
	end

	local msg = `Cerbère Abyssal : {dealt} DMG !{firstBonusText}`
	wb.lastLog = msg
	DataService.updateLeaderstats(player, profile)
	return {
		mode = "WorldBoss",
		won = true,
		title = "ASSAUT ABYSSAL TERMINÉ !",
		subtitle = `Dégâts : {dealt} (Total jour : {wb.dailyDamage}) • Essais : {wb.attemptsLeft}`,
		rewardText = msg,
		canRetry = wb.attemptsLeft > 0,
		canNext = false,
	}
end

function WorldBossService.claimServerChest(player: Player, chestId: string): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	WorldBossService.checkDailyReset(profile)
	local wb = profile.worldBoss :: Types.WorldBossState
	local chest = WorldBossConfig.getChestById(chestId)
	if not chest then
		return false, "Coffre inconnu."
	end
	if wb.claimedServerChests[chestId] then
		return false, "Coffre déjà récupéré aujourd'hui !"
	end
	local sum = WorldBossService.getServerSummary()
	if sum.serverTotalDamage < chest.threshold then
		return false, `Palier serveur requis : {chest.threshold} DMG !`
	end
	wb.claimedServerChests[chestId] = true
	profile.gems += chest.gems
	profile.lanternCharges += chest.charges
	if profile.relics and chest.shards > 0 then
		profile.relics.shards += chest.shards
	end
	if profile.feathers and chest.feathers > 0 then
		profile.feathers.blue += math.ceil(chest.feathers / 3)
		profile.feathers.red += math.floor(chest.feathers / 3)
		profile.feathers.green += math.floor(chest.feathers / 3)
	end
	local parts: { string } = { `+{chest.gems} 💎` }
	if chest.charges > 0 then
		table.insert(parts, `+{chest.charges} Lampes`)
	end
	if chest.shards > 0 then
		table.insert(parts, `+{chest.shards} Éclats`)
	end
	if chest.feathers > 0 then
		table.insert(parts, `+{chest.feathers} Plumes`)
	end
	DataService.updateLeaderstats(player, profile)
	return true, `Coffre Serveur {chest.label} : {table.concat(parts, ", ")} !`
end

return WorldBossService
