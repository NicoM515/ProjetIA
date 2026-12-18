--!strict
-- Persistent PlayerProfile v5: 55 Anime Pets, 2-3 Slots, Mount & Pet Skins, Multi-Step Forge, 6-Tier Classes

local DataStoreService = game:GetService("DataStoreService")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local ArenaRaidConfig = require(Shared:WaitForChild("ArenaRaidConfig") :: ModuleScript)
local AwakeningFeatherConfig = require(Shared:WaitForChild("AwakeningFeatherConfig") :: ModuleScript)
local ClanConfig = require(Shared:WaitForChild("ClanConfig") :: ModuleScript)
local DrawerConfig = require(Shared:WaitForChild("DrawerConfig") :: ModuleScript)
local EnchantConfig = require(Shared:WaitForChild("EnchantConfig") :: ModuleScript)
local GameConfig = require(Shared:WaitForChild("GameConfig") :: ModuleScript)
local LuckyEventConfig = require(Shared:WaitForChild("LuckyEventConfig") :: ModuleScript)
local ManorConfig = require(Shared:WaitForChild("ManorConfig") :: ModuleScript)
local MonetizationConfig = require(Shared:WaitForChild("MonetizationConfig") :: ModuleScript)
local RelicConfig = require(Shared:WaitForChild("RelicConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)
local VoyageConfig = require(Shared:WaitForChild("VoyageConfig") :: ModuleScript)
local WorldBossConfig = require(Shared:WaitForChild("WorldBossConfig") :: ModuleScript)

local DataService = {}

local DATASTORE_NAME = "PixelForge_Data_v1"
local CURRENT_VERSION = 6

local okStore, storeOrErr = pcall(function()
	return DataStoreService:GetDataStore(DATASTORE_NAME)
end)
local playerStore: DataStore? = if okStore then storeOrErr else nil

local profiles: { [Player]: Types.PlayerProfile } = {}
local pendingOfflineRewards: { [Player]: { seconds: number, gold: number, lanternCharges: number } } = {}
local lastGachaPullsMap: { [Player]: { Types.GachaPullResult } } = {}
local lastAutoSmeltMap: { [Player]: { gold: number, xp: number, count: number } } = {}
local combatSnapshotGetter: ((player: Player) -> Types.CombatSnapshot)? = nil
local worldBossSummaryGetter: (() -> Types.WorldBossServerSummary)? = nil
local syncHandler: ((player: Player, toast: string?) -> ())? = nil

function DataService.setCombatSnapshotGetter(fn: (player: Player) -> Types.CombatSnapshot)
	combatSnapshotGetter = fn
end

function DataService.setWorldBossSummaryProvider(fn: () -> Types.WorldBossServerSummary)
	worldBossSummaryGetter = fn
end

function DataService.setSyncHandler(fn: (player: Player, toast: string?) -> ())
	syncHandler = fn
end

function DataService.syncPlayer(player: Player, toast: string?)
	if syncHandler then
		syncHandler(player, toast)
	end
end

function DataService.setLastGachaPulls(player: Player, pulls: { Types.GachaPullResult }?)
	if pulls and #pulls > 0 then
		lastGachaPullsMap[player] = pulls
	else
		lastGachaPullsMap[player] = nil
	end
end

function DataService.setLastAutoSmelt(player: Player, gold: number, xp: number, count: number)
	if count > 0 and (gold > 0 or xp > 0) then
		local prev = lastAutoSmeltMap[player]
		if prev then
			prev.gold += gold
			prev.xp += xp
			prev.count += count
		else
			lastAutoSmeltMap[player] = { gold = gold, xp = xp, count = count }
		end
	end
end

local function makeDefaultProfile(): Types.PlayerProfile
	return {
		version = CURRENT_VERSION,
		heroClass = "novice",
		level = 1,
		xp = 0,
		gold = 120,
		gems = 180,
		lanternCharges = 30,
		lanternLevel = 1,
		lanternXp = 0,
		lanternStep = 0,
		lanternStepForges = 0,
		petTickets = 10,
		skillTickets = 8,

		act = 1,
		stage = 1,
		wave = 1,
		highestAct = 1,
		highestStage = 1,

		equipped = {},
		pendingGear = nil,

		ownedPets = {
			nobara = { level = 1, copies = 0 },
			krillin = { level = 1, copies = 0 },
			rock_lee = { level = 1, copies = 0 },
		},
		equippedPets = { "nobara", "krillin", "rock_lee" },
		petBanner = { level = 1, xp = 0, totalPulls = 0, pityCounter = 0 },

		ownedSkills = {
			slash_wave = { level = 1, copies = 0 },
			spore_pop = { level = 1, copies = 0 },
		},
		equippedSkills = { "slash_wave", "spore_pop" },
		skillBanner = { level = 1, xp = 0, totalPulls = 0, pityCounter = 0 },
		autoSkillEnabled = true,

		ownedMountSkins = { mount_cloud = true },
		equippedMountSkin = "mount_cloud",
		ownedPetSkins = {},
		equippedPetSkin = nil,
		ownedWingSkins = { wing_fairy = true },
		equippedWingSkin = "wing_fairy",
		ownedHeroAuras = {},
		equippedHeroAura = nil,

		keys = {
			AbyssGate = 2,
			GoldMine = 3,
			LanternRuins = 3,
			PetSanctum = 3,
			RelicTower = 3,
		},
		dungeonTiers = {
			AbyssGate = 1,
			GoldMine = 1,
			LanternRuins = 1,
			PetSanctum = 1,
			RelicTower = 1,
		},

		questIndex = 1,
		questProgress = 0,
		unclaimedQuestCount = 0,
		milestoneClaimedTiers = {},
		statsTracker = {
			kills = 0,
			forges = 0,
			petPulls = 0,
			skillPulls = 0,
			dungeonClears = 0,
		},

		autoForgeEnabled = false,
		autoSellBelowOrder = 3,
		autoForgeConfig = {
			minRarityOrder = 3,
			filter1Enabled = true,
			filter1StatA = "Any",
			filter1StatB = "Any",
			filter2Enabled = false,
			filter2StatA = "Any",
			filter2StatB = "Any",
			batchCount = 1,
			stopOnPowerUp = true,
		},
		wardrobe = {
			bodyStyle = "Auto",
			weaponTransmog = nil,
			helmetTransmog = nil,
			showHelmet = true,
			showWings = true,
			showMount = true,
			showArtifact = true,
			showAura = true,
			accentHex = nil,
		},
		manor = ManorConfig.makeDefaultManor(),
		relics = RelicConfig.makeDefaultRelics(),
		arena = ArenaRaidConfig.makeDefaultArena(),
		raid = ArenaRaidConfig.makeDefaultRaid(),
		clan = ClanConfig.makeDefaultClan(),
		enchant = EnchantConfig.createStarterState(),
		social = DrawerConfig.createStarterSocial(),
		voyage = VoyageConfig.makeDefaultVoyage(),
		awakening = {
			sealsBroken = 0,
			crystals = 0,
			scrolls = 10,
			awakened = false,
		},
		feathers = {
			blue = 10,
			red = 10,
			green = 10,
			nodes = {},
		},
		luckyEvent = LuckyEventConfig.makeDefaultState(),
		worldBoss = WorldBossConfig.makeDefaultWorldBoss(),
		passExtraClaimed = 0,
		lastDailyGiftDay = 0,
		dailyGiftStreak = 0,
		foreverPackStep = 0,
		foreverPackUnlockedUpTo = 0,
		freeGachaDay = 0,
		freeGachaPetUsed = 0,
		freeGachaSkillUsed = 0,
		hammers = 25,
		ownedArtifacts = {
			ice_lance = { level = 1, xp = 0 },
		},
		equippedArtifact = "ice_lance",
		presets = {
			{ name = "Set Un", pets = { "nobara", "krillin", "rock_lee" }, skills = { "slash_wave", "spore_pop" } },
			{ name = "Set Deux", pets = { "nobara", "krillin", "rock_lee" }, skills = { "slash_wave", "spore_pop" } },
			{ name = "Set Trois", pets = { "nobara", "krillin", "rock_lee" }, skills = { "slash_wave", "spore_pop" } },
		},
		activePreset = 1,

		passXp = 0,
		passPremium = false,
		claimedFreePass = {},
		claimedPremiumPass = {},

		ownedPasses = {},
		boughtProducts = {},
		starterBundleBought = false,
		goldBoostUntil = 0,
		xpBoostUntil = 0,
		lastSeenUnix = os.time(),
	}
end

local function reconcileProfile(raw: any): Types.PlayerProfile
	local def = makeDefaultProfile()
	if typeof(raw) ~= "table" then
		return def
	end

	local p = table.clone(def) :: any
	for k, v in raw do
		if def[k :: any] ~= nil or k == "equippedMountSkin" or k == "equippedPetSkin" then
			p[k] = v
		end
	end

	p.version = CURRENT_VERSION
	if typeof(raw.heroClass) ~= "string" or not GameConfig.isValidClassId(raw.heroClass) then
		p.heroClass = "novice"
	end
	p.lanternCharges = math.max(raw.lanternCharges or raw.sparks or def.lanternCharges, 0)
	p.lanternLevel = math.clamp(raw.lanternLevel or raw.anvilLevel or 1, 1, GameConfig.MAX_LANTERN_LEVEL)
	p.lanternXp = raw.lanternXp or raw.anvilXp or 0
	local lvlDef = GameConfig.LANTERN_LEVELS[p.lanternLevel]
	local maxSteps = math.max(1, lvlDef.stepsRequired)
	p.lanternStep = math.clamp(math.floor(raw.lanternStep or 0), 0, math.max(0, maxSteps - 1))
	p.lanternStepForges = math.max(0, math.floor(raw.lanternStepForges or 0))
	p.petTickets = raw.petTickets or def.petTickets
	p.skillTickets = raw.skillTickets or def.skillTickets

	if typeof(raw.act) == "number" then
		p.act = math.max(1, raw.act)
		p.stage = math.clamp(raw.stage or 1, 1, GameConfig.STAGES_PER_ACT)
	elseif typeof(raw.world) == "number" then
		p.act = math.max(1, raw.world)
		p.stage = math.clamp(raw.stage or 1, 1, GameConfig.STAGES_PER_ACT)
	end
	p.wave = math.clamp(raw.wave or 1, 1, GameConfig.WAVES_PER_STAGE)
	p.highestAct = math.max(p.act, raw.highestAct or 1)
	p.highestStage = raw.highestStage or p.stage

	local cleanEquipped: { [string]: Types.GearItem } = {}
	if typeof(raw.equipped) == "table" then
		for _, slot in GameConfig.SLOTS do
			local it = raw.equipped[slot]
			if typeof(it) == "table" and GameConfig.RARITIES[it.rarity] then
				cleanEquipped[slot] = it
			end
		end
	end
	p.equipped = cleanEquipped

	-- Reconcile Anime Pets (migrate legacy non-anime pets safely)
	local cleanOwnedPets: { [string]: Types.OwnedEntry } = {}
	if typeof(raw.ownedPets) == "table" then
		for petId, entry in raw.ownedPets do
			if typeof(petId) == "string" and GameConfig.getPetDef(petId) and typeof(entry) == "table" then
				cleanOwnedPets[petId] = {
					level = math.max(1, math.floor(entry.level or 1)),
					copies = math.max(0, math.floor(entry.copies or 0)),
				}
			end
		end
	end
	local migratedStarter = false
	if next(cleanOwnedPets) == nil then
		cleanOwnedPets = {
			nobara = { level = 1, copies = 0 },
			krillin = { level = 1, copies = 0 },
			rock_lee = { level = 1, copies = 0 },
		}
		migratedStarter = true
	elseif cleanOwnedPets.nobara and cleanOwnedPets.krillin == nil and cleanOwnedPets.rock_lee == nil and (typeof(raw.equippedPets) ~= "table" or #raw.equippedPets <= 1) then
		cleanOwnedPets.krillin = { level = 1, copies = 0 }
		cleanOwnedPets.rock_lee = { level = 1, copies = 0 }
		migratedStarter = true
	end
	p.ownedPets = cleanOwnedPets

	if typeof(raw.ownedPasses) ~= "table" then
		p.ownedPasses = {}
	end
	local maxPetSlots = GameConfig.getUnlockedPetSlots(p.ownedPasses.PetSlot3 == true, p.act, p.stage)
	local cleanEquippedPets: { string } = {}
	if typeof(raw.equippedPets) == "table" then
		for _, petId in raw.equippedPets do
			if typeof(petId) == "string" and cleanOwnedPets[petId] and not table.find(cleanEquippedPets, petId) then
				table.insert(cleanEquippedPets, petId)
				if #cleanEquippedPets >= maxPetSlots then
					break
				end
			end
		end
	end
	if #cleanEquippedPets == 0 then
		for _, id in { "nobara", "krillin", "rock_lee" } do
			if cleanOwnedPets[id] and #cleanEquippedPets < maxPetSlots then
				table.insert(cleanEquippedPets, id)
			end
		end
		if #cleanEquippedPets == 0 then
			local firstId = next(cleanOwnedPets) :: string
			table.insert(cleanEquippedPets, firstId)
		end
	elseif migratedStarter then
		for _, id in { "krillin", "rock_lee" } do
			if cleanOwnedPets[id] and not table.find(cleanEquippedPets, id) and #cleanEquippedPets < maxPetSlots then
				table.insert(cleanEquippedPets, id)
			end
		end
	end
	p.equippedPets = cleanEquippedPets

	if typeof(raw.petBanner) ~= "table" then
		p.petBanner = def.petBanner
	else
		p.petBanner.level = math.clamp(p.petBanner.level or 1, 1, GameConfig.MAX_BANNER_LEVEL)
		p.petBanner.pityCounter = p.petBanner.pityCounter or 0
	end

	if typeof(raw.ownedSkills) ~= "table" or next(raw.ownedSkills) == nil then
		p.ownedSkills = def.ownedSkills
	end
	if typeof(raw.equippedSkills) ~= "table" or #raw.equippedSkills == 0 then
		p.equippedSkills = { "slash_wave", "spore_pop" }
	end
	if typeof(raw.skillBanner) ~= "table" then
		p.skillBanner = def.skillBanner
	else
		p.skillBanner.level = math.clamp(p.skillBanner.level or 1, 1, GameConfig.MAX_BANNER_LEVEL)
		p.skillBanner.pityCounter = p.skillBanner.pityCounter or 0
	end

	if typeof(raw.ownedMountSkins) ~= "table" then
		p.ownedMountSkins = { mount_cloud = true }
	end
	if next(p.ownedMountSkins) == nil then
		p.ownedMountSkins.mount_cloud = true
		p.equippedMountSkin = "mount_cloud"
	elseif typeof(raw.equippedMountSkin) ~= "string" or not p.ownedMountSkins[raw.equippedMountSkin] then
		p.equippedMountSkin = nil
	end
	if typeof(raw.ownedPetSkins) ~= "table" then
		p.ownedPetSkins = {}
	end
	if typeof(raw.equippedPetSkin) ~= "string" or not p.ownedPetSkins[raw.equippedPetSkin] then
		p.equippedPetSkin = nil
	end
	if typeof(raw.ownedWingSkins) ~= "table" then
		p.ownedWingSkins = { wing_fairy = true }
	end
	if next(p.ownedWingSkins) == nil then
		p.ownedWingSkins.wing_fairy = true
		p.equippedWingSkin = "wing_fairy"
	elseif typeof(raw.equippedWingSkin) ~= "string" or not p.ownedWingSkins[raw.equippedWingSkin] then
		p.equippedWingSkin = nil
	end
	if typeof(raw.ownedHeroAuras) ~= "table" then
		p.ownedHeroAuras = {}
	end
	if typeof(raw.equippedHeroAura) ~= "string" or not p.ownedHeroAuras[raw.equippedHeroAura] then
		p.equippedHeroAura = nil
	end

	if typeof(raw.boughtProducts) ~= "table" then
		p.boughtProducts = {}
	end
	if raw.starterBundleBought == true then
		p.boughtProducts.StarterBundle = true
		p.starterBundleBought = true
	end
	p.xpBoostUntil = raw.xpBoostUntil or 0

	if typeof(raw.keys) ~= "table" then
		p.keys = table.clone(def.keys)
	else
		for k, v in def.keys do
			if typeof(p.keys[k]) ~= "number" then
				p.keys[k] = v
			end
		end
	end
	if typeof(raw.dungeonTiers) ~= "table" then
		p.dungeonTiers = table.clone(def.dungeonTiers)
	else
		for k, v in def.dungeonTiers do
			if typeof(p.dungeonTiers[k]) ~= "number" then
				p.dungeonTiers[k] = v
			end
		end
	end
	if typeof(raw.statsTracker) ~= "table" then
		p.statsTracker = table.clone(def.statsTracker)
	end
	p.unclaimedQuestCount = math.max(0, math.floor(raw.unclaimedQuestCount or 0))
	if typeof(raw.milestoneClaimedTiers) ~= "table" then
		p.milestoneClaimedTiers = {}
	end

	if typeof(raw.autoForgeConfig) ~= "table" then
		p.autoForgeConfig = table.clone(def.autoForgeConfig)
		p.autoForgeConfig.minRarityOrder = math.clamp(p.autoSellBelowOrder or 3, 1, 12)
	else
		local ac = table.clone(def.autoForgeConfig) :: any
		for k, v in raw.autoForgeConfig do
			if ac[k] ~= nil then
				ac[k] = v
			end
		end
		ac.minRarityOrder = math.clamp(math.floor(ac.minRarityOrder or p.autoSellBelowOrder or 3), 1, 12)
		ac.batchCount = math.clamp(math.floor(ac.batchCount or 1), 1, 5)
		p.autoForgeConfig = ac
	end

	if typeof(raw.wardrobe) ~= "table" then
		p.wardrobe = table.clone(def.wardrobe)
	else
		local wd = table.clone(def.wardrobe) :: any
		for k, v in raw.wardrobe do
			wd[k] = v
		end
		p.wardrobe = wd
	end

	p.wardrobe = p.wardrobe -- keep typed above
	p.manor = ManorConfig.reconcileManor(raw.manor)
	p.relics = RelicConfig.reconcileRelics(raw.relics)
	p.arena = ArenaRaidConfig.reconcileArena(raw.arena)
	p.raid = ArenaRaidConfig.reconcileRaid(raw.raid)
	p.clan = ClanConfig.reconcileClan(raw.clan)
	if typeof(raw.enchant) ~= "table" or typeof(raw.enchant.bag) ~= "table" then
		p.enchant = EnchantConfig.createStarterState()
	else
		local eRaw = raw.enchant
		local eqOut: { [string]: string } = {}
		if typeof(eRaw.equipped) == "table" then
			for k, v in eRaw.equipped do
				if typeof(v) == "string" then
					eqOut[tostring(k)] = v
				end
			end
		end
		local bagOut: { Types.RuneItem } = {}
		for _, r in eRaw.bag do
			if typeof(r) == "table" and typeof(r.uid) == "string" and typeof(r.mainKey) == "string" then
				table.insert(bagOut, r :: Types.RuneItem)
			end
		end
		p.enchant = {
			equipped = eqOut,
			bag = bagOut,
			essence = math.max(0, math.floor(eRaw.essence or 160)),
			sealStones = math.max(0, math.floor(eRaw.sealStones or 6)),
			nextUid = math.max(#bagOut + 1, math.floor(eRaw.nextUid or (#bagOut + 1))),
		}
	end
	p.social = DrawerConfig.reconcileSocial(raw.social)
	p.voyage = VoyageConfig.reconcileVoyage(raw.voyage)
	local awRaw = if typeof(raw.awakening) == "table" then raw.awakening else {}
	local broken = math.clamp(math.floor(awRaw.sealsBroken or 0), 0, AwakeningFeatherConfig.MAX_SEALS)
	p.awakening = {
		sealsBroken = broken,
		crystals = math.max(0, math.floor(awRaw.crystals or 0)),
		scrolls = math.max(0, math.floor(awRaw.scrolls or 10)),
		awakened = broken >= AwakeningFeatherConfig.MAX_SEALS or (awRaw.awakened == true),
	}
	local fRaw = if typeof(raw.feathers) == "table" then raw.feathers else {}
	local fNodes: { [string]: number } = {}
	if typeof(fRaw.nodes) == "table" then
		for k, v in fRaw.nodes do
			if typeof(k) == "string" and typeof(v) == "number" then
				local defNode = AwakeningFeatherConfig.getNodeDef(k)
				if defNode then
					fNodes[k] = math.clamp(math.floor(v), 0, defNode.maxLevel)
				end
			end
		end
	end
	p.feathers = {
		blue = math.max(0, math.floor(fRaw.blue or 10)),
		red = math.max(0, math.floor(fRaw.red or 10)),
		green = math.max(0, math.floor(fRaw.green or 10)),
		nodes = fNodes,
	}
	p.luckyEvent = LuckyEventConfig.reconcile(raw.luckyEvent)
	p.worldBoss = WorldBossConfig.reconcileWorldBoss(raw.worldBoss)
	p.passExtraClaimed = math.clamp(math.floor(raw.passExtraClaimed or 0), 0, GameConfig.PASS_EXTRA_MAX)
	p.lastDailyGiftDay = math.max(0, math.floor(raw.lastDailyGiftDay or 0))
	p.dailyGiftStreak = math.clamp(math.floor(raw.dailyGiftStreak or 0), 0, 7)
	p.foreverPackStep = math.clamp(math.floor(raw.foreverPackStep or 0), 0, 100)
	p.foreverPackUnlockedUpTo = math.clamp(math.floor(raw.foreverPackUnlockedUpTo or 0), 0, 100)
	p.freeGachaDay = math.max(0, math.floor(raw.freeGachaDay or 0))
	p.freeGachaPetUsed = math.clamp(math.floor(raw.freeGachaPetUsed or 0), 0, 3)
	p.freeGachaSkillUsed = math.clamp(math.floor(raw.freeGachaSkillUsed or 0), 0, 3)
	p.hammers = math.max(0, math.floor(raw.hammers or def.hammers))
	if typeof(raw.ownedArtifacts) ~= "table" or next(raw.ownedArtifacts) == nil then
		p.ownedArtifacts = { ice_lance = { level = 1, xp = 0 } }
	end
	if not p.ownedArtifacts.ice_lance then
		p.ownedArtifacts.ice_lance = { level = 1, xp = 0 }
	end
	if typeof(raw.equippedArtifact) ~= "string" or not p.ownedArtifacts[raw.equippedArtifact] then
		p.equippedArtifact = "ice_lance"
	end

	if typeof(raw.presets) ~= "table" or #raw.presets < 3 then
		p.presets = {
			{ name = "Set Un", pets = table.clone(p.equippedPets), skills = table.clone(p.equippedSkills) },
			{ name = "Set Deux", pets = table.clone(p.equippedPets), skills = table.clone(p.equippedSkills) },
			{ name = "Set Trois", pets = table.clone(p.equippedPets), skills = table.clone(p.equippedSkills) },
		}
	end
	p.activePreset = math.clamp(math.floor(raw.activePreset or 1), 1, 3)

	return p :: Types.PlayerProfile
end

function DataService.hasPass(profile: Types.PlayerProfile, key: string): boolean
	return profile.ownedPasses[key] == true
end

function DataService.grantPass(profile: Types.PlayerProfile, key: string)
	profile.ownedPasses[key] = true
	if key == "BattlePassPremium" then
		profile.passPremium = true
	elseif key == "Vip" then
		profile.ownedMountSkins.mount_cloud = true
		if not profile.equippedMountSkin then
			profile.equippedMountSkin = "mount_cloud"
		end
		profile.ownedWingSkins.wing_fairy = true
		if not profile.equippedWingSkin then
			profile.equippedWingSkin = "wing_fairy"
		end
	end
end

local function accumulateBundle(acc: Types.RewardBundle, bundle: Types.RewardBundle)
	acc.gold = (acc.gold or 0) + (bundle.gold or 0)
	acc.gems = (acc.gems or 0) + (bundle.gems or 0)
	acc.lanternCharges = (acc.lanternCharges or 0) + (bundle.lanternCharges or 0)
	acc.petTickets = (acc.petTickets or 0) + (bundle.petTickets or 0)
	acc.skillTickets = (acc.skillTickets or 0) + (bundle.skillTickets or 0)
	acc.keys = (acc.keys or 0) + (bundle.keys or 0)
end

local function formatBundleSummary(b: Types.RewardBundle): string
	local parts: { string } = {}
	if (b.gold or 0) > 0 then
		table.insert(parts, `+{b.gold} Or`)
	end
	if (b.gems or 0) > 0 then
		table.insert(parts, `+{b.gems} 💎`)
	end
	if (b.lanternCharges or 0) > 0 then
		table.insert(parts, `+{b.lanternCharges} Chg`)
	end
	if (b.petTickets or 0) > 0 then
		table.insert(parts, `+{b.petTickets} T.Pets`)
	end
	if (b.skillTickets or 0) > 0 then
		table.insert(parts, `+{b.skillTickets} T.Sorts`)
	end
	if (b.keys or 0) > 0 then
		table.insert(parts, `+{b.keys} Clés`)
	end
	return table.concat(parts, ", ")
end

function DataService.applyBundle(profile: Types.PlayerProfile, bundle: Types.RewardBundle)
	if bundle.gold and bundle.gold > 0 then
		profile.gold += bundle.gold
	end
	if bundle.gems and bundle.gems > 0 then
		profile.gems += bundle.gems
	end
	if bundle.lanternCharges and bundle.lanternCharges > 0 then
		profile.lanternCharges += bundle.lanternCharges
	end
	if bundle.petTickets and bundle.petTickets > 0 then
		profile.petTickets += bundle.petTickets
	end
	if bundle.skillTickets and bundle.skillTickets > 0 then
		profile.skillTickets += bundle.skillTickets
	end
	if bundle.keys and bundle.keys > 0 then
		for _, d in GameConfig.DUNGEONS do
			profile.keys[d.id] = (profile.keys[d.id] or 0) + bundle.keys
		end
	end
	if bundle.petIds then
		for _, pid in bundle.petIds do
			if GameConfig.getPetDef(pid) then
				local existing = profile.ownedPets[pid]
				if existing then
					existing.copies += 2
				else
					profile.ownedPets[pid] = { level = 1, copies = 0 }
				end
			end
		end
	end
	if bundle.mountSkinId and GameConfig.getMountSkinDef(bundle.mountSkinId) then
		profile.ownedMountSkins[bundle.mountSkinId] = true
		if not profile.equippedMountSkin then
			profile.equippedMountSkin = bundle.mountSkinId
		end
	end
	if bundle.petSkinId and GameConfig.getPetSkinDef(bundle.petSkinId) then
		profile.ownedPetSkins[bundle.petSkinId] = true
		if not profile.equippedPetSkin then
			profile.equippedPetSkin = bundle.petSkinId
		end
	end
	if bundle.wingSkinId and GameConfig.getWingSkinDef(bundle.wingSkinId) then
		profile.ownedWingSkins[bundle.wingSkinId] = true
		if not profile.equippedWingSkin then
			profile.equippedWingSkin = bundle.wingSkinId
		end
	end
	if bundle.heroAuraId and GameConfig.getHeroAuraDef(bundle.heroAuraId) then
		profile.ownedHeroAuras[bundle.heroAuraId] = true
		if not profile.equippedHeroAura then
			profile.equippedHeroAura = bundle.heroAuraId
		end
	end
end

-- Slower, meaningful Hero XP curve
function DataService.getPlayerXpNeeded(level: number): number
	return 120 + (level - 1) * 95 + math.floor(level * level * 14)
end

function DataService.addPlayerXp(profile: Types.PlayerProfile, amount: number): boolean
	local mult = if os.time() < (profile.xpBoostUntil or 0) then 2 else 1
	profile.xp += math.max(1, math.floor(amount * mult))
	local leveled = false
	while profile.xp >= DataService.getPlayerXpNeeded(profile.level) do
		profile.xp -= DataService.getPlayerXpNeeded(profile.level)
		profile.level += 1
		leveled = true
	end
	return leveled
end

function DataService.computeStats(profile: Types.PlayerProfile): (Types.PlayerStats, Types.SetBonusInfo)
	local atk = 10 + (profile.level - 1) * 2.5
	local maxHp = 85 + (profile.level - 1) * 14
	local def = 3 + (profile.level - 1) * 1.2
	local critPct = 5
	local comboPct = 4
	local counterPct = 3
	local dodgePct = 2.5
	local regenPct = 0.4
	local stunPct = 0
	local gearSkillDmgPct = 0

	for _, slot in GameConfig.SLOTS do
		local item = profile.equipped[slot]
		if item then
			atk += item.atk
			maxHp += item.hp
			def += item.def
			critPct += item.critPct
			comboPct += item.comboPct or 0
			counterPct += item.counterPct or 0
			dodgePct += item.dodgePct or 0
			gearSkillDmgPct += item.skillDmgPct or 0
			regenPct += item.regenPct or 0
			stunPct += item.stunPct or 0
		end
	end

	local passiveAtkPct = 0
	for petId, entry in profile.ownedPets do
		local defPet = GameConfig.getPetDef(petId)
		if defPet then
			passiveAtkPct += defPet.ownedAtkBonus * (1 + (entry.level - 1) * 0.20)
		end
	end
	for skillId, entry in profile.ownedSkills do
		local defSk = GameConfig.getSkillDef(skillId)
		if defSk then
			passiveAtkPct += defSk.ownedAtkBonus * (1 + (entry.level - 1) * 0.20)
		end
	end

	-- Pet Skin bonus (equipped gives full %, owned gives 25% passive)
	local petPowerScale = 1.0
	for skinId, owned in profile.ownedPetSkins do
		if owned then
			local skDef = GameConfig.getPetSkinDef(skinId)
			if skDef then
				local weight = if profile.equippedPetSkin == skinId then 1.0 else 0.25
				petPowerScale += (skDef.petPowerMultPct / 100) * weight
			end
		end
	end

	local petAtkPct = 0
	local petHpPct = 0
	local petGoldPct = 0
	local skillPct = 0
	for _, petId in profile.equippedPets do
		local defPet = GameConfig.getPetDef(petId)
		local entry = profile.ownedPets[petId]
		if defPet and entry then
			local val = (defPet.baseValue + (entry.level - 1) * defPet.perLevel) * petPowerScale
			if defPet.bonusType == "atkPct" then
				petAtkPct += val
			elseif defPet.bonusType == "hpPct" then
				petHpPct += val
			elseif defPet.bonusType == "critPct" then
				critPct += val
			elseif defPet.bonusType == "comboPct" then
				comboPct += val
			elseif defPet.bonusType == "goldPct" then
				petGoldPct += val
			elseif defPet.bonusType == "skillPct" then
				skillPct += val
			end
		end
	end

	-- Mount / Warpport Skin bonuses (equipped 100%, owned 30% passive)
	local mountAtkPct = 0
	local mountHpPct = 0
	local mountCritPct = 0
	local mountSpeedBonus = 0
	for mountId, owned in profile.ownedMountSkins do
		if owned then
			local mDef = GameConfig.getMountSkinDef(mountId)
			if mDef then
				local weight = if profile.equippedMountSkin == mountId then 1.0 else 0.30
				mountAtkPct += mDef.atkPct * weight
				mountHpPct += mDef.hpPct * weight
				mountCritPct += mDef.critPct * weight
				if profile.equippedMountSkin == mountId then
					mountSpeedBonus += mDef.speedBonus
				end
			end
		end
	end

	-- Wing Skins bonuses (equipped 100%, owned 30% passive)
	local wingAtkPct = 0
	local wingHpPct = 0
	local wingDodgePct = 0
	for wingId, owned in profile.ownedWingSkins do
		if owned then
			local wDef = GameConfig.getWingSkinDef(wingId)
			if wDef then
				local weight = if profile.equippedWingSkin == wingId then 1.0 else 0.30
				wingAtkPct += wDef.atkPct * weight
				wingHpPct += wDef.hpPct * weight
				wingDodgePct += wDef.dodgePct * weight
			end
		end
	end

	-- Hero Aura Rings bonuses (equipped 100%, owned 30% passive)
	local auraAtkPct = 0
	local auraCritPct = 0
	local auraSkillPct = 0
	for auraId, owned in profile.ownedHeroAuras do
		if owned then
			local aDef = GameConfig.getHeroAuraDef(auraId)
			if aDef then
				local weight = if profile.equippedHeroAura == auraId then 1.0 else 0.30
				auraAtkPct += aDef.atkPct * weight
				auraCritPct += aDef.critPct * weight
				auraSkillPct += aDef.skillPct * weight
			end
		end
	end

	local artStatPct = 0
	local artSkillPct = 0
	if profile.equippedArtifact then
		local artDef = GameConfig.getArtifactDef(profile.equippedArtifact)
		local artProg = profile.ownedArtifacts[profile.equippedArtifact]
		if artDef and artProg then
			artStatPct = artDef.baseStatPct + (artProg.level - 1) * artDef.perLevelStatPct
			local passiveVal = artDef.passiveBase + math.floor((artProg.level - 1) / 5) * artDef.passivePer5Lv
			if artDef.passiveStat == "critPct" then
				critPct += passiveVal
			elseif artDef.passiveStat == "comboPct" then
				comboPct += passiveVal
			elseif artDef.passiveStat == "skillDmgPct" then
				artSkillPct += passiveVal
			end
		end
	end

	local manorBonus = ManorConfig.computeManorBonuses(profile.manor)
	local relicBonus = RelicConfig.computeRelicBonuses(profile.relics)
	local clanBonus = ClanConfig.computeClanBonuses(profile.clan)
	local enchantBonus = EnchantConfig.computeBonuses(profile.enchant)
	local awBonus = AwakeningFeatherConfig.getAwakeningBonuses(profile.awakening)
	local fBonus = AwakeningFeatherConfig.getFeatherBonuses(profile.feathers)

	atk += enchantBonus.totals.atkFlat or 0
	maxHp += enchantBonus.totals.hpFlat or 0
	def += enchantBonus.totals.defFlat or 0

	local setBonus = GameConfig.computeSetBonus(profile.equipped)
	local cls = GameConfig.getClassDef(profile.heroClass or "novice")
	atk = math.floor(atk * (1 + setBonus.atkMultBonus + (passiveAtkPct + petAtkPct + mountAtkPct + wingAtkPct + auraAtkPct + artStatPct + manorBonus.atkPct + relicBonus.atkPct + clanBonus.atkPct + awBonus.atkPct + fBonus.atkPct) / 100) * cls.atkMult)
	maxHp = math.floor(maxHp * (1 + setBonus.hpMultBonus + (passiveAtkPct + petHpPct + mountHpPct + wingHpPct + artStatPct + manorBonus.hpPct + relicBonus.hpPct + clanBonus.hpPct + awBonus.hpPct + fBonus.hpPct) / 100) * cls.hpMult)
	def = math.floor(def * (1 + (passiveAtkPct + artStatPct + manorBonus.defPct + relicBonus.defPct + awBonus.defPct + fBonus.defPct) / 100) * cls.defMult)
	critPct = math.min(88, critPct + setBonus.critBonus + cls.critBonus + mountCritPct + auraCritPct + manorBonus.critPct + relicBonus.critPct)
	comboPct = math.min(85, comboPct + setBonus.comboBonus + cls.comboBonus + manorBonus.comboPct + relicBonus.comboPct + fBonus.comboPct)
	counterPct = math.min(78, counterPct + cls.counterBonus + relicBonus.counterPct + fBonus.counterPct)
	dodgePct = math.min(68, dodgePct + (cls.dodgeBonus or 0) + wingDodgePct + relicBonus.dodgePct)
	regenPct = math.min(15, regenPct)
	stunPct = math.min(45, stunPct + relicBonus.stunPct)
	local critDmgMult = 1.80 + (cls.critDmgBonus or 0) + math.min(1.4, (profile.level - 1) * 0.004) + ((enchantBonus.totals.critDmgPct or 0) + fBonus.critDmgPct) / 100

	local goldMult = 1 + setBonus.goldMultBonus + (petGoldPct + manorBonus.goldPct + relicBonus.goldPct + clanBonus.goldPct) / 100
	if DataService.hasPass(profile, "Vip") then
		goldMult += 0.35
	end
	if os.time() < profile.goldBoostUntil then
		goldMult *= 2.0
	end

	local atkSpeed = (if DataService.hasPass(profile, "Speed2x") then 2.0 else 1.0) * (cls.atkSpeedMult + mountSpeedBonus + manorBonus.atkSpeedBonus)
	local enchantExtraPwr = math.floor(
		((enchantBonus.totals.skillDmgPct or 0) + (enchantBonus.totals.critDmgPct or 0) + (enchantBonus.totals.comboDmgPct or 0) + (enchantBonus.totals.counterDmgPct or 0) + fBonus.skillPct + fBonus.palDmgPct) * 5
		+ ((enchantBonus.totals.dmgResPct or 0) + (enchantBonus.totals.palDmgResPct or 0)) * 8
		+ awBonus.sealsBroken * 120
	)
	local power = math.floor(atk * 2.4 + maxHp * 0.42 + def * 1.5 + critPct * 4 + comboPct * 4 + counterPct * 3 + dodgePct * 3 + stunPct * 4) + enchantExtraPwr

	return {
		power = power,
		atk = atk,
		maxHp = maxHp,
		def = def,
		critPct = critPct,
		comboPct = comboPct,
		counterPct = counterPct,
		dodgePct = dodgePct,
		regenPct = regenPct,
		stunPct = stunPct,
		critDmgMult = critDmgMult,
		atkSpeed = atkSpeed,
		goldMult = goldMult,
		skillMult = (1 + (skillPct + gearSkillDmgPct + auraSkillPct + artSkillPct + manorBonus.skillDmgPct + relicBonus.skillDmgPct + (enchantBonus.totals.skillDmgPct or 0) + awBonus.skillBonusPct + fBonus.skillPct) / 100) * cls.skillDmgMult,
		skillCdMult = cls.skillCdMult,
		comboDmgMult = 0.85 + (enchantBonus.totals.comboDmgPct or 0) / 100,
		counterDmgBonus = (enchantBonus.totals.counterDmgPct or 0) / 100,
		dmgResPct = math.min(60, enchantBonus.totals.dmgResPct or 0),
		palDmgResPct = math.min(60, enchantBonus.totals.palDmgResPct or 0),
		palDmgBonusPct = fBonus.palDmgPct + awBonus.palBonusPct,
		awakenedTierBonus = awBonus.sealsBroken,
	}, setBonus
end

function DataService.promoteClass(player: Player, targetId: string): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	local avail = GameConfig.getAvailablePromotions(profile.heroClass or "novice", profile.level)
	for _, cls in avail do
		if cls.id == targetId then
			if profile.gold < cls.goldCost then
				return false, `Il faut {cls.goldCost} Or pour cette promotion !`
			end
			profile.gold -= cls.goldCost
			profile.heroClass = cls.id
			profile.gems += 25
			profile.petTickets += 3
			DataService.updateLeaderstats(player, profile)
			return true, `Ascension : {cls.name} ! (+25 💎, +3 T.Pets)`
		end
	end
	return false, "Promotion verrouillée ou invalide."
end

function DataService.buyMountSkin(player: Player, skinId: string): (boolean, string)
	local profile = profiles[player]
	local def = GameConfig.getMountSkinDef(skinId)
	if not profile or not def then
		return false, "Monture introuvable."
	end
	if profile.ownedMountSkins[skinId] then
		profile.equippedMountSkin = skinId
		DataService.updateLeaderstats(player, profile)
		return true, `{def.name} équipée !`
	end
	local cost = def.gemCost or 0
	if cost <= 0 or def.shopOnly then
		return false, "Disponible via un Pack Boutique."
	end
	if profile.gems < cost then
		return false, `Il faut {cost} 💎 pour débloquer {def.name}.`
	end
	profile.gems -= cost
	profile.ownedMountSkins[skinId] = true
	profile.equippedMountSkin = skinId
	DataService.updateLeaderstats(player, profile)
	return true, `Monture débloquée & équipée : {def.name} !`
end

function DataService.equipMountSkin(player: Player, skinId: string): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	if skinId == "" then
		profile.equippedMountSkin = nil
		DataService.updateLeaderstats(player, profile)
		return true, "Monture retirée."
	end
	local def = GameConfig.getMountSkinDef(skinId)
	if not def or not profile.ownedMountSkins[skinId] then
		return false, "Monture non possédée."
	end
	profile.equippedMountSkin = skinId
	DataService.updateLeaderstats(player, profile)
	return true, `Monture équipée : {def.name} !`
end

function DataService.buyPetSkin(player: Player, skinId: string): (boolean, string)
	local profile = profiles[player]
	local def = GameConfig.getPetSkinDef(skinId)
	if not profile or not def then
		return false, "Skin Compagnon introuvable."
	end
	if profile.ownedPetSkins[skinId] then
		profile.equippedPetSkin = skinId
		DataService.updateLeaderstats(player, profile)
		return true, `Skin {def.name} équipé !`
	end
	local cost = def.gemCost or 0
	if cost <= 0 or def.shopOnly then
		return false, "Disponible via un Pack Boutique."
	end
	if profile.gems < cost then
		return false, `Il faut {cost} 💎 pour débloquer {def.name}.`
	end
	profile.gems -= cost
	profile.ownedPetSkins[skinId] = true
	profile.equippedPetSkin = skinId
	DataService.updateLeaderstats(player, profile)
	return true, `Skin Compagnon débloqué : {def.name} !`
end

function DataService.equipPetSkin(player: Player, skinId: string): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	if skinId == "" then
		profile.equippedPetSkin = nil
		DataService.updateLeaderstats(player, profile)
		return true, "Skin Compagnon retiré."
	end
	local def = GameConfig.getPetSkinDef(skinId)
	if not def or not profile.ownedPetSkins[skinId] then
		return false, "Skin Compagnon non possédé."
	end
	profile.equippedPetSkin = skinId
	DataService.updateLeaderstats(player, profile)
	return true, `Skin équipé : {def.name} !`
end

function DataService.buyWingSkin(player: Player, skinId: string): (boolean, string)
	local profile = profiles[player]
	local def = GameConfig.getWingSkinDef(skinId)
	if not profile or not def then
		return false, "Ailes introuvables."
	end
	if profile.ownedWingSkins[skinId] then
		profile.equippedWingSkin = skinId
		DataService.updateLeaderstats(player, profile)
		return true, `{def.name} équipées !`
	end
	local cost = def.gemCost or 0
	if cost <= 0 or def.shopOnly then
		return false, "Disponible via un Pack Boutique."
	end
	if profile.gems < cost then
		return false, `Il faut {cost} 💎 pour débloquer {def.name}.`
	end
	profile.gems -= cost
	profile.ownedWingSkins[skinId] = true
	profile.equippedWingSkin = skinId
	DataService.updateLeaderstats(player, profile)
	return true, `Ailes débloquées & équipées : {def.name} !`
end

function DataService.equipWingSkin(player: Player, skinId: string): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	if skinId == "" then
		profile.equippedWingSkin = nil
		DataService.updateLeaderstats(player, profile)
		return true, "Ailes retirées."
	end
	local def = GameConfig.getWingSkinDef(skinId)
	if not def or not profile.ownedWingSkins[skinId] then
		return false, "Ailes non possédées."
	end
	profile.equippedWingSkin = skinId
	DataService.updateLeaderstats(player, profile)
	return true, `Ailes équipées : {def.name} !`
end

function DataService.buyHeroAura(player: Player, auraId: string): (boolean, string)
	local profile = profiles[player]
	local def = GameConfig.getHeroAuraDef(auraId)
	if not profile or not def then
		return false, "Aura introuvable."
	end
	if profile.ownedHeroAuras[auraId] then
		profile.equippedHeroAura = auraId
		DataService.updateLeaderstats(player, profile)
		return true, `{def.name} équipée !`
	end
	local cost = def.gemCost or 0
	if cost <= 0 or def.shopOnly then
		return false, "Disponible via un Pack Boutique."
	end
	if profile.gems < cost then
		return false, `Il faut {cost} 💎 pour débloquer {def.name}.`
	end
	profile.gems -= cost
	profile.ownedHeroAuras[auraId] = true
	profile.equippedHeroAura = auraId
	DataService.updateLeaderstats(player, profile)
	return true, `Aura débloquée & équipée : {def.name} !`
end

function DataService.equipHeroAura(player: Player, auraId: string): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	if auraId == "" then
		profile.equippedHeroAura = nil
		DataService.updateLeaderstats(player, profile)
		return true, "Aura retirée."
	end
	local def = GameConfig.getHeroAuraDef(auraId)
	if not def or not profile.ownedHeroAuras[auraId] then
		return false, "Aura non possédée."
	end
	profile.equippedHeroAura = auraId
	DataService.updateLeaderstats(player, profile)
	return true, `Aura équipée : {def.name} !`
end

function DataService.getMilestoneStatValue(profile: Types.PlayerProfile, trackId: string): number
	if trackId == "kills" then
		return profile.statsTracker.kills
	elseif trackId == "forges" then
		return profile.statsTracker.forges
	elseif trackId == "petPulls" then
		return profile.statsTracker.petPulls
	elseif trackId == "skillPulls" then
		return profile.statsTracker.skillPulls
	elseif trackId == "dungeonClears" then
		return profile.statsTracker.dungeonClears
	else
		return (math.max(1, profile.highestAct) - 1) * GameConfig.STAGES_PER_ACT + math.max(1, profile.highestStage)
	end
end

function DataService.advanceQuest(profile: Types.PlayerProfile, kind: string, amount: number)
	local remaining = amount
	local safety = 0
	while remaining > 0 and safety < 25 do
		safety += 1
		local tmpl = GameConfig.getQuestTemplate(profile.questIndex)
		if tmpl.target <= 0 or tmpl.kind ~= kind then
			break
		end
		local nextProg = profile.questProgress + remaining
		if nextProg >= tmpl.target then
			if profile.questIndex >= GameConfig.QUEST_STACK_UNLOCK_INDEX then
				local overflow = nextProg - tmpl.target
				profile.unclaimedQuestCount += 1
				profile.questIndex += 1
				profile.questProgress = 0
				remaining = overflow
			else
				profile.questProgress = tmpl.target
				break
			end
		else
			profile.questProgress = nextProg
			break
		end
	end
end

function DataService.getQuestProgress(profile: Types.PlayerProfile): Types.QuestProgress
	local tmpl = GameConfig.getQuestTemplate(profile.questIndex)
	local current = math.min(profile.questProgress, tmpl.target)
	local stackUnlocked = profile.questIndex >= GameConfig.QUEST_STACK_UNLOCK_INDEX
	local mainReady = current >= tmpl.target

	local preview: { Types.QuestSummaryItem } = {}
	if profile.unclaimedQuestCount > 0 then
		local firstIdx = math.max(1, profile.questIndex - profile.unclaimedQuestCount)
		local startIdx = math.max(firstIdx, profile.questIndex - 12)
		for idx = startIdx, profile.questIndex - 1 do
			local qDef = GameConfig.getQuestTemplate(idx)
			table.insert(preview, {
				index = idx,
				label = qDef.label,
				rewardText = qDef.rewardText,
				completed = true,
			})
		end
	elseif mainReady then
		table.insert(preview, {
			index = profile.questIndex,
			label = tmpl.label,
			rewardText = tmpl.rewardText,
			completed = true,
		})
	end

	local milestones: { Types.MilestoneTrackView } = {}
	local unclaimedMilestoneCount = 0
	for _, tr in GameConfig.MILESTONE_TRACKS do
		local claimed = profile.milestoneClaimedTiers[tr.id] or 0
		local tier = claimed + 1
		local statVal = DataService.getMilestoneStatValue(profile, tr.id)
		local firstDef = GameConfig.getMilestoneTierDef(tr.id, tier)
		local readyCount = 0
		local checkTier = tier
		while readyCount < 25 do
			local d = GameConfig.getMilestoneTierDef(tr.id, checkTier)
			if statVal >= d.target then
				readyCount += 1
				checkTier += 1
			else
				break
			end
		end
		unclaimedMilestoneCount += readyCount
		table.insert(milestones, {
			id = tr.id,
			title = tr.title,
			tier = tier,
			current = statVal,
			target = firstDef.target,
			readyCount = readyCount,
			rewardText = firstDef.rewardText,
		})
	end

	local mainClaimable = (if mainReady then 1 else 0) + profile.unclaimedQuestCount
	return {
		index = profile.questIndex,
		current = current,
		target = tmpl.target,
		label = tmpl.label,
		rewardText = tmpl.rewardText,
		ready = mainReady or profile.unclaimedQuestCount > 0 or unclaimedMilestoneCount > 0,
		unclaimedMainCount = mainClaimable,
		unclaimedMilestoneCount = unclaimedMilestoneCount,
		totalClaimable = mainClaimable + unclaimedMilestoneCount,
		stackUnlocked = stackUnlocked,
		unclaimedMainPreview = preview,
		milestones = milestones,
	}
end

function DataService.claimQuest(player: Player): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end

	local totalBundle: Types.RewardBundle = {}
	local totalCount = 0

	if profile.unclaimedQuestCount > 0 then
		local firstIdx = math.max(1, profile.questIndex - profile.unclaimedQuestCount)
		for idx = firstIdx, profile.questIndex - 1 do
			local qDef = GameConfig.getQuestTemplate(idx)
			accumulateBundle(totalBundle, qDef.reward)
			DataService.applyBundle(profile, qDef.reward)
			profile.passXp += 12
			totalCount += 1
		end
		profile.unclaimedQuestCount = 0
	end

	local curTmpl = GameConfig.getQuestTemplate(profile.questIndex)
	if profile.questProgress >= curTmpl.target then
		accumulateBundle(totalBundle, curTmpl.reward)
		DataService.applyBundle(profile, curTmpl.reward)
		profile.passXp += 12
		profile.questIndex += 1
		profile.questProgress = 0
		totalCount += 1
	end

	for _, tr in GameConfig.MILESTONE_TRACKS do
		local statVal = DataService.getMilestoneStatValue(profile, tr.id)
		local claimed = profile.milestoneClaimedTiers[tr.id] or 0
		local loopGuard = 0
		while loopGuard < 25 do
			local nextTier = claimed + 1
			local tierDef = GameConfig.getMilestoneTierDef(tr.id, nextTier)
			if statVal >= tierDef.target then
				claimed = nextTier
				profile.milestoneClaimedTiers[tr.id] = claimed
				accumulateBundle(totalBundle, tierDef.reward)
				DataService.applyBundle(profile, tierDef.reward)
				profile.passXp += 10
				totalCount += 1
				loopGuard += 1
			else
				break
			end
		end
	end

	if totalCount == 0 then
		return false, "Aucune quête terminée à récolter."
	end

	DataService.updateLeaderstats(player, profile)
	local summary = formatBundleSummary(totalBundle)
	return true, `{totalCount} quête(s) récoltée(s) ! {summary}`
end

function DataService.claimMilestoneTrack(player: Player, trackId: string): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	local statVal = DataService.getMilestoneStatValue(profile, trackId)
	local claimed = profile.milestoneClaimedTiers[trackId] or 0
	local count = 0
	local totalBundle: Types.RewardBundle = {}
	while count < 25 do
		local nextTier = claimed + 1
		local tierDef = GameConfig.getMilestoneTierDef(trackId, nextTier)
		if statVal >= tierDef.target then
			claimed = nextTier
			profile.milestoneClaimedTiers[trackId] = claimed
			accumulateBundle(totalBundle, tierDef.reward)
			DataService.applyBundle(profile, tierDef.reward)
			profile.passXp += 10
			count += 1
		else
			break
		end
	end
	if count == 0 then
		return false, "Palier de quête non atteint."
	end
	DataService.updateLeaderstats(player, profile)
	return true, `{count} palier(s) récolté(s) ! {formatBundleSummary(totalBundle)}`
end

function DataService.updateLeaderstats(player: Player, profile: Types.PlayerProfile)
	local ls = player:FindFirstChild("leaderstats")
	if not ls then
		return
	end
	local stats = DataService.computeStats(profile)
	local actVal = ls:FindFirstChild("Acte")
	if actVal and actVal:IsA("StringValue") then
		actVal.Value = `{profile.act}-{profile.stage}`
	end
	local pwrVal = ls:FindFirstChild("Power")
	if pwrVal and pwrVal:IsA("IntValue") then
		pwrVal.Value = stats.power
	end
	local goldVal = ls:FindFirstChild("Gold")
	if goldVal and goldVal:IsA("IntValue") then
		goldVal.Value = profile.gold
	end
end

local function ensureLeaderstats(player: Player)
	if player:FindFirstChild("leaderstats") then
		return
	end
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	ls.Parent = player

	local actVal = Instance.new("StringValue")
	actVal.Name = "Acte"
	actVal.Value = "1-1"
	actVal.Parent = ls

	local pwrVal = Instance.new("IntValue")
	pwrVal.Name = "Power"
	pwrVal.Value = 0
	pwrVal.Parent = ls

	local goldVal = Instance.new("IntValue")
	goldVal.Name = "Gold"
	goldVal.Value = 0
	goldVal.Parent = ls
end

function DataService.loadProfile(player: Player): Types.PlayerProfile
	ensureLeaderstats(player)
	local loaded: any = nil
	if playerStore then
		local ok, res = pcall(function()
			return (playerStore :: DataStore):GetAsync(`p_{player.UserId}`)
		end)
		if ok then
			loaded = res
		else
			warn(`[DataService] Studio API access disabled or DataStore error; using in-memory profile: {res}`)
		end
	end

	local profile = reconcileProfile(loaded)
	profiles[player] = profile

	for key, gp in MonetizationConfig.GAMEPASSES do
		if gp.id > 0 then
			local okOwn, owns = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, gp.id)
			end)
			if okOwn and owns then
				DataService.grantPass(profile, key)
			end
		end
	end

	local now = os.time()
	local elapsed = math.clamp(now - profile.lastSeenUnix, 0, GameConfig.OFFLINE_CAP_SECONDS)
	if elapsed >= GameConfig.OFFLINE_MIN_SECONDS then
		local goldGain = math.floor((elapsed / 60) * (6 + profile.highestAct * 5 + profile.highestStage))
		local chargeGain = math.min(20, math.floor(elapsed / 300))
		if goldGain > 0 or chargeGain > 0 then
			pendingOfflineRewards[player] = {
				seconds = elapsed,
				gold = goldGain,
				lanternCharges = chargeGain,
			}
		end
	end
	profile.lastSeenUnix = now
	DataService.updateLeaderstats(player, profile)
	return profile
end

function DataService.saveProfile(player: Player)
	local profile = profiles[player]
	if not profile or not playerStore then
		return
	end
	profile.lastSeenUnix = os.time()
	pcall(function()
		(playerStore :: DataStore):SetAsync(`p_{player.UserId}`, profile)
	end)
end

function DataService.removeProfile(player: Player)
	DataService.saveProfile(player)
	profiles[player] = nil
	pendingOfflineRewards[player] = nil
	lastGachaPullsMap[player] = nil
	lastAutoSmeltMap[player] = nil
end

function DataService.updateWardrobe(player: Player, patch: any): (boolean, string)
	local profile = profiles[player]
	if not profile or typeof(patch) ~= "table" then
		return false, "Paramètres invalides."
	end
	local wd = profile.wardrobe
	if typeof(patch.bodyStyle) == "string" then
		if patch.bodyStyle == "Auto" or patch.bodyStyle == "Novice" or patch.bodyStyle == "Warrior" or patch.bodyStyle == "Archer" or patch.bodyStyle == "Mage" then
			wd.bodyStyle = patch.bodyStyle
		end
	end
	if patch.weaponTransmog ~= nil then
		wd.weaponTransmog = if typeof(patch.weaponTransmog) == "string" and patch.weaponTransmog ~= "" then patch.weaponTransmog else nil
	end
	if patch.helmetTransmog ~= nil then
		wd.helmetTransmog = if typeof(patch.helmetTransmog) == "string" and patch.helmetTransmog ~= "" then patch.helmetTransmog else nil
	end
	for _, flagKey in { "showHelmet", "showWings", "showMount", "showArtifact", "showAura" } do
		if typeof(patch[flagKey]) == "boolean" then
			(wd :: any)[flagKey] = patch[flagKey]
		end
	end
	return true, "Apparence mise à jour !"
end

function DataService.equipOrUnlockArtifact(player: Player, artifactId: string): (boolean, string)
	local profile = profiles[player]
	local def = GameConfig.getArtifactDef(artifactId)
	if not profile or not def then
		return false, "Artéfact introuvable."
	end
	if not profile.ownedArtifacts[artifactId] then
		if profile.gems < def.unlockCostGems then
			return false, `Il faut {def.unlockCostGems} 💎 pour débloquer {def.name} !`
		end
		profile.gems -= def.unlockCostGems
		profile.ownedArtifacts[artifactId] = { level = 1, xp = 0 }
		profile.equippedArtifact = artifactId
		DataService.updateLeaderstats(player, profile)
		return true, `Artéfact débloqué : {def.name} !`
	end
	profile.equippedArtifact = artifactId
	DataService.updateLeaderstats(player, profile)
	return true, `Artéfact équipé : {def.name}`
end

function DataService.upgradeArtifact(player: Player, artifactId: string, bulk: boolean): (boolean, string)
	local profile = profiles[player]
	local def = GameConfig.getArtifactDef(artifactId)
	if not profile or not def then
		return false, "Artéfact introuvable."
	end
	local prog = profile.ownedArtifacts[artifactId]
	if not prog then
		return false, "Débloquez d'abord cet artéfact."
	end
	local gained = 0
	local maxIter = if bulk then 50 else 1
	for _ = 1, maxIter do
		local cost = GameConfig.getArtifactHammerCost(prog.level)
		if profile.hammers < cost then
			break
		end
		profile.hammers -= cost
		prog.level += 1
		gained += 1
	end
	if gained == 0 then
		local need = GameConfig.getArtifactHammerCost(prog.level)
		return false, `Pas assez de Marteaux ({profile.hammers}/{need}) !`
	end
	DataService.updateLeaderstats(player, profile)
	return true, `{def.name} → Niv.{prog.level} (+{gained}) !`
end

local function findRuneIndex(bag: { Types.RuneItem }, uid: string): number?
	for i, r in bag do
		if r.uid == uid then
			return i
		end
	end
	return nil
end

function DataService.forgeEnchantRune(player: Player, forcedSlot: number?, useGems: boolean?): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	local enc = profile.enchant
	if #enc.bag >= EnchantConfig.MAX_BAG then
		return false, `Sac à Runes plein ({EnchantConfig.MAX_BAG}/{EnchantConfig.MAX_BAG}) — recyclez d'abord !`
	end
	if not useGems and enc.sealStones >= 1 then
		enc.sealStones -= 1
	elseif profile.gems >= 40 then
		profile.gems -= 40
	else
		return false, "Besoin d'1 Pierre de Sceau ou 40 💎 !"
	end
	local tierBonus = math.floor((profile.dungeonTiers.RelicTower or 1) / 3)
	local newRune = EnchantConfig.rollRune(enc.nextUid, forcedSlot, tierBonus)
	enc.nextUid += 1
	table.insert(enc.bag, 1, newRune)
	local rInfo = EnchantConfig.RARITIES[newRune.rarity]
	local sDef = EnchantConfig.getSetDef(newRune.setId)
	return true, `Rune forgée : {rInfo.label} (S{newRune.slot} · {sDef.shortTag}) !`
end

function DataService.equipEnchantRune(player: Player, runeUid: string): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	local enc = profile.enchant
	local idx = findRuneIndex(enc.bag, runeUid)
	if not idx then
		return false, "Rune introuvable."
	end
	local rune = enc.bag[idx]
	local slotKey = tostring(rune.slot)
	if enc.equipped[slotKey] == rune.uid then
		enc.equipped[slotKey] = nil :: any
		DataService.updateLeaderstats(player, profile)
		return true, `Rune retirée du Slot {rune.slot}.`
	end
	enc.equipped[slotKey] = rune.uid
	DataService.updateLeaderstats(player, profile)
	local meta = EnchantConfig.STAT_META[rune.mainKey]
	return true, `Rune S{rune.slot} équipée ({meta.label} {EnchantConfig.formatStatValue(rune.mainKey, rune.mainValue)}) !`
end

function DataService.upgradeEnchantRune(player: Player, runeUid: string): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	local enc = profile.enchant
	local idx = findRuneIndex(enc.bag, runeUid)
	if not idx then
		return false, "Rune introuvable."
	end
	local rune = enc.bag[idx]
	local rInfo = EnchantConfig.RARITIES[rune.rarity]
	if rune.level >= rInfo.maxLevel then
		return false, `Niveau max atteint (Lv.{rInfo.maxLevel}) !`
	end
	local cost = EnchantConfig.getUpgradeCost(rune.level)
	if enc.essence < cost then
		return false, `Essence insuffisante ({enc.essence}/{cost}) !`
	end
	enc.essence -= cost
	rune.level += 1
	rune.mainValue = EnchantConfig.getMainValueAtLevel(rune.mainKey, rune.rarity, rune.level)
	if rune.level % 5 == 0 and #rune.subs > 0 then
		local sub = rune.subs[math.random(1, #rune.subs)]
		local subMeta = EnchantConfig.STAT_META[sub.key]
		local bump = subMeta.baseSub * 0.45 * rInfo.mult
		sub.value = if subMeta.isPct then (math.floor((sub.value + bump) * 100 + 0.5) / 100) else math.floor(sub.value + bump + 0.5)
	end
	DataService.updateLeaderstats(player, profile)
	return true, `Rune S{rune.slot} → Lv.{rune.level} !`
end

function DataService.toggleLockEnchantRune(player: Player, runeUid: string): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	local idx = findRuneIndex(profile.enchant.bag, runeUid)
	if not idx then
		return false, "Rune introuvable."
	end
	local rune = profile.enchant.bag[idx]
	rune.locked = not (rune.locked == true)
	return true, if rune.locked then "Rune verrouillée." else "Rune déverrouillée."
end

function DataService.dismantleEnchantRune(player: Player, runeUid: string): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	local enc = profile.enchant
	local idx = findRuneIndex(enc.bag, runeUid)
	if not idx then
		return false, "Rune introuvable."
	end
	local rune = enc.bag[idx]
	if enc.equipped[tostring(rune.slot)] == rune.uid then
		return false, "Retirez d'abord la rune équipée."
	end
	if rune.locked then
		return false, "Déverrouillez la rune avant de la recycler."
	end
	local gain = EnchantConfig.getDismantleEssence(rune)
	table.remove(enc.bag, idx)
	enc.essence += gain
	return true, `Rune recyclée (+{gain} Essence) !`
end

function DataService.dismantleLowRunes(player: Player): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	local enc = profile.enchant
	local count = 0
	local gained = 0
	for i = #enc.bag, 1, -1 do
		local r = enc.bag[i]
		local isEq = enc.equipped[tostring(r.slot)] == r.uid
		if r.rarity == "Green" and not isEq and not r.locked then
			gained += EnchantConfig.getDismantleEssence(r)
			count += 1
			table.remove(enc.bag, i)
		end
	end
	if count == 0 then
		return false, "Aucune rune Verdoyante libre à recycler."
	end
	enc.essence += gained
	return true, `{count} rune(s) recyclée(s) (+{gained} Essence) !`
end

function DataService.switchPreset(player: Player, presetIdx: number): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	local target = math.clamp(math.floor(presetIdx), 1, 3)
	if target == profile.activePreset then
		return true, `Déjà sur {profile.presets[target].name}.`
	end
	-- Save current loadout into old preset
	local curPreset = profile.presets[profile.activePreset]
	if curPreset then
		curPreset.pets = table.clone(profile.equippedPets)
		curPreset.skills = table.clone(profile.equippedSkills)
	end
	-- Load target preset
	profile.activePreset = target
	local nextPreset = profile.presets[target]
	local maxPets = GameConfig.getUnlockedPetSlots(DataService.hasPass(profile, "PetSlot3"), profile.act, profile.stage)
	local cleanPets: { string } = {}
	for _, pid in nextPreset.pets do
		if profile.ownedPets[pid] and not table.find(cleanPets, pid) and #cleanPets < maxPets then
			table.insert(cleanPets, pid)
		end
	end
	if #cleanPets > 0 then
		profile.equippedPets = cleanPets
	end
	local maxSkills = GameConfig.getUnlockedSkillSlots(profile.act, profile.stage)
	local cleanSkills: { string } = {}
	for _, sid in nextPreset.skills do
		if profile.ownedSkills[sid] and not table.find(cleanSkills, sid) and #cleanSkills < maxSkills then
			table.insert(cleanSkills, sid)
		end
	end
	if #cleanSkills > 0 then
		profile.equippedSkills = cleanSkills
	end
	DataService.updateLeaderstats(player, profile)
	return true, `Préréglage activé : {nextPreset.name}`
end

function DataService.renamePreset(player: Player, presetIdx: number, newName: string): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	local target = math.clamp(math.floor(presetIdx), 1, 3)
	local clean = string.gsub(newName, "^%s*(.-)%s*$", "%1")
	if #clean == 0 then
		return false, "Nom de Set invalide."
	end
	if #clean > 18 then
		clean = string.sub(clean, 1, 18)
	end
	if profile.presets[target] then
		profile.presets[target].name = clean
	end
	return true, `Set {target} renommé : {clean} !`
end

function DataService.equipBestPets(player: Player): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	local owned: { { id: string, score: number } } = {}
	for pid, entry in profile.ownedPets do
		local def = GameConfig.getPetDef(pid)
		if def then
			local rOrder = GameConfig.RARITIES[def.rarity].order
			local score = rOrder * 10000 + def.powerRank * 500 + entry.level * 20
			table.insert(owned, { id = pid, score = score })
		end
	end
	table.sort(owned, function(a, b)
		return a.score > b.score
	end)
	local maxSlots = GameConfig.getUnlockedPetSlots(DataService.hasPass(profile, "PetSlot3"), profile.act, profile.stage)
	local best: { string } = {}
	for i = 1, math.min(maxSlots, #owned) do
		table.insert(best, owned[i].id)
	end
	if #best > 0 then
		profile.equippedPets = best
		if profile.presets[profile.activePreset] then
			profile.presets[profile.activePreset].pets = table.clone(best)
		end
	end
	DataService.updateLeaderstats(player, profile)
	return true, `Meilleurs Acolytes équipés ({#best}/{maxSlots}) !`
end

function DataService.equipBestSkills(player: Player): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	local owned: { { id: string, score: number } } = {}
	for sid, entry in profile.ownedSkills do
		local def = GameConfig.getSkillDef(sid)
		if def then
			local rOrder = GameConfig.RARITIES[def.rarity].order
			local score = rOrder * 10000 + entry.level * 50 + def.basePower * 10
			table.insert(owned, { id = sid, score = score })
		end
	end
	table.sort(owned, function(a, b)
		return a.score > b.score
	end)
	local maxSlots = GameConfig.getUnlockedSkillSlots(profile.act, profile.stage)
	local best: { string } = {}
	for i = 1, math.min(maxSlots, #owned) do
		table.insert(best, owned[i].id)
	end
	if #best > 0 then
		profile.equippedSkills = best
		if profile.presets[profile.activePreset] then
			profile.presets[profile.activePreset].skills = table.clone(best)
		end
	end
	DataService.updateLeaderstats(player, profile)
	return true, `Meilleurs Sorts équipés ({#best}/{maxSlots}) !`
end

local function grantSocialRewards(profile: Types.PlayerProfile, rew: { gems: number?, gold: number?, lanternCharges: number?, petTickets: number?, skillTickets: number?, hammers: number?, sealStones: number?, essence: number? })
	profile.gems += rew.gems or 0
	profile.gold += rew.gold or 0
	profile.lanternCharges += rew.lanternCharges or 0
	profile.petTickets += rew.petTickets or 0
	profile.skillTickets += rew.skillTickets or 0
	profile.hammers += rew.hammers or 0
	profile.enchant.sealStones += rew.sealStones or 0
	profile.enchant.essence += rew.essence or 0
end

function DataService.claimMail(player: Player, mailId: string): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	for _, m in profile.social.mails do
		if m.id == mailId then
			if m.claimed then
				return false, "Courrier déjà réclamé."
			end
			m.claimed = true
			grantSocialRewards(profile, m)
			DataService.updateLeaderstats(player, profile)
			return true, `Courrier réclamé : {m.title} !`
		end
	end
	return false, "Courrier introuvable."
end

function DataService.claimAllMails(player: Player): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	local count = 0
	for _, m in profile.social.mails do
		if not m.claimed then
			m.claimed = true
			grantSocialRewards(profile, m)
			count += 1
		end
	end
	if count == 0 then
		return false, "Aucun courrier en attente."
	end
	DataService.updateLeaderstats(player, profile)
	return true, `{count} courrier(s) réclamé(s) !`
end

function DataService.claimLoginDay(player: Player): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	local sc = profile.social
	local today = DrawerConfig.getTodayKey()
	if sc.loginDaysClaimed >= 7 then
		return false, "Bonus Connexion 7 Jours déjà terminé !"
	end
	if sc.lastLoginClaimDay == today then
		return false, "Récompense du jour déjà récupérée — revenez demain !"
	end
	local nextDay = sc.loginDaysClaimed + 1
	local def = DrawerConfig.LOGIN_7_REWARDS[nextDay]
	if not def then
		return false, "Jour invalide."
	end
	sc.loginDaysClaimed = nextDay
	sc.lastLoginClaimDay = today
	grantSocialRewards(profile, def)
	DataService.updateLeaderstats(player, profile)
	return true, `Connexion Jour {nextDay} : {def.summary} !`
end

function DataService.spinFortuneWheel(player: Player, useGems: boolean?): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	local sc = profile.social
	local today = DrawerConfig.getTodayKey()
	if sc.wheelDay ~= today then
		sc.wheelDay = today
		sc.wheelSpinsUsed = 0
	end
	local freeLeft = DrawerConfig.FREE_SPINS_PER_DAY - sc.wheelSpinsUsed
	if freeLeft > 0 and not useGems then
		sc.wheelSpinsUsed += 1
	elseif profile.gems >= DrawerConfig.GEM_SPIN_COST then
		profile.gems -= DrawerConfig.GEM_SPIN_COST
	else
		return false, `Plus de tour gratuit — besoin de {DrawerConfig.GEM_SPIN_COST} 💎 !`
	end
	local prize = DrawerConfig.rollWheelPrize()
	sc.lastWheelPrizeIdx = prize.idx
	grantSocialRewards(profile, prize)
	DataService.updateLeaderstats(player, profile)
	return true, `Roue de la Fortune : {prize.label} !`
end

function DataService.getProfile(player: Player): Types.PlayerProfile?
	return profiles[player]
end

function DataService.consumeOfflineReward(player: Player): (boolean, string)
	local reward = pendingOfflineRewards[player]
	local profile = profiles[player]
	if not reward or not profile then
		return false, "Aucune récompense AFK disponible."
	end
	profile.gold += reward.gold
	profile.lanternCharges += reward.lanternCharges
	pendingOfflineRewards[player] = nil
	DataService.updateLeaderstats(player, profile)
	return true, `Butin AFK: +{reward.gold} Or & +{reward.lanternCharges} Charges!`
end

function DataService.syncDailyGacha(profile: Types.PlayerProfile)
	local today = math.floor(os.time() / 86400)
	if (profile.freeGachaDay or 0) ~= today then
		profile.freeGachaDay = today
		profile.freeGachaPetUsed = 0
		profile.freeGachaSkillUsed = 0
	end
end

function DataService.buildSnapshot(player: Player): Types.ClientStateSnapshot?
	local profile = profiles[player]
	if not profile then
		return nil
	end
	DataService.syncDailyGacha(profile)
	if profile.voyage then
		local curWk = VoyageConfig.getCurrentWeekKey()
		if profile.voyage.weekKey ~= curWk then
			profile.voyage.weekKey = curWk
			profile.voyage.invested = 0
			profile.voyage.claimedMilestones = {}
		end
	end
	local stats, setBonus = DataService.computeStats(profile)
	local combat: Types.CombatSnapshot
	if combatSnapshotGetter then
		combat = combatSnapshotGetter(player)
	else
		local cfg = GameConfig.getActStageConfig(profile.act, profile.stage, profile.wave)
		combat = {
			act = profile.act,
			stage = profile.stage,
			wave = profile.wave,
			difficultyLabel = cfg.difficultyLabel,
			actName = cfg.actName,
			biomeIndex = cfg.biome.index,
			mode = "Story",
			isBoss = cfg.isBoss,
			bossWaiting = false,
			enemyName = cfg.enemyName,
			enemyTaunt = cfg.enemyTaunt,
			enemyColorHex = cfg.enemyColorHex,
			enemyHp = cfg.enemyHp,
			enemyMaxHp = cfg.enemyHp,
			heroHp = stats.maxHp,
			heroMaxHp = stats.maxHp,
			heroShield = 0,
			skillCooldowns = {},
		}
	end

	local pulls = lastGachaPullsMap[player]
	lastGachaPullsMap[player] = nil

	local autoSmelt = lastAutoSmeltMap[player]
	lastAutoSmeltMap[player] = nil

	local lDef = GameConfig.LANTERN_LEVELS[math.clamp(profile.lanternLevel, 1, GameConfig.MAX_LANTERN_LEVEL)]
	local featured = GameConfig.getFeaturedBannerInfo()

	return {
		profile = profile,
		stats = stats,
		setBonus = setBonus,
		quest = DataService.getQuestProgress(profile),
		combat = combat,
		xpNeeded = DataService.getPlayerXpNeeded(profile.level),
		lanternStep = profile.lanternStep,
		lanternStepsRequired = lDef.stepsRequired,
		lanternStepForges = profile.lanternStepForges,
		lanternForgesPerStep = lDef.forgesPerStep,
		lanternGoldPerStep = lDef.goldPerStep,
		unlockedPetSlots = GameConfig.getUnlockedPetSlots(DataService.hasPass(profile, "PetSlot3"), profile.act, profile.stage),
		unlockedSkillSlots = GameConfig.getUnlockedSkillSlots(profile.act, profile.stage),
		featuredBannerId = featured.bannerId,
		featuredPetId = featured.secretPetId,
		featuredSecondsLeft = featured.secondsLeft,
		offlineReward = pendingOfflineRewards[player],
		lastGachaPulls = pulls,
		lastAutoSmelt = autoSmelt,
		ownedPetsBonusPct = GameConfig.computeOwnedCollectionBonusPct(profile.ownedPets, GameConfig.PETS),
		ownedSkillsBonusPct = GameConfig.computeOwnedCollectionBonusPct(profile.ownedSkills, GameConfig.SKILLS),
		freeGachaPetLeft = math.max(0, 3 - (profile.freeGachaPetUsed or 0)),
		freeGachaSkillLeft = math.max(0, 3 - (profile.freeGachaSkillUsed or 0)),
		worldBossSummary = if worldBossSummaryGetter then worldBossSummaryGetter() else nil,
	}
end

function DataService.unlockOrUpgradeRelic(player: Player, relicId: string): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	local def = RelicConfig.getRelicDef(relicId)
	if not def then
		return false, "Relique introuvable."
	end
	local r = profile.relics
	local curLv = r.owned[relicId]
	if curLv == nil then
		if r.shards < RelicConfig.UNLOCK_COST then
			return false, `Il faut {RelicConfig.UNLOCK_COST} Éclats de Relique !`
		end
		r.shards -= RelicConfig.UNLOCK_COST
		r.owned[relicId] = 1
		if not r.equipped[def.slot] then
			r.equipped[def.slot] = relicId
		end
		DataService.updateLeaderstats(player, profile)
		return true, `Relique débloquée : {def.name} !`
	end
	if curLv >= RelicConfig.MAX_LEVEL then
		return false, `{def.name} déjà au niveau max !`
	end
	local cost = RelicConfig.getUpgradeCost(curLv)
	if r.shards < cost then
		return false, `Il faut {cost} Éclats !`
	end
	r.shards -= cost
	r.owned[relicId] = curLv + 1
	DataService.updateLeaderstats(player, profile)
	return true, `{def.name} améliorée au Niv.{curLv + 1} !`
end

function DataService.equipRelic(player: Player, relicId: string): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	local def = RelicConfig.getRelicDef(relicId)
	if not def or not profile.relics.owned[relicId] then
		return false, "Débloquez d'abord cette relique !"
	end
	profile.relics.equipped[def.slot] = relicId
	DataService.updateLeaderstats(player, profile)
	return true, `{def.name} équipée !`
end

function DataService.buyRelicShards(player: Player): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	if profile.gems < RelicConfig.SHARD_PACK_GEMS then
		return false, `Il faut {RelicConfig.SHARD_PACK_GEMS} 💎 !`
	end
	profile.gems -= RelicConfig.SHARD_PACK_GEMS
	profile.relics.shards += RelicConfig.SHARD_PACK_AMOUNT
	DataService.updateLeaderstats(player, profile)
	return true, `+{RelicConfig.SHARD_PACK_AMOUNT} Éclats de Relique !`
end

function DataService.claimDailyGift(player: Player): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	local today = math.floor(os.time() / 86400)
	if (profile.lastDailyGiftDay or 0) == today then
		return false, "Cadeau quotidien déjà réclamé aujourd'hui !"
	end
	profile.lastDailyGiftDay = today
	local nextDay = ((profile.dailyGiftStreak or 0) % 7) + 1
	profile.dailyGiftStreak = nextDay
	local giftDef = MonetizationConfig.WEEKLY_DAILY_GIFTS[nextDay] or MonetizationConfig.WEEKLY_DAILY_GIFTS[1]
	DataService.applyBundle(profile, giftDef.rewards)
	local vipBonus = if DataService.hasPass(profile, "Vip") then 100 else 0
	if vipBonus > 0 then
		profile.gems += vipBonus
	end
	DataService.updateLeaderstats(player, profile)
	local totalGems = (giftDef.rewards.gems or 0) + vipBonus
	return true, `Cadeau {giftDef.title} : +{totalGems} Diam. réclamés !`
end

function DataService.claimForeverPackFree(player: Player): (boolean, string)
	local profile = profiles[player]
	if not profile then
		return false, "Profil introuvable."
	end
	local curStep = profile.foreverPackStep or 0
	local nextStep = curStep + 1
	if nextStep > MonetizationConfig.FOREVER_PACK_MAX_STEP then
		return false, "Défilé Infini terminé (100/100) !"
	end
	local stepDef = MonetizationConfig.FOREVER_PACK_STEPS[nextStep]
	if not stepDef then
		return false, "Palier introuvable."
	end
	local unlockedUpTo = profile.foreverPackUnlockedUpTo or 0
	if not stepDef.isFree and nextStep > unlockedUpTo then
		return false, "Débloque ce palier avec le pack x3 !"
	end
	profile.foreverPackStep = nextStep
	DataService.applyBundle(profile, stepDef.rewards)
	DataService.updateLeaderstats(player, profile)
	DataService.saveProfile(player)
	return true, `Défilé #{nextStep} : {stepDef.title} réclamé !`
end

function DataService.voyageClaimDaily(player: Player): (boolean, string)
	local profile = profiles[player]
	if not profile or not profile.voyage then
		return false, "Profil introuvable."
	end
	local today = VoyageConfig.getUtcDayKey()
	if profile.voyage.lastDailyDay == today then
		return false, "Don du Grand Voyage déjà reçu aujourd'hui !"
	end
	profile.voyage.lastDailyDay = today
	profile.voyage.coords += 2
	DataService.updateLeaderstats(player, profile)
	return true, "+2 Coordonnées de Voyage Lointain !"
end

function DataService.voyageInvest(player: Player): (boolean, string)
	local profile = profiles[player]
	if not profile or not profile.voyage then
		return false, "Profil introuvable."
	end
	local v = profile.voyage
	if v.coords < 1 then
		return false, "Plus de Coordonnées ! Récupérez le Don du Grand Voyage."
	end
	v.coords -= 1
	v.invested += 1
	local roll = VoyageConfig.rollInvestReward()
	if roll.kind == "Gems" then
		profile.gems += roll.amount
	elseif roll.kind == "Charges" then
		profile.lanternCharges += roll.amount
	elseif roll.kind == "Fruits" and profile.manor then
		profile.manor.fruits += roll.amount
	elseif roll.kind == "Shards" and profile.relics then
		profile.relics.shards += roll.amount
	elseif roll.kind == "PetTickets" then
		profile.petTickets += roll.amount
	end
	local msg = `Voyage Lointain : {roll.label} (Investi : {v.invested})`
	v.lastReward = roll.label
	DataService.updateLeaderstats(player, profile)
	return true, msg
end

function DataService.voyageClaimMilestone(player: Player, idx: number): (boolean, string)
	local profile = profiles[player]
	if not profile or not profile.voyage then
		return false, "Profil introuvable."
	end
	local v = profile.voyage
	local def = VoyageConfig.MILESTONES[idx]
	if not def then
		return false, "Palier invalide."
	end
	local key = tostring(idx)
	if v.claimedMilestones[key] then
		return false, "Récompense déjà réclamée !"
	end
	if v.invested < def.count then
		return false, `Investissez {def.count} Coordonnées pour ce palier !`
	end
	v.claimedMilestones[key] = true
	if def.kind == "Gems" then
		profile.gems += def.amount
	elseif def.kind == "Charges" then
		profile.lanternCharges += def.amount
	elseif def.kind == "PetTickets" then
		profile.petTickets += def.amount
	elseif def.kind == "Mount" then
		profile.gems += 500
		profile.lanternCharges += 20
		profile.ownedMountSkins.mount_celestial_stag = true
		if not profile.equippedMountSkin or profile.equippedMountSkin == "mount_cloud" then
			profile.equippedMountSkin = "mount_celestial_stag"
		end
	end
	DataService.updateLeaderstats(player, profile)
	return true, `Récompense Voyage : {def.label} !`
end

function DataService.awakenBreakSeal(player: Player): (boolean, string)
	local profile = profiles[player]
	if not profile or not profile.awakening then
		return false, "Profil introuvable."
	end
	local aw = profile.awakening
	if aw.sealsBroken >= AwakeningFeatherConfig.MAX_SEALS then
		return false, "Éveil Complet déjà atteint !"
	end
	local nextIdx = aw.sealsBroken + 1
	local seal = AwakeningFeatherConfig.SEALS[nextIdx]
	if not seal then
		return false, "Sceau introuvable."
	end
	if profile.level < seal.reqLevel then
		return false, `Niveau {seal.reqLevel} requis pour {seal.name} !`
	end
	if aw.crystals < seal.crystalCost then
		return false, `Il faut {seal.crystalCost} Cristal d'Éveil !`
	end
	if profile.gold < seal.goldCost then
		return false, `Il faut {seal.goldCost} Or pour briser {seal.name} !`
	end
	aw.crystals -= seal.crystalCost
	profile.gold -= seal.goldCost
	aw.sealsBroken = nextIdx
	if aw.sealsBroken >= AwakeningFeatherConfig.MAX_SEALS then
		aw.awakened = true
	end
	DataService.updateLeaderstats(player, profile)
	if aw.awakened then
		return true, `ÉVEIL SUPRÊME DÉBLOQUÉ ! (+20% ATK/PV & +25% Sorts/Pets)`
	end
	return true, `{seal.name} brisé ({nextIdx}/6) !`
end

function DataService.awakenBuyCrystal(player: Player): (boolean, string)
	local profile = profiles[player]
	if not profile or not profile.awakening then
		return false, "Profil introuvable."
	end
	local cost = AwakeningFeatherConfig.CRYSTAL_GEM_COST
	if profile.gems < cost then
		return false, `Il faut {cost} Gemmes pour 1 Cristal d'Éveil !`
	end
	profile.gems -= cost
	profile.awakening.crystals += 1
	DataService.updateLeaderstats(player, profile)
	return true, "+1 Cristal d'Éveil obtenu !"
end

function DataService.awakenConvertCrystal(player: Player): (boolean, string)
	local profile = profiles[player]
	if not profile or not profile.awakening then
		return false, "Profil introuvable."
	end
	local req = AwakeningFeatherConfig.SCROLLS_PER_CRYSTAL
	if profile.awakening.scrolls < req then
		return false, `Il faut {req} Parchemins d'Éveil ({profile.awakening.scrolls}/{req}) !`
	end
	profile.awakening.scrolls -= req
	profile.awakening.crystals += 1
	DataService.updateLeaderstats(player, profile)
	return true, "20 Parchemins convertis en +1 Cristal d'Éveil !"
end

function DataService.featherUpgradeNode(player: Player, nodeId: string): (boolean, string)
	local profile = profiles[player]
	if not profile or not profile.feathers then
		return false, "Profil introuvable."
	end
	local def = AwakeningFeatherConfig.getNodeDef(nodeId)
	if not def then
		return false, "Noeud de plume introuvable."
	end
	local f = profile.feathers
	if def.reqNodeId then
		local reqLv = f.nodes[def.reqNodeId] or 0
		if reqLv < 1 then
			local reqDef = AwakeningFeatherConfig.getNodeDef(def.reqNodeId)
			local reqName = if reqDef then reqDef.name else def.reqNodeId
			return false, `Débloque d'abord {reqName} !`
		end
	end
	local curLv = f.nodes[nodeId] or 0
	if curLv >= def.maxLevel then
		return false, `{def.name} est déjà au niveau max ({def.maxLevel}) !`
	end
	local cost = AwakeningFeatherConfig.getNodeCost(nodeId, curLv)
	local have = if def.color == "blue" then f.blue elseif def.color == "red" then f.red else f.green
	if have < cost then
		local colorName = if def.color == "blue" then "Plumes Bleues" elseif def.color == "red" then "Plumes Rouges" else "Plumes Vertes"
		return false, `Il faut {cost} {colorName} ({have}/{cost}) !`
	end
	if def.color == "blue" then
		f.blue -= cost
	elseif def.color == "red" then
		f.red -= cost
	else
		f.green -= cost
	end
	f.nodes[nodeId] = curLv + 1
	DataService.updateLeaderstats(player, profile)
	return true, `{def.name} Niv.{curLv + 1}/{def.maxLevel} !`
end

function DataService.featherBuyPack(player: Player): (boolean, string)
	local profile = profiles[player]
	if not profile or not profile.feathers then
		return false, "Profil introuvable."
	end
	local cost = AwakeningFeatherConfig.FEATHER_PACK_GEMS
	local qty = AwakeningFeatherConfig.FEATHER_PACK_QTY
	if profile.gems < cost then
		return false, `Il faut {cost} Gemmes pour le Pack de Plumes !`
	end
	profile.gems -= cost
	profile.feathers.blue += qty
	profile.feathers.red += qty
	profile.feathers.green += qty
	DataService.updateLeaderstats(player, profile)
	return true, `+{qty} Plumes Bleues, Rouges & Vertes !`
end

local function grantLuckySlotReward(profile: Types.PlayerProfile, slot: LuckyEventConfig.LuckySlotDef)
	if slot.kind == "CelestialFan" then
		profile.gems += 350
		if profile.awakening then
			profile.awakening.crystals += 1
		end
	elseif slot.kind == "AwakenScrolls" then
		if profile.awakening then
			profile.awakening.scrolls += slot.amount
		end
	elseif slot.kind == "Fruits" then
		profile.manor.fruits += slot.amount
	elseif slot.kind == "Keys" then
		for _, dId in { "GoldMine", "LanternRuins", "PetSanctum", "RelicTower", "AbyssGate" } do
			profile.keys[dId] = (profile.keys[dId] or 0) + slot.amount
		end
	elseif slot.kind == "SkillTickets" then
		profile.skillTickets += slot.amount
	elseif slot.kind == "PetTickets" then
		profile.petTickets += slot.amount
	elseif slot.kind == "Hammers" then
		profile.hammers += slot.amount
	elseif slot.kind == "Ores" then
		profile.manor.ores += slot.amount
	elseif slot.kind == "Bombs" then
		profile.manor.bombs += slot.amount
	elseif slot.kind == "Pickaxes" then
		profile.manor.pickaxes += slot.amount
	elseif slot.kind == "Charges" then
		profile.lanternCharges += slot.amount
	elseif slot.kind == "Gold" then
		profile.gold += slot.amount
	end
end

function DataService.luckySpin(player: Player, count: number): (boolean, string)
	local profile = profiles[player]
	if not profile or not profile.luckyEvent then
		return false, "Profil introuvable."
	end
	local spins = if count == 10 then 10 else 1
	local le = profile.luckyEvent
	if le.tokens < spins then
		return false, `Il faut {spins} Jeton(s) Chanceux !`
	end
	le.tokens -= spins
	local lastSlot: LuckyEventConfig.LuckySlotDef? = nil
	local wonRareLabel: string? = nil
	for _ = 1, spins do
		local slot = LuckyEventConfig.rollSlot(le.limitedCounts, le.pityCount)
		lastSlot = slot
		le.totalSpins += 1
		if slot.limit then
			local k = tostring(slot.idx)
			le.limitedCounts[k] = (le.limitedCounts[k] or 0) + 1
			le.pityCount = 0
			wonRareLabel = slot.label
		else
			le.pityCount += 1
		end
		grantLuckySlotReward(profile, slot)
	end
	if lastSlot then
		le.lastSlotIdx = lastSlot.idx
		le.lastPrizeText = wonRareLabel or lastSlot.label
	end
	DataService.updateLeaderstats(player, profile)
	return true, if spins == 10
		then `10 Tirages Chanceux ! Dernier lot : {le.lastPrizeText or "Butin"}`
		else `Tirage Chanceux : {le.lastPrizeText or "Butin"} !`
end

function DataService.luckyClaimMilestone(player: Player, idx: number): (boolean, string)
	local profile = profiles[player]
	if not profile or not profile.luckyEvent then
		return false, "Profil introuvable."
	end
	local def = LuckyEventConfig.MILESTONES[idx]
	if not def then
		return false, "Palier invalide."
	end
	local le = profile.luckyEvent
	local key = tostring(idx)
	if le.claimedMilestones[key] then
		return false, "Récompense déjà reçue !"
	end
	if le.totalSpins < def.spinsRequired then
		return false, `{def.spinsRequired} tirages requis ({le.totalSpins}/{def.spinsRequired}) !`
	end
	le.claimedMilestones[key] = true
	if def.kind == "Gems" then
		profile.gems += def.amount
	elseif def.kind == "Fruits" then
		profile.manor.fruits += def.amount
	elseif def.kind == "Hammers" then
		profile.hammers += def.amount
	end
	DataService.updateLeaderstats(player, profile)
	return true, `Coffre Chanceux : {def.label} !`
end

function DataService.luckyClaimQuest(player: Player, questId: string): (boolean, string)
	local profile = profiles[player]
	if not profile or not profile.luckyEvent then
		return false, "Profil introuvable."
	end
	local le = profile.luckyEvent
	if le.claimedQuests[questId] then
		return false, "Quête de célébration déjà réclamée !"
	end
	local qDef: LuckyEventConfig.CelebrationQuestDef? = nil
	for _, q in LuckyEventConfig.QUESTS do
		if q.id == questId then
			qDef = q
			break
		end
	end
	if not qDef then
		return false, "Quête introuvable."
	end
	local progress = if qDef.trackKey == "login"
		then 1
		elseif qDef.trackKey == "forges" then profile.statsTracker.forges
		elseif qDef.trackKey == "skillPulls" then profile.statsTracker.skillPulls
		elseif qDef.trackKey == "petPulls" then profile.statsTracker.petPulls
		elseif qDef.trackKey == "kills" then profile.statsTracker.kills
		else profile.statsTracker.dungeonClears
	if progress < qDef.target then
		return false, `Progression : {progress}/{qDef.target}`
	end
	le.claimedQuests[questId] = true
	le.tokens += qDef.tokens
	profile.gems += qDef.gems
	DataService.updateLeaderstats(player, profile)
	return true, `Célébration : +{qDef.tokens} Jetons & +{qDef.gems} 💎 !`
end

function DataService.luckyBuyTokens(player: Player): (boolean, string)
	local profile = profiles[player]
	if not profile or not profile.luckyEvent then
		return false, "Profil introuvable."
	end
	local cost = LuckyEventConfig.TOKEN_PACK_GEMS
	local qty = LuckyEventConfig.TOKEN_PACK_QTY
	if profile.gems < cost then
		return false, `Il faut {cost} Gemmes pour {qty} Jetons !`
	end
	profile.gems -= cost
	profile.luckyEvent.tokens += qty
	DataService.updateLeaderstats(player, profile)
	return true, `+{qty} Jetons Chanceux !`
end

return DataService
