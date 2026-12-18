--!strict
-- Suspended Left Wood Drawer + Profile/UID + Mail, Fortune Wheel, 7-Day Login, Ranking, Manual & Bag Modals (IMG_4884)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local AssetIds = require(Shared:WaitForChild("AssetIds") :: ModuleScript)
local DrawerConfig = require(Shared:WaitForChild("DrawerConfig") :: ModuleScript)
local GameConfig = require(Shared:WaitForChild("GameConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)
local ModalManager = require(script.Parent.ModalManager)
local Theme = require(script.Parent.Theme)

local LeftDrawerUI = {}

export type Callbacks = {
	openWardrobe: () -> (),
	openArtifact: () -> (),
	openQuests: () -> (),
	openShop: () -> (),
}

export type Controller = {
	update: (state: Types.ClientStateSnapshot) -> (),
	closeDrawer: () -> (),
}

function LeftDrawerUI.mount(
	loMShell: Frame,
	parentGui: ScreenGui,
	sendAction: (action: string, arg1: any?, arg2: any?) -> (),
	callbacks: Callbacks
): Controller
	local latestState: Types.ClientStateSnapshot? = nil
	local drawerOpen = false
	local lp = Players.LocalPlayer

	-- =========================================================================
	-- 1. SUSPENDED LEFT WOOD DRAWER & CHEVRON TOGGLE
	-- =========================================================================
	local leftDrawer = Instance.new("Frame")
	leftDrawer.Name = "LeftQuickDrawer"
	leftDrawer.Position = UDim2.new(0, 6, 0.135, 0)
	leftDrawer.Size = UDim2.new(0, 198, 0.72, 0)
	leftDrawer.Visible = false
	leftDrawer.ZIndex = 24
	leftDrawer.Parent = loMShell
	Theme.styleWood(leftDrawer, 12, Theme.COL_GOLD_MAIN)

	local drawerToggleBtn = Theme.makeButton(loMShell, ">", UDim2.fromOffset(26, 44), UDim2.new(0, 6, 0.425, -20), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_GOLD_DARK, 14)
	drawerToggleBtn.Name = "DrawerToggleBtn"
	drawerToggleBtn.ZIndex = 26

	local toggleDot = Instance.new("Frame")
	toggleDot.Position = UDim2.new(1, -6, 0, -3)
	toggleDot.Size = UDim2.fromOffset(10, 10)
	toggleDot.BackgroundColor3 = Theme.COL_RED_LIGHT
	toggleDot.BorderSizePixel = 0
	toggleDot.Visible = false
	toggleDot.ZIndex = 28
	toggleDot.Parent = drawerToggleBtn
	Theme.addCorner(toggleDot, 99)
	Theme.addStroke(toggleDot, Theme.COL_CREAM_TEXT, 1.2)

	local function setDrawerOpen(open: boolean)
		drawerOpen = open
		leftDrawer.Visible = open
		drawerToggleBtn.Text = if open then "<" else ">"
		drawerToggleBtn.Position = if open then UDim2.new(0, 210, 0.425, -20) else UDim2.new(0, 6, 0.425, -20)
	end

	drawerToggleBtn.MouseButton1Click:Connect(function()
		setDrawerOpen(not drawerOpen)
	end)

	-- Top Parchment Profile & UID Card
	local profileCard = Instance.new("Frame")
	profileCard.Position = UDim2.fromOffset(8, 8)
	profileCard.Size = UDim2.new(1, -16, 0, 102)
	profileCard.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
	profileCard.ZIndex = 25
	profileCard.Parent = leftDrawer
	Theme.addCorner(profileCard, 10)
	Theme.addStroke(profileCard, Theme.COL_GOLD_DARK, 1.8)

	local avatarBg = Instance.new("Frame")
	avatarBg.AnchorPoint = Vector2.new(0.5, 0)
	avatarBg.Position = UDim2.new(0.5, 0, 0, 6)
	avatarBg.Size = UDim2.fromOffset(48, 48)
	avatarBg.ZIndex = 26
	avatarBg.Parent = profileCard
	Theme.styleDarkCard(avatarBg, 9, Theme.COL_GOLD_MAIN)
	local avatarImg = Instance.new("ImageLabel")
	avatarImg.Size = UDim2.fromScale(0.88, 0.88)
	avatarImg.Position = UDim2.fromScale(0.06, 0.06)
	avatarImg.BackgroundTransparency = 1
	avatarImg.Image = AssetIds.HERO
	avatarImg.ScaleType = Enum.ScaleType.Fit
	avatarImg.ZIndex = 27
	avatarImg.Parent = avatarBg

	local namePill = Theme.makePillBadge(profileCard, if lp then lp.DisplayName else "Champi", Theme.COL_WOOD_BOT, UDim2.new(0.5, -62, 0, 58), UDim2.fromOffset(124, 20))
	namePill.ZIndex = 26
	local namePillLbl = namePill:FindFirstChildOfClass("TextLabel")
	if namePillLbl then
		namePillLbl.ZIndex = 27
	end
	local uidNum = if lp and lp.UserId > 0 then (lp.UserId % 1048575) else 0x01B03
	local uidLbl = Theme.makeLabel(profileCard, `UID:{string.format("%05X", uidNum)}`, UDim2.new(1, 0, 0, 16), UDim2.fromOffset(0, 81), Theme.COL_INK_MUTED, 11, Enum.TextXAlignment.Center, true)
	uidLbl.ZIndex = 26

	-- 2-Column Scrollable Grid of Hand-Painted Icons
	local gridScroll = Instance.new("ScrollingFrame")
	gridScroll.Position = UDim2.fromOffset(8, 116)
	gridScroll.Size = UDim2.new(1, -16, 1, -124)
	gridScroll.BackgroundTransparency = 1
	gridScroll.BorderSizePixel = 0
	gridScroll.ScrollBarThickness = 4
	gridScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	gridScroll.CanvasSize = UDim2.new()
	gridScroll.ZIndex = 25
	gridScroll.Parent = leftDrawer

	local gridLayout = Instance.new("UIGridLayout")
	gridLayout.CellSize = UDim2.fromOffset(82, 74)
	gridLayout.CellPadding = UDim2.fromOffset(8, 8)
	gridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	gridLayout.Parent = gridScroll

	local tileDots: { [string]: Frame } = {}
	local function addDrawerTile(key: string, label: string, imgId: string, cb: () -> ())
		local btn = Instance.new("TextButton")
		btn.Name = `DrawerBtn_{key}`
		btn.BackgroundColor3 = Theme.COL_DARK_CARD_BOT
		btn.BackgroundTransparency = 0.35
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.ZIndex = 26
		btn.Parent = gridScroll
		Theme.addCorner(btn, 9)
		Theme.addStroke(btn, Theme.COL_WOOD_DARK, 1.5)

		local im = Instance.new("ImageLabel")
		im.AnchorPoint = Vector2.new(0.5, 0)
		im.Position = UDim2.new(0.5, 0, 0, 5)
		im.Size = UDim2.fromOffset(44, 44)
		im.BackgroundTransparency = 1
		im.Image = imgId
		im.ScaleType = Enum.ScaleType.Fit
		im.ZIndex = 27
		im.Parent = btn

		local lbl = Theme.makeLabel(btn, label, UDim2.new(1, -4, 0, 18), UDim2.new(0, 2, 1, -20), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, true)
		lbl.ZIndex = 28
		Theme.addTextOutline(lbl, Theme.COL_WOOD_DARK, 1.6)

		local dot = Instance.new("Frame")
		dot.Position = UDim2.new(1, -14, 0, 3)
		dot.Size = UDim2.fromOffset(11, 11)
		dot.BackgroundColor3 = Theme.COL_RED_LIGHT
		dot.BorderSizePixel = 0
		dot.Visible = false
		dot.ZIndex = 29
		dot.Parent = btn
		Theme.addCorner(dot, 99)
		Theme.addStroke(dot, Theme.COL_CREAM_TEXT, 1.3)
		tileDots[key] = dot

		btn.MouseButton1Click:Connect(function()
			setDrawerOpen(false)
			cb()
		end)
	end

	-- Helper to build uniform parchment modals with click-outside-to-close + anti-superposition
	local drawerSubBackdrops: { Frame } = {}
	local function makeModalShell(name: string, title: string, maxW: number, maxH: number): (Frame, Frame, () -> ())
		local bd: Frame
		bd = ModalManager.makeDismissBackdrop(parentGui, name, 62, Color3.fromHex("#120A06"), 0.42, function()
			bd.Visible = false
			ModalManager.notifyClosed("LeftDrawerModal")
		end)
		table.insert(drawerSubBackdrops, bd)

		local win = Instance.new("Frame")
		win.AnchorPoint = Vector2.new(0.5, 0.5)
		win.Position = UDim2.fromScale(0.5, 0.5)
		win.Size = UDim2.fromScale(0.90, 0.82)
		win.Active = true
		win.ZIndex = 63
		win.Parent = bd
		Theme.styleParchment(win, 14, Theme.COL_WOOD_DARK)
		local con = Instance.new("UISizeConstraint")
		con.MaxSize = Vector2.new(maxW, maxH)
		con.Parent = win

		Theme.makeRibbonHeader(win, title, 67)
		local closeB = Theme.makeButton(win, "X", UDim2.fromOffset(40, 40), UDim2.new(0.5, -20, 1, -18), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 17)
		closeB.ZIndex = 69
		Theme.addCorner(closeB, 99)
		closeB.MouseButton1Click:Connect(function()
			bd.Visible = false
			ModalManager.notifyClosed("LeftDrawerModal")
		end)

		return bd, win, function()
			ModalManager.openExclusive("LeftDrawerModal")
			bd.Visible = true
		end
	end

	-- =========================================================================
	-- 2. E-MAIL MODAL
	-- =========================================================================
	local mailBd, mailWin = makeModalShell("MailModalBackdrop", "Messagerie Royale", 500, 520)
	local mailScroll = Instance.new("ScrollingFrame")
	mailScroll.Position = UDim2.fromOffset(14, 36)
	mailScroll.Size = UDim2.new(1, -28, 1, -112)
	mailScroll.BackgroundColor3 = Theme.COL_PARCHMENT_CARD
	mailScroll.BorderSizePixel = 0
	mailScroll.ScrollBarThickness = 5
	mailScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	mailScroll.CanvasSize = UDim2.new()
	mailScroll.ZIndex = 64
	mailScroll.Parent = mailWin
	Theme.addCorner(mailScroll, 10)
	Theme.addStroke(mailScroll, Theme.COL_WOOD_STROKE, 1.5)
	local mailList = Instance.new("UIListLayout")
	mailList.Padding = UDim.new(0, 8)
	mailList.Parent = mailScroll
	local mailPad = Instance.new("UIPadding")
	mailPad.PaddingTop = UDim.new(0, 8)
	mailPad.PaddingBottom = UDim.new(0, 8)
	mailPad.PaddingLeft = UDim.new(0, 8)
	mailPad.PaddingRight = UDim.new(0, 8)
	mailPad.Parent = mailScroll

	local claimAllMailBtn = Theme.makeButton(mailWin, "Tout Réclamer", UDim2.fromOffset(200, 40), UDim2.new(0.5, -100, 1, -68), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 14)
	claimAllMailBtn.Name = "ClaimAllMailBtn"
	claimAllMailBtn.ZIndex = 66
	claimAllMailBtn.MouseButton1Click:Connect(function()
		sendAction("ClaimAllMails")
	end)

	local function formatMailRewards(m: Types.MailItem): string
		local parts: { string } = {}
		if m.gems and m.gems > 0 then
			table.insert(parts, `+{m.gems} 💎`)
		end
		if m.gold and m.gold > 0 then
			table.insert(parts, `+{m.gold} Or`)
		end
		if m.lanternCharges and m.lanternCharges > 0 then
			table.insert(parts, `+{m.lanternCharges} Lampes`)
		end
		if m.petTickets and m.petTickets > 0 then
			table.insert(parts, `+{m.petTickets} T.Pets`)
		end
		if m.skillTickets and m.skillTickets > 0 then
			table.insert(parts, `+{m.skillTickets} T.Sorts`)
		end
		if m.hammers and m.hammers > 0 then
			table.insert(parts, `+{m.hammers} 🔨`)
		end
		if m.sealStones and m.sealStones > 0 then
			table.insert(parts, `+{m.sealStones} Pierres`)
		end
		if m.essence and m.essence > 0 then
			table.insert(parts, `+{m.essence} Essence`)
		end
		return table.concat(parts, " · ")
	end

	local function refreshMailModal(state: Types.ClientStateSnapshot)
		for _, ch in mailScroll:GetChildren() do
			if not ch:IsA("UIListLayout") and not ch:IsA("UIPadding") then
				ch:Destroy()
			end
		end
		for _, m in state.profile.social.mails do
			local card = Instance.new("Frame")
			card.Size = UDim2.new(1, -6, 0, 96)
			card.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
			card.ZIndex = 65
			card.Parent = mailScroll
			Theme.addCorner(card, 10)
			Theme.addStroke(card, if m.claimed then Theme.COL_INK_MUTED else Theme.COL_GOLD_MAIN, 1.8)

			Theme.makeLabel(card, m.title, UDim2.new(1, -124, 0, 22), UDim2.fromOffset(10, 6), Theme.COL_INK_DARK, 14, Enum.TextXAlignment.Left, true).ZIndex = 66
			Theme.makeLabel(card, `De : {m.sender}`, UDim2.new(1, -124, 0, 16), UDim2.fromOffset(10, 26), Theme.COL_INK_MUTED, 11, Enum.TextXAlignment.Left, false).ZIndex = 66
			Theme.makeLabel(card, m.body, UDim2.new(1, -124, 0, 30), UDim2.fromOffset(10, 42), Theme.COL_INK_DARK, 10, Enum.TextXAlignment.Left, false).ZIndex = 66
			Theme.makeLabel(card, formatMailRewards(m), UDim2.new(1, -124, 0, 18), UDim2.fromOffset(10, 74), Theme.COL_GREEN_DARK, 11, Enum.TextXAlignment.Left, true).ZIndex = 66

			local cBtn = Theme.makeButton(card, if m.claimed then "Réclamé ✓" else "Réclamer", UDim2.fromOffset(106, 36), UDim2.new(1, -114, 0.5, -18), if m.claimed then Theme.COL_WOOD_TOP else Theme.COL_GREEN_LIGHT, if m.claimed then Theme.COL_WOOD_BOT else Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 12)
			cBtn.ZIndex = 67
			if not m.claimed then
				local mid = m.id
				cBtn.MouseButton1Click:Connect(function()
					sendAction("ClaimMail", mid)
				end)
			end
		end
	end

	-- =========================================================================
	-- 3. ROUE DE LA FORTUNE MODAL
	-- =========================================================================
	local wheelBd, wheelWin = makeModalShell("WheelModalBackdrop", "Roue de la Fortune", 460, 510)
	local wheelCountLbl = Theme.makeLabel(wheelWin, "Tours gratuits : 2/2", UDim2.new(1, -28, 0, 24), UDim2.fromOffset(14, 38), Theme.COL_INK_DARK, 14, Enum.TextXAlignment.Center, true)
	wheelCountLbl.ZIndex = 65

	local wheelArena = Instance.new("Frame")
	wheelArena.AnchorPoint = Vector2.new(0.5, 0)
	wheelArena.Position = UDim2.new(0.5, 0, 0, 68)
	wheelArena.Size = UDim2.fromOffset(296, 296)
	wheelArena.ZIndex = 64
	wheelArena.Parent = wheelWin
	Theme.styleWood(wheelArena, 999, Theme.COL_GOLD_LIGHT)

	local wheelCenterImg = Instance.new("ImageLabel")
	wheelCenterImg.AnchorPoint = Vector2.new(0.5, 0.5)
	wheelCenterImg.Position = UDim2.fromScale(0.5, 0.5)
	wheelCenterImg.Size = UDim2.fromOffset(82, 82)
	wheelCenterImg.BackgroundTransparency = 1
	wheelCenterImg.Image = AssetIds.DRAWER.Wheel
	wheelCenterImg.ScaleType = Enum.ScaleType.Fit
	wheelCenterImg.ZIndex = 67
	wheelCenterImg.Parent = wheelArena

	local wheelNodes: { { card: Frame, stroke: UIStroke } } = {}
	for i, pz in DrawerConfig.WHEEL_PRIZES do
		local ang = math.rad(-90 + (i - 1) * 45)
		local r = 98
		local nx = math.floor(math.cos(ang) * r + 0.5)
		local ny = math.floor(math.sin(ang) * r + 0.5)

		local wedge = Instance.new("Frame")
		wedge.AnchorPoint = Vector2.new(0.5, 0.5)
		wedge.Position = UDim2.new(0.5, nx, 0.5, ny)
		wedge.Size = UDim2.fromOffset(74, 56)
		wedge.ZIndex = 66
		wedge.Parent = wheelArena
		local wst = Theme.styleRarityTile(wedge, Color3.fromHex(pz.hex), 10, true)
		local pLbl = Theme.makeLabel(wedge, pz.label, UDim2.fromScale(0.92, 0.90), UDim2.fromScale(0.04, 0.05), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, true)
		pLbl.ZIndex = 68
		Theme.addTextOutline(pLbl, Theme.COL_WOOD_DARK, 1.6)
		wheelNodes[i] = { card = wedge, stroke = wst }
	end

	local wheelResultLbl = Theme.makeLabel(wheelWin, "Tentez votre chance pour gagner des récompenses !", UDim2.new(1, -28, 0, 24), UDim2.new(0, 14, 1, -124), Theme.COL_GREEN_DARK, 13, Enum.TextXAlignment.Center, true)
	wheelResultLbl.ZIndex = 65

	local spinWheelBtn = Theme.makeButton(wheelWin, "Tourner (Gratuit)", UDim2.fromOffset(220, 44), UDim2.new(0.5, -110, 1, -90), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 15)
	spinWheelBtn.Name = "SpinWheelBtn"
	spinWheelBtn.ZIndex = 66
	spinWheelBtn.MouseButton1Click:Connect(function()
		local freeLeft = 0
		if latestState then
			local today = DrawerConfig.getTodayKey()
			local sc = latestState.profile.social
			local used = if sc.wheelDay == today then sc.wheelSpinsUsed else 0
			freeLeft = math.max(0, DrawerConfig.FREE_SPINS_PER_DAY - used)
		end
		sendAction("SpinFortuneWheel", freeLeft <= 0)
	end)

	local function refreshWheelModal(state: Types.ClientStateSnapshot)
		local sc = state.profile.social
		local today = DrawerConfig.getTodayKey()
		local used = if sc.wheelDay == today then sc.wheelSpinsUsed else 0
		local freeLeft = math.max(0, DrawerConfig.FREE_SPINS_PER_DAY - used)
		wheelCountLbl.Text = `Tours gratuits aujourd'hui : {freeLeft}/{DrawerConfig.FREE_SPINS_PER_DAY}`
		spinWheelBtn.Text = if freeLeft > 0 then `Tourner (Gratuit · {freeLeft})` else `Tourner ({DrawerConfig.GEM_SPIN_COST} 💎)`
		local g = spinWheelBtn:FindFirstChildOfClass("UIGradient")
		if g then
			g.Color = if freeLeft > 0 then ColorSequence.new(Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK) else ColorSequence.new(Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK)
		end
		local lastIdx = sc.lastWheelPrizeIdx
		if lastIdx and DrawerConfig.WHEEL_PRIZES[lastIdx] then
			wheelResultLbl.Text = `Dernier lot gagné : {DrawerConfig.WHEEL_PRIZES[lastIdx].label} !`
		else
			wheelResultLbl.Text = "2 tours gratuits chaque jour !"
		end
		for idx, node in wheelNodes do
			if lastIdx == idx then
				node.stroke.Color = Theme.COL_GOLD_LIGHT
				node.stroke.Thickness = 3.5
			else
				node.stroke.Color = Color3.fromHex(DrawerConfig.WHEEL_PRIZES[idx].hex):Lerp(Color3.new(1, 1, 1), 0.45)
				node.stroke.Thickness = 2
			end
		end
	end

	-- =========================================================================
	-- 4. CONNEXION 7 JOURS MODAL
	-- =========================================================================
	local loginBd, loginWin = makeModalShell("Login7ModalBackdrop", "Connexion 7 Jours", 490, 490)
	local loginGridFrame = Instance.new("Frame")
	loginGridFrame.Position = UDim2.fromOffset(16, 44)
	loginGridFrame.Size = UDim2.new(1, -32, 1, -124)
	loginGridFrame.BackgroundTransparency = 1
	loginGridFrame.ZIndex = 64
	loginGridFrame.Parent = loginWin
	local loginGrid = Instance.new("UIGridLayout")
	loginGrid.CellSize = UDim2.new(0.238, 0, 0, 134)
	loginGrid.CellPadding = UDim2.fromScale(0.016, 0.03)
	loginGrid.Parent = loginGridFrame

	local loginCards: { { stroke: UIStroke, badge: TextLabel } } = {}
	for _, rew in DrawerConfig.LOGIN_7_REWARDS do
		local c = Instance.new("Frame")
		c.ZIndex = 65
		c.Parent = loginGridFrame
		local col = if rew.day == 7 then Theme.COL_GOLD_MAIN else Theme.COL_BLUE_LIGHT
		local st = Theme.styleRarityTile(c, col, 10, true)
		local dayLbl = Theme.makeLabel(c, rew.title, UDim2.new(1, -6, 0, 22), UDim2.fromOffset(3, 6), Theme.COL_GOLD_LIGHT, 13, Enum.TextXAlignment.Center, true)
		dayLbl.ZIndex = 67
		Theme.addTextOutline(dayLbl, Theme.COL_WOOD_DARK, 1.5)
		local sumLbl = Theme.makeLabel(c, rew.summary, UDim2.new(1, -10, 0, 62), UDim2.fromOffset(5, 32), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, true)
		sumLbl.ZIndex = 67
		Theme.addTextOutline(sumLbl, Theme.COL_WOOD_DARK, 1.4)
		local bLbl = Theme.makeLabel(c, "À venir", UDim2.new(1, -6, 0, 20), UDim2.new(0, 3, 1, -26), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, true)
		bLbl.ZIndex = 67
		Theme.addTextOutline(bLbl, Theme.COL_WOOD_DARK, 1.4)
		loginCards[rew.day] = { stroke = st, badge = bLbl }
	end

	local claimLoginBtn = Theme.makeButton(loginWin, "Réclamer Jour 1", UDim2.fromOffset(220, 42), UDim2.new(0.5, -110, 1, -70), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 14)
	claimLoginBtn.Name = "ClaimLoginBtn"
	claimLoginBtn.ZIndex = 66
	claimLoginBtn.MouseButton1Click:Connect(function()
		sendAction("ClaimLoginDay")
	end)

	local function refreshLoginModal(state: Types.ClientStateSnapshot)
		local sc = state.profile.social
		local today = DrawerConfig.getTodayKey()
		local claimedN = sc.loginDaysClaimed
		local canToday = claimedN < 7 and sc.lastLoginClaimDay ~= today
		for d = 1, 7 do
			local ui = loginCards[d]
			if d <= claimedN then
				ui.badge.Text = "Réclamé ✓"
				ui.badge.TextColor3 = Theme.COL_GREEN_LIGHT
				ui.stroke.Color = Theme.COL_GREEN_LIGHT
			elseif d == claimedN + 1 and canToday then
				ui.badge.Text = "Disponible !"
				ui.badge.TextColor3 = Theme.COL_GOLD_LIGHT
				ui.stroke.Color = Theme.COL_GOLD_LIGHT
			else
				ui.badge.Text = `Jour {d}`
				ui.badge.TextColor3 = Theme.COL_CREAM_TEXT
				ui.stroke.Color = Theme.COL_WOOD_STROKE
			end
		end
		if claimedN >= 7 then
			claimLoginBtn.Text = "Série 7 Jours terminée ✓"
		elseif canToday then
			claimLoginBtn.Text = `Réclamer Jour {claimedN + 1}`
		else
			claimLoginBtn.Text = `Revenez demain (J.{claimedN}/7)`
		end
	end

	-- =========================================================================
	-- 5. CLASSEMENT SERVEUR MODAL
	-- =========================================================================
	local rankBd, rankWin = makeModalShell("RankingModalBackdrop", "Classement Puissance", 480, 500)
	local rankScroll = Instance.new("ScrollingFrame")
	rankScroll.Position = UDim2.fromOffset(14, 38)
	rankScroll.Size = UDim2.new(1, -28, 1, -68)
	rankScroll.BackgroundColor3 = Theme.COL_PARCHMENT_CARD
	rankScroll.BorderSizePixel = 0
	rankScroll.ScrollBarThickness = 5
	rankScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	rankScroll.CanvasSize = UDim2.new()
	rankScroll.ZIndex = 64
	rankScroll.Parent = rankWin
	Theme.addCorner(rankScroll, 10)
	Theme.addStroke(rankScroll, Theme.COL_WOOD_STROKE, 1.5)
	local rankList = Instance.new("UIListLayout")
	rankList.Padding = UDim.new(0, 6)
	rankList.Parent = rankScroll
	local rankPad = Instance.new("UIPadding")
	rankPad.PaddingTop = UDim.new(0, 8)
	rankPad.PaddingBottom = UDim.new(0, 8)
	rankPad.PaddingLeft = UDim.new(0, 8)
	rankPad.PaddingRight = UDim.new(0, 8)
	rankPad.Parent = rankScroll

	local function refreshRankingModal(state: Types.ClientStateSnapshot)
		for _, ch in rankScroll:GetChildren() do
			if not ch:IsA("UIListLayout") and not ch:IsA("UIPadding") then
				ch:Destroy()
			end
		end
		local entries: { { name: string, pwr: number, clsName: string, isMe: boolean } } = {}
		local myName = if lp then lp.DisplayName else "Champi"
		local myCls = GameConfig.getClassDef(state.profile.heroClass or "novice").name
		table.insert(entries, { name = `{myName} (Vous)`, pwr = state.stats.power, clsName = myCls, isMe = true })
		for _, pl in Players:GetPlayers() do
			if pl ~= lp then
				local ls = pl:FindFirstChild("leaderstats")
				local pwrVal = ls and ls:FindFirstChild("Puissance") :: IntValue?
				table.insert(entries, {
					name = pl.DisplayName,
					pwr = if pwrVal then pwrVal.Value else 150,
					clsName = "Aventurier",
					isMe = false,
				})
			end
		end
		if #entries < 5 then
			local rivals = {
				{ name = "Archimage Tanuki", pwr = math.max(950, math.floor(state.stats.power * 1.45)), clsName = "Prophète" },
				{ name = "Kenshin Chanterelle", pwr = math.max(620, math.floor(state.stats.power * 1.12)), clsName = "Berserker" },
				{ name = "Yuna Flèche d'Or", pwr = math.max(380, math.floor(state.stats.power * 0.85)), clsName = "Archère sacrée" },
				{ name = "Mochi Gardien", pwr = math.max(210, math.floor(state.stats.power * 0.55)), clsName = "Guerrier" },
			}
			for _, rv in rivals do
				table.insert(entries, { name = rv.name, pwr = rv.pwr, clsName = rv.clsName, isMe = false })
			end
		end
		table.sort(entries, function(a, b)
			return a.pwr > b.pwr
		end)
		for idx, e in entries do
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -6, 0, 48)
			row.BackgroundColor3 = if e.isMe then Color3.fromHex("#FFF1C2") else Theme.COL_PARCHMENT_TOP
			row.ZIndex = 65
			row.Parent = rankScroll
			Theme.addCorner(row, 8)
			Theme.addStroke(row, if e.isMe then Theme.COL_GOLD_MAIN else Theme.COL_WOOD_STROKE, if e.isMe then 2.4 else 1.4)
			local badgeCol = if idx == 1 then Theme.COL_GOLD_MAIN elseif idx == 2 then Color3.fromHex("#94A3B8") elseif idx == 3 then Color3.fromHex("#D97706") else Theme.COL_WOOD_BOT
			Theme.makePillBadge(row, `#{idx}`, badgeCol, UDim2.fromOffset(8, 11), UDim2.fromOffset(38, 26)).ZIndex = 66
			Theme.makeLabel(row, `{e.name}  ({e.clsName})`, UDim2.new(1, -172, 1, 0), UDim2.fromOffset(54, 0), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Left, true).ZIndex = 66
			Theme.makeLabel(row, `{Theme.formatNum(e.pwr)} PWR`, UDim2.fromOffset(112, 48), UDim2.new(1, -120, 0, 0), Theme.COL_RED_DARK, 13, Enum.TextXAlignment.Right, true).ZIndex = 66
		end
	end

	-- =========================================================================
	-- 6. MANUEL DE COMBAT & INVENTAIRE DE VOYAGE MODALS
	-- =========================================================================
	local manBd, manWin = makeModalShell("ManualModalBackdrop", "Manuel de Combat", 490, 500)
	local manScroll = Instance.new("ScrollingFrame")
	manScroll.Position = UDim2.fromOffset(16, 40)
	manScroll.Size = UDim2.new(1, -32, 1, -72)
	manScroll.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
	manScroll.BorderSizePixel = 0
	manScroll.ScrollBarThickness = 5
	manScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	manScroll.CanvasSize = UDim2.new()
	manScroll.ZIndex = 64
	manScroll.Parent = manWin
	Theme.addCorner(manScroll, 10)
	Theme.addStroke(manScroll, Theme.COL_WOOD_STROKE, 1.5)
	local manTxt = table.concat({
		"CODEX OFFICIEL CHAMPIGNON (Formules & Builds) :",
		"",
		"1. Stats Clés en Combat :",
		"• Critique : chance de frapper avec Multiplicateur Crit (1.80x+).",
		"• Combo : déclenche une attaque supplémentaire instantanée.",
		"• Contre-attaque : riposte immédiate lorsqu'un ennemi attaque.",
		"• Évasion / Étourdissement : esquive totale ou blocage du boss.",
		"",
		"2. Branches de Classes (Lv.15 à Lv.100+) :",
		"• Guerrier -> Berserker : PV élevés, Contre & Régénération.",
		"• Archer -> Dieu des Flèches : Vitesse d'ATQ, Combo & Crit.",
		"• Mage -> Prophète / Seigneur Sombre : Dégâts Sorts & CD réduit.",
		"",
		"3. Temple des Flammes & Enchantement d'Artéfact :",
		"• Runes S1..S3 : PV / ATQ / DEF fixes. Runes S4..S6 : Crit/Combo/RES.",
		"• 2 pièces du même Set = +5%  |  4 pièces = +15% !",
		"",
		"4. Sets de Build & Possession Globale :",
		"• Tous les Acolytes & Sorts possédés boostent PV, ATQ & DEF basiques.",
	}, "\n")
	local manLbl = Theme.makeLabel(manScroll, manTxt, UDim2.new(1, -24, 0, 460), UDim2.fromOffset(12, 12), Theme.COL_INK_DARK, 12, Enum.TextXAlignment.Left, false)
	manLbl.TextYAlignment = Enum.TextYAlignment.Top
	manLbl.ZIndex = 65

	local bagBd, bagWin = makeModalShell("TravelBagModalBackdrop", "Inventaire de Voyage", 470, 440)
	local bagLbl = Theme.makeLabel(bagWin, "", UDim2.new(1, -36, 1, -76), UDim2.fromOffset(18, 44), Theme.COL_INK_DARK, 14, Enum.TextXAlignment.Left, false)
	bagLbl.TextYAlignment = Enum.TextYAlignment.Top
	bagLbl.ZIndex = 65
	local function refreshBagModal(state: Types.ClientStateSnapshot)
		local p = state.profile
		local runesN = if p.enchant then #p.enchant.bag else 0
		local stones = if p.enchant then p.enchant.sealStones else 0
		local ess = if p.enchant then p.enchant.essence else 0
		bagLbl.Text = table.concat({
			`Or : {Theme.formatNum(p.gold)}`,
			`Diamants : {Theme.formatNum(p.gems)}`,
			`Lampes Magiques : {Theme.formatNum(p.lanternCharges)} (Niv.{p.lanternLevel})`,
			``,
			`Tickets Acolyte : {Theme.formatNum(p.petTickets)}`,
			`Tickets Sort : {Theme.formatNum(p.skillTickets)}`,
			`Marteaux Divins : {Theme.formatNum(p.hammers)}`,
			``,
			`Pierres de Sceau : {stones}  |  Essence de Rune : {ess}`,
			`Runes en sac : {runesN}/60`,
			`Éclats de Relique : {if p.relics then p.relics.shards else 0}`,
			`Pièces de Clan : {if p.clan then p.clan.clanCoins else 0}  |  Médailles Arène : {if p.arena then p.arena.arenaCoins else 0}`,
		}, "\n")
	end

	-- Populate Drawer Grid Icons
	local function openSubModal(bd: Frame)
		ModalManager.openExclusive("LeftDrawerModal")
		for _, other in drawerSubBackdrops do
			other.Visible = false
		end
		bd.Visible = true
	end

	ModalManager.register("LeftDrawerModal", function()
		setDrawerOpen(false)
		for _, bd in drawerSubBackdrops do
			bd.Visible = false
		end
	end)

	addDrawerTile("Mail", "E-mail", AssetIds.DRAWER.Mail, function()
		if latestState then
			refreshMailModal(latestState)
		end
		openSubModal(mailBd)
	end)
	addDrawerTile("Wheel", "Roue", AssetIds.DRAWER.Wheel, function()
		if latestState then
			refreshWheelModal(latestState)
		end
		openSubModal(wheelBd)
	end)
	addDrawerTile("Login7", "Connexion", AssetIds.DRAWER.Login7, function()
		if latestState then
			refreshLoginModal(latestState)
		end
		openSubModal(loginBd)
	end)
	addDrawerTile("Ranking", "Classement", AssetIds.DRAWER.Ranking, function()
		if latestState then
			refreshRankingModal(latestState)
		end
		openSubModal(rankBd)
	end)
	addDrawerTile("Manual", "Manuel", AssetIds.DRAWER.Manual, function()
		openSubModal(manBd)
	end)
	addDrawerTile("Bag", "Inventaire", AssetIds.DRAWER.Backpack, function()
		if latestState then
			refreshBagModal(latestState)
		end
		openSubModal(bagBd)
	end)
	addDrawerTile("Shop", "Avantages", AssetIds.DAILY_GIFT_ICON, callbacks.openShop)
	addDrawerTile("Quests", "Quêtes", AssetIds.LOM_UI.NavPass, callbacks.openQuests)
	addDrawerTile("Wardrobe", "Garde-Robe", AssetIds.HERO_CLASSES.Novice, callbacks.openWardrobe)
	addDrawerTile("Artifact", "Artéfact", (AssetIds.ARTIFACTS and AssetIds.ARTIFACTS.ice_lance) or AssetIds.UI_ICONS.ArtifactIce, callbacks.openArtifact)

	return {
		closeDrawer = function()
			setDrawerOpen(false)
		end,
		update = function(state: Types.ClientStateSnapshot)
			latestState = state
			local p = state.profile
			local cls = GameConfig.getClassDef(p.heroClass or "novice")
			avatarImg.Image = AssetIds.getHeroClassSprite(p.heroClass or "novice", cls.branch)

			local counts = DrawerConfig.countNotifications(p.social)
			toggleDot.Visible = counts.total > 0
			if tileDots.Mail then
				tileDots.Mail.Visible = counts.mail > 0
			end
			if tileDots.Wheel then
				tileDots.Wheel.Visible = counts.wheel > 0
			end
			if tileDots.Login7 then
				tileDots.Login7.Visible = counts.login7
			end
			if tileDots.Quests then
				tileDots.Quests.Visible = p.unclaimedQuestCount > 0
			end
			if tileDots.Shop then
				tileDots.Shop.Visible = (p.lastDailyGiftDay or 0) ~= DrawerConfig.getTodayKey()
			end

			if mailBd.Visible then
				refreshMailModal(state)
			end
			if wheelBd.Visible then
				refreshWheelModal(state)
			end
			if loginBd.Visible then
				refreshLoginModal(state)
			end
			if rankBd.Visible then
				refreshRankingModal(state)
			end
			if bagBd.Visible then
				refreshBagModal(state)
			end
		end,
	}
end

return LeftDrawerUI
