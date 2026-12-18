--!strict
-- Redesigned Dungeons UI (Key Vault + 2x2 Portal Cards w/ Power Readiness)
-- Redesigned Shop UI (4 Tabs: Bundles & Packs, GamePasses, Mounts & Pet Skins, F2P Market)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local AssetIds = require(Shared:WaitForChild("AssetIds") :: ModuleScript)
local GameConfig = require(Shared:WaitForChild("GameConfig") :: ModuleScript)
local MonetizationConfig = require(Shared:WaitForChild("MonetizationConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)
local AnimeRenderer = require(script.Parent.AnimeRenderer)
local ArtIcons = require(script.Parent.ArtIcons)
local Theme = require(script.Parent.Theme)

local ShopDungeonsUI = {}

export type ShopSubTab = "Offers" | "Passes" | "Skins" | "Market"

export type Controller = {
	openShopSubTab: (tab: ShopSubTab) -> (),
	update: (state: Types.ClientStateSnapshot) -> (),
}

function ShopDungeonsUI.mount(
	dungPage: Frame,
	shopPage: Frame,
	backdrop: Frame,
	sendAction: (action: string, arg1: any?, arg2: any?) -> (),
	openWorldBoss: (() -> ())?
): Controller
	local latestState: Types.ClientStateSnapshot? = nil

	-- =========================================================================
	-- 1. REDESIGNED DUNGEONS PAGE (IMG_4905: Key Vault + 4 Panoramic Banners)
	-- =========================================================================
	local keyVault = Instance.new("Frame")
	keyVault.Size = UDim2.new(1, 0, 0, 48)
	keyVault.ZIndex = 43
	keyVault.Parent = dungPage
	Theme.styleWood(keyVault, 10, Theme.COL_GOLD_DARK)

	local vaultTitle = Theme.makeLabel(keyVault, "Clés rechargées auto", UDim2.new(0.34, -8, 1, 0), UDim2.fromOffset(10, 0), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, true)
	vaultTitle.ZIndex = 44

	local vaultGridHolder = Instance.new("Frame")
	vaultGridHolder.Position = UDim2.fromScale(0.35, 0.12)
	vaultGridHolder.Size = UDim2.fromScale(0.64, 0.76)
	vaultGridHolder.BackgroundTransparency = 1
	vaultGridHolder.ZIndex = 44
	vaultGridHolder.Parent = keyVault
	local vaultGrid = Instance.new("UIGridLayout")
	vaultGrid.CellSize = UDim2.new(0.19, -2, 1, 0)
	vaultGrid.CellPadding = UDim2.fromScale(0.012, 0)
	vaultGrid.Parent = vaultGridHolder

	local vaultKeyChips: { [string]: TextLabel } = {}
	for _, d in GameConfig.DUNGEONS do
		local chip = Instance.new("Frame")
		chip.ZIndex = 44
		chip.Parent = vaultGridHolder
		Theme.styleDarkCard(chip, 8, Color3.fromHex(d.accentHex))
		local kImg = Instance.new("ImageLabel")
		kImg.AnchorPoint = Vector2.new(0, 0.5)
		kImg.Position = UDim2.new(0, 6, 0.5, 0)
		kImg.Size = UDim2.fromOffset(22, 22)
		kImg.BackgroundTransparency = 1
		kImg.Image = (AssetIds.DUNGEON_KEYS and AssetIds.DUNGEON_KEYS[d.id]) or AssetIds.UI_ICONS.DungeonKey
		kImg.ScaleType = Enum.ScaleType.Fit
		kImg.ZIndex = 45
		kImg.Parent = chip
		local kLbl = Theme.makeLabel(chip, "3/5", UDim2.new(1, -30, 1, 0), UDim2.fromOffset(28, 0), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Left, true)
		kLbl.ZIndex = 46
		vaultKeyChips[d.id] = kLbl
	end

	-- World Boss Event Banner (IMG_4910: Traversée de la Porte d'Abîme)
	local wbBanner = Instance.new("Frame")
	wbBanner.Position = UDim2.fromOffset(0, 54)
	wbBanner.Size = UDim2.new(1, 0, 0, 54)
	wbBanner.BackgroundColor3 = Color3.fromHex("#271447")
	wbBanner.ClipsDescendants = true
	wbBanner.ZIndex = 43
	wbBanner.Parent = dungPage
	Theme.addCorner(wbBanner, 10)
	Theme.addStroke(wbBanner, Theme.COL_GOLD_MAIN, 2)

	local wbBgImg = Instance.new("ImageLabel")
	wbBgImg.Size = UDim2.fromScale(1, 1)
	wbBgImg.BackgroundTransparency = 1
	wbBgImg.Image = (AssetIds.CHANTIER_U and AssetIds.CHANTIER_U.AbyssWorldBanner) or ""
	wbBgImg.ImageTransparency = 0.25
	wbBgImg.ScaleType = Enum.ScaleType.Crop
	wbBgImg.ZIndex = 43
	wbBgImg.Parent = wbBanner

	local wbShade = Instance.new("Frame")
	wbShade.Size = UDim2.fromScale(1, 1)
	wbShade.BackgroundColor3 = Color3.fromHex("#130924")
	wbShade.BackgroundTransparency = 0.35
	wbShade.BorderSizePixel = 0
	wbShade.ZIndex = 44
	wbShade.Parent = wbBanner

	Theme.makeLabel(wbBanner, "BOSS MONDIAL • PORTE D'ABÎME", UDim2.new(1, -156, 0, 22), UDim2.fromOffset(12, 5), Theme.COL_GOLD_LIGHT, 13, Enum.TextXAlignment.Left, true).ZIndex = 45
	Theme.makeLabel(wbBanner, "Cerbère Abyssal Inter-Serveurs • Récompenses Serveur & Fruits", UDim2.new(1, -156, 0, 18), UDim2.fromOffset(12, 28), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Left, false).ZIndex = 45

	local wbOpenBtn = Theme.makeButton(wbBanner, "Boss Mondial", UDim2.fromOffset(130, 38), UDim2.new(1, -140, 0.5, -19), Theme.COL_PURPLE_LIGHT, Theme.COL_PURPLE_DARK, Theme.COL_WOOD_DARK, 13)
	wbOpenBtn.Name = "OpenWorldBossBtn"
	wbOpenBtn.ZIndex = 46
	wbOpenBtn.MouseButton1Click:Connect(function()
		if openWorldBoss then
			openWorldBoss()
		end
	end)

	local dungScroll = Instance.new("ScrollingFrame")
	dungScroll.Position = UDim2.fromOffset(0, 114)
	dungScroll.Size = UDim2.new(1, 0, 1, -114)
	dungScroll.BackgroundTransparency = 1
	dungScroll.BorderSizePixel = 0
	dungScroll.ScrollBarThickness = 6
	dungScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	dungScroll.CanvasSize = UDim2.new()
	dungScroll.ZIndex = 43
	dungScroll.Parent = dungPage

	local dungList = Instance.new("UIListLayout")
	dungList.Padding = UDim.new(0, 10)
	dungList.Parent = dungScroll

	-- Enriched Confirmation Modal
	local pendingDungeonId: Types.DungeonId? = nil
	local confirmBackdrop = Instance.new("Frame")
	confirmBackdrop.Name = "DungeonConfirmOverlay"
	confirmBackdrop.Size = UDim2.fromScale(1, 1)
	confirmBackdrop.BackgroundColor3 = Color3.new(0, 0, 0)
	confirmBackdrop.BackgroundTransparency = 0.45
	confirmBackdrop.Visible = false
	confirmBackdrop.ZIndex = 65
	confirmBackdrop.Parent = backdrop

	local confirmBox = Instance.new("Frame")
	confirmBox.AnchorPoint = Vector2.new(0.5, 0.5)
	confirmBox.Position = UDim2.fromScale(0.5, 0.5)
	confirmBox.Size = UDim2.fromOffset(460, 310)
	confirmBox.ZIndex = 66
	confirmBox.Parent = confirmBackdrop
	Theme.styleParchment(confirmBox, 14, Theme.COL_GOLD_MAIN)

	local confirmIconHolder = Instance.new("Frame")
	confirmIconHolder.Position = UDim2.fromOffset(18, 18)
	confirmIconHolder.Size = UDim2.fromOffset(58, 58)
	confirmIconHolder.ZIndex = 67
	confirmIconHolder.Parent = confirmBox
	Theme.styleDarkCard(confirmIconHolder, 10, Theme.COL_GOLD_MAIN)

	local confirmTitle = Theme.makeLabel(confirmBox, "ENTRER EN DONJON ?", UDim2.new(1, -96, 0, 34), UDim2.fromOffset(86, 16), Theme.COL_INK_DARK, 18, Enum.TextXAlignment.Left, true)
	local confirmSub = Theme.makeLabel(confirmBox, "", UDim2.new(1, -96, 0, 22), UDim2.fromOffset(86, 50), Theme.COL_INK_MUTED, 13, Enum.TextXAlignment.Left, false)
	local confirmBody = Theme.makeLabel(confirmBox, "", UDim2.new(1, -36, 0, 146), UDim2.fromOffset(18, 86), Theme.COL_INK_DARK, 14, Enum.TextXAlignment.Left, false)
	confirmBody.TextYAlignment = Enum.TextYAlignment.Top

	local cancelConfirmBtn = Theme.makeButton(confirmBox, "ANNULER", UDim2.fromOffset(178, 44), UDim2.fromOffset(26, 248), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 15)
	local okConfirmBtn = Theme.makeButton(confirmBox, "DÉFIER (Clé si victoire)", UDim2.fromOffset(224, 44), UDim2.fromOffset(214, 248), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 13)

	cancelConfirmBtn.MouseButton1Click:Connect(function()
		confirmBackdrop.Visible = false
		pendingDungeonId = nil
	end)
	okConfirmBtn.MouseButton1Click:Connect(function()
		if pendingDungeonId then
			sendAction("EnterDungeon", pendingDungeonId)
			pendingDungeonId = nil
			confirmBackdrop.Visible = false
			backdrop.Visible = false
		end
	end)

	local function openDungeonConfirm(d: Types.DungeonDef)
		if not latestState then
			return
		end
		local p = latestState.profile
		local tier = math.max(1, p.dungeonTiers[d.id] or 1)
		local keys = p.keys[d.id] or 0
		local bossCfg = GameConfig.getDungeonBossConfig(d.id, tier)
		pendingDungeonId = d.id
		for _, ch in confirmIconHolder:GetChildren() do
			if ch:IsA("Frame") and ch.Name:sub(1, 5) == "Icon_" then
				ch:Destroy()
			end
		end
		ArtIcons.build(confirmIconHolder, d.id, UDim2.fromOffset(44, 44), UDim2.fromScale(0.5, 0.5), Color3.fromHex(d.accentHex), 68)
		confirmTitle.Text = `{d.name} • Palier {tier}`
		confirmSub.Text = `Boss : {bossCfg.name}`
		confirmBody.Text = table.concat({
			`Puissance conseillée : {Theme.formatNum(bossCfg.recommendedPower)} PWR`,
			`Votre Puissance : {Theme.formatNum(latestState.stats.power)} PWR`,
			``,
			`Butin garanti : {bossCfg.rewardText}`,
			`Coût : 1 Clé uniquement en cas de victoire (Clés : {keys})`,
		}, "\n")
		confirmBackdrop.Visible = true
	end

	local dungCards: {
		[string]: {
			tierBadge: TextLabel,
			statusBadge: Frame,
			statusLbl: TextLabel,
			info: TextLabel,
			rewardLbl: TextLabel,
			keyBadgeLbl: TextLabel,
			sweepBtn: TextButton,
		},
	} = {}

	for _, d in GameConfig.DUNGEONS do
		local dCol = Color3.fromHex(d.accentHex)
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, -8, 0, 120)
		card.BackgroundColor3 = Color3.fromHex("#1F1510")
		card.ClipsDescendants = true
		card.ZIndex = 44
		card.Parent = dungScroll
		Theme.addCorner(card, 12)
		Theme.addStroke(card, dCol, 2.2)

		local bgBanner = Instance.new("ImageLabel")
		bgBanner.Size = UDim2.fromScale(1, 1)
		bgBanner.BackgroundTransparency = 1
		bgBanner.Image = (AssetIds.DUNGEON_BANNERS and AssetIds.DUNGEON_BANNERS[d.id]) or ""
		bgBanner.ScaleType = Enum.ScaleType.Crop
		bgBanner.ZIndex = 44
		bgBanner.Parent = card

		-- Ribbon tag top-left
		local tagFlag = Instance.new("Frame")
		tagFlag.Position = UDim2.fromOffset(10, 8)
		tagFlag.Size = UDim2.fromOffset(22, 22)
		tagFlag.BackgroundColor3 = dCol
		tagFlag.ZIndex = 46
		tagFlag.Parent = card
		Theme.addCorner(tagFlag, 6)
		Theme.addStroke(tagFlag, Theme.COL_WOOD_DARK, 1.5)
		local tagKeyImg = Instance.new("ImageLabel")
		tagKeyImg.AnchorPoint = Vector2.new(0.5, 0.5)
		tagKeyImg.Position = UDim2.fromScale(0.5, 0.5)
		tagKeyImg.Size = UDim2.fromOffset(16, 16)
		tagKeyImg.BackgroundTransparency = 1
		tagKeyImg.Image = (AssetIds.DUNGEON_KEYS and AssetIds.DUNGEON_KEYS[d.id]) or ""
		tagKeyImg.ScaleType = Enum.ScaleType.Fit
		tagKeyImg.ZIndex = 47
		tagKeyImg.Parent = tagFlag

		local nameLbl = Theme.makeLabel(card, d.name, UDim2.new(1, -210, 0, 24), UDim2.fromOffset(38, 7), Theme.COL_CREAM_TEXT, 16, Enum.TextXAlignment.Left, true)
		nameLbl.ZIndex = 46
		Theme.addTextOutline(nameLbl, Theme.COL_WOOD_DARK, 2)

		local infoLbl = Theme.makeLabel(card, "", UDim2.new(1, -346, 0, 34), UDim2.fromOffset(196, 34), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, false)
		infoLbl.TextYAlignment = Enum.TextYAlignment.Top
		infoLbl.ZIndex = 46
		Theme.addTextOutline(infoLbl, Theme.COL_WOOD_DARK, 1.4)

		local tierPill = Instance.new("Frame")
		tierPill.Position = UDim2.fromOffset(196, 86)
		tierPill.Size = UDim2.fromOffset(70, 22)
		tierPill.BackgroundColor3 = dCol
		tierPill.ZIndex = 46
		tierPill.Parent = card
		Theme.addCorner(tierPill, 99)
		Theme.addStroke(tierPill, Theme.COL_WOOD_DARK, 1.5)
		local tierBadge = Theme.makeLabel(tierPill, "P.1", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_WOOD_DARK, 11, Enum.TextXAlignment.Center, true)
		tierBadge.ZIndex = 47

		local statusBadge = Instance.new("Frame")
		statusBadge.Position = UDim2.fromOffset(272, 86)
		statusBadge.Size = UDim2.fromOffset(72, 22)
		statusBadge.BackgroundColor3 = Theme.COL_GREEN_DARK
		statusBadge.ZIndex = 46
		statusBadge.Parent = card
		Theme.addCorner(statusBadge, 99)
		local statusLbl = Theme.makeLabel(statusBadge, "PRÊT", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
		statusLbl.ZIndex = 47

		local rewardLbl = Theme.makeLabel(card, "", UDim2.new(1, -496, 0, 22), UDim2.fromOffset(350, 86), Theme.COL_GOLD_LIGHT, 11, Enum.TextXAlignment.Left, true)
		rewardLbl.ZIndex = 46
		Theme.addTextOutline(rewardLbl, Theme.COL_WOOD_DARK, 1.4)

		-- Right controls: Key count pill + Entrer + Balayer
		local keyPill = Instance.new("Frame")
		keyPill.Position = UDim2.new(1, -142, 0, 10)
		keyPill.Size = UDim2.fromOffset(130, 26)
		keyPill.BackgroundColor3 = Color3.fromHex("#18100C")
		keyPill.BackgroundTransparency = 0.15
		keyPill.ZIndex = 46
		keyPill.Parent = card
		Theme.addCorner(keyPill, 99)
		Theme.addStroke(keyPill, dCol, 1.5)
		local kpImg = Instance.new("ImageLabel")
		kpImg.AnchorPoint = Vector2.new(0, 0.5)
		kpImg.Position = UDim2.new(0, 8, 0.5, 0)
		kpImg.Size = UDim2.fromOffset(18, 18)
		kpImg.BackgroundTransparency = 1
		kpImg.Image = (AssetIds.DUNGEON_KEYS and AssetIds.DUNGEON_KEYS[d.id]) or ""
		kpImg.ScaleType = Enum.ScaleType.Fit
		kpImg.ZIndex = 47
		kpImg.Parent = keyPill
		local keyBadgeLbl = Theme.makeLabel(keyPill, "3/5", UDim2.new(1, -30, 1, 0), UDim2.fromOffset(28, 0), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Center, true)
		keyBadgeLbl.ZIndex = 47

		local enterBtn = Theme.makeButton(card, "Entrer", UDim2.fromOffset(130, 38), UDim2.new(1, -142, 0, 42), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 15)
		enterBtn.ZIndex = 47
		local sweepBtn = Theme.makeButton(card, "Balayer", UDim2.fromOffset(130, 28), UDim2.new(1, -142, 0, 84), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 12)
		sweepBtn.ZIndex = 47

		sweepBtn.MouseButton1Click:Connect(function()
			sendAction("SweepDungeon", d.id)
		end)
		enterBtn.MouseButton1Click:Connect(function()
			openDungeonConfirm(d)
		end)

		dungCards[d.id] = {
			tierBadge = tierBadge,
			statusBadge = statusBadge,
			statusLbl = statusLbl,
			info = infoLbl,
			rewardLbl = rewardLbl,
			keyBadgeLbl = keyBadgeLbl,
			sweepBtn = sweepBtn,
		}
	end

	-- =========================================================================
	-- 2. REDESIGNED SHOP PAGE (IMG_4935: Mushroom Merchant Counter + 4 Tabs)
	-- =========================================================================
	local shopHeroBanner = Instance.new("Frame")
	shopHeroBanner.Size = UDim2.new(1, 0, 0, 126)
	shopHeroBanner.BackgroundColor3 = Color3.fromHex("#57341E")
	shopHeroBanner.ClipsDescendants = true
	shopHeroBanner.ZIndex = 43
	shopHeroBanner.Parent = shopPage
	Theme.addCorner(shopHeroBanner, 12)
	Theme.addStroke(shopHeroBanner, Theme.COL_GOLD_MAIN, 2)

	local merchImg = Instance.new("ImageLabel")
	merchImg.Size = UDim2.fromScale(1, 1)
	merchImg.Position = UDim2.new()
	merchImg.BackgroundTransparency = 1
	merchImg.Image = AssetIds.SHOP_UI.MerchantWide or AssetIds.SHOP_MERCHANT_BANNER or ""
	merchImg.ScaleType = Enum.ScaleType.Crop
	merchImg.ZIndex = 43
	merchImg.Parent = shopHeroBanner

	local merchScrim = Instance.new("Frame")
	merchScrim.Size = UDim2.fromScale(0.54, 1)
	merchScrim.BackgroundColor3 = Color3.fromHex("#1A0F0A")
	merchScrim.BackgroundTransparency = 0.22
	merchScrim.BorderSizePixel = 0
	merchScrim.ZIndex = 44
	merchScrim.Parent = shopHeroBanner
	local scrimGrad = Instance.new("UIGradient")
	scrimGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.7, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	scrimGrad.Parent = merchScrim

	local merchTitle = Theme.makeLabel(shopHeroBanner, "Comptoir du Marchand\nChampignon", UDim2.new(0.52, 0, 0, 58), UDim2.fromOffset(18, 34), Theme.COL_GOLD_LIGHT, 17, Enum.TextXAlignment.Left, true)
	merchTitle.ZIndex = 45
	Theme.addTextOutline(merchTitle, Theme.COL_WOOD_DARK, 2.2)

	local shopSubTab: ShopSubTab = "Offers"
	local shopTabsBar = Instance.new("Frame")
	shopTabsBar.Position = UDim2.fromOffset(0, 132)
	shopTabsBar.Size = UDim2.new(1, 0, 0, 38)
	shopTabsBar.BackgroundTransparency = 1
	shopTabsBar.ZIndex = 43
	shopTabsBar.Parent = shopPage

	local shopScroll = Instance.new("ScrollingFrame")
	shopScroll.Position = UDim2.fromOffset(0, 176)
	shopScroll.Size = UDim2.new(1, 0, 1, -176)
	shopScroll.BackgroundTransparency = 1
	shopScroll.BorderSizePixel = 0
	shopScroll.ScrollBarThickness = 6
	shopScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	shopScroll.CanvasSize = UDim2.new()
	shopScroll.ZIndex = 43
	shopScroll.Parent = shopPage
	local shopList = Instance.new("UIListLayout")
	shopList.Padding = UDim.new(0, 10)
	shopList.Parent = shopScroll

	local TAB_DEFS: { { key: ShopSubTab, label: string } } = {
		{ key = "Offers", label = "Durée limitée" },
		{ key = "Passes", label = "Passes VIP" },
		{ key = "Skins", label = "Cosmétiques" },
		{ key = "Market", label = "Épicerie" },
	}
	local tabButtons: { [ShopSubTab]: TextButton } = {}

	local rebuildShopList: () -> ()

	local function refreshTabStyles()
		for k, btn in tabButtons do
			Theme.setDarkButtonText(btn, k == shopSubTab)
			local grad = btn:FindFirstChildOfClass("UIGradient")
			if grad then
				if k == shopSubTab then
					grad.Color = ColorSequence.new(Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK)
				else
					grad.Color = ColorSequence.new(Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT)
				end
			end
		end
	end

	for i, td in TAB_DEFS do
		local xPos = (i - 1) * 0.252
		local btn = Theme.makeButton(shopTabsBar, td.label, UDim2.fromScale(0.244, 1), UDim2.fromScale(xPos, 0), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 13)
		btn.TextScaled = true
		local tLim = Instance.new("UITextSizeConstraint")
		tLim.MaxTextSize = 13
		tLim.MinTextSize = 9
		tLim.Parent = btn
		btn.ZIndex = 44
		btn.MouseButton1Click:Connect(function()
			shopSubTab = td.key
			refreshTabStyles()
			rebuildShopList()
		end)
		tabButtons[td.key] = btn
	end
	refreshTabStyles()

	local function addSectionHeader(title: string, col: Color3)
		local hdr = Instance.new("Frame")
		hdr.Size = UDim2.new(1, -10, 0, 32)
		hdr.ZIndex = 44
		hdr.Parent = shopScroll
		Theme.styleWood(hdr, 8, col)
		Theme.makeLabel(hdr, title, UDim2.new(1, -16, 1, 0), UDim2.fromOffset(10, 0), Theme.COL_GOLD_LIGHT, 14, Enum.TextXAlignment.Left, true).ZIndex = 45
	end

	rebuildShopList = function()
		for _, c in shopScroll:GetChildren() do
			if c:IsA("Frame") then
				c:Destroy()
			end
		end
		if not latestState then
			return
		end
		local p = latestState.profile

		if shopSubTab == "Offers" then
			-- === Cadeaux Quotidiens sur 7 Jours + Défilé Infini (100 Récompenses) + Cartes Privilège ===
			local today = math.floor(os.time() / 86400)
			local dailyClaimed = (p.lastDailyGiftDay or 0) == today
			local streak = p.dailyGiftStreak or 0
			local nextDay = (streak % 7) + 1
			local isVip = p.ownedPasses.Vip == true
			local isSpeed = p.ownedPasses.Speed2x == true
			local remSec = 86400 - (os.time() % 86400)
			local clockTxt = string.format("%02d:%02d:%02d", math.floor(remSec / 3600), math.floor((remSec % 3600) / 60), remSec % 60)

			local dailyCard = Instance.new("Frame")
			dailyCard.Size = UDim2.new(1, -10, 0, 152)
			dailyCard.ZIndex = 44
			dailyCard.Parent = shopScroll
			Theme.styleParchment(dailyCard, 12, Theme.COL_GOLD_MAIN)

			local ribbonBadge = Theme.makePillBadge(dailyCard, "Cadeaux de la Semaine (7 Jours)", Color3.fromHex("#DC2626"), UDim2.fromOffset(10, 6), UDim2.fromOffset(224, 22))
			ribbonBadge.ZIndex = 46
			Theme.makeLabel(dailyCard, `Reset : {clockTxt}`, UDim2.fromOffset(130, 20), UDim2.new(1, -142, 0, 7), Color3.fromHex("#15803D"), 11, Enum.TextXAlignment.Right, true).ZIndex = 45

			local weekGrid = Instance.new("Frame")
			weekGrid.Position = UDim2.fromOffset(8, 34)
			weekGrid.Size = UDim2.new(1, -16, 0, 110)
			weekGrid.BackgroundTransparency = 1
			weekGrid.ZIndex = 45
			weekGrid.Parent = dailyCard
			local wgLayout = Instance.new("UIGridLayout")
			wgLayout.CellSize = UDim2.fromScale(0.135, 1)
			wgLayout.CellPadding = UDim2.fromScale(0.009, 0)
			wgLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
			wgLayout.Parent = weekGrid

			for _, gd in MonetizationConfig.WEEKLY_DAILY_GIFTS do
				local isClaimedDay = if dailyClaimed then (gd.day <= streak) else (gd.day < nextDay)
				local isTodayReady = (not dailyClaimed) and (gd.day == nextDay)
				local isDay7 = (gd.day == 7)

				local dCell = Instance.new("TextButton")
				dCell.Text = ""
				dCell.AutoButtonColor = false
				dCell.BackgroundColor3 = if isTodayReady
					then Color3.fromHex("#DCFCE7")
					elseif isClaimedDay then Color3.fromHex("#D6C7AC")
					elseif isDay7 then Color3.fromHex("#FEF3C7")
					else Theme.COL_PARCHMENT_TOP
				dCell.ZIndex = 45
				dCell.Parent = weekGrid
				Theme.addCorner(dCell, 10)
				Theme.addStroke(dCell, if isTodayReady then Theme.COL_GREEN_DARK elseif isDay7 then Theme.COL_GOLD_MAIN else Theme.COL_WOOD_STROKE, if isTodayReady or isDay7 then 2.2 else 1.4)

				local dayBadge = Theme.makePillBadge(dCell, `J{gd.day}`, if isTodayReady then Theme.COL_GREEN_DARK elseif isDay7 then Theme.COL_GOLD_DARK else Theme.COL_WOOD_DARK, UDim2.new(0.5, -18, 0, 4), UDim2.fromOffset(36, 16))
				dayBadge.ZIndex = 47

				local ic = Instance.new("ImageLabel")
				ic.AnchorPoint = Vector2.new(0.5, 0)
				ic.Position = UDim2.new(0.5, 0, 0, 23)
				ic.Size = UDim2.fromOffset(34, 34)
				ic.BackgroundTransparency = 1
				ic.Image = if isDay7 then (AssetIds.DAILY_GIFT_ICON or AssetIds.PROPS.Chest) else AssetIds.UI_ICONS.Diamond
				ic.ImageTransparency = if isClaimedDay then 0.45 else 0
				ic.ScaleType = Enum.ScaleType.Fit
				ic.ZIndex = 46
				ic.Parent = dCell

				local gAmt = (gd.rewards.gems or 0) + (if isVip then 100 else 0)
				Theme.makeLabel(dCell, `+{gAmt}`, UDim2.new(1, -4, 0, 14), UDim2.fromOffset(2, 58), Theme.COL_INK_DARK, 10, Enum.TextXAlignment.Center, true).ZIndex = 46
				local extraTxt = if isDay7 then "Coffre !" elseif gd.rewards.keys then `+{gd.rewards.keys} Clés` elseif gd.rewards.petTickets then `+{gd.rewards.petTickets} T.` else `+{gd.rewards.lanternCharges or 0} L.`
				Theme.makeLabel(dCell, extraTxt, UDim2.new(1, -4, 0, 12), UDim2.fromOffset(2, 72), Theme.COL_INK_MUTED, 9, Enum.TextXAlignment.Center, false).ZIndex = 46

				local stLbl = Theme.makeLabel(
					dCell,
					if isClaimedDay then "Reçu ✓" elseif isTodayReady then "RÉCLAMER" else "À venir",
					UDim2.new(1, -6, 0, 16),
					UDim2.new(0, 3, 1, -18),
					if isTodayReady then Theme.COL_GREEN_DARK elseif isClaimedDay then Theme.COL_INK_MUTED else Theme.COL_WOOD_DARK,
					9,
					Enum.TextXAlignment.Center,
					true
				)
				stLbl.ZIndex = 47
				if isTodayReady then
					dCell.MouseButton1Click:Connect(function()
						sendAction("ClaimDailyGift")
					end)
				end
			end

			-- === Défilé Infini ("Forever Pack" — 100 Récompenses progressives) ===
			local curFpStep = p.foreverPackStep or 0
			local unlockedUpTo = p.foreverPackUnlockedUpTo or 0
			addSectionHeader(`DÉFILÉ INFINI — PALIER {curFpStep}/{MonetizationConfig.FOREVER_PACK_MAX_STEP}`, Color3.fromHex("#0EA5E9"))

			local fpContainer = Instance.new("Frame")
			fpContainer.Size = UDim2.new(1, -10, 0, 164)
			fpContainer.ZIndex = 44
			fpContainer.Parent = shopScroll
			Theme.styleDarkCard(fpContainer, 12, Color3.fromHex("#38BDF8"))

			Theme.makeLabel(
				fpContainer,
				"2 gratuits → 1 achat débloque les 3 suivants ! Cosmétiques exclusifs aux paliers 30 (Ailes), 60 (Aura) & 100 (Monture Astrale).",
				UDim2.new(1, -20, 0, 18),
				UDim2.fromOffset(10, 6),
				Color3.fromHex("#BAE6FD"),
				10,
				Enum.TextXAlignment.Left,
				true
			).ZIndex = 45

			local fpRow = Instance.new("Frame")
			fpRow.Position = UDim2.fromOffset(10, 28)
			fpRow.Size = UDim2.new(1, -20, 0, 128)
			fpRow.BackgroundTransparency = 1
			fpRow.ZIndex = 45
			fpRow.Parent = fpContainer
			local fpLayout = Instance.new("UIGridLayout")
			fpLayout.CellSize = UDim2.fromScale(0.16, 1)
			fpLayout.CellPadding = UDim2.fromScale(0.008, 0)
			fpLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
			fpLayout.Parent = fpRow

			local maxVisible = math.min(MonetizationConfig.FOREVER_PACK_MAX_STEP, curFpStep + 5)
			for sIdx = curFpStep + 1, maxVisible do
				local stepDef = MonetizationConfig.FOREVER_PACK_STEPS[sIdx]
				if not stepDef then
					continue
				end
				local isNext = (sIdx == curFpStep + 1)
				local isAvailFree = stepDef.isFree or (sIdx <= unlockedUpTo)
				local isMilestone = (sIdx == 30 or sIdx == 60 or sIdx == 100)

				local sCard = Instance.new("Frame")
				sCard.BackgroundColor3 = if isMilestone
					then Color3.fromHex("#4C1D95")
					elseif isNext and isAvailFree then Color3.fromHex("#14532D")
					elseif isNext then Color3.fromHex("#422006")
					else Color3.fromHex("#2B180F")
				sCard.ZIndex = 45
				sCard.Parent = fpRow
				Theme.addCorner(sCard, 10)
				Theme.addStroke(
					sCard,
					if isMilestone then Theme.COL_GOLD_LIGHT elseif isNext then Color3.fromHex("#38BDF8") else Theme.COL_WOOD_STROKE,
					if isNext or isMilestone then 2.2 else 1.2
				)

				local pBadgeTxt = stepDef.badge or `#{sIdx}`
				local pBadgeCol = if isMilestone then Color3.fromHex("#D946EF") elseif isAvailFree then Theme.COL_GREEN_DARK else Theme.COL_GOLD_DARK
				Theme.makePillBadge(sCard, pBadgeTxt, pBadgeCol, UDim2.fromOffset(4, 4), UDim2.new(1, -8, 0, 16)).ZIndex = 47

				local iconId = if stepDef.rewards.mountSkinId
					then (AssetIds.MOUNTS[stepDef.rewards.mountSkinId] or AssetIds.PROPS.Chest)
					elseif stepDef.rewards.wingSkinId then AssetIds.WINGS.Feather
					elseif stepDef.rewards.heroAuraId then AssetIds.UI_ICONS.AuraSlot
					elseif stepDef.rewards.gems then AssetIds.UI_ICONS.Diamond
					elseif stepDef.rewards.petTickets then AssetIds.UI_ICONS.PetTicket
					else AssetIds.PROPS.Lantern

				local sImg = Instance.new("ImageLabel")
				sImg.AnchorPoint = Vector2.new(0.5, 0)
				sImg.Position = UDim2.new(0.5, 0, 0, 24)
				sImg.Size = UDim2.fromOffset(36, 36)
				sImg.BackgroundTransparency = 1
				sImg.Image = iconId
				sImg.ScaleType = Enum.ScaleType.Fit
				sImg.ZIndex = 46
				sImg.Parent = sCard

				Theme.makeLabel(sCard, stepDef.title, UDim2.new(1, -8, 0, 26), UDim2.fromOffset(4, 62), Theme.COL_CREAM_TEXT, 9, Enum.TextXAlignment.Center, true).ZIndex = 46

				if isNext then
					if isAvailFree then
						local cBtn = Theme.makeButton(sCard, "GRATUIT", UDim2.new(1, -8, 0, 30), UDim2.new(0, 4, 1, -34), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 10)
						cBtn.ZIndex = 47
						cBtn.MouseButton1Click:Connect(function()
							sendAction("ClaimForeverPack")
						end)
					else
						local bBtn = Theme.makeRobuxButton(sCard, tostring(stepDef.robux), UDim2.new(1, -8, 0, 30), UDim2.new(0, 4, 1, -34), false, nil, false, 11)
						bBtn.ZIndex = 47
						bBtn.MouseButton1Click:Connect(function()
							sendAction("PurchaseForeverPack")
						end)
					end
				else
					local stText = if isAvailFree then "Débloqué ✓" else `Palier #{sIdx}`
					Theme.makeLabel(sCard, stText, UDim2.new(1, -8, 0, 22), UDim2.new(0, 4, 1, -26), if isAvailFree then Theme.COL_GREEN_LIGHT else Theme.COL_INK_MUTED, 9, Enum.TextXAlignment.Center, true).ZIndex = 46
				end
			end

			if maxVisible < MonetizationConfig.FOREVER_PACK_MAX_STEP then
				local fogCard = Instance.new("Frame")
				fogCard.BackgroundColor3 = Color3.fromHex("#18100C")
				fogCard.ZIndex = 45
				fogCard.Parent = fpRow
				Theme.addCorner(fogCard, 10)
				Theme.addStroke(fogCard, Theme.COL_WOOD_STROKE, 1.4)
				Theme.makeLabel(fogCard, "???", UDim2.new(1, 0, 0, 34), UDim2.fromOffset(0, 26), Theme.COL_GOLD_LIGHT, 22, Enum.TextXAlignment.Center, true).ZIndex = 46
				Theme.makeLabel(fogCard, "Suite cachée\njusqu'au 100 !", UDim2.new(1, -8, 0, 34), UDim2.fromOffset(4, 68), Theme.COL_CREAM_TEXT, 9, Enum.TextXAlignment.Center, false).ZIndex = 46
			elseif curFpStep >= MonetizationConfig.FOREVER_PACK_MAX_STEP then
				Theme.makeLabel(fpRow, "Défilé Infini 100/100 complété ! Bravo !", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_GOLD_LIGHT, 15, Enum.TextXAlignment.Center, true).ZIndex = 47
			end

			local privStrip = Instance.new("Frame")
			privStrip.Size = UDim2.new(1, -10, 0, 88)
			privStrip.BackgroundTransparency = 1
			privStrip.ZIndex = 44
			privStrip.Parent = shopScroll

			local function makePrivCard(xPos: number, titleTxt: string, subTxt: string, active: boolean, bgImgId: string, strokeCol: Color3)
				local card = Instance.new("TextButton")
				card.Position = UDim2.fromScale(xPos, 0)
				card.Size = UDim2.fromScale(0.49, 1)
				card.BackgroundColor3 = Color3.fromHex("#1F120C")
				card.ClipsDescendants = true
				card.Text = ""
				card.AutoButtonColor = false
				card.ZIndex = 44
				card.Parent = privStrip
				Theme.addCorner(card, 12)
				Theme.addStroke(card, strokeCol, 2)

				local artBg = Instance.new("ImageLabel")
				artBg.Size = UDim2.fromScale(1, 1)
				artBg.BackgroundTransparency = 1
				artBg.Image = bgImgId
				artBg.ScaleType = Enum.ScaleType.Crop
				artBg.ZIndex = 44
				artBg.Parent = card
				Theme.addCorner(artBg, 12)

				local leftScrim = Instance.new("Frame")
				leftScrim.Size = UDim2.fromScale(0.74, 1)
				leftScrim.BackgroundColor3 = Color3.fromHex("#120906")
				leftScrim.BorderSizePixel = 0
				leftScrim.ZIndex = 45
				leftScrim.Parent = card
				Theme.addCorner(leftScrim, 12)
				local lGrad = Instance.new("UIGradient")
				lGrad.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.14),
					NumberSequenceKeypoint.new(0.7, 0.45),
					NumberSequenceKeypoint.new(1, 1),
				})
				lGrad.Parent = leftScrim

				local tLbl = Theme.makeLabel(card, titleTxt, UDim2.new(1, -20, 0, 24), UDim2.fromOffset(12, 8), Theme.COL_GOLD_LIGHT, 15, Enum.TextXAlignment.Left, true)
				tLbl.ZIndex = 46
				Theme.addTextOutline(tLbl, Theme.COL_WOOD_DARK, 1.6)
				local sLbl = Theme.makeLabel(card, subTxt, UDim2.new(1, -20, 0, 18), UDim2.fromOffset(12, 34), Color3.fromHex("#FEF3C7"), 11, Enum.TextXAlignment.Left, true)
				sLbl.ZIndex = 46
				Theme.addTextOutline(sLbl, Theme.COL_WOOD_DARK, 1.3)

				local stPill = Theme.makePillBadge(card, if active then "Actif ✓" else "Activer →", if active then Theme.COL_GREEN_DARK else Color3.fromHex("#3B2114"), UDim2.fromOffset(12, 60), UDim2.fromOffset(88, 22))
				stPill.ZIndex = 46
				card.MouseButton1Click:Connect(function()
					shopSubTab = "Passes"
					refreshTabStyles()
					rebuildShopList()
				end)
			end
			makePrivCard(0, "Carte VIP Dorée", "+35% Or & +100 💎/jour", isVip, AssetIds.SHOP_UI.VipCardBg, Theme.COL_GOLD_LIGHT)
			makePrivCard(0.51, "Carte Vitesse x2", "Combats 2x plus rapides", isSpeed, AssetIds.SHOP_UI.SpeedCardBg, Color3.fromHex("#60A5FA"))

			addSectionHeader("BOUTIQUE À DURÉE LIMITÉE", Color3.fromHex("#DC2626"))
			local offersGridHolder = Instance.new("Frame")
			offersGridHolder.Size = UDim2.new(1, -10, 0, 10)
			offersGridHolder.AutomaticSize = Enum.AutomaticSize.Y
			offersGridHolder.BackgroundTransparency = 1
			offersGridHolder.ZIndex = 44
			offersGridHolder.Parent = shopScroll
			local offersGrid = Instance.new("UIGridLayout")
			offersGrid.CellSize = UDim2.new(0.49, 0, 0, 222)
			offersGrid.CellPadding = UDim2.new(0.02, 0, 0, 12)
			offersGrid.Parent = offersGridHolder

			for _, key in MonetizationConfig.DEV_PRODUCT_ORDER do
				local prod = MonetizationConfig.DEV_PRODUCTS[key]
				if prod.category == "Bundle" then
					local accent = Color3.fromHex(prod.accentHex)
					local darkBot = accent:Lerp(Color3.fromHex("#0D0710"), 0.78)
					local darkTop = accent:Lerp(Color3.fromHex("#1F111A"), 0.62)

					local card = Instance.new("Frame")
					card.BackgroundColor3 = Color3.new(1, 1, 1)
					card.BorderSizePixel = 0
					card.ClipsDescendants = true
					card.ZIndex = 44
					card.Parent = offersGridHolder
					Theme.addCorner(card, 14)
					Theme.addStroke(card, accent, 2.8)
					local cardGrad = Instance.new("UIGradient")
					cardGrad.Rotation = 115
					cardGrad.Color = ColorSequence.new(darkTop, darkBot)
					cardGrad.Parent = card

					-- Top blazing title banner
					local topBanner = Instance.new("Frame")
					topBanner.Size = UDim2.new(1, 0, 0, 34)
					topBanner.BackgroundColor3 = Color3.new(1, 1, 1)
					topBanner.BorderSizePixel = 0
					topBanner.ZIndex = 45
					topBanner.Parent = card
					Theme.addCorner(topBanner, 12)
					local tbGrad = Instance.new("UIGradient")
					tbGrad.Color = ColorSequence.new(accent, accent:Lerp(Color3.fromHex("#1A0A08"), 0.45))
					tbGrad.Parent = topBanner

					local hdrLbl = Theme.makeLabel(topBanner, string.upper(prod.title), UDim2.new(1, -92, 1, 0), UDim2.fromOffset(10, 0), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Left, true)
					hdrLbl.ZIndex = 46
					Theme.addTextOutline(hdrLbl, Color3.fromHex("#120605"), 1.8)

					local pctTxt = if prod.key == "SecretHunterBundle" then "VALEUR x15" elseif prod.badge and prod.badge:find("x") then "VALEUR x10" else "PROMO -80%"
					local valPill = Theme.makePillBadge(card, pctTxt, Color3.fromHex("#DC2626"), UDim2.new(1, -82, 0, 5), UDim2.fromOffset(76, 22))
					valPill.ZIndex = 48
					valPill.Rotation = 3
					Theme.addStroke(valPill, Theme.COL_GOLD_LIGHT, 1.5)

					-- Left Spotlight Showcase Frame
					local spotBox = Instance.new("Frame")
					spotBox.Position = UDim2.fromOffset(10, 42)
					spotBox.Size = UDim2.new(0.41, -10, 0, 118)
					spotBox.ZIndex = 45
					spotBox.Parent = card
					Theme.styleRarityTile(spotBox, accent, 12, true)
					Theme.addStroke(spotBox, Theme.COL_GOLD_LIGHT, 2)

					local spotTag = Theme.makeLabel(spotBox, if prod.oneTime then "PACK UNIQUE" else "SUPER DEAL", UDim2.new(1, -8, 0, 16), UDim2.fromOffset(4, 4), Theme.COL_GOLD_LIGHT, 9, Enum.TextXAlignment.Center, true)
					spotTag.ZIndex = 47
					Theme.addTextOutline(spotTag, Color3.fromHex("#120605"), 1.4)

					if prod.artKind then
						ArtIcons.build(spotBox, prod.artKind, UDim2.fromOffset(74, 74), UDim2.fromScale(0.5, 0.56), accent, 47)
					else
						local heroImg = Instance.new("ImageLabel")
						heroImg.AnchorPoint = Vector2.new(0.5, 0.5)
						heroImg.Position = UDim2.fromScale(0.5, 0.56)
						heroImg.Size = UDim2.fromOffset(74, 74)
						heroImg.BackgroundTransparency = 1
						heroImg.Image = (AssetIds.DIAMOND_PACKS and AssetIds.DIAMOND_PACKS.PackRoyal) or AssetIds.UI_ICONS.Diamond
						heroImg.ScaleType = Enum.ScaleType.Fit
						heroImg.ZIndex = 47
						heroImg.Parent = spotBox
					end

					-- Right Compact Reward Stack (dense, readable, zero dead space)
					local rightCol = Instance.new("Frame")
					rightCol.Position = UDim2.new(0.41, 6, 0, 42)
					rightCol.Size = UDim2.new(0.59, -16, 0, 118)
					rightCol.BackgroundTransparency = 1
					rightCol.ZIndex = 45
					rightCol.Parent = card
					local rLayout = Instance.new("UIListLayout")
					rLayout.Padding = UDim.new(0, 5)
					rLayout.SortOrder = Enum.SortOrder.LayoutOrder
					rLayout.Parent = rightCol

					local rewardRows: { { img: string?, artKind: string?, txt: string, col: Color3 } } = {}
					if prod.rewards then
						if prod.rewards.gems then
							table.insert(rewardRows, { img = AssetIds.UI_ICONS.Diamond, txt = `+{Theme.formatNum(prod.rewards.gems)} Diamants`, col = Color3.fromHex("#38BDF8") })
						end
						if prod.rewards.lanternCharges then
							table.insert(rewardRows, { img = AssetIds.PROPS.Lantern, txt = `+{Theme.formatNum(prod.rewards.lanternCharges)} Charges`, col = Color3.fromHex("#F59E0B") })
						end
						if prod.rewards.petTickets then
							table.insert(rewardRows, { img = AssetIds.UI_ICONS.PetTicket, txt = `+{prod.rewards.petTickets} Tickets Pet`, col = Color3.fromHex("#4ADE80") })
						end
						if prod.rewards.skillTickets then
							table.insert(rewardRows, { img = AssetIds.UI_ICONS.SkillTicket, txt = `+{prod.rewards.skillTickets} Tickets Sort`, col = Color3.fromHex("#60A5FA") })
						end
						if prod.rewards.keys and #rewardRows < 4 then
							table.insert(rewardRows, { img = AssetIds.DUNGEON_KEYS.GoldMine, txt = `+{prod.rewards.keys} Clés Donjon`, col = Color3.fromHex("#FB923C") })
						end
					end

					for rIdx = 1, math.min(4, #rewardRows) do
						local rw = rewardRows[rIdx]
						local rowFrame = Instance.new("Frame")
						rowFrame.LayoutOrder = rIdx
						rowFrame.Size = UDim2.new(1, 0, 0, 25)
						rowFrame.BackgroundColor3 = Color3.fromHex("#130A14")
						rowFrame.BackgroundTransparency = 0.20
						rowFrame.ZIndex = 46
						rowFrame.Parent = rightCol
						Theme.addCorner(rowFrame, 7)
						Theme.addStroke(rowFrame, rw.col, 1.3)

						if rw.img then
							local ic = Instance.new("ImageLabel")
							ic.AnchorPoint = Vector2.new(0, 0.5)
							ic.Position = UDim2.new(0, 5, 0.5, 0)
							ic.Size = UDim2.fromOffset(18, 18)
							ic.BackgroundTransparency = 1
							ic.Image = rw.img
							ic.ScaleType = Enum.ScaleType.Fit
							ic.ZIndex = 47
							ic.Parent = rowFrame
						end
						local lbl = Theme.makeLabel(rowFrame, rw.txt, UDim2.new(1, -28, 1, 0), UDim2.fromOffset(26, 0), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, true)
						lbl.ZIndex = 47
						Theme.addTextOutline(lbl, Color3.fromHex("#09040A"), 1.3)
					end

					-- Bottom Action Bar with Anchor Crossed-Out Price + Bold Buy CTA
					local bought = prod.oneTime == true and (p.boughtProducts[key] == true or (key == "StarterBundle" and p.starterBundleBought))
					local anchorRobux = math.floor(prod.robux * 5)
					local anchorLbl = Theme.makeLabel(card, `R$ {anchorRobux}`, UDim2.fromOffset(68, 22), UDim2.new(0, 10, 1, -40), Color3.fromHex("#FCA5A5"), 11, Enum.TextXAlignment.Center, true)
					anchorLbl.ZIndex = 47
					local strike = Instance.new("Frame")
					strike.AnchorPoint = Vector2.new(0.5, 0.5)
					strike.Position = UDim2.fromScale(0.5, 0.5)
					strike.Size = UDim2.new(0.82, 0, 0, 2)
					strike.Rotation = -8
					strike.BackgroundColor3 = Color3.fromHex("#EF4444")
					strike.BorderSizePixel = 0
					strike.ZIndex = 48
					strike.Parent = anchorLbl

					local buyBtn = Theme.makeRobuxButton(
						card,
						tostring(prod.robux),
						UDim2.new(1, -92, 0, 38),
						UDim2.new(0, 82, 1, -48),
						bought,
						"OBTENU",
						false,
						15
					)
					buyBtn.ZIndex = 47
					if not bought then
						buyBtn.MouseButton1Click:Connect(function()
							sendAction("PurchaseProduct", key)
						end)
					end
				end
			end

		elseif shopSubTab == "Passes" then
			addSectionHeader("PASSES PERMANENTS (AUTO-FORGE GRATUIT POUR TOUS !)", Theme.COL_GOLD_MAIN)
			for _, key in MonetizationConfig.GAMEPASS_ORDER do
				local gp = MonetizationConfig.GAMEPASSES[key]
				local owned = p.ownedPasses[key] == true
				local accent = Color3.fromHex(gp.accentHex)
				local card = Instance.new("Frame")
				card.Size = UDim2.new(1, -10, 0, 88)
				card.ZIndex = 44
				card.Parent = shopScroll
				Theme.styleParchment(card, 12, if owned then Theme.COL_GREEN_DARK else accent)

				local artBox = Instance.new("Frame")
				artBox.Position = UDim2.fromOffset(10, 10)
				artBox.Size = UDim2.fromOffset(68, 68)
				artBox.ZIndex = 45
				artBox.Parent = card
				Theme.styleDarkCard(artBox, 10, accent)
				ArtIcons.build(artBox, gp.iconKind, UDim2.fromOffset(48, 48), UDim2.fromScale(0.5, 0.5), accent, 46)

				if gp.badge then
					Theme.makePillBadge(card, gp.badge, accent, UDim2.fromOffset(88, 10), UDim2.fromOffset(86, 20))
				end
				local titleX = if gp.badge then 182 else 88
				Theme.makeLabel(card, gp.title, UDim2.new(1, -titleX - 150, 0, 26), UDim2.fromOffset(titleX, 8), Theme.COL_INK_DARK, 16, Enum.TextXAlignment.Left, true).ZIndex = 45
				Theme.makeLabel(card, gp.description, UDim2.new(1, -240, 0, 44), UDim2.fromOffset(88, 36), Theme.COL_INK_MUTED, 12, Enum.TextXAlignment.Left, false).ZIndex = 45

				local buyBtn = Theme.makeRobuxButton(
					card,
					tostring(gp.robux),
					UDim2.fromOffset(136, 46),
					UDim2.new(1, -148, 0.5, -23),
					owned,
					"ACTIF ✓",
					true,
					16
				)
				buyBtn.ZIndex = 46
				if not owned then
					buyBtn.MouseButton1Click:Connect(function()
						sendAction("PurchasePass", key)
					end)
				end
			end

		elseif shopSubTab == "Skins" then
			addSectionHeader("MONTURES & WARPPORTS (12 COSMÉTIQUES)", Color3.fromHex("#D946EF"))
			for _, m in GameConfig.MOUNT_SKINS do
				local owned = p.ownedMountSkins[m.id] == true
				local equipped = p.equippedMountSkin == m.id
				local rCol = GameConfig.RARITIES[m.rarity].color
				local card = Instance.new("Frame")
				card.Size = UDim2.new(1, -10, 0, 96)
				card.ZIndex = 44
				card.Parent = shopScroll
				Theme.styleParchment(card, 12, if equipped then Theme.COL_GREEN_DARK else rCol)

				local artBox = Instance.new("Frame")
				artBox.Position = UDim2.fromOffset(10, 14)
				artBox.Size = UDim2.fromOffset(68, 68)
				artBox.ZIndex = 45
				artBox.Parent = card
				Theme.styleDarkCard(artBox, 10, rCol)
				AnimeRenderer.buildMountVisual(artBox, m, 46)

				Theme.makePillBadge(card, GameConfig.RARITIES[m.rarity].name, rCol, UDim2.fromOffset(88, 8), UDim2.fromOffset(86, 20))
				Theme.makeLabel(card, m.name, UDim2.new(1, -330, 0, 24), UDim2.fromOffset(182, 6), Theme.COL_INK_DARK, 15, Enum.TextXAlignment.Left, true).ZIndex = 45
				Theme.makeLabel(card, m.description, UDim2.new(1, -242, 0, 24), UDim2.fromOffset(88, 32), Theme.COL_INK_MUTED, 11, Enum.TextXAlignment.Left, false).ZIndex = 45
				if m.activeEffectDesc and m.activeEffectDesc ~= "" then
					Theme.makeLabel(card, m.activeEffectDesc, UDim2.new(1, -242, 0, 32), UDim2.fromOffset(88, 56), Color3.fromHex("#7C3AED"), 11, Enum.TextXAlignment.Left, true).ZIndex = 45
				end

				local isExclusive = m.shopOnly == true or not m.gemCost
				local btnText = if equipped then "RETIRER" elseif owned then "ÉQUIPER" elseif isExclusive then "DÉFILÉ" else `{m.gemCost} 💎`
				local cTop = if equipped then Theme.COL_RED_LIGHT elseif owned then Theme.COL_GREEN_LIGHT elseif isExclusive then Theme.COL_GOLD_LIGHT else Theme.COL_BLUE_LIGHT
				local cBot = if equipped then Theme.COL_RED_DARK elseif owned then Theme.COL_GREEN_DARK elseif isExclusive then Theme.COL_GOLD_DARK else Theme.COL_BLUE_DARK
				local actBtn = Theme.makeButton(card, btnText, UDim2.fromOffset(136, 44), UDim2.new(1, -148, 0.5, -22), cTop, cBot, Theme.COL_WOOD_DARK, 14)
				actBtn.ZIndex = 46
				local mid = m.id
				actBtn.MouseButton1Click:Connect(function()
					if equipped then
						sendAction("EquipMountSkin", "")
					elseif owned then
						sendAction("EquipMountSkin", mid)
					elseif isExclusive then
						shopSubTab = "Offers"
						refreshTabStyles()
						rebuildShopList()
					else
						sendAction("BuyMountSkin", mid)
					end
				end)
			end

			addSectionHeader("AILES & CAPES HÉROS (8 COSMÉTIQUES)", Color3.fromHex("#38BDF8"))
			for _, w in GameConfig.WING_SKINS do
				local owned = p.ownedWingSkins[w.id] == true
				local equipped = p.equippedWingSkin == w.id
				local rCol = GameConfig.RARITIES[w.rarity].color
				local card = Instance.new("Frame")
				card.Size = UDim2.new(1, -10, 0, 86)
				card.ZIndex = 44
				card.Parent = shopScroll
				Theme.styleParchment(card, 12, if equipped then Theme.COL_GREEN_DARK else rCol)

				local artBox = Instance.new("Frame")
				artBox.Position = UDim2.fromOffset(10, 9)
				artBox.Size = UDim2.fromOffset(68, 68)
				artBox.ZIndex = 45
				artBox.Parent = card
				Theme.styleDarkCard(artBox, 10, rCol)
				AnimeRenderer.buildWingVisual(artBox, w, 46)

				Theme.makePillBadge(card, GameConfig.RARITIES[w.rarity].name, rCol, UDim2.fromOffset(88, 10), UDim2.fromOffset(86, 20))
				Theme.makeLabel(card, w.name, UDim2.new(1, -330, 0, 24), UDim2.fromOffset(182, 8), Theme.COL_INK_DARK, 15, Enum.TextXAlignment.Left, true).ZIndex = 45
				Theme.makeLabel(card, w.description, UDim2.new(1, -242, 0, 44), UDim2.fromOffset(88, 36), Theme.COL_INK_MUTED, 12, Enum.TextXAlignment.Left, false).ZIndex = 45

				local isExclusive = w.shopOnly == true or not w.gemCost
				local btnText = if equipped then "RETIRER" elseif owned then "ÉQUIPER" elseif isExclusive then "DÉFILÉ" else `{w.gemCost} 💎`
				local cTop = if equipped then Theme.COL_RED_LIGHT elseif owned then Theme.COL_GREEN_LIGHT elseif isExclusive then Theme.COL_GOLD_LIGHT else Theme.COL_BLUE_LIGHT
				local cBot = if equipped then Theme.COL_RED_DARK elseif owned then Theme.COL_GREEN_DARK elseif isExclusive then Theme.COL_GOLD_DARK else Theme.COL_BLUE_DARK
				local actBtn = Theme.makeButton(card, btnText, UDim2.fromOffset(136, 44), UDim2.new(1, -148, 0.5, -22), cTop, cBot, Theme.COL_WOOD_DARK, 14)
				actBtn.ZIndex = 46
				local wid = w.id
				actBtn.MouseButton1Click:Connect(function()
					if equipped then
						sendAction("EquipWingSkin", "")
					elseif owned then
						sendAction("EquipWingSkin", wid)
					elseif isExclusive then
						shopSubTab = "Offers"
						refreshTabStyles()
						rebuildShopList()
					else
						sendAction("BuyWingSkin", wid)
					end
				end)
			end

			addSectionHeader("AURAS HÉROS (8 COSMÉTIQUES)", Color3.fromHex("#A855F7"))
			for _, a in GameConfig.HERO_AURAS do
				local owned = p.ownedHeroAuras[a.id] == true
				local equipped = p.equippedHeroAura == a.id
				local rCol = GameConfig.RARITIES[a.rarity].color
				local card = Instance.new("Frame")
				card.Size = UDim2.new(1, -10, 0, 86)
				card.ZIndex = 44
				card.Parent = shopScroll
				Theme.styleParchment(card, 12, if equipped then Theme.COL_GREEN_DARK else rCol)

				local artBox = Instance.new("Frame")
				artBox.Position = UDim2.fromOffset(10, 9)
				artBox.Size = UDim2.fromOffset(68, 68)
				artBox.ZIndex = 45
				artBox.Parent = card
				Theme.styleDarkCard(artBox, 10, rCol)
				AnimeRenderer.buildHeroAuraVisual(artBox, a, 46)

				Theme.makePillBadge(card, GameConfig.RARITIES[a.rarity].name, rCol, UDim2.fromOffset(88, 10), UDim2.fromOffset(86, 20))
				Theme.makeLabel(card, a.name, UDim2.new(1, -330, 0, 24), UDim2.fromOffset(182, 8), Theme.COL_INK_DARK, 15, Enum.TextXAlignment.Left, true).ZIndex = 45
				Theme.makeLabel(card, a.description, UDim2.new(1, -242, 0, 44), UDim2.fromOffset(88, 36), Theme.COL_INK_MUTED, 12, Enum.TextXAlignment.Left, false).ZIndex = 45

				local isExclusive = a.shopOnly == true or not a.gemCost
				local btnText = if equipped then "RETIRER" elseif owned then "ÉQUIPER" elseif isExclusive then "DÉFILÉ" else `{a.gemCost} 💎`
				local cTop = if equipped then Theme.COL_RED_LIGHT elseif owned then Theme.COL_GREEN_LIGHT elseif isExclusive then Theme.COL_GOLD_LIGHT else Theme.COL_PURPLE_LIGHT
				local cBot = if equipped then Theme.COL_RED_DARK elseif owned then Theme.COL_GREEN_DARK elseif isExclusive then Theme.COL_GOLD_DARK else Theme.COL_PURPLE_DARK
				local actBtn = Theme.makeButton(card, btnText, UDim2.fromOffset(136, 44), UDim2.new(1, -148, 0.5, -22), cTop, cBot, Theme.COL_WOOD_DARK, 14)
				actBtn.ZIndex = 46
				local aid = a.id
				actBtn.MouseButton1Click:Connect(function()
					if equipped then
						sendAction("EquipHeroAura", "")
					elseif owned then
						sendAction("EquipHeroAura", aid)
					elseif isExclusive then
						shopSubTab = "Offers"
						refreshTabStyles()
						rebuildShopList()
					else
						sendAction("BuyHeroAura", aid)
					end
				end)
			end

			addSectionHeader("SKINS DE COMPAGNONS (10 AURAS)", Color3.fromHex("#22D3EE"))
			for _, sk in GameConfig.PET_SKINS do
				local owned = p.ownedPetSkins[sk.id] == true
				local equipped = p.equippedPetSkin == sk.id
				local rCol = GameConfig.RARITIES[sk.rarity].color
				local card = Instance.new("Frame")
				card.Size = UDim2.new(1, -10, 0, 86)
				card.ZIndex = 44
				card.Parent = shopScroll
				Theme.styleParchment(card, 12, if equipped then Theme.COL_GREEN_DARK else rCol)

				local artBox = Instance.new("Frame")
				artBox.Position = UDim2.fromOffset(10, 9)
				artBox.Size = UDim2.fromOffset(68, 68)
				artBox.ZIndex = 45
				artBox.Parent = card
				Theme.styleDarkCard(artBox, 10, rCol)
				AnimeRenderer.buildPetSkinPreview(artBox, sk, 46)

				Theme.makePillBadge(card, GameConfig.RARITIES[sk.rarity].name, rCol, UDim2.fromOffset(88, 10), UDim2.fromOffset(86, 20))
				Theme.makeLabel(card, sk.name, UDim2.new(1, -330, 0, 24), UDim2.fromOffset(182, 8), Theme.COL_INK_DARK, 15, Enum.TextXAlignment.Left, true).ZIndex = 45
				Theme.makeLabel(card, sk.description, UDim2.new(1, -242, 0, 44), UDim2.fromOffset(88, 36), Theme.COL_INK_MUTED, 12, Enum.TextXAlignment.Left, false).ZIndex = 45

				local btnText = if equipped then "RETIRER" elseif owned then "ÉQUIPER" else `{sk.gemCost or 0} 💎`
				local cTop = if equipped then Theme.COL_RED_LIGHT elseif owned then Theme.COL_GREEN_LIGHT else Theme.COL_PURPLE_LIGHT
				local cBot = if equipped then Theme.COL_RED_DARK elseif owned then Theme.COL_GREEN_DARK else Theme.COL_PURPLE_DARK
				local actBtn = Theme.makeButton(card, btnText, UDim2.fromOffset(136, 44), UDim2.new(1, -148, 0.5, -22), cTop, cBot, Theme.COL_WOOD_DARK, 14)
				actBtn.ZIndex = 46
				local sid = sk.id
				actBtn.MouseButton1Click:Connect(function()
					if equipped then
						sendAction("EquipPetSkin", "")
					elseif owned then
						sendAction("EquipPetSkin", sid)
					else
						sendAction("BuyPetSkin", sid)
					end
				end)
			end

		else
			-- === Chantier R (IMG_4946): Boutique d'épicerie sur étagères + F2P Market ===
			addSectionHeader("BOUTIQUE D'ÉPICERIE — DIAMANTS", Color3.fromHex("#38BDF8"))
			local shelfBg = Instance.new("Frame")
			shelfBg.Size = UDim2.new(1, -10, 0, 10)
			shelfBg.AutomaticSize = Enum.AutomaticSize.Y
			shelfBg.BackgroundColor3 = Color3.fromHex("#4E2C18")
			shelfBg.ZIndex = 44
			shelfBg.Parent = shopScroll
			Theme.addCorner(shelfBg, 12)
			Theme.addStroke(shelfBg, Theme.COL_WOOD_DARK, 2)

			local shelfInner = Instance.new("Frame")
			shelfInner.Size = UDim2.fromScale(1, 0)
			shelfInner.AutomaticSize = Enum.AutomaticSize.Y
			shelfInner.BackgroundTransparency = 1
			shelfInner.ZIndex = 45
			shelfInner.Parent = shelfBg
			local shelfPad = Instance.new("UIPadding")
			shelfPad.PaddingTop = UDim.new(0, 8)
			shelfPad.PaddingBottom = UDim.new(0, 10)
			shelfPad.PaddingLeft = UDim.new(0, 8)
			shelfPad.PaddingRight = UDim.new(0, 8)
			shelfPad.Parent = shelfInner
			local shelfGrid = Instance.new("UIGridLayout")
			shelfGrid.CellSize = UDim2.new(0.49, 0, 0, 178)
			shelfGrid.CellPadding = UDim2.new(0.02, 0, 0, 10)
			shelfGrid.Parent = shelfInner

			local function makeGemShelf(gemKey: string, qtyText: string, tierCount: number)
				local prod = MonetizationConfig.DEV_PRODUCTS[gemKey]
				if not prod then
					return
				end
				local alcove = Instance.new("Frame")
				alcove.BackgroundColor3 = Color3.fromHex("#361D0F")
				alcove.ZIndex = 45
				alcove.Parent = shelfInner
				Theme.addCorner(alcove, 12)
				Theme.addStroke(alcove, Color3.fromHex("#38BDF8"), 1.6)

				local badgeText = prod.badge or "Promo"
				local badgeCol = if prod.badge then Color3.fromHex("#0284C7") else Color3.fromHex("#B91C1C")
				local dbl = Theme.makePillBadge(alcove, badgeText, badgeCol, UDim2.fromOffset(6, 6), UDim2.fromOffset(60, 20))
				dbl.ZIndex = 48

				local diamondAura = Instance.new("Frame")
				diamondAura.AnchorPoint = Vector2.new(0.5, 0)
				diamondAura.Position = UDim2.new(0.5, 0, 0, 14)
				diamondAura.Size = UDim2.fromOffset(70, 70)
				diamondAura.BackgroundColor3 = Color3.fromHex("#38BDF8")
				diamondAura.BackgroundTransparency = if tierCount >= 3 then 0.72 elseif tierCount == 2 then 0.80 else 0.88
				diamondAura.BorderSizePixel = 0
				diamondAura.ZIndex = 45
				diamondAura.Parent = alcove
				Theme.addCorner(diamondAura, 99)

				local packImgId = (AssetIds.DIAMOND_PACKS and AssetIds.DIAMOND_PACKS[gemKey]) or AssetIds.UI_ICONS.Diamond
				local gImg = Instance.new("ImageLabel")
				gImg.AnchorPoint = Vector2.new(0.5, 0)
				gImg.Position = UDim2.new(0.5, 0, 0, 8)
				gImg.Size = UDim2.fromOffset(78, 78)
				gImg.BackgroundTransparency = 1
				gImg.Image = packImgId
				gImg.ScaleType = Enum.ScaleType.Fit
				gImg.ZIndex = 47
				gImg.Parent = alcove

				local qtyRibbon = Instance.new("Frame")
				qtyRibbon.Position = UDim2.fromOffset(10, 88)
				qtyRibbon.Size = UDim2.new(1, -20, 0, 20)
				qtyRibbon.BackgroundColor3 = Color3.fromHex("#0284C7")
				qtyRibbon.ZIndex = 47
				qtyRibbon.Parent = alcove
				Theme.addCorner(qtyRibbon, 6)
				Theme.makeLabel(qtyRibbon, qtyText, UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Center, true).ZIndex = 48

				Theme.makeLabel(alcove, prod.title, UDim2.new(1, -12, 0, 18), UDim2.fromOffset(6, 110), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true).ZIndex = 46

				local ledge = Instance.new("Frame")
				ledge.Position = UDim2.new(0, 4, 1, -46)
				ledge.Size = UDim2.new(1, -8, 0, 40)
				ledge.BackgroundColor3 = Color3.fromHex("#7D4E2A")
				ledge.ZIndex = 45
				ledge.Parent = alcove
				Theme.addCorner(ledge, 8)

				local buyBtn = Theme.makeRobuxButton(ledge, tostring(prod.robux), UDim2.new(1, -16, 0, 32), UDim2.fromOffset(8, 4), false, nil, true, 14)
				buyBtn.ZIndex = 47
				buyBtn.MouseButton1Click:Connect(function()
					sendAction("PurchaseProduct", gemKey)
				end)
			end
			makeGemShelf("GemsTiny", "x150", 1)
			makeGemShelf("GemsSmall", "x500", 1)
			makeGemShelf("GemsMedium", "x1 400", 2)
			makeGemShelf("GemsRoyal", "x3 600", 3)
			makeGemShelf("GemsCart", "x7 500", 4)
			makeGemShelf("GemsVault", "x16 000", 5)

			addSectionHeader("COUPONS & MARCHÉ F2P (OR & DIAMANTS)", Theme.COL_BLUE_LIGHT)
			for _, item in MonetizationConfig.F2P_MARKET do
				local accent = Color3.fromHex(item.accentHex)
				local card = Instance.new("Frame")
				card.Size = UDim2.new(1, -10, 0, 82)
				card.ZIndex = 44
				card.Parent = shopScroll
				Theme.styleParchment(card, 12, accent)

				local artBox = Instance.new("Frame")
				artBox.Position = UDim2.fromOffset(10, 9)
				artBox.Size = UDim2.fromOffset(64, 64)
				artBox.ZIndex = 45
				artBox.Parent = card
				Theme.styleDarkCard(artBox, 10, accent)
				ArtIcons.build(artBox, item.iconKind, UDim2.fromOffset(44, 44), UDim2.fromScale(0.5, 0.5), accent, 46)

				Theme.makeLabel(card, item.title, UDim2.new(1, -240, 0, 26), UDim2.fromOffset(86, 10), Theme.COL_INK_DARK, 15, Enum.TextXAlignment.Left, true).ZIndex = 45
				Theme.makeLabel(card, item.description, UDim2.new(1, -240, 0, 38), UDim2.fromOffset(86, 36), Theme.COL_INK_MUTED, 12, Enum.TextXAlignment.Left, false).ZIndex = 45

				local dynCost = if item.key == "BuyChargesGold"
					then math.floor(item.cost * (1.85 ^ math.max(0, p.lanternLevel - 1)))
					else item.cost
				local label = `{Theme.formatNum(dynCost)} {if item.currency == "Gold" then "Or" else "💎"}`
				local buyBtn = Theme.makeButton(card, label, UDim2.fromOffset(136, 44), UDim2.new(1, -148, 0.5, -22), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 15)
				buyBtn.ZIndex = 46
				buyBtn.MouseButton1Click:Connect(function()
					sendAction("BuyF2PItem", item.key)
				end)
			end
		end
	end

	local function openShopSubTab(tab: ShopSubTab)
		shopSubTab = tab
		refreshTabStyles()
		rebuildShopList()
	end

	local function update(state: Types.ClientStateSnapshot)
		latestState = state
		local p = state.profile
		local keyCap = GameConfig.MAX_KEY_CAP + (if p.ownedPasses.Vip then 2 else 0)

		for _, d in GameConfig.DUNGEONS do
			local keys = p.keys[d.id] or 0
			local tier = math.max(1, p.dungeonTiers[d.id] or 1)
			local bossCfg = GameConfig.getDungeonBossConfig(d.id, tier)
			vaultKeyChips[d.id].Text = `{keys}/{keyCap}`

			local c = dungCards[d.id]
			c.tierBadge.Text = `Palier {tier}`
			local ratio = state.stats.power / math.max(1, bossCfg.recommendedPower)
			if ratio >= 1.0 then
				c.statusBadge.BackgroundColor3 = Theme.COL_GREEN_DARK
				c.statusLbl.Text = "PRÊT ✓"
			elseif ratio >= 0.72 then
				c.statusBadge.BackgroundColor3 = Theme.COL_GOLD_DARK
				c.statusLbl.Text = "RISQUÉ"
			else
				c.statusBadge.BackgroundColor3 = Theme.COL_RED_DARK
				c.statusLbl.Text = "DIFFICILE"
			end
			if d.id == "AbyssGate" then
				local topName = if Players.LocalPlayer then Players.LocalPlayer.DisplayName else "Champi"
				c.info.Text = `Le chef est apparu · Plus puissant : {topName}\nBoss : {bossCfg.name} ({Theme.formatNum(bossCfg.recommendedPower)} PWR)`
				c.info.TextColor3 = Color3.fromHex("#A9F25E")
			else
				c.info.Text = `Boss : {bossCfg.name}\nConseillé : {Theme.formatNum(bossCfg.recommendedPower)} PWR`
			end
			c.rewardLbl.Text = `Butin : {bossCfg.rewardText}`
			c.keyBadgeLbl.Text = `{keys}/{keyCap}`
			c.sweepBtn.Visible = tier > 1
		end

		if shopPage.Visible then
			rebuildShopList()
		end
	end

	return {
		openShopSubTab = openShopSubTab,
		update = update,
	}
end

return ShopDungeonsUI
