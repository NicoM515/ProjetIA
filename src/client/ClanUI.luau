--!strict
-- Legend of Mushroom Clans / Guilde Interactive Island Hub (IMG_4924: Map, Hall, Flame Cavern, Clan Shop)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local ClanConfig = require(Shared:WaitForChild("ClanConfig") :: ModuleScript)
local AssetIds = require(Shared:WaitForChild("AssetIds") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)
local AudioFeedback = require(script.Parent.AudioFeedback)
local ModalManager = require(script.Parent.ModalManager)
local Theme = require(script.Parent.Theme)

local ClanUI = {}

export type ClanPage = "Map" | "Hall" | "Cave" | "Shop"

export type Controller = {
	open: (page: ClanPage?) -> (),
	close: () -> (),
	update: (state: Types.ClientStateSnapshot) -> (),
}

local function getShopRewardIcon(kind: string): string
	if kind == "Shards" then
		return AssetIds.RELICS.Shard
	elseif kind == "Charges" then
		return AssetIds.PROPS.Lantern
	elseif kind == "PetTickets" then
		return AssetIds.UI_ICONS.PetTicket
	elseif kind == "SkillTickets" then
		return AssetIds.UI_ICONS.SkillTicket
	elseif kind == "Pickaxes" then
		return AssetIds.MANOR.Pickaxe
	end
	return AssetIds.UI_ICONS.ArtifactIce
end

function ClanUI.mount(
	parentGui: ScreenGui,
	sendAction: (action: string, arg1: any?, arg2: any?) -> (),
	onOpenSanctuary: () -> ()
): Controller
	local latestState: Types.ClientStateSnapshot? = nil

	local backdrop: Frame
	backdrop = ModalManager.makeDismissBackdrop(parentGui, "ClanBackdrop", 65, Color3.fromHex("#160E09"), 0.36, function()
		backdrop.Visible = false
		ModalManager.notifyClosed("ClanUI")
	end)

	local win = Instance.new("Frame")
	win.Name = "ClanWindow"
	win.AnchorPoint = Vector2.new(0.5, 0.5)
	win.Position = UDim2.fromScale(0.5, 0.5)
	win.Size = UDim2.fromScale(0.92, 0.85)
	win.Active = true
	win.ZIndex = 66
	win.Parent = backdrop
	Theme.styleWoodPlanks(win, 14, Theme.COL_WOOD_DARK)
	local winMax = Instance.new("UISizeConstraint")
	winMax.MaxSize = Vector2.new(660, 680)
	winMax.Parent = win

	if AssetIds.LOM_UI and AssetIds.LOM_UI.ParchmentLeafCorner then
		local leafL = Instance.new("ImageLabel")
		leafL.Position = UDim2.fromOffset(-8, -8)
		leafL.Size = UDim2.fromOffset(42, 42)
		leafL.BackgroundTransparency = 1
		leafL.Image = AssetIds.LOM_UI.ParchmentLeafCorner
		leafL.ScaleType = Enum.ScaleType.Fit
		leafL.ZIndex = 70
		leafL.Parent = win

		local leafR = Instance.new("ImageLabel")
		leafR.Position = UDim2.new(1, -34, 0, -8)
		leafR.Size = UDim2.fromOffset(42, 42)
		leafR.BackgroundTransparency = 1
		leafR.Image = AssetIds.LOM_UI.ParchmentLeafCorner
		leafR.ScaleType = Enum.ScaleType.Fit
		leafR.Rotation = 90
		leafR.ZIndex = 70
		leafR.Parent = win
	end

	Theme.makeRibbonHeader(win, "Clan & Guilde", 72)

	local closeBtn = Theme.makeButton(win, "X", UDim2.fromOffset(42, 42), UDim2.new(0.5, -21, 1, -18), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 18)
	closeBtn.Name = "CloseClanBtn"
	closeBtn.ZIndex = 75
	Theme.addCorner(closeBtn, 99)
	closeBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		backdrop.Visible = false
		ModalManager.notifyClosed("ClanUI")
	end)

	-- Top Clan Signboard Strip (IMG_4924 wooden banner crest)
	local signBar = Instance.new("Frame")
	signBar.Position = UDim2.fromOffset(12, 34)
	signBar.Size = UDim2.new(1, -24, 0, 50)
	signBar.ZIndex = 68
	signBar.Parent = win
	Theme.styleWood(signBar, 10, Theme.COL_GOLD_DARK)

	local crestImg = Instance.new("ImageLabel")
	crestImg.Position = UDim2.fromOffset(8, 5)
	crestImg.Size = UDim2.fromOffset(40, 40)
	crestImg.BackgroundTransparency = 1
	crestImg.Image = AssetIds.CLAN.BtnIcon
	crestImg.ScaleType = Enum.ScaleType.Fit
	crestImg.ZIndex = 69
	crestImg.Parent = signBar

	local clanTitleLbl = Theme.makeLabel(signBar, "Ordre Champi • NIV. 1", UDim2.new(0.45, 0, 0, 22), UDim2.fromOffset(54, 4), Theme.COL_GOLD_LIGHT, 14, Enum.TextXAlignment.Left, true)
	clanTitleLbl.ZIndex = 69

	local renameBtn = Theme.makeButton(signBar, "🔄", UDim2.fromOffset(24, 22), UDim2.fromOffset(230, 4), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_GOLD_DARK, 11)
	renameBtn.ZIndex = 70
	renameBtn.MouseButton1Click:Connect(function()
		sendAction("ClanCycleName")
	end)

	local xpBg = Instance.new("Frame")
	xpBg.Position = UDim2.fromOffset(54, 29)
	xpBg.Size = UDim2.fromOffset(200, 14)
	xpBg.BackgroundColor3 = Theme.COL_WOOD_DARK
	xpBg.BorderSizePixel = 0
	xpBg.ZIndex = 69
	xpBg.Parent = signBar
	Theme.addCorner(xpBg, 6)
	local xpFill = Instance.new("Frame")
	xpFill.Size = UDim2.fromScale(0, 1)
	xpFill.BackgroundColor3 = Theme.COL_GREEN_LIGHT
	xpFill.BorderSizePixel = 0
	xpFill.ZIndex = 70
	xpFill.Parent = xpBg
	Theme.addCorner(xpFill, 6)
	local xpLbl = Theme.makeLabel(xpBg, "EXP 0/120", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 9, Enum.TextXAlignment.Center, true)
	xpLbl.ZIndex = 71

	local coinImg = Instance.new("ImageLabel")
	coinImg.AnchorPoint = Vector2.new(0, 0.5)
	coinImg.Position = UDim2.new(1, -172, 0.5, 0)
	coinImg.Size = UDim2.fromOffset(22, 22)
	coinImg.BackgroundTransparency = 1
	coinImg.Image = AssetIds.CLAN.Coin
	coinImg.ScaleType = Enum.ScaleType.Fit
	coinImg.ZIndex = 69
	coinImg.Parent = signBar
	local coinLbl = Theme.makeLabel(signBar, "80 Pièces", UDim2.fromOffset(76, 22), UDim2.new(1, -146, 0.5, -11), Theme.COL_GOLD_LIGHT, 12, Enum.TextXAlignment.Left, true)
	coinLbl.ZIndex = 69

	local backBtn = Theme.makeButton(signBar, "← Carte", UDim2.fromOffset(66, 30), UDim2.new(1, -72, 0.5, -15), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 11)
	backBtn.Name = "ClanBackBtn"
	backBtn.TextColor3 = Theme.COL_CREAM_TEXT
	backBtn.Visible = false
	backBtn.ZIndex = 70

	-- Page Container
	local body = Instance.new("Frame")
	body.Position = UDim2.fromOffset(12, 90)
	body.Size = UDim2.new(1, -24, 1, -120)
	body.BackgroundTransparency = 1
	body.ZIndex = 67
	body.Parent = win

	-- === PAGE 1: INTERACTIVE CLAN ISLAND MAP (IMG_4924) ===
	local mapPage = Instance.new("Frame")
	mapPage.Name = "ClanMapPage"
	mapPage.Size = UDim2.fromScale(1, 1)
	mapPage.BackgroundTransparency = 1
	mapPage.ZIndex = 68
	mapPage.Parent = body

	local mapFrame = Instance.new("Frame")
	mapFrame.Size = UDim2.new(1, 0, 1, -34)
	mapFrame.ClipsDescendants = true
	mapFrame.ZIndex = 68
	mapFrame.Parent = mapPage
	Theme.addCorner(mapFrame, 12)
	Theme.addStroke(mapFrame, Theme.COL_GOLD_MAIN, 2)

	local mapImg = Instance.new("ImageLabel")
	mapImg.Size = UDim2.fromScale(1, 1)
	mapImg.BackgroundTransparency = 1
	mapImg.Image = AssetIds.CLAN.IslandMap
	mapImg.ScaleType = Enum.ScaleType.Crop
	mapImg.ZIndex = 68
	mapImg.Parent = mapFrame

	local function makeMapPin(name: string, label: string, imgId: string, pos: UDim2, sizePx: number, cb: () -> ()): (TextButton, Frame)
		local btn = Instance.new("TextButton")
		btn.Name = name
		btn.AnchorPoint = Vector2.new(0.5, 0.5)
		btn.Position = pos
		btn.Size = UDim2.fromOffset(sizePx + 24, sizePx + 28)
		btn.BackgroundTransparency = 1
		btn.Text = ""
		btn.ZIndex = 70
		btn.Parent = mapFrame

		local bImg = Instance.new("ImageLabel")
		bImg.AnchorPoint = Vector2.new(0.5, 0)
		bImg.Position = UDim2.fromScale(0.5, 0)
		bImg.Size = UDim2.fromOffset(sizePx, sizePx)
		bImg.BackgroundTransparency = 1
		bImg.Image = imgId
		bImg.ScaleType = Enum.ScaleType.Fit
		bImg.ZIndex = 71
		bImg.Parent = btn

		local plate = Instance.new("Frame")
		plate.AnchorPoint = Vector2.new(0.5, 1)
		plate.Position = UDim2.fromScale(0.5, 1)
		plate.Size = UDim2.fromOffset(sizePx + 30, 22)
		plate.ZIndex = 72
		plate.Parent = btn
		Theme.styleWood(plate, 8, Theme.COL_GOLD_MAIN)
		local lbl = Theme.makeLabel(plate, label, UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, true)
		lbl.ZIndex = 73

		local dot = Instance.new("Frame")
		dot.Size = UDim2.fromOffset(12, 12)
		dot.Position = UDim2.new(1, -10, 0, -2)
		dot.BackgroundColor3 = Theme.COL_RED_LIGHT
		dot.BorderSizePixel = 0
		dot.Visible = false
		dot.ZIndex = 74
		dot.Parent = plate
		Theme.addCorner(dot, 99)
		Theme.addStroke(dot, Theme.COL_CREAM_TEXT, 1.5)

		btn.MouseButton1Click:Connect(function()
			AudioFeedback.play("Click")
			cb()
		end)
		return btn, dot
	end

	local showPage: (p: ClanPage) -> ()

	local _, hallDot = makeMapPin("ClanMapHallBtn", "Hall de Clan", AssetIds.CLAN.Hall, UDim2.fromScale(0.53, 0.17), 104, function()
		showPage("Hall")
	end)
	makeMapPin("ClanMapSanctBtn", "Sanctuaire", AssetIds.ARENA_RAID.TrophyIcon, UDim2.fromScale(0.18, 0.25), 78, function()
		backdrop.Visible = false
		onOpenSanctuary()
	end)
	local _, fireDot = makeMapPin("ClanMapFireBtn", "Feu de Camp", AssetIds.CLAN.Campfire, UDim2.fromScale(0.50, 0.49), 84, function()
		sendAction("ClanCheckIn")
	end)
	makeMapPin("ClanMapShopBtn", "Boutique", AssetIds.CLAN.Shop, UDim2.fromScale(0.82, 0.50), 92, function()
		showPage("Shop")
	end)
	local _, caveDot = makeMapPin("ClanMapCaveBtn", "Caverne Flammes", AssetIds.CLAN.Cave, UDim2.fromScale(0.22, 0.75), 98, function()
		showPage("Cave")
	end)

	local mapBonusLbl = Theme.makeLabel(mapPage, "Bonus du Clan : ATQ +3% • PV +3% • Or +2%", UDim2.new(1, 0, 0, 28), UDim2.new(0, 0, 1, -28), Theme.COL_CREAM_TEXT, 13, Enum.TextXAlignment.Center, false)
	mapBonusLbl.Font = Theme.FONT_BODY
	mapBonusLbl.ZIndex = 69
	Theme.addTextOutline(mapBonusLbl, Theme.COL_WOOD_DARK, 1.4)

	-- === PAGE 2: CLAN HALL (CHECKIN, DONATE & ROSTER) ===
	local hallPage = Instance.new("ScrollingFrame")
	hallPage.Name = "ClanHallPage"
	hallPage.Size = UDim2.fromScale(1, 1)
	hallPage.BackgroundTransparency = 1
	hallPage.BorderSizePixel = 0
	hallPage.ScrollBarThickness = 5
	hallPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
	hallPage.CanvasSize = UDim2.new()
	hallPage.Visible = false
	hallPage.ZIndex = 68
	hallPage.Parent = body
	local hallLayout = Instance.new("UIListLayout")
	hallLayout.Padding = UDim.new(0, 8)
	hallLayout.Parent = hallPage

	local donateCard = Instance.new("Frame")
	donateCard.Size = UDim2.new(1, -4, 0, 118)
	donateCard.ZIndex = 68
	donateCard.Parent = hallPage
	Theme.styleDarkCard(donateCard, 12, Theme.COL_GOLD_MAIN)
	local hallBonusLbl = Theme.makeLabel(donateCard, "Bonus actif : ATQ +3% • PV +3% • Or +2%", UDim2.new(1, -20, 0, 22), UDim2.fromOffset(10, 8), Color3.fromHex("#A9F25E"), 13, Enum.TextXAlignment.Left, true)
	hallBonusLbl.ZIndex = 69
	local donateRemainLbl = Theme.makeLabel(donateCard, "Dons restants aujourd'hui : 5/5", UDim2.new(1, -20, 0, 20), UDim2.fromOffset(10, 32), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Left, true)
	donateRemainLbl.ZIndex = 69

	local checkInBtn = Theme.makeButton(donateCard, "🔥 Feu de Camp (+60 Pièces)", UDim2.fromOffset(154, 42), UDim2.fromOffset(10, 64), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 11)
	checkInBtn.Name = "ClanCheckInBtn"
	checkInBtn.ZIndex = 70
	checkInBtn.MouseButton1Click:Connect(function()
		sendAction("ClanCheckIn")
	end)

	local donateGoldBtn = Theme.makeButton(donateCard, `Don Or ({ClanConfig.DONATE_GOLD_COST})`, UDim2.fromOffset(146, 42), UDim2.fromOffset(172, 64), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 12)
	donateGoldBtn.Name = "ClanDonateGoldBtn"
	donateGoldBtn.TextColor3 = Theme.COL_CREAM_TEXT
	donateGoldBtn.ZIndex = 70
	donateGoldBtn.MouseButton1Click:Connect(function()
		sendAction("ClanDonate", "Gold")
	end)

	local donateGemBtn = Theme.makeButton(donateCard, `Don 💎 ({ClanConfig.DONATE_GEM_COST})`, UDim2.fromOffset(146, 42), UDim2.fromOffset(326, 64), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 12)
	donateGemBtn.Name = "ClanDonateGemBtn"
	donateGemBtn.TextColor3 = Theme.COL_CREAM_TEXT
	donateGemBtn.ZIndex = 70
	donateGemBtn.MouseButton1Click:Connect(function()
		sendAction("ClanDonate", "Gems")
	end)

	local rosterHdr = Theme.makeLabel(hallPage, "Membres de la Guilde", UDim2.new(1, -4, 0, 24), UDim2.new(), Theme.COL_CREAM_TEXT, 15, Enum.TextXAlignment.Left, false)
	rosterHdr.Font = Theme.FONT_DISPLAY
	rosterHdr.ZIndex = 68
	Theme.addTextOutline(rosterHdr, Theme.COL_WOOD_DARK, 1.5)

	local rosterRows: { { nameLbl: TextLabel, infoLbl: TextLabel } } = {}
	for _ = 1, 6 do
		local rCard = Instance.new("Frame")
		rCard.Size = UDim2.new(1, -4, 0, 46)
		rCard.ZIndex = 68
		rCard.Parent = hallPage
		Theme.styleDarkCard(rCard, 8, Theme.COL_WOOD_STROKE)
		local nL = Theme.makeLabel(rCard, "Membre", UDim2.fromScale(0.55, 1), UDim2.fromOffset(12, 0), Theme.COL_GOLD_LIGHT, 13, Enum.TextXAlignment.Left, true)
		nL.ZIndex = 69
		local iL = Theme.makeLabel(rCard, "PWR 0", UDim2.fromScale(0.42, 1), UDim2.new(0.58, -12, 0, 0), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Right, true)
		iL.ZIndex = 69
		table.insert(rosterRows, { nameLbl = nL, infoLbl = iL })
	end

	-- === PAGE 3: CONQUÊTE CONTRE LE GÉANT DE LAVE (IMG_4928) ===
	local cavePage = Instance.new("Frame")
	cavePage.Name = "ClanCavePage"
	cavePage.Size = UDim2.fromScale(1, 1)
	cavePage.BackgroundTransparency = 1
	cavePage.Visible = false
	cavePage.ZIndex = 68
	cavePage.Parent = body

	local caveBannerCard = Instance.new("Frame")
	caveBannerCard.Size = UDim2.new(1, 0, 0, 218)
	caveBannerCard.ClipsDescendants = true
	caveBannerCard.ZIndex = 68
	caveBannerCard.Parent = cavePage
	Theme.addCorner(caveBannerCard, 12)
	Theme.addStroke(caveBannerCard, Theme.COL_GOLD_MAIN, 2)

	local caveBanner = Instance.new("ImageLabel")
	caveBanner.Size = UDim2.fromScale(1, 1)
	caveBanner.BackgroundTransparency = 1
	caveBanner.Image = AssetIds.CLAN.BossBanner
	caveBanner.ScaleType = Enum.ScaleType.Crop
	caveBanner.ZIndex = 68
	caveBanner.Parent = caveBannerCard

	local bossSpriteOverlay = Instance.new("ImageLabel")
	bossSpriteOverlay.AnchorPoint = Vector2.new(0.5, 0.5)
	bossSpriteOverlay.Position = UDim2.fromScale(0.45, 0.50)
	bossSpriteOverlay.Size = UDim2.fromOffset(172, 172)
	bossSpriteOverlay.BackgroundTransparency = 1
	bossSpriteOverlay.Image = (AssetIds.CHALLENGE_BOSSES and AssetIds.CHALLENGE_BOSSES.ClanFlame) or ""
	bossSpriteOverlay.ScaleType = Enum.ScaleType.Fit
	bossSpriteOverlay.ZIndex = 69
	bossSpriteOverlay.Parent = caveBannerCard

	local bossLvPill = Instance.new("Frame")
	bossLvPill.AnchorPoint = Vector2.new(0.5, 0)
	bossLvPill.Position = UDim2.fromOffset(118, 10)
	bossLvPill.Size = UDim2.fromOffset(220, 26)
	bossLvPill.ZIndex = 70
	bossLvPill.Parent = caveBannerCard
	Theme.styleWood(bossLvPill, 10, Theme.COL_GOLD_MAIN)
	local bossLvLbl = Theme.makeLabel(bossLvPill, "Conquête : Géant de Lave • Niv.1", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_GOLD_LIGHT, 11, Enum.TextXAlignment.Center, true)
	bossLvLbl.ZIndex = 71

	local hpBarBg = Instance.new("Frame")
	hpBarBg.AnchorPoint = Vector2.new(0, 1)
	hpBarBg.Position = UDim2.new(0, 10, 1, -10)
	hpBarBg.Size = UDim2.new(1, -172, 0, 22)
	hpBarBg.BackgroundColor3 = Theme.COL_WOOD_DARK
	hpBarBg.BorderSizePixel = 0
	hpBarBg.ZIndex = 70
	hpBarBg.Parent = caveBannerCard
	Theme.addCorner(hpBarBg, 99)
	Theme.addStroke(hpBarBg, Theme.COL_GOLD_DARK, 1.8)
	local hpFill = Instance.new("Frame")
	hpFill.Size = UDim2.fromScale(1, 1)
	hpFill.BackgroundColor3 = Theme.COL_RED_LIGHT
	hpFill.BorderSizePixel = 0
	hpFill.ZIndex = 71
	hpFill.Parent = hpBarBg
	Theme.addCorner(hpFill, 99)
	local hpLbl = Theme.makeLabel(hpBarBg, "PV : 3,000 / 3,000", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
	hpLbl.ZIndex = 72

	-- Bottom-right icon buttons on artwork: Coffre de lave & Classement de Dégâts
	local lavaChestBtn = Instance.new("TextButton")
	lavaChestBtn.Name = "ClanLavaChestBtn"
	lavaChestBtn.Position = UDim2.new(1, -152, 1, -74)
	lavaChestBtn.Size = UDim2.fromOffset(70, 68)
	lavaChestBtn.BackgroundTransparency = 1
	lavaChestBtn.Text = ""
	lavaChestBtn.ZIndex = 71
	lavaChestBtn.Parent = caveBannerCard
	local lcImg = Instance.new("ImageLabel")
	lcImg.AnchorPoint = Vector2.new(0.5, 0)
	lcImg.Position = UDim2.fromScale(0.5, 0)
	lcImg.Size = UDim2.fromOffset(44, 44)
	lcImg.BackgroundTransparency = 1
	lcImg.Image = (AssetIds.CHANTIER_U and AssetIds.CHANTIER_U.LavaChest) or AssetIds.PROPS.Chest
	lcImg.ScaleType = Enum.ScaleType.Fit
	lcImg.ZIndex = 71
	lcImg.Parent = lavaChestBtn
	local lcLbl = Theme.makeLabel(lavaChestBtn, "Coffre\nde lave", UDim2.new(1, 0, 0, 24), UDim2.fromOffset(0, 44), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
	lcLbl.ZIndex = 72
	Theme.addTextOutline(lcLbl, Theme.COL_WOOD_DARK, 1.5)

	local lavaRankBtn = Instance.new("TextButton")
	lavaRankBtn.Name = "ClanLavaRankBtn"
	lavaRankBtn.Position = UDim2.new(1, -78, 1, -74)
	lavaRankBtn.Size = UDim2.fromOffset(72, 68)
	lavaRankBtn.BackgroundTransparency = 1
	lavaRankBtn.Text = ""
	lavaRankBtn.ZIndex = 71
	lavaRankBtn.Parent = caveBannerCard
	local lrImg = Instance.new("ImageLabel")
	lrImg.AnchorPoint = Vector2.new(0.5, 0)
	lrImg.Position = UDim2.fromScale(0.5, 0)
	lrImg.Size = UDim2.fromOffset(42, 42)
	lrImg.BackgroundTransparency = 1
	lrImg.Image = (AssetIds.ARENA_RAID and AssetIds.ARENA_RAID.TrophyIcon) or AssetIds.UI_ICONS.GoldCoin
	lrImg.ScaleType = Enum.ScaleType.Fit
	lrImg.ZIndex = 71
	lrImg.Parent = lavaRankBtn
	local lrLbl = Theme.makeLabel(lavaRankBtn, "Classement\nDégâts", UDim2.new(1, 0, 0, 24), UDim2.fromOffset(0, 44), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
	lrLbl.ZIndex = 72
	Theme.addTextOutline(lrLbl, Theme.COL_WOOD_DARK, 1.5)

	-- Terracotta Personal Damage Card (IMG_4928)
	local meLavaCard = Instance.new("Frame")
	meLavaCard.Position = UDim2.fromOffset(0, 226)
	meLavaCard.Size = UDim2.new(1, 0, 0, 62)
	meLavaCard.BackgroundColor3 = Color3.fromHex("#C06E63")
	meLavaCard.ZIndex = 68
	meLavaCard.Parent = cavePage
	Theme.addCorner(meLavaCard, 10)
	Theme.addStroke(meLavaCard, Theme.COL_WOOD_DARK, 2)

	local lavaMyRankLbl = Theme.makeLabel(meLavaCard, "Rang\n#1", UDim2.fromOffset(62, 48), UDim2.fromOffset(6, 7), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Center, true)
	lavaMyRankLbl.ZIndex = 69
	Theme.addTextOutline(lavaMyRankLbl, Theme.COL_WOOD_DARK, 1.4)

	local lavaPortraitBox = Instance.new("Frame")
	lavaPortraitBox.Position = UDim2.fromOffset(74, 8)
	lavaPortraitBox.Size = UDim2.fromOffset(46, 46)
	lavaPortraitBox.ZIndex = 69
	lavaPortraitBox.Parent = meLavaCard
	Theme.styleRarityTile(lavaPortraitBox, Theme.COL_GOLD_MAIN, 8, true)
	local lavaPortrait = Instance.new("ImageLabel")
	lavaPortrait.AnchorPoint = Vector2.new(0.5, 0.5)
	lavaPortrait.Position = UDim2.fromScale(0.5, 0.5)
	lavaPortrait.Size = UDim2.fromScale(0.88, 0.88)
	lavaPortrait.BackgroundTransparency = 1
	lavaPortrait.Image = AssetIds.HERO
	lavaPortrait.ScaleType = Enum.ScaleType.Fit
	lavaPortrait.ZIndex = 70
	lavaPortrait.Parent = lavaPortraitBox

	local lavaMeNameLbl = Theme.makeLabel(meLavaCard, "Vous\nRecord : 0", UDim2.new(1, -246, 0, 46), UDim2.fromOffset(128, 8), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Left, true)
	lavaMeNameLbl.ZIndex = 69
	Theme.addTextOutline(lavaMeNameLbl, Theme.COL_WOOD_DARK, 1.4)

	local bossDmgLbl = Theme.makeLabel(meLavaCard, "Dégâts :\n0", UDim2.fromOffset(108, 46), UDim2.new(1, -116, 0, 8), Color3.fromHex("#FDE047"), 12, Enum.TextXAlignment.Right, true)
	bossDmgLbl.ZIndex = 69
	Theme.addTextOutline(bossDmgLbl, Theme.COL_WOOD_DARK, 1.4)

	local cavePanel = Instance.new("Frame")
	cavePanel.Position = UDim2.fromOffset(0, 294)
	cavePanel.Size = UDim2.new(1, 0, 1, -294)
	cavePanel.ZIndex = 68
	cavePanel.Parent = cavePage
	Theme.styleDarkCard(cavePanel, 12, Theme.COL_GOLD_DARK)

	local caveLogLbl = Theme.makeLabel(cavePanel, "Vainquez le Géant de Lave pour +120 Pièces Clan & +100 💎 !", UDim2.new(1, -24, 0, 38), UDim2.fromOffset(12, 8), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, false)
	caveLogLbl.ZIndex = 69

	local bossRaidBtn = Theme.makeButton(cavePanel, "Raid", UDim2.fromScale(0.42, 0), UDim2.new(0.05, 0, 0, 52), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 14)
	bossRaidBtn.Size = UDim2.new(0.42, 0, 0, 44)
	bossRaidBtn.Name = "ClanBossRaidBtn"
	bossRaidBtn.ZIndex = 70
	bossRaidBtn.MouseButton1Click:Connect(function()
		sendAction("ClanBossRaid")
	end)

	local bossAtkBtn = Theme.makeButton(cavePanel, "⚔ Défier (2/2)", UDim2.fromScale(0.45, 0), UDim2.new(0.50, 0, 0, 52), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 14)
	bossAtkBtn.Size = UDim2.new(0.45, 0, 0, 44)
	bossAtkBtn.Name = "ClanBossBtn"
	bossAtkBtn.ZIndex = 70
	bossAtkBtn.MouseButton1Click:Connect(function()
		sendAction("ClanBossAttack")
	end)

	local raidHintLbl = Theme.makeLabel(cavePanel, "Le raid est calculé en fonction des dégâts historiques les plus élevés.", UDim2.new(1, -24, 0, 28), UDim2.new(0, 12, 1, -34), Theme.COL_GOLD_LIGHT, 10, Enum.TextXAlignment.Center, false)
	raidHintLbl.ZIndex = 69

	-- Cave Overlays: Coffre de lave & Classement de Dégâts
	local caveOverlayBg = Instance.new("Frame")
	caveOverlayBg.Size = UDim2.fromScale(1, 1)
	caveOverlayBg.BackgroundColor3 = Color3.new(0, 0, 0)
	caveOverlayBg.BackgroundTransparency = 0.48
	caveOverlayBg.Visible = false
	caveOverlayBg.Active = true
	caveOverlayBg.ZIndex = 80
	caveOverlayBg.Parent = win

	local caveOverlayCard = Instance.new("Frame")
	caveOverlayCard.AnchorPoint = Vector2.new(0.5, 0.5)
	caveOverlayCard.Position = UDim2.fromScale(0.5, 0.5)
	caveOverlayCard.Size = UDim2.fromOffset(390, 340)
	caveOverlayCard.ZIndex = 81
	caveOverlayCard.Parent = caveOverlayBg
	Theme.styleParchment(caveOverlayCard, 12, Theme.COL_GOLD_MAIN)

	local caveOvTitle = Theme.makeLabel(caveOverlayCard, "Coffres de Lave", UDim2.new(1, -20, 0, 28), UDim2.fromOffset(10, 8), Theme.COL_INK_DARK, 15, Enum.TextXAlignment.Center, true)
	caveOvTitle.ZIndex = 82

	local caveOvBody = Instance.new("Frame")
	caveOvBody.Position = UDim2.fromOffset(12, 42)
	caveOvBody.Size = UDim2.new(1, -24, 1, -94)
	caveOvBody.BackgroundTransparency = 1
	caveOvBody.ZIndex = 82
	caveOvBody.Parent = caveOverlayCard

	local lavaChestsPanel = Instance.new("Frame")
	lavaChestsPanel.Size = UDim2.fromScale(1, 1)
	lavaChestsPanel.BackgroundTransparency = 1
	lavaChestsPanel.ZIndex = 82
	lavaChestsPanel.Parent = caveOvBody
	local lcLayout = Instance.new("UIListLayout")
	lcLayout.Padding = UDim.new(0, 8)
	lcLayout.Parent = lavaChestsPanel

	local lavaChestRows: { [string]: { infoLbl: TextLabel, btn: TextButton } } = {}
	for _, mc in ClanConfig.LAVA_CHESTS do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 68)
		row.ZIndex = 83
		row.Parent = lavaChestsPanel
		Theme.styleDarkCard(row, 10, Theme.COL_GOLD_DARK)
		Theme.makeLabel(row, `Coffre {mc.label}`, UDim2.new(1, -134, 0, 24), UDim2.fromOffset(12, 8), Theme.COL_GOLD_LIGHT, 13, Enum.TextXAlignment.Left, true).ZIndex = 84
		local iL = Theme.makeLabel(row, `+{mc.coins} Pièces • +{mc.gems} 💎 • +{mc.shards} Éclats`, UDim2.new(1, -134, 0, 22), UDim2.fromOffset(12, 36), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, false)
		iL.ZIndex = 84
		local cBtn = Theme.makeButton(row, "Réclamer", UDim2.fromOffset(106, 38), UDim2.new(1, -116, 0.5, -19), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 12)
		cBtn.ZIndex = 85
		local cid = mc.id
		cBtn.MouseButton1Click:Connect(function()
			sendAction("ClanClaimLavaChest", cid)
		end)
		lavaChestRows[mc.id] = { infoLbl = iL, btn = cBtn }
	end

	local lavaRankPanel = Instance.new("ScrollingFrame")
	lavaRankPanel.Size = UDim2.fromScale(1, 1)
	lavaRankPanel.BackgroundTransparency = 1
	lavaRankPanel.BorderSizePixel = 0
	lavaRankPanel.ScrollBarThickness = 4
	lavaRankPanel.AutomaticCanvasSize = Enum.AutomaticSize.Y
	lavaRankPanel.CanvasSize = UDim2.new()
	lavaRankPanel.Visible = false
	lavaRankPanel.ZIndex = 82
	lavaRankPanel.Parent = caveOvBody
	local lrLayout = Instance.new("UIListLayout")
	lrLayout.Padding = UDim.new(0, 6)
	lrLayout.Parent = lavaRankPanel

	local caveOvCloseBtn = Theme.makeButton(caveOverlayCard, "Fermer", UDim2.fromOffset(130, 36), UDim2.new(0.5, -65, 1, -44), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 13)
	caveOvCloseBtn.ZIndex = 83
	caveOvCloseBtn.MouseButton1Click:Connect(function()
		caveOverlayBg.Visible = false
	end)

	lavaChestBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		caveOvTitle.Text = "Coffres de Lave (Objectifs du Jour)"
		lavaChestsPanel.Visible = true
		lavaRankPanel.Visible = false
		caveOverlayBg.Visible = true
	end)
	lavaRankBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		caveOvTitle.Text = "Classement de Dégâts (Guilde)"
		lavaChestsPanel.Visible = false
		lavaRankPanel.Visible = true
		caveOverlayBg.Visible = true
	end)

	-- === PAGE 4: CLAN SHOP ===
	local shopPage = Instance.new("ScrollingFrame")
	shopPage.Name = "ClanShopPage"
	shopPage.Size = UDim2.fromScale(1, 1)
	shopPage.BackgroundTransparency = 1
	shopPage.BorderSizePixel = 0
	shopPage.ScrollBarThickness = 5
	shopPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
	shopPage.CanvasSize = UDim2.new()
	shopPage.Visible = false
	shopPage.ZIndex = 68
	shopPage.Parent = body
	local shopLayout = Instance.new("UIListLayout")
	shopLayout.Padding = UDim.new(0, 8)
	shopLayout.Parent = shopPage

	for _, item in ClanConfig.CLAN_SHOP do
		local sCard = Instance.new("Frame")
		sCard.Size = UDim2.new(1, -4, 0, 68)
		sCard.ZIndex = 68
		sCard.Parent = shopPage
		Theme.styleDarkCard(sCard, 10, Theme.COL_GOLD_DARK)

		local tile = Instance.new("Frame")
		tile.Position = UDim2.fromOffset(10, 9)
		tile.Size = UDim2.fromOffset(50, 50)
		tile.ZIndex = 69
		tile.Parent = sCard
		Theme.styleRarityTile(tile, Theme.COL_GOLD_LIGHT, 8, true)
		local sImg = Instance.new("ImageLabel")
		sImg.AnchorPoint = Vector2.new(0.5, 0.5)
		sImg.Position = UDim2.fromScale(0.5, 0.5)
		sImg.Size = UDim2.fromScale(0.84, 0.84)
		sImg.BackgroundTransparency = 1
		sImg.Image = getShopRewardIcon(item.rewardKind)
		sImg.ScaleType = Enum.ScaleType.Fit
		sImg.ZIndex = 70
		sImg.Parent = tile

		Theme.makeLabel(sCard, item.name, UDim2.new(1, -196, 0, 22), UDim2.fromOffset(70, 10), Theme.COL_GOLD_LIGHT, 14, Enum.TextXAlignment.Left, true).ZIndex = 69
		Theme.makeLabel(sCard, item.desc, UDim2.new(1, -196, 0, 20), UDim2.fromOffset(70, 34), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, true).ZIndex = 69

		local buyBtn = Theme.makeButton(sCard, `{item.costCoins} Pièces`, UDim2.fromOffset(112, 38), UDim2.new(1, -122, 0.5, -19), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 12)
		buyBtn.ZIndex = 70
		local itemId = item.id
		buyBtn.MouseButton1Click:Connect(function()
			sendAction("ClanShopBuy", itemId)
		end)
	end

	showPage = function(p: ClanPage)
		mapPage.Visible = p == "Map"
		hallPage.Visible = p == "Hall"
		cavePage.Visible = p == "Cave"
		shopPage.Visible = p == "Shop"
		backBtn.Visible = p ~= "Map"
		coinImg.Position = if p == "Map" then UDim2.new(1, -110, 0.5, 0) else UDim2.new(1, -172, 0.5, 0)
		coinLbl.Position = if p == "Map" then UDim2.new(1, -84, 0.5, -11) else UDim2.new(1, -146, 0.5, -11)
	end

	backBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		showPage("Map")
	end)

	local function refresh(state: Types.ClientStateSnapshot)
		local c = state.profile.clan
		if not c then
			return
		end
		local today = math.floor(os.time() / 86400)
		local needXp = ClanConfig.getXpForLevel(c.clanLevel)
		clanTitleLbl.Text = `{c.clanName} • NIV. {c.clanLevel}`
		xpFill.Size = UDim2.fromScale(math.clamp(c.clanXp / math.max(1, needXp), 0, 1), 1)
		xpLbl.Text = `EXP {c.clanXp}/{needXp}`
		coinLbl.Text = `{Theme.formatNum(c.clanCoins)} Pièces`

		local cb = ClanConfig.computeClanBonuses(c)
		local bonusTxt = `Bonus du Clan Niv.{c.clanLevel} : ATQ +{cb.atkPct}% • PV +{cb.hpPct}% • Or +{cb.goldPct}%`
		mapBonusLbl.Text = bonusTxt
		hallBonusLbl.Text = bonusTxt
		donateRemainLbl.Text = `Dons restants aujourd'hui : {c.donatesLeft}/{ClanConfig.MAX_DAILY_DONATES}`

		local checkedIn = c.checkedInDay == today
		checkInBtn.Text = if checkedIn then "Feu de Camp ✓" else "🔥 Feu de Camp"
		fireDot.Visible = not checkedIn
		hallDot.Visible = c.donatesLeft > 0
		caveDot.Visible = c.bossAttemptsLeft > 0

		for i, row in rosterRows do
			local m = c.members[i]
			if m then
				row.nameLbl.Text = `{m.name} [{m.role}]`
				row.infoLbl.Text = `PWR {Theme.formatNum(m.power)} • Dons : {m.donatedToday}`
			end
		end

		bossLvLbl.Text = `Géant de Lave • Niv.{c.bossLevel}`
		hpFill.Size = UDim2.fromScale(math.clamp(c.bossHp / math.max(1, c.bossMaxHp), 0, 1), 1)
		hpLbl.Text = `PV : {Theme.formatNum(c.bossHp)} / {Theme.formatNum(c.bossMaxHp)}`
		bossDmgLbl.Text = `Dégâts :\n{Theme.formatNum(c.dailyBossDamage)}`
		local bestDmg = c.bestBossDamage or 0
		lavaMeNameLbl.Text = `{state.profile.heroClass or "Champi"}\nRecord : {Theme.formatNum(bestDmg)}`
		lavaPortrait.Image = (AssetIds.HERO_CLASSES and AssetIds.HERO_CLASSES[state.profile.heroClass or "novice"]) or AssetIds.HERO
		bossAtkBtn.Text = `⚔ Défier ({c.bossAttemptsLeft}/{ClanConfig.MAX_BOSS_ATTEMPTS})`
		local raidReady = bestDmg > 0 and c.bossAttemptsLeft > 0
		bossRaidBtn.Text = if bestDmg > 0 then `Raid ({Theme.formatNum(bestDmg)})` else "Raid"
		local rGrad = bossRaidBtn:FindFirstChildOfClass("UIGradient")
		if rGrad then
			rGrad.Color = if raidReady
				then ColorSequence.new(Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK)
				else ColorSequence.new(Color3.fromHex("#7D7D85"), Color3.fromHex("#4D4D55"))
		end

		local claimedMap = c.claimedLavaChests or {}
		for _, mc in ClanConfig.LAVA_CHESTS do
			local row = lavaChestRows[mc.id]
			if row then
				local isClaimed = claimedMap[mc.id] == true
				local canClaim = not isClaimed and c.dailyBossDamage >= mc.threshold
				row.btn.Text = if isClaimed then "Réclamé ✔" elseif canClaim then "Réclamer !" else "Verrouillé"
				local cg = row.btn:FindFirstChildOfClass("UIGradient")
				if cg then
					if isClaimed or not canClaim then
						cg.Color = ColorSequence.new(Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT)
					else
						cg.Color = ColorSequence.new(Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK)
					end
				end
			end
		end

		for _, ch in lavaRankPanel:GetChildren() do
			if ch:IsA("Frame") then
				ch:Destroy()
			end
		end
		for idx, m in c.members do
			local rRow = Instance.new("Frame")
			rRow.Size = UDim2.new(1, -4, 0, 36)
			rRow.ZIndex = 83
			rRow.Parent = lavaRankPanel
			Theme.styleDarkCard(rRow, 8, Theme.COL_WOOD_STROKE)
			local dmgEst = if idx == 1 then c.dailyBossDamage else math.floor(m.power * 0.8)
			Theme.makeLabel(rRow, `#{idx} {m.name}`, UDim2.fromScale(0.62, 1), UDim2.fromOffset(10, 0), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Left, true).ZIndex = 84
			Theme.makeLabel(rRow, `{Theme.formatNum(dmgEst)} DMG`, UDim2.new(0.35, -10, 1, 0), UDim2.fromScale(0.64, 0), Theme.COL_GOLD_LIGHT, 12, Enum.TextXAlignment.Right, true).ZIndex = 84
		end
		if c.lastLog and c.lastLog ~= "" then
			caveLogLbl.Text = c.lastLog
		end
	end

	showPage("Map")

	ModalManager.register("ClanUI", function()
		backdrop.Visible = false
	end)

	return {
		open = function(page: ClanPage?)
			ModalManager.openExclusive("ClanUI")
			if page then
				showPage(page)
			else
				showPage("Map")
			end
			backdrop.Visible = true
			if latestState then
				refresh(latestState)
			end
		end,
		close = function()
			backdrop.Visible = false
			ModalManager.notifyClosed("ClanUI")
		end,
		update = function(state: Types.ClientStateSnapshot)
			latestState = state
			if backdrop.Visible then
				refresh(state)
			end
		end,
	}
end

return ClanUI
