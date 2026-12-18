--!strict
-- Legend of Mushroom Style Manor Hub UI (Illustrated Island Map + Farm + Mine + Prayer Statue + Tech Park)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local AssetIds = require(Shared:WaitForChild("AssetIds") :: ModuleScript)
local ManorConfig = require(Shared:WaitForChild("ManorConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)
local AudioFeedback = require(script.Parent.AudioFeedback)
local ModalManager = require(script.Parent.ModalManager)
local Theme = require(script.Parent.Theme)

local ManorUI = {}

export type Controller = {
	open: (initialView: string?) -> (),
	close: () -> (),
	update: (state: Types.ClientStateSnapshot) -> (),
}

function ManorUI.mount(
	parentGui: ScreenGui,
	sendAction: (action: string, arg1: any?, arg2: any?) -> ()
): Controller
	local latestState: Types.ClientStateSnapshot? = nil
	local activeView = "Map"
	local selectedSeedId = "radish"
	local selectedMineTool = "Pickaxe"

	local backdrop: Frame
	backdrop = ModalManager.makeDismissBackdrop(parentGui, "ManorBackdrop", 65, Color3.fromHex("#160E09"), 0.36, function()
		backdrop.Visible = false
		ModalManager.notifyClosed("ManorUI")
	end)

	local win = Instance.new("Frame")
	win.Name = "ManorWindow"
	win.AnchorPoint = Vector2.new(0.5, 0.5)
	win.Position = UDim2.fromScale(0.5, 0.5)
	win.Size = UDim2.fromScale(0.92, 0.84)
	win.Active = true
	win.ZIndex = 66
	win.Parent = backdrop
	Theme.styleWoodPlanks(win, 14, Theme.COL_WOOD_DARK)
	local winMax = Instance.new("UISizeConstraint")
	winMax.MaxSize = Vector2.new(640, 660)
	winMax.Parent = win

	local ribbonBg = Theme.makeRibbonHeader(win, "Domaine du Manoir", 72)
	local ribbonTitleLbl = ribbonBg:FindFirstChildOfClass("TextLabel")

	local backBtn = Theme.makeButton(win, "< Carte", UDim2.fromOffset(76, 26), UDim2.fromOffset(10, 10), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 11)
	backBtn.Visible = false
	backBtn.ZIndex = 74

	local closeBtn = Theme.makeButton(win, "X", UDim2.fromOffset(42, 42), UDim2.new(0.5, -21, 1, -18), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 18)
	closeBtn.ZIndex = 75
	Theme.addCorner(closeBtn, 99)

	-- Top Manor Resources Strip
	local resBar = Instance.new("Frame")
	resBar.Position = UDim2.fromOffset(12, 38)
	resBar.Size = UDim2.new(1, -24, 0, 32)
	resBar.BackgroundColor3 = Theme.COL_WOOD_DARK
	resBar.ZIndex = 68
	resBar.Parent = win
	Theme.addCorner(resBar, 99)
	Theme.addStroke(resBar, Theme.COL_GOLD_DARK, 1.8)

	local function makeResPill(xScale: number, imgId: string): TextLabel
		local slot = Instance.new("Frame")
		slot.Position = UDim2.fromScale(xScale, 0)
		slot.Size = UDim2.fromScale(0.245, 1)
		slot.BackgroundTransparency = 1
		slot.ZIndex = 69
		slot.Parent = resBar
		local im = Instance.new("ImageLabel")
		im.AnchorPoint = Vector2.new(0, 0.5)
		im.Position = UDim2.new(0, 6, 0.5, 0)
		im.Size = UDim2.fromOffset(22, 22)
		im.BackgroundTransparency = 1
		im.Image = imgId
		im.ScaleType = Enum.ScaleType.Fit
		im.ZIndex = 70
		im.Parent = slot
		local lbl = Theme.makeLabel(slot, "0", UDim2.new(1, -30, 1, 0), UDim2.fromOffset(30, 0), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Left, true)
		lbl.ZIndex = 70
		return lbl
	end

	local resFruitLbl = makeResPill(0.01, AssetIds.MANOR.Fruit)
	local resOreLbl = makeResPill(0.26, AssetIds.MANOR.Ore)
	local resPickLbl = makeResPill(0.51, AssetIds.MANOR.Pickaxe)
	local resGoldLbl = makeResPill(0.75, AssetIds.UI_ICONS.GoldCoin)

	local body = Instance.new("Frame")
	body.Position = UDim2.fromOffset(10, 76)
	body.Size = UDim2.new(1, -20, 1, -104)
	body.BackgroundTransparency = 1
	body.ClipsDescendants = true
	body.ZIndex = 67
	body.Parent = win

	-- =========================================================================
	-- VIEW 0: ILLUSTRATED ISLAND MAP HUB
	-- =========================================================================
	local mapView = Instance.new("Frame")
	mapView.Size = UDim2.fromScale(1, 1)
	mapView.BackgroundTransparency = 1
	mapView.ZIndex = 67
	mapView.Parent = body
	Theme.addCorner(mapView, 12)

	local mapImg = Instance.new("ImageLabel")
	mapImg.Size = UDim2.fromScale(1, 1)
	mapImg.BackgroundColor3 = Color3.fromHex("#70C156")
	mapImg.Image = AssetIds.MANOR.MapBg
	mapImg.ScaleType = Enum.ScaleType.Crop
	mapImg.ZIndex = 67
	mapImg.Parent = mapView
	Theme.addCorner(mapImg, 12)
	Theme.addStroke(mapImg, Theme.COL_WOOD_STROKE, 2.2)

	local mapBonusPlaque = Instance.new("Frame")
	mapBonusPlaque.AnchorPoint = Vector2.new(0.5, 1)
	mapBonusPlaque.Position = UDim2.new(0.5, 0, 1, -8)
	mapBonusPlaque.Size = UDim2.new(0.94, 0, 0, 36)
	mapBonusPlaque.ZIndex = 70
	mapBonusPlaque.Parent = mapView
	Theme.styleWood(mapBonusPlaque, 10, Theme.COL_GOLD_MAIN)
	local mapBonusLbl = Theme.makeLabel(mapBonusPlaque, "Bonus Manoir : ATQ +2% • DEF +2%", UDim2.new(1, -14, 1, 0), UDim2.fromOffset(7, 0), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, true)
	mapBonusLbl.ZIndex = 71

	local function makeMapBuilding(x: number, y: number, title: string, imgId: string, onClick: () -> ()): (TextLabel, Frame)
		local btn = Instance.new("TextButton")
		btn.AnchorPoint = Vector2.new(0.5, 0.5)
		btn.Position = UDim2.fromScale(x, y)
		btn.Size = UDim2.fromOffset(172, 134)
		btn.BackgroundTransparency = 1
		btn.Text = ""
		btn.ZIndex = 69
		btn.Parent = mapView

		local im = Instance.new("ImageLabel")
		im.AnchorPoint = Vector2.new(0.5, 0)
		im.Position = UDim2.fromScale(0.5, 0)
		im.Size = UDim2.fromOffset(102, 102)
		im.BackgroundTransparency = 1
		im.Image = imgId
		im.ScaleType = Enum.ScaleType.Fit
		im.ZIndex = 69
		im.Parent = btn

		local plaque = Instance.new("Frame")
		plaque.AnchorPoint = Vector2.new(0.5, 1)
		plaque.Position = UDim2.fromScale(0.5, 1)
		plaque.Size = UDim2.fromOffset(154, 34)
		plaque.ZIndex = 70
		plaque.Parent = btn
		Theme.styleWood(plaque, 10, Theme.COL_GOLD_DARK)

		local tLbl = Theme.makeLabel(plaque, title, UDim2.new(1, -8, 0, 18), UDim2.fromOffset(4, 1), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Center, true)
		tLbl.ZIndex = 71
		Theme.addTextOutline(tLbl, Theme.COL_WOOD_DARK, 1.5)

		local subLbl = Theme.makeLabel(plaque, "...", UDim2.new(1, -8, 0, 13), UDim2.fromOffset(4, 19), Theme.COL_GOLD_LIGHT, 10, Enum.TextXAlignment.Center, true)
		subLbl.ZIndex = 71

		local dot = Instance.new("Frame")
		dot.Size = UDim2.fromOffset(13, 13)
		dot.Position = UDim2.new(1, -6, 0, -5)
		dot.BackgroundColor3 = Theme.COL_RED_LIGHT
		dot.BorderSizePixel = 0
		dot.Visible = false
		dot.ZIndex = 72
		dot.Parent = plaque
		Theme.addCorner(dot, 99)
		Theme.addStroke(dot, Theme.COL_CREAM_TEXT, 1.5)

		btn.MouseButton1Click:Connect(function()
			AudioFeedback.play("Click")
			onClick()
		end)
		return subLbl, dot
	end

	-- Forward declaration of view switcher
	local setView: (viewName: string) -> ()

	local mineMapSub, mineMapDot = makeMapBuilding(0.27, 0.30, "Mine", AssetIds.MANOR.BldgMine, function()
		setView("Mine")
	end)
	local techMapSub, techMapDot = makeMapBuilding(0.73, 0.31, "Parc Tech", AssetIds.MANOR.BldgTech, function()
		setView("Tech")
	end)
	local statueMapSub, statueMapDot = makeMapBuilding(0.27, 0.62, "Statue de Prière", AssetIds.MANOR.BldgStatue, function()
		setView("Statue")
	end)
	local farmMapSub, farmMapDot = makeMapBuilding(0.73, 0.63, "Ferme", AssetIds.MANOR.BldgFarm, function()
		setView("Farm")
	end)

	-- =========================================================================
	-- VIEW 1: FERME & ÉPOUVANTAIL
	-- =========================================================================
	local farmView = Instance.new("Frame")
	farmView.Size = UDim2.fromScale(1, 1)
	farmView.BackgroundTransparency = 1
	farmView.Visible = false
	farmView.ZIndex = 67
	farmView.Parent = body

	local seedBar = Instance.new("Frame")
	seedBar.Size = UDim2.new(1, 0, 0, 46)
	seedBar.BackgroundTransparency = 1
	seedBar.ZIndex = 68
	seedBar.Parent = farmView
	local seedGrid = Instance.new("UIGridLayout")
	seedGrid.CellSize = UDim2.fromScale(0.325, 1)
	seedGrid.CellPadding = UDim2.fromScale(0.012, 0)
	seedGrid.Parent = seedBar

	local seedBtns: { [string]: UIStroke } = {}
	for _, sDef in ManorConfig.SEEDS do
		local sid = sDef.id
		local sb = Instance.new("TextButton")
		sb.Text = `{sDef.name}\n{sDef.duration}s • +{sDef.fruits} Fruits`
		sb.Font = Theme.FONT_DISPLAY
		sb.TextSize = 11
		sb.TextColor3 = Theme.COL_CREAM_TEXT
		sb.TextWrapped = true
		sb.BackgroundColor3 = Theme.COL_DARK_CARD_BOT
		sb.ZIndex = 68
		sb.Parent = seedBar
		Theme.addCorner(sb, 8)
		local st = Theme.addStroke(sb, if sid == selectedSeedId then Theme.COL_GOLD_LIGHT else Theme.COL_WOOD_STROKE, 2.2)
		sb.MouseButton1Click:Connect(function()
			selectedSeedId = sid
			for k, s in seedBtns do
				s.Color = if k == selectedSeedId then Theme.COL_GOLD_LIGHT else Theme.COL_WOOD_STROKE
			end
		end)
		seedBtns[sid] = st
	end

	local plotGridFrame = Instance.new("Frame")
	plotGridFrame.Position = UDim2.fromOffset(0, 54)
	plotGridFrame.Size = UDim2.new(1, 0, 0, 232)
	plotGridFrame.BackgroundColor3 = Color3.fromHex("#57361C")
	plotGridFrame.ZIndex = 68
	plotGridFrame.Parent = farmView
	Theme.addCorner(plotGridFrame, 12)
	Theme.addStroke(plotGridFrame, Theme.COL_WOOD_DARK, 2)
	local plotPad = Instance.new("UIPadding")
	plotPad.PaddingTop = UDim.new(0, 10)
	plotPad.PaddingBottom = UDim.new(0, 10)
	plotPad.PaddingLeft = UDim.new(0, 10)
	plotPad.PaddingRight = UDim.new(0, 10)
	plotPad.Parent = plotGridFrame
	local plotGrid = Instance.new("UIGridLayout")
	plotGrid.CellSize = UDim2.fromScale(0.32, 0.47)
	plotGrid.CellPadding = UDim2.fromScale(0.02, 0.05)
	plotGrid.Parent = plotGridFrame

	local plotWidgets: { { btn: TextButton, img: ImageLabel, lbl: TextLabel, stroke: UIStroke } } = {}
	for i = 1, ManorConfig.FARM_PLOT_COUNT do
		local card = Instance.new("TextButton")
		card.Text = ""
		card.BackgroundColor3 = Color3.fromHex("#7D4E2A")
		card.AutoButtonColor = false
		card.ZIndex = 69
		card.Parent = plotGridFrame
		Theme.addCorner(card, 10)
		local st = Theme.addStroke(card, Theme.COL_WOOD_DARK, 2)

		local im = Instance.new("ImageLabel")
		im.AnchorPoint = Vector2.new(0.5, 0)
		im.Position = UDim2.fromScale(0.5, 0.08)
		im.Size = UDim2.fromOffset(48, 48)
		im.BackgroundTransparency = 1
		im.Image = AssetIds.MANOR.CropReady
		im.ScaleType = Enum.ScaleType.Fit
		im.Visible = false
		im.ZIndex = 70
		im.Parent = card

		local lbl = Theme.makeLabel(card, "Libre\nPlanter", UDim2.new(1, -6, 0, 32), UDim2.new(0, 3, 1, -34), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, true)
		lbl.ZIndex = 70

		card.MouseButton1Click:Connect(function()
			if not latestState then
				return
			end
			local pl = latestState.profile.manor.farmPlots[i]
			if not pl or pl.seedId == nil then
				sendAction("ManorPlantPlot", i, selectedSeedId)
			elseif (os.time() - pl.plantedAt) >= pl.duration then
				sendAction("ManorHarvestPlot", i)
			else
				AudioFeedback.play("Click")
			end
		end)
		table.insert(plotWidgets, { btn = card, img = im, lbl = lbl, stroke = st })
	end

	local farmActRow = Instance.new("Frame")
	farmActRow.Position = UDim2.fromOffset(0, 294)
	farmActRow.Size = UDim2.new(1, 0, 0, 42)
	farmActRow.BackgroundTransparency = 1
	farmActRow.ZIndex = 68
	farmActRow.Parent = farmView
	local plantAllBtn = Theme.makeButton(farmActRow, "Tout Planter", UDim2.fromScale(0.49, 1), UDim2.fromScale(0, 0), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 14)
	plantAllBtn.ZIndex = 69
	plantAllBtn.MouseButton1Click:Connect(function()
		sendAction("ManorPlantAll", selectedSeedId)
	end)
	local harvestAllBtn = Theme.makeButton(farmActRow, "Tout Récolter", UDim2.fromScale(0.49, 1), UDim2.fromScale(0.51, 0), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 14)
	harvestAllBtn.ZIndex = 69
	harvestAllBtn.MouseButton1Click:Connect(function()
		sendAction("ManorHarvestAll")
	end)

	-- Bottom Farm Social & Scarecrow Action Bar (IMG_4915: Journal, Épouvantail, Voler, Travail)
	local scCard = Instance.new("Frame")
	scCard.Position = UDim2.fromOffset(0, 344)
	scCard.Size = UDim2.new(1, 0, 1, -352)
	scCard.ZIndex = 68
	scCard.Parent = farmView
	Theme.styleDarkCard(scCard, 12, Theme.COL_GOLD_MAIN)
	local scTitle = Theme.makeLabel(scCard, "Ferme Sociale & Épouvantail (Niv. 1)", UDim2.new(1, -20, 0, 22), UDim2.fromOffset(10, 6), Theme.COL_GOLD_LIGHT, 13, Enum.TextXAlignment.Left, true)
	scTitle.ZIndex = 69
	local scDesc = Theme.makeLabel(scCard, "ATQ +2% • DEF +2% • Récolte +0%", UDim2.new(1, -20, 0, 20), UDim2.fromOffset(10, 28), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, false)
	scDesc.ZIndex = 69

	local socialBar = Instance.new("Frame")
	socialBar.Position = UDim2.new(0, 8, 1, -68)
	socialBar.Size = UDim2.new(1, -16, 0, 60)
	socialBar.BackgroundTransparency = 1
	socialBar.ZIndex = 69
	socialBar.Parent = scCard

	local farmJournalBtn = Theme.makeButton(socialBar, "Journal", UDim2.fromScale(0.23, 1), UDim2.fromScale(0, 0), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_GOLD_DARK, 11)
	farmJournalBtn.Name = "FarmJournalBtn"
	farmJournalBtn.ZIndex = 70
	local farmScarecrowBtn = Theme.makeButton(socialBar, "Épouvantail\nNiv.1", UDim2.fromScale(0.24, 1), UDim2.fromScale(0.25, 0), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 11)
	farmScarecrowBtn.Name = "FarmScarecrowBtn"
	farmScarecrowBtn.ZIndex = 70
	local farmStealBtn = Theme.makeButton(socialBar, "Voler\n(5/5)", UDim2.fromScale(0.25, 1), UDim2.fromScale(0.51, 0), Theme.COL_PURPLE_LIGHT, Theme.COL_PURPLE_DARK, Theme.COL_WOOD_DARK, 11)
	farmStealBtn.Name = "FarmStealBtn"
	farmStealBtn.ZIndex = 70
	local farmWorkBtn = Theme.makeButton(socialBar, "Travail", UDim2.fromScale(0.22, 1), UDim2.fromScale(0.78, 0), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 11)
	farmWorkBtn.Name = "FarmWorkBtn"
	farmWorkBtn.ZIndex = 70

	-- Farm Sub-Overlays (Épouvantail IMG_4915, Voler des légumes, Travail, Journal)
	local farmOvBg = Instance.new("Frame")
	farmOvBg.Size = UDim2.fromScale(1, 1)
	farmOvBg.BackgroundColor3 = Color3.new(0, 0, 0)
	farmOvBg.BackgroundTransparency = 0.45
	farmOvBg.Visible = false
	farmOvBg.Active = true
	farmOvBg.ZIndex = 80
	farmOvBg.Parent = win

	local farmOvCard = Instance.new("Frame")
	farmOvCard.AnchorPoint = Vector2.new(0.5, 0.5)
	farmOvCard.Position = UDim2.fromScale(0.5, 0.5)
	farmOvCard.Size = UDim2.fromOffset(420, 440)
	farmOvCard.ZIndex = 81
	farmOvCard.Parent = farmOvBg
	Theme.styleWood(farmOvCard, 14, Theme.COL_GOLD_MAIN)

	Theme.makeRibbonHeader(farmOvCard, "Amélioration du bâtiment", 84)
	local farmOvRibbonLbl = farmOvCard:FindFirstChild("RibbonHeader") and farmOvCard.RibbonHeader:FindFirstChildOfClass("TextLabel")

	local farmOvInner = Instance.new("Frame")
	farmOvInner.Position = UDim2.fromOffset(10, 32)
	farmOvInner.Size = UDim2.new(1, -20, 1, -76)
	farmOvInner.ZIndex = 82
	farmOvInner.Parent = farmOvCard
	Theme.styleParchment(farmOvInner, 12, Theme.COL_WOOD_DARK)

	local farmOvCloseBtn = Theme.makeButton(farmOvCard, "X", UDim2.fromOffset(38, 38), UDim2.new(0.5, -19, 1, -20), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 16)
	farmOvCloseBtn.ZIndex = 85
	Theme.addCorner(farmOvCloseBtn, 99)
	farmOvCloseBtn.MouseButton1Click:Connect(function()
		farmOvBg.Visible = false
	end)

	-- Sub-panel A: Épouvantail (IMG_4915)
	local scOvPanel = Instance.new("Frame")
	scOvPanel.Size = UDim2.fromScale(1, 1)
	scOvPanel.BackgroundTransparency = 1
	scOvPanel.ZIndex = 83
	scOvPanel.Parent = farmOvInner

	local scArtStage = Instance.new("Frame")
	scArtStage.Position = UDim2.fromOffset(10, 10)
	scArtStage.Size = UDim2.new(1, -20, 0, 134)
	scArtStage.BackgroundColor3 = Color3.fromHex("#E6D19C")
	scArtStage.ZIndex = 83
	scArtStage.Parent = scOvPanel
	Theme.addCorner(scArtStage, 10)
	Theme.addStroke(scArtStage, Theme.COL_WOOD_STROKE, 1.8)
	local scTag = Theme.makePillBadge(scArtStage, "Épouvantail", Theme.COL_WOOD_TOP, UDim2.fromOffset(8, 8), UDim2.fromOffset(100, 22))
	scTag.ZIndex = 85
	local scImg = Instance.new("ImageLabel")
	scImg.AnchorPoint = Vector2.new(0.5, 0.5)
	scImg.Position = UDim2.fromScale(0.5, 0.54)
	scImg.Size = UDim2.fromOffset(112, 112)
	scImg.BackgroundTransparency = 1
	scImg.Image = (AssetIds.CHANTIER_U and AssetIds.CHANTIER_U.Scarecrow) or ""
	scImg.ScaleType = Enum.ScaleType.Fit
	scImg.ZIndex = 84
	scImg.Parent = scArtStage

	local scFlavor = Theme.makeLabel(scOvPanel, "Obtenez un bonus de combat global et protégez vos récoltes contre les voleurs.", UDim2.new(1, -24, 0, 34), UDim2.fromOffset(12, 148), Theme.COL_INK_DARK, 11, Enum.TextXAlignment.Center, false)
	scFlavor.ZIndex = 83

	local scTableCard = Instance.new("Frame")
	scTableCard.Position = UDim2.fromOffset(12, 186)
	scTableCard.Size = UDim2.new(1, -24, 0, 110)
	scTableCard.BackgroundColor3 = Color3.fromHex("#EFE3CA")
	scTableCard.ZIndex = 83
	scTableCard.Parent = scOvPanel
	Theme.addCorner(scTableCard, 10)
	Theme.addStroke(scTableCard, Theme.COL_WOOD_STROKE, 1.5)

	local scOvStatsLbl = Theme.makeLabel(scTableCard, "Niveau : 1 >> 2\nATQ globale : +2% >> +4%\nDEF globale : +2% >> +4%\nBonus quantité récolte : +0% >> +10%", UDim2.new(1, -16, 1, -12), UDim2.fromOffset(8, 6), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Center, true)
	scOvStatsLbl.ZIndex = 84

	local scUpBtn = Theme.makeButton(scOvPanel, "Améliorer (15 Fruits)", UDim2.new(0.76, 0, 0, 44), UDim2.new(0.12, 0, 1, -54), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 14)
	scUpBtn.Name = "FarmScarecrowUpgradeBtn"
	scUpBtn.ZIndex = 84
	scUpBtn.MouseButton1Click:Connect(function()
		sendAction("ManorUpgradeScarecrow")
	end)

	-- Sub-panel B: Voler des légumes
	local stealOvPanel = Instance.new("Frame")
	stealOvPanel.Size = UDim2.fromScale(1, 1)
	stealOvPanel.BackgroundTransparency = 1
	stealOvPanel.Visible = false
	stealOvPanel.ZIndex = 83
	stealOvPanel.Parent = farmOvInner

	local stealTop = Instance.new("Frame")
	stealTop.Position = UDim2.fromOffset(10, 8)
	stealTop.Size = UDim2.new(1, -20, 0, 48)
	stealTop.BackgroundTransparency = 1
	stealTop.ZIndex = 83
	stealTop.Parent = stealOvPanel
	local thiefImg = Instance.new("ImageLabel")
	thiefImg.Size = UDim2.fromOffset(44, 44)
	thiefImg.BackgroundTransparency = 1
	thiefImg.Image = (AssetIds.CHANTIER_U and AssetIds.CHANTIER_U.FarmThief) or ""
	thiefImg.ScaleType = Enum.ScaleType.Fit
	thiefImg.ZIndex = 84
	thiefImg.Parent = stealTop
	local stealRemainLbl = Theme.makeLabel(stealTop, "Chances de vol restantes : 5/5", UDim2.new(1, -56, 1, 0), UDim2.fromOffset(52, 0), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Left, true)
	stealRemainLbl.ZIndex = 84

	local stealScroll = Instance.new("ScrollingFrame")
	stealScroll.Position = UDim2.fromOffset(10, 60)
	stealScroll.Size = UDim2.new(1, -20, 1, -68)
	stealScroll.BackgroundTransparency = 1
	stealScroll.BorderSizePixel = 0
	stealScroll.ScrollBarThickness = 4
	stealScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	stealScroll.CanvasSize = UDim2.new()
	stealScroll.ZIndex = 83
	stealScroll.Parent = stealOvPanel
	local stealLayout = Instance.new("UIListLayout")
	stealLayout.Padding = UDim.new(0, 6)
	stealLayout.Parent = stealScroll

	for nIdx, nDef in ManorConfig.NPC_FARM_NEIGHBORS do
		local nRow = Instance.new("Frame")
		nRow.Size = UDim2.new(1, -4, 0, 56)
		nRow.ZIndex = 84
		nRow.Parent = stealScroll
		Theme.styleDarkCard(nRow, 10, Theme.COL_WOOD_STROKE)
		Theme.makeLabel(nRow, nDef.name, UDim2.new(1, -118, 0, 22), UDim2.fromOffset(10, 6), Theme.COL_GOLD_LIGHT, 13, Enum.TextXAlignment.Left, true).ZIndex = 85
		Theme.makeLabel(nRow, `Épouvantail Niv.{nDef.scarecrowLevel} • Stock ~{nDef.fruitsStock} Fruits`, UDim2.new(1, -118, 0, 20), UDim2.fromOffset(10, 28), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, false).ZIndex = 85
		local sBtn = Theme.makeButton(nRow, "Voler !", UDim2.fromOffset(92, 36), UDim2.new(1, -100, 0.5, -18), Theme.COL_PURPLE_LIGHT, Theme.COL_PURPLE_DARK, Theme.COL_WOOD_DARK, 12)
		sBtn.Name = `StealNeighborBtn_{nIdx}`
		sBtn.ZIndex = 86
		local idxCopy = nIdx
		sBtn.MouseButton1Click:Connect(function()
			sendAction("ManorStealFarm", idxCopy)
		end)
	end

	-- Sub-panel C: Travail & Journal
	local workJournalPanel = Instance.new("Frame")
	workJournalPanel.Size = UDim2.fromScale(1, 1)
	workJournalPanel.BackgroundTransparency = 1
	workJournalPanel.Visible = false
	workJournalPanel.ZIndex = 83
	workJournalPanel.Parent = farmOvInner

	local workStatusLbl = Theme.makeLabel(workJournalPanel, "Travailleur disponible !", UDim2.new(1, -24, 0, 74), UDim2.fromOffset(12, 16), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Center, true)
	workStatusLbl.ZIndex = 84
	local workActionBtn = Theme.makeButton(workJournalPanel, "Démarrer Travail (60s)", UDim2.fromOffset(220, 44), UDim2.new(0.5, -110, 0, 96), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 13)
	workActionBtn.Name = "FarmWorkActionBtn"
	workActionBtn.ZIndex = 85
	workActionBtn.MouseButton1Click:Connect(function()
		sendAction("ManorFarmWork", 1)
	end)

	local journalTitleLbl = Theme.makeLabel(workJournalPanel, "Journal récent de la Ferme", UDim2.new(1, -24, 0, 24), UDim2.fromOffset(12, 152), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Left, true)
	journalTitleLbl.ZIndex = 84
	local journalLogLbl = Theme.makeLabel(workJournalPanel, "Aucune activité sociale enregistrée.", UDim2.new(1, -24, 1, -184), UDim2.fromOffset(12, 178), Theme.COL_INK_MUTED, 11, Enum.TextXAlignment.Left, false)
	journalLogLbl.TextYAlignment = Enum.TextYAlignment.Top
	journalLogLbl.ZIndex = 84

	local function openFarmSubOverlay(kind: "Scarecrow" | "Steal" | "WorkJournal")
		scOvPanel.Visible = kind == "Scarecrow"
		stealOvPanel.Visible = kind == "Steal"
		workJournalPanel.Visible = kind == "WorkJournal"
		if farmOvRibbonLbl and farmOvRibbonLbl:IsA("TextLabel") then
			farmOvRibbonLbl.Text = if kind == "Scarecrow"
				then "Amélioration du bâtiment"
				elseif kind == "Steal" then "Voler des légumes"
				else "Travail & Journal"
		end
		farmOvBg.Visible = true
	end

	farmScarecrowBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		openFarmSubOverlay("Scarecrow")
	end)
	farmStealBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		openFarmSubOverlay("Steal")
	end)
	farmWorkBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		openFarmSubOverlay("WorkJournal")
	end)
	farmJournalBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		openFarmSubOverlay("WorkJournal")
	end)

	-- =========================================================================
	-- VIEW 2: MINE (IMG_4922)
	-- =========================================================================
	local mineView = Instance.new("Frame")
	mineView.Size = UDim2.fromScale(1, 1)
	mineView.BackgroundTransparency = 1
	mineView.Visible = false
	mineView.ZIndex = 67
	mineView.Parent = body

	local mineHead = Instance.new("Frame")
	mineHead.Size = UDim2.new(1, 0, 0, 40)
	mineHead.ZIndex = 68
	mineHead.Parent = mineView
	Theme.styleWood(mineHead, 10, Theme.COL_GOLD_DARK)
	local depthLbl = Theme.makeLabel(mineHead, "Profondeur : 1m", UDim2.fromScale(0.55, 1), UDim2.fromOffset(12, 0), Theme.COL_CREAM_TEXT, 14, Enum.TextXAlignment.Left, true)
	depthLbl.ZIndex = 69
	local descendBtn = Theme.makeButton(mineHead, "Descendre (+1m)", UDim2.fromOffset(146, 30), UDim2.new(1, -154, 0.5, -15), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 12)
	descendBtn.ZIndex = 70
	descendBtn.MouseButton1Click:Connect(function()
		sendAction("ManorMineDescend")
	end)

	local mineBoard = Instance.new("Frame")
	mineBoard.Position = UDim2.fromOffset(0, 46)
	mineBoard.Size = UDim2.new(1, 0, 1, -124)
	mineBoard.BackgroundColor3 = Color3.fromHex("#2B1F19")
	mineBoard.ZIndex = 68
	mineBoard.Parent = mineView
	Theme.addCorner(mineBoard, 12)
	Theme.addStroke(mineBoard, Theme.COL_WOOD_DARK, 2.2)
	local mbPad = Instance.new("UIPadding")
	mbPad.PaddingTop = UDim.new(0, 8)
	mbPad.PaddingBottom = UDim.new(0, 8)
	mbPad.PaddingLeft = UDim.new(0, 8)
	mbPad.PaddingRight = UDim.new(0, 8)
	mbPad.Parent = mineBoard
	local mbGrid = Instance.new("UIGridLayout")
	mbGrid.CellSize = UDim2.new(1 / 6, -4, 1 / 5, -4)
	mbGrid.CellPadding = UDim2.fromOffset(4, 4)
	mbGrid.Parent = mineBoard

	local mineCells: { { row: number, col: number, btn: TextButton, icon: ImageLabel, stroke: UIStroke } } = {}
	for r = 1, ManorConfig.MINE_ROWS do
		for c = 1, ManorConfig.MINE_COLS do
			local cell = Instance.new("TextButton")
			cell.Text = ""
			cell.BackgroundColor3 = Color3.fromHex("#9E6B42")
			cell.AutoButtonColor = false
			cell.ZIndex = 69
			cell.Parent = mineBoard
			Theme.addCorner(cell, 8)
			local st = Theme.addStroke(cell, Color3.fromHex("#4A2B18"), 2)

			local icon = Instance.new("ImageLabel")
			icon.AnchorPoint = Vector2.new(0.5, 0.5)
			icon.Position = UDim2.fromScale(0.5, 0.5)
			icon.Size = UDim2.fromScale(0.76, 0.76)
			icon.BackgroundTransparency = 1
			icon.ScaleType = Enum.ScaleType.Fit
			icon.Visible = false
			icon.ZIndex = 70
			icon.Parent = cell

			cell.MouseButton1Click:Connect(function()
				sendAction("ManorMineTile", { row = r, col = c, tool = selectedMineTool })
			end)
			table.insert(mineCells, { row = r, col = c, btn = cell, icon = icon, stroke = st })
		end
	end

	local toolRow = Instance.new("Frame")
	toolRow.Position = UDim2.new(0, 0, 1, -72)
	toolRow.Size = UDim2.new(1, 0, 0, 64)
	toolRow.BackgroundTransparency = 1
	toolRow.ZIndex = 68
	toolRow.Parent = mineView
	local toolGrid = Instance.new("UIGridLayout")
	toolGrid.CellSize = UDim2.fromScale(0.32, 1)
	toolGrid.CellPadding = UDim2.fromScale(0.02, 0)
	toolGrid.Parent = toolRow

	local toolWidgets: { [string]: { lbl: TextLabel, stroke: UIStroke } } = {}
	for _, td in {
		{ id = "Pickaxe", name = "Pioche", img = AssetIds.MANOR.Pickaxe },
		{ id = "Drill", name = "Foreuse (Col)", img = AssetIds.MANOR.Drill },
		{ id = "Bomb", name = "Bombe (3x3)", img = AssetIds.MANOR.Bomb },
	} do
		local tb = Instance.new("TextButton")
		tb.Text = ""
		tb.BackgroundColor3 = Theme.COL_DARK_CARD_BOT
		tb.AutoButtonColor = false
		tb.ZIndex = 69
		tb.Parent = toolRow
		Theme.addCorner(tb, 10)
		local st = Theme.addStroke(tb, if td.id == selectedMineTool then Theme.COL_GOLD_LIGHT else Theme.COL_WOOD_STROKE, 2.2)

		local im = Instance.new("ImageLabel")
		im.AnchorPoint = Vector2.new(0, 0.5)
		im.Position = UDim2.fromOffset(8, 32)
		im.Size = UDim2.fromOffset(36, 36)
		im.BackgroundTransparency = 1
		im.Image = td.img
		im.ScaleType = Enum.ScaleType.Fit
		im.ZIndex = 70
		im.Parent = tb

		local tl = Theme.makeLabel(tb, td.name, UDim2.new(1, -50, 1, 0), UDim2.fromOffset(48, 0), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, true)
		tl.ZIndex = 70
		tb.MouseButton1Click:Connect(function()
			selectedMineTool = td.id
			for k, w in toolWidgets do
				w.stroke.Color = if k == selectedMineTool then Theme.COL_GOLD_LIGHT else Theme.COL_WOOD_STROKE
			end
		end)
		toolWidgets[td.id] = { lbl = tl, stroke = st }
	end

	-- =========================================================================
	-- VIEW 3: STATUE DE PRIÈRE (IMG_4920: B..SSS+, score %, cadenas, Prière Auto)
	-- =========================================================================
	local statueView = Instance.new("Frame")
	statueView.Name = "ManorStatueView"
	statueView.Size = UDim2.fromScale(1, 1)
	statueView.BackgroundTransparency = 1
	statueView.Visible = false
	statueView.ZIndex = 67
	statueView.Parent = body

	local autoPrayTarget = "S"
	local AUTO_TARGETS = { "S", "SS", "SSS" }
	local autoTargetIdx = 1

	local stTop = Instance.new("Frame")
	stTop.Size = UDim2.new(1, 0, 0, 148)
	stTop.ClipsDescendants = true
	stTop.ZIndex = 68
	stTop.Parent = statueView
	Theme.addCorner(stTop, 12)
	Theme.addStroke(stTop, Theme.COL_GOLD_MAIN, 2)

	local stBg = Instance.new("ImageLabel")
	stBg.Size = UDim2.fromScale(1, 1)
	stBg.BackgroundTransparency = 1
	stBg.Image = AssetIds.MANOR.StatueShrineBg or AssetIds.MANOR.BldgStatue
	stBg.ScaleType = Enum.ScaleType.Crop
	stBg.ZIndex = 68
	stBg.Parent = stTop

	local stFruitsPill = Theme.makePillBadge(stTop, "Fruits : 0", Theme.COL_DARK_CARD_BOT, UDim2.fromOffset(8, 8), UDim2.fromOffset(124, 24))
	stFruitsPill.ZIndex = 70
	local stFruitsPillLbl = stFruitsPill:FindFirstChildOfClass("TextLabel") :: TextLabel

	local stTargetBtn = Theme.makeButton(stTop, "Stop: S", UDim2.fromOffset(82, 26), UDim2.new(1, -124, 0, 8), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 11)
	stTargetBtn.Name = "StatueTargetBtn"
	stTargetBtn.ZIndex = 70

	local stInfoBtn = Theme.makeButton(stTop, "i", UDim2.fromOffset(26, 26), UDim2.new(1, -34, 0, 8), Theme.COL_PARCHMENT_TOP, Theme.COL_PARCHMENT_BOT, Theme.COL_WOOD_DARK, 14)
	stInfoBtn.TextColor3 = Theme.COL_WOOD_DARK
	stInfoBtn.ZIndex = 70
	Theme.addCorner(stInfoBtn, 99)

	local stLvWood = Instance.new("Frame")
	stLvWood.AnchorPoint = Vector2.new(0.5, 1)
	stLvWood.Position = UDim2.new(0.5, 0, 1, -6)
	stLvWood.Size = UDim2.fromOffset(176, 28)
	stLvWood.ZIndex = 70
	stLvWood.Parent = stTop
	Theme.styleWood(stLvWood, 8, Theme.COL_GOLD_LIGHT)
	local stLvLbl = Theme.makeLabel(stLvWood, "Statue 1", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 14, Enum.TextXAlignment.Center, true)
	stLvLbl.ZIndex = 71

	-- XP Progress Bar directly under shrine scene (IMG_4920)
	local stXpBg = Instance.new("Frame")
	stXpBg.Position = UDim2.fromOffset(0, 152)
	stXpBg.Size = UDim2.new(1, 0, 0, 18)
	stXpBg.BackgroundColor3 = Theme.COL_DARK_CARD_BOT
	stXpBg.BorderSizePixel = 0
	stXpBg.ZIndex = 68
	stXpBg.Parent = statueView
	Theme.addCorner(stXpBg, 99)
	Theme.addStroke(stXpBg, Theme.COL_WOOD_DARK, 1.5)
	local stXpFill = Instance.new("Frame")
	stXpFill.Size = UDim2.fromScale(0, 1)
	stXpFill.BackgroundColor3 = Theme.COL_GREEN_LIGHT
	stXpFill.BorderSizePixel = 0
	stXpFill.ZIndex = 69
	stXpFill.Parent = stXpBg
	Theme.addCorner(stXpFill, 99)
	local stXpLbl = Theme.makeLabel(stXpBg, "0/40", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, true)
	stXpLbl.ZIndex = 70
	Theme.addTextOutline(stXpLbl, Theme.COL_WOOD_DARK, 1.5)

	local blessList = Instance.new("Frame")
	blessList.Position = UDim2.fromOffset(0, 174)
	blessList.Size = UDim2.new(1, 0, 1, -230)
	blessList.BackgroundTransparency = 1
	blessList.ZIndex = 68
	blessList.Parent = statueView
	local blessLayout = Instance.new("UIListLayout")
	blessLayout.Padding = UDim.new(0, 6)
	blessLayout.Parent = blessList

	type BlessRowUI = {
		row: Frame,
		stroke: UIStroke,
		gradeBadge: Frame,
		gradeLbl: TextLabel,
		label: TextLabel,
		pctLbl: TextLabel,
		lockBtn: TextButton,
	}
	local blessRows: { BlessRowUI } = {}
	for i = 1, 5 do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 44)
		row.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
		row.ZIndex = 68
		row.Parent = blessList
		Theme.addCorner(row, 99)
		local st = Theme.addStroke(row, Theme.COL_WOOD_STROKE, 1.6)

		local gBadge = Instance.new("Frame")
		gBadge.Position = UDim2.fromOffset(6, 5)
		gBadge.Size = UDim2.fromOffset(42, 34)
		gBadge.BackgroundColor3 = Color3.fromHex("#F59E0B")
		gBadge.ZIndex = 69
		gBadge.Parent = row
		Theme.addCorner(gBadge, 99)
		Theme.addStroke(gBadge, Theme.COL_WOOD_DARK, 1.5)
		local gLbl = Theme.makeLabel(gBadge, "B", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 14, Enum.TextXAlignment.Center, true)
		gLbl.ZIndex = 70
		Theme.addTextOutline(gLbl, Theme.COL_WOOD_DARK, 1.6)

		local lbl = Theme.makeLabel(row, "Vide", UDim2.new(1, -182, 1, 0), UDim2.fromOffset(54, 0), Theme.COL_INK_DARK, 12, Enum.TextXAlignment.Left, true)
		lbl.ZIndex = 69
		local pctLbl = Theme.makeLabel(row, "(0%)", UDim2.fromOffset(54, 44), UDim2.new(1, -124, 0, 0), Theme.COL_INK_DARK, 12, Enum.TextXAlignment.Right, true)
		pctLbl.ZIndex = 69

		local lBtn = Theme.makeButton(row, "🔓", UDim2.fromOffset(58, 34), UDim2.new(1, -64, 0.5, -17), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 13)
		lBtn.Name = `BlessLock_{i}`
		lBtn.ZIndex = 70
		Theme.addCorner(lBtn, 99)
		lBtn.MouseButton1Click:Connect(function()
			sendAction("ManorToggleBlessingLock", i)
		end)
		table.insert(blessRows, {
			row = row,
			stroke = st,
			gradeBadge = gBadge,
			gradeLbl = gLbl,
			label = lbl,
			pctLbl = pctLbl,
			lockBtn = lBtn,
		})
	end

	local prayBtn = Theme.makeButton(statueView, "Prier (10 Fruits)", UDim2.new(0.49, -4, 0, 46), UDim2.new(0, 0, 1, -50), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 14)
	prayBtn.Name = "ManorPrayBtn"
	prayBtn.ZIndex = 70
	prayBtn.MouseButton1Click:Connect(function()
		sendAction("ManorPray")
	end)

	local autoPrayBtn = Theme.makeButton(statueView, "Prière Auto (S+)", UDim2.new(0.49, -4, 0, 46), UDim2.new(0.51, 4, 1, -50), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 14)
	autoPrayBtn.Name = "ManorAutoPrayBtn"
	autoPrayBtn.ZIndex = 70
	autoPrayBtn.MouseButton1Click:Connect(function()
		sendAction("ManorAutoPray", autoPrayTarget)
	end)

	stTargetBtn.MouseButton1Click:Connect(function()
		autoTargetIdx = (autoTargetIdx % #AUTO_TARGETS) + 1
		autoPrayTarget = AUTO_TARGETS[autoTargetIdx]
		stTargetBtn.Text = `Stop: {autoPrayTarget}`
		autoPrayBtn.Text = `Prière Auto ({autoPrayTarget}+)`
	end)

	local stInfoPopup = Instance.new("Frame")
	stInfoPopup.Size = UDim2.fromScale(0.92, 0.65)
	stInfoPopup.AnchorPoint = Vector2.new(0.5, 0.5)
	stInfoPopup.Position = UDim2.fromScale(0.5, 0.5)
	stInfoPopup.Visible = false
	stInfoPopup.ZIndex = 78
	stInfoPopup.Parent = statueView
	Theme.styleParchment(stInfoPopup, 14, Theme.COL_WOOD_DARK)
	local stInfoClose = Theme.makeButton(stInfoPopup, "X", UDim2.fromOffset(34, 34), UDim2.new(1, -24, 0, -10), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 15)
	stInfoClose.ZIndex = 80
	Theme.addCorner(stInfoClose, 99)
	stInfoClose.MouseButton1Click:Connect(function()
		stInfoPopup.Visible = false
	end)
	local stInfoTxt = table.concat({
		"Rangs de Bénédictions (Statue de Prière) :",
		"• B -> A -> S -> SS -> SSS -> SSS+ (Niv.5+ Statue)",
		"• Plus le score (%) est proche de 100%, plus la stat est haute !",
		"• Verrouiller 🔒 garde la ligne (+5 Fruits/tirage).",
		"• Prière Auto tire jusqu'à 10x jusqu'au rang cible.",
	}, "\n")
	Theme.makeLabel(stInfoPopup, stInfoTxt, UDim2.new(1, -28, 1, -28), UDim2.fromOffset(14, 14), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Left, false).ZIndex = 79
	stInfoBtn.MouseButton1Click:Connect(function()
		stInfoPopup.Visible = not stInfoPopup.Visible
	end)

	-- =========================================================================
	-- VIEW 4: PARC TECHNOLOGIQUE
	-- =========================================================================
	local techView = Instance.new("Frame")
	techView.Size = UDim2.fromScale(1, 1)
	techView.BackgroundTransparency = 1
	techView.Visible = false
	techView.ZIndex = 67
	techView.Parent = body

	local techScroll = Instance.new("ScrollingFrame")
	techScroll.Size = UDim2.fromScale(1, 1)
	techScroll.BackgroundTransparency = 1
	techScroll.BorderSizePixel = 0
	techScroll.ScrollBarThickness = 5
	techScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	techScroll.CanvasSize = UDim2.new()
	techScroll.ZIndex = 68
	techScroll.Parent = techView
	local techList = Instance.new("UIListLayout")
	techList.Padding = UDim.new(0, 8)
	techList.Parent = techScroll

	local techRows: { [string]: { lvLbl: TextLabel, descLbl: TextLabel, btn: TextButton } } = {}
	for _, tDef in ManorConfig.TECH_NODES do
		local tid = tDef.id
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, -6, 0, 82)
		card.ZIndex = 68
		card.Parent = techScroll
		Theme.styleDarkCard(card, 12, Theme.COL_BLUE_LIGHT)

		local title = Theme.makeLabel(card, `{tDef.name} (Niv. 0/20)`, UDim2.new(1, -150, 0, 24), UDim2.fromOffset(12, 8), Theme.COL_GOLD_LIGHT, 14, Enum.TextXAlignment.Left, true)
		title.ZIndex = 69
		local desc = Theme.makeLabel(card, tDef.desc, UDim2.new(1, -150, 0, 38), UDim2.fromOffset(12, 34), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, false)
		desc.ZIndex = 69
		local btn = Theme.makeButton(card, "Rechercher", UDim2.fromOffset(132, 46), UDim2.new(1, -142, 0.5, -23), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 11)
		btn.ZIndex = 70
		btn.MouseButton1Click:Connect(function()
			sendAction("ManorUpgradeTech", tid)
		end)
		techRows[tid] = { lvLbl = title, descLbl = desc, btn = btn }
	end

	-- =========================================================================
	-- REFRESH & NAVIGATION
	-- =========================================================================
	local VIEW_TITLES = {
		Map = "Domaine du Manoir",
		Farm = "Ferme & Épouvantail",
		Mine = "Mine Profonde",
		Statue = "Statue de Prière",
		Tech = "Parc Technologique",
	}

	local function refresh(state: Types.ClientStateSnapshot)
		local p = state.profile
		local m = p.manor
		if not m then
			return
		end
		local now = os.time()

		resFruitLbl.Text = Theme.formatNum(m.fruits)
		resOreLbl.Text = Theme.formatNum(m.ores)
		resPickLbl.Text = `{m.pickaxes}/{ManorConfig.MAX_PICKAXES}`
		resGoldLbl.Text = Theme.formatNum(p.gold)

		local readyCrops = ManorConfig.countReadyCrops(m, now)
		local bonuses = ManorConfig.computeManorBonuses(m)
		mapBonusLbl.Text = `Bonus : ATQ +{math.floor(bonuses.atkPct)}% • PV +{math.floor(bonuses.hpPct)}% • DEF +{math.floor(bonuses.defPct)}% • Crit +{string.format("%.1f", bonuses.critPct)}%`

		farmMapSub.Text = if readyCrops > 0 then `{readyCrops} prêtes !` else `Épouv. Niv.{m.scarecrowLevel}`
		farmMapDot.Visible = readyCrops > 0
		mineMapSub.Text = `{m.mineDepth}m • {m.pickaxes} Pioches`
		mineMapDot.Visible = m.pickaxes >= 15
		statueMapSub.Text = `Statue Niv.{m.statueLevel}`
		statueMapDot.Visible = m.fruits >= 20
		techMapSub.Text = `{m.ores} Minerais`
		techMapDot.Visible = m.ores >= 10

		-- Farm View
		for i = 1, ManorConfig.FARM_PLOT_COUNT do
			local pw = plotWidgets[i]
			local pl = m.farmPlots[i]
			if not pl or pl.seedId == nil then
				pw.btn.BackgroundColor3 = Color3.fromHex("#7D4E2A")
				pw.stroke.Color = Theme.COL_WOOD_DARK
				pw.img.Visible = false
				pw.lbl.Text = "Terre libre\nPlanter"
				pw.lbl.TextColor3 = Theme.COL_CREAM_TEXT
			else
				local sDef = ManorConfig.getSeedDef(pl.seedId)
				local rem = math.max(0, pl.duration - (now - pl.plantedAt))
				pw.img.Visible = true
				if rem <= 0 then
					pw.btn.BackgroundColor3 = Color3.fromHex("#4F8A36")
					pw.stroke.Color = Theme.COL_GOLD_LIGHT
					pw.lbl.Text = `{if sDef then sDef.name else "Prêt"}\nRécolter !`
					pw.lbl.TextColor3 = Theme.COL_GOLD_LIGHT
				else
					pw.btn.BackgroundColor3 = Color3.fromHex("#5A6A30")
					pw.stroke.Color = Theme.COL_WOOD_STROKE
					pw.lbl.Text = `{if sDef then sDef.name else "Pousse"}\n{rem}s`
					pw.lbl.TextColor3 = Theme.COL_CREAM_TEXT
				end
			end
		end

		local scCost = ManorConfig.getScarecrowCost(m.scarecrowLevel)
		scTitle.Text = `Ferme Sociale & Épouvantail (Niv. {m.scarecrowLevel})`
		scDesc.Text = `ATQ +{m.scarecrowLevel * 2}% • DEF +{m.scarecrowLevel * 2}% • Récolte +{(m.scarecrowLevel - 1) * 10}%`
		farmScarecrowBtn.Text = `Épouvantail\nNiv.{m.scarecrowLevel}`
		local stealsLeft = m.stealsLeft or ManorConfig.MAX_DAILY_STEALS
		farmStealBtn.Text = `Voler\n({stealsLeft}/{ManorConfig.MAX_DAILY_STEALS})`
		stealRemainLbl.Text = `Chances de vol restantes : {stealsLeft}/{ManorConfig.MAX_DAILY_STEALS}`

		scOvStatsLbl.Text = `Niveau : {m.scarecrowLevel} >> {m.scarecrowLevel + 1}\nATQ globale : +{m.scarecrowLevel * 2}% >> +{(m.scarecrowLevel + 1) * 2}%\nDEF globale : +{m.scarecrowLevel * 2}% >> +{(m.scarecrowLevel + 1) * 2}%\nBonus quantité récolte : +{(m.scarecrowLevel - 1) * 10}% >> +{m.scarecrowLevel * 10}%`
		scUpBtn.Text = `Améliorer ({scCost} Fruits)`

		local wEnd = m.workEndUnix or 0
		if wEnd > 0 then
			local rem = wEnd - now
			if rem > 0 then
				workStatusLbl.Text = `En poste chez {m.workTargetName or "Voisin"}\nTemps restant : {rem}s`
				workActionBtn.Text = `En cours ({rem}s)`
				farmWorkBtn.Text = `Travail\n{rem}s`
			else
				local rew = m.workRewardFruits or ManorConfig.WORK_REWARD_FRUITS
				workStatusLbl.Text = `Travail terminé chez {m.workTargetName or "Voisin"} !\nRécompense prête : +{rew} Fruits, +{ManorConfig.WORK_REWARD_PICKAXES} Pioches`
				workActionBtn.Text = `Réclamer +{rew} Fruits !`
				farmWorkBtn.Text = "Travail\nPrêt !"
			end
		else
			workStatusLbl.Text = `Envoyez un champignon travailler chez un voisin (60s)\npour +{ManorConfig.WORK_REWARD_FRUITS} Fruits & +{ManorConfig.WORK_REWARD_PICKAXES} Pioches !`
			workActionBtn.Text = "Démarrer Travail (60s)"
			farmWorkBtn.Text = "Travail"
		end
		if m.farmLog and #m.farmLog > 0 then
			journalLogLbl.Text = table.concat(m.farmLog, "\n• ")
		else
			journalLogLbl.Text = "Aucune activité sociale enregistrée aujourd'hui."
		end

		-- Mine View
		depthLbl.Text = `Profondeur : {m.mineDepth * 5}m`
		local bottomClear = false
		for c = 1, ManorConfig.MINE_COLS do
			if m.mineGrid[ManorConfig.MINE_ROWS][c] == "Empty" then
				bottomClear = true
				break
			end
		end
		descendBtn.Visible = bottomClear

		for _, mc in mineCells do
			local tk = m.mineGrid[mc.row] and m.mineGrid[mc.row][mc.col] or "Dirt"
			if tk == "Empty" then
				mc.btn.BackgroundColor3 = Color3.fromHex("#1F1510")
				mc.stroke.Color = Color3.fromHex("#3B281E")
				mc.icon.Visible = false
			elseif tk == "Rock" then
				mc.btn.BackgroundColor3 = Color3.fromHex("#7D8591")
				mc.stroke.Color = Color3.fromHex("#454B54")
				mc.icon.Visible = false
			elseif tk == "Ore" then
				mc.btn.BackgroundColor3 = Color3.fromHex("#6C523E")
				mc.stroke.Color = Color3.fromHex("#7CE8FF")
				mc.icon.Image = AssetIds.MANOR.Ore
				mc.icon.Visible = true
			elseif tk == "Crystal" then
				mc.btn.BackgroundColor3 = Color3.fromHex("#2C4578")
				mc.stroke.Color = Color3.fromHex("#A855F7")
				mc.icon.Image = AssetIds.MANOR.Ore
				mc.icon.Visible = true
			elseif tk == "GemChest" then
				mc.btn.BackgroundColor3 = Color3.fromHex("#80531C")
				mc.stroke.Color = Theme.COL_GOLD_LIGHT
				mc.icon.Image = AssetIds.PROPS.Chest
				mc.icon.Visible = true
			else
				mc.btn.BackgroundColor3 = Color3.fromHex("#A66F46")
				mc.stroke.Color = Color3.fromHex("#59371E")
				mc.icon.Visible = false
			end
		end
		toolWidgets.Pickaxe.lbl.Text = `Pioche\n{m.pickaxes}/{ManorConfig.MAX_PICKAXES}`
		toolWidgets.Drill.lbl.Text = `Foreuse\n{m.drills}`
		toolWidgets.Bomb.lbl.Text = `Bombe\n{m.bombs}`

		-- Statue View (IMG_4920)
		local needXp = ManorConfig.getStatueXpNeeded(m.statueLevel)
		stFruitsPillLbl.Text = `Fruits : {m.fruits}`
		stLvLbl.Text = `Statue {m.statueLevel}`
		stXpLbl.Text = `{m.statueXp}/{needXp}`
		stXpFill.Size = UDim2.fromScale(math.clamp(m.statueXp / math.max(1, needXp), 0, 1), 1)
		local lockedCount = 0
		for i = 1, 5 do
			local br = blessRows[i]
			local bl = m.blessings[i]
			if bl and bl.value > 0 then
				local gradeId = bl.grade or ManorConfig.gradeFromRarity(bl.rarity)
				local gInfo = ManorConfig.getGradeInfo(gradeId)
				local sName = ManorConfig.STAT_LABELS[bl.stat] or bl.stat
				local pct = bl.rollPct or 72
				br.gradeLbl.Text = gradeId
				br.gradeBadge.BackgroundColor3 = Color3.fromHex(gInfo.hex)
				if gInfo.order >= 3 then
					br.row.BackgroundColor3 = Color3.fromHex("#F59E0B")
					br.stroke.Color = Color3.fromHex(gInfo.hex)
					br.label.TextColor3 = Theme.COL_CREAM_TEXT
					br.pctLbl.TextColor3 = Theme.COL_CREAM_TEXT
				else
					br.row.BackgroundColor3 = Color3.fromHex(gInfo.bgHex)
					br.stroke.Color = Theme.COL_WOOD_STROKE
					br.label.TextColor3 = Theme.COL_INK_DARK
					br.pctLbl.TextColor3 = Color3.fromHex("#5B21B6")
				end
				br.label.Text = `{sName} +{bl.value}%`
				br.pctLbl.Text = `({pct}%)`
			else
				br.gradeLbl.Text = "-"
				br.gradeBadge.BackgroundColor3 = Theme.COL_WOOD_TOP
				br.row.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
				br.stroke.Color = Theme.COL_WOOD_STROKE
				br.label.Text = "(Emplacement vide — Priez !)"
				br.label.TextColor3 = Theme.COL_INK_MUTED
				br.pctLbl.Text = ""
			end
			local isLocked = bl and bl.locked == true
			if isLocked then
				lockedCount += 1
			end
			br.lockBtn.Text = if isLocked then "🔒" else "🔓"
			local lg = br.lockBtn:FindFirstChildOfClass("UIGradient")
			if lg then
				lg.Color = if isLocked
					then ColorSequence.new(Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK)
					else ColorSequence.new(Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT)
			end
		end
		prayBtn.Text = `Prier ({ManorConfig.getPrayCost(lockedCount)} Fruits)`

		-- Tech View
		for _, tDef in ManorConfig.TECH_NODES do
			local tr = techRows[tDef.id]
			local lv = m.techLevels[tDef.id] or 0
			local curVal = lv * tDef.perLevel
			local nxtVal = (lv + 1) * tDef.perLevel
			tr.lvLbl.Text = `{tDef.name} (Niv. {lv}/{ManorConfig.MAX_TECH_LEVEL})`
			if lv >= ManorConfig.MAX_TECH_LEVEL then
				tr.descLbl.Text = `{tDef.desc} • Actuel : +{curVal}% (MAX)`
				tr.btn.Text = "MAX"
			else
				local oCost, gCost = ManorConfig.getTechCost(tDef, lv)
				tr.descLbl.Text = `{tDef.desc} • +{curVal}% >> +{nxtVal}%`
				tr.btn.Text = `{oCost} Min.\n{Theme.formatNum(gCost)} Or`
			end
		end
	end

	setView = function(viewName: string)
		activeView = viewName
		mapView.Visible = viewName == "Map"
		farmView.Visible = viewName == "Farm"
		mineView.Visible = viewName == "Mine"
		statueView.Visible = viewName == "Statue"
		techView.Visible = viewName == "Tech"
		backBtn.Visible = viewName ~= "Map"
		if ribbonTitleLbl then
			ribbonTitleLbl.Text = VIEW_TITLES[viewName] or "Domaine du Manoir"
		end
		ribbonBg.Visible = true
		if latestState then
			refresh(latestState)
		end
	end

	backBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		setView("Map")
	end)
	closeBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		backdrop.Visible = false
		ModalManager.notifyClosed("ManorUI")
	end)

	ModalManager.register("ManorUI", function()
		farmOvBg.Visible = false
		backdrop.Visible = false
	end)

	-- Live 1s countdown loop for farm crop timers when Manor Farm is visible
	task.spawn(function()
		while backdrop.Parent do
			task.wait(1)
			if backdrop.Visible and activeView == "Farm" and latestState then
				refresh(latestState)
			end
		end
	end)

	return {
		open = function(initialView: string?)
			ModalManager.openExclusive("ManorUI")
			backdrop.Visible = true
			setView(initialView or "Map")
		end,
		close = function()
			backdrop.Visible = false
			ModalManager.notifyClosed("ManorUI")
		end,
		update = function(state: Types.ClientStateSnapshot)
			latestState = state
			if backdrop.Visible then
				refresh(state)
			end
		end,
	}
end

return ManorUI
