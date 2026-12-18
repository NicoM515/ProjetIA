--!strict
-- Legend of Mushroom PvP Ranked Arena (IMG_4955) & Sanctuary of Eternity Daily Raid Boss UI

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local ArenaRaidConfig = require(Shared:WaitForChild("ArenaRaidConfig") :: ModuleScript)
local AssetIds = require(Shared:WaitForChild("AssetIds") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)
local AudioFeedback = require(script.Parent.AudioFeedback)
local ModalManager = require(script.Parent.ModalManager)
local Theme = require(script.Parent.Theme)

local ArenaRaidUI = {}

export type Controller = {
	open: (tab: ("Arena" | "Sanctuary")?) -> (),
	close: () -> (),
	update: (state: Types.ClientStateSnapshot) -> (),
}

local function formatClock(sec: number): string
	local s = math.max(0, math.floor(sec))
	local h = math.floor(s / 3600)
	local m = math.floor((s % 3600) / 60)
	local rem = s % 60
	return string.format("%02d:%02d:%02d", h, m, rem)
end

local function getHeroPortrait(heroClass: string): string
	if AssetIds.getHeroClassSprite then
		return AssetIds.getHeroClassSprite(heroClass)
	end
	return AssetIds.HERO
end

local function getRankBadgeImg(badgeKind: "Gold" | "Platinum"): string
	if badgeKind == "Platinum" then
		return AssetIds.ARENA_RAID.RankPlatinum or AssetIds.ARENA_RAID.TrophyIcon
	end
	return AssetIds.ARENA_RAID.RankGold or AssetIds.ARENA_RAID.TrophyIcon
end

local function getShopRewardIcon(kind: string): string
	if kind == "Shards" then
		return AssetIds.RELICS.Shard
	elseif kind == "Charges" then
		return AssetIds.PROPS.Lantern
	elseif kind == "PetTickets" then
		return AssetIds.UI_ICONS.PetTicket
	elseif kind == "SkillTickets" then
		return AssetIds.UI_ICONS.SkillTicket
	end
	return AssetIds.UI_ICONS.ArtifactIce
end

local LEADERBOARD_NPCS = {
	{ name = "ShroomGod", tier = "Légende I", pts = 2340, pwr = 18900000, badge = "Platinum" :: "Gold" | "Platinum" },
	{ name = "MyceliaFR", tier = "Diamant II", pts = 2040, pwr = 16400000, badge = "Platinum" :: "Gold" | "Platinum" },
	{ name = "KaelSpore", tier = "Platine I", pts = 1790, pwr = 15199200, badge = "Platinum" :: "Gold" | "Platinum" },
	{ name = "LumaChampi", tier = "Platine III", pts = 1680, pwr = 14652400, badge = "Platinum" :: "Gold" | "Platinum" },
	{ name = "BolexPrime", tier = "Platine V", pts = 1560, pwr = 10295900, badge = "Platinum" :: "Gold" | "Platinum" },
	{ name = "TruffleBlade", tier = "Or II", pts = 1420, pwr = 7420000, badge = "Gold" :: "Gold" | "Platinum" },
	{ name = "AmaniteX", tier = "Argent I", pts = 1240, pwr = 3210000, badge = "Gold" :: "Gold" | "Platinum" },
}

function ArenaRaidUI.mount(
	parentGui: ScreenGui,
	sendAction: (action: string, arg1: any?, arg2: any?) -> ()
): Controller
	local latestState: Types.ClientStateSnapshot? = nil
	local activeTab: "Arena" | "CrossServer" | "Sanctuary" = "Arena"

	local backdrop: Frame
	backdrop = ModalManager.makeDismissBackdrop(parentGui, "ArenaRaidBackdrop", 65, Color3.fromHex("#160E09"), 0.36, function()
		backdrop.Visible = false
		ModalManager.notifyClosed("ArenaRaidUI")
	end)

	local win = Instance.new("Frame")
	win.Name = "ArenaRaidWindow"
	win.AnchorPoint = Vector2.new(0.5, 0.5)
	win.Position = UDim2.fromScale(0.5, 0.5)
	win.Size = UDim2.fromScale(0.92, 0.85)
	win.Active = true
	win.ZIndex = 66
	win.Parent = backdrop
	Theme.styleWoodPlanks(win, 14, Theme.COL_GOLD_MAIN)
	local winMax = Instance.new("UISizeConstraint")
	winMax.MaxSize = Vector2.new(640, 680)
	winMax.Parent = win

	-- =========================================================================
	-- TAB 1 & 2 CONTAINER: RANKED ARENA (IMG_4955)
	-- =========================================================================
	local arenaPage = Instance.new("Frame")
	arenaPage.Name = "ArenaPage"
	arenaPage.Position = UDim2.fromOffset(6, 6)
	arenaPage.Size = UDim2.new(1, -12, 1, -62)
	arenaPage.BackgroundTransparency = 1
	arenaPage.ZIndex = 67
	arenaPage.Parent = win

	-- Top Boxing Ring Banner (IMG_4955)
	local ringBanner = Instance.new("Frame")
	ringBanner.Size = UDim2.new(1, 0, 0, 108)
	ringBanner.ClipsDescendants = true
	ringBanner.ZIndex = 68
	ringBanner.Parent = arenaPage
	Theme.addCorner(ringBanner, 12)
	Theme.addStroke(ringBanner, Theme.COL_WOOD_DARK, 2)

	local ringImg = Instance.new("ImageLabel")
	ringImg.Size = UDim2.fromScale(1, 1)
	ringImg.BackgroundTransparency = 1
	ringImg.Image = AssetIds.ARENA_RAID.BoxingRingBanner or AssetIds.ARENA_RAID.ArenaBanner
	ringImg.ScaleType = Enum.ScaleType.Crop
	ringImg.ZIndex = 68
	ringImg.Parent = ringBanner

	local titlePlaque = Instance.new("Frame")
	titlePlaque.AnchorPoint = Vector2.new(0.5, 0)
	titlePlaque.Position = UDim2.new(0.5, 0, 0, 8)
	titlePlaque.Size = UDim2.fromOffset(230, 32)
	titlePlaque.ZIndex = 70
	titlePlaque.Parent = ringBanner
	Theme.styleWood(titlePlaque, 10, Theme.COL_GOLD_LIGHT)
	local arenaTitleLbl = Theme.makeLabel(titlePlaque, "Match de qualification", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 14, Enum.TextXAlignment.Center, true)
	arenaTitleLbl.Font = Theme.FONT_DISPLAY
	arenaTitleLbl.ZIndex = 71

	local infoBtn = Theme.makeButton(ringBanner, "i", UDim2.fromOffset(28, 28), UDim2.new(1, -36, 0, 10), Theme.COL_PARCHMENT_TOP, Theme.COL_PARCHMENT_BOT, Theme.COL_WOOD_DARK, 14)
	infoBtn.Name = "ArenaInfoBtn"
	Theme.setDarkButtonText(infoBtn, true)
	infoBtn.ZIndex = 71
	Theme.addCorner(infoBtn, 99)

	-- Cross-server preview badge (shown only on Inter-serveurs tab)
	local crossBanner = Instance.new("Frame")
	crossBanner.AnchorPoint = Vector2.new(0.5, 1)
	crossBanner.Position = UDim2.new(0.5, 0, 1, -12)
	crossBanner.Size = UDim2.new(0.92, 0, 0, 26)
	crossBanner.BackgroundColor3 = Color3.fromHex("#28133D")
	crossBanner.Visible = false
	crossBanner.ZIndex = 70
	crossBanner.Parent = ringBanner
	Theme.addCorner(crossBanner, 8)
	Theme.addStroke(crossBanner, Theme.COL_GOLD_LIGHT, 1.4)
	Theme.makeLabel(crossBanner, "Tournoi Inter-Serveurs • Rang Or I requis pour se qualifier", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_GOLD_LIGHT, 11, Enum.TextXAlignment.Center, true).ZIndex = 71

	-- Purple Remaining Challenges Pennant + +3 Tickets Button
	local ticketBar = Instance.new("Frame")
	ticketBar.Position = UDim2.fromOffset(0, 96)
	ticketBar.Size = UDim2.new(1, 0, 0, 28)
	ticketBar.BackgroundTransparency = 1
	ticketBar.ZIndex = 71
	ticketBar.Parent = arenaPage

	local pennant = Instance.new("Frame")
	pennant.Size = UDim2.fromOffset(266, 26)
	pennant.BackgroundColor3 = Color3.fromHex("#7D42B5")
	pennant.ZIndex = 71
	pennant.Parent = ticketBar
	Theme.addCorner(pennant, 8)
	Theme.addStroke(pennant, Color3.fromHex("#431D6B"), 1.6)
	local ticketsLbl = Theme.makeLabel(pennant, "Chances de défi restantes : 10 / 10", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Center, true)
	ticketsLbl.ZIndex = 72
	Theme.addTextOutline(ticketsLbl, Color3.fromHex("#2D104D"), 1.5)

	local buyTicketBtn = Theme.makeButton(ticketBar, "+3 Tickets (50 💎)", UDim2.fromOffset(132, 26), UDim2.new(1, -134, 0, 0), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 11)
	buyTicketBtn.Name = "ArenaBuyTicketBtn"
	buyTicketBtn.ZIndex = 72
	buyTicketBtn.MouseButton1Click:Connect(function()
		sendAction("ArenaBuyTickets")
	end)

	-- Dark Wood Rival List Board (5 Parchment Cards, IMG_4955)
	local boardFrame = Instance.new("Frame")
	boardFrame.Position = UDim2.fromOffset(0, 127)
	boardFrame.Size = UDim2.new(1, 0, 1, -300)
	boardFrame.BackgroundColor3 = Color3.fromHex("#57351F")
	boardFrame.ZIndex = 68
	boardFrame.Parent = arenaPage
	Theme.addCorner(boardFrame, 12)
	Theme.addStroke(boardFrame, Theme.COL_WOOD_DARK, 2)

	local boardScroll = Instance.new("ScrollingFrame")
	boardScroll.Position = UDim2.fromOffset(6, 6)
	boardScroll.Size = UDim2.new(1, -12, 1, -12)
	boardScroll.BackgroundTransparency = 1
	boardScroll.BorderSizePixel = 0
	boardScroll.ScrollBarThickness = 4
	boardScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	boardScroll.CanvasSize = UDim2.new()
	boardScroll.ZIndex = 69
	boardScroll.Parent = boardFrame

	local boardLayout = Instance.new("UIListLayout")
	boardLayout.Padding = UDim.new(0, 5)
	boardLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	boardLayout.Parent = boardScroll

	type RivalRowUI = {
		portrait: ImageLabel,
		nameLbl: TextLabel,
		rankIcon: ImageLabel,
		tierLbl: TextLabel,
		lvPwrLbl: TextLabel,
		fightBtn: TextButton,
	}
	local rivalRows: { RivalRowUI } = {}

	for i = 1, 5 do
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, -4, 0, 54)
		card.ZIndex = 70
		card.Parent = boardScroll
		Theme.styleParchment(card, 10, Theme.COL_WOOD_DARK)

		local tile = Instance.new("Frame")
		tile.Position = UDim2.fromOffset(6, 5)
		tile.Size = UDim2.fromOffset(44, 44)
		tile.ZIndex = 71
		tile.Parent = card
		Theme.styleRarityTile(tile, Theme.COL_GOLD_MAIN, 8, true)

		local portrait = Instance.new("ImageLabel")
		portrait.AnchorPoint = Vector2.new(0.5, 0.5)
		portrait.Position = UDim2.fromScale(0.5, 0.5)
		portrait.Size = UDim2.fromScale(0.88, 0.88)
		portrait.BackgroundTransparency = 1
		portrait.ScaleType = Enum.ScaleType.Fit
		portrait.ZIndex = 72
		portrait.Parent = tile

		local nameLbl = Theme.makeLabel(card, "Shroomie", UDim2.fromOffset(122, 20), UDim2.fromOffset(58, 5), Theme.COL_INK_DARK, 12, Enum.TextXAlignment.Left, true)
		nameLbl.Font = Theme.FONT_DISPLAY
		nameLbl.ZIndex = 71

		local rankIcon = Instance.new("ImageLabel")
		rankIcon.Position = UDim2.fromOffset(184, 4)
		rankIcon.Size = UDim2.fromOffset(22, 22)
		rankIcon.BackgroundTransparency = 1
		rankIcon.Image = getRankBadgeImg("Platinum")
		rankIcon.ScaleType = Enum.ScaleType.Fit
		rankIcon.ZIndex = 72
		rankIcon.Parent = card

		local tierLbl = Theme.makeLabel(card, "Platine V", UDim2.new(1, -316, 0, 20), UDim2.fromOffset(210, 5), Color3.fromHex("#2563EB"), 12, Enum.TextXAlignment.Left, true)
		tierLbl.Font = Theme.FONT_DISPLAY
		tierLbl.ZIndex = 71

		local lvPwrLbl = Theme.makeLabel(card, "Lv.1 • ⚔ 1.0K", UDim2.new(1, -162, 0, 20), UDim2.fromOffset(58, 28), Color3.fromHex("#15803D"), 12, Enum.TextXAlignment.Left, true)
		lvPwrLbl.Font = Theme.FONT_DISPLAY
		lvPwrLbl.ZIndex = 71

		local fightBtn = Theme.makeButton(card, "Défier", UDim2.fromOffset(92, 34), UDim2.new(1, -100, 0.5, -17), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 13)
		fightBtn.Name = "ArenaFightBtn_" .. tostring(i)
		fightBtn.ZIndex = 72
		Theme.addCorner(fightBtn, 99)
		fightBtn.MouseButton1Click:Connect(function()
			sendAction("ArenaFight", i)
		end)

		table.insert(rivalRows, {
			portrait = portrait,
			nameLbl = nameLbl,
			rankIcon = rankIcon,
			tierLbl = tierLbl,
			lvPwrLbl = lvPwrLbl,
			fightBtn = fightBtn,
		})
	end

	-- Purple Rank Promotion Banner (IMG_4955)
	local promoCard = Instance.new("Frame")
	promoCard.Position = UDim2.new(0, 0, 1, -168)
	promoCard.Size = UDim2.new(1, 0, 0, 68)
	promoCard.BackgroundColor3 = Color3.fromHex("#6D4A94")
	promoCard.ZIndex = 69
	promoCard.Parent = arenaPage
	Theme.addCorner(promoCard, 12)
	Theme.addStroke(promoCard, Color3.fromHex("#3F2360"), 2)
	local promoGrad = Instance.new("UIGradient")
	promoGrad.Rotation = 90
	promoGrad.Color = ColorSequence.new(Color3.fromHex("#845EB0"), Color3.fromHex("#57387A"))
	promoGrad.Parent = promoCard

	local myTile = Instance.new("Frame")
	myTile.Position = UDim2.fromOffset(8, 10)
	myTile.Size = UDim2.fromOffset(48, 48)
	myTile.ZIndex = 70
	myTile.Parent = promoCard
	Theme.styleRarityTile(myTile, Theme.COL_GOLD_MAIN, 8, true)

	local myPortrait = Instance.new("ImageLabel")
	myPortrait.AnchorPoint = Vector2.new(0.5, 0.5)
	myPortrait.Position = UDim2.fromScale(0.5, 0.5)
	myPortrait.Size = UDim2.fromScale(0.88, 0.88)
	myPortrait.BackgroundTransparency = 1
	myPortrait.Image = AssetIds.HERO
	myPortrait.ScaleType = Enum.ScaleType.Fit
	myPortrait.ZIndex = 71
	myPortrait.Parent = myTile

	local curRankTitle = Theme.makeLabel(promoCard, "Rang actuel :", UDim2.fromOffset(102, 20), UDim2.fromOffset(64, 8), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Left, true)
	curRankTitle.ZIndex = 70

	local curRankBadge = Instance.new("ImageLabel")
	curRankBadge.Position = UDim2.fromOffset(166, 7)
	curRankBadge.Size = UDim2.fromOffset(22, 22)
	curRankBadge.BackgroundTransparency = 1
	curRankBadge.Image = getRankBadgeImg("Gold")
	curRankBadge.ScaleType = Enum.ScaleType.Fit
	curRankBadge.ZIndex = 71
	curRankBadge.Parent = promoCard

	local curTierLbl = Theme.makeLabel(promoCard, "Bronze I", UDim2.new(1, -248, 0, 20), UDim2.fromOffset(192, 8), Theme.COL_GOLD_LIGHT, 13, Enum.TextXAlignment.Left, true)
	curTierLbl.Font = Theme.FONT_DISPLAY
	curTierLbl.ZIndex = 70

	local promoHintLbl = Theme.makeLabel(promoCard, "Remportez 2 victoires ->", UDim2.fromOffset(180, 28), UDim2.fromOffset(64, 32), Color3.fromHex("#E2D4F4"), 10, Enum.TextXAlignment.Left, false)
	promoHintLbl.ZIndex = 70

	local nextRankBadge = Instance.new("ImageLabel")
	nextRankBadge.Position = UDim2.fromOffset(244, 35)
	nextRankBadge.Size = UDim2.fromOffset(22, 22)
	nextRankBadge.BackgroundTransparency = 1
	nextRankBadge.Image = getRankBadgeImg("Platinum")
	nextRankBadge.ScaleType = Enum.ScaleType.Fit
	nextRankBadge.ZIndex = 71
	nextRankBadge.Parent = promoCard

	local nextTierLbl = Theme.makeLabel(promoCard, "Argent V", UDim2.new(1, -326, 0, 22), UDim2.fromOffset(268, 35), Color3.fromHex("#93C5FD"), 12, Enum.TextXAlignment.Left, true)
	nextTierLbl.Font = Theme.FONT_DISPLAY
	nextTierLbl.ZIndex = 70

	local logBtn = Instance.new("ImageButton")
	logBtn.Name = "ArenaLogBtn"
	logBtn.AnchorPoint = Vector2.new(1, 0.5)
	logBtn.Position = UDim2.new(1, -8, 0.5, 0)
	logBtn.Size = UDim2.fromOffset(48, 48)
	logBtn.BackgroundTransparency = 1
	logBtn.Image = AssetIds.ARENA_RAID.BattleScroll or AssetIds.UI_ICONS.Quill
	logBtn.ScaleType = Enum.ScaleType.Fit
	logBtn.ZIndex = 71
	logBtn.Parent = promoCard

	-- Bottom Challenge Dock (IMG_4955: Rewards + Changer de Set + Coffre + Shop + Défi aléatoire + Classement)
	local dockFrame = Instance.new("Frame")
	dockFrame.Position = UDim2.new(0, 0, 1, -96)
	dockFrame.Size = UDim2.new(1, 0, 0, 96)
	dockFrame.BackgroundColor3 = Color3.fromHex("#472C1A")
	dockFrame.ZIndex = 68
	dockFrame.Parent = arenaPage
	Theme.addCorner(dockFrame, 12)
	Theme.addStroke(dockFrame, Theme.COL_WOOD_DARK, 1.8)

	local rewardBar = Instance.new("Frame")
	rewardBar.Position = UDim2.fromOffset(8, 5)
	rewardBar.Size = UDim2.new(1, -16, 0, 24)
	rewardBar.BackgroundColor3 = Color3.fromHex("#301D11")
	rewardBar.ZIndex = 69
	rewardBar.Parent = dockFrame
	Theme.addCorner(rewardBar, 99)

	Theme.makeLabel(rewardBar, "Récompenses :", UDim2.fromOffset(96, 24), UDim2.fromOffset(10, 0), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, true).ZIndex = 70

	local rewCoinIcon = Instance.new("ImageLabel")
	rewCoinIcon.Position = UDim2.fromOffset(108, 3)
	rewCoinIcon.Size = UDim2.fromOffset(18, 18)
	rewCoinIcon.BackgroundTransparency = 1
	rewCoinIcon.Image = AssetIds.ARENA_RAID.ArenaCoin
	rewCoinIcon.ScaleType = Enum.ScaleType.Fit
	rewCoinIcon.ZIndex = 70
	rewCoinIcon.Parent = rewardBar

	local rewCoinLbl = Theme.makeLabel(rewardBar, "+24", UDim2.fromOffset(40, 24), UDim2.fromOffset(129, 0), Theme.COL_GOLD_LIGHT, 11, Enum.TextXAlignment.Left, true)
	rewCoinLbl.ZIndex = 70

	local rewLampIcon = Instance.new("ImageLabel")
	rewLampIcon.Position = UDim2.fromOffset(172, 3)
	rewLampIcon.Size = UDim2.fromOffset(18, 18)
	rewLampIcon.BackgroundTransparency = 1
	rewLampIcon.Image = AssetIds.PROPS.Lantern
	rewLampIcon.ScaleType = Enum.ScaleType.Fit
	rewLampIcon.ZIndex = 70
	rewLampIcon.Parent = rewardBar

	local rewLampLbl = Theme.makeLabel(rewardBar, "+2", UDim2.fromOffset(32, 24), UDim2.fromOffset(192, 0), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, true)
	rewLampLbl.ZIndex = 70

	local myCoinsLbl = Theme.makeLabel(rewardBar, "Stock : 40 Pièces", UDim2.new(1, -234, 0, 24), UDim2.fromOffset(226, 0), Theme.COL_GOLD_LIGHT, 11, Enum.TextXAlignment.Right, true)
	myCoinsLbl.ZIndex = 70

	-- Row of 5 Action Controls
	local switchSetBtn = Theme.makeButton(dockFrame, "Changer\nSet 1", UDim2.fromOffset(74, 52), UDim2.fromOffset(8, 36), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 10)
	switchSetBtn.Name = "ArenaSwitchSetBtn"
	switchSetBtn.ZIndex = 70

	local chestBtn = Instance.new("ImageButton")
	chestBtn.Name = "ArenaChestBtn"
	chestBtn.Position = UDim2.fromOffset(88, 36)
	chestBtn.Size = UDim2.fromOffset(48, 48)
	chestBtn.BackgroundColor3 = Color3.fromHex("#301D11")
	chestBtn.Image = AssetIds.ARENA_RAID.RaidChest
	chestBtn.ScaleType = Enum.ScaleType.Fit
	chestBtn.ZIndex = 70
	chestBtn.Parent = dockFrame
	Theme.addCorner(chestBtn, 10)
	Theme.addStroke(chestBtn, Theme.COL_GOLD_MAIN, 1.5)
	chestBtn.MouseButton1Click:Connect(function()
		sendAction("ArenaClaimChest")
	end)

	local chestDot = Instance.new("Frame")
	chestDot.Position = UDim2.new(1, -10, 0, -2)
	chestDot.Size = UDim2.fromOffset(12, 12)
	chestDot.BackgroundColor3 = Theme.COL_RED_LIGHT
	chestDot.Visible = true
	chestDot.ZIndex = 72
	chestDot.Parent = chestBtn
	Theme.addCorner(chestDot, 99)
	Theme.addStroke(chestDot, Theme.COL_CREAM_TEXT, 1.4)

	local shopToggleBtn = Instance.new("ImageButton")
	shopToggleBtn.Name = "ArenaShopToggleBtn"
	shopToggleBtn.Position = UDim2.fromOffset(142, 36)
	shopToggleBtn.Size = UDim2.fromOffset(48, 48)
	shopToggleBtn.BackgroundColor3 = Color3.fromHex("#301D11")
	shopToggleBtn.Image = AssetIds.CLAN.Shop
	shopToggleBtn.ScaleType = Enum.ScaleType.Fit
	shopToggleBtn.ZIndex = 70
	shopToggleBtn.Parent = dockFrame
	Theme.addCorner(shopToggleBtn, 10)
	Theme.addStroke(shopToggleBtn, Theme.COL_GOLD_MAIN, 1.5)

	local randomFightBtn = Theme.makeButton(dockFrame, "⚔ Défi aléatoire", UDim2.new(1, -276, 0, 44), UDim2.fromOffset(198, 40), Color3.fromHex("#E2E8F0"), Color3.fromHex("#94A3B8"), Theme.COL_WOOD_DARK, 13)
	randomFightBtn.Name = "ArenaRandomFightBtn"
	randomFightBtn.TextColor3 = Theme.COL_INK_DARK
	randomFightBtn.ZIndex = 71
	Theme.addCorner(randomFightBtn, 99)
	randomFightBtn.MouseButton1Click:Connect(function()
		sendAction("ArenaRandomFight")
	end)

	local leaderBtn = Instance.new("ImageButton")
	leaderBtn.Name = "ArenaLeaderboardBtn"
	leaderBtn.Position = UDim2.new(1, -68, 0, 34)
	leaderBtn.Size = UDim2.fromOffset(58, 44)
	leaderBtn.BackgroundTransparency = 1
	leaderBtn.Image = AssetIds.ARENA_RAID.TrophyIcon
	leaderBtn.ScaleType = Enum.ScaleType.Fit
	leaderBtn.ZIndex = 70
	leaderBtn.Parent = dockFrame
	Theme.makeLabel(dockFrame, "Classement", UDim2.fromOffset(70, 14), UDim2.new(1, -74, 0, 78), Theme.COL_CREAM_TEXT, 9, Enum.TextXAlignment.Center, true).ZIndex = 71

	-- =========================================================================
	-- TAB 3: SANCTUARY OF ETERNITY RAID BOSS (IMG_4926 — preserved intact)
	-- =========================================================================
	local sanctuaryPage = Instance.new("ScrollingFrame")
	sanctuaryPage.Name = "SanctuaryPage"
	sanctuaryPage.Position = UDim2.fromOffset(8, 8)
	sanctuaryPage.Size = UDim2.new(1, -16, 1, -64)
	sanctuaryPage.BackgroundTransparency = 1
	sanctuaryPage.BorderSizePixel = 0
	sanctuaryPage.ScrollBarThickness = 5
	sanctuaryPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sanctuaryPage.CanvasSize = UDim2.new()
	sanctuaryPage.Visible = false
	sanctuaryPage.ZIndex = 67
	sanctuaryPage.Parent = win

	local sanctLayout = Instance.new("UIListLayout")
	sanctLayout.Padding = UDim.new(0, 8)
	sanctLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	sanctLayout.Parent = sanctuaryPage

	local bossCard = Instance.new("Frame")
	bossCard.Size = UDim2.new(1, -6, 0, 204)
	bossCard.ClipsDescendants = true
	bossCard.ZIndex = 68
	bossCard.Parent = sanctuaryPage
	Theme.addCorner(bossCard, 12)
	Theme.addStroke(bossCard, Theme.COL_GOLD_MAIN, 2.2)

	local bossBanner = Instance.new("ImageLabel")
	bossBanner.Size = UDim2.fromScale(1, 1)
	bossBanner.BackgroundTransparency = 1
	bossBanner.Image = AssetIds.ARENA_RAID.SanctuaryBanner
	bossBanner.ScaleType = Enum.ScaleType.Crop
	bossBanner.ZIndex = 68
	bossBanner.Parent = bossCard

	local timerPill = Instance.new("Frame")
	timerPill.Position = UDim2.fromOffset(10, 8)
	timerPill.Size = UDim2.fromOffset(186, 24)
	timerPill.BackgroundColor3 = Color3.fromHex("#1E120C")
	timerPill.BackgroundTransparency = 0.25
	timerPill.ZIndex = 70
	timerPill.Parent = bossCard
	Theme.addCorner(timerPill, 8)
	local timerLbl = Theme.makeLabel(timerPill, "⏳ Reset : 23:59:59", UDim2.fromScale(1, 1), UDim2.new(), Color3.fromHex("#A9F25E"), 11, Enum.TextXAlignment.Center, true)
	timerLbl.ZIndex = 71

	local modPill = Instance.new("Frame")
	modPill.Position = UDim2.new(0, 10, 1, -56)
	modPill.Size = UDim2.new(1, -20, 0, 24)
	modPill.BackgroundColor3 = Color3.fromHex("#2B162C")
	modPill.BackgroundTransparency = 0.22
	modPill.ZIndex = 70
	modPill.Parent = bossCard
	Theme.addCorner(modPill, 7)
	Theme.addStroke(modPill, Theme.COL_PURPLE_LIGHT, 1.4)
	local modLbl = Theme.makeLabel(modPill, "Faiblesse du jour : Dégâts de Compétence +25%", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, true)
	modLbl.ZIndex = 71

	local diffPill = Instance.new("Frame")
	diffPill.AnchorPoint = Vector2.new(0.5, 1)
	diffPill.Position = UDim2.new(0.5, 0, 1, -6)
	diffPill.Size = UDim2.fromOffset(156, 24)
	diffPill.ZIndex = 70
	diffPill.Parent = bossCard
	Theme.styleWood(diffPill, 10, Theme.COL_GOLD_MAIN)
	local diffLbl = Theme.makeLabel(diffPill, "Difficulté 1", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_GOLD_LIGHT, 12, Enum.TextXAlignment.Center, true)
	diffLbl.ZIndex = 71

	local velvetPanel = Instance.new("Frame")
	velvetPanel.Size = UDim2.new(1, -6, 0, 294)
	velvetPanel.BackgroundColor3 = Color3.fromHex("#642D30")
	velvetPanel.ZIndex = 68
	velvetPanel.Parent = sanctuaryPage
	Theme.addCorner(velvetPanel, 12)
	Theme.addStroke(velvetPanel, Theme.COL_GOLD_MAIN, 2)

	Theme.makeLabel(velvetPanel, "Dégâts maximaux d'éradication du jour", UDim2.new(1, -20, 0, 22), UDim2.fromOffset(10, 10), Theme.COL_GOLD_LIGHT, 13, Enum.TextXAlignment.Center, true).ZIndex = 69

	local dmgPill = Instance.new("Frame")
	dmgPill.AnchorPoint = Vector2.new(0.5, 0)
	dmgPill.Position = UDim2.new(0.5, 0, 0, 36)
	dmgPill.Size = UDim2.fromOffset(220, 32)
	dmgPill.BackgroundColor3 = Color3.fromHex("#3B1618")
	dmgPill.ZIndex = 69
	dmgPill.Parent = velvetPanel
	Theme.addCorner(dmgPill, 10)
	Theme.addStroke(dmgPill, Theme.COL_GOLD_DARK, 1.5)
	local bestDmgLbl = Theme.makeLabel(dmgPill, "0", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_GOLD_LIGHT, 18, Enum.TextXAlignment.Center, true)
	bestDmgLbl.Font = Theme.FONT_DISPLAY
	bestDmgLbl.ZIndex = 70

	local msGridHolder = Instance.new("Frame")
	msGridHolder.Position = UDim2.fromOffset(10, 78)
	msGridHolder.Size = UDim2.new(1, -20, 0, 122)
	msGridHolder.BackgroundColor3 = Color3.fromHex("#461D1F")
	msGridHolder.ZIndex = 69
	msGridHolder.Parent = velvetPanel
	Theme.addCorner(msGridHolder, 10)
	Theme.addStroke(msGridHolder, Color3.fromHex("#9E6434"), 1.5)

	local msInner = Instance.new("Frame")
	msInner.Position = UDim2.fromOffset(6, 6)
	msInner.Size = UDim2.new(1, -12, 1, -12)
	msInner.BackgroundTransparency = 1
	msInner.ZIndex = 69
	msInner.Parent = msGridHolder
	local msGrid = Instance.new("UIGridLayout")
	msGrid.CellSize = UDim2.fromScale(0.242, 1)
	msGrid.CellPadding = UDim2.fromScale(0.01, 0)
	msGrid.Parent = msInner

	local msWidgets: {
		{
			btn: TextButton,
			targetLbl: TextLabel,
			rewardLbl: TextLabel,
			statusLbl: TextLabel,
			stroke: UIStroke,
		}
	} = {}

	for i = 1, 4 do
		local box = Instance.new("TextButton")
		box.Name = "RaidMilestoneBtn_" .. tostring(i)
		box.BackgroundColor3 = Color3.fromHex("#2B1415")
		box.Text = ""
		box.ZIndex = 70
		box.Parent = msInner
		Theme.addCorner(box, 8)
		local st = Theme.addStroke(box, Theme.COL_WOOD_STROKE, 1.5)

		local cImg = Instance.new("ImageLabel")
		cImg.AnchorPoint = Vector2.new(0.5, 0)
		cImg.Position = UDim2.new(0.5, 0, 0, 6)
		cImg.Size = UDim2.fromOffset(44, 44)
		cImg.BackgroundTransparency = 1
		cImg.Image = AssetIds.ARENA_RAID.RaidChest
		cImg.ScaleType = Enum.ScaleType.Fit
		cImg.ZIndex = 71
		cImg.Parent = box

		local rewardLbl = Theme.makeLabel(box, "", UDim2.new(1, -6, 0, 16), UDim2.fromOffset(3, 52), Theme.COL_GOLD_LIGHT, 10, Enum.TextXAlignment.Center, true)
		rewardLbl.ZIndex = 71
		local targetLbl = Theme.makeLabel(box, "", UDim2.new(1, -6, 0, 16), UDim2.fromOffset(3, 70), Theme.COL_CREAM_TEXT, 9, Enum.TextXAlignment.Center, true)
		targetLbl.ZIndex = 71
		local statusLbl = Theme.makeLabel(box, "Verrouillé", UDim2.new(1, -8, 0, 18), UDim2.fromOffset(4, 88), Theme.COL_INK_MUTED, 9, Enum.TextXAlignment.Center, true)
		statusLbl.ZIndex = 71

		box.MouseButton1Click:Connect(function()
			sendAction("RaidClaimMilestone", i)
		end)

		table.insert(msWidgets, {
			btn = box,
			targetLbl = targetLbl,
			rewardLbl = rewardLbl,
			statusLbl = statusLbl,
			stroke = st,
		})
	end

	local raidLogLbl = Theme.makeLabel(velvetPanel, "Battez le Roi-Liche pour débloquer les coffres (+4 Éclats/essai).", UDim2.new(1, -20, 0, 22), UDim2.fromOffset(10, 208), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, true)
	raidLogLbl.ZIndex = 70

	local raidChallengeBtn = Theme.makeButton(velvetPanel, "⚔ Défier (3/3)", UDim2.fromOffset(216, 40), UDim2.fromOffset(24, 240), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 14)
	raidChallengeBtn.Name = "RaidChallengeBtn"
	raidChallengeBtn.ZIndex = 71
	raidChallengeBtn.MouseButton1Click:Connect(function()
		sendAction("RaidChallenge")
	end)

	local raidBuyBtn = Theme.makeButton(velvetPanel, "+1 Essai (80 💎)", UDim2.fromOffset(176, 40), UDim2.new(1, -200, 0, 240), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 12)
	raidBuyBtn.ZIndex = 71
	raidBuyBtn.MouseButton1Click:Connect(function()
		sendAction("RaidBuyAttempt")
	end)

	-- =========================================================================
	-- OVERLAYS: SHOP, LEADERBOARD, LOG, INFO
	-- =========================================================================
	local function makeOverlay(name: string, titleText: string): (Frame, Frame)
		local ov = Instance.new("Frame")
		ov.Name = name
		ov.AnchorPoint = Vector2.new(0.5, 0.5)
		ov.Position = UDim2.fromScale(0.5, 0.5)
		ov.Size = UDim2.fromScale(0.92, 0.72)
		ov.Visible = false
		ov.ZIndex = 82
		ov.Parent = win
		Theme.styleParchment(ov, 14, Theme.COL_WOOD_DARK)
		Theme.makeRibbonHeader(ov, titleText, 85)
		local xBtn = Theme.makeButton(ov, "X", UDim2.fromOffset(36, 36), UDim2.new(1, -26, 0, -10), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 16)
		xBtn.Name = name .. "_Close"
		xBtn.ZIndex = 86
		Theme.addCorner(xBtn, 99)
		xBtn.MouseButton1Click:Connect(function()
			ov.Visible = false
		end)
		local inner = Instance.new("Frame")
		inner.Position = UDim2.fromOffset(12, 34)
		inner.Size = UDim2.new(1, -24, 1, -46)
		inner.BackgroundTransparency = 1
		inner.ZIndex = 83
		inner.Parent = ov
		return ov, inner
	end

	-- Shop Overlay
	local shopOverlay, shopBody = makeOverlay("ArenaShopOverlay", "Boutique d'Arène")
	local shopBalanceLbl = Theme.makeLabel(shopBody, "Pièces d'Arène : 40", UDim2.new(1, 0, 0, 24), UDim2.new(), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Center, false)
	shopBalanceLbl.Font = Theme.FONT_DISPLAY
	shopBalanceLbl.ZIndex = 84

	local shopList = Instance.new("ScrollingFrame")
	shopList.Position = UDim2.fromOffset(0, 28)
	shopList.Size = UDim2.new(1, 0, 1, -30)
	shopList.BackgroundTransparency = 1
	shopList.BorderSizePixel = 0
	shopList.ScrollBarThickness = 4
	shopList.AutomaticCanvasSize = Enum.AutomaticSize.Y
	shopList.CanvasSize = UDim2.new()
	shopList.ZIndex = 83
	shopList.Parent = shopBody
	local shopListLayout = Instance.new("UIListLayout")
	shopListLayout.Padding = UDim.new(0, 6)
	shopListLayout.Parent = shopList

	for _, item in ArenaRaidConfig.ARENA_SHOP do
		local sCard = Instance.new("Frame")
		sCard.Size = UDim2.new(1, -4, 0, 58)
		sCard.ZIndex = 84
		sCard.Parent = shopList
		Theme.styleDarkCard(sCard, 10, Theme.COL_GOLD_DARK)

		local sTile = Instance.new("Frame")
		sTile.Position = UDim2.fromOffset(8, 7)
		sTile.Size = UDim2.fromOffset(44, 44)
		sTile.ZIndex = 85
		sTile.Parent = sCard
		Theme.styleRarityTile(sTile, Theme.COL_GOLD_LIGHT, 8, true)

		local sImg = Instance.new("ImageLabel")
		sImg.AnchorPoint = Vector2.new(0.5, 0.5)
		sImg.Position = UDim2.fromScale(0.5, 0.5)
		sImg.Size = UDim2.fromScale(0.84, 0.84)
		sImg.BackgroundTransparency = 1
		sImg.Image = getShopRewardIcon(item.rewardKind)
		sImg.ScaleType = Enum.ScaleType.Fit
		sImg.ZIndex = 86
		sImg.Parent = sTile

		Theme.makeLabel(sCard, item.name, UDim2.new(1, -172, 0, 20), UDim2.fromOffset(60, 8), Theme.COL_GOLD_LIGHT, 12, Enum.TextXAlignment.Left, true).ZIndex = 85
		Theme.makeLabel(sCard, item.desc, UDim2.new(1, -172, 0, 18), UDim2.fromOffset(60, 30), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Left, true).ZIndex = 85

		local buyBtn = Theme.makeButton(sCard, `{item.costCoins} Pièces`, UDim2.fromOffset(96, 34), UDim2.new(1, -104, 0.5, -17), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 11)
		buyBtn.ZIndex = 86
		local itemId = item.id
		buyBtn.MouseButton1Click:Connect(function()
			sendAction("ArenaShopBuy", itemId)
		end)
	end

	-- Leaderboard Overlay
	local lbOverlay, lbBody = makeOverlay("ArenaLeaderboardOverlay", "Classement de Sommet")
	local lbList = Instance.new("ScrollingFrame")
	lbList.Size = UDim2.fromScale(1, 1)
	lbList.BackgroundTransparency = 1
	lbList.BorderSizePixel = 0
	lbList.ScrollBarThickness = 4
	lbList.AutomaticCanvasSize = Enum.AutomaticSize.Y
	lbList.CanvasSize = UDim2.new()
	lbList.ZIndex = 83
	lbList.Parent = lbBody
	local lbLayout = Instance.new("UIListLayout")
	lbLayout.Padding = UDim.new(0, 6)
	lbLayout.Parent = lbList

	type LbRowUI = { card: Frame, rankLbl: TextLabel, nameLbl: TextLabel, ptsLbl: TextLabel, badge: ImageLabel }
	local lbRows: { LbRowUI } = {}
	for i = 1, 8 do
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, -4, 0, 44)
		card.ZIndex = 84
		card.Parent = lbList
		Theme.styleDarkCard(card, 9, Theme.COL_WOOD_STROKE)
		local rLbl = Theme.makeLabel(card, `#{i}`, UDim2.fromOffset(34, 44), UDim2.fromOffset(6, 0), Theme.COL_GOLD_LIGHT, 13, Enum.TextXAlignment.Center, true)
		rLbl.Font = Theme.FONT_DISPLAY
		rLbl.ZIndex = 85
		local bImg = Instance.new("ImageLabel")
		bImg.Position = UDim2.fromOffset(42, 10)
		bImg.Size = UDim2.fromOffset(24, 24)
		bImg.BackgroundTransparency = 1
		bImg.Image = getRankBadgeImg("Platinum")
		bImg.ScaleType = Enum.ScaleType.Fit
		bImg.ZIndex = 85
		bImg.Parent = card
		local nLbl = Theme.makeLabel(card, "Joueur", UDim2.new(1, -172, 1, 0), UDim2.fromOffset(72, 0), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Left, true)
		nLbl.ZIndex = 85
		local pLbl = Theme.makeLabel(card, "0 PTS", UDim2.fromOffset(92, 44), UDim2.new(1, -98, 0, 0), Color3.fromHex("#A9F25E"), 11, Enum.TextXAlignment.Right, true)
		pLbl.ZIndex = 85
		table.insert(lbRows, { card = card, rankLbl = rLbl, nameLbl = nLbl, ptsLbl = pLbl, badge = bImg })
	end

	-- Battle Log & Info Overlays
	local logOverlay, logBody = makeOverlay("ArenaLogOverlay", "Journal d'Arène")
	local logTextLbl = Theme.makeLabel(logBody, "Aucun combat récent.", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Left, false)
	logTextLbl.TextYAlignment = Enum.TextYAlignment.Top
	logTextLbl.ZIndex = 84

	local infoOverlay, infoBody = makeOverlay("ArenaInfoOverlay", "Règles de Qualification")
	local infoTxt = table.concat({
		"• Chances de défi : 10 / 10 (réinitialisées chaque jour UTC).",
		"• Victoire : +Points, +Pièces d'Arène et +2 Charges de Lanterne.",
		"• Défi aléatoire : affronte un rival aléatoire avec +5 Pièces bonus !",
		"• Changer de Set bascule votre Preset d'Acolytes & Sorts (Set 1..3).",
		"• Le rang Or I+ qualifie pour le Tournoi Inter-Serveurs.",
	}, "\n\n")
	local infoTextLbl = Theme.makeLabel(infoBody, infoTxt, UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Left, false)
	infoTextLbl.TextYAlignment = Enum.TextYAlignment.Top
	infoTextLbl.ZIndex = 84

	local function closeOverlays()
		shopOverlay.Visible = false
		lbOverlay.Visible = false
		logOverlay.Visible = false
		infoOverlay.Visible = false
	end

	shopToggleBtn.MouseButton1Click:Connect(function()
		local was = shopOverlay.Visible
		closeOverlays()
		shopOverlay.Visible = not was
	end)
	leaderBtn.MouseButton1Click:Connect(function()
		local was = lbOverlay.Visible
		closeOverlays()
		lbOverlay.Visible = not was
	end)
	logBtn.MouseButton1Click:Connect(function()
		local was = logOverlay.Visible
		closeOverlays()
		logOverlay.Visible = not was
	end)
	infoBtn.MouseButton1Click:Connect(function()
		local was = infoOverlay.Visible
		closeOverlays()
		infoOverlay.Visible = not was
	end)
	switchSetBtn.MouseButton1Click:Connect(function()
		if not latestState then
			return
		end
		local cur = latestState.profile.activePreset or 1
		local nxt = (cur % 3) + 1
		sendAction("SwitchPreset", nxt)
	end)

	-- =========================================================================
	-- BOTTOM NAVIGATION BAR (Arène | Inter-serveurs | Sanctuaire | Retour)
	-- =========================================================================
	local bottomNav = Instance.new("Frame")
	bottomNav.Position = UDim2.new(0, 6, 1, -52)
	bottomNav.Size = UDim2.new(1, -12, 0, 46)
	bottomNav.BackgroundTransparency = 1
	bottomNav.ZIndex = 70
	bottomNav.Parent = win

	local arenaTabBtn = Theme.makeButton(bottomNav, "Arène", UDim2.new(0.28, -4, 1, 0), UDim2.new(0, 0, 0, 0), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 13)
	arenaTabBtn.Name = "ArenaTabBtn"
	arenaTabBtn.ZIndex = 71

	local crossTabBtn = Theme.makeButton(bottomNav, "Inter-serveurs", UDim2.new(0.32, -4, 1, 0), UDim2.new(0.28, 2, 0, 0), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 11)
	crossTabBtn.Name = "CrossServerTabBtn"
	crossTabBtn.ZIndex = 71

	local sanctuaryTabBtn = Theme.makeButton(bottomNav, "Sanctuaire", UDim2.new(0.26, -4, 1, 0), UDim2.new(0.60, 4, 0, 0), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 12)
	sanctuaryTabBtn.Name = "SanctuaryTabBtn"
	sanctuaryTabBtn.ZIndex = 71

	local closeBtn = Theme.makeButton(bottomNav, "↩", UDim2.fromScale(0.13, 1), UDim2.fromScale(0.87, 0), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 18)
	closeBtn.Name = "CloseArenaBtn"
	closeBtn.ZIndex = 71
	closeBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		closeOverlays()
		backdrop.Visible = false
		ModalManager.notifyClosed("ArenaRaidUI")
	end)

	local function styleTabButton(btn: TextButton, isActive: boolean)
		btn.TextColor3 = if isActive then Theme.COL_WOOD_DARK else Theme.COL_CREAM_TEXT
		local grad = btn:FindFirstChildOfClass("UIGradient")
		if grad then
			grad.Color = if isActive
				then ColorSequence.new(Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK)
				else ColorSequence.new(Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT)
		end
	end

	local function setTabVisuals()
		local isArenaLike = activeTab == "Arena" or activeTab == "CrossServer"
		arenaPage.Visible = isArenaLike
		sanctuaryPage.Visible = activeTab == "Sanctuary"
		crossBanner.Visible = activeTab == "CrossServer"
		arenaTitleLbl.Text = if activeTab == "CrossServer"
			then "Classement Inter-Serveurs"
			else "Match de qualification"
		styleTabButton(arenaTabBtn, activeTab == "Arena")
		styleTabButton(crossTabBtn, activeTab == "CrossServer")
		styleTabButton(sanctuaryTabBtn, activeTab == "Sanctuary")
	end

	arenaTabBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		closeOverlays()
		activeTab = "Arena"
		setTabVisuals()
	end)
	crossTabBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		closeOverlays()
		activeTab = "CrossServer"
		setTabVisuals()
	end)
	sanctuaryTabBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		closeOverlays()
		activeTab = "Sanctuary"
		setTabVisuals()
	end)

	local function refresh(state: Types.ClientStateSnapshot)
		local p = state.profile
		local presetIdx = p.activePreset or 1
		switchSetBtn.Text = `Changer\nSet {presetIdx}`
		myPortrait.Image = getHeroPortrait(p.heroClass)

		if p.arena then
			local a = p.arena
			local tier = ArenaRaidConfig.getTierInfo(a.points)
			local estRank = ArenaRaidConfig.estimateRank(a.points)
			local today = ArenaRaidConfig.getUtcDayKey()

			ticketsLbl.Text = `Chances de défi restantes : {a.tickets} / {a.maxTickets}`
			myCoinsLbl.Text = `Stock : {Theme.formatNum(a.arenaCoins)} Pièces`
			shopBalanceLbl.Text = `Solde : {Theme.formatNum(a.arenaCoins)} Pièces d'Arène`
			chestDot.Visible = a.lastChestDay ~= today

			curRankBadge.Image = getRankBadgeImg(tier.badgeKind)
			curTierLbl.Text = `{tier.tierName} (#{estRank})`
			curTierLbl.TextColor3 = Color3.fromHex(tier.colorHex)
			promoHintLbl.Text = `Remportez {tier.winsNeeded} victoire(s) pour être promu :`
			nextRankBadge.Image = getRankBadgeImg(if a.points >= 1500 then "Platinum" else tier.badgeKind)
			nextTierLbl.Text = tier.nextTierName
			nextTierLbl.TextColor3 = Color3.fromHex(tier.nextColorHex)

			local myPwr = state.stats.power
			local avgCoins = 0
			for i = 1, 5 do
				local row = rivalRows[i]
				local opp = a.opponents[i]
				if opp then
					local oppTier = ArenaRaidConfig.getTierInfo(opp.points)
					row.portrait.Image = getHeroPortrait(opp.heroClass)
					local tagPrefix = if opp.isRealPlayer then "[JOUEUR] " else ""
					row.nameLbl.Text = `{tagPrefix}{opp.name}`
					row.nameLbl.TextColor3 = if opp.isRealPlayer then Color3.fromHex("#0284C7") else Theme.COL_INK_DARK
					row.rankIcon.Image = getRankBadgeImg(oppTier.badgeKind)
					row.tierLbl.Text = oppTier.tierName
					row.tierLbl.TextColor3 = Color3.fromHex(oppTier.colorHex)
					row.lvPwrLbl.Text = `Lv.{opp.level}  •  ⚔ {Theme.formatNum(opp.power)}`
					row.lvPwrLbl.TextColor3 = if opp.power <= myPwr
						then Color3.fromHex("#15803D")
						else Theme.COL_RED_DARK
					avgCoins += opp.rewardCoins
				end
			end
			rewCoinLbl.Text = `+{math.max(15, math.floor(avgCoins / 5))}`
			rewLampLbl.Text = `+{ArenaRaidConfig.CHALLENGE_LANTERN_REWARD}`

			local lastTxt = if a.lastLog and a.lastLog ~= ""
				then a.lastLog
				else "Aucun duel disputé cette session."
			logTextLbl.Text = table.concat({
				`Dernier résultat : {lastTxt}`,
				`Bilan : {a.wins} Victoires / {a.losses} Défaites (Série : {a.streak})`,
				`Score actuel : {Theme.formatNum(a.points)} PTS • Rang estimé #{estRank}`,
				`Récompense quotidienne : +{ArenaRaidConfig.getLeague(a.points).dailyCoins} Pièces`,
			}, "\n\n")

			-- Leaderboard (live multiplayer + ladder entries when available, else fallback)
			local entries = {}
			if a.leaderboard and #a.leaderboard > 0 then
				for _, lbEnt in a.leaderboard do
					local lbTier = ArenaRaidConfig.getTierInfo(lbEnt.points)
					local isSelf = lbEnt.points == a.points and lbEnt.power == myPwr
					local tag = if lbEnt.isRealPlayer then "[JOUEUR] " else "[PNJ] "
					table.insert(entries, {
						name = if isSelf then `Vous ({lbEnt.name})` else `{tag}{lbEnt.name}`,
						tier = lbTier.tierName,
						pts = lbEnt.points,
						badge = lbTier.badgeKind,
						isSelf = isSelf,
					})
				end
			else
				for _, npc in LEADERBOARD_NPCS do
					table.insert(entries, {
						name = npc.name,
						tier = npc.tier,
						pts = npc.pts,
						badge = npc.badge,
						isSelf = false,
					})
				end
				table.insert(entries, {
					name = `Vous ({tier.tierName})`,
					tier = tier.tierName,
					pts = a.points,
					badge = tier.badgeKind,
					isSelf = true,
				})
				table.sort(entries, function(x, y)
					return x.pts > y.pts
				end)
			end
			for i = 1, 8 do
				local lr = lbRows[i]
				local ent = entries[i]
				if ent then
					lr.rankLbl.Text = `#{i}`
					lr.nameLbl.Text = `{ent.name} • {ent.tier}`
					lr.ptsLbl.Text = `{Theme.formatNum(ent.pts)} PTS`
					lr.badge.Image = getRankBadgeImg(ent.badge)
					lr.nameLbl.TextColor3 = if ent.isSelf then Theme.COL_GOLD_LIGHT else Theme.COL_CREAM_TEXT
				end
			end
		end

		if p.raid then
			local rd = p.raid
			timerLbl.Text = `⏳ Reset : {formatClock(ArenaRaidConfig.getSecondsUntilReset())}`
			local mod = ArenaRaidConfig.getDailyModifier(rd.lastResetDay)
			modLbl.Text = `Faiblesse du jour : {mod.title}`
			diffLbl.Text = `Difficulté {rd.difficulty}`
			bestDmgLbl.Text = Theme.formatNum(rd.bestDailyDamage)
			raidChallengeBtn.Text = `⚔ Défier ({rd.attemptsLeft}/{rd.maxAttempts})`
			if rd.lastLog and rd.lastLog ~= "" then
				raidLogLbl.Text = rd.lastLog
			end

			local milestones = ArenaRaidConfig.getRaidMilestones(rd.difficulty)
			for i = 1, 4 do
				local mw = msWidgets[i]
				local m = milestones[i]
				if m then
					mw.rewardLbl.Text = m.label
					mw.targetLbl.Text = `{Theme.formatNum(m.target)} DMG`
					local claimed = rd.claimedMilestones[tostring(i)] == true
					local unlocked = rd.bestDailyDamage >= m.target
					if claimed then
						mw.statusLbl.Text = "Reçu ✓"
						mw.statusLbl.TextColor3 = Theme.COL_CREAM_TEXT
						mw.stroke.Color = Theme.COL_WOOD_STROKE
					elseif unlocked then
						mw.statusLbl.Text = "Réclamer !"
						mw.statusLbl.TextColor3 = Color3.fromHex("#A9F25E")
						mw.stroke.Color = Theme.COL_GREEN_LIGHT
					else
						mw.statusLbl.Text = "Verrouillé"
						mw.statusLbl.TextColor3 = Theme.COL_INK_MUTED
						mw.stroke.Color = Theme.COL_WOOD_STROKE
					end
				end
			end
		end
	end

	setTabVisuals()

	ModalManager.register("ArenaRaidUI", function()
		closeOverlays()
		backdrop.Visible = false
	end)

	return {
		open = function(tab: ("Arena" | "Sanctuary")?)
			ModalManager.openExclusive("ArenaRaidUI")
			closeOverlays()
			if tab then
				activeTab = tab
				setTabVisuals()
			end
			backdrop.Visible = true
			if latestState then
				refresh(latestState)
			end
		end,
		close = function()
			closeOverlays()
			backdrop.Visible = false
			ModalManager.notifyClosed("ArenaRaidUI")
		end,
		update = function(state: Types.ClientStateSnapshot)
			latestState = state
			if backdrop.Visible then
				refresh(state)
			end
		end,
	}
end

return ArenaRaidUI
