--!strict
-- Idempotent ProcessReceipt + Studio [TEST] Monetization for Passes & Bundles/DevProducts

local DataStoreService = game:GetService("DataStoreService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local MonetizationConfig = require(Shared:WaitForChild("MonetizationConfig") :: ModuleScript)
local DataService = require(script.Parent.DataService)

local MonetizationService = {}

local okStore, receiptStoreOrErr = pcall(function()
	return DataStoreService:GetDataStore("PixelForge_Receipts_v1")
end)
local receiptStore: DataStore? = if okStore then receiptStoreOrErr else nil
local localReceiptCache: { [string]: boolean } = {}

local function applyDevProduct(player: Player, prodKey: string): (boolean, string)
	local profile = DataService.getProfile(player)
	local prod = MonetizationConfig.DEV_PRODUCTS[prodKey]
	if not profile or not prod then
		return false, "Offre introuvable."
	end
	if prod.oneTime and profile.boughtProducts[prodKey] then
		return false, `{prod.title} déjà obtenu !`
	end
	if prod.oneTime then
		profile.boughtProducts[prodKey] = true
		if prodKey == "StarterBundle" then
			profile.starterBundleBought = true
		end
	end
	DataService.applyBundle(profile, prod.rewards)
	DataService.updateLeaderstats(player, profile)
	DataService.saveProfile(player)
	DataService.syncPlayer(player, `Reçu : {prod.title} !`)
	return true, `Reçu : {prod.title} !`
end

function MonetizationService.requestPassPurchase(player: Player, passKey: string): (boolean, string)
	local profile = DataService.getProfile(player)
	local gp = MonetizationConfig.GAMEPASSES[passKey]
	if not profile or not gp then
		return false, "Pass invalide."
	end
	if DataService.hasPass(profile, passKey) then
		return false, "Déjà possédé !"
	end
	if gp.id == 0 and RunService:IsStudio() then
		DataService.grantPass(profile, passKey)
		DataService.updateLeaderstats(player, profile)
		DataService.syncPlayer(player, `[TEST] {gp.title} activé !`)
		return true, `[TEST] {gp.title} activé !`
	elseif gp.id > 0 then
		pcall(function()
			MarketplaceService:PromptGamePassPurchase(player, gp.id)
		end)
		return true, "Fenêtre d'achat ouverte."
	end
	return false, "GamePass non configuré."
end

function MonetizationService.requestProductPurchase(player: Player, prodKey: string): (boolean, string)
	local profile = DataService.getProfile(player)
	local prod = MonetizationConfig.DEV_PRODUCTS[prodKey]
	if not profile or not prod then
		return false, "Produit invalide."
	end
	if prod.oneTime and profile.boughtProducts[prodKey] then
		return false, `{prod.title} déjà obtenu.`
	end
	if prod.id == 0 and RunService:IsStudio() then
		return applyDevProduct(player, prodKey)
	elseif prod.id > 0 then
		pcall(function()
			MarketplaceService:PromptProductPurchase(player, prod.id)
		end)
		return true, "Fenêtre d'achat ouverte."
	end
	return false, "DevProduct non configuré."
end

local function applyForeverPackUnlock(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local nextStep = (profile.foreverPackStep or 0) + 1
	if nextStep > MonetizationConfig.FOREVER_PACK_MAX_STEP then
		return false, "Défilé déjà terminé !"
	end
	local stepDef = MonetizationConfig.FOREVER_PACK_STEPS[nextStep]
	if not stepDef or stepDef.isFree or nextStep <= (profile.foreverPackUnlockedUpTo or 0) then
		return false, "Palier déjà gratuit ou débloqué."
	end
	local newUnlocked = math.min(MonetizationConfig.FOREVER_PACK_MAX_STEP, math.max(profile.foreverPackUnlockedUpTo or 0, nextStep + 2))
	profile.foreverPackUnlockedUpTo = newUnlocked
	profile.foreverPackStep = nextStep
	DataService.applyBundle(profile, stepDef.rewards)
	DataService.updateLeaderstats(player, profile)
	DataService.saveProfile(player)
	local msg = `Défilé #{nextStep} (+2 suivants débloqués) : {stepDef.title} !`
	DataService.syncPlayer(player, msg)
	return true, msg
end

function MonetizationService.requestForeverPackPurchase(player: Player): (boolean, string)
	local profile = DataService.getProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local nextStep = (profile.foreverPackStep or 0) + 1
	if nextStep > MonetizationConfig.FOREVER_PACK_MAX_STEP then
		return false, "Défilé terminé !"
	end
	local stepDef = MonetizationConfig.FOREVER_PACK_STEPS[nextStep]
	if not stepDef or stepDef.isFree or nextStep <= (profile.foreverPackUnlockedUpTo or 0) or not stepDef.productKey then
		return false, "Réclame d'abord les récompenses gratuites !"
	end
	local fpProd = MonetizationConfig.FOREVER_PACK_PRODUCTS[stepDef.productKey]
	if not fpProd then
		return false, "Offre Défilé introuvable."
	end
	if fpProd.id == 0 and RunService:IsStudio() then
		return applyForeverPackUnlock(player)
	elseif fpProd.id > 0 then
		pcall(function()
			MarketplaceService:PromptProductPurchase(player, fpProd.id)
		end)
		return true, "Fenêtre d'achat ouverte."
	end
	return false, "DevProduct Défilé non configuré."
end

function MonetizationService.init()
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, passId: number, purchased: boolean)
		if not purchased then
			return
		end
		local gp = MonetizationConfig.getPassById(passId)
		local profile = DataService.getProfile(player)
		if gp and profile then
			DataService.grantPass(profile, gp.key)
			DataService.updateLeaderstats(player, profile)
			DataService.syncPlayer(player, `{gp.title} débloqué !`)
		end
	end)

	MarketplaceService.ProcessReceipt = function(receiptInfo: { PlayerId: number, ProductId: number, PurchaseId: string }): Enum.ProductPurchaseDecision
		local key = `{receiptInfo.PlayerId}_{receiptInfo.PurchaseId}`
		if localReceiptCache[key] then
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end
		if receiptStore then
			local okRead, already = pcall(function()
				return (receiptStore :: DataStore):GetAsync(key)
			end)
			if okRead and already == true then
				localReceiptCache[key] = true
				return Enum.ProductPurchaseDecision.PurchaseGranted
			end
		end

		local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
		local prod = MonetizationConfig.getProductById(receiptInfo.ProductId)
		if not player then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		local granted = false
		if prod then
			granted = applyDevProduct(player, prod.key)
		else
			for _, fp in MonetizationConfig.FOREVER_PACK_PRODUCTS do
				if fp.id > 0 and fp.id == receiptInfo.ProductId then
					granted = applyForeverPackUnlock(player)
					break
				end
			end
		end
		if not granted then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end

		localReceiptCache[key] = true
		if receiptStore then
			pcall(function()
				(receiptStore :: DataStore):UpdateAsync(key, function()
					return true
				end)
			end)
		end
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
end

return MonetizationService
