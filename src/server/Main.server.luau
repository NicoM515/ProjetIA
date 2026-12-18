--!strict
-- Main Server entry point: wires Data, Combat, Forge, Gacha, Dungeons, Monetization, Skins & ActionRemote

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local Remotes = require(Shared:WaitForChild("Remotes") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)

local DataService = require(script.Parent.DataService)
local ArenaRaidService = require(script.Parent.ArenaRaidService)
local ClanService = require(script.Parent.ClanService)
local CombatService = require(script.Parent.CombatService)
local DungeonService = require(script.Parent.DungeonService)
local ForgeService = require(script.Parent.ForgeService)
local GachaService = require(script.Parent.GachaService)
local ManorService = require(script.Parent.ManorService)
local MonetizationService = require(script.Parent.MonetizationService)
local WorldBossService = require(script.Parent.WorldBossService)

local remoteRefs = Remotes.get()
local ActionRemote = remoteRefs.ActionRemote
local StateRemote = remoteRefs.StateRemote

local function pushFullState(player: Player, toast: string?)
	local profile = DataService.getProfile(player)
	if profile then
		ManorService.tickPickaxeRegen(profile)
		ManorService.checkFarmSocialReset(profile)
		ArenaRaidService.checkDailyReset(profile)
		ClanService.checkDailyReset(profile)
		local pwr = DataService.computeStats(profile).power
		WorldBossService.recordPlayerPresence(player, profile, pwr)
		ArenaRaidService.syncPlayerToLadder(player, profile, pwr, false)
		ArenaRaidService.ensureOpponents(profile, pwr, player)
	end
	local snap = DataService.buildSnapshot(player)
	if snap then
		StateRemote:FireClient(player, "FullState", snap, toast)
	end
end

DataService.setSyncHandler(pushFullState)
DataService.setCombatSnapshotGetter(function(player: Player)
	return CombatService.getSnapshot(player)
end)
DataService.setWorldBossSummaryProvider(WorldBossService.getServerSummary)

CombatService.setTickCallback(function(player: Player, combatSnap: Types.CombatSnapshot)
	StateRemote:FireClient(player, "CombatTick", combatSnap)
end)

CombatService.setChallengeResolvers({
	resolveArena = ArenaRaidService.resolveArenaFight,
	resolveRaid = ArenaRaidService.resolveRaidFight,
	resolveClanBoss = ClanService.resolveClanBossFight,
	resolveWorldBoss = WorldBossService.resolveWorldBossFight,
})
CombatService.setChallengeStarters({
	enterDungeon = DungeonService.enterDungeon,
	fightArena = ArenaRaidService.fightArena,
	randomFightArena = ArenaRaidService.randomFightArena,
	challengeRaid = ArenaRaidService.challengeRaid,
	attackClanBoss = ClanService.attackClanBoss,
	challengeWorldBoss = WorldBossService.challengeWorldBoss,
})

DungeonService.setCombatStarter(CombatService.startDungeon)
DungeonService.setGearGranter(ForgeService.grantDungeonRelicDrop)
ArenaRaidService.setArenaCombatStarter(CombatService.startArena)
ArenaRaidService.setRaidCombatStarter(CombatService.startRaid)
ClanService.setClanBossCombatStarter(CombatService.startClanBoss)
WorldBossService.setWorldBossCombatStarter(CombatService.startWorldBoss)

Players.PlayerAdded:Connect(function(player: Player)
	local profile = DataService.loadProfile(player)
	local pwr = DataService.computeStats(profile).power
	ArenaRaidService.syncPlayerToLadder(player, profile, pwr, true)
	CombatService.initPlayer(player)
	pushFullState(player)
end)

Players.PlayerRemoving:Connect(function(player: Player)
	ArenaRaidService.removePlayerFromLadder(player)
	CombatService.removePlayer(player)
	DataService.removeProfile(player)
end)

game:BindToClose(function()
	for _, player in Players:GetPlayers() do
		DataService.saveProfile(player)
	end
end)

for _, player in Players:GetPlayers() do
	if not DataService.getProfile(player) then
		DataService.loadProfile(player)
		CombatService.initPlayer(player)
		pushFullState(player)
	end
end

local function isFiniteInt(n: any): boolean
	return typeof(n) == "number" and n == n and math.abs(n) ~= math.huge and n == math.floor(n)
end

ActionRemote.OnServerEvent:Connect(function(player: Player, action: any, arg1: any, arg2: any)
	if typeof(action) ~= "string" then
		return
	end
	local profile = DataService.getProfile(player)
	if not profile then
		return
	end

	local toast: string? = nil

	if action == "RequestSync" then
		pushFullState(player)
		return
	elseif action == "Forge" then
		local _, msg = ForgeService.forgeOnce(player)
		toast = msg
	elseif action == "EquipPending" then
		local _, msg = ForgeService.equipPending(player)
		toast = msg
	elseif action == "SmeltPending" then
		local _, msg = ForgeService.smeltPending(player)
		toast = msg
	elseif action == "UpgradeLantern" then
		local _, msg = ForgeService.upgradeLantern(player)
		toast = msg
	elseif action == "ToggleAutoForge" then
		local _, msg = ForgeService.toggleAutoForge(player)
		toast = msg
	elseif action == "SetAutoSellOrder" and typeof(arg1) == "number" then
		local _, msg = ForgeService.setAutoSellOrder(player, arg1)
		toast = msg
	elseif action == "SetAutoForgeConfig" and typeof(arg1) == "table" then
		local _, msg = ForgeService.setAutoForgeConfig(player, arg1)
		toast = msg
	elseif action == "UpdateWardrobe" and typeof(arg1) == "table" then
		local _, msg = DataService.updateWardrobe(player, arg1)
		toast = msg
	elseif action == "EquipArtifact" and typeof(arg1) == "string" then
		local _, msg = DataService.equipOrUnlockArtifact(player, arg1)
		toast = msg
	elseif action == "UpgradeArtifact" and typeof(arg1) == "string" then
		local _, msg = DataService.upgradeArtifact(player, arg1, arg2 == true)
		toast = msg
	elseif action == "ForgeEnchantRune" then
		local forcedSlot = if typeof(arg1) == "number" then arg1 else nil
		local _, msg = DataService.forgeEnchantRune(player, forcedSlot, arg2 == true)
		toast = msg
	elseif action == "EquipEnchantRune" and typeof(arg1) == "string" then
		local _, msg = DataService.equipEnchantRune(player, arg1)
		toast = msg
	elseif action == "UpgradeEnchantRune" and typeof(arg1) == "string" then
		local _, msg = DataService.upgradeEnchantRune(player, arg1)
		toast = msg
	elseif action == "ToggleLockEnchantRune" and typeof(arg1) == "string" then
		local _, msg = DataService.toggleLockEnchantRune(player, arg1)
		toast = msg
	elseif action == "DismantleEnchantRune" and typeof(arg1) == "string" then
		local _, msg = DataService.dismantleEnchantRune(player, arg1)
		toast = msg
	elseif action == "DismantleLowRunes" then
		local _, msg = DataService.dismantleLowRunes(player)
		toast = msg
	elseif action == "SwitchPreset" and typeof(arg1) == "number" then
		local _, msg = DataService.switchPreset(player, arg1)
		toast = msg
	elseif action == "RenamePreset" and typeof(arg1) == "number" and typeof(arg2) == "string" then
		local _, msg = DataService.renamePreset(player, arg1, arg2)
		toast = msg
	elseif action == "ClaimMail" and typeof(arg1) == "string" then
		local _, msg = DataService.claimMail(player, arg1)
		toast = msg
	elseif action == "ClaimAllMails" then
		local _, msg = DataService.claimAllMails(player)
		toast = msg
	elseif action == "ClaimLoginDay" then
		local _, msg = DataService.claimLoginDay(player)
		toast = msg
	elseif action == "SpinFortuneWheel" then
		local _, msg = DataService.spinFortuneWheel(player, arg1 == true)
		toast = msg
	elseif action == "EquipBestPets" then
		local _, msg = DataService.equipBestPets(player)
		toast = msg
	elseif action == "EquipBestSkills" then
		local _, msg = DataService.equipBestSkills(player)
		toast = msg
	elseif action == "ToggleAutoSkill" then
		profile.autoSkillEnabled = not profile.autoSkillEnabled
		toast = if profile.autoSkillEnabled then "Auto-Sorts ON" else "Auto-Sorts OFF"
	elseif action == "CastSkill" and typeof(arg1) == "string" then
		local ok, msg = CombatService.castSkill(player, arg1, false)
		if not ok then
			StateRemote:FireClient(player, "Toast", msg)
		end
		return
	elseif action == "ChallengeBoss" then
		local _, msg = CombatService.challengeBoss(player)
		toast = msg
	elseif action == "EnterDungeon" and typeof(arg1) == "string" then
		local _, msg = DungeonService.enterDungeon(player, arg1 :: Types.DungeonId)
		toast = msg
	elseif action == "SweepDungeon" and typeof(arg1) == "string" then
		local _, msg = DungeonService.sweepDungeon(player, arg1 :: Types.DungeonId)
		toast = msg
	elseif action == "ExitDungeon" or action == "ChallengeExit" then
		local _, msg = CombatService.exitDungeon(player)
		toast = msg
	elseif action == "SummonPets" and isFiniteInt(arg1) then
		local bannerArg = if typeof(arg2) == "string" then arg2 else nil
		local _, msg = GachaService.summonPets(player, arg1, bannerArg)
		toast = msg
	elseif action == "EquipPet" and typeof(arg1) == "string" then
		local _, msg = GachaService.equipPet(player, arg1)
		toast = msg
	elseif action == "UnequipPet" and typeof(arg1) == "string" then
		local _, msg = GachaService.unequipPet(player, arg1)
		toast = msg
	elseif action == "UpgradeAllPets" then
		local _, msg = GachaService.upgradeAllPets(player)
		toast = msg
	elseif action == "SummonSkills" and isFiniteInt(arg1) then
		local _, msg = GachaService.summonSkills(player, arg1)
		toast = msg
	elseif action == "FreeSummon" and (arg1 == "Pet" or arg1 == "Skill") then
		local bannerArg = if typeof(arg2) == "string" then arg2 else nil
		local _, msg = GachaService.freeDailySummon(player, arg1, bannerArg)
		toast = msg
	elseif action == "EquipSkill" and typeof(arg1) == "string" then
		local _, msg = GachaService.equipSkill(player, arg1)
		toast = msg
	elseif action == "UnequipSkill" and typeof(arg1) == "string" then
		local _, msg = GachaService.unequipSkill(player, arg1)
		toast = msg
	elseif action == "UpgradeAllSkills" then
		local _, msg = GachaService.upgradeAllSkills(player)
		toast = msg
	elseif action == "ClaimQuest" or action == "ClaimAllQuests" then
		local _, msg = DataService.claimQuest(player)
		toast = msg
	elseif action == "ClaimMilestone" and typeof(arg1) == "string" then
		local _, msg = DataService.claimMilestoneTrack(player, arg1)
		toast = msg
	elseif action == "PromoteClass" and typeof(arg1) == "string" then
		local _, msg = DataService.promoteClass(player, arg1)
		toast = msg
	elseif action == "BuyMountSkin" and typeof(arg1) == "string" then
		local _, msg = DataService.buyMountSkin(player, arg1)
		toast = msg
	elseif action == "EquipMountSkin" and typeof(arg1) == "string" then
		local _, msg = DataService.equipMountSkin(player, arg1)
		toast = msg
	elseif action == "BuyPetSkin" and typeof(arg1) == "string" then
		local _, msg = DataService.buyPetSkin(player, arg1)
		toast = msg
	elseif action == "EquipPetSkin" and typeof(arg1) == "string" then
		local _, msg = DataService.equipPetSkin(player, arg1)
		toast = msg
	elseif action == "BuyWingSkin" and typeof(arg1) == "string" then
		local _, msg = DataService.buyWingSkin(player, arg1)
		toast = msg
	elseif action == "EquipWingSkin" and typeof(arg1) == "string" then
		local _, msg = DataService.equipWingSkin(player, arg1)
		toast = msg
	elseif action == "BuyHeroAura" and typeof(arg1) == "string" then
		local _, msg = DataService.buyHeroAura(player, arg1)
		toast = msg
	elseif action == "EquipHeroAura" and typeof(arg1) == "string" then
		local _, msg = DataService.equipHeroAura(player, arg1)
		toast = msg
	elseif action == "ClaimPassTier" and isFiniteInt(arg1) and typeof(arg2) == "boolean" then
		local _, msg = ForgeService.claimPassTier(player, arg1, arg2)
		toast = msg
	elseif action == "ClaimAllPass" then
		local _, msg = ForgeService.claimAllPass(player)
		toast = msg
	elseif action == "ClaimPassExtraChest" then
		local _, msg = ForgeService.claimPassExtraChest(player)
		toast = msg
	elseif action == "ClaimOffline" then
		local _, msg = DataService.consumeOfflineReward(player)
		toast = msg
	elseif action == "BuyF2PItem" and typeof(arg1) == "string" then
		local _, msg = ForgeService.buyF2PItem(player, arg1)
		toast = msg
	elseif action == "ManorPlantPlot" and typeof(arg1) == "number" and typeof(arg2) == "string" then
		local _, msg = ManorService.plantPlot(player, arg1, arg2)
		toast = msg
	elseif action == "ManorPlantAll" and typeof(arg1) == "string" then
		local _, msg = ManorService.plantAll(player, arg1)
		toast = msg
	elseif action == "ManorHarvestPlot" and typeof(arg1) == "number" then
		local _, msg = ManorService.harvestPlot(player, arg1)
		toast = msg
	elseif action == "ManorHarvestAll" then
		local _, msg = ManorService.harvestAll(player)
		toast = msg
	elseif action == "ManorUpgradeScarecrow" then
		local _, msg = ManorService.upgradeScarecrow(player)
		toast = msg
	elseif action == "ManorMineTile" and typeof(arg1) == "table" then
		local row = tonumber(arg1.row) or 1
		local col = tonumber(arg1.col) or 1
		local tool = if typeof(arg1.tool) == "string" then arg1.tool else "Pickaxe"
		local _, msg = ManorService.mineTile(player, row, col, tool)
		toast = msg
	elseif action == "ManorMineDescend" then
		local _, msg = ManorService.descendMine(player)
		toast = msg
	elseif action == "ManorPray" then
		local _, msg = ManorService.prayStatue(player)
		toast = msg
	elseif action == "ManorAutoPray" then
		local _, msg = ManorService.autoPrayStatue(player, if typeof(arg1) == "string" then arg1 else "S")
		toast = msg
	elseif action == "ManorToggleBlessingLock" and typeof(arg1) == "number" then
		local _, msg = ManorService.toggleBlessingLock(player, arg1)
		toast = msg
	elseif action == "ManorUpgradeTech" and typeof(arg1) == "string" then
		local _, msg = ManorService.upgradeTech(player, arg1)
		toast = msg
	elseif action == "ManorStealFarm" and typeof(arg1) == "number" then
		local _, msg = ManorService.stealNeighborFarm(player, arg1)
		toast = msg
	elseif action == "ManorFarmWork" then
		local _, msg = ManorService.farmWorkAction(player, if typeof(arg1) == "number" then arg1 else nil)
		toast = msg
	elseif action == "RelicUnlockOrUpgrade" and typeof(arg1) == "string" then
		local _, msg = DataService.unlockOrUpgradeRelic(player, arg1)
		toast = msg
	elseif action == "RelicEquip" and typeof(arg1) == "string" then
		local _, msg = DataService.equipRelic(player, arg1)
		toast = msg
	elseif action == "RelicBuyShards" then
		local _, msg = DataService.buyRelicShards(player)
		toast = msg
	elseif action == "ArenaFight" and typeof(arg1) == "number" then
		local _, msg = ArenaRaidService.fightArena(player, arg1)
		toast = msg
	elseif action == "ArenaRandomFight" then
		local _, msg = ArenaRaidService.randomFightArena(player)
		toast = msg
	elseif action == "ArenaClaimChest" then
		local _, msg = ArenaRaidService.claimLeagueChest(player)
		toast = msg
	elseif action == "ArenaRefresh" then
		local _, msg = ArenaRaidService.refreshOpponents(player)
		toast = msg
	elseif action == "ArenaBuyTickets" then
		local _, msg = ArenaRaidService.buyArenaTickets(player)
		toast = msg
	elseif action == "ArenaShopBuy" and typeof(arg1) == "string" then
		local _, msg = ArenaRaidService.buyArenaShopItem(player, arg1)
		toast = msg
	elseif action == "RaidChallenge" then
		local _, msg = ArenaRaidService.challengeRaid(player)
		toast = msg
	elseif action == "RaidClaimMilestone" and typeof(arg1) == "number" then
		local _, msg = ArenaRaidService.claimRaidMilestone(player, arg1)
		toast = msg
	elseif action == "RaidBuyAttempt" then
		local _, msg = ArenaRaidService.buyRaidAttempt(player)
		toast = msg
	elseif action == "ClaimDailyGift" then
		local _, msg = DataService.claimDailyGift(player)
		toast = msg
	elseif action == "ClanCheckIn" then
		local _, msg = ClanService.dailyCheckIn(player)
		toast = msg
	elseif action == "ClanDonate" and typeof(arg1) == "string" then
		local _, msg = ClanService.donate(player, arg1)
		toast = msg
	elseif action == "ClanBossAttack" then
		local _, msg = ClanService.attackClanBoss(player)
		toast = msg
	elseif action == "ClanBossRaid" then
		local _, msg = ClanService.raidClanBoss(player)
		toast = msg
	elseif action == "ClanClaimLavaChest" and typeof(arg1) == "string" then
		local _, msg = ClanService.claimLavaChest(player, arg1)
		toast = msg
	elseif action == "WorldBossChallenge" then
		local _, msg = WorldBossService.challengeWorldBoss(player)
		toast = msg
	elseif action == "WorldBossClaimChest" and typeof(arg1) == "string" then
		local _, msg = WorldBossService.claimServerChest(player, arg1)
		toast = msg
	elseif action == "ClanShopBuy" and typeof(arg1) == "string" then
		local _, msg = ClanService.buyShopItem(player, arg1)
		toast = msg
	elseif action == "ClanCycleName" then
		local _, msg = ClanService.cycleClanName(player)
		toast = msg
	elseif action == "PurchasePass" and typeof(arg1) == "string" then
		MonetizationService.requestPassPurchase(player, arg1)
		return
	elseif action == "PurchaseProduct" and typeof(arg1) == "string" then
		MonetizationService.requestProductPurchase(player, arg1)
		return
	elseif action == "ClaimForeverPack" then
		local _, msg = DataService.claimForeverPackFree(player)
		toast = msg
	elseif action == "PurchaseForeverPack" then
		MonetizationService.requestForeverPackPurchase(player)
		return
	elseif action == "VoyageClaimDaily" then
		local _, msg = DataService.voyageClaimDaily(player)
		toast = msg
	elseif action == "VoyageInvest" then
		local _, msg = DataService.voyageInvest(player)
		toast = msg
	elseif action == "VoyageClaimMilestone" and typeof(arg1) == "number" then
		local _, msg = DataService.voyageClaimMilestone(player, arg1)
		toast = msg
	elseif action == "AwakenBreakSeal" then
		local _, msg = DataService.awakenBreakSeal(player)
		toast = msg
	elseif action == "AwakenBuyCrystal" then
		local _, msg = DataService.awakenBuyCrystal(player)
		toast = msg
	elseif action == "AwakenConvertCrystal" then
		local _, msg = DataService.awakenConvertCrystal(player)
		toast = msg
	elseif action == "FeatherUpgradeNode" and typeof(arg1) == "string" then
		local _, msg = DataService.featherUpgradeNode(player, arg1)
		toast = msg
	elseif action == "FeatherBuyPack" then
		local _, msg = DataService.featherBuyPack(player)
		toast = msg
	elseif action == "LuckySpin" and typeof(arg1) == "number" then
		local _, msg = DataService.luckySpin(player, arg1)
		toast = msg
	elseif action == "LuckyClaimMilestone" and typeof(arg1) == "number" then
		local _, msg = DataService.luckyClaimMilestone(player, arg1)
		toast = msg
	elseif action == "LuckyClaimQuest" and typeof(arg1) == "string" then
		local _, msg = DataService.luckyClaimQuest(player, arg1)
		toast = msg
	elseif action == "LuckyBuyTokens" then
		local _, msg = DataService.luckyBuyTokens(player)
		toast = msg
	elseif action == "ChallengeRetry" then
		local _, msg = CombatService.retryChallenge(player)
		toast = msg
	elseif action == "ChallengeNext" then
		local _, msg = CombatService.nextChallenge(player)
		toast = msg
	elseif action == "SendChatMessage" and typeof(arg1) == "string" then
		local trimmed = string.sub(arg1:gsub("^%s+", ""):gsub("%s+$", ""), 1, 120)
		if #trimmed > 0 then
			local channel = if typeof(arg2) == "string" and arg2 == "Clan"
				then "Clan"
				else "Monde"
			local outText: string? = nil
			local okFilter, filtered = pcall(function()
				local res = TextService:FilterStringAsync(trimmed, player.UserId)
				return res:GetNonChatStringForBroadcastAsync()
			end)
			if okFilter and typeof(filtered) == "string" and #filtered > 0 then
				outText = filtered
			elseif RunService:IsStudio() then
				outText = trimmed
			end
			if outText then
				StateRemote:FireAllClients("ChatMessage", {
					channel = channel,
					sender = player.DisplayName,
					text = outText,
				})
			end
		end
		return
	end

	pushFullState(player, toast)
end)

MonetizationService.init()
CombatService.startLoop()
DungeonService.startKeyRegenLoop()
ForgeService.startBackgroundLoops()

print("[PixelForge] Server v0.8 Cosmetics-Banners booted successfully.")
