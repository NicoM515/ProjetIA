--!strict
-- WorldBossUI: Traversée de la Porte d'Abîme (Boss Mondial Inter-Joueurs, IMG_4910)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local AssetIds = require(Shared:WaitForChild("AssetIds") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)
local WorldBossConfig = require(Shared:WaitForChild("WorldBossConfig") :: ModuleScript)
local AudioFeedback = require(script.Parent.AudioFeedback)
local ModalManager = require(script.Parent.ModalManager)
local Theme = require(script.Parent.Theme)

local WorldBossUI = {}

export type Controller = {
	open: () -> (),
	close: () -> (),
	update: (state: Types.ClientStateSnapshot) -> (),
}

local function getHeroAvatar(heroClass: string?): string
	if heroClass and AssetIds.HERO_CLASSES and AssetIds.HERO_CLASSES[heroClass] then
		return AssetIds.HERO_CLASSES[heroClass]
	end
	return AssetIds.HERO
end

function WorldBossUI.mount(
	parentGui: ScreenGui,
	sendAction: (action: string, arg1: any?, arg2: any?) -> ()
): Controller
	local latestState: Types.ClientStateSnapshot? = nil

	local backdrop: Frame
	backdrop = ModalManager.makeDismissBackdrop(parentGui, "WorldBossBackdrop", 74, Color3.fromHex("#130C18"), 0.42, function()
		backdrop.Visible = false
		ModalManager.notifyClosed("WorldBossUI")
	end)

	local win = Instance.new("Frame")
	win.Name = "WorldBossWindow"
	win.AnchorPoint = Vector2.new(0.5, 0.5)
	win.Position = UDim2.fromScale(0.5, 0.5)
	win.Size = UDim2.fromScale(0.92, 0.84)
	win.Active = true
	win.ZIndex = 75
	win.Parent = backdrop
	Theme.styleWoodPlanks(win, 14, Theme.COL_WOOD_DARK)
	local winMax = Instance.new("UISizeConstraint")
	winMax.MaxSize = Vector2.new(620, 640)
	winMax.Parent = win

	Theme.makeRibbonHeader(win, "Porte d'Abîme (Boss)", 82)

	local closeBtn = Theme.makeButton(win, "X", UDim2.fromOffset(42, 42), UDim2.new(0.5, -21, 1, -18), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 18)
	closeBtn.Name = "WorldBossCloseBtn"
	closeBtn.ZIndex = 86
	Theme.addCorner(closeBtn, 99)

	local body = Instance.new("Frame")
	body.Position = UDim2.fromOffset(12, 34)
	body.Size = UDim2.new(1, -24, 1, -62)
	body.BackgroundTransparency = 1
	body.ZIndex = 76
	body.Parent = win

	-- 1. Hero Artwork Stage Banner (IMG_4910: Cerberus hounds + Strongest Warrior + Live Stats)
	local heroCard = Instance.new("Frame")
	heroCard.Position = UDim2.fromOffset(0, 0)
	heroCard.Size = UDim2.new(1, 0, 0, 212)
	heroCard.BackgroundColor3 = Color3.fromHex("#1B102E")
	heroCard.ClipsDescendants = true
	heroCard.ZIndex = 76
	heroCard.Parent = body
	Theme.addCorner(heroCard, 12)
	Theme.addStroke(heroCard, Theme.COL_GOLD_MAIN, 2)

	local artImg = Instance.new("ImageLabel")
	artImg.Size = UDim2.fromScale(1, 1)
	artImg.BackgroundTransparency = 1
	artImg.Image = (AssetIds.CHANTIER_U and AssetIds.CHANTIER_U.AbyssWorldBanner) or AssetIds.BOSS
	artImg.ScaleType = Enum.ScaleType.Crop
	artImg.ZIndex = 76
	artImg.Parent = heroCard

	local shade = Instance.new("Frame")
	shade.Position = UDim2.fromScale(0, 0.50)
	shade.Size = UDim2.fromScale(1, 0.50)
	shade.BackgroundColor3 = Color3.fromHex("#0D0716")
	shade.BackgroundTransparency = 0.25
	shade.BorderSizePixel = 0
	shade.ZIndex = 77
	shade.Parent = heroCard
	local shadeGrad = Instance.new("UIGradient")
	shadeGrad.Rotation = 90
	shadeGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.45, 0.35),
		NumberSequenceKeypoint.new(1, 0.12),
	})
	shadeGrad.Parent = shade

	-- Top-left Ranking & Rewards Icon Pills
	local rankBtn = Theme.makeButton(heroCard, "Classement", UDim2.fromOffset(88, 28), UDim2.fromOffset(8, 8), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 11)
	rankBtn.Name = "WorldBossRankBtn"
	rankBtn.ZIndex = 79
	Theme.setDarkButtonText(rankBtn, true)

	local strongLbl = Theme.makeLabel(heroCard, "Guerrier le plus puissant :\nFanziFR (1.5K)", UDim2.fromOffset(174, 34), UDim2.new(1, -182, 0, 8), Theme.COL_GOLD_LIGHT, 11, Enum.TextXAlignment.Right, true)
	strongLbl.ZIndex = 79
	Theme.addTextOutline(strongLbl, Theme.COL_WOOD_DARK, 1.8)

	local strongAvatar = Instance.new("ImageLabel")
	strongAvatar.AnchorPoint = Vector2.new(1, 0)
	strongAvatar.Position = UDim2.new(1, -12, 0, 44)
	strongAvatar.Size = UDim2.fromOffset(48, 48)
	strongAvatar.BackgroundTransparency = 1
	strongAvatar.Image = AssetIds.HERO
	strongAvatar.ScaleType = Enum.ScaleType.Fit
	strongAvatar.ZIndex = 79
	strongAvatar.Parent = heroCard

	local livePlayersLbl = Theme.makeLabel(heroCard, "Nombre de joueurs en temps réel : 1", UDim2.new(1, -16, 0, 20), UDim2.new(0, 8, 1, -66), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Center, true)
	livePlayersLbl.ZIndex = 79
	Theme.addTextOutline(livePlayersLbl, Theme.COL_WOOD_DARK, 1.8)

	local prefTitleLbl = Theme.makeLabel(heroCard, "Préférences alimentaires aujourd'hui :", UDim2.new(1, -16, 0, 18), UDim2.new(0, 8, 1, -44), Theme.COL_GOLD_LIGHT, 11, Enum.TextXAlignment.Center, true)
	prefTitleLbl.ZIndex = 79
	Theme.addTextOutline(prefTitleLbl, Theme.COL_WOOD_DARK, 1.6)

	local prefDescLbl = Theme.makeLabel(heroCard, "Dégâts de compétence subis par Cerbère +20%", UDim2.new(1, -16, 0, 20), UDim2.new(0, 8, 1, -24), Color3.fromHex("#FDE047"), 12, Enum.TextXAlignment.Center, true)
	prefDescLbl.ZIndex = 79
	Theme.addTextOutline(prefDescLbl, Theme.COL_WOOD_DARK, 1.8)

	-- 2. Terracotta Player Row (Non classé / Rang | Avatar | Nom + Lv | Dégâts)
	local meCard = Instance.new("Frame")
	meCard.Position = UDim2.fromOffset(0, 220)
	meCard.Size = UDim2.new(1, 0, 0, 62)
	meCard.BackgroundColor3 = Color3.fromHex("#C06E63")
	meCard.ZIndex = 77
	meCard.Parent = body
	Theme.addCorner(meCard, 10)
	Theme.addStroke(meCard, Theme.COL_WOOD_DARK, 2)

	local myRankLbl = Theme.makeLabel(meCard, "Non\nclassé", UDim2.fromOffset(66, 48), UDim2.fromOffset(6, 7), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Center, true)
	myRankLbl.ZIndex = 78
	Theme.addTextOutline(myRankLbl, Theme.COL_WOOD_DARK, 1.4)

	local myTile = Instance.new("Frame")
	myTile.Position = UDim2.fromOffset(76, 8)
	myTile.Size = UDim2.fromOffset(46, 46)
	myTile.ZIndex = 78
	myTile.Parent = meCard
	Theme.styleRarityTile(myTile, Theme.COL_GOLD_MAIN, 8, true)

	local myPortrait = Instance.new("ImageLabel")
	myPortrait.AnchorPoint = Vector2.new(0.5, 0.5)
	myPortrait.Position = UDim2.fromScale(0.5, 0.5)
	myPortrait.Size = UDim2.fromScale(0.88, 0.88)
	myPortrait.BackgroundTransparency = 1
	myPortrait.Image = AssetIds.HERO
	myPortrait.ScaleType = Enum.ScaleType.Fit
	myPortrait.ZIndex = 79
	myPortrait.Parent = myTile

	local myNameLbl = Theme.makeLabel(meCard, "Héros\nNiv.1", UDim2.new(1, -240, 0, 44), UDim2.fromOffset(130, 9), Theme.COL_CREAM_TEXT, 13, Enum.TextXAlignment.Left, true)
	myNameLbl.ZIndex = 78
	Theme.addTextOutline(myNameLbl, Theme.COL_WOOD_DARK, 1.4)

	local myDmgLbl = Theme.makeLabel(meCard, "Dégâts :\n0", UDim2.fromOffset(102, 46), UDim2.new(1, -110, 0, 8), Color3.fromHex("#FDE047"), 12, Enum.TextXAlignment.Right, true)
	myDmgLbl.ZIndex = 78
	Theme.addTextOutline(myDmgLbl, Theme.COL_WOOD_DARK, 1.4)

	-- 3. Server Damage Progress Bar & 3 Claimable Chests (IMG_4910)
	local srvPanel = Instance.new("Frame")
	srvPanel.Position = UDim2.fromOffset(0, 290)
	srvPanel.Size = UDim2.new(1, 0, 0, 128)
	srvPanel.ZIndex = 77
	srvPanel.Parent = body
	Theme.styleDarkCard(srvPanel, 12, Theme.COL_GOLD_MAIN)

	local srvTitle = Theme.makeLabel(srvPanel, "✦ Progression des dégâts du serveur ✦", UDim2.new(1, -16, 0, 24), UDim2.fromOffset(8, 6), Theme.COL_GOLD_LIGHT, 13, Enum.TextXAlignment.Center, true)
	srvTitle.ZIndex = 78

	local srvTotalLbl = Theme.makeLabel(srvPanel, "Total serveur : 3,200 DMG", UDim2.new(1, -16, 0, 18), UDim2.fromOffset(8, 28), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, true)
	srvTotalLbl.ZIndex = 78

	local srvBarBg = Instance.new("Frame")
	srvBarBg.Position = UDim2.fromOffset(16, 52)
	srvBarBg.Size = UDim2.new(1, -32, 0, 18)
	srvBarBg.BackgroundColor3 = Theme.COL_WOOD_DARK
	srvBarBg.BorderSizePixel = 0
	srvBarBg.ZIndex = 78
	srvBarBg.Parent = srvPanel
	Theme.addCorner(srvBarBg, 99)
	Theme.addStroke(srvBarBg, Theme.COL_GOLD_DARK, 1.8)

	local srvBarFill = Instance.new("Frame")
	srvBarFill.Size = UDim2.fromScale(0.15, 1)
	srvBarFill.BackgroundColor3 = Theme.COL_GOLD_LIGHT
	srvBarFill.BorderSizePixel = 0
	srvBarFill.ZIndex = 79
	srvBarFill.Parent = srvBarBg
	Theme.addCorner(srvBarFill, 99)

	local chestRow = Instance.new("Frame")
	chestRow.Position = UDim2.fromOffset(12, 76)
	chestRow.Size = UDim2.new(1, -24, 0, 44)
	chestRow.BackgroundTransparency = 1
	chestRow.ZIndex = 78
	chestRow.Parent = srvPanel

	local chestBtns: { [string]: TextButton } = {}
	for i, mc in WorldBossConfig.SERVER_CHESTS do
		local xPos = (i - 1) * 0.34
		local btn = Theme.makeButton(chestRow, `{mc.label}\n💎{mc.gems}`, UDim2.fromScale(0.32, 1), UDim2.fromScale(xPos, 0), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 11)
		btn.Name = `WorldBossChest_{mc.id}`
		btn.ZIndex = 79
		Theme.setDarkButtonText(btn, true)
		local cid = mc.id
		btn.MouseButton1Click:Connect(function()
			AudioFeedback.play("Click")
			sendAction("WorldBossClaimChest", cid)
		end)
		chestBtns[mc.id] = btn
	end

	-- 4. First Participation Banner + Bottom Green Défier Button
	local firstLbl = Theme.makeLabel(
		body,
		`Première participation : +{WorldBossConfig.FIRST_PARTICIPATION_GEMS} 💎  •  +{WorldBossConfig.FIRST_PARTICIPATION_FRUITS} Fruits`,
		UDim2.new(1, 0, 0, 24),
		UDim2.fromOffset(0, 424),
		Theme.COL_INK_DARK,
		12,
		Enum.TextXAlignment.Center,
		true
	)
	firstLbl.ZIndex = 77

	local challengeBtn = Theme.makeButton(body, "⚔ Défier (2/2)", UDim2.fromOffset(220, 46), UDim2.new(0.5, -110, 1, -56), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 15)
	challengeBtn.Name = "WorldBossChallengeBtn"
	challengeBtn.ZIndex = 79
	challengeBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		backdrop.Visible = false
		ModalManager.notifyClosed("WorldBossUI")
		sendAction("WorldBossChallenge")
	end)

	-- 5. Server Leaderboard Overlay
	local lbBackdrop = Instance.new("Frame")
	lbBackdrop.Size = UDim2.fromScale(1, 1)
	lbBackdrop.BackgroundColor3 = Color3.new(0, 0, 0)
	lbBackdrop.BackgroundTransparency = 0.45
	lbBackdrop.Visible = false
	lbBackdrop.Active = true
	lbBackdrop.ZIndex = 90
	lbBackdrop.Parent = win

	local lbWin = Instance.new("Frame")
	lbWin.AnchorPoint = Vector2.new(0.5, 0.5)
	lbWin.Position = UDim2.fromScale(0.5, 0.5)
	lbWin.Size = UDim2.fromOffset(390, 380)
	lbWin.ZIndex = 91
	lbWin.Parent = lbBackdrop
	Theme.styleParchment(lbWin, 12, Theme.COL_GOLD_MAIN)
	Theme.makeLabel(lbWin, "Classement Dégâts Serveur", UDim2.new(1, -24, 0, 30), UDim2.fromOffset(12, 8), Theme.COL_INK_DARK, 15, Enum.TextXAlignment.Center, true).ZIndex = 92

	local lbList = Instance.new("ScrollingFrame")
	lbList.Position = UDim2.fromOffset(12, 42)
	lbList.Size = UDim2.new(1, -24, 1, -96)
	lbList.BackgroundTransparency = 1
	lbList.BorderSizePixel = 0
	lbList.ScrollBarThickness = 4
	lbList.AutomaticCanvasSize = Enum.AutomaticSize.Y
	lbList.CanvasSize = UDim2.new()
	lbList.ZIndex = 92
	lbList.Parent = lbWin
	local lbLayout = Instance.new("UIListLayout")
	lbLayout.Padding = UDim.new(0, 6)
	lbLayout.Parent = lbList

	local lbCloseBtn = Theme.makeButton(lbWin, "Fermer", UDim2.fromOffset(130, 36), UDim2.new(0.5, -65, 1, -44), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 13)
	lbCloseBtn.ZIndex = 93
	lbCloseBtn.MouseButton1Click:Connect(function()
		lbBackdrop.Visible = false
	end)

	rankBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		lbBackdrop.Visible = true
	end)

	closeBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		lbBackdrop.Visible = false
		backdrop.Visible = false
		ModalManager.notifyClosed("WorldBossUI")
	end)

	local function refresh(state: Types.ClientStateSnapshot)
		local p = state.profile
		local wb = p.worldBoss
		local sum = state.worldBossSummary
		local pref = WorldBossConfig.getDailyPreference(if wb then wb.lastResetDay else nil)

		prefDescLbl.Text = pref.label
		myPortrait.Image = getHeroAvatar(p.heroClass)
		myNameLbl.Text = `{p.heroClass or "Champi"}\nNiv.{p.level}`

		local myDmg = if wb then wb.dailyDamage else 0
		myDmgLbl.Text = `Dégâts :\n{Theme.formatNum(myDmg)}`

		local today = WorldBossConfig.getUtcDayKey()
		local claimedFirst = wb ~= nil and wb.firstParticipationDay == today
		firstLbl.Text = if claimedFirst
			then "Première participation du jour réclamée ✔"
			else `Première participation : +{WorldBossConfig.FIRST_PARTICIPATION_GEMS} 💎  •  +{WorldBossConfig.FIRST_PARTICIPATION_FRUITS} Fruits`

		local attLeft = if wb then wb.attemptsLeft else WorldBossConfig.MAX_DAILY_ATTEMPTS
		local attMax = if wb then wb.maxAttempts else WorldBossConfig.MAX_DAILY_ATTEMPTS
		challengeBtn.Text = `⚔ Défier ({attLeft}/{attMax})`

		local srvDmg = if sum then sum.serverTotalDamage else 3200
		if sum then
			strongLbl.Text = `Guerrier le plus puissant :\n{sum.strongestName} ({Theme.formatNum(sum.strongestPower)})`
			strongAvatar.Image = getHeroAvatar(sum.strongestHeroClass)
			livePlayersLbl.Text = `Nombre de joueurs en temps réel : {sum.activePlayers}`

			for _, ch in lbList:GetChildren() do
				if ch:IsA("Frame") then
					ch:Destroy()
				end
			end
			local myRankNum: number? = nil
			for idx, ent in sum.leaderboard do
				if myDmg > 0 and ent.damage == myDmg and ent.power == state.stats.power and not myRankNum then
					myRankNum = idx
				end
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, -4, 0, 38)
				row.ZIndex = 93
				row.Parent = lbList
				Theme.styleDarkCard(row, 8, Theme.COL_WOOD_STROKE)
				Theme.makeLabel(row, `#{idx}`, UDim2.fromOffset(32, 38), UDim2.fromOffset(4, 0), Theme.COL_GOLD_LIGHT, 12, Enum.TextXAlignment.Center, true).ZIndex = 94
				Theme.makeLabel(row, `{ent.name} (PWR {Theme.formatNum(ent.power)})`, UDim2.new(1, -140, 1, 0), UDim2.fromOffset(40, 0), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, true).ZIndex = 94
				Theme.makeLabel(row, `{Theme.formatNum(ent.damage)} DMG`, UDim2.fromOffset(92, 38), UDim2.new(1, -96, 0, 0), Color3.fromHex("#A9F25E"), 11, Enum.TextXAlignment.Right, true).ZIndex = 94
			end
			myRankLbl.Text = if myRankNum then `Rang\n#{myRankNum}` else "Non\nclassé"
		else
			myRankLbl.Text = "Non\nclassé"
		end

		srvTotalLbl.Text = `Total serveur : {Theme.formatNum(srvDmg)} / {Theme.formatNum(25000)} DMG`
		srvBarFill.Size = UDim2.fromScale(math.clamp(srvDmg / 25000, 0.03, 1), 1)

		for _, mc in WorldBossConfig.SERVER_CHESTS do
			local btn = chestBtns[mc.id]
			if btn then
				local isClaimed = wb ~= nil and wb.claimedServerChests[mc.id] == true
				local unlocked = srvDmg >= mc.threshold
				if isClaimed then
					btn.Text = `{mc.label}\nRéclamé ✔`
				elseif unlocked then
					btn.Text = `{mc.label}\nRéclamer !`
				else
					btn.Text = `{mc.label}\n💎{mc.gems}`
				end
				local g = btn:FindFirstChildOfClass("UIGradient")
				if g then
					if isClaimed then
						g.Color = ColorSequence.new(Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT)
						Theme.setDarkButtonText(btn, false)
					elseif unlocked then
						g.Color = ColorSequence.new(Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK)
						Theme.setDarkButtonText(btn, false)
					else
						g.Color = ColorSequence.new(Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK)
						Theme.setDarkButtonText(btn, true)
					end
				end
			end
		end
	end

	ModalManager.register("WorldBossUI", function()
		lbBackdrop.Visible = false
		backdrop.Visible = false
	end)

	return {
		open = function()
			ModalManager.openExclusive("WorldBossUI")
			lbBackdrop.Visible = false
			backdrop.Visible = true
			if latestState then
				refresh(latestState)
			end
		end,
		close = function()
			lbBackdrop.Visible = false
			backdrop.Visible = false
			ModalManager.notifyClosed("WorldBossUI")
		end,
		update = function(state: Types.ClientStateSnapshot)
			latestState = state
			if backdrop.Visible then
				refresh(state)
			end
		end,
	}
end

return WorldBossUI
