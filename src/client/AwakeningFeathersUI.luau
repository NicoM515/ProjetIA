--!strict
-- AwakeningFeathersUI: Éveil des Classes (6 Sceaux Lv.110->120) & Arbre de Plumes (4 branches)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ModalManager = require(script.Parent.ModalManager)
local Theme = require(script.Parent.Theme)

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local AssetIds = require(Shared:WaitForChild("AssetIds") :: ModuleScript)
local AwakeningFeatherConfig = require(Shared:WaitForChild("AwakeningFeatherConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)

local AwakeningFeathersUI = {}

export type AwakeningFeathersController = {
	open: (tab: ("Awakening" | "Feathers")?) -> (),
	close: () -> (),
	isOpen: () -> boolean,
	update: (state: Types.ClientStateSnapshot) -> (),
}

function AwakeningFeathersUI.mount(
	parentGui: ScreenGui,
	sendAction: (action: string, arg1: any?, arg2: any?) -> ()
): AwakeningFeathersController
	local backdrop: Frame
	backdrop = ModalManager.makeDismissBackdrop(parentGui, "AwakeningFeathersBackdrop", 74, Color3.fromHex("#1A110B"), 0.48, function()
		backdrop.Visible = false
		ModalManager.notifyClosed("AwakeningFeathers")
	end)

	local win = Instance.new("Frame")
	win.Name = "AwakeningFeathersWindow"
	win.AnchorPoint = Vector2.new(0.5, 0.5)
	win.Position = UDim2.fromScale(0.5, 0.525)
	win.Size = UDim2.fromScale(0.92, 0.80)
	win.Active = true
	win.ZIndex = 75
	win.Parent = backdrop
	Theme.styleWood(win, 18, Theme.COL_GOLD_MAIN)
	local constraint = Instance.new("UISizeConstraint")
	constraint.MaxSize = Vector2.new(820, 540)
	constraint.Parent = win

	local inner = Instance.new("Frame")
	inner.Position = UDim2.fromOffset(10, 48)
	inner.Size = UDim2.new(1, -20, 1, -58)
	inner.ZIndex = 76
	inner.Parent = win
	Theme.styleParchment(inner, 14, Theme.COL_WOOD_STROKE)

	local ribbon = Theme.makeRibbonHeader(win, "ÉVEIL & ARBRE DE PLUMES", 78)
	ribbon.Size = UDim2.fromOffset(360, 46)
	ribbon.Position = UDim2.new(0.5, 0, 0, 8)

	local closeBtn = Theme.makeButton(win, "X", UDim2.fromOffset(34, 32), UDim2.new(1, -40, 0, 6), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 15)
	closeBtn.ZIndex = 79
	closeBtn.MouseButton1Click:Connect(function()
		backdrop.Visible = false
		ModalManager.notifyClosed("AwakeningFeathers")
	end)

	-- Top Tabs
	local tabBar = Instance.new("Frame")
	tabBar.Position = UDim2.fromOffset(12, 8)
	tabBar.Size = UDim2.new(1, -24, 0, 38)
	tabBar.BackgroundTransparency = 1
	tabBar.ZIndex = 77
	tabBar.Parent = inner

	local awTabBtn = Theme.makeButton(tabBar, "Éveil des Classes", UDim2.fromScale(0.49, 1), UDim2.fromScale(0, 0), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 14)
	awTabBtn.ZIndex = 78
	local fTabBtn = Theme.makeButton(tabBar, "Arbre de Plumes", UDim2.fromScale(0.49, 1), UDim2.fromScale(0.51, 0), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 14)
	fTabBtn.ZIndex = 78

	local awPage = Instance.new("Frame")
	awPage.Position = UDim2.fromOffset(10, 52)
	awPage.Size = UDim2.new(1, -20, 1, -62)
	awPage.BackgroundTransparency = 1
	awPage.ZIndex = 77
	awPage.Parent = inner

	local fPage = Instance.new("Frame")
	fPage.Position = UDim2.fromOffset(10, 52)
	fPage.Size = UDim2.new(1, -20, 1, -62)
	fPage.BackgroundTransparency = 1
	fPage.Visible = false
	fPage.ZIndex = 77
	fPage.Parent = inner

	-- === TAB 1: ÉVEIL DES CLASSES ===
	local awHeroCard = Instance.new("Frame")
	awHeroCard.Size = UDim2.new(1, 0, 0, 118)
	awHeroCard.ZIndex = 77
	awHeroCard.Parent = awPage
	Theme.styleDarkCard(awHeroCard, 12, Color3.fromHex("#A855F7"))

	local awCrestImg = Instance.new("ImageLabel")
	awCrestImg.Position = UDim2.fromOffset(14, 14)
	awCrestImg.Size = UDim2.fromOffset(90, 90)
	awCrestImg.BackgroundTransparency = 1
	awCrestImg.Image = AssetIds.AWAKENING.Crystal
	awCrestImg.ScaleType = Enum.ScaleType.Fit
	awCrestImg.ZIndex = 78
	awCrestImg.Parent = awHeroCard

	local awStatusTitle = Theme.makeLabel(awHeroCard, "ÉVEIL DES CLASSES (Niv.110→120)", UDim2.new(1, -330, 0, 24), UDim2.fromOffset(116, 10), Theme.COL_GOLD_LIGHT, 16, Enum.TextXAlignment.Left, true)
	awStatusTitle.ZIndex = 78
	local awResLbl = Theme.makeLabel(awHeroCard, "Cristaux : 0  •  Parchemins : 0/20", UDim2.new(1, -330, 0, 22), UDim2.fromOffset(116, 36), Color3.fromHex("#E9D5FF"), 13, Enum.TextXAlignment.Left, true)
	awResLbl.ZIndex = 78
	local awStatsLbl = Theme.makeLabel(awHeroCard, "Bonus Éveil : +0% ATK • +0% PV • +0% DEF", UDim2.new(1, -330, 0, 44), UDim2.fromOffset(116, 62), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Left, false)
	awStatsLbl.TextYAlignment = Enum.TextYAlignment.Top
	awStatsLbl.ZIndex = 78

	local awConvBtn = Theme.makeButton(awHeroCard, "20 Parchemins → Cristal", UDim2.fromOffset(196, 36), UDim2.new(1, -208, 0, 14), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 12)
	awConvBtn.ZIndex = 79
	awConvBtn.MouseButton1Click:Connect(function()
		sendAction("AwakenConvertCrystal")
	end)

	local awBuyBtn = Theme.makeButton(awHeroCard, "+1 Cristal (300 💎)", UDim2.fromOffset(196, 36), UDim2.new(1, -208, 0, 62), Theme.COL_PURPLE_LIGHT, Theme.COL_PURPLE_DARK, Theme.COL_WOOD_DARK, 12)
	awBuyBtn.ZIndex = 79
	awBuyBtn.MouseButton1Click:Connect(function()
		sendAction("AwakenBuyCrystal")
	end)

	-- 6 Seals Grid
	local sealsGridFrame = Instance.new("Frame")
	sealsGridFrame.Position = UDim2.fromOffset(0, 126)
	sealsGridFrame.Size = UDim2.new(1, 0, 1, -184)
	sealsGridFrame.BackgroundTransparency = 1
	sealsGridFrame.ZIndex = 77
	sealsGridFrame.Parent = awPage

	local sealsLayout = Instance.new("UIGridLayout")
	sealsLayout.CellSize = UDim2.fromScale(0.324, 0.47)
	sealsLayout.CellPadding = UDim2.fromScale(0.014, 0.04)
	sealsLayout.Parent = sealsGridFrame

	type SealCardUI = {
		card: Frame,
		stroke: UIStroke,
		badgeLbl: TextLabel,
		titleLbl: TextLabel,
		bonusLbl: TextLabel,
		reqLbl: TextLabel,
	}
	local sealCards: { SealCardUI } = {}
	for _, s in AwakeningFeatherConfig.SEALS do
		local c = Instance.new("Frame")
		c.ZIndex = 77
		c.Parent = sealsGridFrame
		local st = Theme.styleParchment(c, 10, Theme.COL_WOOD_STROKE)
		local badge = Theme.makeLabel(c, `Sceau {s.index}/6`, UDim2.new(1, -14, 0, 18), UDim2.fromOffset(8, 6), Theme.COL_INK_MUTED, 11, Enum.TextXAlignment.Left, true)
		badge.ZIndex = 78
		local tLbl = Theme.makeLabel(c, s.name, UDim2.new(1, -14, 0, 22), UDim2.fromOffset(8, 24), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Left, true)
		tLbl.ZIndex = 78
		local bLbl = Theme.makeLabel(c, `+{s.atkPct}% ATK • +{s.hpPct}% PV • +{s.defPct}% DEF`, UDim2.new(1, -14, 0, 32), UDim2.fromOffset(8, 48), Color3.fromHex("#047857"), 11, Enum.TextXAlignment.Left, true)
		bLbl.ZIndex = 78
		local rLbl = Theme.makeLabel(c, `Req: Niv.{s.reqLevel} • {Theme.formatNum(s.goldCost)} Or`, UDim2.new(1, -14, 0, 22), UDim2.new(0, 8, 1, -26), Theme.COL_INK_MUTED, 11, Enum.TextXAlignment.Left, false)
		rLbl.ZIndex = 78
		table.insert(sealCards, {
			card = c,
			stroke = st,
			badgeLbl = badge,
			titleLbl = tLbl,
			bonusLbl = bLbl,
			reqLbl = rLbl,
		})
	end

	local awBreakBtn = Theme.makeButton(awPage, "BRISER LE SCEAU SUIVANT", UDim2.fromOffset(290, 44), UDim2.new(0.5, -145, 1, -48), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 15)
	Theme.setDarkButtonText(awBreakBtn, true)
	awBreakBtn.ZIndex = 79
	awBreakBtn.MouseButton1Click:Connect(function()
		sendAction("AwakenBreakSeal")
	end)

	-- === TAB 2: ARBRE DE PLUMES ===
	local fHeader = Instance.new("Frame")
	fHeader.Size = UDim2.new(1, 0, 0, 92)
	fHeader.ZIndex = 77
	fHeader.Parent = fPage
	Theme.styleDarkCard(fHeader, 12, Color3.fromHex("#F59E0B"))

	local fCrestImg = Instance.new("ImageLabel")
	fCrestImg.Position = UDim2.fromOffset(12, 8)
	fCrestImg.Size = UDim2.fromOffset(76, 76)
	fCrestImg.BackgroundTransparency = 1
	fCrestImg.Image = AssetIds.AWAKENING.FeatherCrest
	fCrestImg.ScaleType = Enum.ScaleType.Fit
	fCrestImg.ZIndex = 78
	fCrestImg.Parent = fHeader

	local fCountsLbl = Theme.makeLabel(fHeader, "Plumes : Bleues 0  •  Rouges 0  •  Vertes 0", UDim2.new(1, -310, 0, 24), UDim2.fromOffset(100, 10), Theme.COL_GOLD_LIGHT, 15, Enum.TextXAlignment.Left, true)
	fCountsLbl.ZIndex = 78
	local fSummaryLbl = Theme.makeLabel(fHeader, "4 Branches : Fureur, Sorcellerie, Archérie, Bête Apprivoisée", UDim2.new(1, -310, 0, 46), UDim2.fromOffset(100, 38), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Left, false)
	fSummaryLbl.TextYAlignment = Enum.TextYAlignment.Top
	fSummaryLbl.ZIndex = 78

	local fPackBtn = Theme.makeButton(fHeader, "+15 Plumes Chaque (120 💎)", UDim2.fromOffset(196, 44), UDim2.new(1, -208, 0.5, -22), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 13)
	fPackBtn.ZIndex = 79
	fPackBtn.MouseButton1Click:Connect(function()
		sendAction("FeatherBuyPack")
	end)

	local fScroll = Instance.new("ScrollingFrame")
	fScroll.Position = UDim2.fromOffset(0, 100)
	fScroll.Size = UDim2.new(1, 0, 1, -100)
	fScroll.BackgroundTransparency = 1
	fScroll.BorderSizePixel = 0
	fScroll.ScrollBarThickness = 6
	fScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	fScroll.CanvasSize = UDim2.new()
	fScroll.ZIndex = 77
	fScroll.Parent = fPage

	local fGrid = Instance.new("UIGridLayout")
	fGrid.CellSize = UDim2.new(0.488, 0, 0, 108)
	fGrid.CellPadding = UDim2.fromScale(0.022, 0.03)
	fGrid.Parent = fScroll

	type FeatherCardUI = {
		def: AwakeningFeatherConfig.FeatherNodeDef,
		stroke: UIStroke,
		titleLbl: TextLabel,
		statLbl: TextLabel,
		costLbl: TextLabel,
		upBtn: TextButton,
	}
	local featherCards: { FeatherCardUI } = {}

	for _, node in AwakeningFeatherConfig.FEATHER_NODES do
		local card = Instance.new("Frame")
		card.ZIndex = 77
		card.Parent = fScroll
		local nCol = Color3.fromHex(node.colorHex)
		local st = Theme.styleParchment(card, 12, nCol)

		Theme.makePillBadge(card, node.branchLabel, nCol, UDim2.fromOffset(10, 8), UDim2.fromOffset(128, 20))
		local tLbl = Theme.makeLabel(card, `{node.name} (0/{node.maxLevel})`, UDim2.new(1, -152, 0, 22), UDim2.fromOffset(144, 7), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Left, true)
		tLbl.ZIndex = 78

		local sLbl = Theme.makeLabel(card, `Actuel : +0{node.unit}  (+{node.perLevel}{node.unit}/niv)`, UDim2.new(1, -142, 0, 32), UDim2.fromOffset(10, 34), Color3.fromHex("#047857"), 11, Enum.TextXAlignment.Left, false)
		sLbl.ZIndex = 78

		local colFr = if node.color == "blue" then "Bleue" elseif node.color == "red" then "Rouge" else "Verte"
		local cLbl = Theme.makeLabel(card, `Coût : {node.baseCost} Plume {colFr}`, UDim2.new(1, -142, 0, 22), UDim2.new(0, 10, 1, -28), Theme.COL_INK_MUTED, 11, Enum.TextXAlignment.Left, false)
		cLbl.ZIndex = 78

		local btn = Theme.makeButton(card, "AMÉLIORER", UDim2.fromOffset(118, 40), UDim2.new(1, -128, 0.5, -14), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 12)
		btn.ZIndex = 79
		local nodeId = node.id
		btn.MouseButton1Click:Connect(function()
			sendAction("FeatherUpgradeNode", nodeId)
		end)

		table.insert(featherCards, {
			def = node,
			stroke = st,
			titleLbl = tLbl,
			statLbl = sLbl,
			costLbl = cLbl,
			upBtn = btn,
		})
	end

	local currentTab: "Awakening" | "Feathers" = "Awakening"
	local function switchTab(tab: "Awakening" | "Feathers")
		currentTab = tab
		awPage.Visible = tab == "Awakening"
		fPage.Visible = tab == "Feathers"
		Theme.setDarkButtonText(awTabBtn, tab == "Awakening")
		Theme.setDarkButtonText(fTabBtn, tab == "Feathers")
		local awGrad = awTabBtn:FindFirstChildOfClass("UIGradient")
		if awGrad then
			awGrad.Color = if tab == "Awakening"
				then ColorSequence.new(Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK)
				else ColorSequence.new(Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT)
		end
		local fGrad = fTabBtn:FindFirstChildOfClass("UIGradient")
		if fGrad then
			fGrad.Color = if tab == "Feathers"
				then ColorSequence.new(Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK)
				else ColorSequence.new(Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT)
		end
	end

	awTabBtn.MouseButton1Click:Connect(function()
		switchTab("Awakening")
	end)
	fTabBtn.MouseButton1Click:Connect(function()
		switchTab("Feathers")
	end)
	switchTab("Awakening")

	local function update(state: Types.ClientStateSnapshot)
		local p = state.profile
		local aw = p.awakening or { sealsBroken = 0, crystals = 0, scrolls = 0, awakened = false }
		local awB = AwakeningFeatherConfig.getAwakeningBonuses(aw)

		awStatusTitle.Text = if awB.awakened
			then "ÉVEIL SUPRÊME ACTIF (6/6 Sceaux) !"
			else `ÉVEIL DES CLASSES ({awB.sealsBroken}/6 Sceaux brisés)`
		awResLbl.Text = `Cristaux : {aw.crystals}  •  Parchemins : {aw.scrolls}/{AwakeningFeatherConfig.SCROLLS_PER_CRYSTAL}`
		awStatsLbl.Text = `Bonus : +{awB.atkPct}% ATK • +{awB.hpPct}% PV • +{awB.defPct}% DEF\nBonus Sorts/Compagnons : +{awB.skillBonusPct}%`

		for i, sc in ipairs(sealCards) do
			local seal = AwakeningFeatherConfig.SEALS[i]
			if i <= awB.sealsBroken then
				sc.stroke.Color = Theme.COL_GREEN_DARK
				sc.badgeLbl.Text = `✔ Sceau {i}/6 BRISÉ`
				sc.badgeLbl.TextColor3 = Theme.COL_GREEN_DARK
				sc.reqLbl.Text = "Actif"
			elseif i == awB.sealsBroken + 1 then
				sc.stroke.Color = Theme.COL_GOLD_MAIN
				sc.badgeLbl.Text = `★ Prochain ({i}/6)`
				sc.badgeLbl.TextColor3 = Color3.fromHex("#B45309")
				sc.reqLbl.Text = `Req: Niv.{seal.reqLevel} • {Theme.formatNum(seal.goldCost)} Or`
			else
				sc.stroke.Color = Theme.COL_WOOD_STROKE
				sc.badgeLbl.Text = `🔒 Verrouillé ({i}/6)`
				sc.badgeLbl.TextColor3 = Theme.COL_INK_MUTED
				sc.reqLbl.Text = `Req: Niv.{seal.reqLevel} • {Theme.formatNum(seal.goldCost)} Or`
			end
		end

		if awB.sealsBroken >= AwakeningFeatherConfig.MAX_SEALS then
			awBreakBtn.Text = "ÉVEIL COMPLET ✔"
		else
			local nxt = AwakeningFeatherConfig.SEALS[awB.sealsBroken + 1]
			awBreakBtn.Text = `Briser {nxt.name} ({Theme.formatNum(nxt.goldCost)} Or)`
		end

		local f = p.feathers or { blue = 0, red = 0, green = 0, nodes = {} }
		local fB = AwakeningFeatherConfig.getFeatherBonuses(f)
		fCountsLbl.Text = `Plumes : Bleues {f.blue}  •  Rouges {f.red}  •  Vertes {f.green}`
		fSummaryLbl.Text = `Niv.Total : {fB.totalLevels} • +ATK {string.format("%.1f", fB.atkPct)}% • +PV {string.format("%.1f", fB.hpPct)}% • +DEF {string.format("%.1f", fB.defPct)}%\n+Sorts {string.format("%.1f", fB.skillPct)}% • +Pets {string.format("%.1f", fB.palDmgPct)}% • +Combo {string.format("%.1f", fB.comboPct)}% • +Contre {string.format("%.1f", fB.counterPct)}%`

		for _, fc in featherCards do
			local nd = fc.def
			local lv = f.nodes[nd.id] or 0
			local curVal = lv * nd.perLevel
			fc.titleLbl.Text = `{nd.name} ({lv}/{nd.maxLevel})`
			fc.statLbl.Text = `Actuel : +{string.format("%.1f", curVal)}{nd.unit}  (+{nd.perLevel}{nd.unit}/niv)`
			local colFr = if nd.color == "blue" then "Bleue" elseif nd.color == "red" then "Rouge" else "Verte"
			if lv >= nd.maxLevel then
				fc.costLbl.Text = "Niveau Maximum"
				fc.upBtn.Text = "MAX ✔"
			else
				local cost = AwakeningFeatherConfig.getNodeCost(nd.id, lv)
				local reqOk = not nd.reqNodeId or (f.nodes[nd.reqNodeId] or 0) >= 1
				if reqOk then
					fc.costLbl.Text = `Coût : {cost} Plume {colFr}`
					fc.upBtn.Text = "AMÉLIORER"
				else
					local reqDef = AwakeningFeatherConfig.getNodeDef(nd.reqNodeId :: string)
					fc.costLbl.Text = `Prérequis : {if reqDef then reqDef.name else "?"}`
					fc.upBtn.Text = "VERROUILLÉ"
				end
			end
		end
	end

	ModalManager.register("AwakeningFeathers", function()
		backdrop.Visible = false
	end)

	return {
		open = function(tab: ("Awakening" | "Feathers")?)
			switchTab(tab or currentTab)
			ModalManager.openExclusive("AwakeningFeathers")
			backdrop.Visible = true
		end,
		close = function()
			backdrop.Visible = false
			ModalManager.notifyClosed("AwakeningFeathers")
		end,
		isOpen = function(): boolean
			return backdrop.Visible
		end,
		update = update,
	}
end

return AwakeningFeathersUI
