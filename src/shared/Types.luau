--!strict
-- Shared data types for Pixel Forge (Anime Companions, 6-Tier Classes, Multi-Step Forge, Skins & Mounts)

export type GearSlot = "Weapon" | "Helmet" | "Armor" | "Shield" | "Gloves" | "Boots" | "Ring" | "Amulet" | "Belt" | "Cloak"
export type RarityId =
	"Common"
	| "Uncommon"
	| "Rare"
	| "Epic"
	| "Legendary"
	| "Mythic"
	| "Immortal"
	| "Supreme"
	| "Eternal"
	| "Celestial"
	| "Divine"
	| "Cosmic"
	| "Secret"

export type ClassId =
	"novice"
	-- Tier 2 (Lv.15)
	| "warrior"
	| "archer"
	| "mage"
	-- Tier 3 (Lv.30)
	| "berserker"
	| "paladin"
	| "crossbow"
	| "sniper"
	| "prophet"
	| "pyromancer"
	-- Tier 4 (Lv.50)
	| "warlord"
	| "templar"
	| "windrunner"
	| "deadeye"
	| "chronomancer"
	| "archmage"
	-- Tier 5 (Lv.75)
	| "titan_slayer"
	| "aegis_sovereign"
	| "tempest_phantom"
	| "astral_marksman"
	| "time_weaver"
	| "solar_emperor"
	-- Tier 6 (Lv.100)
	| "god_of_war"
	| "immortal_bastion"
	| "celestial_gale"
	| "void_piercer"
	| "eternal_oracle"
	| "nova_deity"
	-- Dompteur (Tamer Branch IMG_4902)
	| "tamer"
	| "spirit_channeler"
	| "soul_hunter"
	| "beastsoul_master"
	| "beastmaster"

export type ClassPassiveKind =
	"None"
	| "CounterWave"
	| "AegisGuard"
	| "RapidCombo"
	| "LethalCrit"
	| "ArcaneEcho"
	| "SolarBurn"
	| "BeastTamer"

export type SubStatKind = "critPct" | "comboPct" | "counterPct" | "dodgePct" | "skillDmgPct" | "regenPct" | "stunPct"

export type AutoForgeConfig = {
	minRarityOrder: number,
	filter1Enabled: boolean,
	filter1StatA: string,
	filter1StatB: string,
	filter2Enabled: boolean,
	filter2StatA: string,
	filter2StatB: string,
	batchCount: number,
	stopOnPowerUp: boolean,
}

export type WardrobeConfig = {
	bodyStyle: string,
	weaponTransmog: string?,
	helmetTransmog: string?,
	showHelmet: boolean,
	showWings: boolean,
	showMount: boolean,
	showArtifact: boolean,
	showAura: boolean,
	accentHex: string?,
}

export type ManorPlot = {
	seedId: string?,
	plantedAt: number,
	duration: number,
}

export type ManorBlessing = {
	stat: string,
	rarity: RarityId,
	value: number,
	locked: boolean,
	grade: string?,
	rollPct: number?,
}

export type ManorState = {
	fruits: number,
	ores: number,
	pickaxes: number,
	drills: number,
	bombs: number,
	lastPickaxeRegenUnix: number,
	scarecrowLevel: number,
	farmPlots: { ManorPlot },
	mineDepth: number,
	mineGrid: { { string } },
	statueLevel: number,
	statueXp: number,
	blessings: { ManorBlessing },
	techLevels: { [string]: number },
	stealsLeft: number?,
	lastFarmSocialDay: number?,
	workEndUnix: number?,
	workTargetName: string?,
	workRewardFruits: number?,
	farmLog: { string }?,
}

export type RelicSlot = "Mask" | "Fossil" | "Treasure" | "Book" | "Statue" | "Necklace"

export type RelicState = {
	shards: number,
	owned: { [string]: number },
	equipped: { [string]: string },
}

export type ArenaOpponent = {
	id: string,
	name: string,
	heroClass: string,
	level: number,
	power: number,
	points: number,
	rewardPoints: number,
	rewardCoins: number,
	isRealPlayer: boolean?,
	userId: number?,
}

export type ArenaLeaderboardEntry = {
	name: string,
	heroClass: string,
	level: number,
	power: number,
	points: number,
	isRealPlayer: boolean,
}

export type ArenaState = {
	points: number,
	tickets: number,
	maxTickets: number,
	wins: number,
	losses: number,
	streak: number,
	arenaCoins: number,
	lastResetDay: number,
	lastChestDay: number?,
	opponents: { ArenaOpponent },
	leaderboard: { ArenaLeaderboardEntry }?,
	lastLog: string?,
}

export type RaidState = {
	attemptsLeft: number,
	maxAttempts: number,
	difficulty: number,
	bestDailyDamage: number,
	totalDamage: number,
	claimedMilestones: { [string]: boolean },
	lastResetDay: number,
	lastLog: string?,
}

export type ClanMember = {
	name: string,
	role: string,
	power: number,
	donatedToday: number,
}

export type WorldBossState = {
	attemptsLeft: number,
	maxAttempts: number,
	dailyDamage: number,
	bestDamage: number,
	firstParticipationDay: number,
	claimedServerChests: { [string]: boolean },
	lastResetDay: number,
	lastLog: string?,
}

export type WorldBossLeaderEntry = {
	name: string,
	power: number,
	damage: number,
}

export type WorldBossServerSummary = {
	serverTotalDamage: number,
	activePlayers: number,
	strongestName: string,
	strongestPower: number,
	strongestHeroClass: string,
	leaderboard: { WorldBossLeaderEntry },
}

export type ClanState = {
	clanName: string,
	clanLevel: number,
	clanXp: number,
	clanCoins: number,
	donatesLeft: number,
	checkedInDay: number,
	bossAttemptsLeft: number,
	bossLevel: number,
	bossHp: number,
	bossMaxHp: number,
	dailyBossDamage: number,
	bestBossDamage: number?,
	claimedLavaChests: { [string]: boolean }?,
	lastResetDay: number,
	members: { ClanMember },
	lastLog: string?,
}

export type ArtifactDef = {
	id: string,
	name: string,
	subtitle: string,
	rarity: RarityId,
	artKey: string,
	primaryHex: string,
	accentHex: string,
	baseStatPct: number,
	perLevelStatPct: number,
	passiveName: string,
	passiveDesc: string,
	passiveStat: "critPct" | "comboPct" | "dodgeIgnore" | "skillDmgPct",
	passiveBase: number,
	passivePer5Lv: number,
	unlockCostGems: number,
}

export type ArtifactProgress = {
	level: number,
	xp: number,
}

export type LoadoutPreset = {
	name: string,
	pets: { string },
	skills: { string },
}

export type ClassBranch = "Novice" | "Warrior" | "Archer" | "Mage" | "Tamer"
export type PetRole = "DPS" | "Tank" | "Support" | "Farm"

export type ClassDef = {
	id: ClassId,
	name: string,
	branch: ClassBranch,
	tier: number,
	parentId: ClassId?,
	minLevel: number,
	goldCost: number,
	colorHex: string,
	description: string,
	passiveKind: ClassPassiveKind,
	passiveName: string,
	passiveDesc: string,
	atkMult: number,
	hpMult: number,
	defMult: number,
	critBonus: number,
	comboBonus: number,
	counterBonus: number,
	dodgeBonus: number?,
	critDmgBonus: number?,
	skillDmgMult: number,
	atkSpeedMult: number,
	skillCdMult: number,
}

export type DungeonId = "AbyssGate" | "GoldMine" | "LanternRuins" | "PetSanctum" | "RelicTower"
export type SkillKind = "Meteor" | "Lightning" | "Cyclone" | "HealShield" | "Frost" | "Berserk" | "Nova" | "Invincible" | "Haste" | "Stun"
export type PetBonusType = "atkPct" | "critPct" | "comboPct" | "goldPct" | "hpPct" | "skillPct"

export type AnimeId =
	"JJK"
	| "DragonBall"
	| "Naruto"
	| "OnePiece"
	| "DemonSlayer"
	| "SoloLeveling"

export type PetEffectKind =
	"Burst"
	| "CritStrike"
	| "MultiHit"
	| "ShieldHeal"
	| "GoldSurge"
	| "BurnDot"
	| "Lightning"
	| "ShadowStrike"
	| "InfinityBlast"

export type PetVisualRecipe = {
	hairStyle: string,
	hairHex: string,
	skinHex: string,
	outfitHex: string,
	accentHex: string,
	eyeHex: string,
	accessory: string?,
	weapon: string?,
	auraHex: string,
}

export type MountVisualKind =
	"Cloud"
	| "FlyingBlade"
	| "ShadowWolf"
	| "WarpPortal"
	| "MechaWings"
	| "PhoenixWings"
	| "AbyssDragon"
	| "CelestialHalo"

export type PetSkinAuraKind = "Golden" | "Shadow" | "Cyber" | "Sakura" | "Cursed" | "Celestial"

export type MountSkinDef = {
	id: string,
	name: string,
	subtitle: string,
	rarity: RarityId,
	visualKind: MountVisualKind,
	primaryHex: string,
	accentHex: string,
	gemCost: number?,
	shopOnly: boolean?,
	atkPct: number,
	hpPct: number,
	critPct: number,
	speedBonus: number,
	description: string,
	activeEffectDesc: string?,
}

export type WingStyle = "Feather" | "Demon"

export type WingSkinDef = {
	id: string,
	name: string,
	subtitle: string,
	rarity: RarityId,
	style: WingStyle,
	primaryHex: string,
	accentHex: string,
	gemCost: number?,
	shopOnly: boolean?,
	atkPct: number,
	hpPct: number,
	dodgePct: number,
	description: string,
}

export type HeroAuraDef = {
	id: string,
	name: string,
	subtitle: string,
	rarity: RarityId,
	ringArtKey: string,
	primaryHex: string,
	accentHex: string,
	gemCost: number?,
	shopOnly: boolean?,
	atkPct: number,
	critPct: number,
	skillPct: number,
	description: string,
}

export type PetSkinDef = {
	id: string,
	name: string,
	subtitle: string,
	rarity: RarityId,
	auraKind: PetSkinAuraKind,
	primaryHex: string,
	accentHex: string,
	gemCost: number?,
	shopOnly: boolean?,
	petPowerMultPct: number,
	description: string,
}

export type GearSubStat = {
	stat: SubStatKind,
	value: number,
}

export type GearItem = {
	id: string,
	slot: GearSlot,
	rarity: RarityId,
	name: string,
	level: number,
	atk: number,
	hp: number,
	def: number,
	critPct: number,
	comboPct: number,
	counterPct: number?,
	dodgePct: number?,
	skillDmgPct: number?,
	regenPct: number?,
	stunPct: number?,
	subStats: { GearSubStat }?,
	power: number,
}

export type GachaBannerState = {
	level: number,
	xp: number,
	totalPulls: number,
	pityCounter: number?,
}

export type OwnedEntry = {
	level: number,
	copies: number,
}

export type PetDef = {
	id: string,
	name: string,
	anime: AnimeId,
	animeLabel: string,
	role: PetRole,
	powerRank: number,
	rarity: RarityId,
	colorHex: string,
	accentHex: string,
	bonusType: PetBonusType,
	baseValue: number,
	perLevel: number,
	ownedAtkBonus: number,
	effectName: string,
	effectKind: PetEffectKind,
	effectPower: number,
	description: string,
	visual: PetVisualRecipe,
}

export type SkillDef = {
	id: string,
	name: string,
	shortTag: string,
	rarity: RarityId,
	colorHex: string,
	cooldown: number,
	kind: SkillKind,
	basePower: number,
	perLevel: number,
	ownedAtkBonus: number,
	description: string,
}

export type DungeonDef = {
	id: DungeonId,
	name: string,
	subtitle: string,
	accentHex: string,
	bossName: string,
	bossColorHex: string,
	rewardKind: "Abyss" | "Gold" | "Charges" | "Tickets" | "Relic",
	rewardSummary: string,
}

export type RewardBundle = {
	gold: number?,
	gems: number?,
	lanternCharges: number?,
	petTickets: number?,
	skillTickets: number?,
	keys: number?,
	petIds: { string }?,
	mountSkinId: string?,
	petSkinId: string?,
	wingSkinId: string?,
	heroAuraId: string?,
}

export type PassTierDef = {
	tier: number,
	xpRequired: number,
	freeReward: RewardBundle,
	premiumReward: RewardBundle,
	freePetId: string?,
	premiumPetId: string?,
}

export type QuestSummaryItem = {
	index: number,
	label: string,
	rewardText: string,
	completed: boolean,
}

export type MilestoneTrackView = {
	id: string,
	title: string,
	tier: number,
	current: number,
	target: number,
	readyCount: number,
	rewardText: string,
}

export type QuestProgress = {
	index: number,
	current: number,
	target: number,
	label: string,
	rewardText: string,
	ready: boolean,
	unclaimedMainCount: number,
	unclaimedMilestoneCount: number,
	totalClaimable: number,
	stackUnlocked: boolean,
	unclaimedMainPreview: { QuestSummaryItem },
	milestones: { MilestoneTrackView },
}

export type GachaPullResult = {
	kind: "Pet" | "Skill",
	id: string,
	name: string,
	rarity: RarityId,
	isNew: boolean,
	colorHex: string,
}

export type SetBonusInfo = {
	tierLabel: string,
	piecesMatched: number,
	atkMultBonus: number,
	hpMultBonus: number,
	critBonus: number,
	comboBonus: number,
	goldMultBonus: number,
}

export type BiomeDef = {
	index: number,
	name: string,
	skyHex: string,
	accentHex: string,
	grassHex: string,
	waterHex: string,
	stoneHex: string,
	foliageHex: string,
}

export type RuneRarityId = "Green" | "Blue" | "Purple" | "UR"
export type RuneSetId = "FlameFury" | "IronBastion" | "WindSwift" | "ArcaneSurge" | "BeastBond"
export type RuneStatKey =
	"hpFlat"
	| "atkFlat"
	| "defFlat"
	| "skillDmgPct"
	| "critDmgPct"
	| "comboDmgPct"
	| "counterDmgPct"
	| "dmgResPct"
	| "palDmgResPct"

export type RuneSubStat = {
	key: RuneStatKey,
	value: number,
}

export type RuneItem = {
	uid: string,
	slot: number,
	rarity: RuneRarityId,
	setId: RuneSetId,
	level: number,
	mainKey: RuneStatKey,
	mainValue: number,
	subs: { RuneSubStat },
	locked: boolean?,
}

export type EnchantState = {
	equipped: { [string]: string },
	bag: { RuneItem },
	essence: number,
	sealStones: number,
	nextUid: number,
}

export type MailItem = {
	id: string,
	title: string,
	sender: string,
	body: string,
	gems: number?,
	gold: number?,
	lanternCharges: number?,
	petTickets: number?,
	skillTickets: number?,
	hammers: number?,
	sealStones: number?,
	essence: number?,
	claimed: boolean,
}

export type SocialDrawerState = {
	mails: { MailItem },
	loginDaysClaimed: number,
	lastLoginClaimDay: number,
	wheelDay: number,
	wheelSpinsUsed: number,
	lastWheelPrizeIdx: number?,
}

export type VoyageState = {
	coords: number,
	invested: number,
	lastDailyDay: number,
	weekKey: number?,
	claimedMilestones: { [string]: boolean },
	lastReward: string?,
}

export type AwakeningState = {
	sealsBroken: number, -- 0..6
	crystals: number,
	scrolls: number,
	awakened: boolean,
}

export type FeatherState = {
	blue: number,
	red: number,
	green: number,
	nodes: { [string]: number }, -- nodeId -> level
}

export type LuckyEventState = {
	tokens: number,
	totalSpins: number,
	pityCount: number,
	limitedCounts: { [string]: number },
	claimedMilestones: { [string]: boolean },
	claimedQuests: { [string]: boolean },
	lastSlotIdx: number?,
	lastPrizeText: string?,
	dailyBonusDay: number,
}

export type StatsTracker = {
	kills: number,
	forges: number,
	petPulls: number,
	skillPulls: number,
	dungeonClears: number,
}

export type PlayerProfile = {
	version: number,
	heroClass: ClassId,
	level: number,
	xp: number,
	gold: number,
	gems: number,
	lanternCharges: number,
	lanternLevel: number,
	lanternXp: number,
	lanternStep: number,
	lanternStepForges: number,
	petTickets: number,
	skillTickets: number,

	act: number,
	stage: number,
	wave: number,
	highestAct: number,
	highestStage: number,

	equipped: { [string]: GearItem },
	pendingGear: GearItem?,

	ownedPets: { [string]: OwnedEntry },
	equippedPets: { string },
	petBanner: GachaBannerState,

	ownedSkills: { [string]: OwnedEntry },
	equippedSkills: { string },
	skillBanner: GachaBannerState,
	autoSkillEnabled: boolean,

	ownedMountSkins: { [string]: boolean },
	equippedMountSkin: string?,
	ownedPetSkins: { [string]: boolean },
	equippedPetSkin: string?,
	ownedWingSkins: { [string]: boolean },
	equippedWingSkin: string?,
	ownedHeroAuras: { [string]: boolean },
	equippedHeroAura: string?,

	keys: { [string]: number },
	dungeonTiers: { [string]: number },

	questIndex: number,
	questProgress: number,
	unclaimedQuestCount: number,
	milestoneClaimedTiers: { [string]: number },
	statsTracker: StatsTracker,

	autoForgeEnabled: boolean,
	autoSellBelowOrder: number,
	autoForgeConfig: AutoForgeConfig,
	wardrobe: WardrobeConfig,
	manor: ManorState,
	relics: RelicState,
	arena: ArenaState,
	raid: RaidState,
	clan: ClanState,
	enchant: EnchantState,
	social: SocialDrawerState,
	voyage: VoyageState,
	awakening: AwakeningState?,
	feathers: FeatherState?,
	luckyEvent: LuckyEventState?,
	worldBoss: WorldBossState?,
	passExtraClaimed: number?,
	lastDailyGiftDay: number,
	dailyGiftStreak: number?,
	foreverPackStep: number?,
	foreverPackUnlockedUpTo: number?,
	freeGachaDay: number,
	freeGachaPetUsed: number,
	freeGachaSkillUsed: number,
	hammers: number,
	ownedArtifacts: { [string]: ArtifactProgress },
	equippedArtifact: string?,
	presets: { LoadoutPreset },
	activePreset: number,

	passXp: number,
	passPremium: boolean,
	claimedFreePass: { [string]: boolean },
	claimedPremiumPass: { [string]: boolean },

	ownedPasses: { [string]: boolean },
	boughtProducts: { [string]: boolean },
	starterBundleBought: boolean,
	goldBoostUntil: number,
	xpBoostUntil: number,
	lastSeenUnix: number,
}

export type PlayerStats = {
	power: number,
	atk: number,
	maxHp: number,
	def: number,
	critPct: number,
	comboPct: number,
	counterPct: number,
	dodgePct: number,
	regenPct: number,
	stunPct: number,
	critDmgMult: number,
	atkSpeed: number,
	goldMult: number,
	skillMult: number,
	skillCdMult: number,
	comboDmgMult: number,
	counterDmgBonus: number,
	dmgResPct: number,
	palDmgResPct: number,
	palDmgBonusPct: number,
	awakenedTierBonus: number,
}

export type CombatMode = "Story" | "Dungeon" | "Raid" | "ClanBoss" | "Arena" | "WorldBoss"
export type EnemyScaleKind = "Normal" | "StoryBoss" | "GiantBoss" | "ArenaHero"

export type CombatResultInfo = {
	mode: CombatMode,
	won: boolean,
	title: string,
	subtitle: string,
	rewardText: string,
	canRetry: boolean,
	canNext: boolean,
	dungeonId: DungeonId?,
	dungeonTier: number?,
	arenaOppIndex: number?,
	isRandomArena: boolean?,
}

export type CombatSnapshot = {
	act: number,
	stage: number,
	wave: number,
	difficultyLabel: string,
	actName: string,
	biomeIndex: number,
	mode: CombatMode,
	modeTitle: string?,
	dungeonId: DungeonId?,
	dungeonTier: number?,
	isBoss: boolean,
	bossWaiting: boolean,
	enemyName: string,
	enemyTaunt: string?,
	enemyColorHex: string,
	enemySpriteId: string?,
	enemyScaleKind: EnemyScaleKind?,
	enemyHp: number,
	enemyMaxHp: number,
	heroHp: number,
	heroMaxHp: number,
	heroShield: number,
	bossTimeLeft: number?,
	countdownSeconds: number?,
	challengeResult: CombatResultInfo?,
	challengeDamageDealt: number?,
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
	palEffectKind: PetEffectKind?,
	palColorHex: string?,
	classPassiveProc: string?,
	artifactProc: string?,
	mountProc: string?,
	heroClassBranch: ClassBranch?,
	skillTriggered: string?,
	skillDamage: number?,
	skillCooldowns: { [string]: number },
	enemyDefeated: boolean?,
	goldDropped: number?,
}

export type ClientStateSnapshot = {
	profile: PlayerProfile,
	stats: PlayerStats,
	setBonus: SetBonusInfo,
	quest: QuestProgress,
	combat: CombatSnapshot,
	xpNeeded: number,
	lanternStep: number,
	lanternStepsRequired: number,
	lanternStepForges: number,
	lanternForgesPerStep: number,
	lanternGoldPerStep: number,
	unlockedPetSlots: number,
	unlockedSkillSlots: number,
	featuredBannerId: AnimeId,
	featuredPetId: string,
	featuredSecondsLeft: number,
	offlineReward: {
		seconds: number,
		gold: number,
		lanternCharges: number,
	}?,
	lastGachaPulls: { GachaPullResult }?,
	lastAutoSmelt: {
		gold: number,
		xp: number,
		count: number,
	}?,
	ownedPetsBonusPct: number,
	ownedSkillsBonusPct: number,
	freeGachaPetLeft: number,
	freeGachaSkillLeft: number,
	worldBossSummary: WorldBossServerSummary?,
}

return {}
