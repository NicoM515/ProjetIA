--!strict
-- Server-authoritative Manor Hub Logic (Farm, Mine, Prayer Statue & Tech Park)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local ManorConfig = require(Shared:WaitForChild("ManorConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)

local DataService = require(script.Parent.DataService)

local ManorService = {}

function ManorService.tickPickaxeRegen(profile: Types.PlayerProfile)
	local m = profile.manor
	if not m then
		return
	end
	local now = os.time()
	if m.pickaxes >= ManorConfig.MAX_PICKAXES then
		m.lastPickaxeRegenUnix = now
		return
	end
	local elapsed = math.max(0, now - (m.lastPickaxeRegenUnix or now))
	local gained = math.floor(elapsed / ManorConfig.PICKAXE_REGEN_SEC)
	if gained > 0 then
		m.pickaxes = math.min(ManorConfig.MAX_PICKAXES, m.pickaxes + gained)
		m.lastPickaxeRegenUnix = (m.lastPickaxeRegenUnix or now) + gained * ManorConfig.PICKAXE_REGEN_SEC
	end
end

function ManorService.plantPlot(player: Player, plotIdx: number, seedId: string): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local sDef = ManorConfig.getSeedDef(seedId)
	local plot = profile.manor.farmPlots[plotIdx]
	if not sDef or not plot then
		return false, "Parcelle ou graine invalide."
	end
	if plot.seedId ~= nil then
		return false, "Parcelle déjà occupée !"
	end
	plot.seedId = sDef.id
	plot.plantedAt = os.time()
	plot.duration = sDef.duration
	return true, `{sDef.name} planté ({sDef.duration}s) !`
end

function ManorService.plantAll(player: Player, seedId: string): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local sDef = ManorConfig.getSeedDef(seedId)
	if not sDef then
		return false, "Graine invalide."
	end
	local count = 0
	local now = os.time()
	for _, plot in profile.manor.farmPlots do
		if plot.seedId == nil then
			plot.seedId = sDef.id
			plot.plantedAt = now
			plot.duration = sDef.duration
			count += 1
		end
	end
	if count == 0 then
		return false, "Toutes les parcelles sont déjà occupées !"
	end
	return true, `{count}x {sDef.name} plantés !`
end

local function harvestSinglePlot(profile: Types.PlayerProfile, plot: Types.ManorPlot, now: number): (number, number, number, number)
	if not plot.seedId or (now - plot.plantedAt) < plot.duration then
		return 0, 0, 0, 0
	end
	local sDef = ManorConfig.getSeedDef(plot.seedId)
	plot.seedId = nil
	plot.plantedAt = 0
	plot.duration = 0
	if not sDef then
		return 0, 0, 0, 0
	end
	local mult = 1 + (math.max(1, profile.manor.scarecrowLevel) - 1) * 0.10
	local fruits = math.max(1, math.floor(sDef.fruits * mult + 0.5))
	local gold = math.floor(sDef.gold * mult)
	profile.manor.fruits += fruits
	profile.gold += gold
	profile.lanternCharges += sDef.lanternCharges
	profile.gems += sDef.gems
	return fruits, gold, sDef.lanternCharges, sDef.gems
end

function ManorService.harvestPlot(player: Player, plotIdx: number): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local plot = profile.manor.farmPlots[plotIdx]
	if not plot then
		return false, "Parcelle invalide."
	end
	local f, g, l, gm = harvestSinglePlot(profile, plot, os.time())
	if f == 0 then
		return false, "Culture pas encore mûre !"
	end
	local gemStr = if gm > 0 then `, +{gm} 💎` else ""
	return true, `Récolté : +{f} Fruits, +{g} Or, +{l} Lampe{gemStr}`
end

function ManorService.harvestAll(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local now = os.time()
	local totalF, totalG, totalL, totalGm = 0, 0, 0, 0
	for _, plot in profile.manor.farmPlots do
		local f, g, l, gm = harvestSinglePlot(profile, plot, now)
		totalF += f
		totalG += g
		totalL += l
		totalGm += gm
	end
	if totalF == 0 then
		return false, "Aucune récolte prête."
	end
	DataService.updateLeaderstats(player, profile)
	local gemStr = if totalGm > 0 then `, +{totalGm} 💎` else ""
	return true, `Tout récolté : +{totalF} Fruits, +{totalG} Or, +{totalL} Lampe{gemStr}`
end

function ManorService.upgradeScarecrow(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local lv = profile.manor.scarecrowLevel
	local cost = ManorConfig.getScarecrowCost(lv)
	if profile.manor.fruits < cost then
		return false, `Il faut {cost} Fruits magiques !`
	end
	profile.manor.fruits -= cost
	profile.manor.scarecrowLevel = lv + 1
	DataService.updateLeaderstats(player, profile)
	return true, `Épouvantail Niv.{lv + 1} (+{(lv + 1) * 2}% ATQ/DEF) !`
end

local function isTileReachable(grid: { { string } }, row: number, col: number): boolean
	if row == 1 then
		return true
	end
	local dirs = { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } }
	for _, d in dirs do
		local nr, nc = row + d[1], col + d[2]
		if grid[nr] and grid[nr][nc] == "Empty" then
			return true
		end
	end
	return false
end

local function clearTileAndReward(profile: Types.PlayerProfile, tileKind: string): (number, number, number)
	if tileKind == "Empty" then
		return 0, 0, 0
	end
	if tileKind == "Ore" then
		local o = 3 + math.floor(profile.manor.mineDepth / 3)
		profile.manor.ores += o
		return o, 0, 0
	elseif tileKind == "Crystal" then
		local o = 7 + math.floor(profile.manor.mineDepth / 2)
		local hm = 2
		profile.manor.ores += o
		profile.hammers += hm
		return o, hm, 0
	elseif tileKind == "GemChest" then
		local gm = 18 + math.floor(profile.manor.mineDepth * 2)
		local o = 5
		profile.gems += gm
		profile.manor.ores += o
		return o, 0, gm
	elseif tileKind == "Dirt" or tileKind == "Rock" then
		if math.random(1, 100) <= 28 then
			profile.manor.ores += 1
			return 1, 0, 0
		end
	end
	return 0, 0, 0
end

function ManorService.mineTile(player: Player, row: number, col: number, tool: string): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	ManorService.tickPickaxeRegen(profile)
	local m = profile.manor
	local grid = m.mineGrid
	if row < 1 or row > ManorConfig.MINE_ROWS or col < 1 or col > ManorConfig.MINE_COLS then
		return false, "Case invalide."
	end

	local gainedOre, gainedHam, gainedGem = 0, 0, 0
	if tool == "Drill" then
		if m.drills < 1 then
			return false, "Plus de Foreuse !"
		end
		m.drills -= 1
		for r = 1, ManorConfig.MINE_ROWS do
			local tk = grid[r][col]
			if tk ~= "Empty" then
				local o, h, gm = clearTileAndReward(profile, tk)
				gainedOre += o
				gainedHam += h
				gainedGem += gm
				grid[r][col] = "Empty"
			end
		end
		DataService.updateLeaderstats(player, profile)
		return true, `Foreuse : +{gainedOre} Minerais, +{gainedHam} Marteaux, +{gainedGem} 💎`
	elseif tool == "Bomb" then
		if m.bombs < 1 then
			return false, "Plus de Bombe !"
		end
		m.bombs -= 1
		for dr = -1, 1 do
			for dc = -1, 1 do
				local nr, nc = row + dr, col + dc
				if grid[nr] and grid[nr][nc] and grid[nr][nc] ~= "Empty" then
					local o, h, gm = clearTileAndReward(profile, grid[nr][nc])
					gainedOre += o
					gainedHam += h
					gainedGem += gm
					grid[nr][nc] = "Empty"
				end
			end
		end
		DataService.updateLeaderstats(player, profile)
		return true, `Boumf ! +{gainedOre} Minerais, +{gainedHam} Marteaux, +{gainedGem} 💎`
	else
		-- Pickaxe
		if m.pickaxes < 1 then
			return false, "Plus de Pioches (regen 1/min) !"
		end
		local tk = grid[row][col]
		if tk == "Empty" then
			return false, "Case déjà creusée."
		end
		if not isTileReachable(grid, row, col) then
			return false, "Creusez d'abord une case adjacente !"
		end
		m.pickaxes -= 1
		if tk == "Rock" then
			grid[row][col] = "Dirt"
			return true, "Roche fissurée ! Refrappez pour casser."
		end
		local o, h, gm = clearTileAndReward(profile, tk)
		grid[row][col] = "Empty"
		DataService.updateLeaderstats(player, profile)
		local bonusTxt = if gm > 0 then ` (+{gm} 💎!)` elseif h > 0 then ` (+{h} 🔨!)` elseif o > 0 then ` (+{o} Minerai)` else ""
		return true, `Case creusée{bonusTxt}`
	end
end

function ManorService.descendMine(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local m = profile.manor
	local bottomReached = false
	for c = 1, ManorConfig.MINE_COLS do
		if m.mineGrid[ManorConfig.MINE_ROWS][c] == "Empty" then
			bottomReached = true
			break
		end
	end
	if not bottomReached then
		return false, "Atteignez d'abord la dernière rangée !"
	end
	m.mineDepth += 1
	m.mineGrid = ManorConfig.generateMineGrid(m.mineDepth)
	m.pickaxes = math.min(ManorConfig.MAX_PICKAXES, m.pickaxes + 2)
	return true, `Descente niveau {m.mineDepth} (+2 Pioches bonus) !`
end

local STATUE_STATS = { "atkPct", "hpPct", "defPct", "critPct", "comboPct", "skillDmgPct" }
local GRADE_TO_RARITY: { [string]: Types.RarityId } = {
	B = "Common",
	A = "Rare",
	S = "Epic",
	SS = "Legendary",
	SSS = "Mythic",
	["SSS+"] = "Divine",
}

local function rollBlessingGrade(statueLv: number): (string, Types.RarityId, number, number)
	local lvShift = math.min(28, (statueLv - 1) * 4)
	local weights: { { id: string, w: number } } = {
		{ id = "B", w = math.max(12, 46 - lvShift) },
		{ id = "A", w = 28 },
		{ id = "S", w = 16 + math.floor(lvShift * 0.45) },
		{ id = "SS", w = if statueLv >= 2 then (7 + math.floor(lvShift * 0.30)) else 4 },
		{ id = "SSS", w = if statueLv >= 3 then (3 + math.floor(lvShift * 0.20)) else 1 },
		{ id = "SSS+", w = if statueLv >= 5 then (2 + math.floor((statueLv - 4) * 1.2)) else 0 },
	}
	local total = 0
	for _, entry in weights do
		total += entry.w
	end
	local r = math.random(1, math.max(1, total))
	local acc = 0
	local chosen = "B"
	for _, entry in weights do
		acc += entry.w
		if entry.w > 0 and r <= acc then
			chosen = entry.id
			break
		end
	end
	local gInfo = ManorConfig.getGradeInfo(chosen)
	local rarity = GRADE_TO_RARITY[chosen] or "Common"
	local rollPct = math.random(50, 100)
	local rollFactor = 0.72 + (rollPct / 100) * 0.45
	return chosen, rarity, gInfo.mult * rollFactor, rollPct
end

local function runOnePrayerRoll(profile: Types.PlayerProfile): (boolean, string, string)
	local m = profile.manor
	local lockedCount = 0
	for _, bl in m.blessings do
		if bl.locked then
			lockedCount += 1
		end
	end
	if lockedCount >= #m.blessings then
		return false, "Déverrouillez au moins 1 bénédiction pour prier !", "B"
	end
	local cost = ManorConfig.getPrayCost(lockedCount)
	if m.fruits < cost then
		return false, `Il faut {cost} Fruits pour prier !`, "B"
	end
	m.fruits -= cost

	local lvBonus = 1 + (m.statueLevel - 1) * 0.15
	local bestOrder = 0
	local bestGrade = "B"
	for _, bl in m.blessings do
		if not bl.locked then
			local stat = STATUE_STATS[math.random(1, #STATUE_STATS)]
			local grade, rarity, totalMult, rollPct = rollBlessingGrade(m.statueLevel)
			local baseVal = if stat == "atkPct" or stat == "hpPct"
				then 5
				elseif stat == "skillDmgPct" then 7
				elseif stat == "defPct" then 4
				else 2.5
			bl.stat = stat
			bl.rarity = rarity
			bl.grade = grade
			bl.rollPct = rollPct
			bl.value = math.floor(baseVal * totalMult * lvBonus * 10) / 10
			local gOrd = ManorConfig.getGradeInfo(grade).order
			if gOrd > bestOrder then
				bestOrder = gOrd
				bestGrade = grade
			end
		end
	end

	m.statueXp += 14
	local need = ManorConfig.getStatueXpNeeded(m.statueLevel)
	local leveled = false
	while m.statueXp >= need do
		m.statueXp -= need
		m.statueLevel += 1
		leveled = true
		need = ManorConfig.getStatueXpNeeded(m.statueLevel)
	end
	if leveled then
		return true, `Statue Niv.{m.statueLevel} ! Rang {bestGrade} obtenu !`, bestGrade
	end
	return true, `Prière exaucée (Meilleur rang : {bestGrade}) !`, bestGrade
end

function ManorService.prayStatue(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local ok, msg = runOnePrayerRoll(profile)
	if ok then
		DataService.updateLeaderstats(player, profile)
	end
	return ok, msg
end

function ManorService.autoPrayStatue(player: Player, targetGrade: string?): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local targetInfo = ManorConfig.getGradeInfo(targetGrade or "S")
	local rolls = 0
	local hitGrade: string? = nil
	local lastErr = ""
	for _ = 1, 10 do
		local ok, msg, bestGrade = runOnePrayerRoll(profile)
		if not ok then
			lastErr = msg
			break
		end
		rolls += 1
		if ManorConfig.getGradeInfo(bestGrade).order >= targetInfo.order then
			hitGrade = bestGrade
			break
		end
	end
	if rolls == 0 then
		return false, if lastErr ~= "" then lastErr else "Prière Auto impossible."
	end
	DataService.updateLeaderstats(player, profile)
	if hitGrade then
		return true, `Prière Auto ({rolls}x) : Rang {hitGrade} atteint !`
	end
	return true, `Prière Auto : {rolls} tirage(s) effectué(s).`
end

function ManorService.toggleBlessingLock(player: Player, slotIdx: number): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local bl = profile.manor.blessings[slotIdx]
	if not bl then
		return false, "Emplacement invalide."
	end
	bl.locked = not bl.locked
	return true, if bl.locked then "Bénédiction verrouillée 🔒" else "Bénédiction déverrouillée 🔓"
end

function ManorService.upgradeTech(player: Player, techId: string): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local def = ManorConfig.getTechDef(techId)
	if not def then
		return false, "Technologie inconnue."
	end
	local curLv = profile.manor.techLevels[techId] or 0
	if curLv >= ManorConfig.MAX_TECH_LEVEL then
		return false, `{def.name} déjà au niveau max !`
	end
	local oreCost, goldCost = ManorConfig.getTechCost(def, curLv)
	if profile.manor.ores < oreCost then
		return false, `Il faut {oreCost} Minerais !`
	end
	if profile.gold < goldCost then
		return false, `Il faut {goldCost} Or !`
	end
	profile.manor.ores -= oreCost
	profile.gold -= goldCost
	profile.manor.techLevels[techId] = curLv + 1
	DataService.updateLeaderstats(player, profile)
	return true, `{def.name} Niv.{curLv + 1} débloqué !`
end

function ManorService.checkFarmSocialReset(profile: Types.PlayerProfile)
	local today = math.floor(os.time() / 86400)
	if (profile.manor.lastFarmSocialDay or 0) ~= today then
		profile.manor.lastFarmSocialDay = today
		profile.manor.stealsLeft = ManorConfig.MAX_DAILY_STEALS
	end
end

local function appendFarmLog(manor: Types.ManorState, entry: string)
	if not manor.farmLog then
		manor.farmLog = {}
	end
	local logTbl = manor.farmLog :: { string }
	table.insert(logTbl, 1, entry)
	while #logTbl > 10 do
		table.remove(logTbl)
	end
end

function ManorService.stealNeighborFarm(player: Player, neighborIdx: number): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	ManorService.checkFarmSocialReset(profile)
	local left = profile.manor.stealsLeft or 0
	if left < 1 then
		return false, "Plus de vols de légumes disponibles aujourd'hui (0/5) !"
	end
	local nDef = ManorConfig.NPC_FARM_NEIGHBORS[math.clamp(math.floor(neighborIdx), 1, #ManorConfig.NPC_FARM_NEIGHBORS)]
	if not nDef then
		return false, "Ferme voisine introuvable."
	end
	profile.manor.stealsLeft = left - 1

	local mySc = profile.manor.scarecrowLevel or 1
	local chance = math.clamp(0.60 + (mySc - nDef.scarecrowLevel) * 0.12, 0.25, 0.95)
	if math.random() <= chance then
		local stolen = math.random(18, 28) + nDef.scarecrowLevel * 5
		profile.manor.fruits += stolen
		local msg = `Vol réussi chez {nDef.name} : +{stolen} Fruits !`
		appendFarmLog(profile.manor, msg)
		DataService.updateLeaderstats(player, profile)
		return true, msg
	else
		local consolation = 6
		profile.manor.fruits += consolation
		local msg = `Épouvantail de {nDef.name} vigilant — +{consolation} Fruits grapillés !`
		appendFarmLog(profile.manor, msg)
		DataService.updateLeaderstats(player, profile)
		return true, msg
	end
end

function ManorService.farmWorkAction(player: Player, neighborIdx: number?): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local now = os.time()
	local manor = profile.manor
	local endAt = manor.workEndUnix or 0
	if endAt > 0 then
		if now < endAt then
			local rem = math.max(1, endAt - now)
			return false, `Travail en cours chez {manor.workTargetName or "Voisin"} ({rem}s) !`
		end
		local payout = if (manor.workRewardFruits or 0) > 0 then (manor.workRewardFruits :: number) else ManorConfig.WORK_REWARD_FRUITS
		manor.fruits += payout
		manor.pickaxes = math.min(ManorConfig.MAX_PICKAXES, manor.pickaxes + ManorConfig.WORK_REWARD_PICKAXES)
		local targetName = manor.workTargetName or "Voisin"
		manor.workEndUnix = 0
		manor.workTargetName = nil
		manor.workRewardFruits = 0
		local msg = `Salaire de ferme ({targetName}) : +{payout} Fruits, +{ManorConfig.WORK_REWARD_PICKAXES} Pioches !`
		appendFarmLog(manor, msg)
		DataService.updateLeaderstats(player, profile)
		return true, msg
	end

	local idx = math.clamp(math.floor(neighborIdx or 1), 1, #ManorConfig.NPC_FARM_NEIGHBORS)
	local nDef = ManorConfig.NPC_FARM_NEIGHBORS[idx]
	manor.workEndUnix = now + ManorConfig.WORK_DURATION_SEC
	manor.workTargetName = nDef.name
	manor.workRewardFruits = ManorConfig.WORK_REWARD_FRUITS + nDef.scarecrowLevel * 5
	appendFarmLog(manor, `Travail démarré chez {nDef.name} ({ManorConfig.WORK_DURATION_SEC}s).`)
	return true, `Travail démarré chez {nDef.name} — Revenez dans {ManorConfig.WORK_DURATION_SEC}s !`
end

return ManorService
