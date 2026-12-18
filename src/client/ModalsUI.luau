--!strict
-- Stylized Parchment Modals v0.8:
-- Hero Cosmetics Showcase, Visual 6-Tier Class Tree (Guerrier/Archer/Mage), Multi-Banner Compagnons (30m Secret Rotation + Search + Role Filter + Rarity Sort), 28 Anime Skills, Padlocked Pass S1

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local AssetIds = require(Shared:WaitForChild("AssetIds") :: ModuleScript)
local AwakeningFeatherConfig = require(Shared:WaitForChild("AwakeningFeatherConfig") :: ModuleScript)
local GameConfig = require(Shared:WaitForChild("GameConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)
local AnimeRenderer = require(script.Parent.AnimeRenderer)
local ArtIcons = require(script.Parent.ArtIcons)
local ModalManager = require(script.Parent.ModalManager)
local ShopDungeonsUI = require(script.Parent.ShopDungeonsUI)
local Stage2D = require(script.Parent.Stage2D)
local Theme = require(script.Parent.Theme)

local ModalsUI = {}

export type ModalTab = "Hero" | "Pets" | "Skills" | "Dungeons" | "Quests" | "Pass" | "Shop"

export type ModalsController = {
	openTab: (tab: ModalTab) -> (),
	openShopSubTab: (subTab: ShopDungeonsUI.ShopSubTab) -> (),
	openRates: (kind: "Pet" | "Skill") -> (),
	closeAll: () -> (),
	showOffline: (seconds: number, gold: number, charges: number) -> (),
	update: (state: Types.ClientStateSnapshot) -> (),
}

local ROLE_COLORS: { [Types.PetRole]: Color3 } = {
	DPS = Color3.fromHex("#EF4444"),
	Tank = Color3.fromHex("#3B82F6"),
	Support = Color3.fromHex("#10B981"),
	Farm = Color3.fromHex("#F59E0B"),
}

function ModalsUI.mount(
	parentGui: ScreenGui,
	sendAction: (action: string, arg1: any?, arg2: any?) -> (),
	extraCallbacks: { openAwakening: (() -> ())?, openFeathers: (() -> ())?, openWorldBoss: (() -> ())? }?
): ModalsController
	local closeSubOverlays: () -> ()

	local backdrop: Frame
	backdrop = ModalManager.makeDismissBackdrop(parentGui, "ModalBackdrop", 40, Color3.fromHex("#1A110B"), 0.42, function()
		closeSubOverlays()
		backdrop.Visible = false
		ModalManager.notifyClosed("ModalsUI")
	end)

	local win = Instance.new("Frame")
	win.Name = "ModalWindow"
	win.AnchorPoint = Vector2.new(0.5, 1)
	win.Position = UDim2.fromScale(0.5, 0.902)
	win.Size = UDim2.fromScale(0.76, 0.77)
	win.Active = true
	win.ZIndex = 41
	win.Parent = backdrop
	Theme.styleWoodPlanks(win, 14, Theme.COL_WOOD_DARK)

	local winConstraint = Instance.new("UISizeConstraint")
	winConstraint.MinSize = Vector2.new(360, 400)
	winConstraint.MaxSize = Vector2.new(960, 650)
	winConstraint.Parent = win

	-- Leaf corner ornaments on modal parchment frame
	if AssetIds.LOM_UI and AssetIds.LOM_UI.ParchmentLeafCorner then
		local leafL = Instance.new("ImageLabel")
		leafL.Position = UDim2.fromOffset(-8, -8)
		leafL.Size = UDim2.fromOffset(42, 42)
		leafL.BackgroundTransparency = 1
		leafL.Image = AssetIds.LOM_UI.ParchmentLeafCorner
		leafL.ScaleType = Enum.ScaleType.Fit
		leafL.ZIndex = 47
		leafL.Parent = win

		local leafR = Instance.new("ImageLabel")
		leafR.Position = UDim2.new(1, -34, 0, -8)
		leafR.Size = UDim2.fromOffset(42, 42)
		leafR.BackgroundTransparency = 1
		leafR.Image = AssetIds.LOM_UI.ParchmentLeafCorner
		leafR.ScaleType = Enum.ScaleType.Fit
		leafR.Rotation = 90
		leafR.ZIndex = 47
		leafR.Parent = win
	end

	local ribbonBg = Theme.makeRibbonHeader(win, "MENU", 48)
	local headerTitle = ribbonBg:FindFirstChildOfClass("TextLabel")

	local closeBtn = Theme.makeButton(win, "X", UDim2.fromOffset(42, 42), UDim2.new(0.5, -21, 1, -18), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 18)
	closeBtn.ZIndex = 55
	Theme.addCorner(closeBtn, 99)
	closeBtn.MouseButton1Click:Connect(function()
		closeSubOverlays()
		backdrop.Visible = false
		ModalManager.notifyClosed("ModalsUI")
	end)

	local body = Instance.new("Frame")
	body.Position = UDim2.fromOffset(14, 34)
	body.Size = UDim2.new(1, -28, 1, -60)
	body.BackgroundTransparency = 1
	body.ZIndex = 42
	body.Parent = win

	local pages: { [ModalTab]: Frame } = {}
	for _, tabName in { "Hero", "Pets", "Skills", "Dungeons", "Quests", "Pass", "Shop" } :: { ModalTab } do
		local p = Instance.new("Frame")
		p.Name = `Page_{tabName}`
		p.Size = UDim2.fromScale(1, 1)
		p.BackgroundTransparency = 1
		p.Visible = false
		p.ZIndex = 42
		p.Parent = body
		pages[tabName] = p
	end

	local latestState: Types.ClientStateSnapshot? = nil
	local shopDungCtrl = ShopDungeonsUI.mount(pages.Dungeons, pages.Shop, backdrop, sendAction, if extraCallbacks then extraCallbacks.openWorldBoss else nil)

	local TITLES: { [ModalTab]: string } = {
		Hero = "HÉROS & CLASSE",
		Pets = "COMPAGNONS",
		Skills = "COMPÉTENCES",
		Dungeons = "DONJONS À CLÉS",
		Quests = "QUÊTES & JALONS",
		Pass = "PASS SAISON 1",
		Shop = "BOUTIQUE",
	}

	local function openTab(tab: ModalTab)
		closeSubOverlays()
		ModalManager.openExclusive("ModalsUI")
		ModalManager.setActiveNavTab(tab)
		closeBtn.Visible = (tab == "Quests")
		for k, frame in pages do
			frame.Visible = (k == tab)
		end
		if headerTitle then
			headerTitle.Text = TITLES[tab]
		end
		backdrop.Visible = true
		if tab == "Shop" and latestState then
			shopDungCtrl.update(latestState)
		end
	end

	local function openShopSubTab(subTab: ShopDungeonsUI.ShopSubTab)
		openTab("Shop")
		shopDungCtrl.openShopSubTab(subTab)
	end

	-- === 1. HERO & COSMETICS SHOWCASE TAB ===
	local heroPage = pages.Hero
	local heroStage = Instance.new("Frame")
	heroStage.Size = UDim2.new(0.41, -6, 1, 0)
	heroStage.BackgroundColor3 = Color3.fromHex("#2A221B")
	heroStage.ClipsDescendants = true
	heroStage.ZIndex = 43
	heroStage.Parent = heroPage
	Theme.addCorner(heroStage, 12)
	Theme.addStroke(heroStage, Theme.COL_GOLD_MAIN, 2.5)

	local heroBgImg = Instance.new("ImageLabel")
	heroBgImg.Size = UDim2.fromScale(1, 1)
	heroBgImg.BackgroundTransparency = 1
	heroBgImg.Image = AssetIds.BACKGROUNDS[1]
	heroBgImg.ScaleType = Enum.ScaleType.Crop
	heroBgImg.ZIndex = 43
	heroBgImg.Parent = heroStage

	local stageTopBanner = Instance.new("Frame")
	stageTopBanner.Size = UDim2.new(1, -16, 0, 28)
	stageTopBanner.Position = UDim2.fromOffset(8, 8)
	stageTopBanner.ZIndex = 46
	stageTopBanner.Parent = heroStage
	Theme.styleWood(stageTopBanner, 8, Theme.COL_GOLD_DARK)
	local stageClassLbl = Theme.makeLabel(stageTopBanner, "Champi Novice", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_GOLD_LIGHT, 12, Enum.TextXAlignment.Center, true)
	stageClassLbl.ZIndex = 47

	local heroShadow = Instance.new("Frame")
	heroShadow.AnchorPoint = Vector2.new(0.5, 0.5)
	heroShadow.Position = UDim2.fromScale(0.5, 0.68)
	heroShadow.Size = UDim2.fromOffset(144, 30)
	heroShadow.BackgroundColor3 = Color3.fromHex("#1A100A")
	heroShadow.BackgroundTransparency = 0.56
	heroShadow.BorderSizePixel = 0
	heroShadow.ZIndex = 45
	heroShadow.Parent = heroStage
	Theme.addCorner(heroShadow, 99)

	local heroPortraitHolder = Instance.new("Frame")
	heroPortraitHolder.AnchorPoint = Vector2.new(0.5, 0.5)
	heroPortraitHolder.Position = UDim2.fromScale(0.5, 0.45)
	heroPortraitHolder.Size = UDim2.fromOffset(204, 204)
	heroPortraitHolder.BackgroundTransparency = 1
	heroPortraitHolder.ZIndex = 46
	heroPortraitHolder.Parent = heroStage

	-- 4 Interactive Cosmetic Preview Slots above Cosmetics button
	local cosRow = Instance.new("Frame")
	cosRow.AnchorPoint = Vector2.new(0.5, 1)
	cosRow.Position = UDim2.new(0.5, 0, 1, -52)
	cosRow.Size = UDim2.new(1, -16, 0, 62)
	cosRow.BackgroundColor3 = Color3.fromHex("#1B130C")
	cosRow.BackgroundTransparency = 0.22
	cosRow.ZIndex = 47
	cosRow.Parent = heroStage
	Theme.addCorner(cosRow, 10)
	Theme.addStroke(cosRow, Theme.COL_GOLD_DARK, 1.8)

	local cosGrid = Instance.new("UIGridLayout")
	cosGrid.CellSize = UDim2.new(0.24, -4, 0.88, 0)
	cosGrid.CellPadding = UDim2.fromScale(0.012, 0)
	cosGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center
	cosGrid.VerticalAlignment = Enum.VerticalAlignment.Center
	cosGrid.Parent = cosRow

	local cosSlots: { { key: string, label: string, holder: Frame, subLbl: TextLabel, stroke: UIStroke } } = {}
	for _, cd in {
		{ key = "Mount", label = "Monture" },
		{ key = "Wing", label = "Ailes" },
		{ key = "Aura", label = "Aura" },
		{ key = "PetSkin", label = "Skin Pet" },
	} do
		local btn = Instance.new("TextButton")
		btn.Text = ""
		btn.BackgroundColor3 = Theme.COL_DARK_CARD_BOT
		btn.AutoButtonColor = false
		btn.ZIndex = 48
		btn.Parent = cosRow
		Theme.addCorner(btn, 8)
		local st = Theme.addStroke(btn, Theme.COL_WOOD_STROKE, 1.5)
		local holder = Instance.new("Frame")
		holder.AnchorPoint = Vector2.new(0.5, 0.5)
		holder.Position = UDim2.fromScale(0.5, 0.40)
		holder.Size = UDim2.fromOffset(32, 32)
		holder.BackgroundTransparency = 1
		holder.ZIndex = 49
		holder.Parent = btn
		local subLbl = Theme.makeLabel(btn, cd.label, UDim2.new(1, -4, 0, 13), UDim2.new(0, 2, 1, -14), Theme.COL_CREAM_TEXT, 9, Enum.TextXAlignment.Center, true)
		subLbl.ZIndex = 50
		btn.MouseButton1Click:Connect(function()
			openShopSubTab("Skins")
		end)
		table.insert(cosSlots, { key = cd.key, label = cd.label, holder = holder, subLbl = subLbl, stroke = st })
	end

	local skinsShortcutBtn = Theme.makeButton(heroStage, "MONTURES, AILES & AURAS", UDim2.new(1, -20, 0, 38), UDim2.new(0, 10, 1, -44), Theme.COL_PURPLE_LIGHT, Theme.COL_PURPLE_DARK, Theme.COL_WOOD_DARK, 13)
	skinsShortcutBtn.ZIndex = 48
	skinsShortcutBtn.MouseButton1Click:Connect(function()
		openShopSubTab("Skins")
	end)

	local vpHero: Frame? = nil
	local vpSig = ""

	local heroRight = Instance.new("Frame")
	heroRight.Position = UDim2.new(0.41, 8, 0, 0)
	heroRight.Size = UDim2.new(0.59, -8, 1, 0)
	heroRight.BackgroundColor3 = Theme.COL_PARCHMENT_CARD
	heroRight.ZIndex = 43
	heroRight.Parent = heroPage
	Theme.addCorner(heroRight, 12)
	Theme.addStroke(heroRight, Theme.COL_WOOD_STROKE, 2)

	local heroTitleLbl = Theme.makeLabel(heroRight, "Champi Novice • Niv.1", UDim2.new(0.55, 0, 0, 26), UDim2.fromOffset(12, 8), Theme.COL_INK_DARK, 15, Enum.TextXAlignment.Left, true)
	local promoBtn = Theme.makeButton(heroRight, "Aperçu Évolution", UDim2.fromOffset(162, 32), UDim2.new(1, -172, 0, 6), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 12)

	-- Structured Class/Weapon/Role chips (IMG_4897)
	local classChipsRow = Instance.new("Frame")
	classChipsRow.Position = UDim2.fromOffset(12, 42)
	classChipsRow.Size = UDim2.new(1, -24, 0, 28)
	classChipsRow.BackgroundTransparency = 1
	classChipsRow.ZIndex = 44
	classChipsRow.Parent = heroRight
	local ccGrid = Instance.new("UIGridLayout")
	ccGrid.CellSize = UDim2.fromScale(0.325, 1)
	ccGrid.CellPadding = UDim2.fromScale(0.012, 0)
	ccGrid.Parent = classChipsRow

	local function makeHeroChip(txt: string): TextLabel
		local f = Instance.new("Frame")
		f.ZIndex = 44
		f.Parent = classChipsRow
		Theme.styleWood(f, 8, Theme.COL_GOLD_DARK)
		local l = Theme.makeLabel(f, txt, UDim2.new(1, -6, 1, 0), UDim2.fromOffset(3, 0), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
		l.ZIndex = 45
		return l
	end
	local heroClassChipLbl = makeHeroChip("Novice")
	local heroWeaponChipLbl = makeHeroChip("Épée")
	local heroRoleChipLbl = makeHeroChip("Polyvalent")

	local heroStatsLbl = Theme.makeLabel(heroRight, "", UDim2.new(0.94, 0, 0, 140), UDim2.fromOffset(12, 74), Theme.COL_INK_DARK, 12, Enum.TextXAlignment.Left, false)
	heroStatsLbl.TextYAlignment = Enum.TextYAlignment.Top

	-- === TRUE VISUAL 6-TIER BRANCHING CLASS TREE OVERLAY (Guerrier / Archer / Mage) ===
	local classBackdrop = Instance.new("Frame")
	classBackdrop.Name = "ClassPromotionOverlay"
	classBackdrop.Size = UDim2.fromScale(1, 1)
	classBackdrop.BackgroundColor3 = Color3.new(0, 0, 0)
	classBackdrop.BackgroundTransparency = 0.45
	classBackdrop.Visible = false
	classBackdrop.ZIndex = 75
	classBackdrop.Parent = backdrop

	local classBox = Instance.new("Frame")
	classBox.AnchorPoint = Vector2.new(0.5, 0.5)
	classBox.Position = UDim2.fromScale(0.5, 0.5)
	classBox.Size = UDim2.fromScale(0.94, 0.90)
	classBox.ZIndex = 76
	classBox.Parent = classBackdrop
	Theme.styleParchment(classBox, 16, Theme.COL_GOLD_MAIN)
	local classConstraint = Instance.new("UISizeConstraint")
	classConstraint.MaxSize = Vector2.new(880, 580)
	classConstraint.Parent = classBox
	local classTitleBar = Instance.new("Frame")
	classTitleBar.Position = UDim2.fromOffset(14, 8)
	classTitleBar.Size = UDim2.new(1, -58, 0, 32)
	classTitleBar.ZIndex = 77
	classTitleBar.Parent = classBox
	Theme.styleWood(classTitleBar, 10, Theme.COL_GOLD_MAIN)

	local classTitle = Theme.makeLabel(classTitleBar, "ARBRE D'ÉVOLUTION DES 33 CLASSES", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_GOLD_LIGHT, 15, Enum.TextXAlignment.Center, true)
	classTitle.ZIndex = 78
	Theme.addTextOutline(classTitle, Theme.COL_WOOD_DARK, 1.8)
	local classCloseX = Theme.makeButton(classBox, "X", UDim2.fromOffset(32, 32), UDim2.new(1, -40, 0, 8), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 14)
	classCloseX.ZIndex = 78
	classCloseX.MouseButton1Click:Connect(function()
		classBackdrop.Visible = false
	end)

	-- 4 Branch Crest Headers (Guerrier / Archer / Mage / Dompteur)
	local branchHeader = Instance.new("Frame")
	branchHeader.Position = UDim2.fromOffset(14, 46)
	branchHeader.Size = UDim2.new(1, -28, 0, 48)
	branchHeader.BackgroundTransparency = 1
	branchHeader.ZIndex = 77
	branchHeader.Parent = classBox

	for _, bd in {
		{ x = 0.000, name = "GUERRIER", sub = "PV • DEF • Contre", icon = "ClassWarrior", topHex = "#991B1B", botHex = "#450A0A", strokeHex = "#F87171" },
		{ x = 0.253, name = "ARCHER", sub = "Esquive • Combo", icon = "ClassArcher", topHex = "#166534", botHex = "#052E16", strokeHex = "#4ADE80" },
		{ x = 0.506, name = "MAGE", sub = "Sorts • Crit • CD", icon = "ClassMage", topHex = "#1E40AF", botHex = "#0F172A", strokeHex = "#60A5FA" },
		{ x = 0.759, name = "DOMPTEUR", sub = "Pets • Soin • Meute", icon = "ClassTamer", topHex = "#115E59", botHex = "#042F2E", strokeHex = "#2DD4BF" },
	} do
		local pill = Instance.new("Frame")
		pill.Position = UDim2.fromScale(bd.x, 0)
		pill.Size = UDim2.fromScale(0.241, 1)
		pill.BackgroundColor3 = Color3.new(1, 1, 1)
		pill.BorderSizePixel = 0
		pill.ZIndex = 77
		pill.Parent = branchHeader
		Theme.addCorner(pill, 10)
		Theme.addStroke(pill, Color3.fromHex(bd.strokeHex), 2.2)
		local bGrad = Instance.new("UIGradient")
		bGrad.Rotation = 90
		bGrad.Color = ColorSequence.new(Color3.fromHex(bd.topHex), Color3.fromHex(bd.botHex))
		bGrad.Parent = pill

		local crestFrame = Instance.new("Frame")
		crestFrame.AnchorPoint = Vector2.new(0, 0.5)
		crestFrame.Position = UDim2.new(0, 6, 0.5, 0)
		crestFrame.Size = UDim2.fromOffset(36, 36)
		crestFrame.BackgroundColor3 = Color3.fromHex("#1A0F0A")
		crestFrame.BackgroundTransparency = 0.25
		crestFrame.ZIndex = 78
		crestFrame.Parent = pill
		Theme.addCorner(crestFrame, 8)
		Theme.addStroke(crestFrame, Theme.COL_GOLD_MAIN, 1.5)
		ArtIcons.build(crestFrame, bd.icon, UDim2.fromScale(0.88, 0.88), UDim2.fromScale(0.5, 0.5), Color3.fromHex(bd.strokeHex), 79)

		local bName = Theme.makeLabel(pill, bd.name, UDim2.new(1, -50, 0, 19), UDim2.fromOffset(46, 5), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Left, true)
		bName.ZIndex = 79
		Theme.addTextOutline(bName, Color3.fromHex("#0F0805"), 1.6)
		local bSub = Theme.makeLabel(pill, bd.sub, UDim2.new(1, -50, 0, 15), UDim2.fromOffset(46, 25), Color3.fromHex("#FDE68A"), 10, Enum.TextXAlignment.Left, false)
		bSub.ZIndex = 79
		Theme.addTextOutline(bSub, Color3.fromHex("#0F0805"), 1.2)
	end

	local classScroll = Instance.new("ScrollingFrame")
	classScroll.Position = UDim2.fromOffset(14, 98)
	classScroll.Size = UDim2.new(1, -28, 1, -224)
	classScroll.BackgroundColor3 = Color3.fromHex("#F5ECD9")
	classScroll.BorderSizePixel = 0
	classScroll.CanvasSize = UDim2.fromOffset(0, 650)
	classScroll.ScrollBarThickness = 6
	classScroll.ZIndex = 77
	classScroll.Parent = classBox
	Theme.addCorner(classScroll, 10)
	Theme.addStroke(classScroll, Theme.COL_WOOD_STROKE, 2)

	local treeCanvas = Instance.new("Frame")
	treeCanvas.Size = UDim2.new(1, -10, 0, 650)
	treeCanvas.BackgroundTransparency = 1
	treeCanvas.ZIndex = 77
	treeCanvas.Parent = classScroll

	-- Bottom Selected Class Inspector with Painted Portrait
	local classInsp = Instance.new("Frame")
	classInsp.Position = UDim2.new(0, 14, 1, -120)
	classInsp.Size = UDim2.new(1, -28, 0, 108)
	classInsp.ZIndex = 77
	classInsp.Parent = classBox
	Theme.styleDarkCard(classInsp, 10, Theme.COL_GOLD_MAIN)

	local inspPortraitFrame = Instance.new("Frame")
	inspPortraitFrame.Position = UDim2.fromOffset(10, 18)
	inspPortraitFrame.Size = UDim2.fromOffset(72, 72)
	inspPortraitFrame.BackgroundColor3 = Theme.COL_WOOD_BOT
	inspPortraitFrame.ZIndex = 78
	inspPortraitFrame.Parent = classInsp
	Theme.addCorner(inspPortraitFrame, 10)
	Theme.addStroke(inspPortraitFrame, Theme.COL_GOLD_LIGHT, 2)

	local inspPortrait = Instance.new("ImageLabel")
	inspPortrait.AnchorPoint = Vector2.new(0.5, 0.5)
	inspPortrait.Position = UDim2.fromScale(0.5, 0.5)
	inspPortrait.Size = UDim2.fromScale(0.90, 0.90)
	inspPortrait.BackgroundTransparency = 1
	inspPortrait.Image = AssetIds.HERO
	inspPortrait.ScaleType = Enum.ScaleType.Fit
	inspPortrait.ZIndex = 79
	inspPortrait.Parent = inspPortraitFrame

	local inspTitle = Theme.makeLabel(classInsp, "Champi Novice", UDim2.new(1, -296, 0, 24), UDim2.fromOffset(92, 8), Theme.COL_GOLD_LIGHT, 15, Enum.TextXAlignment.Left, true)
	inspTitle.ZIndex = 78
	local inspDesc = Theme.makeLabel(classInsp, "", UDim2.new(1, -296, 0, 68), UDim2.fromOffset(92, 34), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, false)
	inspDesc.TextYAlignment = Enum.TextYAlignment.Top
	inspDesc.ZIndex = 78
	local inspPromoteBtn = Theme.makeButton(classInsp, "ACTUELLE", UDim2.fromOffset(180, 48), UDim2.new(1, -192, 0.5, -24), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 14)
	inspPromoteBtn.ZIndex = 78
	local selectedTreeClassId: Types.ClassId? = nil

	local CLASS_TREE_LAYOUT: { [Types.ClassId]: { x: number, y: number } } = {
		novice = { x = 0.50, y = 16 },
		-- Tier 2 (Niv.15)
		warrior = { x = 0.130, y = 118 },
		archer = { x = 0.380, y = 118 },
		mage = { x = 0.630, y = 118 },
		tamer = { x = 0.880, y = 118 },
		-- Tier 3 (Niv.30)
		berserker = { x = 0.068, y = 224 },
		paladin = { x = 0.192, y = 224 },
		crossbow = { x = 0.318, y = 224 },
		sniper = { x = 0.442, y = 224 },
		prophet = { x = 0.568, y = 224 },
		pyromancer = { x = 0.692, y = 224 },
		spirit_channeler = { x = 0.880, y = 224 },
		-- Tier 4 (Niv.50)
		warlord = { x = 0.068, y = 330 },
		templar = { x = 0.192, y = 330 },
		windrunner = { x = 0.318, y = 330 },
		deadeye = { x = 0.442, y = 330 },
		chronomancer = { x = 0.568, y = 330 },
		archmage = { x = 0.692, y = 330 },
		soul_hunter = { x = 0.880, y = 330 },
		-- Tier 5 (Niv.75)
		titan_slayer = { x = 0.068, y = 436 },
		aegis_sovereign = { x = 0.192, y = 436 },
		tempest_phantom = { x = 0.318, y = 436 },
		astral_marksman = { x = 0.442, y = 436 },
		time_weaver = { x = 0.568, y = 436 },
		solar_emperor = { x = 0.692, y = 436 },
		beastsoul_master = { x = 0.880, y = 436 },
		-- Tier 6 (Niv.100)
		god_of_war = { x = 0.068, y = 542 },
		immortal_bastion = { x = 0.192, y = 542 },
		celestial_gale = { x = 0.318, y = 542 },
		void_piercer = { x = 0.442, y = 542 },
		eternal_oracle = { x = 0.568, y = 542 },
		nova_deity = { x = 0.692, y = 542 },
		beastmaster = { x = 0.880, y = 542 },
	}

	local rebuildClassTree: () -> ()
	promoBtn.MouseButton1Click:Connect(function()
		selectedTreeClassId = nil
		if rebuildClassTree then
			rebuildClassTree()
		end
		classBackdrop.Visible = true
	end)

	local heroSetBox = Instance.new("Frame")
	heroSetBox.Position = UDim2.fromOffset(12, 218)
	heroSetBox.Size = UDim2.new(1, -24, 0, 56)
	heroSetBox.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
	heroSetBox.ZIndex = 44
	heroSetBox.Parent = heroRight
	Theme.addCorner(heroSetBox, 10)
	Theme.addStroke(heroSetBox, Theme.COL_GOLD_DARK, 2)
	local heroSetLbl = Theme.makeLabel(heroSetBox, "Bonus de Set Armure", UDim2.fromScale(0.94, 0.9), UDim2.fromScale(0.03, 0.05), Theme.COL_INK_DARK, 12, Enum.TextXAlignment.Left, false)

	local heroPassivesLbl = Theme.makeLabel(heroRight, "", UDim2.new(0.94, 0, 0, 70), UDim2.fromOffset(12, 278), Theme.COL_INK_MUTED, 11, Enum.TextXAlignment.Left, false)
	heroPassivesLbl.TextYAlignment = Enum.TextYAlignment.Top

	local awakenRow = Instance.new("Frame")
	awakenRow.Position = UDim2.fromOffset(12, 350)
	awakenRow.Size = UDim2.new(1, -24, 0, 34)
	awakenRow.BackgroundTransparency = 1
	awakenRow.ZIndex = 44
	awakenRow.Parent = heroRight

	local heroAwakenBtn = Theme.makeButton(awakenRow, "Éveil (0/6)", UDim2.fromScale(0.49, 1), UDim2.fromScale(0, 0), Theme.COL_PURPLE_LIGHT, Theme.COL_PURPLE_DARK, Theme.COL_WOOD_DARK, 12)
	heroAwakenBtn.ZIndex = 45
	local awMiniIcon = Instance.new("ImageLabel")
	awMiniIcon.Position = UDim2.fromOffset(6, 5)
	awMiniIcon.Size = UDim2.fromOffset(22, 22)
	awMiniIcon.BackgroundTransparency = 1
	awMiniIcon.Image = AssetIds.AWAKENING.Crystal
	awMiniIcon.ScaleType = Enum.ScaleType.Fit
	awMiniIcon.ZIndex = 46
	awMiniIcon.Parent = heroAwakenBtn
	heroAwakenBtn.MouseButton1Click:Connect(function()
		if extraCallbacks and extraCallbacks.openAwakening then
			extraCallbacks.openAwakening()
		end
	end)

	local heroFeathersBtn = Theme.makeButton(awakenRow, "Arbre Plumes", UDim2.fromScale(0.49, 1), UDim2.fromScale(0.51, 0), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 12)
	Theme.setDarkButtonText(heroFeathersBtn, true)
	heroFeathersBtn.ZIndex = 45
	local fMiniIcon = Instance.new("ImageLabel")
	fMiniIcon.Position = UDim2.fromOffset(6, 5)
	fMiniIcon.Size = UDim2.fromOffset(22, 22)
	fMiniIcon.BackgroundTransparency = 1
	fMiniIcon.Image = AssetIds.AWAKENING.FeatherCrest
	fMiniIcon.ScaleType = Enum.ScaleType.Fit
	fMiniIcon.ZIndex = 46
	fMiniIcon.Parent = heroFeathersBtn
	heroFeathersBtn.MouseButton1Click:Connect(function()
		if extraCallbacks and extraCallbacks.openFeathers then
			extraCallbacks.openFeathers()
		end
	end)

	local lanternRatesBox = Instance.new("Frame")
	lanternRatesBox.Position = UDim2.fromOffset(12, 390)
	lanternRatesBox.Size = UDim2.new(1, -24, 1, -398)
	lanternRatesBox.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
	lanternRatesBox.ZIndex = 44
	lanternRatesBox.Parent = heroRight
	Theme.addCorner(lanternRatesBox, 10)
	Theme.addStroke(lanternRatesBox, Theme.COL_BLUE_DARK, 2)
	local lanternRatesLbl = Theme.makeLabel(lanternRatesBox, "Taux Lanterne Magique", UDim2.fromScale(0.94, 0.9), UDim2.fromScale(0.03, 0.05), Theme.COL_INK_DARK, 11, Enum.TextXAlignment.Left, false)
	lanternRatesLbl.TextYAlignment = Enum.TextYAlignment.Top

	-- Shared Summon Banner Widget Helper
	type BannerWidget = {
		box: Frame,
		boxStroke: UIStroke?,
		lvlLbl: TextLabel,
		xpFill: Frame,
		xpText: TextLabel,
		pityLbl: TextLabel,
		oddsStrip: TextLabel,
		titleLbl: TextLabel,
		featHolder: Frame?,
		featPetId: string?,
	}

	local ratesKind: "Pet" | "Skill" = "Pet"
	local viewedRatesLevel: number = 1
	local ratesBackdrop: Frame
	ratesBackdrop = ModalManager.makeDismissBackdrop(parentGui, "BannerRatesOverlay", 75, Color3.fromHex("#160E09"), 0.42, function()
		ratesBackdrop.Visible = false
		ModalManager.notifyClosed("ModalsUI")
	end)

	local ratesBox = Instance.new("Frame")
	ratesBox.Name = "RatesWindow"
	ratesBox.AnchorPoint = Vector2.new(0.5, 0.5)
	ratesBox.Position = UDim2.fromScale(0.5, 0.49)
	ratesBox.Size = UDim2.fromOffset(450, 540)
	ratesBox.Active = true
	ratesBox.ZIndex = 76
	ratesBox.Parent = ratesBackdrop
	Theme.styleParchment(ratesBox, 14, Theme.COL_WOOD_DARK)

	if AssetIds.LOM_UI and AssetIds.LOM_UI.ParchmentLeafCorner then
		local rLeafL = Instance.new("ImageLabel")
		rLeafL.Position = UDim2.fromOffset(-8, -8)
		rLeafL.Size = UDim2.fromOffset(38, 38)
		rLeafL.BackgroundTransparency = 1
		rLeafL.Image = AssetIds.LOM_UI.ParchmentLeafCorner
		rLeafL.ScaleType = Enum.ScaleType.Fit
		rLeafL.ZIndex = 79
		rLeafL.Parent = ratesBox

		local rLeafR = Instance.new("ImageLabel")
		rLeafR.Position = UDim2.new(1, -30, 0, -8)
		rLeafR.Size = UDim2.fromOffset(38, 38)
		rLeafR.BackgroundTransparency = 1
		rLeafR.Image = AssetIds.LOM_UI.ParchmentLeafCorner
		rLeafR.ScaleType = Enum.ScaleType.Fit
		rLeafR.Rotation = 90
		rLeafR.ZIndex = 79
		rLeafR.Parent = ratesBox
	end

	local ratesHdr = Instance.new("Frame")
	ratesHdr.AnchorPoint = Vector2.new(0.5, 0)
	ratesHdr.Position = UDim2.new(0.5, 0, 0, -14)
	ratesHdr.Size = UDim2.fromOffset(290, 34)
	ratesHdr.ZIndex = 78
	ratesHdr.Parent = ratesBox
	Theme.styleWood(ratesHdr, 10, Theme.COL_GOLD_DARK)
	local ratesTitle = Theme.makeLabel(ratesHdr, "Informations de probabilité", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 15, Enum.TextXAlignment.Center, true)
	ratesTitle.ZIndex = 79

	local ratesPrevBtn = Theme.makeButton(ratesBox, "<", UDim2.fromOffset(38, 32), UDim2.fromOffset(108, 34), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 16)
	ratesPrevBtn.Name = "RatesPrevBtn"
	ratesPrevBtn.ZIndex = 78
	local ratesLvPill = Instance.new("Frame")
	ratesLvPill.Position = UDim2.fromOffset(154, 34)
	ratesLvPill.Size = UDim2.fromOffset(142, 32)
	ratesLvPill.ZIndex = 77
	ratesLvPill.Parent = ratesBox
	Theme.styleWood(ratesLvPill, 12, Theme.COL_WOOD_DARK)
	local ratesLvLbl = Theme.makeLabel(ratesLvPill, "Niveau 1", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 14, Enum.TextXAlignment.Center, true)
	ratesLvLbl.ZIndex = 78
	local ratesNextBtn = Theme.makeButton(ratesBox, ">", UDim2.fromOffset(38, 32), UDim2.fromOffset(304, 34), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 16)
	ratesNextBtn.Name = "RatesNextBtn"
	ratesNextBtn.ZIndex = 78

	local ratesSubLbl = Theme.makeLabel(ratesBox, "Probabilité d'acquisition par rang", UDim2.new(1, -24, 0, 22), UDim2.fromOffset(12, 72), Theme.COL_INK_DARK, 14, Enum.TextXAlignment.Center, false)
	ratesSubLbl.Font = Theme.FONT_BODY
	ratesSubLbl.ZIndex = 77

	local ratesListFrame = Instance.new("ScrollingFrame")
	ratesListFrame.Position = UDim2.fromOffset(18, 98)
	ratesListFrame.Size = UDim2.new(1, -36, 0, 362)
	ratesListFrame.BackgroundColor3 = Color3.fromHex("#E8D6B5")
	ratesListFrame.BorderSizePixel = 0
	ratesListFrame.ScrollBarThickness = 4
	ratesListFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	ratesListFrame.CanvasSize = UDim2.new()
	ratesListFrame.ZIndex = 77
	ratesListFrame.Parent = ratesBox
	Theme.addCorner(ratesListFrame, 12)
	Theme.addStroke(ratesListFrame, Color3.fromHex("#BFA47A"), 2)
	local rPad = Instance.new("UIPadding")
	rPad.PaddingTop = UDim.new(0, 8)
	rPad.PaddingBottom = UDim.new(0, 8)
	rPad.PaddingLeft = UDim.new(0, 8)
	rPad.PaddingRight = UDim.new(0, 8)
	rPad.Parent = ratesListFrame
	local rLayout = Instance.new("UIListLayout")
	rLayout.Padding = UDim.new(0, 6)
	rLayout.Parent = ratesListFrame

	local ratesFooterLbl = Theme.makeLabel(ratesBox, "Le niveau d'invocation augmente après un certain nombre d'invocations", UDim2.new(1, -36, 0, 48), UDim2.new(0, 18, 1, -78), Theme.COL_INK_MUTED, 11, Enum.TextXAlignment.Center, false)
	ratesFooterLbl.ZIndex = 77

	local ratesCloseBtn = Theme.makeButton(ratesBox, "X", UDim2.fromOffset(42, 42), UDim2.new(0.5, -21, 1, -18), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 18)
	ratesCloseBtn.Name = "CloseRatesBtn"
	ratesCloseBtn.ZIndex = 80
	Theme.addCorner(ratesCloseBtn, 99)
	ratesCloseBtn.MouseButton1Click:Connect(function()
		ratesBackdrop.Visible = false
	end)

	local function buildBannerWidget(parentPage: Frame, yOffset: number, titleText: string, onUpgradeAll: () -> (), onOpenRates: () -> (), showFeaturedPreview: boolean?): BannerWidget
		local box = Instance.new("Frame")
		box.Position = UDim2.fromOffset(0, yOffset)
		box.Size = UDim2.new(1, 0, 0, 74)
		box.ZIndex = 43
		box.Parent = parentPage
		local boxStroke = Theme.styleWood(box, 10, Theme.COL_GOLD_DARK)

		local featHolder: Frame? = nil
		local leftOffset = 102
		local lvlX = 10
		local lvlW = 88
		if showFeaturedPreview then
			local fh = Instance.new("Frame")
			fh.Position = UDim2.fromOffset(8, 6)
			fh.Size = UDim2.fromOffset(38, 38)
			fh.BackgroundColor3 = Theme.COL_DARK_CARD_BOT
			fh.ZIndex = 44
			fh.Parent = box
			Theme.addCorner(fh, 8)
			Theme.addStroke(fh, Theme.COL_GOLD_MAIN, 1.8)
			featHolder = fh
			lvlX = 50
			lvlW = 64
			leftOffset = 120
		end

		local lvlBadge = Instance.new("Frame")
		lvlBadge.Position = UDim2.fromOffset(lvlX, 8)
		lvlBadge.Size = UDim2.fromOffset(lvlW, 34)
		lvlBadge.BackgroundColor3 = Theme.COL_GOLD_MAIN
		lvlBadge.ZIndex = 44
		lvlBadge.Parent = box
		Theme.addCorner(lvlBadge, 8)
		Theme.addStroke(lvlBadge, Theme.COL_WOOD_DARK, 2)
		local lvlLbl = Theme.makeLabel(lvlBadge, "NIV. 1", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_WOOD_DARK, if showFeaturedPreview then 12 else 14, Enum.TextXAlignment.Center, true)

		local titleLbl = Theme.makeLabel(box, titleText, UDim2.new(1, -(leftOffset + 192), 0, 18), UDim2.fromOffset(leftOffset, 4), Theme.COL_GOLD_LIGHT, 12, Enum.TextXAlignment.Left, true)

		local barBg = Instance.new("Frame")
		barBg.Position = UDim2.fromOffset(leftOffset, 24)
		barBg.Size = UDim2.new(1, -(leftOffset + 284), 0, 17)
		barBg.BackgroundColor3 = Theme.COL_WOOD_DARK
		barBg.BorderSizePixel = 0
		barBg.ZIndex = 44
		barBg.Parent = box
		Theme.addCorner(barBg, 6)
		local xpFill = Instance.new("Frame")
		xpFill.Size = UDim2.fromScale(0, 1)
		xpFill.BackgroundColor3 = Theme.COL_GREEN_LIGHT
		xpFill.BorderSizePixel = 0
		xpFill.ZIndex = 45
		xpFill.Parent = barBg
		Theme.addCorner(xpFill, 6)
		local xpText = Theme.makeLabel(barBg, "0/60 EXP", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
		xpText.ZIndex = 46

		local pityLbl = Theme.makeLabel(box, "Pity: 0/100", UDim2.fromOffset(88, 20), UDim2.new(1, -278, 0, 22), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Right, true)

		local ratesBtn = Theme.makeButton(box, "TAUX %", UDim2.fromOffset(66, 32), UDim2.new(1, -184, 0, 6), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 11)
		ratesBtn.Name = "BannerRatesBtn"
		ratesBtn.MouseButton1Click:Connect(onOpenRates)

		local upAllBtn = Theme.makeButton(box, "TOUT AMÉL.", UDim2.fromOffset(106, 32), UDim2.new(1, -112, 0, 6), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 11)
		upAllBtn.MouseButton1Click:Connect(onUpgradeAll)

		local oddsStrip = Theme.makeLabel(box, "Taux...", UDim2.new(1, -20, 0, 22), UDim2.fromOffset(10, 48), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Left, false)
		return {
			box = box,
			boxStroke = boxStroke,
			lvlLbl = lvlLbl,
			xpFill = xpFill,
			xpText = xpText,
			pityLbl = pityLbl,
			oddsStrip = oddsStrip,
			titleLbl = titleLbl,
			featHolder = featHolder,
			featPetId = nil,
		}
	end

	local openRatesOverlay: (kind: "Pet" | "Skill") -> ()

	-- Shared Build-Set Deck Builder (IMG_4896: Set Un ▾ + Plume + En cours d'utilisation + 5 slots)
	local presetPickerOverlay = Instance.new("Frame")
	presetPickerOverlay.Name = "PresetPickerOverlay"
	presetPickerOverlay.Size = UDim2.fromScale(1, 1)
	presetPickerOverlay.BackgroundColor3 = Color3.fromHex("#120A06")
	presetPickerOverlay.BackgroundTransparency = 0.35
	presetPickerOverlay.Visible = false
	presetPickerOverlay.ZIndex = 70
	presetPickerOverlay.Parent = backdrop

	local ppWin = Instance.new("Frame")
	ppWin.AnchorPoint = Vector2.new(0.5, 0.5)
	ppWin.Position = UDim2.fromScale(0.5, 0.5)
	ppWin.Size = UDim2.fromOffset(356, 254)
	ppWin.ZIndex = 71
	ppWin.Parent = presetPickerOverlay
	Theme.styleParchment(ppWin, 14, Theme.COL_WOOD_DARK)
	Theme.makeRibbonHeader(ppWin, "Sets de Build", 74)
	local ppClose = Theme.makeButton(ppWin, "X", UDim2.fromOffset(34, 34), UDim2.new(0.5, -17, 1, -16), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 15)
	ppClose.ZIndex = 75
	Theme.addCorner(ppClose, 99)
	ppClose.MouseButton1Click:Connect(function()
		presetPickerOverlay.Visible = false
	end)

	local ppList = Instance.new("Frame")
	ppList.Position = UDim2.fromOffset(16, 38)
	ppList.Size = UDim2.new(1, -32, 1, -66)
	ppList.BackgroundTransparency = 1
	ppList.ZIndex = 72
	ppList.Parent = ppWin
	local ppLayout = Instance.new("UIListLayout")
	ppLayout.Padding = UDim.new(0, 8)
	ppLayout.Parent = ppList

	local ppRowBtns: { { btn: TextButton, subLbl: TextLabel } } = {}
	for idx = 1, 3 do
		local pIdx = idx
		local rowBtn = Theme.makeButton(ppList, `Set {pIdx}`, UDim2.new(1, 0, 0, 52), UDim2.new(), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 14)
		rowBtn.Name = `PresetOption_{pIdx}`
		rowBtn.TextXAlignment = Enum.TextXAlignment.Left
		rowBtn.ZIndex = 73
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 14)
		pad.Parent = rowBtn
		local subLbl = Theme.makeLabel(rowBtn, "", UDim2.fromOffset(170, 52), UDim2.new(1, -180, 0, 0), Theme.COL_GOLD_LIGHT, 11, Enum.TextXAlignment.Right, true)
		subLbl.ZIndex = 74
		rowBtn.MouseButton1Click:Connect(function()
			presetPickerOverlay.Visible = false
			sendAction("SwitchPreset", pIdx)
		end)
		ppRowBtns[pIdx] = { btn = rowBtn, subLbl = subLbl }
	end

	local function openPresetPicker()
		if latestState then
			local p = latestState.profile
			for idx = 1, 3 do
				local pr = p.presets and p.presets[idx]
				local isAct = p.activePreset == idx
				local r = ppRowBtns[idx]
				r.btn.Text = if pr then pr.name else `Set {idx}`
				local petsN = if pr then #pr.pets else 0
				local sksN = if pr then #pr.skills else 0
				r.subLbl.Text = if isAct then `✓ En cours ({petsN}A · {sksN}S)` else `{petsN} Acolytes · {sksN} Sorts`
				local g = r.btn:FindFirstChildOfClass("UIGradient")
				if g then
					g.Color = if isAct then ColorSequence.new(Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK) else ColorSequence.new(Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT)
				end
			end
		end
		presetPickerOverlay.Visible = true
	end

	-- Preset Rename Modal
	local presetRenameOverlay = Instance.new("Frame")
	presetRenameOverlay.Name = "PresetRenameOverlay"
	presetRenameOverlay.Size = UDim2.fromScale(1, 1)
	presetRenameOverlay.BackgroundColor3 = Color3.fromHex("#120A06")
	presetRenameOverlay.BackgroundTransparency = 0.35
	presetRenameOverlay.Visible = false
	presetRenameOverlay.ZIndex = 72
	presetRenameOverlay.Parent = backdrop

	local prWin = Instance.new("Frame")
	prWin.AnchorPoint = Vector2.new(0.5, 0.5)
	prWin.Position = UDim2.fromScale(0.5, 0.5)
	prWin.Size = UDim2.fromOffset(330, 178)
	prWin.ZIndex = 73
	prWin.Parent = presetRenameOverlay
	Theme.styleParchment(prWin, 14, Theme.COL_WOOD_DARK)
	Theme.makeRibbonHeader(prWin, "Renommer le Set", 76)
	local prClose = Theme.makeButton(prWin, "X", UDim2.fromOffset(32, 32), UDim2.new(1, -24, 0, -8), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 14)
	prClose.ZIndex = 77
	Theme.addCorner(prClose, 99)
	prClose.MouseButton1Click:Connect(function()
		presetRenameOverlay.Visible = false
	end)

	local prBoxBg = Instance.new("Frame")
	prBoxBg.Position = UDim2.fromOffset(18, 48)
	prBoxBg.Size = UDim2.new(1, -36, 0, 42)
	prBoxBg.ZIndex = 74
	prBoxBg.Parent = prWin
	Theme.styleDarkCard(prBoxBg, 10, Theme.COL_GOLD_MAIN)
	local prInput = Instance.new("TextBox")
	prInput.Position = UDim2.fromOffset(10, 2)
	prInput.Size = UDim2.new(1, -20, 1, -4)
	prInput.BackgroundTransparency = 1
	prInput.Font = Theme.FONT_DISPLAY
	prInput.PlaceholderText = "Nom du Set (ex: Boss, PvP...)"
	prInput.PlaceholderColor3 = Theme.COL_INK_MUTED
	prInput.TextColor3 = Theme.COL_CREAM_TEXT
	prInput.TextSize = 15
	prInput.ClearTextOnFocus = false
	prInput.ZIndex = 75
	prInput.Parent = prBoxBg

	local prSaveBtn = Theme.makeButton(prWin, "Enregistrer", UDim2.fromOffset(164, 40), UDim2.new(0.5, -82, 1, -56), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 14)
	prSaveBtn.ZIndex = 75
	prSaveBtn.MouseButton1Click:Connect(function()
		if latestState and prInput.Text ~= "" then
			sendAction("RenamePreset", latestState.profile.activePreset, prInput.Text)
		end
		presetRenameOverlay.Visible = false
	end)

	local function openPresetRename()
		if latestState then
			local pr = latestState.profile.presets and latestState.profile.presets[latestState.profile.activePreset]
			prInput.Text = if pr then pr.name else `Set {latestState.profile.activePreset}`
		end
		presetRenameOverlay.Visible = true
	end

	type BuildDeckUI = {
		presetBtn: TextButton,
		squadBar: Frame,
		globalLbl: TextLabel,
		equipBestBtn: TextButton,
		upgradeAllBtn: TextButton,
		upDot: Frame,
	}

	local function makeBuildDeckAndStrips(
		parentPage: Frame,
		deckY: number,
		prefix: string,
		onEquipBest: () -> (),
		onUpgradeAll: () -> (),
		extraClassBtn: boolean
	): BuildDeckUI
		local deckCard = Instance.new("Frame")
		deckCard.Name = `{prefix}DeckCard`
		deckCard.Position = UDim2.fromOffset(0, deckY)
		deckCard.Size = UDim2.new(1, 0, 0, 96)
		deckCard.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
		deckCard.ZIndex = 43
		deckCard.Parent = parentPage
		Theme.addCorner(deckCard, 10)
		Theme.addStroke(deckCard, Theme.COL_WOOD_STROKE, 2)

		local presetBtn = Theme.makeButton(deckCard, "Set Un ▾", UDim2.fromOffset(132, 28), UDim2.fromOffset(8, 6), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 12)
		presetBtn.Name = `{prefix}PresetBtn`
		presetBtn.ZIndex = 45
		presetBtn.MouseButton1Click:Connect(openPresetPicker)

		local renameBtn = Instance.new("ImageButton")
		renameBtn.Name = `{prefix}RenamePresetBtn`
		renameBtn.Position = UDim2.fromOffset(146, 6)
		renameBtn.Size = UDim2.fromOffset(28, 28)
		renameBtn.BackgroundColor3 = Theme.COL_PARCHMENT_CARD
		renameBtn.Image = (AssetIds.UI_ICONS and AssetIds.UI_ICONS.Quill) or ""
		renameBtn.ScaleType = Enum.ScaleType.Fit
		renameBtn.AutoButtonColor = false
		renameBtn.ZIndex = 45
		renameBtn.Parent = deckCard
		Theme.addCorner(renameBtn, 99)
		Theme.addStroke(renameBtn, Theme.COL_GOLD_MAIN, 1.8)
		renameBtn.MouseButton1Click:Connect(openPresetRename)

		local statusLbl = Theme.makeLabel(deckCard, "En cours d'utilisation", UDim2.new(1, -188, 0, 28), UDim2.fromOffset(180, 6), Theme.COL_GREEN_DARK, 12, Enum.TextXAlignment.Right, true)
		statusLbl.ZIndex = 45

		local squadBar = Instance.new("Frame")
		squadBar.Position = UDim2.fromOffset(8, 37)
		squadBar.Size = UDim2.new(1, -16, 0, 54)
		squadBar.BackgroundTransparency = 1
		squadBar.ZIndex = 44
		squadBar.Parent = deckCard

		local squadGrid = Instance.new("UIGridLayout")
		squadGrid.CellSize = UDim2.fromScale(0.188, 1)
		squadGrid.CellPadding = UDim2.fromScale(0.014, 0)
		squadGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center
		squadGrid.VerticalAlignment = Enum.VerticalAlignment.Center
		squadGrid.Parent = squadBar

		local globalStrip = Instance.new("Frame")
		globalStrip.Position = UDim2.fromOffset(0, deckY + 99)
		globalStrip.Size = UDim2.new(1, 0, 0, 24)
		globalStrip.ZIndex = 43
		globalStrip.Parent = parentPage
		Theme.styleWood(globalStrip, 7, Theme.COL_GOLD_DARK)

		local globalLbl = Theme.makeLabel(globalStrip, "Possession globale : PV & ATQ & DEF basiques +0%", UDim2.fromScale(1, 1), UDim2.new(), Color3.fromHex("#A9F25E"), 12, Enum.TextXAlignment.Center, true)
		globalLbl.ZIndex = 45
		Theme.addTextOutline(globalLbl, Theme.COL_WOOD_DARK, 1.5)

		local actionBar = Instance.new("Frame")
		actionBar.Position = UDim2.new(0, 0, 1, -92)
		actionBar.Size = UDim2.new(1, 0, 0, 38)
		actionBar.BackgroundTransparency = 1
		actionBar.ZIndex = 44
		actionBar.Parent = parentPage

		if extraClassBtn then
			local clsBtn = Theme.makeButton(actionBar, "Classe", UDim2.fromOffset(92, 34), UDim2.fromOffset(0, 2), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 12)
			clsBtn.Name = "SkillsToHeroBtn"
			clsBtn.ZIndex = 45
			clsBtn.MouseButton1Click:Connect(function()
				openTab("Hero")
			end)
		end

		local xEq = if extraClassBtn then UDim2.new(0.5, -138, 0, 1) else UDim2.new(0.5, -180, 0, 1)
		local xUp = if extraClassBtn then UDim2.new(0.5, 42, 0, 1) else UDim2.new(0.5, 10, 0, 1)
		local equipBestBtn = Theme.makeButton(actionBar, "Tout Équiper", UDim2.fromOffset(170, 36), xEq, Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 14)
		equipBestBtn.Name = `{prefix}EquipBestBtn`
		equipBestBtn.ZIndex = 45
		equipBestBtn.MouseButton1Click:Connect(onEquipBest)

		local upgradeAllBtn = Theme.makeButton(actionBar, "Tout Améliorer", UDim2.fromOffset(170, 36), xUp, Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 14)
		upgradeAllBtn.Name = `{prefix}UpgradeAllBtn`
		upgradeAllBtn.ZIndex = 45
		upgradeAllBtn.MouseButton1Click:Connect(onUpgradeAll)

		local upDot = Instance.new("Frame")
		upDot.Position = UDim2.new(1, -10, 0, -4)
		upDot.Size = UDim2.fromOffset(14, 14)
		upDot.BackgroundColor3 = Theme.COL_RED_LIGHT
		upDot.BorderSizePixel = 0
		upDot.Visible = false
		upDot.ZIndex = 48
		upDot.Parent = upgradeAllBtn
		Theme.addCorner(upDot, 99)
		Theme.addStroke(upDot, Theme.COL_CREAM_TEXT, 1.5)

		return {
			presetBtn = presetBtn,
			squadBar = squadBar,
			globalLbl = globalLbl,
			equipBestBtn = equipBestBtn,
			upgradeAllBtn = upgradeAllBtn,
			upDot = upDot,
		}
	end

	-- === 2. COMPAGNONS TAB (Classic Fantasy Pets, Role Filter, Search, Sorted by Rarity) ===
	local petsPage = pages.Pets
	local selectedRoleFilter: string = "ALL"
	local petSearchQuery: string = ""

	local petBannerUI = buildBannerWidget(petsPage, 0, "Bannière Familiers (28)", function()
		sendAction("UpgradeAllPets")
	end, function()
		openRatesOverlay("Pet")
	end, true)

	local petDeckUI = makeBuildDeckAndStrips(petsPage, 78, "Pet", function()
		sendAction("EquipBestPets")
	end, function()
		sendAction("UpgradeAllPets")
	end, false)
	local petSquadBar = petDeckUI.squadBar
	local pPresetBtn = petDeckUI.presetBtn
	local pGlobalLbl = petDeckUI.globalLbl

	-- Role Filter + Live Search Strip
	local filterBar = Instance.new("Frame")
	filterBar.Position = UDim2.fromOffset(0, 204)
	filterBar.Size = UDim2.new(1, 0, 0, 30)
	filterBar.BackgroundTransparency = 1
	filterBar.ZIndex = 43
	filterBar.Parent = petsPage

	local roleHolder = Instance.new("Frame")
	roleHolder.Size = UDim2.new(0.62, -6, 1, 0)
	roleHolder.BackgroundTransparency = 1
	roleHolder.ZIndex = 43
	roleHolder.Parent = filterBar

	local roleLayout = Instance.new("UIListLayout")
	roleLayout.FillDirection = Enum.FillDirection.Horizontal
	roleLayout.Padding = UDim.new(0, 6)
	roleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	roleLayout.Parent = roleHolder

	local searchBoxFrame = Instance.new("Frame")
	searchBoxFrame.Position = UDim2.fromScale(0.62, 0)
	searchBoxFrame.Size = UDim2.fromScale(0.38, 1)
	searchBoxFrame.ZIndex = 44
	searchBoxFrame.Parent = filterBar
	Theme.styleDarkCard(searchBoxFrame, 8, Theme.COL_GOLD_DARK)
	ArtIcons.build(searchBoxFrame, "SearchGlass", UDim2.fromOffset(22, 22), UDim2.fromOffset(18, 17), Theme.COL_GOLD_LIGHT, 45)
	local searchInput = Instance.new("TextBox")
	searchInput.Position = UDim2.fromOffset(36, 2)
	searchInput.Size = UDim2.new(1, -42, 1, -4)
	searchInput.BackgroundTransparency = 1
	searchInput.Font = Theme.FONT_BODY
	searchInput.PlaceholderText = "Rechercher compagnon..."
	searchInput.PlaceholderColor3 = Theme.COL_INK_MUTED
	searchInput.TextColor3 = Theme.COL_CREAM_TEXT
	searchInput.TextSize = 12
	searchInput.TextXAlignment = Enum.TextXAlignment.Left
	searchInput.ClearTextOnFocus = false
	searchInput.Text = ""
	searchInput.ZIndex = 45
	searchInput.Parent = searchBoxFrame

	local rebuildPetsGrid: (state: Types.ClientStateSnapshot) -> ()
	local refreshBannerHeaderAndTabs: (state: Types.ClientStateSnapshot) -> ()

	local roleFilterBtns: { [string]: TextButton } = {}
	local function updateRoleFilterStyles()
		for k, btn in roleFilterBtns do
			local grad = btn:FindFirstChildOfClass("UIGradient")
			if grad then
				if k == selectedRoleFilter then
					grad.Color = ColorSequence.new(Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK)
				else
					grad.Color = ColorSequence.new(Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT)
				end
			end
		end
	end
	for _, rd in {
		{ key = "ALL", label = "Tous" },
		{ key = "DPS", label = "DPS" },
		{ key = "Tank", label = "Tank" },
		{ key = "Support", label = "Support" },
		{ key = "Farm", label = "Farm" },
	} do
		local b = Theme.makeButton(roleHolder, rd.label, UDim2.fromOffset(74, 30), UDim2.new(), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 11)
		b.ZIndex = 44
		b.MouseButton1Click:Connect(function()
			selectedRoleFilter = rd.key
			updateRoleFilterStyles()
			if latestState then
				rebuildPetsGrid(latestState)
			end
		end)
		roleFilterBtns[rd.key] = b
	end
	updateRoleFilterStyles()

	searchInput:GetPropertyChangedSignal("Text"):Connect(function()
		petSearchQuery = string.lower(searchInput.Text)
		if latestState then
			rebuildPetsGrid(latestState)
		end
	end)

	local petScroll = Instance.new("ScrollingFrame")
	petScroll.Position = UDim2.fromOffset(0, 238)
	petScroll.Size = UDim2.new(1, 0, 1, -334)
	petScroll.BackgroundTransparency = 1
	petScroll.BorderSizePixel = 0
	petScroll.ScrollBarThickness = 6
	petScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	petScroll.CanvasSize = UDim2.new()
	petScroll.ZIndex = 43
	petScroll.Parent = petsPage

	local petGrid = Instance.new("UIGridLayout")
	petGrid.CellSize = UDim2.fromOffset(200, 134)
	petGrid.CellPadding = UDim2.fromOffset(8, 8)
	petGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center
	petGrid.Parent = petScroll

	local petFooter = Instance.new("Frame")
	petFooter.Position = UDim2.new(0, 0, 1, -52)
	petFooter.Size = UDim2.new(1, 0, 0, 52)
	petFooter.BackgroundTransparency = 1
	petFooter.ZIndex = 43
	petFooter.Parent = petsPage

	local pPull1 = Theme.makeButton(petFooter, "x1", UDim2.new(0.24, -4, 1, 0), UDim2.fromScale(0, 0), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 13)
	local pPull10 = Theme.makeButton(petFooter, "x10", UDim2.new(0.24, -4, 1, 0), UDim2.fromScale(0.25, 0), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 14)
	local pPull35 = Theme.makeButton(petFooter, "x35", UDim2.new(0.24, -4, 1, 0), UDim2.fromScale(0.50, 0), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 14)
	local pPull100 = Theme.makeButton(petFooter, "x100", UDim2.fromScale(0.25, 1), UDim2.fromScale(0.75, 0), Theme.COL_PURPLE_LIGHT, Theme.COL_PURPLE_DARK, Theme.COL_WOOD_DARK, 14)
	pPull1.MouseButton1Click:Connect(function()
		sendAction("SummonPets", 1)
	end)
	pPull10.MouseButton1Click:Connect(function()
		sendAction("SummonPets", 10)
	end)
	pPull35.MouseButton1Click:Connect(function()
		sendAction("SummonPets", 35)
	end)
	pPull100.MouseButton1Click:Connect(function()
		sendAction("SummonPets", 100)
	end)

	-- === 3. SKILLS GACHA TAB (28 Anime Skills across 7 Rarities) ===
	local skillsPage = pages.Skills
	local skBannerUI = buildBannerWidget(skillsPage, 0, "Bannière Compétences (28)", function()
		sendAction("UpgradeAllSkills")
	end, function()
		openRatesOverlay("Skill")
	end)

	local skDeckUI = makeBuildDeckAndStrips(skillsPage, 78, "Skill", function()
		sendAction("EquipBestSkills")
	end, function()
		sendAction("UpgradeAllSkills")
	end, true)
	local skSquadBar = skDeckUI.squadBar
	local sPresetBtn = skDeckUI.presetBtn
	local sGlobalLbl = skDeckUI.globalLbl

	local skScroll = Instance.new("ScrollingFrame")
	skScroll.Position = UDim2.fromOffset(0, 206)
	skScroll.Size = UDim2.new(1, 0, 1, -302)
	skScroll.BackgroundTransparency = 1
	skScroll.BorderSizePixel = 0
	skScroll.ScrollBarThickness = 6
	skScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	skScroll.CanvasSize = UDim2.new()
	skScroll.ZIndex = 43
	skScroll.Parent = skillsPage

	local skGrid = Instance.new("UIGridLayout")
	skGrid.CellSize = UDim2.fromOffset(212, 124)
	skGrid.CellPadding = UDim2.fromOffset(8, 8)
	skGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center
	skGrid.Parent = skScroll

	local skFooter = Instance.new("Frame")
	skFooter.Position = UDim2.new(0, 0, 1, -52)
	skFooter.Size = UDim2.new(1, 0, 0, 52)
	skFooter.BackgroundTransparency = 1
	skFooter.ZIndex = 43
	skFooter.Parent = skillsPage

	local sPull1 = Theme.makeButton(skFooter, "x1", UDim2.new(0.24, -4, 1, 0), UDim2.fromScale(0, 0), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 13)
	local sPull10 = Theme.makeButton(skFooter, "x10", UDim2.new(0.24, -4, 1, 0), UDim2.fromScale(0.25, 0), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 14)
	local sPull35 = Theme.makeButton(skFooter, "x35", UDim2.new(0.24, -4, 1, 0), UDim2.fromScale(0.50, 0), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 14)
	local sPull100 = Theme.makeButton(skFooter, "x100", UDim2.fromScale(0.25, 1), UDim2.fromScale(0.75, 0), Theme.COL_PURPLE_LIGHT, Theme.COL_PURPLE_DARK, Theme.COL_WOOD_DARK, 14)
	sPull1.MouseButton1Click:Connect(function()
		sendAction("SummonSkills", 1)
	end)
	sPull10.MouseButton1Click:Connect(function()
		sendAction("SummonSkills", 10)
	end)
	sPull35.MouseButton1Click:Connect(function()
		sendAction("SummonSkills", 35)
	end)
	sPull100.MouseButton1Click:Connect(function()
		sendAction("SummonSkills", 100)
	end)

	-- === 5. AUTO-STACK QUESTS & MILESTONES TAB ===
	local questsPage = pages.Quests
	local questsTop = Instance.new("Frame")
	questsTop.Size = UDim2.new(1, 0, 0, 56)
	questsTop.ZIndex = 43
	questsTop.Parent = questsPage
	Theme.styleWood(questsTop, 10, Theme.COL_GOLD_DARK)

	local questsTopLbl = Theme.makeLabel(questsTop, "0 quête(s) prête(s)", UDim2.fromScale(0.56, 1), UDim2.fromOffset(14, 0), Theme.COL_GOLD_LIGHT, 15, Enum.TextXAlignment.Left, true)
	local claimAllQuestsBtn = Theme.makeButton(questsTop, "TOUT RÉCLAMER (0)", UDim2.fromOffset(210, 38), UDim2.new(1, -222, 0.5, -19), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 14)
	claimAllQuestsBtn.MouseButton1Click:Connect(function()
		sendAction("ClaimQuest")
	end)

	local questsScroll = Instance.new("ScrollingFrame")
	questsScroll.Position = UDim2.fromOffset(0, 64)
	questsScroll.Size = UDim2.new(1, 0, 1, -64)
	questsScroll.BackgroundTransparency = 1
	questsScroll.BorderSizePixel = 0
	questsScroll.ScrollBarThickness = 6
	questsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	questsScroll.CanvasSize = UDim2.new()
	questsScroll.ZIndex = 43
	questsScroll.Parent = questsPage

	local questsList = Instance.new("UIListLayout")
	questsList.Padding = UDim.new(0, 8)
	questsList.Parent = questsScroll

	local mainQuestCard = Instance.new("Frame")
	mainQuestCard.Size = UDim2.new(1, -10, 0, 96)
	mainQuestCard.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
	mainQuestCard.ZIndex = 44
	mainQuestCard.Parent = questsScroll
	Theme.addCorner(mainQuestCard, 10)
	Theme.addStroke(mainQuestCard, Theme.COL_GOLD_MAIN, 2.5)
	local mainQTitle = Theme.makeLabel(mainQuestCard, "Quête Principale #1", UDim2.new(0.70, 0, 0, 26), UDim2.fromOffset(12, 8), Theme.COL_INK_DARK, 15, Enum.TextXAlignment.Left, true)
	local mainQStackTag = Theme.makeLabel(mainQuestCard, "EMPILAGE AUTO +1/+1/+1", UDim2.new(0.28, -12, 0, 22), UDim2.new(0.72, 0, 0, 8), Theme.COL_GREEN_DARK, 11, Enum.TextXAlignment.Right, true)
	local mainQBarBg = Instance.new("Frame")
	mainQBarBg.Position = UDim2.fromOffset(12, 38)
	mainQBarBg.Size = UDim2.new(1, -24, 0, 18)
	mainQBarBg.BackgroundColor3 = Theme.COL_WOOD_DARK
	mainQBarBg.BorderSizePixel = 0
	mainQBarBg.ZIndex = 45
	mainQBarBg.Parent = mainQuestCard
	Theme.addCorner(mainQBarBg, 6)
	local mainQFill = Instance.new("Frame")
	mainQFill.Size = UDim2.fromScale(0, 1)
	mainQFill.BackgroundColor3 = Theme.COL_GREEN_LIGHT
	mainQFill.BorderSizePixel = 0
	mainQFill.ZIndex = 46
	mainQFill.Parent = mainQBarBg
	Theme.addCorner(mainQFill, 6)
	local mainQBarTxt = Theme.makeLabel(mainQBarBg, "0/4", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, true)
	mainQBarTxt.ZIndex = 47
	local mainQStackSub = Theme.makeLabel(mainQuestCard, "", UDim2.new(1, -24, 0, 28), UDim2.fromOffset(12, 62), Theme.COL_INK_MUTED, 12, Enum.TextXAlignment.Left, false)

	local milestoneRowsHolder = Instance.new("Frame")
	milestoneRowsHolder.Size = UDim2.new(1, -10, 0, 480)
	milestoneRowsHolder.BackgroundTransparency = 1
	milestoneRowsHolder.ZIndex = 44
	milestoneRowsHolder.Parent = questsScroll
	local mGrid = Instance.new("UIListLayout")
	mGrid.Padding = UDim.new(0, 8)
	mGrid.Parent = milestoneRowsHolder

	-- === 6. BATTLE PASS S1 TAB (20 Slow Tiers + Padlock Dark Veil on Locked Tiers!) ===
	local passPage = pages.Pass
	local passTop = Instance.new("Frame")
	passTop.Size = UDim2.new(1, 0, 0, 62)
	passTop.ZIndex = 43
	passTop.Parent = passPage
	Theme.styleWood(passTop, 10, Theme.COL_GOLD_DARK)

	ArtIcons.build(passTop, "Pass", UDim2.fromOffset(40, 40), UDim2.fromOffset(28, 31), Theme.COL_GOLD_LIGHT, 45)
	local passXpLbl = Theme.makeLabel(passTop, "Pass Saison 1 • 0 XP", UDim2.fromOffset(340, 24), UDim2.fromOffset(56, 6), Theme.COL_GOLD_LIGHT, 15, Enum.TextXAlignment.Left, true)
	local passBarBg = Instance.new("Frame")
	passBarBg.Position = UDim2.fromOffset(56, 34)
	passBarBg.Size = UDim2.new(1, -420, 0, 18)
	passBarBg.BackgroundColor3 = Theme.COL_WOOD_DARK
	passBarBg.BorderSizePixel = 0
	passBarBg.ZIndex = 44
	passBarBg.Parent = passTop
	Theme.addCorner(passBarBg, 6)
	local passBarFill = Instance.new("Frame")
	passBarFill.Size = UDim2.fromScale(0, 1)
	passBarFill.BackgroundColor3 = Theme.COL_PURPLE_LIGHT
	passBarFill.BorderSizePixel = 0
	passBarFill.ZIndex = 45
	passBarFill.Parent = passBarBg
	Theme.addCorner(passBarFill, 6)
	local passBarTxt = Theme.makeLabel(passBarBg, "Palier 0/30", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
	passBarTxt.ZIndex = 46

	local claimAllBtn = Theme.makeButton(passTop, "TOUT RÉCLAMER", UDim2.fromOffset(156, 38), UDim2.new(1, -342, 0.5, -19), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 13)
	local unlockPassBtn = Theme.makeButton(passTop, "PREMIUM 249 R$", UDim2.fromOffset(168, 38), UDim2.new(1, -176, 0.5, -19), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 13)
	claimAllBtn.MouseButton1Click:Connect(function()
		sendAction("ClaimAllPass")
	end)
	unlockPassBtn.MouseButton1Click:Connect(function()
		sendAction("PurchasePass", "BattlePassPremium")
	end)

	local passScroll = Instance.new("ScrollingFrame")
	passScroll.Position = UDim2.fromOffset(0, 70)
	passScroll.Size = UDim2.new(1, 0, 1, -132)
	passScroll.BackgroundTransparency = 1
	passScroll.BorderSizePixel = 0
	passScroll.ScrollBarThickness = 6
	passScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	passScroll.CanvasSize = UDim2.new()
	passScroll.ZIndex = 43
	passScroll.Parent = passPage
	local passList = Instance.new("UIListLayout")
	passList.Padding = UDim.new(0, 8)
	passList.Parent = passScroll

	-- Post-Tier-30 Repeat Chest Bar (IMG_4952 Récompenses supplémentaires 0/20)
	local passExtraBar = Instance.new("Frame")
	passExtraBar.Position = UDim2.new(0, 0, 1, -56)
	passExtraBar.Size = UDim2.new(1, 0, 0, 54)
	passExtraBar.ZIndex = 43
	passExtraBar.Parent = passPage
	Theme.styleDarkCard(passExtraBar, 10, Theme.COL_GOLD_MAIN)
	local passExtraLbl = Theme.makeLabel(passExtraBar, "Récompenses supplémentaires (0/20)", UDim2.new(1, -190, 0, 22), UDim2.fromOffset(12, 5), Theme.COL_GOLD_LIGHT, 13, Enum.TextXAlignment.Left, true)
	passExtraLbl.ZIndex = 44
	local passExtraSub = Theme.makeLabel(passExtraBar, "Après rang 30 : 100 XP = +50 Diam., +3 T.Pets, +3 T.Sorts", UDim2.new(1, -190, 0, 20), UDim2.fromOffset(12, 28), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, false)
	passExtraSub.ZIndex = 44
	local passExtraBtn = Theme.makeButton(passExtraBar, "Ouvrir Coffre (0)", UDim2.fromOffset(168, 36), UDim2.new(1, -178, 0.5, -18), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 12)
	Theme.setDarkButtonText(passExtraBtn, true)
	passExtraBtn.ZIndex = 44
	passExtraBtn.MouseButton1Click:Connect(function()
		sendAction("ClaimPassExtraChest")
	end)

	local function getRewardIconKind(reward: Types.RewardBundle): string
		if reward.gems and reward.gems > 0 then
			return "Diamond"
		elseif reward.petTickets and reward.petTickets > 0 then
			return "PetTicket"
		elseif reward.skillTickets and reward.skillTickets > 0 then
			return "SkillTicket"
		elseif reward.lanternCharges and reward.lanternCharges > 0 then
			return "LanternIcon"
		elseif reward.keys and reward.keys > 0 then
			return "DungeonKey"
		end
		return "GoldCoin"
	end

	local function makePassLockVeil(btn: TextButton): Frame
		local veil = Instance.new("Frame")
		veil.Size = UDim2.fromScale(1, 1)
		veil.BackgroundColor3 = Color3.fromHex("#181412")
		veil.BackgroundTransparency = 0.56
		veil.BorderSizePixel = 0
		veil.ZIndex = btn.ZIndex + 2
		veil.Visible = true
		veil.Parent = btn
		Theme.addCorner(veil, 10)
		ArtIcons.build(veil, "Padlock", UDim2.fromOffset(22, 22), UDim2.new(1, -18, 0.5, 0), Theme.COL_GOLD_LIGHT, btn.ZIndex + 6)
		return veil
	end

	local passRows: { [number]: { freeLbl: TextLabel, premLbl: TextLabel, freeLock: Frame, premLock: Frame, lbl: TextLabel } } = {}
	for _, tierDef in GameConfig.BATTLE_PASS_TIERS do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -10, 0, 58)
		row.BackgroundColor3 = Theme.COL_PARCHMENT_CARD
		row.ZIndex = 44
		row.Parent = passScroll
		Theme.addCorner(row, 8)
		Theme.addStroke(row, if tierDef.tier == 20 then Theme.COL_GOLD_MAIN else Theme.COL_WOOD_STROKE, if tierDef.tier == 20 then 2.5 else 1.5)

		local lbl = Theme.makeLabel(row, `Palier {tierDef.tier} ({Theme.formatNum(tierDef.xpRequired)} XP)`, UDim2.fromScale(0.28, 1), UDim2.fromOffset(12, 0), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Left, true)
		local freeBtn = Theme.makeButton(row, "", UDim2.new(0.33, -8, 0, 42), UDim2.new(0.30, 0, 0.5, -21), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 12)
		local premBtn = Theme.makeButton(row, "", UDim2.new(0.35, -8, 0, 42), UDim2.new(0.64, 0, 0.5, -21), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 12)

		local freeLbl = Theme.makeLabel(freeBtn, "", UDim2.new(1, -66, 1, 0), UDim2.fromOffset(36, 0), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, true)
		freeLbl.ZIndex = freeBtn.ZIndex + 3
		Theme.addTextOutline(freeLbl, Theme.COL_WOOD_DARK, 1.2)
		local premLbl = Theme.makeLabel(premBtn, "", UDim2.new(1, -66, 1, 0), UDim2.fromOffset(36, 0), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, true)
		premLbl.ZIndex = premBtn.ZIndex + 3
		Theme.addTextOutline(premLbl, Theme.COL_WOOD_DARK, 1.2)

		if tierDef.freePetId then
			local fDef = GameConfig.getPetDef(tierDef.freePetId)
			if fDef then
				local holder = Instance.new("Frame")
				holder.Size = UDim2.fromOffset(30, 30)
				holder.Position = UDim2.fromOffset(4, 6)
				holder.BackgroundTransparency = 1
				holder.ZIndex = freeBtn.ZIndex + 2
				holder.Parent = freeBtn
				AnimeRenderer.buildAnimePet(holder, fDef, nil, freeBtn.ZIndex + 2)
			end
		else
			ArtIcons.build(freeBtn, getRewardIconKind(tierDef.freeReward), UDim2.fromOffset(26, 26), UDim2.fromOffset(19, 21), Theme.COL_BLUE_LIGHT, freeBtn.ZIndex + 2)
		end

		if tierDef.premiumPetId then
			local pDef = GameConfig.getPetDef(tierDef.premiumPetId)
			if pDef then
				local holder = Instance.new("Frame")
				holder.Size = UDim2.fromOffset(30, 30)
				holder.Position = UDim2.fromOffset(4, 6)
				holder.BackgroundTransparency = 1
				holder.ZIndex = premBtn.ZIndex + 2
				holder.Parent = premBtn
				AnimeRenderer.buildAnimePet(holder, pDef, nil, premBtn.ZIndex + 2)
			end
		else
			ArtIcons.build(premBtn, getRewardIconKind(tierDef.premiumReward), UDim2.fromOffset(26, 26), UDim2.fromOffset(19, 21), Theme.COL_GOLD_LIGHT, premBtn.ZIndex + 2)
		end

		local freeLock = makePassLockVeil(freeBtn)
		local premLock = makePassLockVeil(premBtn)

		freeBtn.MouseButton1Click:Connect(function()
			sendAction("ClaimPassTier", tierDef.tier, false)
		end)
		premBtn.MouseButton1Click:Connect(function()
			sendAction("ClaimPassTier", tierDef.tier, true)
		end)
		passRows[tierDef.tier] = { freeLbl = freeLbl, premLbl = premLbl, freeLock = freeLock, premLock = premLock, lbl = lbl }
	end

	-- === 7. GACHA PULL RESULTS OVERLAY ===
	local gachaOverlay = Instance.new("Frame")
	gachaOverlay.Size = UDim2.fromScale(1, 1)
	gachaOverlay.BackgroundColor3 = Color3.new(0, 0, 0)
	gachaOverlay.BackgroundTransparency = 0.45
	gachaOverlay.Visible = false
	gachaOverlay.ZIndex = 70
	gachaOverlay.Parent = backdrop

	local gachaBox = Instance.new("Frame")
	gachaBox.AnchorPoint = Vector2.new(0.5, 0.5)
	gachaBox.Position = UDim2.fromScale(0.5, 0.5)
	gachaBox.Size = UDim2.fromScale(0.86, 0.84)
	gachaBox.ZIndex = 71
	gachaBox.Parent = gachaOverlay
	Theme.styleParchment(gachaBox, 16, Theme.COL_GOLD_MAIN)

	local gachaTitle = Theme.makeLabel(gachaBox, "RÉSULTATS D'INVOCATION", UDim2.new(1, -24, 0, 38), UDim2.fromOffset(12, 10), Theme.COL_INK_DARK, 22, Enum.TextXAlignment.Center, true)
	gachaTitle.ZIndex = 72
	local gachaGridFrame = Instance.new("ScrollingFrame")
	gachaGridFrame.Position = UDim2.fromOffset(18, 56)
	gachaGridFrame.Size = UDim2.new(1, -36, 1, -122)
	gachaGridFrame.BackgroundTransparency = 1
	gachaGridFrame.BorderSizePixel = 0
	gachaGridFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	gachaGridFrame.CanvasSize = UDim2.new()
	gachaGridFrame.ZIndex = 72
	gachaGridFrame.Parent = gachaBox
	local gGrid = Instance.new("UIGridLayout")
	gGrid.CellSize = UDim2.fromOffset(118, 96)
	gGrid.CellPadding = UDim2.fromOffset(8, 8)
	gGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center
	gGrid.Parent = gachaGridFrame

	local lastGachaKind: ("Pet" | "Skill")? = nil
	local lastGachaCount = 10
	local gachaOkBtn = Theme.makeButton(gachaBox, "SUPER !", UDim2.fromOffset(180, 42), UDim2.new(0.28, -90, 1, -52), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 16)
	gachaOkBtn.ZIndex = 72
	gachaOkBtn.MouseButton1Click:Connect(function()
		gachaOverlay.Visible = false
	end)
	local gachaReBtn = Theme.makeButton(gachaBox, "RÉ-INVOQUER", UDim2.fromOffset(220, 42), UDim2.new(0.72, -110, 1, -52), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 15)
	gachaReBtn.ZIndex = 72
	gachaReBtn.MouseButton1Click:Connect(function()
		gachaOverlay.Visible = false
		if lastGachaKind == "Pet" then
			sendAction("SummonPets", lastGachaCount)
		elseif lastGachaKind == "Skill" then
			sendAction("SummonSkills", lastGachaCount)
		end
	end)

	-- === 8. OFFLINE AFK REWARD POPUP ===
	local afkBackdrop = Instance.new("Frame")
	afkBackdrop.Size = UDim2.fromScale(1, 1)
	afkBackdrop.BackgroundColor3 = Color3.new(0, 0, 0)
	afkBackdrop.BackgroundTransparency = 0.45
	afkBackdrop.Visible = false
	afkBackdrop.ZIndex = 65
	afkBackdrop.Parent = parentGui

	local afkBox = Instance.new("Frame")
	afkBox.AnchorPoint = Vector2.new(0.5, 0.5)
	afkBox.Position = UDim2.fromScale(0.5, 0.5)
	afkBox.Size = UDim2.fromOffset(380, 220)
	afkBox.ZIndex = 66
	afkBox.Parent = afkBackdrop
	Theme.styleParchment(afkBox, 14, Theme.COL_GOLD_MAIN)
	Theme.makeLabel(afkBox, "BUTIN HORS-LIGNE", UDim2.new(1, 0, 0, 36), UDim2.fromOffset(0, 12), Theme.COL_INK_DARK, 20, Enum.TextXAlignment.Center, true)
	local afkDesc = Theme.makeLabel(afkBox, "", UDim2.new(1, -28, 0, 92), UDim2.fromOffset(14, 54), Theme.COL_INK_DARK, 15, Enum.TextXAlignment.Center, false)
	local afkBtn = Theme.makeButton(afkBox, "RÉCOLTER !", UDim2.fromOffset(190, 44), UDim2.new(0.5, -95, 1, -58), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 16)
	afkBtn.MouseButton1Click:Connect(function()
		sendAction("ClaimOffline")
		afkBackdrop.Visible = false
	end)

	local function renderRatesList()
		if not latestState then
			return
		end
		local ban = if ratesKind == "Pet" then latestState.profile.petBanner else latestState.profile.skillBanner
		local lv = math.clamp(viewedRatesLevel, 1, GameConfig.MAX_BANNER_LEVEL)
		local odds = GameConfig.getBannerOdds(lv, 1.0)
		ratesTitle.Text = if ratesKind == "Pet"
			then "Probabilités • Familiers"
			else "Probabilités • Compétences"
		ratesLvLbl.Text = `Niveau {lv}{if lv == ban.level then " (Actuel)" else ""}`
		local needed = GameConfig.BANNER_LEVELS[ban.level].xpRequired
		ratesFooterLbl.Text = `Progression : {ban.xp}/{needed} EXP • Pity : {ban.pityCounter or 0}/{GameConfig.BANNER_PITY_THRESHOLD}\nLe niveau d'invocation augmente après un certain nombre d'invocations`

		for _, c in ratesListFrame:GetChildren() do
			if c:IsA("Frame") then
				c:Destroy()
			end
		end

		for _, e in odds do
			local rInfo = GameConfig.RARITIES[e.rarity] or GameConfig.RARITIES.Common
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, 36)
			row.BackgroundColor3 = Color3.fromHex("#FBF5E6")
			row.ZIndex = 78
			row.Parent = ratesListFrame
			Theme.addCorner(row, 10)
			Theme.addStroke(row, Color3.fromHex("#DFC9A4"), 1.2)

			local swatch = Instance.new("Frame")
			swatch.AnchorPoint = Vector2.new(0, 0.5)
			swatch.Position = UDim2.new(0, 12, 0.5, 0)
			swatch.Size = UDim2.fromOffset(24, 24)
			swatch.BackgroundColor3 = rInfo.color
			swatch.ZIndex = 79
			swatch.Parent = row
			Theme.addCorner(swatch, 6)
			Theme.addStroke(swatch, Theme.COL_WOOD_DARK, 1.8)

			local txtCol = rInfo.color:Lerp(Theme.COL_WOOD_DARK, 0.32)
			local rNameLbl = Theme.makeLabel(row, e.name, UDim2.fromScale(0.55, 1), UDim2.fromOffset(46, 0), txtCol, 14, Enum.TextXAlignment.Left, false)
			rNameLbl.Font = Theme.FONT_BODY
			rNameLbl.ZIndex = 79

			local pctLbl = Theme.makeLabel(row, GameConfig.formatOddsPct(e.pct), UDim2.fromScale(0.35, 1), UDim2.new(0.65, -14, 0, 0), txtCol, 14, Enum.TextXAlignment.Right, false)
			pctLbl.Font = Theme.FONT_BODY
			pctLbl.ZIndex = 79
		end
	end

	ratesPrevBtn.MouseButton1Click:Connect(function()
		viewedRatesLevel = math.max(1, viewedRatesLevel - 1)
		renderRatesList()
	end)
	ratesNextBtn.MouseButton1Click:Connect(function()
		viewedRatesLevel = math.min(GameConfig.MAX_BANNER_LEVEL, viewedRatesLevel + 1)
		renderRatesList()
	end)

	openRatesOverlay = function(kind: "Pet" | "Skill")
		ratesKind = kind
		if not latestState then
			return
		end
		local ban = if kind == "Pet" then latestState.profile.petBanner else latestState.profile.skillBanner
		viewedRatesLevel = math.clamp(ban.level, 1, GameConfig.MAX_BANNER_LEVEL)
		renderRatesList()
		ratesBackdrop.Visible = true
	end

	local function formatRewardShort(b: Types.RewardBundle, petId: string?): string
		local t: { string } = {}
		if b.gold then
			table.insert(t, `{b.gold} Or`)
		end
		if b.gems then
			table.insert(t, `{b.gems} Diam.`)
		end
		if b.lanternCharges then
			table.insert(t, `{b.lanternCharges} Chg`)
		end
		if b.petTickets then
			table.insert(t, `{b.petTickets} T.Comp`)
		end
		if b.skillTickets then
			table.insert(t, `{b.skillTickets} T.Sort`)
		end
		if b.keys then
			table.insert(t, `{b.keys} Clés`)
		end
		if petId then
			local pd = GameConfig.getPetDef(petId)
			if pd then
				table.insert(t, pd.name)
			end
		end
		return table.concat(t, " + ")
	end

	local function formatOddsLine(list: { GameConfig.OddsEntry }): string
		local parts: { string } = {}
		for _, e in list do
			table.insert(parts, `{e.name} {GameConfig.formatOddsPct(e.pct)}`)
		end
		return table.concat(parts, " • ")
	end

	local function updateBannerWidget(ui: BannerWidget, ban: Types.GachaBannerState, secretMult: number?)
		local lv = math.clamp(ban.level, 1, GameConfig.MAX_BANNER_LEVEL)
		local req = GameConfig.BANNER_LEVELS[lv].xpRequired
		local isMax = lv >= GameConfig.MAX_BANNER_LEVEL
		ui.lvlLbl.Text = `NIV. {lv}/{GameConfig.MAX_BANNER_LEVEL}`
		local ratio = if isMax then 1 else math.clamp(ban.xp / math.max(1, req), 0, 1)
		ui.xpFill.Size = UDim2.fromScale(ratio, 1)
		ui.xpText.Text = if isMax then `NIVEAU MAX ({ban.totalPulls} tirages)` else `{ban.xp}/{req} EXP`
		ui.pityLbl.Text = `Pity: {ban.pityCounter or 0}/{GameConfig.BANNER_PITY_THRESHOLD}`
		ui.oddsStrip.Text = formatOddsLine(GameConfig.getBannerOdds(lv, secretMult))
	end

	refreshBannerHeaderAndTabs = function(state: Types.ClientStateSnapshot)
		local accentCol = Theme.COL_GOLD_MAIN
		if petBannerUI.boxStroke then
			petBannerUI.boxStroke.Color = accentCol
		end
		petBannerUI.xpFill.BackgroundColor3 = Theme.COL_GREEN_LIGHT
		local featPet = GameConfig.getPetDef("luffy_g5")
		if petBannerUI.featHolder and featPet and petBannerUI.featPetId ~= featPet.id then
			petBannerUI.featPetId = featPet.id
			for _, ch in petBannerUI.featHolder:GetChildren() do
				if ch:IsA("Frame") then
					ch:Destroy()
				end
			end
			AnimeRenderer.buildAnimePet(petBannerUI.featHolder, featPet, nil, 45)
		end
		petBannerUI.titleLbl.Text = "Bannière Familiers Champi (28)"
		petBannerUI.titleLbl.TextColor3 = Theme.COL_GOLD_LIGHT
		updateBannerWidget(petBannerUI, state.profile.petBanner, 1.0)
	end

	-- Live 1-second timer tick for the 30-minute Featured Secret Banner countdown
	local timerAcc = 0
	RunService.Heartbeat:Connect(function(dt: number)
		if not backdrop.Visible or not pages.Pets.Visible or not latestState then
			return
		end
		timerAcc += dt
		if timerAcc >= 1.0 then
			timerAcc = 0
			refreshBannerHeaderAndTabs(latestState)
		end
	end)

	rebuildPetsGrid = function(state: Types.ClientStateSnapshot)
		local p = state.profile
		for _, c in petScroll:GetChildren() do
			if not c:IsA("UIGridLayout") then
				c:Destroy()
			end
		end

		local list = table.clone(GameConfig.PETS)
		table.sort(list, function(a, b)
			local oa = GameConfig.RARITIES[a.rarity].order
			local ob = GameConfig.RARITIES[b.rarity].order
			if oa ~= ob then
				return oa > ob
			end
			return a.powerRank > b.powerRank
		end)

		for _, def in list do
			if selectedRoleFilter ~= "ALL" and def.role ~= selectedRoleFilter then
				continue
			end
			if petSearchQuery ~= "" then
				local hay = string.lower(`{def.name} {def.animeLabel} {def.role} {def.effectName} {GameConfig.RARITIES[def.rarity].name}`)
				if not string.find(hay, petSearchQuery, 1, true) then
					continue
				end
			end

			local owned = p.ownedPets[def.id]
			local rInfo = GameConfig.RARITIES[def.rarity]
			local equipped = table.find(p.equippedPets, def.id) ~= nil

			local card = Instance.new("TextButton")
			card.BackgroundColor3 = if owned then Theme.COL_PARCHMENT_TOP else Color3.fromHex("#C8BA9E")
			card.Text = ""
			card.ZIndex = 44
			card.Parent = petScroll
			Theme.addCorner(card, 10)
			Theme.addStroke(card, if equipped then Theme.COL_GREEN_DARK elseif owned then rInfo.color else Theme.COL_WOOD_STROKE, if equipped then 3 else 2)

			local portraitHolder = Instance.new("Frame")
			portraitHolder.Position = UDim2.fromOffset(6, 6)
			portraitHolder.Size = UDim2.fromOffset(52, 52)
			portraitHolder.BackgroundColor3 = Theme.COL_DARK_CARD_BOT
			portraitHolder.ZIndex = 45
			portraitHolder.Parent = card
			Theme.addCorner(portraitHolder, 8)
			Theme.addStroke(portraitHolder, rInfo.color, 1.8)
			AnimeRenderer.buildAnimePet(portraitHolder, def, if equipped then p.equippedPetSkin else nil, 46)

			Theme.makeLabel(card, def.name, UDim2.new(1, -66, 0, 20), UDim2.fromOffset(62, 4), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Left, true).ZIndex = 45
			Theme.makePillBadge(card, def.role, ROLE_COLORS[def.role] or Theme.COL_BLUE_MAIN, UDim2.fromOffset(62, 24), UDim2.fromOffset(52, 16))
			Theme.makeLabel(card, rInfo.name, UDim2.new(1, -122, 0, 16), UDim2.fromOffset(118, 24), rInfo.color:Lerp(Theme.COL_WOOD_DARK, 0.25), 11, Enum.TextXAlignment.Left, true).ZIndex = 45
			Theme.makeLabel(card, `{def.animeLabel} • {def.effectName}`, UDim2.new(1, -66, 0, 16), UDim2.fromOffset(62, 42), Theme.COL_INK_MUTED, 10, Enum.TextXAlignment.Left, false).ZIndex = 45

			local PET_BONUS_LABELS: { [Types.PetBonusType]: string } = {
				atkPct = "ATQ",
				hpPct = "PV",
				critPct = "Crit",
				comboPct = "Combo",
				skillPct = "Sorts",
				goldPct = "Or",
			}
			local curLvl = if owned then owned.level else 1
			local activeBonusVal = math.floor((def.baseValue + (curLvl - 1) * def.perLevel) * 10 + 0.5) / 10
			local bonusStatName = PET_BONUS_LABELS[def.bonusType] or def.bonusType
			local statLine = `Équipé: +{activeBonusVal}% {bonusStatName} • Passif: +{def.ownedAtkBonus}% ATQ`
			Theme.makeLabel(card, statLine, UDim2.new(1, -12, 0, 16), UDim2.fromOffset(6, 60), if equipped then Theme.COL_GREEN_DARK else Theme.COL_INK_DARK, 10, Enum.TextXAlignment.Left, true).ZIndex = 45

			local subTxt = if owned
				then `{if equipped then "ÉQUIPÉ ✓ • " else ""}{def.description}`
				else def.description
			Theme.makeLabel(card, subTxt, UDim2.new(1, -12, 0, 32), UDim2.fromOffset(6, 77), if equipped then Theme.COL_GREEN_DARK else Theme.COL_INK_MUTED, 10, Enum.TextXAlignment.Left, false).ZIndex = 45

			-- Duplicate Progress Bar (IMG_4958)
			if owned then
				local reqCopies = GameConfig.getCopiesRequiredForLevel(owned.level)
				local barBg = Instance.new("Frame")
				barBg.Position = UDim2.fromOffset(6, 112)
				barBg.Size = UDim2.new(1, -12, 0, 15)
				barBg.BackgroundColor3 = Theme.COL_WOOD_DARK
				barBg.BorderSizePixel = 0
				barBg.ZIndex = 45
				barBg.Parent = card
				Theme.addCorner(barBg, 99)
				local barFill = Instance.new("Frame")
				barFill.Size = UDim2.fromScale(math.clamp(owned.copies / math.max(1, reqCopies), 0, 1), 1)
				barFill.BackgroundColor3 = if owned.copies >= reqCopies then Theme.COL_GREEN_LIGHT else Theme.COL_BLUE_LIGHT
				barFill.BorderSizePixel = 0
				barFill.ZIndex = 46
				barFill.Parent = barBg
				Theme.addCorner(barFill, 99)
				Theme.makeLabel(barBg, `Niv.{owned.level}  ({owned.copies}/{reqCopies})`, UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 9, Enum.TextXAlignment.Center, true).ZIndex = 47
				if owned.copies >= reqCopies then
					local upPill = Theme.makePillBadge(card, "▲", Theme.COL_GREEN_DARK, UDim2.new(1, -24, 0, 4), UDim2.fromOffset(20, 16))
					upPill.ZIndex = 48
				end
			end

			if owned then
				local pid = def.id
				card.MouseButton1Click:Connect(function()
					sendAction(if equipped then "UnequipPet" else "EquipPet", pid)
				end)
			end
		end
	end

	local function rebuildPetsAndSkills(state: Types.ClientStateSnapshot)
		local p = state.profile
		local presetName = if p.presets and p.presets[p.activePreset] then p.presets[p.activePreset].name else `Set {p.activePreset}`
		pPresetBtn.Text = `{presetName} ▾`
		sPresetBtn.Text = `{presetName} ▾`
		local totalGlobalPct = math.floor((state.ownedPetsBonusPct + state.ownedSkillsBonusPct) * 10 + 0.5) / 10
		local globalStr = `Possession globale : PV & ATQ & DEF basiques +{totalGlobalPct}%`
		pGlobalLbl.Text = globalStr
		sGlobalLbl.Text = globalStr

		local petUpReady = 0
		for _, entry in p.ownedPets do
			if entry.copies >= GameConfig.getCopiesRequiredForLevel(entry.level) then
				petUpReady += 1
			end
		end
		petDeckUI.upDot.Visible = petUpReady > 0

		local skUpReady = 0
		for _, entry in p.ownedSkills do
			if entry.copies >= GameConfig.getCopiesRequiredForLevel(entry.level) then
				skUpReady += 1
			end
		end
		skDeckUI.upDot.Visible = skUpReady > 0

		refreshBannerHeaderAndTabs(state)
		pPull1.Text = if p.petTickets >= 1 then "x1 (1 T.)" else "x1 (60 Diam.)"
		pPull10.Text = if p.petTickets >= 10 then "x10 (10 T.)" else "x10 (550 Diam.)"
		pPull35.Text = if p.petTickets >= 35 then "x35 (35 T.)" else "x35 (1800 Diam.)"
		pPull100.Text = if p.petTickets >= 100 then "x100 (100 T.)" else "x100 (4800 Diam.)"

		for _, c in petSquadBar:GetChildren() do
			if not c:IsA("UIGridLayout") then
				c:Destroy()
			end
		end
		for slotIdx = 1, 5 do
			local card = Instance.new("TextButton")
			card.Text = ""
			card.AutoButtonColor = false
			card.ZIndex = 44
			card.Parent = petSquadBar
			local locked = slotIdx > state.unlockedPetSlots
			local eqId = p.equippedPets[slotIdx]
			local def = if eqId then GameConfig.getPetDef(eqId) else nil
			if locked then
				Theme.styleDarkCard(card, 8, Theme.COL_GOLD_MAIN)
				ArtIcons.build(card, "Padlock", UDim2.fromOffset(20, 20), UDim2.fromOffset(18, 26), Theme.COL_GOLD_LIGHT, 46)
				Theme.makeLabel(card, `Slot {slotIdx}`, UDim2.new(1, -34, 1, 0), UDim2.fromOffset(30, 0), Theme.COL_GOLD_LIGHT, 10, Enum.TextXAlignment.Left, true).ZIndex = 46
				card.MouseButton1Click:Connect(function()
					openShopSubTab("Passes")
				end)
			elseif def then
				local rCol = GameConfig.RARITIES[def.rarity].color
				Theme.styleRarityTile(card, rCol, 8, true)
				local pTile = Instance.new("Frame")
				pTile.AnchorPoint = Vector2.new(0.5, 0)
				pTile.Position = UDim2.new(0.5, 0, 0, 4)
				pTile.Size = UDim2.fromOffset(34, 34)
				pTile.BackgroundTransparency = 1
				pTile.ZIndex = 46
				pTile.Parent = card
				AnimeRenderer.buildAnimePet(pTile, def, p.equippedPetSkin, 46)
				local entry = p.ownedPets[def.id]
				local lvNum = if entry then entry.level else 1
				local lvLbl = Theme.makeLabel(card, `Lv.{lvNum}`, UDim2.new(1, 0, 0, 14), UDim2.new(0, 0, 1, -15), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, true)
				Theme.addTextOutline(lvLbl, Theme.COL_WOOD_DARK, 1.5)
				lvLbl.ZIndex = 48
				local minusPill = Theme.makePillBadge(card, "-", Theme.COL_WOOD_DARK, UDim2.new(1, -18, 0, 2), UDim2.fromOffset(16, 13))
				minusPill.ZIndex = 48
				card.MouseButton1Click:Connect(function()
					sendAction("UnequipPet", def.id)
				end)
			else
				card.BackgroundColor3 = Theme.COL_PARCHMENT_CARD
				Theme.addCorner(card, 8)
				Theme.addStroke(card, Theme.COL_WOOD_STROKE, 1.5)
				Theme.makeLabel(card, "+", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_INK_MUTED, 16, Enum.TextXAlignment.Center, true).ZIndex = 45
			end
		end

		rebuildPetsGrid(state)

		-- Skills Banner & Slots
		updateBannerWidget(skBannerUI, p.skillBanner, 1.0)
		sPull1.Text = if p.skillTickets >= 1 then "x1 (1 T.)" else "x1 (60 💎)"
		sPull10.Text = if p.skillTickets >= 10 then "x10 (10 T.)" else "x10 (550 💎)"
		sPull35.Text = if p.skillTickets >= 35 then "x35 (35 T.)" else "x35 (1800 💎)"
		sPull100.Text = if p.skillTickets >= 100 then "x100 (100 T.)" else "x100 (4800 💎)"

		for _, c in skSquadBar:GetChildren() do
			if not c:IsA("UIGridLayout") then
				c:Destroy()
			end
		end
		for slotIdx = 1, 5 do
			local card = Instance.new("TextButton")
			card.Text = ""
			card.AutoButtonColor = false
			card.ZIndex = 44
			card.Parent = skSquadBar
			local locked = slotIdx > state.unlockedSkillSlots
			local eqId = p.equippedSkills[slotIdx]
			local def = if eqId then GameConfig.getSkillDef(eqId) else nil
			if locked then
				Theme.styleDarkCard(card, 8, Theme.COL_GOLD_MAIN)
				ArtIcons.build(card, "Padlock", UDim2.fromOffset(20, 20), UDim2.fromOffset(18, 26), Theme.COL_GOLD_LIGHT, 46)
				Theme.makeLabel(card, `Slot {slotIdx}`, UDim2.new(1, -34, 1, 0), UDim2.fromOffset(30, 0), Theme.COL_GOLD_LIGHT, 10, Enum.TextXAlignment.Left, true).ZIndex = 46
			elseif def then
				local rCol = GameConfig.RARITIES[def.rarity].color
				Theme.styleRarityTile(card, rCol, 8, true)
				ArtIcons.build(card, def.kind, UDim2.fromOffset(30, 30), UDim2.fromScale(0.5, 0.40), Color3.fromHex(def.colorHex), 46)
				local entry = p.ownedSkills[def.id]
				local lvNum = if entry then entry.level else 1
				local lvLbl = Theme.makeLabel(card, `Lv.{lvNum}`, UDim2.new(1, 0, 0, 14), UDim2.new(0, 0, 1, -15), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, true)
				Theme.addTextOutline(lvLbl, Theme.COL_WOOD_DARK, 1.5)
				lvLbl.ZIndex = 48
				local minusPill = Theme.makePillBadge(card, "-", Theme.COL_WOOD_DARK, UDim2.new(1, -18, 0, 2), UDim2.fromOffset(16, 13))
				minusPill.ZIndex = 48
				card.MouseButton1Click:Connect(function()
					sendAction("UnequipSkill", def.id)
				end)
			else
				card.BackgroundColor3 = Theme.COL_PARCHMENT_CARD
				Theme.addCorner(card, 8)
				Theme.addStroke(card, Theme.COL_WOOD_STROKE, 1.5)
				Theme.makeLabel(card, "+", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_INK_MUTED, 16, Enum.TextXAlignment.Center, true).ZIndex = 45
			end
		end

		for _, c in skScroll:GetChildren() do
			if not c:IsA("UIGridLayout") then
				c:Destroy()
			end
		end
		local sortedSkills = table.clone(GameConfig.SKILLS)
		table.sort(sortedSkills, function(a, b)
			local oa = GameConfig.RARITIES[a.rarity].order
			local ob = GameConfig.RARITIES[b.rarity].order
			if oa ~= ob then
				return oa > ob
			end
			return a.basePower > b.basePower
		end)
		local SKILL_ROLE_LABELS: { [string]: string } = {
			Invincible = "INVINCIBLE",
			HealShield = "SOIN • BOUCLIER",
			Haste = "VITESSE +",
			Stun = "ÉTOURD.",
			Berserk = "RAGE ATQ",
			Frost = "GIVRE",
			Lightning = "FOUDRE",
			Meteor = "MÉTÉORE",
			Nova = "NOVA",
			Cyclone = "RAFALE",
		}
		for _, def in sortedSkills do
			local owned = p.ownedSkills[def.id]
			local rInfo = GameConfig.RARITIES[def.rarity]
			local equipped = table.find(p.equippedSkills, def.id) ~= nil
			local isPrestige = rInfo.order >= 4
			local kindCol = Color3.fromHex(def.colorHex)
			local card = Instance.new("TextButton")
			card.BackgroundColor3 = if isPrestige then Color3.new(1, 1, 1) elseif owned then Theme.COL_PARCHMENT_TOP else Color3.fromHex("#C8BA9D")
			card.Text = ""
			card.AutoButtonColor = false
			card.ZIndex = 44
			card.Parent = skScroll
			Theme.addCorner(card, 11)
			Theme.addStroke(
				card,
				if equipped then Theme.COL_GREEN_LIGHT elseif isPrestige then rInfo.color elseif owned then rInfo.color else Theme.COL_WOOD_STROKE,
				if equipped then 3.2 elseif isPrestige then 2.8 else 2
			)
			if isPrestige then
				local pGrad = Instance.new("UIGradient")
				pGrad.Rotation = 115
				local topBg = rInfo.color:Lerp(Color3.fromHex("#1F1326"), if owned then 0.58 else 0.72)
				local botBg = rInfo.color:Lerp(Color3.fromHex("#0D0712"), if owned then 0.80 else 0.88)
				pGrad.Color = ColorSequence.new(topBg, botBg)
				pGrad.Parent = card
			end

			local iconTile = Instance.new("Frame")
			iconTile.Position = UDim2.fromOffset(7, 8)
			iconTile.Size = UDim2.fromOffset(48, 48)
			iconTile.ZIndex = 45
			iconTile.Parent = card
			Theme.styleRarityTile(iconTile, rInfo.color, 9, owned ~= nil or isPrestige)
			ArtIcons.build(iconTile, def.kind, UDim2.fromOffset(40, 40), UDim2.fromScale(0.5, 0.5), kindCol, 46)

			local titleCol = if isPrestige then Theme.COL_CREAM_TEXT else Theme.COL_INK_DARK
			local nameLbl = Theme.makeLabel(card, def.name, UDim2.new(1, -64, 0, 20), UDim2.fromOffset(60, 6), titleCol, 12, Enum.TextXAlignment.Left, true)
			nameLbl.ZIndex = 45
			if isPrestige then
				Theme.addTextOutline(nameLbl, Color3.fromHex("#0F0805"), 1.5)
			end

			local roleTag = SKILL_ROLE_LABELS[def.kind] or string.upper(def.kind)
			local rolePill = Theme.makePillBadge(card, roleTag, kindCol:Lerp(Theme.COL_WOOD_DARK, 0.35), UDim2.fromOffset(60, 28), UDim2.fromOffset(92, 17))
			rolePill.ZIndex = 46

			local cdLbl = Theme.makeLabel(card, `⏱ {def.cooldown}s`, UDim2.fromOffset(44, 17), UDim2.new(1, -50, 0, 28), if isPrestige then Theme.COL_GOLD_LIGHT else Theme.COL_INK_MUTED, 10, Enum.TextXAlignment.Right, true)
			cdLbl.ZIndex = 46

			local rarLbl = Theme.makeLabel(card, string.upper(rInfo.name), UDim2.fromOffset(56, 13), UDim2.fromOffset(4, 57), if isPrestige then rInfo.color else rInfo.color:Lerp(Theme.COL_WOOD_DARK, 0.25), 8, Enum.TextXAlignment.Center, true)
			rarLbl.ZIndex = 46

			local subCol = if equipped then Theme.COL_GREEN_LIGHT elseif isPrestige then Color3.fromHex("#FDE68A") else Theme.COL_INK_MUTED
			local subTxt = if owned
				then `{if equipped then "✓ ÉQUIPÉ • " else ""}{def.description}`
				else `Non obtenu • {def.description}`
			local subLbl = Theme.makeLabel(card, subTxt, UDim2.new(1, -68, 0, 38), UDim2.fromOffset(60, 48), subCol, 10, Enum.TextXAlignment.Left, false)
			subLbl.ZIndex = 45

			if owned then
				local reqCopies = GameConfig.getCopiesRequiredForLevel(owned.level)
				local barBg = Instance.new("Frame")
				barBg.Position = UDim2.fromOffset(7, 94)
				barBg.Size = UDim2.new(1, -14, 0, 16)
				barBg.BackgroundColor3 = Theme.COL_WOOD_DARK
				barBg.BorderSizePixel = 0
				barBg.ZIndex = 45
				barBg.Parent = card
				Theme.addCorner(barBg, 99)
				local barFill = Instance.new("Frame")
				barFill.Size = UDim2.fromScale(math.clamp(owned.copies / math.max(1, reqCopies), 0, 1), 1)
				barFill.BackgroundColor3 = if owned.copies >= reqCopies then Theme.COL_GREEN_LIGHT else Theme.COL_BLUE_LIGHT
				barFill.BorderSizePixel = 0
				barFill.ZIndex = 46
				barFill.Parent = barBg
				Theme.addCorner(barFill, 99)
				Theme.makeLabel(barBg, `Niv.{owned.level}  ({owned.copies}/{reqCopies})`, UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 9, Enum.TextXAlignment.Center, true).ZIndex = 47
				if owned.copies >= reqCopies then
					local upPill = Theme.makePillBadge(card, "▲", Theme.COL_GREEN_DARK, UDim2.new(1, -24, 0, 4), UDim2.fromOffset(20, 16))
					upPill.ZIndex = 48
				end
			end
			if owned then
				local sid = def.id
				card.MouseButton1Click:Connect(function()
					sendAction(if equipped then "UnequipSkill" else "EquipSkill", sid)
				end)
			end
		end
	end

	-- === VISUAL CLASS TREE REBUILDER ===
	rebuildClassTree = function()
		if not latestState then
			return
		end
		local p = latestState.profile
		local curCls = GameConfig.getClassDef(p.heroClass or "novice")
		local ancestors = GameConfig.getClassAncestors(curCls.id)
		local acquiredSet: { [string]: boolean } = {}
		for _, a in ancestors do
			acquiredSet[a.id] = true
		end
		acquiredSet[curCls.id] = true

		if not selectedTreeClassId then
			local children = GameConfig.getClassChildren(curCls.id)
			selectedTreeClassId = if #children > 0 then children[1].id else curCls.id
		end

		treeCanvas:ClearAllChildren()

		local nodeW, nodeH = 86, 78
		-- 0. Horizontal Tier Rope/Plank Dividers (IMG_4900 style)
		for _, td in {
			{ y = 104, label = "Niv. 15" },
			{ y = 210, label = "Niv. 30" },
			{ y = 316, label = "Niv. 50" },
			{ y = 422, label = "Niv. 75" },
			{ y = 528, label = "Niv. 100" },
		} do
			local rope = Instance.new("Frame")
			rope.Position = UDim2.new(0.02, 0, 0, td.y)
			rope.Size = UDim2.new(0.96, 0, 0, 2)
			rope.BackgroundColor3 = Color3.fromHex("#A57B4C")
			rope.BorderSizePixel = 0
			rope.ZIndex = 77
			rope.Parent = treeCanvas

			local tagPill = Instance.new("Frame")
			tagPill.AnchorPoint = Vector2.new(0, 0.5)
			tagPill.Position = UDim2.fromOffset(6, td.y)
			tagPill.Size = UDim2.fromOffset(58, 16)
			tagPill.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
			tagPill.ZIndex = 78
			tagPill.Parent = treeCanvas
			Theme.addCorner(tagPill, 99)
			Theme.addStroke(tagPill, Theme.COL_WOOD_DARK, 1.5)
			Theme.makeLabel(tagPill, td.label, UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_WOOD_DARK, 9, Enum.TextXAlignment.Center, true).ZIndex = 79
		end

		-- 1. Draw Branch Connectors (under nodes)
		local function drawConn(x1: number, y1: number, x2: number, y2: number, isLit: boolean)
			local col = if isLit then Theme.COL_GOLD_MAIN else Color3.fromHex("#7D6349")
			local midY = math.floor((y1 + y2) / 2)
			local v1 = Instance.new("Frame")
			v1.BorderSizePixel = 0
			v1.BackgroundColor3 = col
			v1.Position = UDim2.new(x1, -2, 0, y1)
			v1.Size = UDim2.fromOffset(4, math.max(2, midY - y1 + 2))
			v1.ZIndex = 77
			v1.Parent = treeCanvas

			if math.abs(x2 - x1) > 0.005 then
				local h = Instance.new("Frame")
				h.BorderSizePixel = 0
				h.BackgroundColor3 = col
				local minX = math.min(x1, x2)
				local maxX = math.max(x1, x2)
				h.Position = UDim2.new(minX, -2, 0, midY)
				h.Size = UDim2.new(maxX - minX, 4, 0, 4)
				h.ZIndex = 77
				h.Parent = treeCanvas
			end

			local v2 = Instance.new("Frame")
			v2.BorderSizePixel = 0
			v2.BackgroundColor3 = col
			v2.Position = UDim2.new(x2, -2, 0, midY)
			v2.Size = UDim2.fromOffset(4, math.max(2, y2 - midY + 2))
			v2.ZIndex = 77
			v2.Parent = treeCanvas
		end

		for _, cDef in GameConfig.CLASSES do
			if cDef.parentId then
				local posC = CLASS_TREE_LAYOUT[cDef.id]
				local posP = CLASS_TREE_LAYOUT[cDef.parentId]
				if posC and posP then
					local lit = acquiredSet[cDef.id] == true or cDef.parentId == curCls.id
					drawConn(posP.x, posP.y + nodeH, posC.x, posC.y, lit)
				end
			end
		end

		-- 2. Draw Interactive Nodes
		for _, cDef in GameConfig.CLASSES do
			local pos = CLASS_TREE_LAYOUT[cDef.id]
			if not pos then
				continue
			end
			local isCur = cDef.id == curCls.id
			local isAcq = acquiredSet[cDef.id] == true
			local isNext = cDef.parentId == curCls.id
			local canPromo = isNext and p.level >= cDef.minLevel and p.gold >= cDef.goldCost
			local isSel = cDef.id == selectedTreeClassId

			local nodeBtn = Instance.new("TextButton")
			nodeBtn.Text = ""
			nodeBtn.AutoButtonColor = false
			nodeBtn.AnchorPoint = Vector2.new(0.5, 0)
			nodeBtn.Position = UDim2.new(pos.x, 0, 0, pos.y)
			nodeBtn.Size = UDim2.fromOffset(nodeW, nodeH)
			nodeBtn.ZIndex = 78
			nodeBtn.Parent = treeCanvas

			local bgCol = if isCur
				then Color3.fromHex("#D1FAE5")
				elseif isAcq then Theme.COL_PARCHMENT_TOP
				elseif canPromo then Color3.fromHex("#ECFDF5")
				elseif isNext then Color3.fromHex("#FEF3C7")
				else Color3.fromHex("#E6DAC3")
			nodeBtn.BackgroundColor3 = bgCol
			Theme.addCorner(nodeBtn, 8)
			local strokeCol = if isSel
				then Theme.COL_INK_DARK
				elseif isCur or canPromo then Theme.COL_GREEN_DARK
				elseif isAcq then Color3.fromHex(cDef.colorHex)
				else Color3.fromHex("#A5845E")
			Theme.addStroke(nodeBtn, strokeCol, if isSel or isCur or canPromo then 2.6 else 1.5)

			-- Painted Hero Evolution Sprite
			local heroSprite = Instance.new("ImageLabel")
			heroSprite.AnchorPoint = Vector2.new(0.5, 0)
			heroSprite.Position = UDim2.new(0.5, 0, 0, 3)
			heroSprite.Size = UDim2.fromOffset(44, 44)
			heroSprite.BackgroundTransparency = 1
			heroSprite.Image = AssetIds.getHeroClassSprite(cDef.id, cDef.branch)
			heroSprite.ImageColor3 = if (isAcq or isCur or isNext or canPromo) then Color3.new(1, 1, 1) else Color3.fromRGB(195, 185, 175)
			heroSprite.ScaleType = Enum.ScaleType.Fit
			heroSprite.ZIndex = 79
			heroSprite.Parent = nodeBtn

			-- Carved Wood Nameplate Bar at Bottom of Node (IMG_4900)
			local namePlate = Instance.new("Frame")
			namePlate.Position = UDim2.fromOffset(3, 49)
			namePlate.Size = UDim2.new(1, -6, 0, 26)
			namePlate.BackgroundColor3 = Theme.COL_WOOD_BOT
			namePlate.ZIndex = 79
			namePlate.Parent = nodeBtn
			Theme.addCorner(namePlate, 6)
			Theme.addStroke(namePlate, Theme.COL_WOOD_DARK, 1.2)

			Theme.makeLabel(namePlate, cDef.name, UDim2.new(1, -4, 0, 14), UDim2.fromOffset(2, 1), Theme.COL_CREAM_TEXT, 9, Enum.TextXAlignment.Center, true).ZIndex = 80
			local tagTxt = if isCur then "ACTUELLE ✓" elseif isAcq then "ACQUIS" elseif canPromo then "ÉVOLUER !" else `Niv.{cDef.minLevel}`
			local tagCol = if isCur then Theme.COL_GOLD_LIGHT elseif canPromo then Theme.COL_GREEN_LIGHT else Color3.fromHex(cDef.colorHex):Lerp(Color3.new(1, 1, 1), 0.2)
			Theme.makeLabel(namePlate, tagTxt, UDim2.new(1, -4, 0, 11), UDim2.fromOffset(2, 14), tagCol, 8, Enum.TextXAlignment.Center, true).ZIndex = 80

			if not isAcq and not canPromo then
				local lockIcon = ArtIcons.build(nodeBtn, "Padlock", UDim2.fromOffset(14, 14), UDim2.new(1, -9, 0, 9), Theme.COL_GOLD_LIGHT, 80)
				lockIcon.ZIndex = 80
			end

			local cid = cDef.id
			nodeBtn.MouseButton1Click:Connect(function()
				selectedTreeClassId = cid
				rebuildClassTree()
			end)
		end

		-- 3. Populate Bottom Selected Inspector
		local selDef = GameConfig.getClassDef(selectedTreeClassId or curCls.id)
		local selIsCur = selDef.id == curCls.id
		local selIsAcq = acquiredSet[selDef.id] == true
		local selIsNext = selDef.parentId == curCls.id
		local selCanPromo = selIsNext and p.level >= selDef.minLevel and p.gold >= selDef.goldCost

		inspPortrait.Image = AssetIds.getHeroClassSprite(selDef.id, selDef.branch)
		inspTitle.Text = `[Palier {selDef.tier}/6] {selDef.name}  •  Niv.{selDef.minLevel}+ requis`
		inspTitle.TextColor3 = Color3.fromHex(selDef.colorHex):Lerp(Color3.new(1, 1, 1), 0.35)
		local dodgeTxt = if (selDef.dodgeBonus or 0) > 0 then ` • +{selDef.dodgeBonus}% Esquive` else ""
		inspDesc.Text = `{selDef.description}{dodgeTxt}\nATK x{selDef.atkMult} • PV x{selDef.hpMult} • DEF x{selDef.defMult} • Sorts x{selDef.skillDmgMult} • Vit x{selDef.atkSpeedMult}\nPassif ({selDef.passiveName}) : {selDef.passiveDesc}`

		local btnLabel = if selIsCur
			then "ACTUELLE ✓"
			elseif selIsAcq then "ACQUIS"
			elseif not selIsNext then `Branche T.{selDef.tier}`
			elseif p.level < selDef.minLevel then `Niv.{selDef.minLevel} requis`
			elseif p.gold < selDef.goldCost then `{Theme.formatNum(selDef.goldCost)} Or`
			else `PROMOUVOIR\n{Theme.formatNum(selDef.goldCost)} Or`

		-- Re-style inspector promote button safely via new child button or simple property updates:
		inspPromoteBtn.Text = btnLabel
		local pGrad = inspPromoteBtn:FindFirstChildOfClass("UIGradient")
		if pGrad then
			if selCanPromo then
				pGrad.Color = ColorSequence.new(Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK)
			else
				pGrad.Color = ColorSequence.new(Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT)
			end
		end
	end

	inspPromoteBtn.MouseButton1Click:Connect(function()
		if not latestState or not selectedTreeClassId then
			return
		end
		local p = latestState.profile
		local curCls = GameConfig.getClassDef(p.heroClass or "novice")
		local selDef = GameConfig.getClassDef(selectedTreeClassId)
		if selDef.parentId == curCls.id and p.level >= selDef.minLevel and p.gold >= selDef.goldCost then
			sendAction("PromoteClass", selDef.id)
			classBackdrop.Visible = false
		end
	end)

	local function update(state: Types.ClientStateSnapshot)
		latestState = state
		local p = state.profile

		local curCls = GameConfig.getClassDef(p.heroClass or "novice")
		local availPromos = GameConfig.getAvailablePromotions(curCls.id, p.level)
		heroTitleLbl.Text = `{curCls.name} • Niv.{p.level}`
		heroClassChipLbl.Text = curCls.name
		heroWeaponChipLbl.Text = if curCls.branch == "Archer" then "Arbalète / Arc" elseif curCls.branch == "Mage" then "Bâton / Orbe" else "Épée / Bouclier"
		heroRoleChipLbl.Text = `Branche {curCls.branch}`
		stageClassLbl.Text = `{curCls.name} (T.{curCls.tier}/6)`
		promoBtn.Text = if #availPromos > 0 then `PROMOUVOIR ({#availPromos})!` else `Aperçu Évolution`
		classTitle.Text = `ARBRE DES 33 CLASSES • ACTUEL : {curCls.name} (T.{curCls.tier}/6)`

		rebuildClassTree()

		heroStatsLbl.Text = table.concat({
			`Puissance : {Theme.formatNum(state.stats.power)}   •   {state.combat.difficultyLabel} ({p.act}-{p.stage})`,
			`ATK : {Theme.formatNum(state.stats.atk)}   •   PV Max : {Theme.formatNum(state.stats.maxHp)}   •   DEF : {Theme.formatNum(state.stats.def)}`,
			`Critique : {string.format("%.1f", state.stats.critPct)}% (×{string.format("%.2f", state.stats.critDmgMult)})   •   Combo : {string.format("%.1f", state.stats.comboPct)}%`,
			`Contre : {string.format("%.1f", state.stats.counterPct)}%   •   Esquive : {string.format("%.1f", state.stats.dodgePct)}%   •   Régén : {string.format("%.1f", state.stats.regenPct)}%/s`,
			`Dégâts Sorts : x{string.format("%.2f", state.stats.skillMult)}   •   Vitesse : x{string.format("%.2f", state.stats.atkSpeed)}`,
			`Passif Classe : {curCls.passiveName}  •  Or : x{string.format("%.2f", state.stats.goldMult)}`,
		}, "\n")
		heroSetLbl.Text = state.setBonus.tierLabel

		local mountDef = if p.equippedMountSkin then GameConfig.getMountSkinDef(p.equippedMountSkin) else nil
		local mountLabel = if mountDef then mountDef.name else "Aucune"
		local mountActive = if mountDef and mountDef.activeEffectDesc then ` ({mountDef.activeEffectDesc})` else ""
		local wingLabel = if p.equippedWingSkin then (GameConfig.getWingSkinDef(p.equippedWingSkin) :: Types.WingSkinDef).name else "Aucune"
		local auraLabel = if p.equippedHeroAura then (GameConfig.getHeroAuraDef(p.equippedHeroAura) :: Types.HeroAuraDef).name else "Aucune"
		local awSeals = if p.awakening then p.awakening.sealsBroken else 0
		local fTotals = AwakeningFeatherConfig.getFeatherBonuses(p.feathers)
		heroAwakenBtn.Text = if awSeals >= 6 then "   Éveil ★ (MAX)" else `   Éveil ({awSeals}/6)`
		heroFeathersBtn.Text = `   Plumes (Niv.{fTotals.totalLevels})`
		heroPassivesLbl.Text = `Monture : {mountLabel}{mountActive}\nAiles : {wingLabel} • Aura : {auraLabel}\nTués : {p.statsTracker.kills}  •  Forges : {p.statsTracker.forges}  •  Donjons : {p.statsTracker.dungeonClears}`

		-- Populate 4 Hero Cosmetic Showcase Slots
		for _, cs in cosSlots do
			cs.holder:ClearAllChildren()
			if cs.key == "Mount" then
				local def = if p.equippedMountSkin then GameConfig.getMountSkinDef(p.equippedMountSkin) else nil
				if def then
					AnimeRenderer.buildMountVisual(cs.holder, def, 50)
					cs.stroke.Color = GameConfig.RARITIES[def.rarity].color
				else
					Theme.makeLabel(cs.holder, "+", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_INK_MUTED, 14)
					cs.stroke.Color = Theme.COL_WOOD_STROKE
				end
			elseif cs.key == "Wing" then
				local def = if p.equippedWingSkin then GameConfig.getWingSkinDef(p.equippedWingSkin) else nil
				if def then
					AnimeRenderer.buildWingVisual(cs.holder, def, 50)
					cs.stroke.Color = GameConfig.RARITIES[def.rarity].color
				else
					Theme.makeLabel(cs.holder, "+", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_INK_MUTED, 14)
					cs.stroke.Color = Theme.COL_WOOD_STROKE
				end
			elseif cs.key == "Aura" then
				local def = if p.equippedHeroAura then GameConfig.getHeroAuraDef(p.equippedHeroAura) else nil
				if def then
					AnimeRenderer.buildHeroAuraVisual(cs.holder, def, 50)
					cs.stroke.Color = GameConfig.RARITIES[def.rarity].color
				else
					Theme.makeLabel(cs.holder, "+", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_INK_MUTED, 14)
					cs.stroke.Color = Theme.COL_WOOD_STROKE
				end
			else
				local def = if p.equippedPetSkin then GameConfig.getPetSkinDef(p.equippedPetSkin) else nil
				if def then
					AnimeRenderer.buildPetSkinPreview(cs.holder, def, 50)
					cs.stroke.Color = GameConfig.RARITIES[def.rarity].color
				else
					Theme.makeLabel(cs.holder, "+", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_INK_MUTED, 14)
					cs.stroke.Color = Theme.COL_WOOD_STROKE
				end
			end
		end

		local stepInfo = if p.lanternLevel >= GameConfig.MAX_LANTERN_LEVEL
			then "NIVEAU MAX"
			else `Palier {state.lanternStep}/{state.lanternStepsRequired} ({state.lanternStepForges}/{state.lanternForgesPerStep} forges • {Theme.formatNum(state.lanternGoldPerStep)} Or)`
		lanternRatesLbl.Text = `Forge Niv.{p.lanternLevel}/{GameConfig.MAX_LANTERN_LEVEL} — {stepInfo}\n` .. formatOddsLine(GameConfig.getLanternOdds(p.lanternLevel))

		local sigParts: { string } = {
			p.heroClass or "novice",
			p.equippedMountSkin or "none",
			p.equippedWingSkin or "none",
			p.equippedHeroAura or "none",
			p.equippedArtifact or "none",
			if p.wardrobe then `{p.wardrobe.bodyStyle}:{tostring(p.wardrobe.showHelmet)}:{tostring(p.wardrobe.showWings)}:{tostring(p.wardrobe.showMount)}:{tostring(p.wardrobe.showArtifact)}:{tostring(p.wardrobe.showAura)}:{p.wardrobe.weaponTransmog or ""}:{p.wardrobe.helmetTransmog or ""}` else "def",
		}
		for _, slot in GameConfig.SLOTS do
			local it = p.equipped[slot]
			table.insert(sigParts, if it then `{slot}:{it.rarity}` else `{slot}:n`)
		end
		local sig = table.concat(sigParts, "|")
		if sig ~= vpSig then
			vpSig = sig
			if vpHero then
				vpHero:Destroy()
			end
			vpHero = Stage2D.buildHeroGraphic(heroPortraitHolder, p.equipped, p.heroClass, p.equippedMountSkin, p.equippedWingSkin, p.equippedHeroAura, p.wardrobe, p.equippedArtifact)
		end

		rebuildPetsAndSkills(state)
		shopDungCtrl.update(state)

		-- Pass S1 (with Dark Veil + Padlock 2D Icon when Locked!)
		local maxPassXp = GameConfig.BATTLE_PASS_TIERS[#GameConfig.BATTLE_PASS_TIERS].xpRequired
		local curTier = 0
		for _, td in GameConfig.BATTLE_PASS_TIERS do
			if p.passXp >= td.xpRequired then
				curTier = td.tier
			end
		end
		passXpLbl.Text = `Pass Saison 1 • {Theme.formatNum(p.passXp)} XP {if p.passPremium then "(PREMIUM ✓)" else ""}`
		passBarFill.Size = UDim2.fromScale(math.clamp(p.passXp / math.max(1, maxPassXp), 0, 1), 1)
		passBarTxt.Text = `Palier {curTier}/{#GameConfig.BATTLE_PASS_TIERS}`
		unlockPassBtn.Visible = not p.passPremium
		local extraEarned = if p.passXp >= maxPassXp
			then math.min(GameConfig.PASS_EXTRA_MAX, math.floor((p.passXp - maxPassXp) / GameConfig.PASS_EXTRA_STEP_XP))
			else 0
		local extraClaimed = p.passExtraClaimed or 0
		local extraReady = math.max(0, extraEarned - extraClaimed)
		passExtraLbl.Text = `Récompenses supplémentaires ({extraClaimed}/{GameConfig.PASS_EXTRA_MAX})`
		passExtraBtn.Text = `Ouvrir Coffre ({extraReady})`
		for _, td in GameConfig.BATTLE_PASS_TIERS do
			local row = passRows[td.tier]
			local unlocked = p.passXp >= td.xpRequired
			local fKey = tostring(td.tier)
			local fClaimed = p.claimedFreePass[fKey] == true
			local pClaimed = p.claimedPremiumPass[fKey] == true
			row.freeLbl.Text = if fClaimed then "Réclamé ✓" else formatRewardShort(td.freeReward, td.freePetId)
			row.premLbl.Text = if pClaimed then "Réclamé ✓" else formatRewardShort(td.premiumReward, td.premiumPetId)
			row.freeLock.Visible = not unlocked and not fClaimed
			row.premLock.Visible = (not p.passPremium or not unlocked) and not pClaimed
		end

		-- Quests & Parallel Milestone Tracks
		local q = state.quest
		questsTopLbl.Text = `{q.totalClaimable} récompense(s) prête(s) • Empilées: {q.unclaimedMainCount} | Jalons: {q.unclaimedMilestoneCount}`
		claimAllQuestsBtn.Text = `TOUT RÉCLAMER ({q.totalClaimable})`
		mainQTitle.Text = `Quête Principale #{q.index} : {q.label}`
		mainQStackTag.Text = if q.stackUnlocked then `EMPILAGE AUTO ({q.unclaimedMainCount} en attente)` else `Tutoriel {q.index}/{GameConfig.QUEST_STACK_UNLOCK_INDEX - 1}`
		mainQFill.Size = UDim2.fromScale(math.clamp(q.current / math.max(1, q.target), 0, 1), 1)
		mainQBarTxt.Text = `{q.current}/{q.target}  •  {q.rewardText}`
		if #q.unclaimedMainPreview > 0 then
			local labels: { string } = {}
			for i, item in q.unclaimedMainPreview do
				if i <= 3 then
					table.insert(labels, `#{item.index} ({item.rewardText})`)
				end
			end
			local more = if #q.unclaimedMainPreview > 3 then ` +{q.unclaimedMainCount - 3} autres` else ""
			mainQStackSub.Text = `Prêtes à récolter : ` .. table.concat(labels, " • ") .. more
		else
			mainQStackSub.Text = "Astuce : dès la Quête #4, chaque quête finie s'empile en arrière-plan (+1/+1/+1) !"
		end

		for _, child in milestoneRowsHolder:GetChildren() do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end
		for _, m in q.milestones do
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, 72)
			row.BackgroundColor3 = Theme.COL_PARCHMENT_CARD
			row.ZIndex = 45
			row.Parent = milestoneRowsHolder
			Theme.addCorner(row, 10)
			Theme.addStroke(row, if m.readyCount > 0 then Theme.COL_GREEN_DARK else Theme.COL_WOOD_STROKE, if m.readyCount > 0 then 2.5 else 1.5)

			local readyTxt = if m.readyCount > 0 then ` [+{m.readyCount} PRÊT]` else ""
			Theme.makeLabel(row, `{m.title} • Palier {m.tier}{readyTxt}`, UDim2.new(0.68, 0, 0, 22), UDim2.fromOffset(12, 6), Theme.COL_INK_DARK, 14, Enum.TextXAlignment.Left, true).ZIndex = 46

			local mBg = Instance.new("Frame")
			mBg.Position = UDim2.fromOffset(12, 34)
			mBg.Size = UDim2.new(0.68, -16, 0, 16)
			mBg.BackgroundColor3 = Theme.COL_WOOD_DARK
			mBg.BorderSizePixel = 0
			mBg.ZIndex = 46
			mBg.Parent = row
			Theme.addCorner(mBg, 6)
			local mFill = Instance.new("Frame")
			mFill.Size = UDim2.fromScale(math.clamp(m.current / math.max(1, m.target), 0, 1), 1)
			mFill.BackgroundColor3 = if m.readyCount > 0 then Theme.COL_GREEN_LIGHT else Theme.COL_BLUE_LIGHT
			mFill.BorderSizePixel = 0
			mFill.ZIndex = 47
			mFill.Parent = mBg
			Theme.addCorner(mFill, 6)
			Theme.makeLabel(mBg, `{Theme.formatNum(m.current)}/{Theme.formatNum(m.target)}`, UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true).ZIndex = 48

			Theme.makeLabel(row, `Récompense : {m.rewardText}`, UDim2.new(0.68, 0, 0, 16), UDim2.fromOffset(12, 52), Theme.COL_INK_MUTED, 11, Enum.TextXAlignment.Left, false).ZIndex = 46

			local claimBtn = Theme.makeButton(
				row,
				if m.readyCount > 0 then `RÉCLAMER ({m.readyCount})` else "EN COURS",
				UDim2.fromOffset(146, 40),
				UDim2.new(1, -158, 0.5, -20),
				if m.readyCount > 0 then Theme.COL_GREEN_LIGHT else Theme.COL_WOOD_TOP,
				if m.readyCount > 0 then Theme.COL_GREEN_DARK else Theme.COL_WOOD_BOT,
				Theme.COL_WOOD_DARK,
				12
			)
			claimBtn.ZIndex = 46
			if m.readyCount > 0 then
				local trackId = m.id
				claimBtn.MouseButton1Click:Connect(function()
					sendAction("ClaimMilestone", trackId)
				end)
			end
		end

		-- Aggregated Gacha Pull Results popup
		if state.lastGachaPulls and #state.lastGachaPulls > 0 then
			lastGachaKind = state.lastGachaPulls[1].kind
			lastGachaCount = #state.lastGachaPulls
			gachaTitle.Text = `RÉSULTATS D'INVOCATION (x{lastGachaCount}) !`
			gachaReBtn.Text = `RÉ-INVOQUER x{lastGachaCount}`
			gachaReBtn.Visible = (lastGachaCount == 1 or lastGachaCount == 10 or lastGachaCount == 35 or lastGachaCount == 100)

			local groupedMap: { [string]: { sample: Types.GachaPullResult, count: number, anyNew: boolean, order: number } } = {}
			local groupedList: { { sample: Types.GachaPullResult, count: number, anyNew: boolean, order: number } } = {}
			for _, res in state.lastGachaPulls do
				local key = `{res.kind}:{res.id}`
				local existing = groupedMap[key]
				if existing then
					existing.count += 1
					if res.isNew then
						existing.anyNew = true
					end
				else
					local ord = GameConfig.RARITIES[res.rarity].order
					local entry = { sample = res, count = 1, anyNew = res.isNew, order = ord }
					groupedMap[key] = entry
					table.insert(groupedList, entry)
				end
			end
			table.sort(groupedList, function(a, b)
				if a.order ~= b.order then
					return a.order > b.order
				end
				return a.count > b.count
			end)

			for _, c in gachaGridFrame:GetChildren() do
				if not c:IsA("UIGridLayout") then
					c:Destroy()
				end
			end
			for _, g in groupedList do
				local res = g.sample
				local rInfo = GameConfig.RARITIES[res.rarity]
				local tile = Instance.new("Frame")
				tile.ZIndex = 73
				tile.Parent = gachaGridFrame
				Theme.styleRarityTile(tile, rInfo.color, 9, true)

				if res.kind == "Pet" then
					local pDef = GameConfig.getPetDef(res.id)
					if pDef then
						local pHolder = Instance.new("Frame")
						pHolder.AnchorPoint = Vector2.new(0.5, 0.5)
						pHolder.Position = UDim2.fromOffset(59, 26)
						pHolder.Size = UDim2.fromOffset(44, 44)
						pHolder.BackgroundTransparency = 1
						pHolder.ZIndex = 75
						pHolder.Parent = tile
						AnimeRenderer.buildAnimePet(pHolder, pDef, nil, 75)
					end
				else
					local skDef = GameConfig.getSkillDef(res.id)
					local iconKind = if skDef then skDef.kind else "Slash"
					ArtIcons.build(tile, iconKind, UDim2.fromOffset(38, 38), UDim2.fromOffset(59, 26), Color3.fromHex(res.colorHex), 75)
				end

				if g.count > 1 then
					Theme.makePillBadge(tile, `x{g.count}`, Theme.COL_WOOD_DARK, UDim2.new(1, -38, 0, 4), UDim2.fromOffset(34, 18))
				end
				local nameL = Theme.makeLabel(tile, res.name, UDim2.new(1, -8, 0, 26), UDim2.fromOffset(4, 48), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, true)
				nameL.ZIndex = 75
				Theme.addTextOutline(nameL, Theme.COL_WOOD_DARK, 1.5)
				if g.anyNew then
					local nl = Theme.makeLabel(tile, "NOUVEAU !", UDim2.new(1, 0, 0, 14), UDim2.fromOffset(0, 76), Theme.COL_GOLD_LIGHT, 10, Enum.TextXAlignment.Center, true)
					nl.ZIndex = 75
					Theme.addTextOutline(nl, Theme.COL_WOOD_DARK, 1.5)
				end
			end
			gachaOverlay.Visible = true
		end

		if ratesBackdrop.Visible then
			renderRatesList()
		end
	end

	closeSubOverlays = function()
		classBackdrop.Visible = false
		ratesBackdrop.Visible = false
		presetPickerOverlay.Visible = false
		gachaOverlay.Visible = false
		afkBackdrop.Visible = false
	end

	ModalManager.register("ModalsUI", function()
		closeSubOverlays()
		backdrop.Visible = false
	end)

	return {
		openTab = openTab,
		openShopSubTab = openShopSubTab,
		openRates = function(kind: "Pet" | "Skill")
			closeSubOverlays()
			ModalManager.openExclusive("ModalsUI")
			openRatesOverlay(kind)
		end,
		closeAll = function()
			closeSubOverlays()
			backdrop.Visible = false
			ModalManager.notifyClosed("ModalsUI")
		end,
		showOffline = function(seconds: number, gold: number, charges: number)
			local mins = math.max(1, math.floor(seconds / 60))
			afkDesc.Text = `Absent pendant {mins} min.\nButin récolté :\n+{Theme.formatNum(gold)} Or  •  +{charges} Charges`
			afkBackdrop.Visible = true
		end,
		update = update,
	}
end

return ModalsUI
