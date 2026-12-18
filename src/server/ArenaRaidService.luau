--!strict
-- PvP Arena Asynchronous Combat & Sanctuary of Eternity Daily Raid Boss Service

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local ArenaRaidConfig = require(Shared:WaitForChild("ArenaRaidConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)

local DataService = require(script.Parent.DataService)

local ArenaRaidService = {}

local okLadder, ladderStoreOrErr = pcall(function()
	return DataStoreService:GetDataStore("PixelForge_ArenaLadder_v1")
end)
local ladderStore: DataStore? = if okLadder then ladderStoreOrErr else nil

local liveArenaRecords: { [number]: ArenaRaidConfig.ArenaLadderRecord } = {}
local leagueCache: { [string]: { records: { ArenaRaidConfig.ArenaLadderRecord }, fetchedAt: number } } = {}
local lastLadderWriteAt: { [number]: number } = {}

local onStartArenaFight: ((player: Player, opp: Types.ArenaOpponent, oppIndex: number, isRandom: boolean) -> ())? = nil
local onStartRaidFight: ((player: Player) -> ())? = nil

function ArenaRaidService.setArenaCombatStarter(fn: (player: Player, opp: Types.ArenaOpponent, oppIndex: number, isRandom: boolean) -> ())
	onStartArenaFight = fn
end

function ArenaRaidService.setRaidCombatStarter(fn: (player: Player) -> ())
	onStartRaidFight = fn
end

local function fetchLeagueBucketAsync(leagueId: string)
	if not ladderStore then
		return
	end
	local cached = leagueCache[leagueId]
	if cached and os.clock() - cached.fetchedAt < 60 then
		return
	end
	leagueCache[leagueId] = {
		records = if cached then cached.records else {},
		fetchedAt = os.clock(),
	}
	task.spawn(function()
		local ok, data = pcall(function()
			return (ladderStore :: DataStore):GetAsync("league_" .. leagueId)
		end)
		if ok and typeof(data) == "table" then
			local list: { ArenaRaidConfig.ArenaLadderRecord } = {}
			for _, rec in data do
				if typeof(rec) == "table" and typeof(rec.userId) == "number" and typeof(rec.name) == "string" then
					table.insert(list, {
						userId = math.floor(rec.userId),
						name = rec.name,
						heroClass = tostring(rec.heroClass or "warrior"),
						level = math.max(1, math.floor(rec.level or 1)),
						power = math.max(50, math.floor(rec.power or 200)),
						points = math.max(800, math.floor(rec.points or 1000)),
					})
				end
			end
			leagueCache[leagueId] = { records = list, fetchedAt = os.clock() }
		end
	end)
end

function ArenaRaidService.syncPlayerToLadder(player: Player, profile: Types.PlayerProfile, playerPower: number, forceWrite: boolean?)
	if not profile.arena then
		return
	end
	local rec: ArenaRaidConfig.ArenaLadderRecord = {
		userId = player.UserId,
		name = player.DisplayName,
		heroClass = tostring(profile.heroClass or "novice"),
		level = profile.level,
		power = math.max(80, math.floor(playerPower)),
		points = profile.arena.points,
	}
	liveArenaRecords[player.UserId] = rec

	local lg = ArenaRaidConfig.getLeague(rec.points)
	fetchLeagueBucketAsync(lg.id)

	if ladderStore then
		local now = os.clock()
		local prev = lastLadderWriteAt[player.UserId] or 0
		if forceWrite or now - prev >= 45 then
			lastLadderWriteAt[player.UserId] = now
			task.spawn(function()
				pcall(function()
					(ladderStore :: DataStore):UpdateAsync("league_" .. lg.id, function(old)
						local arr: { ArenaRaidConfig.ArenaLadderRecord } = if typeof(old) == "table" then old else {}
						local replaced = false
						for i, existing in arr do
							if typeof(existing) == "table" and existing.userId == rec.userId then
								arr[i] = rec
								replaced = true
								break
							end
						end
						if not replaced then
							table.insert(arr, rec)
						end
						table.sort(arr, function(a, b)
							return (a.points or 0) > (b.points or 0)
						end)
						while #arr > 40 do
							table.remove(arr)
						end
						return arr
					end)
				end)
			end)
		end
	end
end

function ArenaRaidService.removePlayerFromLadder(player: Player)
	liveArenaRecords[player.UserId] = nil
	lastLadderWriteAt[player.UserId] = nil
end

local function buildLeaderboardForPlayer(player: Player, profile: Types.PlayerProfile, playerPower: number): { Types.ArenaLeaderboardEntry }
	local seen: { [number]: boolean } = {}
	local entries: { Types.ArenaLeaderboardEntry } = {}
	local myPts = if profile.arena then profile.arena.points else 1000
	local lg = ArenaRaidConfig.getLeague(myPts)

	table.insert(entries, {
		name = player.DisplayName,
		heroClass = tostring(profile.heroClass or "novice"),
		level = profile.level,
		power = math.max(80, math.floor(playerPower)),
		points = myPts,
		isRealPlayer = true,
	})
	seen[player.UserId] = true

	for uid, rec in liveArenaRecords do
		if not seen[uid] then
			seen[uid] = true
			table.insert(entries, {
				name = rec.name,
				heroClass = rec.heroClass,
				level = rec.level,
				power = rec.power,
				points = rec.points,
				isRealPlayer = true,
			})
		end
	end

	local cached = leagueCache[lg.id]
	if cached then
		for _, rec in cached.records do
			if not seen[rec.userId] then
				seen[rec.userId] = true
				table.insert(entries, {
					name = rec.name,
					heroClass = rec.heroClass,
					level = rec.level,
					power = rec.power,
					points = rec.points,
					isRealPlayer = true,
				})
			end
		end
	end

	-- Fill leaderboard up to 12 entries so the tab is lively even solo in Studio
	if #entries < 12 and profile.arena then
		for _, o in profile.arena.opponents do
			if not o.isRealPlayer then
				table.insert(entries, {
					name = o.name,
					heroClass = o.heroClass,
					level = o.level,
					power = o.power,
					points = o.points,
					isRealPlayer = false,
				})
			end
			if #entries >= 12 then
				break
			end
		end
	end

	table.sort(entries, function(a, b)
		if a.points == b.points then
			return a.power > b.power
		end
		return a.points > b.points
	end)
	while #entries > 15 do
		table.remove(entries)
	end
	return entries
end

local function buildBalancedOpponentsForPlayer(player: Player?, profile: Types.PlayerProfile, playerPower: number): { Types.ArenaOpponent }
	local arena = profile.arena
	local myPoints = if arena then arena.points else 1000
	local npcPool = ArenaRaidConfig.generateOpponents(playerPower, profile.level, myPoints)

	if not player then
		return npcPool
	end

	local lg = ArenaRaidConfig.getLeague(myPoints)
	fetchLeagueBucketAsync(lg.id)

	local candidateMap: { [number]: ArenaRaidConfig.ArenaLadderRecord } = {}
	for uid, rec in liveArenaRecords do
		if uid ~= player.UserId then
			candidateMap[uid] = rec
		end
	end
	local cached = leagueCache[lg.id]
	if cached then
		for _, rec in cached.records do
			if rec.userId ~= player.UserId and not candidateMap[rec.userId] then
				candidateMap[rec.userId] = rec
			end
		end
	end

	-- Filter real players near player's rank (±350 pts) OR balanced power (0.55x..1.55x)
	local candidates: { ArenaRaidConfig.ArenaLadderRecord } = {}
	local minPwr = math.max(50, playerPower * 0.55)
	local maxPwr = math.max(300, playerPower * 1.55)
	for _, rec in candidateMap do
		if math.abs(rec.points - myPoints) <= 350 or (rec.power >= minPwr and rec.power <= maxPwr) then
			table.insert(candidates, rec)
		end
	end

	if #candidates == 0 then
		return npcPool
	end

	local ratios = { 0.80, 0.92, 1.02, 1.15, 1.30 }
	local usedUids: { [number]: boolean } = {}
	local out: { Types.ArenaOpponent } = {}
	for slotIdx = 1, 5 do
		local targetPwr = math.max(80, playerPower * ratios[slotIdx])
		local bestRec: ArenaRaidConfig.ArenaLadderRecord? = nil
		local bestDiff = math.huge
		for _, rec in candidates do
			if not usedUids[rec.userId] then
				local diff = math.abs(rec.power - targetPwr) + math.abs(rec.points - myPoints) * 0.4
				if diff < bestDiff then
					bestDiff = diff
					bestRec = rec
				end
			end
		end
		if bestRec then
			usedUids[bestRec.userId] = true
			table.insert(out, ArenaRaidConfig.buildOpponentFromRecord(bestRec, slotIdx))
		else
			table.insert(out, npcPool[slotIdx])
		end
	end
	return out
end

function ArenaRaidService.checkDailyReset(profile: Types.PlayerProfile)
	local today = ArenaRaidConfig.getUtcDayKey()
	if profile.arena then
		if profile.arena.lastResetDay ~= today then
			profile.arena.tickets = ArenaRaidConfig.MAX_ARENA_TICKETS
			profile.arena.lastResetDay = today
		end
	end
	if profile.raid then
		if profile.raid.lastResetDay ~= today then
			local milestones = ArenaRaidConfig.getRaidMilestones(profile.raid.difficulty)
			if profile.raid.lastResetDay ~= 0 and milestones[3] and profile.raid.bestDailyDamage >= milestones[3].target then
				profile.raid.difficulty += 1
			end
			profile.raid.attemptsLeft = ArenaRaidConfig.MAX_RAID_ATTEMPTS
			profile.raid.bestDailyDamage = 0
			profile.raid.claimedMilestones = {}
			profile.raid.lastResetDay = today
		end
	end
end

function ArenaRaidService.ensureOpponents(profile: Types.PlayerProfile, playerPower: number, player: Player?)
	if not profile.arena then
		return
	end
	if #profile.arena.opponents < 5 then
		profile.arena.opponents = buildBalancedOpponentsForPlayer(player, profile, playerPower)
	end
	if player then
		profile.arena.leaderboard = buildLeaderboardForPlayer(player, profile, playerPower)
	end
end

function ArenaRaidService.refreshOpponents(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.arena then
		return false, "Profil introuvable."
	end
	local stats = DataService.computeStats(profile)
	ArenaRaidService.syncPlayerToLadder(player, profile, stats.power, false)
	profile.arena.opponents = buildBalancedOpponentsForPlayer(player, profile, stats.power)
	profile.arena.leaderboard = buildLeaderboardForPlayer(player, profile, stats.power)
	return true, "Adversaires d'Arène actualisés !"
end

function ArenaRaidService.resolveArenaFight(player: Player, opp: Types.ArenaOpponent, won: boolean, isRandom: boolean): Types.CombatResultInfo
	local profile = DataService.getProfile(player)
	if not profile or not profile.arena then
		return {
			mode = "Arena",
			won = false,
			title = "ARÈNE",
			subtitle = "Profil introuvable",
			rewardText = "",
			canRetry = false,
			canNext = false,
		}
	end
	local arena = profile.arena
	local stats = DataService.computeStats(profile)
	if won then
		arena.wins += 1
		arena.streak += 1
		arena.points += opp.rewardPoints
		local bonusCoins = if isRandom then ArenaRaidConfig.CHALLENGE_COIN_BONUS else 0
		arena.arenaCoins += opp.rewardCoins + bonusCoins
		profile.lanternCharges += ArenaRaidConfig.CHALLENGE_LANTERN_REWARD
		local bonusGold = math.floor(180 + profile.act * 90)
		profile.gold += bonusGold
		arena.opponents = buildBalancedOpponentsForPlayer(player, profile, stats.power)
		ArenaRaidService.syncPlayerToLadder(player, profile, stats.power, true)
		arena.leaderboard = buildLeaderboardForPlayer(player, profile, stats.power)
		local rewTxt = `+{opp.rewardPoints} PTS • +{opp.rewardCoins + bonusCoins} Pièces • +{ArenaRaidConfig.CHALLENGE_LANTERN_REWARD} Lampes`
		arena.lastLog = `Victoire contre {opp.name} ! {rewTxt}`
		DataService.updateLeaderstats(player, profile)
		return {
			mode = "Arena",
			won = true,
			title = "VICTOIRE EN ARÈNE !",
			subtitle = `Adversaire vaincu : {opp.name} (PWR {opp.power})`,
			rewardText = rewTxt,
			canRetry = arena.tickets > 0,
			canNext = arena.tickets > 0,
			isRandomArena = isRandom,
		}
	else
		arena.losses += 1
		arena.streak = 0
		arena.points = math.max(800, arena.points - 10)
		arena.arenaCoins += 5
		profile.lanternCharges += 1
		ArenaRaidService.syncPlayerToLadder(player, profile, stats.power, true)
		arena.leaderboard = buildLeaderboardForPlayer(player, profile, stats.power)
		local rewTxt = `-10 PTS • +5 Pièces • +1 Lampe (Ticket utilisé)`
		arena.lastLog = `Défaite contre {opp.name} ({rewTxt})`
		DataService.updateLeaderstats(player, profile)
		return {
			mode = "Arena",
			won = false,
			title = "DÉFAITE EN ARÈNE",
			subtitle = `{opp.name} (PWR {opp.power}) l'emporte !`,
			rewardText = rewTxt,
			canRetry = arena.tickets > 0,
			canNext = false,
			isRandomArena = isRandom,
		}
	end
end

function ArenaRaidService.fightArena(player: Player, oppIndex: number, isRandomFlag: boolean?): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.arena then
		return false, "Profil introuvable."
	end
	ArenaRaidService.checkDailyReset(profile)
	local arena = profile.arena
	if arena.tickets < 1 then
		return false, "Plus de Tickets d'Arène ! Achetez-en avec des gemmes."
	end
	local opp = arena.opponents[oppIndex]
	if not opp then
		return false, "Adversaire invalide."
	end

	-- Ticket is ALWAYS consumed on Arena attempt (win or defeat)
	arena.tickets -= 1
	local isRand = isRandomFlag == true
	if onStartArenaFight then
		onStartArenaFight(player, opp, oppIndex, isRand)
		return true, `Duel d'Arène contre {opp.name} !`
	end

	local stats = DataService.computeStats(profile)
	local res = ArenaRaidService.resolveArenaFight(player, opp, stats.power >= opp.power, isRand)
	return res.won, res.rewardText
end

function ArenaRaidService.randomFightArena(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.arena then
		return false, "Profil introuvable."
	end
	local stats = DataService.computeStats(profile)
	ArenaRaidService.ensureOpponents(profile, stats.power, player)
	local count = #profile.arena.opponents
	if count < 1 then
		return false, "Aucun adversaire disponible."
	end
	local idx = math.random(1, count)
	return ArenaRaidService.fightArena(player, idx, true)
end

function ArenaRaidService.claimLeagueChest(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.arena then
		return false, "Profil introuvable."
	end
	local arena = profile.arena
	local today = ArenaRaidConfig.getUtcDayKey()
	if arena.lastChestDay == today then
		return false, "Coffre quotidien de Ligue déjà récupéré aujourd'hui !"
	end
	arena.lastChestDay = today
	local lg = ArenaRaidConfig.getLeague(arena.points)
	arena.arenaCoins += lg.dailyCoins
	profile.lanternCharges += 3
	DataService.updateLeaderstats(player, profile)
	return true, `Coffre {lg.name} : +{lg.dailyCoins} Pièces & +3 Lampes !`
end

function ArenaRaidService.buyArenaTickets(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.arena then
		return false, "Profil introuvable."
	end
	if profile.gems < ArenaRaidConfig.ARENA_REFILL_GEMS then
		return false, `Il faut {ArenaRaidConfig.ARENA_REFILL_GEMS} 💎 !`
	end
	profile.gems -= ArenaRaidConfig.ARENA_REFILL_GEMS
	profile.arena.tickets += ArenaRaidConfig.ARENA_REFILL_AMOUNT
	DataService.updateLeaderstats(player, profile)
	return true, `+{ArenaRaidConfig.ARENA_REFILL_AMOUNT} Tickets d'Arène !`
end

function ArenaRaidService.buyArenaShopItem(player: Player, itemId: string): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.arena then
		return false, "Profil introuvable."
	end
	local chosen: ArenaRaidConfig.ArenaShopItem? = nil
	for _, it in ArenaRaidConfig.ARENA_SHOP do
		if it.id == itemId then
			chosen = it
			break
		end
	end
	if not chosen then
		return false, "Article introuvable."
	end
	if profile.arena.arenaCoins < chosen.costCoins then
		return false, `Il faut {chosen.costCoins} Pièces d'Arène !`
	end
	profile.arena.arenaCoins -= chosen.costCoins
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
	end
	DataService.updateLeaderstats(player, profile)
	return true, `{chosen.name} acheté !`
end

function ArenaRaidService.challengeRaid(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.raid then
		return false, "Profil introuvable."
	end
	ArenaRaidService.checkDailyReset(profile)
	local raid = profile.raid
	if raid.attemptsLeft < 1 then
		return false, "Plus d'essais aujourd'hui !"
	end

	raid.attemptsLeft -= 1
	if onStartRaidFight then
		onStartRaidFight(player)
		return true, "Sanctuaire de l'Éternité : Combat lancé !"
	end

	local stats = DataService.computeStats(profile)
	local res = ArenaRaidService.resolveRaidFight(player, math.max(150, math.floor(stats.atk * 18)))
	return true, res.rewardText
end

function ArenaRaidService.resolveRaidFight(player: Player, totalDmg: number): Types.CombatResultInfo
	local profile = DataService.getProfile(player)
	if not profile or not profile.raid then
		return {
			mode = "Raid",
			won = false,
			title = "SANCTUAIRE",
			subtitle = "Profil introuvable",
			rewardText = "",
			canRetry = false,
			canNext = false,
		}
	end
	local raid = profile.raid
	local dmg = math.max(150, math.floor(totalDmg))
	raid.totalDamage += dmg
	raid.bestDailyDamage = math.max(raid.bestDailyDamage, dmg)
	local bonusGold = 250 + raid.difficulty * 80
	profile.gold += bonusGold
	if profile.relics then
		profile.relics.shards += 4
	end

	local milestones = ArenaRaidConfig.getRaidMilestones(raid.difficulty)
	local promoted = milestones[3] ~= nil and dmg >= milestones[3].target
	local rewTxt = `+{bonusGold} Or • +4 Éclats` .. (if promoted then ` • Diff.{raid.difficulty + 1} au reset !` else "")
	raid.lastLog = `Raid : {dmg} dégâts ! {rewTxt}`
	DataService.updateLeaderstats(player, profile)
	return {
		mode = "Raid",
		won = true,
		title = "SANCTUAIRE TERMINÉ !",
		subtitle = `Dégâts totaux : {dmg}  •  Record jour : {raid.bestDailyDamage}`,
		rewardText = rewTxt,
		canRetry = raid.attemptsLeft > 0,
		canNext = false,
	}
end

function ArenaRaidService.claimRaidMilestone(player: Player, idx: number): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.raid then
		return false, "Profil introuvable."
	end
	local raid = profile.raid
	local milestones = ArenaRaidConfig.getRaidMilestones(raid.difficulty)
	local m = milestones[idx]
	if not m then
		return false, "Palier invalide."
	end
	local key = tostring(idx)
	if raid.claimedMilestones[key] then
		return false, "Palier déjà réclamé !"
	end
	if raid.bestDailyDamage < m.target then
		return false, `Atteignez {m.target} dégâts pour ce coffre !`
	end
	raid.claimedMilestones[key] = true
	if m.rewardKind == "Gold" then
		profile.gold += m.amount
	elseif m.rewardKind == "Charges" then
		profile.lanternCharges += m.amount
	elseif m.rewardKind == "Shards" and profile.relics then
		profile.relics.shards += m.amount
	elseif m.rewardKind == "Gems" then
		profile.gems += m.amount
	end
	DataService.updateLeaderstats(player, profile)
	return true, `Coffre Sanctuaire : +{m.label} !`
end

function ArenaRaidService.buyRaidAttempt(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile or not profile.raid then
		return false, "Profil introuvable."
	end
	if profile.gems < ArenaRaidConfig.RAID_EXTRA_ATTEMPT_GEMS then
		return false, `Il faut {ArenaRaidConfig.RAID_EXTRA_ATTEMPT_GEMS} 💎 !`
	end
	profile.gems -= ArenaRaidConfig.RAID_EXTRA_ATTEMPT_GEMS
	profile.raid.attemptsLeft += 1
	DataService.updateLeaderstats(player, profile)
	return true, "+1 Essai Sanctuaire !"
end

return ArenaRaidService
