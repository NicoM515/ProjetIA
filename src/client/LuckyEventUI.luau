--!strict
-- LuckyEventUI: Machine à Champignons Chanceux (IMG_4885) & Quêtes de Célébration (IMG_4890)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ModalManager = require(script.Parent.ModalManager)
local Theme = require(script.Parent.Theme)

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local AssetIds = require(Shared:WaitForChild("AssetIds") :: ModuleScript)
local LuckyEventConfig = require(Shared:WaitForChild("LuckyEventConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)

local LuckyEventUI = {}

export type LuckyEventController = {
	open: (tab: ("Machine" | "Quests")?) -> (),
	close: () -> (),
	isOpen: () -> boolean,
	update: (state: Types.ClientStateSnapshot) -> (),
}

-- 14 perimeter grid cells (col 0..4, row 0..3) leaving center 3x2 (col 1..3, row 1..2) for Celestial Fan centerpiece
local SLOT_GRID_POS: { { col: number, row: number } } = {
	{ col = 0, row = 0 },
	{ col = 1, row = 0 },
	{ col = 2, row = 0 },
	{ col = 3, row = 0 },
	{ col = 4, row = 0 },
	{ col = 4, row = 1 },
	{ col = 4, row = 2 },
	{ col = 4, row = 3 },
	{ col = 3, row = 3 },
	{ col = 2, row = 3 },
	{ col = 1, row = 3 },
	{ col = 0, row = 3 },
	{ col = 0, row = 2 },
	{ col = 0, row = 1 },
}

local function getSlotIcon(kind: string): string
	if kind == "CelestialFan" then
		return AssetIds.LUCKY_EVENT.CelestialFan
	elseif kind == "AwakenScrolls" then
		return AssetIds.AWAKENING.Crystal
	elseif kind == "Fruits" then
		return AssetIds.MANOR.Fruit
	elseif kind == "Keys" then
		return AssetIds.DUNGEON_KEYS.AbyssGate
	elseif kind == "SkillTickets" then
		return AssetIds.UI_ICONS.Skills or AssetIds.DRAWER.Wheel
	elseif kind == "PetTickets" then
		return AssetIds.UI_ICONS.PetTicket or AssetIds.DRAWER.Wheel
	elseif kind == "Hammers" then
		return AssetIds.GEAR_ICONS.Weapon or AssetIds.LUCKY_EVENT.Coin
	elseif kind == "Ores" then
		return AssetIds.MANOR.Ore
	elseif kind == "Bombs" then
		return AssetIds.MANOR.Bomb
	elseif kind == "Pickaxes" then
		return AssetIds.MANOR.Pickaxe
	elseif kind == "Charges" then
		return AssetIds.UI_ICONS.MagicLamp
	elseif kind == "Gold" then
		return AssetIds.UI_ICONS.GoldCoin
	end
	return AssetIds.LUCKY_EVENT.Coin
end

function LuckyEventUI.mount(
	parentGui: ScreenGui,
	sendAction: (action: string, arg1: any?, arg2: any?) -> ()
): LuckyEventController
	local backdrop: Frame
	backdrop = ModalManager.makeDismissBackdrop(parentGui, "LuckyEventBackdrop", 74, Color3.fromHex("#0D1B2A"), 0.48, function()
		backdrop.Visible = false
		ModalManager.notifyClosed("LuckyEvent")
	end)

	local win = Instance.new("Frame")
	win.Name = "LuckyEventWindow"
	win.AnchorPoint = Vector2.new(0.5, 0.5)
	win.Position = UDim2.fromScale(0.5, 0.525)
	win.Size = UDim2.fromScale(0.92, 0.80)
	win.Active = true
	win.ZIndex = 75
	win.Parent = backdrop
	Theme.styleWood(win, 18, Theme.COL_GOLD_MAIN)
	local constraint = Instance.new("UISizeConstraint")
	constraint.MaxSize = Vector2.new(820, 560)
	constraint.Parent = win

	local inner = Instance.new("Frame")
	inner.Position = UDim2.fromOffset(10, 48)
	inner.Size = UDim2.new(1, -20, 1, -58)
	inner.ZIndex = 76
	inner.Parent = win
	Theme.styleParchment(inner, 14, Theme.COL_WOOD_STROKE)

	local ribbon = Theme.makeRibbonHeader(win, "MACHINE À CHAMPIGNONS CHANCEUX", 78)
	ribbon.Size = UDim2.fromOffset(400, 46)
	ribbon.Position = UDim2.new(0.5, 0, 0, 8)

	local closeBtn = Theme.makeButton(win, "X", UDim2.fromOffset(34, 32), UDim2.new(1, -40, 0, 6), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 15)
	closeBtn.ZIndex = 79
	closeBtn.MouseButton1Click:Connect(function()
		backdrop.Visible = false
		ModalManager.notifyClosed("LuckyEvent")
	end)

	-- Top Tab Bar + Token Counter
	local topBar = Instance.new("Frame")
	topBar.Position = UDim2.fromOffset(12, 8)
	topBar.Size = UDim2.new(1, -24, 0, 38)
	topBar.BackgroundTransparency = 1
	topBar.ZIndex = 77
	topBar.Parent = inner

	local machTabBtn = Theme.makeButton(topBar, "Machine Chanceuse", UDim2.fromScale(0.36, 1), UDim2.fromScale(0, 0), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 13)
	machTabBtn.ZIndex = 78
	local questTabBtn = Theme.makeButton(topBar, "Quêtes Célébration", UDim2.fromScale(0.36, 1), UDim2.fromScale(0.37, 0), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 13)
	questTabBtn.ZIndex = 78

	local tokenPill = Instance.new("Frame")
	tokenPill.Position = UDim2.fromScale(0.74, 0.08)
	tokenPill.Size = UDim2.fromScale(0.26, 0.84)
	tokenPill.ZIndex = 77
	tokenPill.Parent = topBar
	Theme.styleDarkCard(tokenPill, 99, Theme.COL_GOLD_MAIN)
	local tokenImg = Instance.new("ImageLabel")
	tokenImg.Position = UDim2.fromOffset(6, 3)
	tokenImg.Size = UDim2.fromOffset(26, 26)
	tokenImg.BackgroundTransparency = 1
	tokenImg.Image = AssetIds.LUCKY_EVENT.Coin
	tokenImg.ScaleType = Enum.ScaleType.Fit
	tokenImg.ZIndex = 78
	tokenImg.Parent = tokenPill
	local tokenCountLbl = Theme.makeLabel(tokenPill, "Jetons : 8", UDim2.new(1, -38, 1, 0), UDim2.fromOffset(34, 0), Theme.COL_GOLD_LIGHT, 13, Enum.TextXAlignment.Left, true)
	tokenCountLbl.ZIndex = 78

	local machPage = Instance.new("Frame")
	machPage.Position = UDim2.fromOffset(10, 50)
	machPage.Size = UDim2.new(1, -20, 1, -58)
	machPage.BackgroundTransparency = 1
	machPage.ZIndex = 77
	machPage.Parent = inner

	local questPage = Instance.new("Frame")
	questPage.Position = UDim2.fromOffset(10, 50)
	questPage.Size = UDim2.new(1, -20, 1, -58)
	questPage.BackgroundTransparency = 1
	questPage.Visible = false
	questPage.ZIndex = 77
	questPage.Parent = inner

	-- === TAB 1: LUCKY BOARD (5x4 perimeter + Celestial Fan Centerpiece) ===
	local boardFrame = Instance.new("Frame")
	boardFrame.Size = UDim2.new(1, 0, 1, -118)
	boardFrame.ZIndex = 77
	boardFrame.Parent = machPage
	Theme.styleDarkCard(boardFrame, 12, Color3.fromHex("#38BDF8"))

	local tileStrokes: { [number]: UIStroke } = {}
	local tileLimitBadges: { [number]: TextLabel } = {}

	for i, slot in LuckyEventConfig.BOARD_SLOTS do
		local gp = SLOT_GRID_POS[i]
		local cell = Instance.new("Frame")
		cell.Position = UDim2.fromScale(0.015 + gp.col * 0.196, 0.025 + gp.row * 0.242)
		cell.Size = UDim2.fromScale(0.186, 0.222)
		cell.ZIndex = 78
		cell.Parent = boardFrame
		local col = Color3.fromHex(slot.colorHex)
		local st = Theme.styleParchment(cell, 8, col)
		tileStrokes[i] = st

		local ico = Instance.new("ImageLabel")
		ico.AnchorPoint = Vector2.new(0.5, 0)
		ico.Position = UDim2.fromScale(0.5, 0.12)
		ico.Size = UDim2.fromScale(0.56, 0.56)
		ico.BackgroundTransparency = 1
		ico.Image = getSlotIcon(slot.kind)
		ico.ScaleType = Enum.ScaleType.Fit
		ico.ZIndex = 79
		ico.Parent = cell

		local qtyLbl = Theme.makeLabel(cell, slot.shortQty, UDim2.fromScale(0.92, 0.28), UDim2.fromScale(0.04, 0.70), Theme.COL_INK_DARK, 11, Enum.TextXAlignment.Center, true)
		qtyLbl.ZIndex = 79

		if slot.limit then
			local limLbl = Theme.makeLabel(cell, `Lim:{slot.limit}`, UDim2.fromScale(0.92, 0.24), UDim2.fromScale(0.04, 0.02), Color3.fromHex("#DC2626"), 9, Enum.TextXAlignment.Right, true)
			limLbl.ZIndex = 80
			tileLimitBadges[i] = limLbl
		end
	end

	-- Centerpiece Banner inside Perimeter (cols 1..3, rows 1..2)
	local centerCard = Instance.new("Frame")
	centerCard.Position = UDim2.fromScale(0.211, 0.267)
	centerCard.Size = UDim2.fromScale(0.578, 0.464)
	centerCard.BackgroundColor3 = Color3.new(1, 1, 1)
	centerCard.ZIndex = 78
	centerCard.Parent = boardFrame
	Theme.addCorner(centerCard, 10)
	Theme.addGradient(centerCard, Color3.fromHex("#F59E0B"), Color3.fromHex("#EA580C"), 90)
	Theme.addStroke(centerCard, Theme.COL_GOLD_LIGHT, 2.2)

	local fanImg = Instance.new("ImageLabel")
	fanImg.AnchorPoint = Vector2.new(0.5, 0.5)
	fanImg.Position = UDim2.fromScale(0.24, 0.50)
	fanImg.Size = UDim2.fromScale(0.38, 0.80)
	fanImg.BackgroundTransparency = 1
	fanImg.Image = AssetIds.LUCKY_EVENT.CelestialFan
	fanImg.ScaleType = Enum.ScaleType.Fit
	fanImg.ZIndex = 79
	fanImg.Parent = centerCard

	local centerTitle = Theme.makeLabel(centerCard, "ÉVENTAIL CÉLESTE", UDim2.fromScale(0.54, 0.22), UDim2.fromScale(0.43, 0.08), Theme.COL_CREAM_TEXT, 15, Enum.TextXAlignment.Left, true)
	centerTitle.ZIndex = 79
	local centerPityLbl = Theme.makeLabel(centerCard, "Garanti dans 100 tirages", UDim2.fromScale(0.54, 0.22), UDim2.fromScale(0.43, 0.34), Color3.fromHex("#FEF08A"), 12, Enum.TextXAlignment.Left, true)
	centerPityLbl.ZIndex = 79
	local centerLastLbl = Theme.makeLabel(centerCard, "Prêt à tourner !", UDim2.fromScale(0.54, 0.34), UDim2.fromScale(0.43, 0.58), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, false)
	centerLastLbl.ZIndex = 79

	-- Milestone Strip + Spin Controls
	local mileBar = Instance.new("Frame")
	mileBar.Position = UDim2.new(0, 0, 1, -110)
	mileBar.Size = UDim2.new(1, 0, 0, 56)
	mileBar.ZIndex = 77
	mileBar.Parent = machPage
	Theme.styleWood(mileBar, 10, Theme.COL_GOLD_DARK)

	local totalSpinsLbl = Theme.makeLabel(mileBar, "Total : 0", UDim2.fromScale(0.18, 1), UDim2.fromScale(0.02, 0), Theme.COL_GOLD_LIGHT, 13, Enum.TextXAlignment.Left, true)
	totalSpinsLbl.ZIndex = 78

	local mileBtns: { [number]: TextButton } = {}
	for i, m in LuckyEventConfig.MILESTONES do
		local b = Theme.makeButton(mileBar, `{m.spinsRequired}★ {m.label}`, UDim2.fromScale(0.185, 0.78), UDim2.fromScale(0.21 + (i - 1) * 0.195, 0.11), Theme.COL_PURPLE_LIGHT, Theme.COL_PURPLE_DARK, Theme.COL_WOOD_DARK, 11)
		b.ZIndex = 79
		local mIdx = m.idx
		b.MouseButton1Click:Connect(function()
			sendAction("LuckyClaimMilestone", mIdx)
		end)
		mileBtns[i] = b
	end

	local ctrlRow = Instance.new("Frame")
	ctrlRow.Position = UDim2.new(0, 0, 1, -46)
	ctrlRow.Size = UDim2.new(1, 0, 0, 44)
	ctrlRow.BackgroundTransparency = 1
	ctrlRow.ZIndex = 77
	ctrlRow.Parent = machPage

	local spin1Btn = Theme.makeButton(ctrlRow, "Tirer x1 (1 Jeton)", UDim2.fromScale(0.32, 1), UDim2.fromScale(0, 0), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 14)
	spin1Btn.ZIndex = 78
	spin1Btn.MouseButton1Click:Connect(function()
		sendAction("LuckySpin", 1)
	end)

	local spin10Btn = Theme.makeButton(ctrlRow, "Tirer x10 (10 Jetons)", UDim2.fromScale(0.32, 1), UDim2.fromScale(0.34, 0), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 14)
	Theme.setDarkButtonText(spin10Btn, true)
	spin10Btn.ZIndex = 78
	spin10Btn.MouseButton1Click:Connect(function()
		sendAction("LuckySpin", 10)
	end)

	local buyTokBtn = Theme.makeButton(ctrlRow, "+5 Jetons (150 💎)", UDim2.fromScale(0.32, 1), UDim2.fromScale(0.68, 0), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 13)
	buyTokBtn.ZIndex = 78
	buyTokBtn.MouseButton1Click:Connect(function()
		sendAction("LuckyBuyTokens")
	end)

	-- === TAB 2: CELEBRATION QUESTS (IMG_4890) ===
	local qBanner = Instance.new("Frame")
	qBanner.Size = UDim2.new(1, 0, 0, 68)
	qBanner.ZIndex = 77
	qBanner.Parent = questPage
	Theme.styleDarkCard(qBanner, 12, Color3.fromHex("#F97316"))

	local qEmblem = Instance.new("ImageLabel")
	qEmblem.Position = UDim2.fromOffset(10, 6)
	qEmblem.Size = UDim2.fromOffset(56, 56)
	qEmblem.BackgroundTransparency = 1
	qEmblem.Image = AssetIds.LUCKY_EVENT.Emblem
	qEmblem.ScaleType = Enum.ScaleType.Fit
	qEmblem.ZIndex = 78
	qEmblem.Parent = qBanner

	Theme.makeLabel(qBanner, "QUÊTES DE CÉLÉBRATION DU BATAILLON", UDim2.new(1, -84, 0, 24), UDim2.fromOffset(76, 8), Theme.COL_GOLD_LIGHT, 15, Enum.TextXAlignment.Left, true).ZIndex = 78
	Theme.makeLabel(qBanner, "Accomplis ces défis pour gagner des Jetons Chanceux & des Gemmes !", UDim2.new(1, -84, 0, 26), UDim2.fromOffset(76, 34), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Left, false).ZIndex = 78

	local qScroll = Instance.new("ScrollingFrame")
	qScroll.Position = UDim2.fromOffset(0, 76)
	qScroll.Size = UDim2.new(1, 0, 1, -76)
	qScroll.BackgroundTransparency = 1
	qScroll.BorderSizePixel = 0
	qScroll.ScrollBarThickness = 6
	qScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	qScroll.CanvasSize = UDim2.new()
	qScroll.ZIndex = 77
	qScroll.Parent = questPage

	local qList = Instance.new("UIListLayout")
	qList.Padding = UDim.new(0, 8)
	qList.Parent = qScroll

	type QuestRowUI = {
		def: LuckyEventConfig.CelebrationQuestDef,
		fill: Frame,
		progLbl: TextLabel,
		claimBtn: TextButton,
	}
	local questRows: { QuestRowUI } = {}
	for _, q in LuckyEventConfig.QUESTS do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -8, 0, 66)
		row.ZIndex = 77
		row.Parent = qScroll
		Theme.styleParchment(row, 10, Theme.COL_WOOD_STROKE)

		local rowIco = Instance.new("ImageLabel")
		rowIco.Position = UDim2.fromOffset(8, 10)
		rowIco.Size = UDim2.fromOffset(46, 46)
		rowIco.BackgroundTransparency = 1
		rowIco.Image = AssetIds.LUCKY_EVENT.Emblem
		rowIco.ScaleType = Enum.ScaleType.Fit
		rowIco.ZIndex = 78
		rowIco.Parent = row

		Theme.makeLabel(row, `{q.title} (+{q.tokens} Jetons, +{q.gems} 💎)`, UDim2.new(1, -210, 0, 22), UDim2.fromOffset(62, 8), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Left, true).ZIndex = 78

		local barBg = Instance.new("Frame")
		barBg.Position = UDim2.fromOffset(62, 36)
		barBg.Size = UDim2.new(1, -220, 0, 18)
		barBg.BackgroundColor3 = Theme.COL_WOOD_DARK
		barBg.ZIndex = 78
		barBg.Parent = row
		Theme.addCorner(barBg, 6)
		local fill = Instance.new("Frame")
		fill.Size = UDim2.fromScale(0, 1)
		fill.BackgroundColor3 = Theme.COL_GREEN_LIGHT
		fill.BorderSizePixel = 0
		fill.ZIndex = 79
		fill.Parent = barBg
		Theme.addCorner(fill, 6)
		local progLbl = Theme.makeLabel(barBg, `0/{q.target}`, UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
		progLbl.ZIndex = 80

		local claimBtn = Theme.makeButton(row, "En cours", UDim2.fromOffset(132, 38), UDim2.new(1, -142, 0.5, -19), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 12)
		claimBtn.ZIndex = 78
		local qid = q.id
		claimBtn.MouseButton1Click:Connect(function()
			sendAction("LuckyClaimQuest", qid)
		end)
		table.insert(questRows, { def = q, fill = fill, progLbl = progLbl, claimBtn = claimBtn })
	end

	local currentTab: "Machine" | "Quests" = "Machine"
	local function switchTab(tab: "Machine" | "Quests")
		currentTab = tab
		machPage.Visible = tab == "Machine"
		questPage.Visible = tab == "Quests"
		Theme.setDarkButtonText(machTabBtn, tab == "Machine")
		Theme.setDarkButtonText(questTabBtn, tab == "Quests")
		local mG = machTabBtn:FindFirstChildOfClass("UIGradient")
		if mG then
			mG.Color = if tab == "Machine"
				then ColorSequence.new(Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK)
				else ColorSequence.new(Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT)
		end
		local qG = questTabBtn:FindFirstChildOfClass("UIGradient")
		if qG then
			qG.Color = if tab == "Quests"
				then ColorSequence.new(Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK)
				else ColorSequence.new(Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT)
		end
	end

	machTabBtn.MouseButton1Click:Connect(function()
		switchTab("Machine")
	end)
	questTabBtn.MouseButton1Click:Connect(function()
		switchTab("Quests")
	end)
	switchTab("Machine")

	local function update(state: Types.ClientStateSnapshot)
		local p = state.profile
		local le = p.luckyEvent or LuckyEventConfig.makeDefaultState()
		tokenCountLbl.Text = `Jetons : {le.tokens}`
		totalSpinsLbl.Text = `Total : {le.totalSpins}`
		local remPity = math.max(1, LuckyEventConfig.PITY_MAX - (le.pityCount or 0))
		centerPityLbl.Text = `Garanti dans {remPity} tirages`
		centerLastLbl.Text = if le.lastPrizeText then `Dernier lot : {le.lastPrizeText}` else "Tentez votre chance pour l'Éventail !"

		for i, slot in LuckyEventConfig.BOARD_SLOTS do
			local st = tileStrokes[i]
			if st then
				st.Thickness = if le.lastSlotIdx == i then 3.8 else 2.2
				st.Color = if le.lastSlotIdx == i then Theme.COL_GOLD_LIGHT else Color3.fromHex(slot.colorHex)
			end
			if slot.limit and tileLimitBadges[i] then
				local used = (le.limitedCounts and le.limitedCounts[tostring(slot.idx)]) or 0
				local left = math.max(0, slot.limit - used)
				tileLimitBadges[i].Text = `Lim:{left}/{slot.limit}`
			end
		end

		for i, m in LuckyEventConfig.MILESTONES do
			local btn = mileBtns[i]
			local claimed = le.claimedMilestones and le.claimedMilestones[tostring(m.idx)] == true
			local ready = le.totalSpins >= m.spinsRequired
			if claimed then
				btn.Text = `✔ {m.spinsRequired}`
			elseif ready then
				btn.Text = `★ {m.label}`
			else
				btn.Text = `{m.spinsRequired}: {m.label}`
			end
		end

		for _, qr in questRows do
			local q = qr.def
			local prog = if q.trackKey == "login"
				then 1
				elseif q.trackKey == "forges" then p.statsTracker.forges
				elseif q.trackKey == "skillPulls" then p.statsTracker.skillPulls
				elseif q.trackKey == "petPulls" then p.statsTracker.petPulls
				elseif q.trackKey == "kills" then p.statsTracker.kills
				else p.statsTracker.dungeonClears
			local clamped = math.min(q.target, prog)
			qr.fill.Size = UDim2.fromScale(math.clamp(clamped / math.max(1, q.target), 0, 1), 1)
			qr.progLbl.Text = `{clamped}/{q.target}`
			local claimed = le.claimedQuests and le.claimedQuests[q.id] == true
			local grad = qr.claimBtn:FindFirstChildOfClass("UIGradient")
			if claimed then
				qr.claimBtn.Text = "Reçu ✔"
				if grad then
					grad.Color = ColorSequence.new(Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT)
				end
			elseif prog >= q.target then
				qr.claimBtn.Text = "Récupérer ★"
				if grad then
					grad.Color = ColorSequence.new(Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK)
				end
			else
				qr.claimBtn.Text = "En cours"
				if grad then
					grad.Color = ColorSequence.new(Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT)
				end
			end
		end
	end

	ModalManager.register("LuckyEvent", function()
		backdrop.Visible = false
	end)

	return {
		open = function(tab: ("Machine" | "Quests")?)
			switchTab(tab or currentTab)
			ModalManager.openExclusive("LuckyEvent")
			backdrop.Visible = true
		end,
		close = function()
			backdrop.Visible = false
			ModalManager.notifyClosed("LuckyEvent")
		end,
		isOpen = function(): boolean
			return backdrop.Visible
		end,
		update = update,
	}
end

return LuckyEventUI
