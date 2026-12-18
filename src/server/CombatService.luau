--!strict
-- Balanced Story & Dungeon Combat: Persistent Wave HP, Lethality w/ Fair KO Recovery, Anime Pet Effects & 6 Class Passives

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local ArenaRaidConfig = require(Shared:WaitForChild("ArenaRaidConfig") :: ModuleScript)
local AssetIds = require(Shared:WaitForChild("AssetIds") :: ModuleScript)
local GameConfig = require(Shared:WaitForChild("GameConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)
local WorldBossConfig = require(Shared:WaitForChild("WorldBossConfig") :: ModuleScript)
local DataService = require(script.Parent.DataService)
local DungeonService = require(script.Parent.DungeonService)

local CombatService = {}

type CombatState = {
	mode: Types.CombatMode,
	modeTitle: string?,
	dungeonId: Types.DungeonId?,
	dungeonTier: number?,
	bossWaiting: boolean,
	enemyName: string,
	enemyTaunt: string?,
	enemyColorHex: string,
	enemySpriteId: string?,
	enemyScaleKind: Types.EnemyScaleKind,
	enemyHp: number,
	enemyMaxHp: number,
	enemyAtk: number,
	enemyDef: number,
	isBoss: boolean,
	bossTimeLeft: number?,
	countdownEndsAt: number?,
	lastCountdownInt: number?,
	resultHold: Types.CombatResultInfo?,
	challengeDamageDealt: number,
	arenaOpponent: Types.ArenaOpponent?,
	arenaOppIndex: number?,
	arenaIsRandom: boolean?,
	raidCritBonus: number?,
	raidComboBonus: number?,
	raidSkillMultBonus: number?,
	worldBossBonusKind: ("skill_dmg" | "crit_dmg" | "pal_dmg")?,
	goldDrop: number,
	xpDrop: number,
	heroHp: number,
	heroShield: number,
	berserkUntil: number,
	invincibleUntil: number,
	hasteUntil: number,
	hitsTaken: number,
	skillCooldowns: { [string]: number },
	lastPalAt: number,
	lastMountAt: number,
	palIndex: number,
	attackCounter: number,
	enemyStunned: boolean,
	goldSurged: boolean?,
	nextActionAt: number,
}

local states: { [Player]: CombatState } = {}
local tickCallback: ((player: Player, snapshot: Types.CombatSnapshot) -> ())? = nil
local arenaResolver: ((player: Player, opp: Types.ArenaOpponent, won: boolean, isRandom: boolean) -> Types.CombatResultInfo)? = nil
local raidResolver: ((player: Player, totalDamage: number) -> Types.CombatResultInfo)? = nil
local clanBossResolver: ((player: Player, totalDamage: number, bossKilled: boolean) -> Types.CombatResultInfo)? = nil
local worldBossResolver: ((player: Player, totalDamage: number) -> Types.CombatResultInfo)? = nil
local challengeStarters: {
	enterDungeon: ((player: Player, dungeonId: Types.DungeonId) -> (boolean, string))?,
	fightArena: ((player: Player, oppIndex: number, isRandom: boolean?) -> (boolean, string))?,
	randomFightArena: ((player: Player) -> (boolean, string))?,
	challengeRaid: ((player: Player) -> (boolean, string))?,
	attackClanBoss: ((player: Player) -> (boolean, string))?,
	challengeWorldBoss: ((player: Player) -> (boolean, string))?,
} = {}

function CombatService.setTickCallback(fn: (player: Player, snapshot: Types.CombatSnapshot) -> ())
	tickCallback = fn
end

function CombatService.setChallengeResolvers(cbs: {
	resolveArena: (player: Player, opp: Types.ArenaOpponent, won: boolean, isRandom: boolean) -> Types.CombatResultInfo,
	resolveRaid: (player: Player, totalDamage: number) -> Types.CombatResultInfo,
	resolveClanBoss: (player: Player, totalDamage: number, bossKilled: boolean) -> Types.CombatResultInfo,
	resolveWorldBoss: ((player: Player, totalDamage: number) -> Types.CombatResultInfo)?,
})
	arenaResolver = cbs.resolveArena
	raidResolver = cbs.resolveRaid
	clanBossResolver = cbs.resolveClanBoss
	worldBossResolver = cbs.resolveWorldBoss
end

function CombatService.setChallengeStarters(cbs: {
	enterDungeon: (player: Player, dungeonId: Types.DungeonId) -> (boolean, string),
	fightArena: (player: Player, oppIndex: number, isRandom: boolean?) -> (boolean, string),
	randomFightArena: (player: Player) -> (boolean, string),
	challengeRaid: (player: Player) -> (boolean, string),
	attackClanBoss: (player: Player) -> (boolean, string),
	challengeWorldBoss: ((player: Player) -> (boolean, string))?,
})
	challengeStarters = cbs
end

local function spawnStoryEnemy(player: Player, st: CombatState, fullHeal: boolean?)
	local profile = DataService.getProfile(player)
	if not profile then
		return
	end
	if st.bossWaiting and profile.wave >= GameConfig.WAVES_PER_STAGE then
		profile.wave = GameConfig.WAVES_PER_STAGE - 1
	end
	local cfg = GameConfig.getActStageConfig(profile.act, profile.stage, profile.wave)
	local stats = DataService.computeStats(profile)
	st.mode = "Story"
	st.modeTitle = nil
	st.dungeonId = nil
	st.dungeonTier = nil
	st.isBoss = cfg.isBoss
	st.enemyName = cfg.enemyName
	st.enemyTaunt = cfg.enemyTaunt
	st.enemyColorHex = cfg.enemyColorHex
	st.enemySpriteId = nil
	st.enemyScaleKind = if cfg.isBoss then "StoryBoss" else "Normal"
	st.countdownEndsAt = nil
	st.lastCountdownInt = nil
	st.resultHold = nil
	st.challengeDamageDealt = 0
	st.arenaOpponent = nil
	st.raidCritBonus = nil
	st.raidComboBonus = nil
	st.raidSkillMultBonus = nil
	st.worldBossBonusKind = nil
	st.enemyHp = cfg.enemyHp
	st.enemyMaxHp = cfg.enemyHp
	st.enemyAtk = cfg.enemyAtk
	st.enemyDef = cfg.enemyDef
	st.goldDrop = cfg.goldDrop
	st.xpDrop = cfg.xpDrop
	st.goldSurged = false
	st.bossTimeLeft = if cfg.isBoss then cfg.bossSeconds else nil

	if fullHeal then
		st.heroHp = stats.maxHp
		st.heroShield = 0
	else
		-- Partial breath between waves so mobs pose a real threat!
		local waveRecover = math.max(5, math.floor(stats.maxHp * 0.18))
		st.heroHp = math.min(stats.maxHp, math.max(1, st.heroHp) + waveRecover)
	end
end

local function spawnDungeonBoss(player: Player, st: CombatState, dungeonId: Types.DungeonId, tier: number)
	local profile = DataService.getProfile(player)
	if not profile then
		return
	end
	local bossCfg = GameConfig.getDungeonBossConfig(dungeonId, tier)
	local dDef = GameConfig.getDungeonDef(dungeonId)
	local stats = DataService.computeStats(profile)
	local now = os.clock()
	st.mode = "Dungeon"
	st.modeTitle = `{if dDef then dDef.name else dungeonId} • Palier {tier}`
	st.dungeonId = dungeonId
	st.dungeonTier = tier
	st.isBoss = true
	st.enemyName = bossCfg.name
	st.enemyTaunt = "Vous ne passerez pas ce donjon !"
	st.enemyColorHex = bossCfg.colorHex
	st.enemySpriteId = (AssetIds.CHALLENGE_BOSSES and AssetIds.CHALLENGE_BOSSES[dungeonId]) or AssetIds.BOSS
	st.enemyScaleKind = "GiantBoss"
	st.countdownEndsAt = now + 3.0
	st.lastCountdownInt = 3
	st.resultHold = nil
	st.challengeDamageDealt = 0
	st.arenaOpponent = nil
	st.raidCritBonus = nil
	st.raidComboBonus = nil
	st.raidSkillMultBonus = nil
	st.worldBossBonusKind = nil
	st.enemyHp = bossCfg.hp
	st.enemyMaxHp = bossCfg.hp
	st.enemyAtk = bossCfg.atk
	st.enemyDef = bossCfg.def
	st.goldDrop = 0
	st.xpDrop = 24
	st.goldSurged = false
	st.bossTimeLeft = 35
	st.heroHp = stats.maxHp
	st.heroShield = 0
	st.nextActionAt = now + 3.15
end

function CombatService.initPlayer(player: Player)
	local st: CombatState = {
		mode = "Story",
		modeTitle = nil,
		bossWaiting = false,
		enemyName = "Radis Farceur",
		enemyColorHex = "#48C774",
		enemySpriteId = nil,
		enemyScaleKind = "Normal",
		enemyHp = 65,
		enemyMaxHp = 65,
		enemyAtk = 14,
		enemyDef = 3,
		isBoss = false,
		challengeDamageDealt = 0,
		goldDrop = 8,
		xpDrop = 5,
		heroHp = 120,
		heroShield = 0,
		berserkUntil = 0,
		invincibleUntil = 0,
		hasteUntil = 0,
		hitsTaken = 0,
		skillCooldowns = {},
		lastPalAt = os.clock(),
		lastMountAt = os.clock(),
		palIndex = 1,
		attackCounter = 0,
		enemyStunned = false,
		nextActionAt = os.clock() + 0.8,
	}
	states[player] = st
	spawnStoryEnemy(player, st, true)
end

function CombatService.removePlayer(player: Player)
	states[player] = nil
end

function CombatService.getSnapshot(
	player: Player,
	extras: {
		heroDealt: number?,
		heroCrit: boolean?,
		heroCombo: boolean?,
		heroCounter: boolean?,
		heroDodged: boolean?,
		heroStunnedEnemy: boolean?,
		heroDied: boolean?,
		enemyDealt: number?,
		palAttackId: string?,
		palEffectName: string?,
		palEffectKind: Types.PetEffectKind?,
		palColorHex: string?,
		classPassiveProc: string?,
		artifactProc: string?,
		mountProc: string?,
		skillTriggered: string?,
		skillDamage: number?,
		enemyDefeated: boolean?,
		goldDropped: number?,
	}?
): Types.CombatSnapshot
	local profile = DataService.getProfile(player)
	local st = states[player]
	if not profile or not st then
		return {
			act = 1,
			stage = 1,
			wave = 1,
			difficultyLabel = "Normal",
			actName = "Normal • Acte 1 • 1/10",
			biomeIndex = 1,
			mode = "Story",
			isBoss = false,
			bossWaiting = false,
			enemyName = "Radis Farceur",
			enemyColorHex = "#48C774",
			enemyHp = 65,
			enemyMaxHp = 65,
			heroHp = 120,
			heroMaxHp = 120,
			heroShield = 0,
			skillCooldowns = {},
		}
	end

	local stats = DataService.computeStats(profile)
	local biome = GameConfig.getBiomeDef(profile.act)
	local diffLabel = GameConfig.getDifficultyLabel(profile.act)
	local localAct = ((math.max(1, profile.act) - 1) % 10) + 1
	local cds: { [string]: number } = {}
	local now = os.clock()
	for skId, readyAt in st.skillCooldowns do
		local rem = math.ceil(math.max(0, readyAt - now))
		if rem > 0 then
			cds[skId] = rem
		end
	end

	return {
		act = profile.act,
		stage = profile.stage,
		wave = profile.wave,
		difficultyLabel = diffLabel,
		actName = `{diffLabel} • Acte {localAct} • {profile.stage}/{GameConfig.STAGES_PER_ACT}`,
		biomeIndex = biome.index,
			mode = st.mode,
			modeTitle = st.modeTitle,
			dungeonId = st.dungeonId,
			dungeonTier = st.dungeonTier,
			isBoss = st.isBoss,
			bossWaiting = st.bossWaiting,
			enemyName = st.enemyName,
			enemyTaunt = st.enemyTaunt,
			enemyColorHex = st.enemyColorHex,
			enemySpriteId = st.enemySpriteId,
			enemyScaleKind = st.enemyScaleKind,
			enemyHp = math.max(0, math.floor(st.enemyHp)),
			enemyMaxHp = st.enemyMaxHp,
			heroHp = math.max(0, math.floor(st.heroHp)),
			heroMaxHp = stats.maxHp,
			heroShield = math.max(0, math.floor(st.heroShield)),
			bossTimeLeft = if st.bossTimeLeft then math.max(0, math.ceil(st.bossTimeLeft)) else nil,
			countdownSeconds = if st.countdownEndsAt and now < st.countdownEndsAt then math.ceil(st.countdownEndsAt - now) else nil,
			challengeResult = st.resultHold,
			challengeDamageDealt = if st.challengeDamageDealt > 0 then math.floor(st.challengeDamageDealt) else nil,
		heroDealt = if extras then extras.heroDealt else nil,
		heroCrit = if extras then extras.heroCrit else nil,
		heroCombo = if extras then extras.heroCombo else nil,
		heroCounter = if extras then extras.heroCounter else nil,
		heroDodged = if extras then extras.heroDodged else nil,
		heroStunnedEnemy = if extras then extras.heroStunnedEnemy else nil,
		heroDied = if extras then extras.heroDied else nil,
		enemyDealt = if extras then extras.enemyDealt else nil,
		palAttackId = if extras then extras.palAttackId else nil,
		palEffectName = if extras then extras.palEffectName else nil,
		palEffectKind = if extras then extras.palEffectKind else nil,
		palColorHex = if extras then extras.palColorHex else nil,
		classPassiveProc = if extras then extras.classPassiveProc else nil,
		artifactProc = if extras then extras.artifactProc else nil,
		mountProc = if extras then extras.mountProc else nil,
		heroClassBranch = GameConfig.getClassDef(profile.heroClass or "novice").branch,
		skillTriggered = if extras then extras.skillTriggered else nil,
		skillDamage = if extras then extras.skillDamage else nil,
		skillCooldowns = cds,
		enemyDefeated = if extras then extras.enemyDefeated else nil,
		goldDropped = if extras then extras.goldDropped else nil,
	}
end

local function handleVictory(player: Player, st: CombatState): (boolean, number, string?)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, 0, nil
	end

	if st.mode == "Dungeon" and st.dungeonId then
		local dId = st.dungeonId
		local dTier = st.dungeonTier or 1
		local msg = DungeonService.onDungeonVictory(player, dId)
		local keysLeft = profile.keys[dId] or 0
		st.bossTimeLeft = nil
		st.resultHold = {
			mode = "Dungeon",
			won = true,
			title = "BOSS DE DONJON VAINCU !",
			subtitle = `Palier {dTier} réussi ! (-1 Clé • Restantes : {keysLeft})`,
			rewardText = msg,
			canRetry = keysLeft >= 1,
			canNext = keysLeft >= 1,
			dungeonId = dId,
			dungeonTier = dTier,
		}
		return true, 0, msg
	elseif st.mode == "ClanBoss" and clanBossResolver then
		local res = clanBossResolver(player, st.challengeDamageDealt, true)
		st.bossTimeLeft = nil
		st.resultHold = res
		return true, 0, res.rewardText
	elseif st.mode == "Raid" and raidResolver then
		local res = raidResolver(player, st.challengeDamageDealt)
		st.bossTimeLeft = nil
		st.resultHold = res
		return true, 0, res.rewardText
	elseif st.mode == "Arena" and st.arenaOpponent and arenaResolver then
		local res = arenaResolver(player, st.arenaOpponent, true, st.arenaIsRandom == true)
		st.bossTimeLeft = nil
		st.resultHold = res
		return true, 0, res.rewardText
	elseif st.mode == "WorldBoss" and worldBossResolver then
		local res = worldBossResolver(player, st.challengeDamageDealt)
		st.bossTimeLeft = nil
		st.resultHold = res
		return true, 0, res.rewardText
	end

	local stats = DataService.computeStats(profile)
	local goldGain = math.max(1, math.floor(st.goldDrop * stats.goldMult))
	profile.gold += goldGain
	profile.passXp += if st.isBoss then 8 else 2
	profile.statsTracker.kills += 1
	DataService.advanceQuest(profile, "kill", 1)
	DataService.addPlayerXp(profile, st.xpDrop)

	local toast: string? = nil
	local stageChanged = false
	if st.isBoss then
		st.bossWaiting = false
		stageChanged = true
		profile.lanternCharges += 2
		profile.hammers += 3 + math.floor(profile.act / 2)
		if profile.relics then
			profile.relics.shards += 6
		end
		if profile.stage >= GameConfig.STAGES_PER_ACT then
			profile.gems += 30
			profile.act += 1
			profile.stage = 1
			profile.wave = 1
			local newBiome = GameConfig.getBiomeDef(profile.act)
			toast = `{GameConfig.getDifficultyLabel(profile.act)} • Acte {profile.act} : {newBiome.name} ! (+30 💎)`
		else
			profile.gems += 10
			profile.stage += 1
			profile.wave = 1
			toast = `Stage {profile.act}-{profile.stage} atteint ! (+10 💎, +2 Charges)`
		end
		if profile.act > profile.highestAct or (profile.act == profile.highestAct and profile.stage > profile.highestStage) then
			profile.highestAct = profile.act
			profile.highestStage = profile.stage
		end
	else
		if not st.bossWaiting then
			profile.wave = math.min(GameConfig.WAVES_PER_STAGE, profile.wave + 1)
		end
	end

	spawnStoryEnemy(player, st, stageChanged)
	DataService.updateLeaderstats(player, profile)
	return true, goldGain, toast
end

local function handleDefeat(player: Player, st: CombatState): string
	local profile = DataService.getProfile(player)
	if not profile then
		return ""
	end
	if st.mode == "Dungeon" and st.dungeonId then
		local dId = st.dungeonId
		local dTier = st.dungeonTier or 1
		local keysLeft = profile.keys[dId] or 0
		st.bossTimeLeft = nil
		st.resultHold = {
			mode = "Dungeon",
			won = false,
			title = "DÉFAITE EN DONJON",
			subtitle = `Palier {dTier} • Votre clé est conservée ({keysLeft} restante(s)) !`,
			rewardText = "Aucune clé consommée ✔ — Réessayez ou forgez plus fort.",
			canRetry = keysLeft >= 1,
			canNext = false,
			dungeonId = dId,
			dungeonTier = dTier,
		}
		return "Défaite en Donjon — Clé conservée !"
	elseif st.mode == "Arena" and st.arenaOpponent and arenaResolver then
		local res = arenaResolver(player, st.arenaOpponent, false, st.arenaIsRandom == true)
		st.bossTimeLeft = nil
		st.resultHold = res
		return res.rewardText
	elseif st.mode == "Raid" and raidResolver then
		local res = raidResolver(player, st.challengeDamageDealt)
		st.bossTimeLeft = nil
		st.resultHold = res
		return res.rewardText
	elseif st.mode == "ClanBoss" and clanBossResolver then
		local res = clanBossResolver(player, st.challengeDamageDealt, false)
		st.bossTimeLeft = nil
		st.resultHold = res
		return res.rewardText
	elseif st.mode == "WorldBoss" and worldBossResolver then
		local res = worldBossResolver(player, st.challengeDamageDealt)
		st.bossTimeLeft = nil
		st.resultHold = res
		return res.rewardText
	end
	if st.isBoss then
		st.bossWaiting = true
		profile.wave = GameConfig.WAVES_PER_STAGE - 1
		spawnStoryEnemy(player, st, true)
		return "Boss trop fort — Farm Vague 4 ! Améliorez votre forge puis cliquez DÉFIER BOSS."
	end
	-- Fair non-frustrating KO recovery on normal waves: step back 1 wave and recover full HP
	if profile.wave > 1 then
		profile.wave -= 1
	elseif profile.stage > 1 then
		profile.stage -= 1
		profile.wave = 3
	end
	spawnStoryEnemy(player, st, true)
	return "KO ! Récupération rapide — Forgez de meilleurs équipements !"
end

function CombatService.challengeBoss(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	local st = states[player]
	if not profile or not st then
		return false, "Combat indisponible."
	end
	if st.mode == "Dungeon" then
		return false, "Déjà en Donjon."
	end
	st.bossWaiting = false
	profile.wave = GameConfig.WAVES_PER_STAGE
	spawnStoryEnemy(player, st, true)
	DataService.syncPlayer(player)
	return true, "Boss du Stage invoqué !"
end

function CombatService.startDungeon(player: Player, dungeonId: Types.DungeonId, tier: number)
	local st = states[player]
	if not st then
		return
	end
	spawnDungeonBoss(player, st, dungeonId, tier)
	DataService.syncPlayer(player)
end

function CombatService.startRaid(player: Player)
	local profile = DataService.getProfile(player)
	local st = states[player]
	if not profile or not st or not profile.raid then
		return
	end
	local stats = DataService.computeStats(profile)
	local raid = profile.raid
	local mod = ArenaRaidConfig.getDailyModifier(raid.lastResetDay)
	local now = os.clock()
	st.mode = "Raid"
	st.modeTitle = `SANCTUAIRE DE L'ÉTERNITÉ (Diff.{raid.difficulty})`
	st.dungeonId = nil
	st.dungeonTier = nil
	st.isBoss = true
	st.enemyName = `Dragon d'Éternité Diff.{raid.difficulty}`
	st.enemyTaunt = mod.label
	st.enemyColorHex = "#F59E0B"
	st.enemySpriteId = (AssetIds.CHALLENGE_BOSSES and AssetIds.CHALLENGE_BOSSES.SanctuaryRaid) or AssetIds.BOSS
	st.enemyScaleKind = "GiantBoss"
	st.countdownEndsAt = now + 3.0
	st.lastCountdownInt = 3
	st.resultHold = nil
	st.challengeDamageDealt = 0
	st.arenaOpponent = nil
	st.raidCritBonus = if mod.stat == "crit_up" then mod.bonusPct else 0
	st.raidComboBonus = if mod.stat == "combo_up" then mod.bonusPct else 0
	st.raidSkillMultBonus = if mod.stat == "skill_dmg" then 1 + mod.bonusPct / 100 else 1
	st.enemyHp = math.max(50000, stats.atk * 500)
	st.enemyMaxHp = st.enemyHp
	st.enemyAtk = math.max(5, math.floor(stats.maxHp * 0.025))
	st.enemyDef = math.max(5, math.floor(stats.atk * 0.08))
	st.goldDrop = 0
	st.xpDrop = 0
	st.goldSurged = false
	st.bossTimeLeft = 15
	st.heroHp = stats.maxHp
	st.heroShield = 0
	st.nextActionAt = now + 3.15
	DataService.syncPlayer(player)
end

function CombatService.startClanBoss(player: Player)
	local profile = DataService.getProfile(player)
	local st = states[player]
	if not profile or not st or not profile.clan then
		return
	end
	local stats = DataService.computeStats(profile)
	local clan = profile.clan
	local now = os.clock()
	st.mode = "ClanBoss"
	st.modeTitle = `CAVERNE DES FLAMMES (Niv.{clan.bossLevel})`
	st.dungeonId = nil
	st.dungeonTier = nil
	st.isBoss = true
	st.enemyName = `Colosse des Flammes Niv.{clan.bossLevel}`
	st.enemyTaunt = "Mon magma vous réduira en cendres !"
	st.enemyColorHex = "#EF4444"
	st.enemySpriteId = (AssetIds.CHALLENGE_BOSSES and AssetIds.CHALLENGE_BOSSES.ClanFlame) or AssetIds.BOSS
	st.enemyScaleKind = "GiantBoss"
	st.countdownEndsAt = now + 3.0
	st.lastCountdownInt = 3
	st.resultHold = nil
	st.challengeDamageDealt = 0
	st.arenaOpponent = nil
	st.raidCritBonus = nil
	st.raidComboBonus = nil
	st.raidSkillMultBonus = nil
	st.worldBossBonusKind = nil
	st.enemyHp = math.max(100, clan.bossHp)
	st.enemyMaxHp = math.max(st.enemyHp, clan.bossMaxHp)
	st.enemyAtk = math.max(8, math.floor(stats.maxHp * 0.04))
	st.enemyDef = math.max(8, math.floor(stats.atk * 0.10))
	st.goldDrop = 0
	st.xpDrop = 0
	st.goldSurged = false
	st.bossTimeLeft = 15
	st.heroHp = stats.maxHp
	st.heroShield = 0
	st.nextActionAt = now + 3.15
	DataService.syncPlayer(player)
end

function CombatService.startArena(player: Player, opp: Types.ArenaOpponent, oppIndex: number, isRandom: boolean)
	local profile = DataService.getProfile(player)
	local st = states[player]
	if not profile or not st then
		return
	end
	local stats = DataService.computeStats(profile)
	local now = os.clock()
	st.mode = "Arena"
	st.modeTitle = `DUEL D'ARÈNE • {opp.name}`
	st.dungeonId = nil
	st.dungeonTier = nil
	st.isBoss = true
	st.enemyName = `{opp.name} (Niv.{opp.level})`
	st.enemyTaunt = if opp.isRealPlayer then "Duel classé contre Joueur !" else "En garde, Champignon !"
	st.enemyColorHex = "#38BDF8"
	st.enemySpriteId = AssetIds.getHeroClassSprite(opp.heroClass)
	st.enemyScaleKind = "ArenaHero"
	st.countdownEndsAt = now + 3.0
	st.lastCountdownInt = 3
	st.resultHold = nil
	st.challengeDamageDealt = 0
	st.arenaOpponent = opp
	st.arenaOppIndex = oppIndex
	st.arenaIsRandom = isRandom
	st.raidCritBonus = nil
	st.raidComboBonus = nil
	st.raidSkillMultBonus = nil
	st.worldBossBonusKind = nil
	st.enemyHp = math.max(120, math.floor(opp.power * 1.15))
	st.enemyMaxHp = st.enemyHp
	st.enemyAtk = math.max(15, math.floor(opp.power * 0.16))
	st.enemyDef = math.max(5, math.floor(opp.power * 0.05))
	st.goldDrop = 0
	st.xpDrop = 0
	st.goldSurged = false
	st.bossTimeLeft = 30
	st.heroHp = stats.maxHp
	st.heroShield = 0
	st.nextActionAt = now + 3.15
	DataService.syncPlayer(player)
end

function CombatService.startWorldBoss(player: Player)
	local profile = DataService.getProfile(player)
	local st = states[player]
	if not profile or not st then
		return
	end
	local stats = DataService.computeStats(profile)
	local pref = WorldBossConfig.getDailyPreference()
	local now = os.clock()
	st.mode = "WorldBoss"
	st.modeTitle = "TRAVERSÉE DE LA PORTE D'ABÎME"
	st.dungeonId = nil
	st.dungeonTier = nil
	st.isBoss = true
	st.enemyName = "Trio Cerbère Abyssal"
	st.enemyTaunt = pref.label
	st.enemyColorHex = "#A855F7"
	st.enemySpriteId = (AssetIds.CHALLENGE_BOSSES and AssetIds.CHALLENGE_BOSSES.AbyssGate) or AssetIds.BOSS
	st.enemyScaleKind = "GiantBoss"
	st.countdownEndsAt = now + 3.0
	st.lastCountdownInt = 3
	st.resultHold = nil
	st.challengeDamageDealt = 0
	st.arenaOpponent = nil
	st.raidCritBonus = nil
	st.raidComboBonus = nil
	st.raidSkillMultBonus = nil
	st.worldBossBonusKind = pref.stat
	st.enemyHp = math.max(90000, stats.atk * 720)
	st.enemyMaxHp = st.enemyHp
	st.enemyAtk = math.max(6, math.floor(stats.maxHp * 0.03))
	st.enemyDef = math.max(6, math.floor(stats.atk * 0.09))
	st.goldDrop = 0
	st.xpDrop = 0
	st.goldSurged = false
	st.bossTimeLeft = WorldBossConfig.FIGHT_DURATION_SEC
	st.heroHp = stats.maxHp
	st.heroShield = 0
	st.nextActionAt = now + 3.15
	DataService.syncPlayer(player)
end

function CombatService.retryChallenge(player: Player): (boolean, string)
	local st = states[player]
	if not st or st.mode == "Story" then
		return false, "Aucun défi en cours."
	end
	local res = st.resultHold
	local mode = st.mode
	local dId = st.dungeonId
	local oppIdx = st.arenaOppIndex or 1
	local isRand = st.arenaIsRandom == true
	if res and not res.canRetry then
		return false, "Plus de clés/tickets/essais pour réessayer !"
	end
	if mode == "Dungeon" and dId and challengeStarters.enterDungeon then
		return challengeStarters.enterDungeon(player, dId)
	elseif mode == "Raid" and challengeStarters.challengeRaid then
		return challengeStarters.challengeRaid(player)
	elseif mode == "ClanBoss" and challengeStarters.attackClanBoss then
		return challengeStarters.attackClanBoss(player)
	elseif mode == "WorldBoss" and challengeStarters.challengeWorldBoss then
		return challengeStarters.challengeWorldBoss(player)
	elseif mode == "Arena" then
		if isRand and challengeStarters.randomFightArena then
			return challengeStarters.randomFightArena(player)
		elseif challengeStarters.fightArena then
			return challengeStarters.fightArena(player, oppIdx, isRand)
		end
	end
	return false, "Impossible de relancer ce combat."
end

function CombatService.nextChallenge(player: Player): (boolean, string)
	local st = states[player]
	if not st or st.mode == "Story" then
		return false, "Aucun défi en cours."
	end
	local mode = st.mode
	local dId = st.dungeonId
	if mode == "Dungeon" and dId and challengeStarters.enterDungeon then
		return challengeStarters.enterDungeon(player, dId)
	elseif mode == "ClanBoss" and challengeStarters.attackClanBoss then
		return challengeStarters.attackClanBoss(player)
	elseif mode == "Arena" and challengeStarters.randomFightArena then
		return challengeStarters.randomFightArena(player)
	end
	return CombatService.exitDungeon(player)
end

function CombatService.exitDungeon(player: Player): (boolean, string)
	local st = states[player]
	if not st or st.mode == "Story" then
		return false, "Déjà en Histoire."
	end
	spawnStoryEnemy(player, st, true)
	DataService.syncPlayer(player, "Retour à l'aventure principale.")
	return true, "Retour en Histoire."
end

function CombatService.castSkill(player: Player, skillId: string, silent: boolean?): (boolean, string)
	local profile = DataService.getProfile(player)
	local st = states[player]
	local skDef = GameConfig.getSkillDef(skillId)
	if not profile or not st or not skDef then
		return false, "Sort invalide."
	end
	if st.resultHold or (st.countdownEndsAt and os.clock() < st.countdownEndsAt) then
		return false, "Combat en préparation !"
	end
	if not table.find(profile.equippedSkills, skillId) then
		return false, "Sort non équipé."
	end
	local now = os.clock()
	local readyAt = st.skillCooldowns[skillId] or 0
	if now < readyAt then
		return false, "Sort en recharge."
	end

	local owned = profile.ownedSkills[skillId]
	local lvl = if owned then owned.level else 1
	local stats = DataService.computeStats(profile)
	local cls = GameConfig.getClassDef(profile.heroClass or "novice")
	local power = skDef.basePower + (lvl - 1) * skDef.perLevel
	local cdMult = (if DataService.hasPass(profile, "Speed2x") then 0.72 else 1.0) * stats.skillCdMult
	st.skillCooldowns[skillId] = now + skDef.cooldown * cdMult

	local passiveProc: string? = nil
	local echoMult = 1.0
	if cls.passiveKind == "ArcaneEcho" and math.random() < 0.25 then
		echoMult = 1.45
		passiveProc = cls.passiveName
	end

	local skillDmg = 0
	if skDef.kind == "HealShield" then
		local healAmt = math.floor(stats.maxHp * power * echoMult)
		st.heroHp = math.min(stats.maxHp, st.heroHp + healAmt)
		st.heroShield += math.floor(stats.maxHp * (power * 0.65 * echoMult))
	elseif skDef.kind == "Invincible" then
		local dur = math.clamp(2.5 + power * 0.28, 2.5, 4.5)
		st.invincibleUntil = math.max(st.invincibleUntil, now + dur)
		st.heroShield += math.floor(stats.maxHp * 0.15 * echoMult)
		skillDmg = math.max(6, math.floor(stats.atk * stats.skillMult * (power * 0.65) * echoMult))
		st.enemyHp -= skillDmg
		st.challengeDamageDealt += skillDmg
	elseif skDef.kind == "Haste" then
		st.hasteUntil = math.max(st.hasteUntil, now + 6.0)
		skillDmg = math.max(6, math.floor(stats.atk * stats.skillMult * power * echoMult))
		st.enemyHp -= skillDmg
		st.challengeDamageDealt += skillDmg
	elseif skDef.kind == "Stun" then
		st.enemyStunned = true
		skillDmg = math.max(6, math.floor(stats.atk * stats.skillMult * power * echoMult))
		st.enemyHp -= skillDmg
		st.challengeDamageDealt += skillDmg
	elseif skDef.kind == "Berserk" then
		st.berserkUntil = now + 6.0
		skillDmg = math.max(5, math.floor(stats.atk * stats.skillMult * power * echoMult))
		st.enemyHp -= skillDmg
		st.challengeDamageDealt += skillDmg
	else
		skillDmg = math.max(8, math.floor(stats.atk * stats.skillMult * power * echoMult))
		if cls.passiveKind == "SolarBurn" then
			skillDmg = math.floor(skillDmg * 1.18)
			passiveProc = cls.passiveName
		end
		st.enemyHp -= skillDmg
		st.challengeDamageDealt += skillDmg
	end

	local defeated = false
	local goldDrop = 0
	local victoryToast: string? = nil
	if st.enemyHp <= 0 then
		defeated, goldDrop, victoryToast = handleVictory(player, st)
	end

	if tickCallback then
		tickCallback(player, CombatService.getSnapshot(player, {
			skillTriggered = skillId,
			skillDamage = if skillDmg > 0 then skillDmg else nil,
			classPassiveProc = passiveProc,
			enemyDefeated = defeated,
			goldDropped = goldDrop,
		}))
	end
	if victoryToast or defeated then
		DataService.syncPlayer(player, victoryToast)
	elseif not silent then
		DataService.syncPlayer(player)
	end
	return true, `{skDef.name} lancé !`
end

function CombatService.startLoop()
	task.spawn(function()
		while true do
			task.wait(0.10)
			local now = os.clock()
			for _, player in Players:GetPlayers() do
				local profile = DataService.getProfile(player)
				local st = states[player]
				if not profile or not st then
					continue
				end
				if st.resultHold then
					continue
				end
				if st.countdownEndsAt then
					if now < st.countdownEndsAt then
						local remInt = math.ceil(st.countdownEndsAt - now)
						if st.lastCountdownInt ~= remInt then
							st.lastCountdownInt = remInt
							if tickCallback then
								tickCallback(player, CombatService.getSnapshot(player))
							end
						end
						continue
					else
						st.countdownEndsAt = nil
						st.lastCountdownInt = nil
						if tickCallback then
							tickCallback(player, CombatService.getSnapshot(player))
						end
					end
				end

				if st.isBoss and st.bossTimeLeft then
					st.bossTimeLeft -= 0.10
					if st.bossTimeLeft <= 0 then
						if st.mode == "Raid" and raidResolver then
							st.bossTimeLeft = nil
							local res = raidResolver(player, st.challengeDamageDealt)
							st.resultHold = res
							if tickCallback then
								tickCallback(player, CombatService.getSnapshot(player))
							end
							DataService.syncPlayer(player, res.rewardText)
						elseif st.mode == "ClanBoss" and clanBossResolver then
							st.bossTimeLeft = nil
							local res = clanBossResolver(player, st.challengeDamageDealt, false)
							st.resultHold = res
							if tickCallback then
								tickCallback(player, CombatService.getSnapshot(player))
							end
							DataService.syncPlayer(player, res.rewardText)
						elseif st.mode == "Arena" and st.arenaOpponent and arenaResolver then
							st.bossTimeLeft = nil
							local aStats = DataService.computeStats(profile)
							local won = (st.heroHp / math.max(1, aStats.maxHp)) >= (st.enemyHp / math.max(1, st.enemyMaxHp))
							local res = arenaResolver(player, st.arenaOpponent, won, st.arenaIsRandom == true)
							st.resultHold = res
							if tickCallback then
								tickCallback(player, CombatService.getSnapshot(player))
							end
							DataService.syncPlayer(player, res.rewardText)
						elseif st.mode == "WorldBoss" and worldBossResolver then
							st.bossTimeLeft = nil
							local res = worldBossResolver(player, st.challengeDamageDealt)
							st.resultHold = res
							if tickCallback then
								tickCallback(player, CombatService.getSnapshot(player))
							end
							DataService.syncPlayer(player, res.rewardText)
						else
							local msg = handleDefeat(player, st)
							if tickCallback then
								tickCallback(player, CombatService.getSnapshot(player, { heroDied = true }))
							end
							DataService.syncPlayer(player, if msg ~= "" then msg else nil)
						end
						continue
					end
				end

				if profile.autoSkillEnabled then
					for _, skId in profile.equippedSkills do
						local readyAt = st.skillCooldowns[skId] or 0
						if now >= readyAt then
							CombatService.castSkill(player, skId, true)
							break
						end
					end
				end
				if st.resultHold then
					continue
				end

				local stats = DataService.computeStats(profile)
				local cls = GameConfig.getClassDef(profile.heroClass or "novice")
				local hasteMult = if now < st.hasteUntil then 1.45 else 1.0
				local baseInterval = 1.0 / math.max(1.0, stats.atkSpeed * hasteMult)
				if now < st.nextActionAt then
					continue
				end
				st.nextActionAt = math.max(now, st.nextActionAt + baseInterval)

				-- Regen tick
				if stats.regenPct > 0 and st.heroHp > 0 and st.heroHp < stats.maxHp then
					st.heroHp = math.min(stats.maxHp, st.heroHp + math.max(1, math.floor(stats.maxHp * (stats.regenPct / 100))))
				end

				-- Hero Attack (+ Enemy DEF mitigation + Crit + Combo + Class Passives)
				local atkMult = if now < st.berserkUntil then 1.65 else 1.0
				local effCrit = math.min(95, stats.critPct + (st.raidCritBonus or 0))
				local effCombo = math.min(95, stats.comboPct + (st.raidComboBonus or 0))
				local effSkillMult = stats.skillMult * (st.raidSkillMultBonus or 1) * (if st.worldBossBonusKind == "skill_dmg" then 1.20 else 1)
				local effCritDmg = stats.critDmgMult * (if st.worldBossBonusKind == "crit_dmg" then 1.25 else 1)
				local isCrit = math.random() * 100 <= effCrit
				local isCombo = math.random() * 100 <= effCombo
				local defMit = if (isCrit and cls.passiveKind == "LethalCrit") then 0.17 else 0.35
				local baseHit = math.max(1, stats.atk - math.floor(st.enemyDef * defMit))
				local dealt = math.max(1, math.floor(baseHit * atkMult * (0.94 + math.random() * 0.14)))
				local classProc: string? = nil

				if isCrit then
					dealt = math.floor(dealt * effCritDmg)
					if cls.passiveKind == "LethalCrit" then
						classProc = cls.passiveName
					end
				end
				if isCombo then
					local comboStrike = math.max(1, math.floor(baseHit * atkMult * stats.comboDmgMult))
					dealt += comboStrike
					if cls.passiveKind == "RapidCombo" and math.random() < 0.30 then
						dealt += math.max(1, math.floor(baseHit * atkMult * 0.75))
						classProc = cls.passiveName
					end
				end
				if cls.passiveKind == "SolarBurn" then
					dealt += math.max(2, math.floor(stats.atk * 0.18 * effSkillMult))
				end

				-- Artifact periodic strike every 5th hero attack
				st.attackCounter += 1
				local artifactProc: string? = nil
				if profile.equippedArtifact and st.attackCounter % 5 == 0 then
					local artDef = GameConfig.getArtifactDef(profile.equippedArtifact)
					if artDef then
						local artProg = profile.ownedArtifacts[profile.equippedArtifact]
						local artLv = if artProg then artProg.level else 1
						local artBonusDmg = math.max(4, math.floor(stats.atk * (1.25 + artLv * 0.08)))
						dealt += artBonusDmg
						artifactProc = artDef.name
					end
				end

				-- Stun roll
				local heroStunnedEnemy = false
				if stats.stunPct > 0 and math.random() * 100 <= stats.stunPct then
					st.enemyStunned = true
					heroStunnedEnemy = true
				end
				st.enemyHp -= dealt

				-- Anime Companion Attack with Unique Effect
				local palAttackId: string? = nil
				local palEffectName: string? = nil
				local palEffectKind: Types.PetEffectKind? = nil
				local palColorHex: string? = nil
				local extraGoldFromPal = 0
				if #profile.equippedPets > 0 and now - st.lastPalAt >= 0.9 then
					st.lastPalAt = now
					st.palIndex = ((st.palIndex - 1) % #profile.equippedPets) + 1
					palAttackId = profile.equippedPets[st.palIndex]
					st.palIndex += 1
					local petDef = if palAttackId then GameConfig.getPetDef(palAttackId) else nil
					local petEntry = if palAttackId then profile.ownedPets[palAttackId] else nil
					local petLvl = if petEntry then petEntry.level else 1
					if petDef then
						palEffectName = petDef.effectName
						palEffectKind = petDef.effectKind
						palColorHex = petDef.visual.auraHex
						local effScale = petDef.effectPower * (1 + (petLvl - 1) * 0.08) * (1 + (stats.palDmgBonusPct or 0) / 100)
						local tamerBonus = 1.0
						if cls.passiveKind == "BeastTamer" then
							tamerBonus = 1.15 + cls.tier * 0.24
							local healPct = 0.01 + cls.tier * 0.003
							st.heroHp = math.min(stats.maxHp, st.heroHp + math.max(2, math.floor(stats.maxHp * healPct)))
							classProc = cls.passiveName
						end
						local palDmg = math.max(3, math.floor(baseHit * 0.48 * effScale * tamerBonus * (if st.worldBossBonusKind == "pal_dmg" then 1.30 else 1)))

						if petDef.effectKind == "CritStrike" then
							palDmg = math.floor(palDmg * 1.45)
						elseif petDef.effectKind == "MultiHit" then
							palDmg = math.floor(palDmg * 1.25)
						elseif petDef.effectKind == "Burst" then
							palDmg = math.floor(palDmg * 1.35)
						elseif petDef.effectKind == "BurnDot" or petDef.effectKind == "Lightning" then
							palDmg = math.max(4, math.floor(stats.atk * 0.55 * effScale))
						elseif petDef.effectKind == "ShadowStrike" then
							palDmg = math.floor(palDmg * (if st.isBoss then 1.40 else 1.20))
						elseif petDef.effectKind == "ShieldHeal" then
							local heal = math.max(3, math.floor(stats.maxHp * 0.04))
							st.heroHp = math.min(stats.maxHp, st.heroHp + heal)
							st.heroShield += math.max(2, math.floor(stats.maxHp * 0.03))
						elseif petDef.effectKind == "GoldSurge" then
							if not st.goldSurged then
								st.goldSurged = true
								extraGoldFromPal = math.max(2, math.floor(st.goldDrop * 0.25 * stats.goldMult))
								profile.gold += extraGoldFromPal
							end
						elseif petDef.effectKind == "InfinityBlast" then
							palDmg = math.floor(palDmg * 1.35)
							st.heroShield += math.max(3, math.floor(stats.maxHp * 0.04))
						end

						st.enemyHp -= palDmg
						dealt += palDmg
					end
				end

				-- Active Mount Combat Skill Effect (Chantier S)
				local mountProc: string? = nil
				if profile.equippedMountSkin and now - st.lastMountAt >= 8.0 then
					local mDef = GameConfig.getMountSkinDef(profile.equippedMountSkin)
					if mDef then
						local rarityCd = if mDef.rarity == "Secret" then 6.5 elseif mDef.rarity == "Mythic" then 7.5 elseif mDef.rarity == "Legendary" then 9.0 else 10.5
						local atkScale = if mDef.rarity == "Secret" then 3.8 elseif mDef.rarity == "Mythic" then 2.7 elseif mDef.rarity == "Legendary" then 1.9 elseif mDef.rarity == "Epic" then 1.35 else 0.9
						if now - st.lastMountAt >= rarityCd then
							st.lastMountAt = now
							local mountDmg = math.max(5, math.floor(stats.atk * atkScale))
							st.enemyHp -= mountDmg
							dealt += mountDmg
							if mDef.id == "mount_jade_cloud" or mDef.id == "mount_phoenix_throne" or mDef.id == "mount_celestial_stag" or mDef.id == "mount_abyss_dragon" then
								st.heroHp = math.min(stats.maxHp, st.heroHp + math.max(4, math.floor(stats.maxHp * 0.06)))
							elseif mDef.id == "mount_frost_wolf" or mDef.id == "mount_celestial_halo" then
								st.heroShield += math.max(4, math.floor(stats.maxHp * 0.08))
							end
							mountProc = mDef.name
						end
					end
				end

				local defeated = false
				local goldDrop = extraGoldFromPal
				local victoryToast: string? = nil
				local enemyDealt = 0
				local heroDodged = false
				local heroCounter = false
				local heroDied = false

				if st.enemyHp <= 0 then
					st.enemyStunned = false
					local vOk, vGold, vToast = handleVictory(player, st)
					defeated = vOk
					goldDrop += vGold
					victoryToast = vToast
				elseif st.enemyStunned then
					st.enemyStunned = false
				else
					-- Enemy Strike -> Invincible / Dodge -> Shield -> Damage -> Counterattack
					if now < st.invincibleUntil or math.random() * 100 <= stats.dodgePct then
						heroDodged = true
					else
						st.hitsTaken += 1
						if cls.passiveKind == "AegisGuard" and st.hitsTaken % 4 == 0 then
							st.heroShield += math.max(4, math.floor(stats.maxHp * 0.06))
							classProc = cls.passiveName
						end
						local rawDmg = math.max(2, st.enemyAtk - math.floor(stats.def * 0.30))
						rawDmg = math.max(2, math.floor(rawDmg * (1 - stats.dmgResPct / 100)))
						if st.heroShield > 0 then
							local absorbed = math.min(st.heroShield, rawDmg)
							st.heroShield -= absorbed
							rawDmg -= absorbed
						end
						enemyDealt = rawDmg
						st.heroHp -= enemyDealt
						if st.heroHp <= 0 then
							heroDied = true
							local defMsg = handleDefeat(player, st)
							if tickCallback then
								tickCallback(player, CombatService.getSnapshot(player, {
									heroDealt = dealt,
									enemyDealt = enemyDealt,
									heroDied = true,
								}))
							end
							DataService.syncPlayer(player, if defMsg ~= "" then defMsg else nil)
							continue
						end
					end

					if math.random() * 100 <= stats.counterPct then
						heroCounter = true
						local counterMult = (if cls.passiveKind == "CounterWave" then 1.25 else 0.90) + stats.counterDmgBonus
						if cls.passiveKind == "CounterWave" then
							classProc = cls.passiveName
						end
						local counterDmg = math.max(1, math.floor(baseHit * counterMult))
						st.enemyHp -= counterDmg
						dealt += counterDmg
						if st.enemyHp <= 0 then
							local vOk, vGold, vToast = handleVictory(player, st)
							defeated = vOk
							goldDrop += vGold
							victoryToast = vToast
						end
					end
				end

				st.challengeDamageDealt += dealt

				if tickCallback then
					tickCallback(player, CombatService.getSnapshot(player, {
						heroDealt = dealt,
						heroCrit = isCrit,
						heroCombo = isCombo,
						heroCounter = heroCounter,
						heroDodged = heroDodged,
						heroStunnedEnemy = heroStunnedEnemy,
						heroDied = heroDied,
						enemyDealt = enemyDealt,
						palAttackId = palAttackId,
						palEffectName = palEffectName,
						palEffectKind = palEffectKind,
						palColorHex = palColorHex,
						classPassiveProc = classProc,
						artifactProc = artifactProc,
						mountProc = mountProc,
						enemyDefeated = defeated,
						goldDropped = goldDrop,
					}))
				end

				if defeated then
					DataService.syncPlayer(player, victoryToast)
				end
			end
		end
	end)
end

return CombatService
