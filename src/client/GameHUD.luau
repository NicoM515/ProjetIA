--!strict
-- Faithful Legend of Mushroom Main HUD (IMG_4880 / IMG_4883 / IMG_4930 / IMG_4933):
-- Centered responsive 9:16 LoM Column (`LoMShell`), Zero Topbar/Lamp/Nav Overlap,
-- Crisp 1:1 Square 10 Gear Slots + 4 Special Slots, Quest Card, Pedestal Lamp, News Ticker & 6-Tab NavBar

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local AnimeRenderer = require(script.Parent.AnimeRenderer)
local ArenaRaidUI = require(script.Parent.ArenaRaidUI)
local ArtIcons = require(script.Parent.ArtIcons)
local AudioFeedback = require(script.Parent.AudioFeedback)
local AwakeningFeathersUI = require(script.Parent.AwakeningFeathersUI)
local ClanUI = require(script.Parent.ClanUI)
local ClawMachineUI = require(script.Parent.ClawMachineUI)
local LanternModalsUI = require(script.Parent.LanternModalsUI)
local LeftDrawerUI = require(script.Parent.LeftDrawerUI)
local LuckyEventUI = require(script.Parent.LuckyEventUI)
local ManorUI = require(script.Parent.ManorUI)
local ModalManager = require(script.Parent.ModalManager)
local ModalsUI = require(script.Parent.ModalsUI)
local RelicsUI = require(script.Parent.RelicsUI)
local Stage2D = require(script.Parent.Stage2D)
local Theme = require(script.Parent.Theme)
local WardrobeArtifactUI = require(script.Parent.WardrobeArtifactUI)
local VoyageUI = require(script.Parent.VoyageUI)
local WorldBossUI = require(script.Parent.WorldBossUI)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local ArenaRaidConfig = require(Shared:WaitForChild("ArenaRaidConfig") :: ModuleScript)
local AssetIds = require(Shared:WaitForChild("AssetIds") :: ModuleScript)
local GameConfig = require(Shared:WaitForChild("GameConfig") :: ModuleScript)
local LuckyEventConfig = require(Shared:WaitForChild("LuckyEventConfig") :: ModuleScript)
local ManorConfig = require(Shared:WaitForChild("ManorConfig") :: ModuleScript)
local MonetizationConfig = require(Shared:WaitForChild("MonetizationConfig") :: ModuleScript)
local RelicConfig = require(Shared:WaitForChild("RelicConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)

local GameHUD = {}

export type HUDController = {
	applyFullState: (state: Types.ClientStateSnapshot, toast: string?) -> (),
	applyCombatTick: (combat: Types.CombatSnapshot) -> (),
	showToast: (text: string) -> (),
	openTab: (tab: ModalsUI.ModalTab) -> (),
	pushChatMessage: (channel: string, sender: string, text: string) -> (),
	stage: Stage2D.StageController,
}

local TOP_8_SLOTS: { Types.GearSlot } = {
	"Weapon",
	"Helmet",
	"Armor",
	"Boots",
	"Shield",
	"Gloves",
	"Ring",
	"Amulet",
}

local BOTTOM_2_SLOTS: { Types.GearSlot } = {
	"Belt",
	"Cloak",
}

function GameHUD.mount(sendAction: (action: string, arg1: any?, arg2: any?) -> ()): HUDController
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui") :: PlayerGui

	local old = playerGui:FindFirstChild("PixelForgeHUD")
	if old then
		old:Destroy()
	end

	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false)
	end)

	local gui = Instance.new("ScreenGui")
	gui.Name = "PixelForgeHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui

	local stage2d = Stage2D.mount(gui, sendAction)
	local awakenUI = AwakeningFeathersUI.mount(gui, sendAction)
	local worldBossUI = WorldBossUI.mount(gui, sendAction)
	local modals = ModalsUI.mount(gui, sendAction, {
		openAwakening = function()
			awakenUI.open("Awakening")
		end,
		openFeathers = function()
			awakenUI.open("Feathers")
		end,
		openWorldBoss = function()
			worldBossUI.open()
		end,
	})
	local lanternModals = LanternModalsUI.mount(gui, sendAction)
	local manorUI = ManorUI.mount(gui, sendAction)
	local relicsUI = RelicsUI.mount(gui, sendAction)
	local arenaRaidUI = ArenaRaidUI.mount(gui, sendAction)
	local clanUI = ClanUI.mount(gui, sendAction, function()
		arenaRaidUI.open("Sanctuary")
	end)
	local clawUI = ClawMachineUI.mount(gui, sendAction, function(kind)
		modals.openRates(kind)
	end)
	local voyageUI = VoyageUI.mount(gui, sendAction)
	local luckyUI = LuckyEventUI.mount(gui, sendAction)
	local wardrobeArt = WardrobeArtifactUI.mount(gui, sendAction, function()
		modals.openShopSubTab("Skins")
	end)

	-- Centered Responsive LoM Console Column (never collides with Roblox top-left controls on desktop)
	local loMShell = Instance.new("Frame")
	loMShell.Name = "LoMShell"
	loMShell.AnchorPoint = Vector2.new(0.5, 0)
	loMShell.Position = UDim2.fromScale(0.5, 0)
	loMShell.Size = UDim2.fromScale(0.76, 1)
	loMShell.BackgroundTransparency = 1
	loMShell.ZIndex = 10
	loMShell.Parent = gui
	local shellSizeConstraint = Instance.new("UISizeConstraint")
	shellSizeConstraint.MinSize = Vector2.new(380, 0)
	shellSizeConstraint.MaxSize = Vector2.new(960, 2000)
	shellSizeConstraint.Parent = loMShell

	-- Centered Lower Console Container (tight LoM proportions matched to IMG_4883)
	local lowerConsole = Instance.new("Frame")
	lowerConsole.Name = "LowerConsole"
	lowerConsole.AnchorPoint = Vector2.new(0.5, 0)
	lowerConsole.Position = UDim2.fromScale(0.5, 0)
	lowerConsole.Size = UDim2.new(0, 474, 1, 0)
	lowerConsole.BackgroundTransparency = 1
	lowerConsole.ZIndex = 12
	lowerConsole.Parent = loMShell

	-- === ZONE 1: TOP HEADER (Avatar + Dark Info Pill + Currencies + Stage Dots) ===
	local topBar = Instance.new("Frame")
	topBar.Name = "TopHeader"
	topBar.Position = UDim2.fromOffset(6, 8)
	topBar.Size = UDim2.new(1, -12, 0, 108)
	topBar.BackgroundTransparency = 1
	topBar.ZIndex = 11
	topBar.Parent = loMShell

	-- Row 1: Square Avatar + Espresso Pill (Name | PWR + HP + thin XP line)
	local avatarBox = Instance.new("Frame")
	avatarBox.Position = UDim2.fromOffset(0, 0)
	avatarBox.Size = UDim2.fromOffset(44, 44)
	avatarBox.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
	avatarBox.ZIndex = 12
	avatarBox.Parent = topBar
	Theme.addCorner(avatarBox, 8)
	Theme.addStroke(avatarBox, Theme.COL_GOLD_MAIN, 2)

	local heroAvatarImg = Instance.new("ImageLabel")
	heroAvatarImg.Size = UDim2.fromScale(0.92, 0.92)
	heroAvatarImg.Position = UDim2.fromScale(0.04, 0.04)
	heroAvatarImg.BackgroundTransparency = 1
	heroAvatarImg.Image = AssetIds.HERO
	heroAvatarImg.ScaleType = Enum.ScaleType.Fit
	heroAvatarImg.ZIndex = 13
	heroAvatarImg.Parent = avatarBox

	local lvBadge = Theme.makeLabel(avatarBox, "Niv.1", UDim2.fromOffset(42, 14), UDim2.new(0.5, -21, 1, -8), Theme.COL_CREAM_TEXT, 9, Enum.TextXAlignment.Center, true)
	lvBadge.BackgroundColor3 = Theme.COL_WOOD_DARK
	lvBadge.BackgroundTransparency = 0.08
	lvBadge.ZIndex = 14
	Theme.addCorner(lvBadge, 5)
	Theme.addStroke(lvBadge, Theme.COL_GOLD_DARK, 1.2)
	Theme.addTextOutline(lvBadge, Theme.COL_WOOD_DARK, 1.2)

	local heroInfoPill = Instance.new("Frame")
	heroInfoPill.Position = UDim2.fromOffset(50, 0)
	heroInfoPill.Size = UDim2.new(1, -50, 0, 44)
	heroInfoPill.BackgroundColor3 = Color3.fromHex("#2B180F")
	heroInfoPill.BackgroundTransparency = 0.22
	heroInfoPill.ZIndex = 12
	heroInfoPill.Parent = topBar
	Theme.addCorner(heroInfoPill, 8)
	Theme.addStroke(heroInfoPill, Color3.fromHex("#8C6239"), 1.6)

	local pwrLbl = Theme.makeLabel(heroInfoPill, "Champi Novice  |  ⚔ 0", UDim2.new(1, -56, 0, 18), UDim2.fromOffset(8, 2), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Left, true)
	pwrLbl.ZIndex = 13
	Theme.addTextOutline(pwrLbl, Theme.COL_WOOD_DARK, 1.4)

	local sfxQuickBtn = Theme.makeButton(heroInfoPill, "SFX", UDim2.fromOffset(40, 16), UDim2.new(1, -46, 0, 3), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 9)
	sfxQuickBtn.ZIndex = 14

	local heroHpBg = Instance.new("Frame")
	heroHpBg.Position = UDim2.fromOffset(8, 22)
	heroHpBg.Size = UDim2.new(1, -16, 0, 12)
	heroHpBg.BackgroundColor3 = Theme.COL_WOOD_DARK
	heroHpBg.BorderSizePixel = 0
	heroHpBg.ZIndex = 13
	heroHpBg.Parent = heroInfoPill
	Theme.addCorner(heroHpBg, 99)
	local heroHpFill = Instance.new("Frame")
	heroHpFill.Size = UDim2.fromScale(1, 1)
	heroHpFill.BackgroundColor3 = Theme.COL_GREEN_LIGHT
	heroHpFill.BorderSizePixel = 0
	heroHpFill.ZIndex = 14
	heroHpFill.Parent = heroHpBg
	Theme.addCorner(heroHpFill, 99)
	Theme.addGradient(heroHpFill, Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, 90)
	local heroHpTxt = Theme.makeLabel(heroHpBg, "PV 120/120", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 9, Enum.TextXAlignment.Center, true)
	heroHpTxt.ZIndex = 15
	Theme.addTextOutline(heroHpTxt, Theme.COL_WOOD_DARK, 1.2)

	-- Sleek thin XP progress strip under HP inside the hero pill
	local heroXpBg = Instance.new("Frame")
	heroXpBg.Position = UDim2.fromOffset(8, 37)
	heroXpBg.Size = UDim2.new(1, -16, 0, 4)
	heroXpBg.BackgroundColor3 = Color3.fromHex("#191224")
	heroXpBg.BorderSizePixel = 0
	heroXpBg.ZIndex = 13
	heroXpBg.Parent = heroInfoPill
	Theme.addCorner(heroXpBg, 99)
	local heroXpFill = Instance.new("Frame")
	heroXpFill.Size = UDim2.fromScale(0, 1)
	heroXpFill.BackgroundColor3 = Theme.COL_CYAN_LIGHT
	heroXpFill.BorderSizePixel = 0
	heroXpFill.ZIndex = 14
	heroXpFill.Parent = heroXpBg
	Theme.addCorner(heroXpFill, 99)

	-- Row 2: 3 Horizontal Currency Pills (Or, Tickets, Gemmes +)
	local currencyRow = Instance.new("Frame")
	currencyRow.Position = UDim2.fromOffset(0, 49)
	currencyRow.Size = UDim2.new(1, 0, 0, 24)
	currencyRow.BackgroundTransparency = 1
	currencyRow.ZIndex = 12
	currencyRow.Parent = topBar

	local curLayout = Instance.new("UIListLayout")
	curLayout.FillDirection = Enum.FillDirection.Horizontal
	curLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	curLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	curLayout.Padding = UDim.new(0, 6)
	curLayout.Parent = currencyRow

	local function makeCurrencyPill(iconKind: string, accent: Color3, showPlus: boolean?): (TextLabel, TextButton?)
		local pill = Instance.new("Frame")
		pill.Size = UDim2.fromScale(0.324, 1)
		pill.BackgroundColor3 = Color3.fromHex("#2A170E")
		pill.BackgroundTransparency = 0.24
		pill.ZIndex = 13
		pill.Parent = currencyRow
		Theme.addCorner(pill, 99)
		Theme.addStroke(pill, Color3.fromHex("#8F673D"), 1.5)
		ArtIcons.build(pill, iconKind, UDim2.fromOffset(20, 20), UDim2.fromOffset(13, 12), accent, 14)
		local lbl = Theme.makeLabel(pill, "0", UDim2.new(1, if showPlus then -48 else -28, 1, 0), UDim2.fromOffset(25, 0), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, true)
		lbl.ZIndex = 14
		Theme.addTextOutline(lbl, Theme.COL_WOOD_DARK, 1.3)
		local pBtn: TextButton? = nil
		if showPlus then
			local b = Theme.makeButton(pill, "+", UDim2.fromOffset(20, 20), UDim2.new(1, -22, 0.5, -10), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 13)
			b.ZIndex = 15
			Theme.addCorner(b, 99)
			pBtn = b
		end
		return lbl, pBtn
	end

	local goldLbl = makeCurrencyPill("GoldCoin", Theme.COL_GOLD_MAIN, false)
	local ticketsLbl = makeCurrencyPill("PetTicket", Color3.fromHex("#48C774"), false)
	local gemsLbl, plusGemsBtn = makeCurrencyPill("Diamond", Theme.COL_CYAN_LIGHT, true)
	if plusGemsBtn then
		plusGemsBtn.MouseButton1Click:Connect(function()
			modals.openShopSubTab("Offers")
		end)
	end

	-- Row 3: Transparent Stage Header & 5-Dot Wave Bar over Sky
	local stageStrip = Instance.new("Frame")
	stageStrip.Position = UDim2.fromOffset(0, 77)
	stageStrip.Size = UDim2.new(1, 0, 0, 32)
	stageStrip.BackgroundTransparency = 1
	stageStrip.ZIndex = 12
	stageStrip.Parent = topBar

	local ownedSpeed2x = false
	local showToast: (text: string) -> ()
	local openSpeedPassModal: () -> ()
	local updateSpeedPassModal: () -> ()

	local speedPassBtn = Instance.new("TextButton")
	speedPassBtn.Name = "SpeedPassBtn"
	speedPassBtn.AnchorPoint = Vector2.new(0.5, 0.5)
	speedPassBtn.Position = UDim2.fromScale(0.24, 0.5)
	speedPassBtn.Size = UDim2.fromOffset(30, 30)
	speedPassBtn.BackgroundTransparency = 1
	speedPassBtn.Text = ""
	speedPassBtn.AutoButtonColor = false
	speedPassBtn.ZIndex = 14
	speedPassBtn.Parent = stageStrip

	local speedIconImg = Instance.new("ImageLabel")
	speedIconImg.Size = UDim2.fromScale(1, 1)
	speedIconImg.BackgroundTransparency = 1
	speedIconImg.Image = AssetIds.SHOP_UI.SpeedMedallion
	speedIconImg.ScaleType = Enum.ScaleType.Fit
	speedIconImg.ZIndex = 14
	speedIconImg.Parent = speedPassBtn

	local speedBadgeBg = Instance.new("Frame")
	speedBadgeBg.Position = UDim2.new(1, -18, 1, -11)
	speedBadgeBg.Size = UDim2.fromOffset(22, 12)
	speedBadgeBg.BackgroundColor3 = Color3.fromHex("#3B2114")
	speedBadgeBg.BorderSizePixel = 0
	speedBadgeBg.ZIndex = 15
	speedBadgeBg.Parent = speedPassBtn
	Theme.addCorner(speedBadgeBg, 99)
	Theme.addStroke(speedBadgeBg, Theme.COL_GOLD_MAIN, 1.1)

	local speedBadgeLbl = Theme.makeLabel(speedBadgeBg, "x1", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 8, Enum.TextXAlignment.Center, true)
	speedBadgeLbl.ZIndex = 16
	Theme.addTextOutline(speedBadgeLbl, Theme.COL_WOOD_DARK, 1.1)

	speedPassBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		if ownedSpeed2x then
			showToast("Vitesse x2 active — passe permanent équipé !")
		else
			openSpeedPassModal()
		end
	end)

	local actLbl = Theme.makeLabel(stageStrip, "Normal • Acte 1 - 1 — Prairies d'Émeraude", UDim2.new(1, -96, 0, 17), UDim2.fromOffset(56, 0), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Center, true)
	actLbl.ZIndex = 13
	Theme.addTextOutline(actLbl, Theme.COL_WOOD_DARK, 2)

	local dotsRow = Instance.new("Frame")
	dotsRow.AnchorPoint = Vector2.new(0.5, 0)
	dotsRow.Position = UDim2.new(0.5, 0, 0, 19)
	dotsRow.Size = UDim2.fromOffset(180, 16)
	dotsRow.BackgroundTransparency = 1
	dotsRow.ZIndex = 13
	dotsRow.Parent = stageStrip

	local dotsLine = Instance.new("Frame")
	dotsLine.AnchorPoint = Vector2.new(0.5, 0.5)
	dotsLine.Position = UDim2.fromScale(0.5, 0.5)
	dotsLine.Size = UDim2.new(0.80, 0, 0, 3)
	dotsLine.BackgroundColor3 = Theme.COL_WOOD_DARK
	dotsLine.BorderSizePixel = 0
	dotsLine.ZIndex = 13
	dotsLine.Parent = dotsRow

	local waveDots: { Frame } = {}
	for i = 1, 4 do
		local d = Instance.new("Frame")
		d.AnchorPoint = Vector2.new(0.5, 0.5)
		d.Position = UDim2.fromScale((i - 0.5) / 5, 0.5)
		d.Size = UDim2.fromOffset(9, 9)
		d.BackgroundColor3 = Theme.COL_PARCHMENT_CARD
		d.BorderSizePixel = 0
		d.ZIndex = 14
		d.Parent = dotsRow
		Theme.addCorner(d, 99)
		Theme.addStroke(d, Theme.COL_WOOD_DARK, 1.4)
		table.insert(waveDots, d)
	end
	local bossSkullDot = Instance.new("ImageLabel")
	bossSkullDot.Name = "BossSkullDot"
	bossSkullDot.AnchorPoint = Vector2.new(0.5, 0.5)
	bossSkullDot.Position = UDim2.fromScale(4.5 / 5, 0.5)
	bossSkullDot.Size = UDim2.fromOffset(19, 19)
	bossSkullDot.BackgroundTransparency = 1
	bossSkullDot.Image = AssetIds.LOM_UI.BossSkull
	bossSkullDot.ScaleType = Enum.ScaleType.Fit
	bossSkullDot.ZIndex = 15
	bossSkullDot.Parent = dotsRow

	local challengeBossBtn = Theme.makeButton(stageStrip, "DÉFIER BOSS", UDim2.fromOffset(112, 22), UDim2.new(0.5, -56, 0, 16), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 10)
	challengeBossBtn.Visible = false
	challengeBossBtn.ZIndex = 15
	challengeBossBtn.MouseButton1Click:Connect(function()
		sendAction("ChallengeBoss")
	end)

	local exitDungeonBtn = Theme.makeButton(stageStrip, "QUITTER DONJON", UDim2.fromOffset(120, 22), UDim2.new(0.5, -60, 0, 16), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 10)
	exitDungeonBtn.Visible = false
	exitDungeonBtn.ZIndex = 15
	exitDungeonBtn.MouseButton1Click:Connect(function()
		sendAction("ChallengeExit")
	end)

	local bossTimerLbl = Theme.makeLabel(stageStrip, "", UDim2.fromOffset(64, 16), UDim2.new(1, -66, 0, 17), Theme.COL_GOLD_LIGHT, 11, Enum.TextXAlignment.Right, true)
	bossTimerLbl.ZIndex = 15
	Theme.addTextOutline(bossTimerLbl, Theme.COL_WOOD_DARK, 1.5)

	-- === ZONE 2: COLLAPSIBLE LEFT WOOD DRAWER (IMG_4884) ===
	local leftDrawerUI = LeftDrawerUI.mount(loMShell, gui, sendAction, {
		openWardrobe = wardrobeArt.openWardrobe,
		openArtifact = wardrobeArt.openArtifact,
		openQuests = function()
			modals.openTab("Quests")
		end,
		openShop = function()
			modals.openTab("Shop")
		end,
	})

	-- Floating Top-Left Clan / Guilde Shortcut Button
	local clanShortcut = Instance.new("TextButton")
	clanShortcut.Name = "ClanShortcutBtn"
	clanShortcut.Position = UDim2.new(0, 10, 0.132, 0)
	clanShortcut.Size = UDim2.fromOffset(56, 58)
	clanShortcut.BackgroundTransparency = 1
	clanShortcut.Text = ""
	clanShortcut.ZIndex = 18
	clanShortcut.Parent = loMShell

	local clanIcon = Instance.new("ImageLabel")
	clanIcon.AnchorPoint = Vector2.new(0.5, 0)
	clanIcon.Position = UDim2.fromScale(0.5, 0)
	clanIcon.Size = UDim2.fromOffset(48, 48)
	clanIcon.BackgroundTransparency = 1
	clanIcon.Image = AssetIds.CLAN.BtnIcon
	clanIcon.ScaleType = Enum.ScaleType.Fit
	clanIcon.ZIndex = 19
	clanIcon.Parent = clanShortcut

	local clanLbl = Theme.makeLabel(clanShortcut, "Clan", UDim2.new(1, 4, 0, 14), UDim2.new(0, -2, 1, -14), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
	clanLbl.ZIndex = 20
	Theme.addTextOutline(clanLbl, Theme.COL_WOOD_DARK, 1.6)

	local clanDot = Instance.new("Frame")
	clanDot.Size = UDim2.fromOffset(12, 12)
	clanDot.Position = UDim2.new(1, -12, 0, 0)
	clanDot.BackgroundColor3 = Theme.COL_RED_LIGHT
	clanDot.BorderSizePixel = 0
	clanDot.Visible = false
	clanDot.ZIndex = 21
	clanDot.Parent = clanShortcut
	Theme.addCorner(clanDot, 99)
	Theme.addStroke(clanDot, Theme.COL_CREAM_TEXT, 1.5)

	clanShortcut.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		clanUI.open("Map")
	end)

	-- Floating Left-Rail Mushroom Claw Machine Shortcut Button (IMG_4940)
	local clawShortcut = Instance.new("TextButton")
	clawShortcut.Name = "ClawShortcutBtn"
	clawShortcut.Position = UDim2.new(0, 10, 0.218, 0)
	clawShortcut.Size = UDim2.fromOffset(56, 58)
	clawShortcut.BackgroundTransparency = 1
	clawShortcut.Text = ""
	clawShortcut.ZIndex = 18
	clawShortcut.Parent = loMShell

	local clawIcon = Instance.new("ImageLabel")
	clawIcon.AnchorPoint = Vector2.new(0.5, 0)
	clawIcon.Position = UDim2.fromScale(0.5, 0)
	clawIcon.Size = UDim2.fromOffset(48, 48)
	clawIcon.BackgroundTransparency = 1
	clawIcon.Image = AssetIds.CLAW_MACHINE.BtnIcon
	clawIcon.ScaleType = Enum.ScaleType.Fit
	clawIcon.ZIndex = 19
	clawIcon.Parent = clawShortcut

	local clawLbl = Theme.makeLabel(clawShortcut, "Pince", UDim2.new(1, 4, 0, 14), UDim2.new(0, -2, 1, -14), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
	clawLbl.ZIndex = 20
	Theme.addTextOutline(clawLbl, Theme.COL_WOOD_DARK, 1.6)

	local clawDot = Instance.new("Frame")
	clawDot.Size = UDim2.fromOffset(12, 12)
	clawDot.Position = UDim2.new(1, -12, 0, 0)
	clawDot.BackgroundColor3 = Theme.COL_RED_LIGHT
	clawDot.BorderSizePixel = 0
	clawDot.Visible = false
	clawDot.ZIndex = 21
	clawDot.Parent = clawShortcut
	Theme.addCorner(clawDot, 99)
	Theme.addStroke(clawDot, Theme.COL_CREAM_TEXT, 1.5)

	clawShortcut.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		clawUI.open("Skill")
	end)

	-- Floating Left-Rail Voyage Lointain Event Shortcut (IMG_4892)
	local voyageShortcut = Instance.new("TextButton")
	voyageShortcut.Name = "VoyageShortcutBtn"
	voyageShortcut.Position = UDim2.new(0, 10, 0.304, 0)
	voyageShortcut.Size = UDim2.fromOffset(56, 58)
	voyageShortcut.BackgroundTransparency = 1
	voyageShortcut.Text = ""
	voyageShortcut.ZIndex = 18
	voyageShortcut.Parent = loMShell

	local voyageIcon = Instance.new("ImageLabel")
	voyageIcon.AnchorPoint = Vector2.new(0.5, 0)
	voyageIcon.Position = UDim2.fromScale(0.5, 0)
	voyageIcon.Size = UDim2.fromOffset(46, 46)
	voyageIcon.BackgroundTransparency = 1
	voyageIcon.Image = AssetIds.VOYAGE.CompassIcon
	voyageIcon.ScaleType = Enum.ScaleType.Fit
	voyageIcon.ZIndex = 19
	voyageIcon.Parent = voyageShortcut

	local voyageLbl = Theme.makeLabel(voyageShortcut, "Voyage", UDim2.new(1, 4, 0, 14), UDim2.new(0, -2, 1, -14), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
	voyageLbl.ZIndex = 20
	Theme.addTextOutline(voyageLbl, Theme.COL_WOOD_DARK, 1.6)

	local voyageDot = Instance.new("Frame")
	voyageDot.Size = UDim2.fromOffset(12, 12)
	voyageDot.Position = UDim2.new(1, -12, 0, 0)
	voyageDot.BackgroundColor3 = Theme.COL_RED_LIGHT
	voyageDot.BorderSizePixel = 0
	voyageDot.Visible = true
	voyageDot.ZIndex = 21
	voyageDot.Parent = voyageShortcut
	Theme.addCorner(voyageDot, 99)
	Theme.addStroke(voyageDot, Theme.COL_CREAM_TEXT, 1.5)

	voyageShortcut.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		voyageUI.open()
	end)

	-- Floating Left-Rail Lucky Machine / Celebration Quests Shortcut (IMG_4885 / IMG_4890)
	-- Moved to Right Rail below Arène so DrawerToggleBtn stays unobstructed on the left edge
	local luckyShortcut = Instance.new("TextButton")
	luckyShortcut.Name = "LuckyShortcutBtn"
	luckyShortcut.AnchorPoint = Vector2.new(1, 0)
	luckyShortcut.Position = UDim2.new(1, -10, 0.378, 0)
	luckyShortcut.Size = UDim2.fromOffset(56, 58)
	luckyShortcut.BackgroundTransparency = 1
	luckyShortcut.Text = ""
	luckyShortcut.ZIndex = 18
	luckyShortcut.Parent = loMShell

	local luckyIcon = Instance.new("ImageLabel")
	luckyIcon.AnchorPoint = Vector2.new(0.5, 0)
	luckyIcon.Position = UDim2.fromScale(0.5, 0)
	luckyIcon.Size = UDim2.fromOffset(46, 46)
	luckyIcon.BackgroundTransparency = 1
	luckyIcon.Image = AssetIds.LUCKY_EVENT.Emblem
	luckyIcon.ScaleType = Enum.ScaleType.Fit
	luckyIcon.ZIndex = 19
	luckyIcon.Parent = luckyShortcut

	local luckyLbl = Theme.makeLabel(luckyShortcut, "Chance", UDim2.new(1, 4, 0, 14), UDim2.new(0, -2, 1, -14), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
	luckyLbl.ZIndex = 20
	Theme.addTextOutline(luckyLbl, Theme.COL_WOOD_DARK, 1.6)

	local luckyDot = Instance.new("Frame")
	luckyDot.Size = UDim2.fromOffset(12, 12)
	luckyDot.Position = UDim2.new(1, -12, 0, 0)
	luckyDot.BackgroundColor3 = Theme.COL_RED_LIGHT
	luckyDot.BorderSizePixel = 0
	luckyDot.Visible = true
	luckyDot.ZIndex = 21
	luckyDot.Parent = luckyShortcut
	Theme.addCorner(luckyDot, 99)
	Theme.addStroke(luckyDot, Theme.COL_CREAM_TEXT, 1.5)

	luckyShortcut.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		luckyUI.open("Machine")
	end)

	-- Floating Right-Rail Manor Shortcut Button (IMG_4880 / IMG_4912)
	local manorShortcut = Instance.new("TextButton")
	manorShortcut.Name = "ManorShortcutBtn"
	manorShortcut.AnchorPoint = Vector2.new(1, 0)
	manorShortcut.Position = UDim2.new(1, -10, 0.132, 0)
	manorShortcut.Size = UDim2.fromOffset(56, 62)
	manorShortcut.BackgroundTransparency = 1
	manorShortcut.Text = ""
	manorShortcut.ZIndex = 18
	manorShortcut.Parent = loMShell

	local manorIcon = Instance.new("ImageLabel")
	manorIcon.AnchorPoint = Vector2.new(0.5, 0)
	manorIcon.Position = UDim2.fromScale(0.5, 0)
	manorIcon.Size = UDim2.fromOffset(48, 48)
	manorIcon.BackgroundTransparency = 1
	manorIcon.Image = AssetIds.MANOR.BtnIcon
	manorIcon.ScaleType = Enum.ScaleType.Fit
	manorIcon.ZIndex = 19
	manorIcon.Parent = manorShortcut

	local manorLbl = Theme.makeLabel(manorShortcut, "Manoir", UDim2.new(1, 4, 0, 14), UDim2.new(0, -2, 1, -14), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
	manorLbl.ZIndex = 20
	Theme.addTextOutline(manorLbl, Theme.COL_WOOD_DARK, 1.6)

	local manorDot = Instance.new("Frame")
	manorDot.Size = UDim2.fromOffset(12, 12)
	manorDot.Position = UDim2.new(1, -12, 0, 0)
	manorDot.BackgroundColor3 = Theme.COL_RED_LIGHT
	manorDot.BorderSizePixel = 0
	manorDot.Visible = false
	manorDot.ZIndex = 21
	manorDot.Parent = manorShortcut
	Theme.addCorner(manorDot, 99)
	Theme.addStroke(manorDot, Theme.COL_CREAM_TEXT, 1.5)

	manorShortcut.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		manorUI.open("Map")
	end)

	-- Floating Right-Rail Relics / Connexion Spirituelle Shortcut Button (under Manor!)
	local relicsShortcut = Instance.new("TextButton")
	relicsShortcut.Name = "RelicsShortcutBtn"
	relicsShortcut.AnchorPoint = Vector2.new(1, 0)
	relicsShortcut.Position = UDim2.new(1, -10, 0.214, 0)
	relicsShortcut.Size = UDim2.fromOffset(56, 62)
	relicsShortcut.BackgroundTransparency = 1
	relicsShortcut.Text = ""
	relicsShortcut.ZIndex = 18
	relicsShortcut.Parent = loMShell

	local relicsIcon = Instance.new("ImageLabel")
	relicsIcon.AnchorPoint = Vector2.new(0.5, 0)
	relicsIcon.Position = UDim2.fromScale(0.5, 0)
	relicsIcon.Size = UDim2.fromOffset(48, 48)
	relicsIcon.BackgroundTransparency = 1
	relicsIcon.Image = AssetIds.RELICS.BtnIcon
	relicsIcon.ScaleType = Enum.ScaleType.Fit
	relicsIcon.ZIndex = 19
	relicsIcon.Parent = relicsShortcut

	local relicsLbl = Theme.makeLabel(relicsShortcut, "Reliques", UDim2.new(1, 4, 0, 14), UDim2.new(0, -2, 1, -14), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
	relicsLbl.ZIndex = 20
	Theme.addTextOutline(relicsLbl, Theme.COL_WOOD_DARK, 1.6)

	local relicsDot = Instance.new("Frame")
	relicsDot.Size = UDim2.fromOffset(12, 12)
	relicsDot.Position = UDim2.new(1, -12, 0, 0)
	relicsDot.BackgroundColor3 = Theme.COL_RED_LIGHT
	relicsDot.BorderSizePixel = 0
	relicsDot.Visible = false
	relicsDot.ZIndex = 21
	relicsDot.Parent = relicsShortcut
	Theme.addCorner(relicsDot, 99)
	Theme.addStroke(relicsDot, Theme.COL_CREAM_TEXT, 1.5)

	relicsShortcut.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		relicsUI.open()
	end)

	-- Floating Right-Rail Arena & Sanctuary Raid Shortcut Button
	local arenaShortcut = Instance.new("TextButton")
	arenaShortcut.Name = "ArenaShortcutBtn"
	arenaShortcut.AnchorPoint = Vector2.new(1, 0)
	arenaShortcut.Position = UDim2.new(1, -10, 0.296, 0)
	arenaShortcut.Size = UDim2.fromOffset(56, 62)
	arenaShortcut.BackgroundTransparency = 1
	arenaShortcut.Text = ""
	arenaShortcut.ZIndex = 18
	arenaShortcut.Parent = loMShell

	local arenaIcon = Instance.new("ImageLabel")
	arenaIcon.AnchorPoint = Vector2.new(0.5, 0)
	arenaIcon.Position = UDim2.fromScale(0.5, 0)
	arenaIcon.Size = UDim2.fromOffset(48, 48)
	arenaIcon.BackgroundTransparency = 1
	arenaIcon.Image = AssetIds.ARENA_RAID.BtnIcon
	arenaIcon.ScaleType = Enum.ScaleType.Fit
	arenaIcon.ZIndex = 19
	arenaIcon.Parent = arenaShortcut

	local arenaLbl = Theme.makeLabel(arenaShortcut, "Arène", UDim2.new(1, 4, 0, 14), UDim2.new(0, -2, 1, -14), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
	arenaLbl.ZIndex = 20
	Theme.addTextOutline(arenaLbl, Theme.COL_WOOD_DARK, 1.6)

	local arenaDot = Instance.new("Frame")
	arenaDot.Size = UDim2.fromOffset(12, 12)
	arenaDot.Position = UDim2.new(1, -12, 0, 0)
	arenaDot.BackgroundColor3 = Theme.COL_RED_LIGHT
	arenaDot.BorderSizePixel = 0
	arenaDot.Visible = false
	arenaDot.ZIndex = 21
	arenaDot.Parent = arenaShortcut
	Theme.addCorner(arenaDot, 99)
	Theme.addStroke(arenaDot, Theme.COL_CREAM_TEXT, 1.5)

	arenaShortcut.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		arenaRaidUI.open("Arena")
	end)

	local function refreshSfxVisuals()
		local muted = AudioFeedback.isMuted()
		sfxQuickBtn.Text = if muted then "MUTE" else "SFX"
		local g = sfxQuickBtn:FindFirstChildOfClass("UIGradient")
		if g then
			if muted then
				g.Color = ColorSequence.new(Theme.COL_RED_LIGHT, Theme.COL_RED_DARK)
			else
				g.Color = ColorSequence.new(Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK)
			end
		end
	end
	sfxQuickBtn.MouseButton1Click:Connect(function()
		AudioFeedback.toggleMute()
		refreshSfxVisuals()
	end)

	-- Toast banner cleanly below Header
	local toastLbl = Theme.makeLabel(loMShell, "", UDim2.new(0.86, 0, 0, 28), UDim2.fromOffset(0, 114), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Center, true)
	toastLbl.AnchorPoint = Vector2.new(0.5, 0)
	toastLbl.Position = UDim2.new(0.5, 0, 0, 118)
	toastLbl.BackgroundColor3 = Theme.COL_WOOD_BOT
	toastLbl.BackgroundTransparency = 0.08
	toastLbl.Visible = false
	toastLbl.ZIndex = 36
	Theme.addCorner(toastLbl, 8)
	Theme.addStroke(toastLbl, Theme.COL_GOLD_MAIN, 1.8)
	Theme.addTextOutline(toastLbl, Theme.COL_WOOD_DARK, 1.4)

	-- === ZONE 3: 7-MEDALLION CIRCULAR SKILL STRIP BRIDGING STAGE -> PARCHMENT ===
	local skillStrip = Instance.new("Frame")
	skillStrip.Name = "SkillMedallions"
	skillStrip.AnchorPoint = Vector2.new(0, 1)
	skillStrip.Position = UDim2.new(0, 0, 0.510, 2)
	skillStrip.Size = UDim2.new(1, 0, 0, 50)
	skillStrip.BackgroundTransparency = 1
	skillStrip.ZIndex = 18
	skillStrip.Parent = lowerConsole

	local medallionsRow = Instance.new("Frame")
	medallionsRow.Size = UDim2.fromScale(1, 1)
	medallionsRow.BackgroundTransparency = 1
	medallionsRow.ZIndex = 19
	medallionsRow.Parent = skillStrip

	local medLayout = Instance.new("UIListLayout")
	medLayout.FillDirection = Enum.FillDirection.Horizontal
	medLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	medLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	medLayout.Padding = UDim.new(0, 6)
	medLayout.Parent = medallionsRow

	local function addMedallionBezel(btn: TextButton)
		local bezel = Instance.new("ImageLabel")
		bezel.Name = "GoldBezel"
		bezel.AnchorPoint = Vector2.new(0.5, 0.5)
		bezel.Position = UDim2.fromScale(0.5, 0.5)
		bezel.Size = UDim2.fromOffset(52, 52)
		bezel.BackgroundTransparency = 1
		bezel.Image = AssetIds.LOM_UI.MedallionFrameGold
		bezel.ScaleType = Enum.ScaleType.Fit
		bezel.ZIndex = 23
		bezel.Parent = btn
	end

	local autoSkillBtn = Theme.makeButton(medallionsRow, "", UDim2.fromOffset(44, 44), UDim2.new(), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 10)
	autoSkillBtn.ZIndex = 20
	Theme.addCorner(autoSkillBtn, 99)
	addMedallionBezel(autoSkillBtn)
	local autoSkillLbl = Theme.makeLabel(autoSkillBtn, "AUTO\nON", UDim2.fromScale(0.92, 0.92), UDim2.fromScale(0.04, 0.04), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
	autoSkillLbl.ZIndex = 25
	Theme.addTextOutline(autoSkillLbl, Theme.COL_WOOD_DARK, 1.5)
	autoSkillBtn.MouseButton1Click:Connect(function()
		sendAction("ToggleAutoSkill")
	end)

	local skillSlots: { { btn: TextButton, stroke: UIStroke, lbl: TextLabel, iconHolder: Frame, cdVeil: Frame, lockImg: ImageLabel, lastSkillId: string } } = {}
	for i = 1, 5 do
		local btn = Theme.makeButton(medallionsRow, "", UDim2.fromOffset(44, 44), UDim2.new(), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_GOLD_DARK, 11)
		btn.ZIndex = 20
		Theme.addCorner(btn, 99)
		addMedallionBezel(btn)
		local stroke = btn:FindFirstChildOfClass("UIStroke") :: UIStroke
		local iconHolder = Instance.new("Frame")
		iconHolder.Size = UDim2.fromScale(1, 1)
		iconHolder.BackgroundTransparency = 1
		iconHolder.ZIndex = 21
		iconHolder.Parent = btn

		local cdVeil = Instance.new("Frame")
		cdVeil.Size = UDim2.fromScale(1, 1)
		cdVeil.BackgroundColor3 = Color3.fromHex("#120D09")
		cdVeil.BackgroundTransparency = 0.36
		cdVeil.BorderSizePixel = 0
		cdVeil.Visible = false
		cdVeil.ZIndex = 22
		cdVeil.Parent = btn
		Theme.addCorner(cdVeil, 99)

		local lockImg = Instance.new("ImageLabel")
		lockImg.AnchorPoint = Vector2.new(0.5, 0.5)
		lockImg.Position = UDim2.fromScale(0.5, 0.5)
		lockImg.Size = UDim2.fromOffset(20, 20)
		lockImg.BackgroundTransparency = 1
		lockImg.Image = AssetIds.UI_ICONS.Padlock
		lockImg.ScaleType = Enum.ScaleType.Fit
		lockImg.Visible = false
		lockImg.ZIndex = 24
		lockImg.Parent = btn

		local lbl = Theme.makeLabel(btn, "", UDim2.fromScale(0.9, 0.9), UDim2.fromScale(0.05, 0.05), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, true)
		lbl.ZIndex = 25
		Theme.addTextOutline(lbl, Theme.COL_WOOD_DARK, 1.4)

		local slotIdx = i
		btn.MouseButton1Click:Connect(function()
			local skId = btn:GetAttribute("SkillId")
			if typeof(skId) == "string" and skId ~= "" then
				sendAction("CastSkill", skId)
			elseif slotIdx > 0 then
				modals.openTab("Skills")
			end
		end)
		table.insert(skillSlots, { btn = btn, stroke = stroke, lbl = lbl, iconHolder = iconHolder, cdVeil = cdVeil, lockImg = lockImg, lastSkillId = "" })
	end

	local artMedallion = Theme.makeButton(medallionsRow, "", UDim2.fromOffset(44, 44), UDim2.new(), Theme.COL_PURPLE_LIGHT, Theme.COL_PURPLE_DARK, Theme.COL_GOLD_MAIN, 10)
	artMedallion.ZIndex = 20
	Theme.addCorner(artMedallion, 99)
	addMedallionBezel(artMedallion)
	local artMedImg = Instance.new("ImageLabel")
	artMedImg.AnchorPoint = Vector2.new(0.5, 0.5)
	artMedImg.Position = UDim2.fromScale(0.5, 0.5)
	artMedImg.Size = UDim2.fromOffset(28, 28)
	artMedImg.BackgroundTransparency = 1
	artMedImg.Image = AssetIds.UI_ICONS.ArtifactIce
	artMedImg.ScaleType = Enum.ScaleType.Fit
	artMedImg.ZIndex = 22
	artMedImg.Parent = artMedallion
	artMedallion.MouseButton1Click:Connect(function()
		wardrobeArt.openArtifact()
	end)

	-- === ZONE 4: CREAM PARCHMENT DESK (8+2 SQUARE GEAR SLOTS + QUEST CARD + 4 SPECIAL SLOTS + TENUE / STATS) ===
	local desk = Instance.new("Frame")
	desk.Name = "ParchmentDesk"
	desk.Position = UDim2.fromScale(0, 0.505)
	desk.Size = UDim2.fromScale(1, 0.280)
	desk.ZIndex = 12
	desk.Parent = lowerConsole
	Theme.styleParchment(desk, 10, Theme.COL_WOOD_DARK)

	local innerParchBorder = Instance.new("Frame")
	innerParchBorder.Name = "_InnerParchmentBorder"
	innerParchBorder.Position = UDim2.fromOffset(4, 4)
	innerParchBorder.Size = UDim2.new(1, -8, 1, -8)
	innerParchBorder.BackgroundTransparency = 1
	innerParchBorder.ZIndex = 13
	innerParchBorder.Parent = desk
	Theme.addCorner(innerParchBorder, 7)
	Theme.addStroke(innerParchBorder, Color3.fromHex("#DFC496"), 1.4)

	-- Botanical LoM leaf & mushroom corner clusters on top corners
	local leafL = Instance.new("ImageLabel")
	leafL.Position = UDim2.fromOffset(-10, -14)
	leafL.Size = UDim2.fromOffset(32, 32)
	leafL.BackgroundTransparency = 1
	leafL.Image = AssetIds.LOM_UI.ParchmentLeafCorner
	leafL.ScaleType = Enum.ScaleType.Fit
	leafL.ZIndex = 20
	leafL.Parent = desk

	local leafR = Instance.new("ImageLabel")
	leafR.AnchorPoint = Vector2.new(1, 0)
	leafR.Position = UDim2.new(1, 10, 0, -14)
	leafR.Size = UDim2.fromOffset(32, 32)
	leafR.Rotation = 90
	leafR.BackgroundTransparency = 1
	leafR.Image = AssetIds.LOM_UI.ParchmentLeafCorner
	leafR.ScaleType = Enum.ScaleType.Fit
	leafR.ZIndex = 20
	leafR.Parent = desk

	local deskInner = Instance.new("Frame")
	deskInner.Position = UDim2.fromOffset(8, 8)
	deskInner.Size = UDim2.new(1, -16, 1, -14)
	deskInner.BackgroundTransparency = 1
	deskInner.ZIndex = 13
	deskInner.Parent = desk

	-- Left Column (64%): Top 4x2 Gear Grid + Bottom Quest Card + Belt/Cloak
	local leftCol = Instance.new("Frame")
	leftCol.Size = UDim2.fromScale(0.655, 1)
	leftCol.BackgroundTransparency = 1
	leftCol.ZIndex = 13
	leftCol.Parent = deskInner

	local top8Holder = Instance.new("Frame")
	top8Holder.Size = UDim2.fromScale(1, 0.65)
	top8Holder.BackgroundTransparency = 1
	top8Holder.ZIndex = 13
	top8Holder.Parent = leftCol

	local top8Grid = Instance.new("UIGridLayout")
	top8Grid.CellSize = UDim2.fromScale(0.242, 0.48)
	top8Grid.CellPadding = UDim2.fromScale(0.010, 0.035)
	top8Grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
	top8Grid.VerticalAlignment = Enum.VerticalAlignment.Center
	top8Grid.Parent = top8Holder

	-- Click-to-inspect Gear Tooltip Popup (IMG_4933)
	local gearTipBackdrop = Instance.new("TextButton")
	gearTipBackdrop.Text = ""
	gearTipBackdrop.AutoButtonColor = false
	gearTipBackdrop.Size = UDim2.fromScale(1, 1)
	gearTipBackdrop.BackgroundColor3 = Color3.new(0, 0, 0)
	gearTipBackdrop.BackgroundTransparency = 0.55
	gearTipBackdrop.Visible = false
	gearTipBackdrop.ZIndex = 58
	gearTipBackdrop.Parent = gui
	gearTipBackdrop.MouseButton1Click:Connect(function()
		gearTipBackdrop.Visible = false
		ModalManager.notifyClosed("GearTooltip")
	end)
	ModalManager.register("GearTooltip", function()
		gearTipBackdrop.Visible = false
	end)

	local gearTipBox = Instance.new("Frame")
	gearTipBox.AnchorPoint = Vector2.new(0.5, 0.5)
	gearTipBox.Position = UDim2.fromScale(0.5, 0.5)
	gearTipBox.Size = UDim2.fromOffset(320, 260)
	gearTipBox.ZIndex = 59
	gearTipBox.Parent = gearTipBackdrop
	Theme.styleParchment(gearTipBox, 12, Theme.COL_GOLD_MAIN)
	local tipIconTile = Instance.new("Frame")
	tipIconTile.Position = UDim2.fromOffset(14, 14)
	tipIconTile.Size = UDim2.fromOffset(58, 58)
	tipIconTile.ZIndex = 60
	tipIconTile.Parent = gearTipBox
	local tipIconImg = Instance.new("ImageLabel")
	tipIconImg.Size = UDim2.fromScale(0.86, 0.86)
	tipIconImg.Position = UDim2.fromScale(0.07, 0.07)
	tipIconImg.BackgroundTransparency = 1
	tipIconImg.ScaleType = Enum.ScaleType.Fit
	tipIconImg.ZIndex = 62
	tipIconImg.Parent = tipIconTile
	local tipNameLbl = Theme.makeLabel(gearTipBox, "", UDim2.new(1, -92, 0, 44), UDim2.fromOffset(80, 14), Theme.COL_INK_DARK, 15, Enum.TextXAlignment.Left, true)
	tipNameLbl.ZIndex = 60
	local tipBodyLbl = Theme.makeLabel(gearTipBox, "", UDim2.new(1, -28, 0, 122), UDim2.fromOffset(14, 82), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Left, false)
	tipBodyLbl.TextYAlignment = Enum.TextYAlignment.Top
	tipBodyLbl.ZIndex = 60
	local tipCloseBtn = Theme.makeButton(gearTipBox, "Fermer", UDim2.fromOffset(130, 36), UDim2.new(0, 18, 1, -46), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 13)
	tipCloseBtn.ZIndex = 61
	tipCloseBtn.MouseButton1Click:Connect(function()
		gearTipBackdrop.Visible = false
	end)
	local tipWardBtn = Theme.makeButton(gearTipBox, "Garde-Robe", UDim2.fromOffset(144, 36), UDim2.new(1, -162, 1, -46), Theme.COL_PURPLE_LIGHT, Theme.COL_PURPLE_DARK, Theme.COL_WOOD_DARK, 13)
	tipWardBtn.ZIndex = 61
	tipWardBtn.MouseButton1Click:Connect(function()
		gearTipBackdrop.Visible = false
		wardrobeArt.openWardrobe()
	end)

	local latestHUDState: Types.ClientStateSnapshot? = nil

	local function openGearTooltip(slot: Types.GearSlot)
		if not latestHUDState then
			return
		end
		local it = latestHUDState.profile.equipped[slot]
		if not it then
			modals.openTab("Hero")
			return
		end
		local rInfo = GameConfig.RARITIES[it.rarity]
		Theme.styleRarityTile(tipIconTile, rInfo.color, 9, true)
		tipIconImg.Image = AssetIds.getGearIcon(slot, rInfo.order)
		tipNameLbl.Text = `{it.name}\n[{rInfo.name}] • Niv.{it.level}`
		tipNameLbl.TextColor3 = rInfo.color:Lerp(Theme.COL_WOOD_DARK, 0.35)
		local lines = {
			`Puissance : {Theme.formatNum(it.power)} PWR`,
			`PV : +{Theme.formatNum(it.hp)}   •   ATQ : +{Theme.formatNum(it.atk)}   •   DEF : +{Theme.formatNum(it.def)}`,
			`Crit : +{it.critPct}%   •   Combo : +{it.comboPct}%`,
		}
		if it.subStats and #it.subStats > 0 then
			for _, st in it.subStats do
				table.insert(lines, `{GameConfig.getSubStatLabel(st.stat)} : +{st.value}%`)
			end
		end
		tipBodyLbl.Text = table.concat(lines, "\n")
		ModalManager.openExclusive("GearTooltip")
		gearTipBackdrop.Visible = true
	end

	local gearSlots: { [string]: { card: TextButton, stroke: UIStroke, lvlBadge: TextLabel, slotLbl: TextLabel, iconHolder: Frame } } = {}

	local function createSquareGearCell(cellParent: Instance, slot: Types.GearSlot)
		local wrapper = Instance.new("Frame")
		wrapper.BackgroundTransparency = 1
		wrapper.ZIndex = 13
		wrapper.Parent = cellParent

		local card = Instance.new("TextButton")
		card.Name = `Gear_{slot}`
		card.AnchorPoint = Vector2.new(0.5, 0.5)
		card.Position = UDim2.fromScale(0.5, 0.5)
		card.Size = UDim2.fromScale(0.96, 0.96)
		card.BackgroundColor3 = Theme.COL_PARCHMENT_CARD
		card.Text = ""
		card.AutoButtonColor = false
		card.ZIndex = 14
		card.Parent = wrapper

		local sq = Instance.new("UIAspectRatioConstraint")
		sq.AspectRatio = 1
		sq.Parent = card

		Theme.addCorner(card, 8)
		local stroke = Theme.addStroke(card, Color3.fromHex("#B99A6D"), 1.6)
		local iconHolder = Theme.makeVectorIcon(card, slot, UDim2.fromScale(0.70, 0.70), UDim2.fromScale(0.5, 0.46), Theme.COL_INK_MUTED)
		iconHolder.ZIndex = 15

		local lvlBadge = Theme.makeLabel(card, "", UDim2.new(0.92, 0, 0, 12), UDim2.new(0.04, 0, 1, -13), Theme.COL_CREAM_TEXT, 9, Enum.TextXAlignment.Center, true)
		lvlBadge.BackgroundTransparency = 1
		lvlBadge.Visible = false
		lvlBadge.ZIndex = 17
		Theme.addTextOutline(lvlBadge, Theme.COL_WOOD_DARK, 1.4)

		local slotLbl = Theme.makeLabel(card, GameConfig.SLOT_INFO[slot].label, UDim2.new(0.94, 0, 0, 11), UDim2.new(0.03, 0, 1, -12), Theme.COL_INK_MUTED, 8, Enum.TextXAlignment.Center, true)
		slotLbl.BackgroundTransparency = 1
		slotLbl.ZIndex = 16

		local slotRef = slot
		card.MouseButton1Click:Connect(function()
			openGearTooltip(slotRef)
		end)
		gearSlots[slot] = { card = card, stroke = stroke, lvlBadge = lvlBadge, slotLbl = slotLbl, iconHolder = iconHolder }
	end

	for _, slot in TOP_8_SLOTS do
		createSquareGearCell(top8Holder, slot)
	end

	-- Bottom Row of Left Column: Quest Card (left half) + Belt & Cloak (right half)
	local leftBottomRow = Instance.new("Frame")
	leftBottomRow.Position = UDim2.fromScale(0, 0.675)
	leftBottomRow.Size = UDim2.fromScale(1, 0.325)
	leftBottomRow.BackgroundTransparency = 1
	leftBottomRow.ZIndex = 13
	leftBottomRow.Parent = leftCol

	local questBtn = Instance.new("TextButton")
	questBtn.Name = "QuestCard"
	questBtn.Position = UDim2.fromScale(0, 0.04)
	questBtn.Size = UDim2.fromScale(0.49, 0.92)
	questBtn.BackgroundColor3 = Color3.fromHex("#241B16")
	questBtn.BackgroundTransparency = 0.16
	questBtn.Text = ""
	questBtn.AutoButtonColor = false
	questBtn.ZIndex = 14
	questBtn.Parent = leftBottomRow
	Theme.addCorner(questBtn, 7)
	local questStroke = Theme.addStroke(questBtn, Color3.fromHex("#6B533E"), 1.3)
	local questTitleLbl = Theme.makeLabel(questBtn, "Quête 1", UDim2.new(1, -10, 0, 28), UDim2.fromOffset(5, 3), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, true)
	questTitleLbl.ZIndex = 15
	questTitleLbl.TextYAlignment = Enum.TextYAlignment.Top
	Theme.addTextOutline(questTitleLbl, Theme.COL_WOOD_DARK, 1.3)
	local questProgBarBg = Instance.new("Frame")
	questProgBarBg.Position = UDim2.new(0, 6, 0.56, 0)
	questProgBarBg.Size = UDim2.new(1, -12, 0, 7)
	questProgBarBg.BackgroundColor3 = Theme.COL_WOOD_DARK
	questProgBarBg.BorderSizePixel = 0
	questProgBarBg.ZIndex = 15
	questProgBarBg.Parent = questBtn
	Theme.addCorner(questProgBarBg, 99)
	local questProgBarFill = Instance.new("Frame")
	questProgBarFill.Size = UDim2.fromScale(0, 1)
	questProgBarFill.BackgroundColor3 = Theme.COL_GREEN_LIGHT
	questProgBarFill.BorderSizePixel = 0
	questProgBarFill.ZIndex = 16
	questProgBarFill.Parent = questProgBarBg
	Theme.addCorner(questProgBarFill, 99)
	local questProgLbl = Theme.makeLabel(questBtn, "0/4", UDim2.new(1, -10, 0.28, 0), UDim2.new(0, 5, 0.70, 0), Theme.COL_GOLD_LIGHT, 10, Enum.TextXAlignment.Left, true)
	questProgLbl.ZIndex = 15
	Theme.addTextOutline(questProgLbl, Theme.COL_WOOD_DARK, 1.3)

	local questBadge = Instance.new("Frame")
	questBadge.Size = UDim2.fromOffset(15, 15)
	questBadge.Position = UDim2.new(1, -10, 0, -4)
	questBadge.BackgroundColor3 = Theme.COL_RED_LIGHT
	questBadge.BorderSizePixel = 0
	questBadge.Visible = false
	questBadge.ZIndex = 18
	questBadge.Parent = questBtn
	Theme.addCorner(questBadge, 99)
	Theme.addStroke(questBadge, Theme.COL_CREAM_TEXT, 1.2)
	local questBadgeLbl = Theme.makeLabel(questBadge, "1", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 8, Enum.TextXAlignment.Center, true)
	questBadgeLbl.ZIndex = 19

	local questCanClaim = false
	questBtn.MouseButton1Click:Connect(function()
		if questCanClaim then
			AudioFeedback.play("RareDrop")
			sendAction("ClaimQuest")
		else
			modals.openTab("Quests")
		end
	end)

	local bot2Holder = Instance.new("Frame")
	bot2Holder.Position = UDim2.fromScale(0.51, 0)
	bot2Holder.Size = UDim2.fromScale(0.49, 1)
	bot2Holder.BackgroundTransparency = 1
	bot2Holder.ZIndex = 13
	bot2Holder.Parent = leftBottomRow
	local bot2Grid = Instance.new("UIGridLayout")
	bot2Grid.CellSize = UDim2.fromScale(0.485, 0.96)
	bot2Grid.CellPadding = UDim2.fromScale(0.025, 0)
	bot2Grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
	bot2Grid.VerticalAlignment = Enum.VerticalAlignment.Center
	bot2Grid.Parent = bot2Holder
	for _, slot in BOTTOM_2_SLOTS do
		createSquareGearCell(bot2Holder, slot)
	end

	-- Vertical Dashed Warm-Tan Divider (matching IMG_4880)
	local dashCol = Instance.new("Frame")
	dashCol.Position = UDim2.fromScale(0.662, 0.04)
	dashCol.Size = UDim2.fromScale(0.008, 0.92)
	dashCol.BackgroundTransparency = 1
	dashCol.ZIndex = 13
	dashCol.Parent = deskInner
	for dIdx = 1, 7 do
		local dash = Instance.new("Frame")
		dash.AnchorPoint = Vector2.new(0.5, 0.5)
		dash.Position = UDim2.fromScale(0.5, (dIdx - 0.5) / 7)
		dash.Size = UDim2.fromOffset(2, 6)
		dash.BackgroundColor3 = Color3.fromHex("#C5AA82")
		dash.BorderSizePixel = 0
		dash.ZIndex = 13
		dash.Parent = dashCol
		Theme.addCorner(dash, 99)
	end

	-- Right Column (32.5%): Top 2x2 Special Slots + Bottom Circular Tenue & (i) Buttons
	local rightCol = Instance.new("Frame")
	rightCol.Position = UDim2.fromScale(0.675, 0)
	rightCol.Size = UDim2.fromScale(0.325, 1)
	rightCol.BackgroundTransparency = 1
	rightCol.ZIndex = 13
	rightCol.Parent = deskInner

	local specialRow = Instance.new("Frame")
	specialRow.Size = UDim2.fromScale(1, 0.65)
	specialRow.BackgroundTransparency = 1
	specialRow.ZIndex = 13
	specialRow.Parent = rightCol
	local specialGrid = Instance.new("UIGridLayout")
	specialGrid.CellSize = UDim2.fromScale(0.485, 0.48)
	specialGrid.CellPadding = UDim2.fromScale(0.025, 0.035)
	specialGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center
	specialGrid.VerticalAlignment = Enum.VerticalAlignment.Center
	specialGrid.Parent = specialRow

	local specialSlots: { { key: string, label: string, holder: Frame, stroke: UIStroke, tile: TextButton, lbl: TextLabel } } = {}
	for _, sd in {
		{ key = "Artifact", label = "Artéfact", onClick = function() wardrobeArt.openArtifact() end },
		{ key = "Mount", label = "Monture", onClick = function() modals.openShopSubTab("Skins") end },
		{ key = "Wing", label = "Ailes", onClick = function() wardrobeArt.openWardrobe() end },
		{ key = "Aura", label = "Aura", onClick = function() modals.openShopSubTab("Skins") end },
	} do
		local wrap = Instance.new("Frame")
		wrap.BackgroundTransparency = 1
		wrap.ZIndex = 13
		wrap.Parent = specialRow

		local btn = Instance.new("TextButton")
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.AnchorPoint = Vector2.new(0.5, 0.5)
		btn.Position = UDim2.fromScale(0.5, 0.5)
		btn.Size = UDim2.fromScale(0.96, 0.96)
		btn.BackgroundColor3 = Color3.fromHex("#E8D6B5")
		btn.ZIndex = 14
		btn.Parent = wrap
		local sq = Instance.new("UIAspectRatioConstraint")
		sq.AspectRatio = 1
		sq.Parent = btn
		Theme.addCorner(btn, 7)
		local st = Theme.addStroke(btn, Color3.fromHex("#C2A67A"), 1.4)

		local holder = Instance.new("Frame")
		holder.AnchorPoint = Vector2.new(0.5, 0.5)
		holder.Position = UDim2.fromScale(0.5, 0.48)
		holder.Size = UDim2.fromScale(0.86, 0.86)
		holder.BackgroundTransparency = 1
		holder.ZIndex = 15
		holder.Parent = btn

		local lbl = Theme.makeLabel(btn, sd.label, UDim2.new(1, -4, 0, 11), UDim2.new(0, 2, 1, -12), Theme.COL_INK_MUTED, 8, Enum.TextXAlignment.Center, true)
		lbl.ZIndex = 16
		btn.MouseButton1Click:Connect(sd.onClick)
		table.insert(specialSlots, { key = sd.key, label = sd.label, holder = holder, stroke = st, tile = btn, lbl = lbl })
	end

	local rightBotRow = Instance.new("Frame")
	rightBotRow.Position = UDim2.fromScale(0, 0.675)
	rightBotRow.Size = UDim2.fromScale(1, 0.325)
	rightBotRow.BackgroundTransparency = 1
	rightBotRow.ZIndex = 13
	rightBotRow.Parent = rightCol

	local rbLayout = Instance.new("UIListLayout")
	rbLayout.FillDirection = Enum.FillDirection.Horizontal
	rbLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	rbLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	rbLayout.Padding = UDim.new(0, 10)
	rbLayout.Parent = rightBotRow

	local function makeDeskRoundBtn(iconId: string, caption: string, onClick: () -> ())
		local holder = Instance.new("Frame")
		holder.Size = UDim2.fromScale(0.46, 0.96)
		holder.BackgroundTransparency = 1
		holder.ZIndex = 15
		holder.Parent = rightBotRow

		local b = Instance.new("ImageButton")
		b.AnchorPoint = Vector2.new(0.5, 0.42)
		b.Position = UDim2.fromScale(0.5, 0.40)
		b.Size = UDim2.fromOffset(42, 42)
		b.BackgroundTransparency = 1
		b.Image = iconId
		b.ScaleType = Enum.ScaleType.Fit
		b.AutoButtonColor = false
		b.ZIndex = 16
		b.Parent = holder

		local lbl = Theme.makeLabel(holder, caption, UDim2.new(1, 0, 0, 12), UDim2.new(0, 0, 1, -12), Theme.COL_INK_DARK, 9, Enum.TextXAlignment.Center, true)
		lbl.ZIndex = 17

		b.MouseEnter:Connect(function()
			TweenService:Create(b, TweenInfo.new(0.10, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(46, 46) }):Play()
		end)
		b.MouseLeave:Connect(function()
			TweenService:Create(b, TweenInfo.new(0.10), { Size = UDim2.fromOffset(42, 42) }):Play()
		end)
		b.MouseButton1Click:Connect(function()
			AudioFeedback.play("Click")
			onClick()
		end)
	end

	makeDeskRoundBtn(AssetIds.LOM_UI.BtnWardrobe, "Tenue", function()
		wardrobeArt.openWardrobe()
	end)
	makeDeskRoundBtn(AssetIds.LOM_UI.BtnStats, "Infos", function()
		wardrobeArt.openStats()
	end)

	-- === ZONE 5: CARVED WOOD MAGIC LAMP PEDESTAL DOCK (Hero Massive Lamp matching IMG_4883) ===
	local forgeDock = Instance.new("Frame")
	forgeDock.Name = "ForgeDock"
	forgeDock.Position = UDim2.fromScale(0, 0.782)
	forgeDock.Size = UDim2.fromScale(1, 0.086)
	forgeDock.ZIndex = 19
	forgeDock.Parent = lowerConsole
	Theme.styleWoodPlanks(forgeDock, 0, Theme.COL_WOOD_DARK)

	-- Left: Compact Magic Anvil Forge Upgrade Control
	local lanternUpBtn = Instance.new("TextButton")
	lanternUpBtn.Name = "LanternUpgradeBtn"
	lanternUpBtn.Position = UDim2.fromOffset(8, 2)
	lanternUpBtn.Size = UDim2.fromOffset(112, 62)
	lanternUpBtn.BackgroundTransparency = 1
	lanternUpBtn.Text = ""
	lanternUpBtn.AutoButtonColor = false
	lanternUpBtn.ZIndex = 20
	lanternUpBtn.Parent = forgeDock

	local forgeAnvilIcon = Instance.new("ImageLabel")
	forgeAnvilIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	forgeAnvilIcon.Position = UDim2.new(0.5, 0, 0, 20)
	forgeAnvilIcon.Size = UDim2.fromOffset(38, 38)
	forgeAnvilIcon.BackgroundTransparency = 1
	forgeAnvilIcon.Image = AssetIds.LOM_UI.DockForge
	forgeAnvilIcon.ScaleType = Enum.ScaleType.Fit
	forgeAnvilIcon.ZIndex = 21
	forgeAnvilIcon.Parent = lanternUpBtn

	local lanternTopLbl = Theme.makeLabel(lanternUpBtn, "LAMPE 1 (0/2)", UDim2.fromOffset(108, 13), UDim2.fromOffset(2, 37), Theme.COL_CREAM_TEXT, 9, Enum.TextXAlignment.Center, true)
	lanternTopLbl.ZIndex = 22
	Theme.addTextOutline(lanternTopLbl, Theme.COL_WOOD_DARK, 1.4)
	local lanternSubLbl = Theme.makeLabel(lanternUpBtn, "0/8 • 180 Or", UDim2.fromOffset(108, 12), UDim2.fromOffset(2, 48), Theme.COL_GOLD_LIGHT, 8, Enum.TextXAlignment.Center, true)
	lanternSubLbl.ZIndex = 22
	Theme.addTextOutline(lanternSubLbl, Theme.COL_WOOD_DARK, 1.4)
	local lanternBarBg = Instance.new("Frame")
	lanternBarBg.Position = UDim2.new(0.5, -41, 0, 60)
	lanternBarBg.Size = UDim2.fromOffset(82, 5)
	lanternBarBg.BackgroundColor3 = Theme.COL_WOOD_DARK
	lanternBarBg.BorderSizePixel = 0
	lanternBarBg.ZIndex = 21
	lanternBarBg.Parent = lanternUpBtn
	Theme.addCorner(lanternBarBg, 99)
	Theme.addStroke(lanternBarBg, Color3.fromHex("#8F5D33"), 1.0)
	local lanternBarFill = Instance.new("Frame")
	lanternBarFill.Size = UDim2.fromScale(0, 1)
	lanternBarFill.BackgroundColor3 = Theme.COL_GOLD_LIGHT
	lanternBarFill.BorderSizePixel = 0
	lanternBarFill.ZIndex = 22
	lanternBarFill.Parent = lanternBarBg
	Theme.addCorner(lanternBarFill, 99)
	local lanternBarReadyStroke = Theme.addStroke(lanternBarBg, Theme.COL_GOLD_DARK, 1.0)

	lanternUpBtn.MouseEnter:Connect(function()
		TweenService:Create(forgeAnvilIcon, TweenInfo.new(0.10, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(43, 43) }):Play()
	end)
	lanternUpBtn.MouseLeave:Connect(function()
		TweenService:Create(forgeAnvilIcon, TweenInfo.new(0.10), { Size = UDim2.fromOffset(38, 38) }):Play()
	end)
	lanternUpBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		lanternModals.openUpgrade()
	end)

	-- Centerpiece Hero Magic Lamp Pedestal Button (compact so it never overlaps Ceinture/Cape)
	local forgeBtn = Instance.new("TextButton")
	forgeBtn.Name = "MagicLampPedestalBtn"
	forgeBtn.AnchorPoint = Vector2.new(0.5, 0.56)
	forgeBtn.Position = UDim2.fromScale(0.50, 0.52)
	forgeBtn.Size = UDim2.fromOffset(146, 86)
	forgeBtn.BackgroundTransparency = 1
	forgeBtn.Text = ""
	forgeBtn.AutoButtonColor = false
	forgeBtn.ZIndex = 26
	forgeBtn.Parent = forgeDock

	local genieSmoke = Instance.new("ImageLabel")
	genieSmoke.AnchorPoint = Vector2.new(0.5, 0.5)
	genieSmoke.Position = UDim2.fromScale(0.5, 0.40)
	genieSmoke.Size = UDim2.fromOffset(124, 76)
	genieSmoke.BackgroundTransparency = 1
	genieSmoke.Image = AssetIds.VFX.MagicSmoke
	genieSmoke.ImageTransparency = 0.24
	genieSmoke.ScaleType = Enum.ScaleType.Fit
	genieSmoke.ZIndex = 25
	genieSmoke.Parent = forgeBtn

	local lampImg = Instance.new("ImageLabel")
	lampImg.AnchorPoint = Vector2.new(0.5, 0.5)
	lampImg.Position = UDim2.fromScale(0.5, 0.46)
	lampImg.Size = UDim2.fromOffset(132, 80)
	lampImg.BackgroundTransparency = 1
	lampImg.Image = (AssetIds.LOM_KIT and AssetIds.LOM_KIT.LampPedestalHero) or (AssetIds.PROPS and AssetIds.PROPS.MagicLampPedestal) or AssetIds.PROPS.Lantern
	lampImg.ScaleType = Enum.ScaleType.Fit
	lampImg.ZIndex = 27
	lampImg.Parent = forgeBtn

	local lampCountPill = Theme.makeLabel(forgeBtn, "30", UDim2.fromOffset(84, 18), UDim2.new(0.5, -42, 1, -18), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Center, true)
	lampCountPill.BackgroundColor3 = Color3.fromHex("#2B180F")
	lampCountPill.BackgroundTransparency = 0.05
	lampCountPill.ZIndex = 29
	Theme.addCorner(lampCountPill, 7)
	Theme.addStroke(lampCountPill, Theme.COL_GOLD_MAIN, 1.8)
	Theme.addTextOutline(lampCountPill, Theme.COL_WOOD_DARK, 1.5)

	local lampLvTagBtn = Theme.makeButton(forgeBtn, "1", UDim2.fromOffset(30, 22), UDim2.new(1, -30, 0.16, 0), Theme.COL_PURPLE_LIGHT, Theme.COL_PURPLE_DARK, Theme.COL_GOLD_LIGHT, 12)
	lampLvTagBtn.Rotation = -10
	lampLvTagBtn.ZIndex = 30
	lampLvTagBtn.MouseButton1Click:Connect(function()
		lanternModals.openUpgrade()
	end)

	forgeBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Forge")
		TweenService:Create(lampImg, TweenInfo.new(0.08, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(142, 86) }):Play()
		task.delay(0.09, function()
			if lampImg.Parent then
				TweenService:Create(lampImg, TweenInfo.new(0.12), { Size = UDim2.fromOffset(132, 80) }):Play()
			end
		end)
		sendAction("Forge")
	end)

	-- Desktop QoL Hotkey: Space or F triggers Magic Lamp Forge when no modal is open
	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed or ModalManager.isAnyOpen() or UserInputService:GetFocusedTextBox() then
			return
		end
		if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.F then
			AudioFeedback.play("Forge")
			sendAction("Forge")
		end
	end)

	local function spawnLampSmeltPopups(gold: number, xp: number)
		local pops = {
			{ txt = `+{Theme.formatNum(gold)} Or`, col = Theme.COL_GOLD_LIGHT, dx = -30 },
			{ txt = `+{Theme.formatNum(xp)} EXP`, col = Theme.COL_GREEN_LIGHT, dx = 30 },
		}
		for _, pd in pops do
			local lbl = Theme.makeLabel(forgeBtn, pd.txt, UDim2.fromOffset(86, 20), UDim2.new(0.5, pd.dx - 43, 0.20, 0), pd.col, 12, Enum.TextXAlignment.Center, true)
			lbl.ZIndex = 28
			Theme.addTextOutline(lbl, Theme.COL_WOOD_DARK, 1.5)
			local tw = TweenService:Create(lbl, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.new(0.5, pd.dx - 43, -0.50, 0),
				TextTransparency = 1,
			})
			tw:Play()
			tw.Completed:Connect(function()
				lbl:Destroy()
			end)
		end
	end

	-- Right: Floating Illustrated Auto Cog & Mystic Star Filter Buttons
	local function makeDockIconBtn(pos: UDim2, size: UDim2, iconAsset: string, defaultText: string): (TextButton, ImageLabel, TextLabel, Frame)
		local btn = Instance.new("TextButton")
		btn.Position = pos
		btn.Size = size
		btn.BackgroundTransparency = 1
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.ZIndex = 20
		btn.Parent = forgeDock

		local glowRing = Instance.new("Frame")
		glowRing.AnchorPoint = Vector2.new(0.5, 0.5)
		glowRing.Position = UDim2.fromScale(0.5, 0.38)
		glowRing.Size = UDim2.fromOffset(48, 48)
		glowRing.BackgroundColor3 = Theme.COL_GREEN_LIGHT
		glowRing.BackgroundTransparency = 0.62
		glowRing.BorderSizePixel = 0
		glowRing.Visible = false
		glowRing.ZIndex = 20
		glowRing.Parent = btn
		Theme.addCorner(glowRing, 99)
		Theme.addStroke(glowRing, Theme.COL_GREEN_LIGHT, 2)

		local img = Instance.new("ImageLabel")
		img.AnchorPoint = Vector2.new(0.5, 0.5)
		img.Position = UDim2.fromScale(0.5, 0.38)
		img.Size = UDim2.fromOffset(42, 42)
		img.BackgroundTransparency = 1
		img.Image = iconAsset
		img.ScaleType = Enum.ScaleType.Fit
		img.ZIndex = 21
		img.Parent = btn

		local lbl = Theme.makeLabel(btn, defaultText, UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 1, -18), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
		lbl.ZIndex = 22
		Theme.addTextOutline(lbl, Theme.COL_WOOD_DARK, 1.5)

		btn.MouseEnter:Connect(function()
			TweenService:Create(img, TweenInfo.new(0.10, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(47, 47) }):Play()
		end)
		btn.MouseLeave:Connect(function()
			TweenService:Create(img, TweenInfo.new(0.10), { Size = UDim2.fromOffset(42, 42) }):Play()
		end)
		return btn, img, lbl, glowRing
	end

	local autoForgeBtn, _, autoForgeLbl, autoGlowRing = makeDockIconBtn(UDim2.new(0.71, 0, 0, 3), UDim2.new(0.135, 0, 1, -6), AssetIds.LOM_UI.DockAuto, "Auto OFF")
	autoForgeBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		lanternModals.openAuto()
	end)

	local filterBtn, _, filterLbl, _ = makeDockIconBtn(UDim2.new(0.855, 0, 0, 3), UDim2.new(0.135, 0, 1, -6), AssetIds.LOM_UI.DockFilter, "Rare+")
	filterBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		lanternModals.openAuto()
	end)

	-- === ZONE 6: INTERACTIVE LIVE CHAT & NEWS BAR (Chantier R) ===
	local newsBar = Instance.new("TextButton")
	newsBar.Name = "ChatTickerBtn"
	newsBar.Position = UDim2.fromScale(0, 0.868)
	newsBar.Size = UDim2.fromScale(1, 0.033)
	newsBar.BackgroundColor3 = Color3.fromHex("#2B180E")
	newsBar.BorderSizePixel = 0
	newsBar.Text = ""
	newsBar.AutoButtonColor = false
	newsBar.ZIndex = 18
	newsBar.Parent = lowerConsole
	Theme.addStroke(newsBar, Color3.fromHex("#54321D"), 1.2)

	local chanPill = Theme.makePillBadge(newsBar, "Monde", Color3.fromHex("#15803D"), UDim2.fromOffset(6, 3), UDim2.fromOffset(54, 18))
	chanPill.ZIndex = 19

	local newsLbl = Theme.makeLabel(newsBar, "[Monde] KaelSpore : Bonne forge à tous !", UDim2.new(1, -94, 1, 0), UDim2.fromOffset(64, 0), Theme.COL_GOLD_LIGHT, 10, Enum.TextXAlignment.Left, false)
	newsLbl.ZIndex = 19
	newsLbl.TextWrapped = false
	newsLbl.TextTruncate = Enum.TextTruncate.AtEnd

	local chatOpenHint = Theme.makeLabel(newsBar, "💬", UDim2.fromOffset(26, 20), UDim2.new(1, -28, 0.5, -10), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Center, true)
	chatOpenHint.ZIndex = 19

	-- Compact Live Chat Drawer Modal (Monde / Clan / Actualités) + Click-Outside Dismiss
	local chatDismissBtn = Instance.new("TextButton")
	chatDismissBtn.Name = "ChatDismissLayer"
	chatDismissBtn.Size = UDim2.fromScale(1, 1)
	chatDismissBtn.BackgroundTransparency = 1
	chatDismissBtn.Text = ""
	chatDismissBtn.AutoButtonColor = false
	chatDismissBtn.Visible = false
	chatDismissBtn.ZIndex = 57
	chatDismissBtn.Parent = gui

	local chatDrawer = Instance.new("Frame")
	chatDrawer.Name = "ChatModal"
	chatDrawer.AnchorPoint = Vector2.new(0.5, 1)
	chatDrawer.Position = UDim2.fromScale(0.5, 0.865)
	chatDrawer.Size = UDim2.new(1, -8, 0, 250)
	chatDrawer.Active = true
	chatDrawer.Visible = false
	chatDrawer.ZIndex = 58
	chatDrawer.Parent = lowerConsole
	Theme.styleParchment(chatDrawer, 12, Theme.COL_WOOD_DARK)

	local function closeChatDrawer()
		chatDrawer.Visible = false
		chatDismissBtn.Visible = false
		ModalManager.notifyClosed("ChatModal")
	end
	chatDismissBtn.MouseButton1Click:Connect(closeChatDrawer)
	ModalManager.register("ChatModal", function()
		chatDrawer.Visible = false
		chatDismissBtn.Visible = false
	end)

	local chatChan: "Monde" | "Clan" | "Actualités" = "Monde"
	local chatHistory: { { channel: string, sender: string, text: string } } = {
		{ channel = "Monde", sender = "KaelSpore", text = "Bienvenue au Sanctuaire Champi ! Bonne forge !" },
		{ channel = "Clan", sender = "ChampignonFR", text = "N'oubliez pas d'attaquer le Boss de Flammes !" },
		{ channel = "Actualités", sender = "Système", text = "Événement Voyage Lointain disponible !" },
	}

	local chatTabBar = Instance.new("Frame")
	chatTabBar.Position = UDim2.fromOffset(8, 6)
	chatTabBar.Size = UDim2.new(1, -46, 0, 26)
	chatTabBar.BackgroundTransparency = 1
	chatTabBar.ZIndex = 59
	chatTabBar.Parent = chatDrawer

	local chatCloseBtn = Theme.makeButton(chatDrawer, "X", UDim2.fromOffset(26, 26), UDim2.new(1, -32, 0, 6), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 12)
	chatCloseBtn.Name = "CloseChatBtn"
	chatCloseBtn.ZIndex = 60
	Theme.addCorner(chatCloseBtn, 99)
	chatCloseBtn.MouseButton1Click:Connect(closeChatDrawer)

	local chatScroll = Instance.new("ScrollingFrame")
	chatScroll.Position = UDim2.fromOffset(8, 36)
	chatScroll.Size = UDim2.new(1, -16, 1, -112)
	chatScroll.BackgroundColor3 = Color3.fromHex("#2B180E")
	chatScroll.BorderSizePixel = 0
	chatScroll.ScrollBarThickness = 4
	chatScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	chatScroll.CanvasSize = UDim2.new()
	chatScroll.ZIndex = 59
	chatScroll.Parent = chatDrawer
	Theme.addCorner(chatScroll, 8)
	local chatPad = Instance.new("UIPadding")
	chatPad.PaddingTop = UDim.new(0, 6)
	chatPad.PaddingBottom = UDim.new(0, 6)
	chatPad.PaddingLeft = UDim.new(0, 6)
	chatPad.PaddingRight = UDim.new(0, 6)
	chatPad.Parent = chatScroll
	local chatListLayout = Instance.new("UIListLayout")
	chatListLayout.Padding = UDim.new(0, 4)
	chatListLayout.Parent = chatScroll

	local function rebuildChatMessages()
		for _, ch in chatScroll:GetChildren() do
			if ch:IsA("TextLabel") then
				ch:Destroy()
			end
		end
		for _, m in chatHistory do
			if m.channel == chatChan then
				local rowLbl = Theme.makeLabel(chatScroll, `[{m.sender}] : {m.text}`, UDim2.fromScale(1, 0), UDim2.new(), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, false)
				rowLbl.AutomaticSize = Enum.AutomaticSize.Y
				rowLbl.ZIndex = 60
			end
		end
		chatScroll.CanvasPosition = Vector2.new(0, 99999)
	end

	local chatTabBtns: { [string]: TextButton } = {}
	local CHANNELS: { "Monde" | "Clan" | "Actualités" } = { "Monde", "Clan", "Actualités" }
	local function styleChatTabs()
		for k, b in chatTabBtns do
			local active = k == chatChan
			b.TextColor3 = if active then Theme.COL_WOOD_DARK else Theme.COL_CREAM_TEXT
			local gr = b:FindFirstChildOfClass("UIGradient")
			if gr then
				gr.Color = if active
					then ColorSequence.new(Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK)
					else ColorSequence.new(Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT)
			end
		end
	end
	for idx, chName in CHANNELS do
		local b = Theme.makeButton(chatTabBar, chName, UDim2.fromScale(0.32, 1), UDim2.fromScale((idx - 1) * 0.34, 0), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 11)
		b.ZIndex = 60
		b.MouseButton1Click:Connect(function()
			chatChan = chName
			styleChatTabs()
			rebuildChatMessages()
		end)
		chatTabBtns[chName] = b
	end
	styleChatTabs()
	rebuildChatMessages()

	-- Quick-Chat Chips
	local quickRow = Instance.new("Frame")
	quickRow.Position = UDim2.new(0, 8, 1, -70)
	quickRow.Size = UDim2.new(1, -16, 0, 24)
	quickRow.BackgroundTransparency = 1
	quickRow.ZIndex = 59
	quickRow.Parent = chatDrawer
	local QUICK_PHRASES = { "GG !", "Bonne forge !", "Boss Clan ?" }
	for idx, phrase in QUICK_PHRASES do
		local qb = Theme.makeButton(quickRow, phrase, UDim2.fromScale(0.32, 1), UDim2.fromScale((idx - 1) * 0.34, 0), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 10)
		qb.Name = `QuickChat_{idx}`
		qb.ZIndex = 60
		qb.MouseButton1Click:Connect(function()
			sendAction("SendChatMessage", phrase, chatChan)
		end)
	end

	-- Input Box + Send
	local chatInput = Instance.new("TextBox")
	chatInput.Name = "ChatInputBox"
	chatInput.Position = UDim2.new(0, 8, 1, -40)
	chatInput.Size = UDim2.new(1, -104, 0, 32)
	chatInput.BackgroundColor3 = Theme.COL_CREAM_TEXT
	chatInput.TextColor3 = Theme.COL_INK_DARK
	chatInput.PlaceholderText = "Message..."
	chatInput.Text = ""
	chatInput.Font = Theme.FONT_BODY
	chatInput.TextSize = 12
	chatInput.ClearTextOnFocus = false
	chatInput.ZIndex = 60
	chatInput.Parent = chatDrawer
	Theme.addCorner(chatInput, 8)
	Theme.addStroke(chatInput, Theme.COL_WOOD_DARK, 1.4)

	local chatSendBtn = Theme.makeButton(chatDrawer, "Envoyer", UDim2.fromOffset(88, 32), UDim2.new(1, -96, 1, -40), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 12)
	chatSendBtn.Name = "ChatSendBtn"
	chatSendBtn.ZIndex = 60
	local function submitChatInput()
		local txt = chatInput.Text
		if txt ~= "" then
			sendAction("SendChatMessage", txt, chatChan)
			chatInput.Text = ""
		end
	end
	chatSendBtn.MouseButton1Click:Connect(submitChatInput)
	chatInput.FocusLost:Connect(function(enterPressed: boolean)
		if enterPressed then
			submitChatInput()
		end
	end)

	newsBar.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		if chatDrawer.Visible then
			closeChatDrawer()
		else
			ModalManager.openExclusive("ChatModal")
			chatDrawer.Visible = true
			chatDismissBtn.Visible = true
			rebuildChatMessages()
		end
	end)

	-- === ZONE 7: PERSISTENT 1:1 LOM 6-ICON BOTTOM NAVIGATION BAR (Stays above Modals with Red Close Orb!) ===
	local navBarHost = Instance.new("Frame")
	navBarHost.Name = "NavBarHost"
	navBarHost.AnchorPoint = Vector2.new(0.5, 1)
	navBarHost.Position = UDim2.fromScale(0.5, 1)
	navBarHost.Size = UDim2.new(0, 960, 0.094, 0)
	navBarHost.BackgroundTransparency = 1
	navBarHost.ZIndex = 60
	navBarHost.Parent = gui

	local navBar = Instance.new("Frame")
	navBar.Name = "NavBar"
	navBar.Size = UDim2.fromScale(1, 1)
	navBar.BorderSizePixel = 0
	navBar.ZIndex = 60
	navBar.Parent = navBarHost
	Theme.styleWoodPlanks(navBar, 0, Theme.COL_WOOD_DARK)
	local navTopTrim = Instance.new("Frame")
	navTopTrim.Size = UDim2.new(1, 0, 0, 3)
	navTopTrim.BackgroundColor3 = Color3.fromHex("#E2A84B")
	navTopTrim.BorderSizePixel = 0
	navTopTrim.ZIndex = 61
	navTopTrim.Parent = navBar

	local navRow = Instance.new("Frame")
	navRow.Name = "NavRow"
	navRow.Size = UDim2.fromScale(1, 1)
	navRow.BackgroundTransparency = 1
	navRow.ZIndex = 61
	navRow.Parent = navBar

	local navLayout = Instance.new("UIListLayout")
	navLayout.FillDirection = Enum.FillDirection.Horizontal
	navLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	navLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	navLayout.SortOrder = Enum.SortOrder.LayoutOrder
	navLayout.Padding = UDim.new(0, 6)
	navLayout.Parent = navRow

	local NAV_DEFS: { { tab: ModalsUI.ModalTab, img: string } } = {
		{ tab = "Hero", img = AssetIds.LOM_UI.NavHero },
		{ tab = "Pets", img = AssetIds.LOM_UI.NavPets },
		{ tab = "Skills", img = AssetIds.LOM_UI.NavSkills },
		{ tab = "Dungeons", img = AssetIds.LOM_UI.NavDungeons },
		{ tab = "Pass", img = AssetIds.LOM_UI.NavPass },
		{ tab = "Shop", img = AssetIds.LOM_UI.NavShop },
	}

	local navBadges: { [string]: Frame } = {}
	local navIconImgs: { [string]: { imgLabel: ImageLabel, defaultImg: string } } = {}
	local activeNavTab: string? = nil
	for idx, nd in NAV_DEFS do
		local b = Instance.new("TextButton")
		b.Name = `NavTab_{nd.tab}`
		b.LayoutOrder = idx
		b.Size = UDim2.fromScale(0.156, 0.96)
		b.BackgroundTransparency = 1
		b.Text = ""
		b.AutoButtonColor = false
		b.ZIndex = 62
		b.Parent = navRow

		local iconImg = Instance.new("ImageLabel")
		iconImg.AnchorPoint = Vector2.new(0.5, 0.5)
		iconImg.Position = UDim2.fromScale(0.5, 0.48)
		iconImg.Size = UDim2.fromOffset(56, 56)
		iconImg.BackgroundTransparency = 1
		iconImg.Image = nd.img
		iconImg.ScaleType = Enum.ScaleType.Fit
		iconImg.ZIndex = 64
		iconImg.Parent = b
		navIconImgs[nd.tab] = { imgLabel = iconImg, defaultImg = nd.img }

		local dot = Instance.new("Frame")
		dot.Size = UDim2.fromOffset(12, 12)
		dot.Position = UDim2.new(0.76, -4, 0, 2)
		dot.BackgroundColor3 = Theme.COL_RED_LIGHT
		dot.BorderSizePixel = 0
		dot.Visible = false
		dot.ZIndex = 66
		dot.Parent = b
		Theme.addCorner(dot, 99)
		Theme.addStroke(dot, Theme.COL_CREAM_TEXT, 1.5)
		navBadges[nd.tab] = dot

		b.MouseEnter:Connect(function()
			TweenService:Create(iconImg, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(62, 62) }):Play()
		end)
		b.MouseLeave:Connect(function()
			TweenService:Create(iconImg, TweenInfo.new(0.12), { Size = UDim2.fromOffset(56, 56) }):Play()
		end)
		b.MouseButton1Click:Connect(function()
			AudioFeedback.play("Click")
			if activeNavTab == nd.tab then
				ModalManager.closeAll()
			else
				modals.openTab(nd.tab)
			end
		end)
	end

	ModalManager.onStateChanged(function(_activeId, newNavTab)
		activeNavTab = newNavTab
		for tabKey, rec in navIconImgs do
			if newNavTab == tabKey and AssetIds.LOM_KIT and AssetIds.LOM_KIT.NavCloseOrb and AssetIds.LOM_KIT.NavCloseOrb ~= "" then
				rec.imgLabel.Image = AssetIds.LOM_KIT.NavCloseOrb
				local dot = navBadges[tabKey]
				if dot then
					dot.Visible = false
				end
			else
				rec.imgLabel.Image = rec.defaultImg
			end
		end
	end)

	-- === VERTICAL STACKED LOM GEAR COMPARISON CARD (IMG_4930) ===
	local compareCard = Instance.new("Frame")
	compareCard.Name = "CompareGearCard"
	compareCard.AnchorPoint = Vector2.new(0.5, 1)
	compareCard.Position = UDim2.fromScale(0.5, 0.775)
	compareCard.Size = UDim2.new(0.92, 0, 0, 312)
	compareCard.Visible = false
	compareCard.ZIndex = 30
	compareCard.Parent = lowerConsole
	local compareStroke = Theme.styleParchment(compareCard, 12, Theme.COL_GOLD_MAIN)

	local oldTag = Theme.makePillBadge(compareCard, "Équipement actuel", Theme.COL_WOOD_BOT, UDim2.fromOffset(12, 8), UDim2.fromOffset(132, 22))
	oldTag.ZIndex = 32
	local cmpOldBox = Instance.new("Frame")
	cmpOldBox.Position = UDim2.fromOffset(14, 34)
	cmpOldBox.Size = UDim2.new(1, -28, 0, 98)
	cmpOldBox.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
	cmpOldBox.ZIndex = 31
	cmpOldBox.Parent = compareCard
	Theme.addCorner(cmpOldBox, 10)
	Theme.addStroke(cmpOldBox, Theme.COL_WOOD_STROKE, 1.5)

	local cmpOldTile = Instance.new("Frame")
	cmpOldTile.Position = UDim2.fromOffset(10, 12)
	cmpOldTile.Size = UDim2.fromOffset(56, 56)
	cmpOldTile.ZIndex = 32
	cmpOldTile.Parent = cmpOldBox
	local cmpOldIcon = Instance.new("ImageLabel")
	cmpOldIcon.Size = UDim2.fromScale(0.86, 0.86)
	cmpOldIcon.Position = UDim2.fromScale(0.07, 0.07)
	cmpOldIcon.BackgroundTransparency = 1
	cmpOldIcon.ScaleType = Enum.ScaleType.Fit
	cmpOldIcon.ZIndex = 34
	cmpOldIcon.Parent = cmpOldTile
	local cmpOld = Theme.makeLabel(cmpOldBox, "Actuel: Vide", UDim2.new(1, -82, 1, -12), UDim2.fromOffset(74, 6), Theme.COL_INK_MUTED, 11, Enum.TextXAlignment.Left, false)
	cmpOld.TextYAlignment = Enum.TextYAlignment.Top
	cmpOld.ZIndex = 32

	local newCornerRibbon = Theme.makeLabel(compareCard, "NEW", UDim2.fromOffset(62, 22), UDim2.fromOffset(12, 138), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, true)
	newCornerRibbon.BackgroundColor3 = Theme.COL_RED_LIGHT
	newCornerRibbon.BackgroundTransparency = 0
	newCornerRibbon.ZIndex = 33
	Theme.addCorner(newCornerRibbon, 6)
	Theme.addStroke(newCornerRibbon, Theme.COL_RED_DARK, 1.5)

	local cmpTitle = Theme.makeLabel(compareCard, "▲ +0 PWR", UDim2.new(1, -96, 0, 24), UDim2.fromOffset(82, 137), Theme.COL_GREEN_DARK, 15, Enum.TextXAlignment.Left, true)
	cmpTitle.ZIndex = 33

	local cmpNewBox = Instance.new("Frame")
	cmpNewBox.Position = UDim2.fromOffset(14, 164)
	cmpNewBox.Size = UDim2.new(1, -28, 0, 92)
	cmpNewBox.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
	cmpNewBox.ZIndex = 31
	cmpNewBox.Parent = compareCard
	Theme.addCorner(cmpNewBox, 10)
	Theme.addStroke(cmpNewBox, Theme.COL_GOLD_MAIN, 1.8)

	local cmpNewTile = Instance.new("Frame")
	cmpNewTile.Position = UDim2.fromOffset(10, 12)
	cmpNewTile.Size = UDim2.fromOffset(56, 56)
	cmpNewTile.ZIndex = 32
	cmpNewTile.Parent = cmpNewBox
	local cmpNewIcon = Instance.new("ImageLabel")
	cmpNewIcon.Size = UDim2.fromScale(0.86, 0.86)
	cmpNewIcon.Position = UDim2.fromScale(0.07, 0.07)
	cmpNewIcon.BackgroundTransparency = 1
	cmpNewIcon.ScaleType = Enum.ScaleType.Fit
	cmpNewIcon.ZIndex = 34
	cmpNewIcon.Parent = cmpNewTile
	local cmpNew = Theme.makeLabel(cmpNewBox, "Nouveau", UDim2.new(1, -82, 1, -12), UDim2.fromOffset(74, 6), Theme.COL_INK_DARK, 11, Enum.TextXAlignment.Left, false)
	cmpNew.TextYAlignment = Enum.TextYAlignment.Top
	cmpNew.ZIndex = 32

	local smeltBtn = Theme.makeButton(compareCard, "Vendre", UDim2.new(0.45, 0, 0, 38), UDim2.new(0.035, 0, 1, -46), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 13)
	smeltBtn.ZIndex = 33
	local equipBtn = Theme.makeButton(compareCard, "Équiper", UDim2.new(0.45, 0, 0, 38), UDim2.new(0.515, 0, 1, -46), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 14)
	equipBtn.ZIndex = 33
	equipBtn.MouseButton1Click:Connect(function()
		sendAction("EquipPending")
	end)
	smeltBtn.MouseButton1Click:Connect(function()
		sendAction("SmeltPending")
	end)

	-- Responsive Desktop/Mobile LoM Shell & Safe-Area Updater
	local function updateResponsiveLayout()
		local cam = workspace.CurrentCamera
		local vp = if cam then cam.ViewportSize else Vector2.new(1280, 720)
		local insetY = GuiService:GetGuiInset().Y
		if vp.X <= 620 then
			local topPad = math.max(42, math.floor(insetY) + 4)
			loMShell.Size = UDim2.fromScale(1, 1)
			lowerConsole.Size = UDim2.fromScale(1, 1)
			navBarHost.Size = UDim2.fromScale(1, 0.094)
			topBar.Position = UDim2.fromOffset(6, topPad)
		else
			local shellW = math.clamp(math.floor(vp.X * 0.76), 540, 960)
			local consoleW = math.clamp(math.floor(vp.Y * 0.60), 440, 500)
			loMShell.Size = UDim2.new(0, shellW, 1, 0)
			lowerConsole.Size = UDim2.new(0, consoleW, 1, 0)
			navBarHost.Size = UDim2.new(0, consoleW, 0.094, 0)
			topBar.Position = UDim2.fromOffset(6, 8)
		end
	end
	updateResponsiveLayout()
	local camObj = workspace.CurrentCamera
	if camObj then
		camObj:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveLayout)
	end

	local offlineShown = false
	local toastSeq = 0

	local chanPillLbl = chanPill:FindFirstChildOfClass("TextLabel")
	local function pushChatMessage(channel: string, sender: string, text: string)
		table.insert(chatHistory, { channel = channel, sender = sender, text = text })
		if #chatHistory > 40 then
			table.remove(chatHistory, 1)
		end
		if chanPillLbl then
			chanPillLbl.Text = channel
		end
		chanPill.BackgroundColor3 = if channel == "Clan"
			then Color3.fromHex("#7C3AED")
			elseif channel == "Actualités" then Color3.fromHex("#D97706")
			else Color3.fromHex("#15803D")
		newsLbl.Text = `{sender} : {text}`
		if chatDrawer.Visible and channel == chatChan then
			rebuildChatMessages()
		end
	end

	showToast = function(text: string)
		if text == "" then
			return
		end
		pushChatMessage("Actualités", "Info", text)
		toastSeq += 1
		local mySeq = toastSeq
		toastLbl.Text = text
		toastLbl.Visible = true
		toastLbl.TextTransparency = 0
		task.delay(2.6, function()
			if toastSeq == mySeq then
				local tw = TweenService:Create(toastLbl, TweenInfo.new(0.25), { TextTransparency = 1 })
				tw:Play()
				tw.Completed:Connect(function()
					if toastSeq == mySeq then
						toastLbl.Visible = false
					end
				end)
			end
		end)
	end

	-- === Speed2x GamePass Showcase Modal (opened from HUD >> medallion) ===
	local speedOverlay = Instance.new("TextButton")
	speedOverlay.Name = "SpeedPassBackdrop"
	speedOverlay.Size = UDim2.fromScale(1, 1)
	speedOverlay.BackgroundColor3 = Color3.new(0, 0, 0)
	speedOverlay.BackgroundTransparency = 0.45
	speedOverlay.Text = ""
	speedOverlay.AutoButtonColor = false
	speedOverlay.Visible = false
	speedOverlay.ZIndex = 70
	speedOverlay.Parent = gui

	local speedWin = Instance.new("Frame")
	speedWin.Name = "SpeedPassModal"
	speedWin.AnchorPoint = Vector2.new(0.5, 0.5)
	speedWin.Position = UDim2.fromScale(0.5, 0.5)
	speedWin.Size = UDim2.fromOffset(430, 386)
	speedWin.Active = true
	speedWin.Visible = false
	speedWin.ZIndex = 72
	speedWin.Parent = gui
	Theme.styleParchment(speedWin, 14, Theme.COL_GOLD_MAIN)
	Theme.makeRibbonHeader(speedWin, "Vitesse de Combat x2", 74)

	local function closeSpeedModal()
		speedOverlay.Visible = false
		speedWin.Visible = false
		ModalManager.notifyClosed("SpeedPassModal")
	end
	speedOverlay.MouseButton1Click:Connect(closeSpeedModal)
	local speedCloseBtn = Theme.makeButton(speedWin, "X", UDim2.fromOffset(42, 42), UDim2.new(0.5, -21, 1, -18), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 18)
	speedCloseBtn.Name = "SpeedPassCloseBtn"
	speedCloseBtn.ZIndex = 76
	Theme.addCorner(speedCloseBtn, 99)
	speedCloseBtn.MouseButton1Click:Connect(closeSpeedModal)
	ModalManager.register("SpeedPassModal", function()
		speedOverlay.Visible = false
		speedWin.Visible = false
	end)

	local speedHero = Instance.new("Frame")
	speedHero.Position = UDim2.fromOffset(14, 34)
	speedHero.Size = UDim2.new(1, -28, 0, 142)
	speedHero.ClipsDescendants = true
	speedHero.ZIndex = 73
	speedHero.Parent = speedWin
	Theme.addCorner(speedHero, 12)
	Theme.addStroke(speedHero, Theme.COL_GOLD_DARK, 2)

	local speedHeroImg = Instance.new("ImageLabel")
	speedHeroImg.Size = UDim2.fromScale(1, 1)
	speedHeroImg.BackgroundTransparency = 1
	speedHeroImg.Image = AssetIds.SHOP_UI.SpeedCardBg
	speedHeroImg.ScaleType = Enum.ScaleType.Crop
	speedHeroImg.ZIndex = 73
	speedHeroImg.Parent = speedHero

	local speedHeroScrim = Instance.new("Frame")
	speedHeroScrim.Size = UDim2.fromScale(0.68, 1)
	speedHeroScrim.BackgroundColor3 = Color3.fromHex("#091534")
	speedHeroScrim.BorderSizePixel = 0
	speedHeroScrim.ZIndex = 74
	speedHeroScrim.Parent = speedHero
	local scrimGrad = Instance.new("UIGradient")
	scrimGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.14),
		NumberSequenceKeypoint.new(0.7, 0.42),
		NumberSequenceKeypoint.new(1, 1),
	})
	scrimGrad.Parent = speedHeroScrim

	local speedTitle = Theme.makeLabel(speedHero, "PASSE VITESSE x2", UDim2.fromOffset(220, 26), UDim2.fromOffset(14, 18), Theme.COL_GOLD_LIGHT, 18, Enum.TextXAlignment.Left, true)
	speedTitle.ZIndex = 75
	Theme.addTextOutline(speedTitle, Color3.fromHex("#090F26"), 1.8)
	local speedSub = Theme.makeLabel(speedHero, "Accélérez définitivement vos combats, boss et donjons !", UDim2.fromOffset(210, 44), UDim2.fromOffset(14, 48), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Left, false)
	speedSub.ZIndex = 75
	Theme.addTextOutline(speedSub, Color3.fromHex("#090F26"), 1.4)
	Theme.makePillBadge(speedHero, "POPULAIRE", Color3.fromHex("#D97706"), UDim2.fromOffset(14, 102), UDim2.fromOffset(92, 24)).ZIndex = 75

	local speedPerksBox = Instance.new("Frame")
	speedPerksBox.Position = UDim2.fromOffset(14, 186)
	speedPerksBox.Size = UDim2.new(1, -28, 0, 102)
	speedPerksBox.ZIndex = 73
	speedPerksBox.Parent = speedWin
	Theme.styleDarkCard(speedPerksBox, 10, Theme.COL_WOOD_STROKE)

	for pIdx, pLine in {
		"⚡ Vitesse d'attaque & animations x2 en Aventure",
		"⚔ Vagues, Boss et Donjons nettoyés 2x plus vite",
		"💎 Déblocage permanent sur votre compte Roblox",
	} do
		local pLbl = Theme.makeLabel(speedPerksBox, pLine, UDim2.new(1, -20, 0, 24), UDim2.fromOffset(12, 10 + (pIdx - 1) * 28), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Left, true)
		pLbl.ZIndex = 74
	end

	local speedDef = MonetizationConfig.GAMEPASSES.Speed2x
	local speedBuyRobuxBtn = Theme.makeRobuxButton(speedWin, tostring(speedDef.robux), UDim2.fromOffset(192, 46), UDim2.new(0, 14, 1, -76), false, "DÉJÀ ACTIF", true, 16)
	speedBuyRobuxBtn.ZIndex = 74
	speedBuyRobuxBtn.MouseButton1Click:Connect(function()
		closeSpeedModal()
		sendAction("PurchasePass", "Speed2x")
	end)

	local speedOwnedPill = Theme.makePillBadge(speedWin, "VITESSE x2 ACTIVE", Theme.COL_GREEN_DARK, UDim2.new(0, 14, 1, -76), UDim2.fromOffset(192, 46))
	speedOwnedPill.ZIndex = 74
	speedOwnedPill.Visible = false

	local speedPassesBtn = Theme.makeButton(speedWin, "Passes VIP", UDim2.fromOffset(192, 46), UDim2.new(1, -206, 1, -76), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_GOLD_DARK, 14)
	speedPassesBtn.ZIndex = 74
	speedPassesBtn.MouseButton1Click:Connect(function()
		closeSpeedModal()
		modals.openShopSubTab("Passes")
	end)

	updateSpeedPassModal = function()
		speedBuyRobuxBtn.Visible = not ownedSpeed2x
		speedOwnedPill.Visible = ownedSpeed2x
	end

	openSpeedPassModal = function()
		updateSpeedPassModal()
		ModalManager.openExclusive("SpeedPassModal")
		speedOverlay.Visible = true
		speedWin.Visible = true
	end

	local lastChallengeActive = false
	local function applyCombatTick(c: Types.CombatSnapshot)
		local isChallenge = c.mode ~= "Story"
		if isChallenge and c.countdownSeconds ~= nil then
			if not lastChallengeActive then
				ModalManager.closeAll()
			end
			lastChallengeActive = true
		elseif not isChallenge then
			lastChallengeActive = false
		end

		local hpRatio = math.clamp(c.heroHp / math.max(1, c.heroMaxHp), 0, 1)
		heroHpFill.Size = UDim2.fromScale(hpRatio, 1)
		heroHpTxt.Text = if c.heroShield > 0 then `PV {Theme.formatNum(c.heroHp)} (+{Theme.formatNum(c.heroShield)})` else `PV {Theme.formatNum(c.heroHp)}/{Theme.formatNum(c.heroMaxHp)}`

		if c.mode ~= "Story" then
			speedPassBtn.Visible = false
			if c.mode == "Dungeon" and c.dungeonId then
				local dDef = GameConfig.getDungeonDef(c.dungeonId)
				actLbl.Text = `DONJON • {if dDef then dDef.name else c.dungeonId} (P.{c.dungeonTier or 1})`
				exitDungeonBtn.Text = "QUITTER DONJON"
			else
				actLbl.Text = c.modeTitle or c.enemyName
				exitDungeonBtn.Text = "QUITTER DÉFI"
			end
			dotsRow.Visible = false
			challengeBossBtn.Visible = false
			exitDungeonBtn.Visible = true
			if c.bossTimeLeft then
				bossTimerLbl.Visible = true
				bossTimerLbl.Text = `{c.bossTimeLeft}s`
			else
				bossTimerLbl.Visible = false
			end
		else
			local biome = GameConfig.getBiomeDef(c.act)
			speedPassBtn.Visible = true
			actLbl.Text = `{c.actName} — {biome.name}`
			dotsRow.Visible = not c.bossWaiting
			challengeBossBtn.Visible = c.bossWaiting
			exitDungeonBtn.Visible = false
			for i, d in waveDots do
				if i < c.wave then
					d.BackgroundColor3 = Theme.COL_GREEN_LIGHT
				elseif i == c.wave then
					d.BackgroundColor3 = Theme.COL_GOLD_LIGHT
				else
					d.BackgroundColor3 = Theme.COL_PARCHMENT_CARD
				end
			end
			bossSkullDot.ImageTransparency = if c.wave >= 5 then 0 else 0.15
			if c.isBoss and c.bossTimeLeft then
				bossTimerLbl.Visible = true
				bossTimerLbl.Text = `{c.bossTimeLeft}s`
			else
				bossTimerLbl.Visible = false
			end
		end

		for _, s in skillSlots do
			local skId = s.btn:GetAttribute("SkillId")
			if typeof(skId) == "string" and skId ~= "" then
				local cd = c.skillCooldowns[skId] or 0
				s.cdVeil.Visible = (cd > 0)
				s.lbl.Text = if cd > 0 then `{cd}s` else ""
			end
		end
	end

	local lastHeroLevel: number? = nil
	local lastPendingGearId: string? = nil

	local function playLampRevealVfx(item: Types.GearItem)
		local rInfo = GameConfig.RARITIES[item.rarity]
		local rCol = rInfo.color
		local gearIconId = AssetIds.getGearIcon(item.slot, rInfo.order)

		-- Lamp bounce reaction
		TweenService:Create(lampImg, TweenInfo.new(0.10, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(146, 88),
		}):Play()
		task.delay(0.11, function()
			if lampImg.Parent then
				TweenService:Create(lampImg, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Size = UDim2.fromOffset(132, 80),
				}):Play()
			end
		end)

		-- 3 layered rarity-colored genie smoke plumes rising from the lamp spout
		local puffSpecs = {
			{ startX = 0.50, endX = 0.50, startW = 100, endW = 290, rot = -12, dur = 0.62, delay = 0 },
			{ startX = 0.48, endX = 0.42, startW = 90, endW = 250, rot = 18, dur = 0.78, delay = 0.05 },
			{ startX = 0.52, endX = 0.58, startW = 90, endW = 250, rot = -20, dur = 0.86, delay = 0.10 },
		}
		for _, pf in puffSpecs do
			task.delay(pf.delay, function()
				if not loMShell.Parent then
					return
				end
				local cloud = Instance.new("ImageLabel")
				cloud.AnchorPoint = Vector2.new(0.5, 0.5)
				cloud.Position = UDim2.fromScale(pf.startX, 0.72)
				cloud.Size = UDim2.fromOffset(pf.startW, math.floor(pf.startW * 0.5))
				cloud.BackgroundTransparency = 1
				cloud.Image = AssetIds.VFX.MagicSmoke
				cloud.ImageColor3 = rCol
				cloud.ImageTransparency = 0.08
				cloud.Rotation = 0
				cloud.ScaleType = Enum.ScaleType.Fit
				cloud.ZIndex = 34
				cloud.Parent = loMShell

				local cTw = TweenService:Create(cloud, TweenInfo.new(pf.dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Size = UDim2.fromOffset(pf.endW, math.floor(pf.endW * 0.48)),
					Position = UDim2.fromScale(pf.endX, 0.61),
					Rotation = pf.rot,
					ImageTransparency = 1,
				})
				cTw:Play()
				cTw.Completed:Connect(function()
					cloud:Destroy()
				end)
			end)
		end

		-- Rarity aura flash + emerging gear showcase orb with rarity name ribbon
		local revealWrap = Instance.new("Frame")
		revealWrap.AnchorPoint = Vector2.new(0.5, 0.5)
		revealWrap.Position = UDim2.fromScale(0.50, 0.71)
		revealWrap.Size = UDim2.fromOffset(56, 56)
		revealWrap.BackgroundTransparency = 1
		revealWrap.ZIndex = 35
		revealWrap.Parent = loMShell

		local orb = Instance.new("Frame")
		orb.AnchorPoint = Vector2.new(0.5, 0.5)
		orb.Position = UDim2.fromScale(0.5, 0.45)
		orb.Size = UDim2.fromOffset(64, 64)
		orb.ZIndex = 35
		orb.Parent = revealWrap
		Theme.styleRarityTile(orb, rCol, 12, true)
		Theme.addStroke(orb, rCol, 3)

		local gImg = Instance.new("ImageLabel")
		gImg.AnchorPoint = Vector2.new(0.5, 0.5)
		gImg.Position = UDim2.fromScale(0.5, 0.5)
		gImg.Size = UDim2.fromScale(0.84, 0.84)
		gImg.BackgroundTransparency = 1
		gImg.Image = gearIconId
		gImg.ScaleType = Enum.ScaleType.Fit
		gImg.ZIndex = 36
		gImg.Parent = orb

		local badge = Instance.new("Frame")
		badge.AnchorPoint = Vector2.new(0.5, 0)
		badge.Position = UDim2.new(0.5, 0, 1, 4)
		badge.Size = UDim2.fromOffset(144, 24)
		badge.BackgroundColor3 = Color3.fromHex("#1F120C")
		badge.ZIndex = 37
		badge.Parent = orb
		Theme.addCorner(badge, 8)
		Theme.addStroke(badge, rCol, 1.8)

		local badgeLbl = Theme.makeLabel(badge, string.upper(rInfo.name), UDim2.fromScale(1, 1), UDim2.new(), rCol, 11, Enum.TextXAlignment.Center, true)
		badgeLbl.ZIndex = 38
		Theme.addTextOutline(badgeLbl, Color3.fromHex("#0F0805"), 1.6)

		local oTw = TweenService:Create(revealWrap, TweenInfo.new(0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.fromScale(0.50, 0.57),
			Size = UDim2.fromOffset(72, 72),
		})
		oTw:Play()

		if rInfo.order >= 4 then
			AudioFeedback.play("RareDrop")
		end

		task.delay(0.90, function()
			if not revealWrap.Parent then
				return
			end
			TweenService:Create(orb, TweenInfo.new(0.24), { BackgroundTransparency = 1 }):Play()
			TweenService:Create(gImg, TweenInfo.new(0.24), { ImageTransparency = 1 }):Play()
			TweenService:Create(badge, TweenInfo.new(0.24), { BackgroundTransparency = 1 }):Play()
			TweenService:Create(badgeLbl, TweenInfo.new(0.24), { TextTransparency = 1 }):Play()
			local fadeTw = TweenService:Create(revealWrap, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.fromScale(0.50, 0.53),
			})
			fadeTw:Play()
			fadeTw.Completed:Connect(function()
				revealWrap:Destroy()
			end)
		end)
	end

	local function applyFullState(state: Types.ClientStateSnapshot, toast: string?)
		latestHUDState = state
		local p = state.profile
		if lastHeroLevel ~= nil and p.level > lastHeroLevel then
			AudioFeedback.play("RareDrop")
			stage2d.playRarityCinematic(`NIVEAU {p.level}`, Theme.COL_GOLD_LIGHT, "Stats du Héros augmentées !")
		end
		lastHeroLevel = p.level
		local clsDef = GameConfig.getClassDef(p.heroClass or "novice")
		lvBadge.Text = `Niv.{p.level}`
		pwrLbl.Text = `{clsDef.name}  |  ⚔ {Theme.formatNum(state.stats.power)}`
		heroAvatarImg.Image = if p.wardrobe and p.wardrobe.bodyStyle ~= "Auto"
			then ((AssetIds.HERO_CLASSES and AssetIds.HERO_CLASSES[p.wardrobe.bodyStyle]) or AssetIds.getHeroClassSprite(p.heroClass or "novice", clsDef.branch))
			else AssetIds.getHeroClassSprite(p.heroClass or "novice", clsDef.branch)

		local xpNeed = math.max(1, state.xpNeeded or 120)
		heroXpFill.Size = UDim2.fromScale(math.clamp(p.xp / xpNeed, 0, 1), 1)

		goldLbl.Text = Theme.formatNum(p.gold)
		ticketsLbl.Text = `{p.petTickets + p.skillTickets}`
		gemsLbl.Text = Theme.formatNum(p.gems)

		lampCountPill.Text = tostring(p.lanternCharges)
		lampLvTagBtn.Text = tostring(p.lanternLevel)
		if state.lastAutoSmelt then
			spawnLampSmeltPopups(state.lastAutoSmelt.gold, state.lastAutoSmelt.xp)
		end
		if p.lanternLevel >= GameConfig.MAX_LANTERN_LEVEL then
			lanternTopLbl.Text = `LAMPE MAX`
			lanternSubLbl.Text = `Niv.{GameConfig.MAX_LANTERN_LEVEL}`
			lanternBarFill.Size = UDim2.fromScale(1, 1)
		else
			local readyStep = state.lanternStepForges >= state.lanternForgesPerStep and p.gold >= state.lanternGoldPerStep
			lanternTopLbl.Text = `LAMPE {p.lanternLevel} ({state.lanternStep}/{state.lanternStepsRequired})`
			lanternSubLbl.Text = `{state.lanternStepForges}/{state.lanternForgesPerStep} • {Theme.formatNum(state.lanternGoldPerStep)} Or`
			lanternBarFill.Size = UDim2.fromScale(math.clamp(state.lanternStepForges / math.max(1, state.lanternForgesPerStep), 0, 1), 1)
			lanternBarFill.BackgroundColor3 = if readyStep then Theme.COL_GREEN_LIGHT else Theme.COL_GOLD_LIGHT
			lanternBarReadyStroke.Color = if readyStep then Theme.COL_GREEN_LIGHT else Theme.COL_GOLD_DARK
		end

		local afCfg = p.autoForgeConfig
		local batchTag = if afCfg and afCfg.batchCount > 1 then ` x{afCfg.batchCount}` else ""
		autoForgeLbl.Text = if p.autoForgeEnabled then `Auto ON{batchTag}` else `Auto OFF{batchTag}`
		autoGlowRing.Visible = p.autoForgeEnabled

		local filtOrd = if afCfg then afCfg.minRarityOrder else (p.autoSellBelowOrder or 3)
		filtOrd = math.clamp(filtOrd, 1, #GameConfig.GEAR_RARITY_ORDER)
		local filtName = GameConfig.RARITIES[GameConfig.GEAR_RARITY_ORDER[filtOrd]].name
		filterLbl.Text = `{filtName}+`
		autoSkillLbl.Text = if p.autoSkillEnabled then "AUTO\nON" else "AUTO\nOFF"
		artMedImg.Image = (p.equippedArtifact and AssetIds.ARTIFACTS and AssetIds.ARTIFACTS[p.equippedArtifact]) or AssetIds.UI_ICONS.ArtifactIce

		-- Update 5 Skill Medallions
		for i, s in skillSlots do
			local locked = i > state.unlockedSkillSlots
			local skId = p.equippedSkills[i]
			if locked then
				s.btn:SetAttribute("SkillId", "")
				s.iconHolder:ClearAllChildren()
				s.lastSkillId = "__LOCK__"
				s.cdVeil.Visible = true
				s.lockImg.Visible = true
				s.lbl.Text = ""
				s.stroke.Color = Theme.COL_WOOD_DARK
			elseif skId then
				local def = GameConfig.getSkillDef(skId)
				s.btn:SetAttribute("SkillId", skId)
				s.lockImg.Visible = false
				local rCol = if def then GameConfig.RARITIES[def.rarity].color else Theme.COL_GOLD_MAIN
				s.stroke.Color = rCol
				s.stroke.Thickness = 2.6
				if s.lastSkillId ~= skId then
					s.lastSkillId = skId
					s.iconHolder:ClearAllChildren()
					if def then
						ArtIcons.build(s.iconHolder, def.kind, UDim2.fromOffset(34, 34), UDim2.fromScale(0.5, 0.5), Color3.fromHex(def.colorHex), 21)
					end
				end
				local cd = state.combat.skillCooldowns[skId] or 0
				s.cdVeil.Visible = (cd > 0)
				s.lbl.Text = if cd > 0 then `{cd}s` else ""
				for _, ch in s.iconHolder:GetDescendants() do
					if ch:IsA("ImageLabel") then
						ch.ImageTransparency = if cd > 0 then 0.35 else 0
					end
				end
			else
				s.btn:SetAttribute("SkillId", "")
				s.iconHolder:ClearAllChildren()
				s.lastSkillId = ""
				s.cdVeil.Visible = false
				s.lockImg.Visible = false
				s.lbl.Text = "+"
				s.stroke.Color = Theme.COL_GOLD_DARK
			end
		end

		-- Update 10 Square Equipment Slots
		for _, slot in GameConfig.SLOTS do
			local ui = gearSlots[slot]
			if not ui then
				continue
			end
			local item = p.equipped[slot]
			ui.iconHolder:Destroy()
			local order = if item then GameConfig.RARITIES[item.rarity].order else 1
			local imgAsset = AssetIds.getGearIcon(slot, order)
			ui.slotLbl.Text = GameConfig.SLOT_INFO[slot].label
			if item then
				local rInfo = GameConfig.RARITIES[item.rarity]
				ui.stroke = Theme.styleRarityTile(ui.card, rInfo.color, 8, true)
				ui.lvlBadge.Text = `Lv.{item.level}`
				ui.lvlBadge.Visible = true
				ui.slotLbl.Visible = false
			else
				ui.stroke = Theme.styleRarityTile(ui.card, Theme.COL_WOOD_STROKE, 8, false)
				ui.lvlBadge.Visible = false
				ui.slotLbl.Visible = true
			end

			if imgAsset ~= "" then
				local img = Instance.new("ImageLabel")
				img.AnchorPoint = Vector2.new(0.5, 0.5)
				img.Size = UDim2.fromScale(0.76, 0.74)
				img.Position = UDim2.fromScale(0.5, if item then 0.44 else 0.40)
				img.BackgroundTransparency = 1
				img.Image = imgAsset
				img.ImageTransparency = if item then 0 else 0.60
				img.ScaleType = Enum.ScaleType.Fit
				img.ZIndex = 15
				img.Parent = ui.card
				ui.iconHolder = img :: any
			else
				local col = if item then GameConfig.RARITIES[item.rarity].color else Theme.COL_INK_MUTED
				ui.iconHolder = Theme.makeVectorIcon(ui.card, slot, UDim2.fromScale(0.68, 0.68), UDim2.fromScale(0.5, 0.44), col)
				ui.iconHolder.ZIndex = 15
			end
		end

		-- Update 4 Special Slots (Artéfact, Monture, Ailes, Aura) with warm embossed silhouettes when empty
		local function addSilhouette(holder: Frame, assetId: string)
			local sImg = Instance.new("ImageLabel")
			sImg.Size = UDim2.fromScale(0.90, 0.90)
			sImg.Position = UDim2.fromScale(0.05, 0.05)
			sImg.BackgroundTransparency = 1
			sImg.Image = assetId
			sImg.ImageTransparency = 0.22
			sImg.ScaleType = Enum.ScaleType.Fit
			sImg.ZIndex = 16
			sImg.Parent = holder
		end
		for _, ss in specialSlots do
			ss.holder:ClearAllChildren()
			if ss.key == "Artifact" then
				local aDef = if p.equippedArtifact then GameConfig.getArtifactDef(p.equippedArtifact) else nil
				if aDef then
					local im = Instance.new("ImageLabel")
					im.Size = UDim2.fromScale(1, 1)
					im.BackgroundTransparency = 1
					im.Image = (AssetIds.ARTIFACTS and AssetIds.ARTIFACTS[aDef.id]) or AssetIds.UI_ICONS.ArtifactIce
					im.ScaleType = Enum.ScaleType.Fit
					im.ZIndex = 16
					im.Parent = ss.holder
					ss.lbl.Visible = false
					ss.stroke = Theme.styleRarityTile(ss.tile, GameConfig.RARITIES[aDef.rarity].color, 7, true)
				else
					addSilhouette(ss.holder, AssetIds.LOM_UI.SilArtifact)
					ss.lbl.Visible = true
					ss.stroke = Theme.styleRarityTile(ss.tile, Theme.COL_WOOD_STROKE, 7, false)
				end
			elseif ss.key == "Mount" then
				local def = if p.equippedMountSkin then GameConfig.getMountSkinDef(p.equippedMountSkin) else nil
				if def then
					AnimeRenderer.buildMountVisual(ss.holder, def, 16)
					ss.lbl.Visible = false
					ss.stroke = Theme.styleRarityTile(ss.tile, GameConfig.RARITIES[def.rarity].color, 7, true)
				else
					addSilhouette(ss.holder, AssetIds.LOM_UI.SilMount)
					ss.lbl.Visible = true
					ss.stroke = Theme.styleRarityTile(ss.tile, Theme.COL_WOOD_STROKE, 7, false)
				end
			elseif ss.key == "Wing" then
				local def = if p.equippedWingSkin then GameConfig.getWingSkinDef(p.equippedWingSkin) else nil
				if def then
					AnimeRenderer.buildWingVisual(ss.holder, def, 16)
					ss.lbl.Visible = false
					ss.stroke = Theme.styleRarityTile(ss.tile, GameConfig.RARITIES[def.rarity].color, 7, true)
				else
					addSilhouette(ss.holder, AssetIds.LOM_UI.SilWings)
					ss.lbl.Visible = true
					ss.stroke = Theme.styleRarityTile(ss.tile, Theme.COL_WOOD_STROKE, 7, false)
				end
			else
				local def = if p.equippedHeroAura then GameConfig.getHeroAuraDef(p.equippedHeroAura) else nil
				if def then
					AnimeRenderer.buildHeroAuraVisual(ss.holder, def, 16)
					ss.lbl.Visible = false
					ss.stroke = Theme.styleRarityTile(ss.tile, GameConfig.RARITIES[def.rarity].color, 7, true)
				else
					addSilhouette(ss.holder, AssetIds.UI_ICONS.AuraSlot or AssetIds.LOM_UI.SilAura)
					ss.lbl.Visible = true
					ss.stroke = Theme.styleRarityTile(ss.tile, Theme.COL_WOOD_STROKE, 7, false)
				end
			end
		end

		-- Update Guided Quest Card + Live Progress Fill
		local q = state.quest
		questCanClaim = q.totalClaimable > 0
		questBadge.Visible = q.totalClaimable > 0
		questBadgeLbl.Text = `{q.totalClaimable}`
		questTitleLbl.Text = q.label
		local qRatio = math.clamp(q.current / math.max(1, q.target), 0, 1)
		questProgBarFill.Size = UDim2.fromScale(qRatio, 1)
		if q.totalClaimable > 0 then
			questStroke.Color = Theme.COL_GREEN_LIGHT
			questProgBarFill.Size = UDim2.fromScale(1, 1)
			questProgLbl.Text = `RÉCOLTER ({q.totalClaimable}) !`
			questProgLbl.TextColor3 = Theme.COL_GREEN_LIGHT
		else
			questStroke.Color = Color3.fromHex("#6B533E")
			questProgLbl.Text = `{q.current}/{q.target} • {q.rewardText}`
			questProgLbl.TextColor3 = Theme.COL_GOLD_LIGHT
		end

		-- Notification Red Dots
		local petUpgradeReady = false
		for _, entry in p.ownedPets do
			if entry.copies >= GameConfig.getCopiesRequiredForLevel(entry.level) then
				petUpgradeReady = true
				break
			end
		end
		navBadges.Pets.Visible = (petUpgradeReady or p.petTickets >= 10) and activeNavTab ~= "Pets"
		local skUpgradeReady = false
		for _, entry in p.ownedSkills do
			if entry.copies >= GameConfig.getCopiesRequiredForLevel(entry.level) then
				skUpgradeReady = true
				break
			end
		end
		navBadges.Skills.Visible = (skUpgradeReady or p.skillTickets >= 10) and activeNavTab ~= "Skills"
		local anyPassReady = false
		for _, td in GameConfig.BATTLE_PASS_TIERS do
			if p.passXp >= td.xpRequired and not p.claimedFreePass[tostring(td.tier)] then
				anyPassReady = true
				break
			end
		end
		local canPromote = false
		for _, c in GameConfig.getAvailablePromotions(p.heroClass or "novice", p.level) do
			if p.gold >= c.goldCost then
				canPromote = true
				break
			end
		end
		navBadges.Hero.Visible = canPromote and activeNavTab ~= "Hero"
		navBadges.Pass.Visible = anyPassReady and activeNavTab ~= "Pass"
		navBadges.Shop.Visible = ((p.lastDailyGiftDay or 0) ~= math.floor(os.time() / 86400)) and activeNavTab ~= "Shop"
		manorDot.Visible = ManorConfig.countReadyCrops(p.manor) > 0
		relicsDot.Visible = p.relics ~= nil and p.relics.shards >= RelicConfig.UNLOCK_COST
		local todayUtc = math.floor(os.time() / 86400)
		arenaDot.Visible = (p.arena ~= nil and (p.arena.tickets >= ArenaRaidConfig.MAX_ARENA_TICKETS or p.arena.lastChestDay ~= todayUtc)) or (p.raid ~= nil and p.raid.attemptsLeft > 0)
		clanDot.Visible = p.clan ~= nil and ((p.clan.checkedInDay ~= todayUtc) or (p.clan.bossAttemptsLeft > 0))
		clawDot.Visible = ((state.freeGachaSkillLeft or 0) + (state.freeGachaPetLeft or 0)) > 0 or p.skillTickets >= 15 or p.petTickets >= 15
		voyageDot.Visible = p.voyage ~= nil and ((p.voyage.lastDailyDay ~= todayUtc) or (p.voyage.coords > 0))
		leftDrawerUI.update(state)

		-- Vertical Stacked LoM Gear Comparison Card (IMG_4930) + Genie Smoke Reveal
		if p.pendingGear then
			local ng = p.pendingGear
			local rInfo = GameConfig.RARITIES[ng.rarity]
			if ng.id ~= lastPendingGearId then
				lastPendingGearId = ng.id
				playLampRevealVfx(ng)
			end
			local cur = p.equipped[ng.slot]
			compareStroke.Color = rInfo.color
			Theme.styleRarityTile(cmpNewTile, rInfo.color, 9, true)
			cmpNewIcon.Image = AssetIds.getGearIcon(ng.slot, rInfo.order)
			if cur then
				local cr = GameConfig.RARITIES[cur.rarity]
				Theme.styleRarityTile(cmpOldTile, cr.color, 9, true)
				cmpOldIcon.Image = AssetIds.getGearIcon(cur.slot, cr.order)
			else
				Theme.styleRarityTile(cmpOldTile, Theme.COL_WOOD_STROKE, 9, false)
				cmpOldIcon.Image = AssetIds.getGearIcon(ng.slot, 1)
			end
			local function formatSubLine(it: Types.GearItem): string
				if it.subStats and #it.subStats > 0 then
					local parts: { string } = {}
					for _, st in it.subStats do
						table.insert(parts, `{GameConfig.getSubStatLabel(st.stat)} +{st.value}%`)
					end
					return table.concat(parts, " • ")
				end
				return `Crit +{it.critPct}% • Combo +{it.comboPct}%`
			end
			local function statMark(newVal: number, oldVal: number): string
				if newVal > oldVal then
					return " ▲"
				elseif newVal < oldVal then
					return " ▼"
				end
				return ""
			end
			cmpOld.Text = if cur
				then `{cur.name} [{GameConfig.RARITIES[cur.rarity].name}] Niv.{cur.level}\nPV {Theme.formatNum(cur.hp)}  •  ATQ {Theme.formatNum(cur.atk)}  •  DEF {Theme.formatNum(cur.def)}\n{formatSubLine(cur)}`
				else `(Emplacement {GameConfig.SLOT_INFO[ng.slot].label} vide)`
			local delta = if cur then ng.power - cur.power else ng.power
			local arrow = if delta >= 0 then `▲ +{Theme.formatNum(delta)} PWR` else `▼ {Theme.formatNum(delta)} PWR`
			cmpTitle.Text = arrow
			cmpTitle.TextColor3 = if delta >= 0 then Theme.COL_GREEN_DARK else Theme.COL_RED_DARK
			local cHp = if cur then cur.hp else 0
			local cAtk = if cur then cur.atk else 0
			local cDef = if cur then cur.def else 0
			cmpNew.Text = `{ng.name} [{rInfo.name}] Niv.{ng.level}\nPV {Theme.formatNum(ng.hp)}{statMark(ng.hp, cHp)}  •  ATQ {Theme.formatNum(ng.atk)}{statMark(ng.atk, cAtk)}  •  DEF {Theme.formatNum(ng.def)}{statMark(ng.def, cDef)}\n{formatSubLine(ng)}`
			smeltBtn.Text = `Vendre (+{Theme.formatNum(rInfo.smeltGold)} Or)`
			compareCard.Visible = true
		else
			compareCard.Visible = false
		end

		if state.offlineReward and not offlineShown then
			offlineShown = true
			modals.showOffline(state.offlineReward.seconds, state.offlineReward.gold, state.offlineReward.lanternCharges)
		end

		applyCombatTick(state.combat)
		modals.update(state)
		lanternModals.update(state)
		wardrobeArt.update(state)
		manorUI.update(state)
		relicsUI.update(state)
		arenaRaidUI.update(state)
		clanUI.update(state)
		clawUI.update(state)
		voyageUI.update(state)
		awakenUI.update(state)
		luckyUI.update(state)
		worldBossUI.update(state)
		local le = state.profile.luckyEvent
		local luckyReady = if le then le.tokens > 0 else false
		if not luckyReady and le then
			for _, lq in LuckyEventConfig.QUESTS do
				if not (le.claimedQuests and le.claimedQuests[lq.id]) then
					local prog = if lq.trackKey == "login"
						then 1
						elseif lq.trackKey == "forges" then state.profile.statsTracker.forges
						elseif lq.trackKey == "skillPulls" then state.profile.statsTracker.skillPulls
						elseif lq.trackKey == "petPulls" then state.profile.statsTracker.petPulls
						elseif lq.trackKey == "kills" then state.profile.statsTracker.kills
						else state.profile.statsTracker.dungeonClears
					if prog >= lq.target then
						luckyReady = true
						break
					end
				end
			end
		end
		luckyDot.Visible = luckyReady
		ownedSpeed2x = (p.ownedPasses ~= nil and p.ownedPasses.Speed2x == true)
		speedBadgeLbl.Text = if ownedSpeed2x then "x2" else "x1"
		speedBadgeBg.BackgroundColor3 = if ownedSpeed2x then Theme.COL_GREEN_DARK else Color3.fromHex("#3B2114")
		updateSpeedPassModal()
		if toast and toast ~= "" then
			showToast(toast)
		end
	end

	return {
		applyFullState = applyFullState,
		applyCombatTick = applyCombatTick,
		showToast = showToast,
		openTab = modals.openTab,
		pushChatMessage = pushChatMessage,
		stage = stage2d,
	}
end

return GameHUD
