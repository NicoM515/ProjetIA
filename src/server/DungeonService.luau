--!strict
-- Keyed Dungeon progression, Sweep instant clear, and key regeneration

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local EnchantConfig = require(Shared:WaitForChild("EnchantConfig") :: ModuleScript)
local GameConfig = require(Shared:WaitForChild("GameConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)
local DataService = require(script.Parent.DataService)

local DungeonService = {}

local onStartDungeonFight: ((player: Player, dungeonId: Types.DungeonId, tier: number) -> ())? = nil
local onGrantDungeonGear: ((player: Player, tier: number) -> Types.GearItem)? = nil

function DungeonService.setCombatStarter(fn: (player: Player, dungeonId: Types.DungeonId, tier: number) -> ())
	onStartDungeonFight = fn
end

function DungeonService.setGearGranter(fn: (player: Player, tier: number) -> Types.GearItem)
	onGrantDungeonGear = fn
end

local function grantRewardForTier(player: Player, profile: Types.PlayerProfile, dungeonId: Types.DungeonId, tier: number): string
	local msg = ""
	if dungeonId == "AbyssGate" then
		local gems = 65 + (tier - 1) * 18
		local fruitsGain = 45 + tier * 15
		local stonesGain = 1 + math.floor(tier / 2)
		profile.gems += gems
		profile.manor.fruits += fruitsGain
		profile.enchant.sealStones += stonesGain
		profile.enchant.essence += 80
		local fGain = 5 + math.floor(tier / 2)
		if profile.feathers then
			profile.feathers.blue += fGain
			profile.feathers.red += fGain
			profile.feathers.green += fGain
		end
		if profile.awakening then
			profile.awakening.scrolls += fGain
		end
		msg = `+{gems} 💎, +{fruitsGain} Fruits, +{stonesGain} Pierres & +{fGain} Plumes/Parchemins`
	elseif dungeonId == "GoldMine" then
		local gold = math.floor(320 * math.pow(1.26, tier - 1))
		profile.gold += gold
		msg = `+{gold} Or`
	elseif dungeonId == "LanternRuins" then
		local ch = 10 + (tier - 1) * 3
		profile.lanternCharges += ch
		msg = `+{ch} Charges de Lanterne`
	elseif dungeonId == "PetSanctum" then
		local tCount = 4 + (tier - 1) * 2
		profile.petTickets += tCount
		profile.skillTickets += tCount
		msg = `+{tCount} T.Pets & +{tCount} T.Sorts`
	else
		local gems = 40 + (tier - 1) * 12
		profile.gems += gems
		local hammersGain = 4 + (tier - 1) * 2
		profile.hammers += hammersGain
		local stonesGain = 1 + math.floor(tier / 3)
		local essGain = 35 + tier * 15
		profile.enchant.sealStones += stonesGain
		profile.enchant.essence += essGain
		if #profile.enchant.bag < EnchantConfig.MAX_BAG then
			local newRune = EnchantConfig.rollRune(profile.enchant.nextUid, nil, math.floor(tier / 2))
			profile.enchant.nextUid += 1
			table.insert(profile.enchant.bag, 1, newRune)
		end
		local fGain = 4 + math.floor(tier / 2)
		if profile.feathers then
			profile.feathers.blue += fGain
			profile.feathers.red += fGain
			profile.feathers.green += fGain
		end
		if profile.awakening then
			profile.awakening.scrolls += 3
		end
		if onGrantDungeonGear then
			local item = onGrantDungeonGear(player, tier)
			msg = `+{gems} 💎, +{hammersGain} 🔨, +{stonesGain} Pierre, +{fGain} Plumes & {item.name}`
		else
			msg = `+{gems} 💎, +{hammersGain} 🔨, +{stonesGain} Pierres & +{fGain} Plumes`
		end
	end
	if dungeonId == "LanternRuins" then
		local hBonus = 2 + tier
		profile.hammers += hBonus
		msg = `{msg} & +{hBonus} 🔨`
	end

	profile.passXp += 18
	profile.statsTracker.dungeonClears += 1
	DataService.advanceQuest(profile, "dungeon", 1)
	DataService.updateLeaderstats(player, profile)
	return msg
end

function DungeonService.enterDungeon(player: Player, dungeonId: Types.DungeonId): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local def = GameConfig.getDungeonDef(dungeonId)
	if not def then
		return false, "Donjon inconnu."
	end
	local keyCount = profile.keys[dungeonId] or 0
	if keyCount < 1 then
		return false, `Clés {def.name} épuisées !`
	end
	local tier = math.max(1, profile.dungeonTiers[dungeonId] or 1)
	if onStartDungeonFight then
		onStartDungeonFight(player, dungeonId, tier)
	end
	return true, `Défi : {def.name} (Palier {tier}) — Clé gardée si échec !`
end

function DungeonService.sweepDungeon(player: Player, dungeonId: Types.DungeonId): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local def = GameConfig.getDungeonDef(dungeonId)
	if not def then
		return false, "Donjon inconnu."
	end
	local tier = math.max(1, profile.dungeonTiers[dungeonId] or 1)
	if tier <= 1 then
		return false, "Battez d'abord le Palier 1 pour débloquer le Balayage !"
	end
	local keyCount = profile.keys[dungeonId] or 0
	if keyCount < 1 then
		return false, `Clés {def.name} épuisées !`
	end
	profile.keys[dungeonId] = keyCount - 1
	local rewardMsg = grantRewardForTier(player, profile, dungeonId, tier - 1)
	return true, `Balayage {def.name} (P.{tier - 1}) : {rewardMsg}`
end

function DungeonService.onDungeonVictory(player: Player, dungeonId: Types.DungeonId): string
	local profile = DataService.getProfile(player)
	if not profile then
		return ""
	end
	profile.keys[dungeonId] = math.max(0, (profile.keys[dungeonId] or 1) - 1)
	local tier = math.max(1, profile.dungeonTiers[dungeonId] or 1)
	local rewardMsg = grantRewardForTier(player, profile, dungeonId, tier)
	profile.dungeonTiers[dungeonId] = tier + 1
	DataService.updateLeaderstats(player, profile)
	return `Donjon P.{tier} vaincu (-1 Clé) ! {rewardMsg}`
end

function DungeonService.startKeyRegenLoop()
	task.spawn(function()
		while true do
			task.wait(GameConfig.KEY_REGEN_SECONDS)
			for _, player in Players:GetPlayers() do
				local profile = DataService.getProfile(player)
				if profile then
					local cap = GameConfig.MAX_KEY_CAP + (if DataService.hasPass(profile, "Vip") then 2 else 0)
					local changed = false
					for _, d in GameConfig.DUNGEONS do
						local cur = profile.keys[d.id] or 0
						if cur < cap then
							profile.keys[d.id] = cur + 1
							changed = true
						end
					end
					if changed then
						DataService.syncPlayer(player)
					end
				end
			end
		end
	end)
end

return DungeonService
