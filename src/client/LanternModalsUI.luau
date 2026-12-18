--!strict
-- Legend of Mushroom Lantern Upgrade Modal (IMG_4881) & Auto-Allumer Filter Modal (IMG_4882)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local GameConfig = require(Shared:WaitForChild("GameConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)
local ArtIcons = require(script.Parent.ArtIcons)
local ModalManager = require(script.Parent.ModalManager)
local Theme = require(script.Parent.Theme)

local LanternModalsUI = {}

export type Controller = {
	openUpgrade: () -> (),
	openAuto: () -> (),
	update: (state: Types.ClientStateSnapshot) -> (),
}

local STAT_OPTIONS: { { key: string, label: string } } = {
	{ key = "Any", label = "Arbitraire" },
	{ key = "critPct", label = "Crit" },
	{ key = "comboPct", label = "Combo" },
	{ key = "counterPct", label = "Contre" },
	{ key = "dodgePct", label = "Esquive" },
	{ key = "skillDmgPct", label = "Dégâts Sorts" },
	{ key = "regenPct", label = "Régén" },
	{ key = "stunPct", label = "Étourdissement" },
}

local function getStatLabel(key: string): string
	for _, s in STAT_OPTIONS do
		if s.key == key then
			return s.label
		end
	end
	return "Arbitraire"
end

local function cycleStatKey(curKey: string): string
	for i, s in STAT_OPTIONS do
		if s.key == curKey then
			local nxt = STAT_OPTIONS[(i % #STAT_OPTIONS) + 1]
			return nxt.key
		end
	end
	return "Any"
end

function LanternModalsUI.mount(parentGui: ScreenGui, sendAction: (action: string, arg1: any?, arg2: any?) -> ()): Controller
	local latestState: Types.ClientStateSnapshot? = nil

	-- =========================================================================
	-- 1. AMÉLIORER LA LAMPE MAGIQUE MODAL (IMG_4881)
	-- =========================================================================
	local upBackdrop: Frame
	upBackdrop = ModalManager.makeDismissBackdrop(parentGui, "LanternUpgradeBackdrop", 60, Color3.fromHex("#1A110B"), 0.42, function()
		upBackdrop.Visible = false
		ModalManager.notifyClosed("LanternUpgrade")
	end)

	local upWin = Instance.new("Frame")
	upWin.AnchorPoint = Vector2.new(0.5, 0.5)
	upWin.Position = UDim2.fromScale(0.5, 0.5)
	upWin.Size = UDim2.fromScale(0.90, 0.84)
	upWin.Active = true
	upWin.ZIndex = 61
	upWin.Parent = upBackdrop
	Theme.styleParchment(upWin, 14, Theme.COL_WOOD_DARK)
	local upConstraint = Instance.new("UISizeConstraint")
	upConstraint.MaxSize = Vector2.new(540, 620)
	upConstraint.Parent = upWin

	Theme.makeRibbonHeader(upWin, "Améliorer la lampe magique", 65)

	local upCloseBtn = Theme.makeButton(upWin, "X", UDim2.fromOffset(42, 42), UDim2.new(0.5, -21, 1, -20), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 18)
	upCloseBtn.ZIndex = 68
	Theme.addCorner(upCloseBtn, 99)
	upCloseBtn.MouseButton1Click:Connect(function()
		upBackdrop.Visible = false
		ModalManager.notifyClosed("LanternUpgrade")
	end)

	local upTopPill = Instance.new("Frame")
	upTopPill.Position = UDim2.fromOffset(18, 36)
	upTopPill.Size = UDim2.new(1, -36, 0, 38)
	upTopPill.BackgroundColor3 = Theme.COL_PARCHMENT_CARD
	upTopPill.ZIndex = 62
	upTopPill.Parent = upWin
	Theme.addCorner(upTopPill, 10)
	Theme.addStroke(upTopPill, Theme.COL_WOOD_STROKE, 1.5)
	ArtIcons.build(upTopPill, "GoldCoin", UDim2.fromOffset(24, 24), UDim2.fromOffset(22, 19), Theme.COL_GOLD_MAIN, 64)
	local upGoldLbl = Theme.makeLabel(upTopPill, "0 Or", UDim2.fromOffset(120, 38), UDim2.fromOffset(38, 0), Theme.COL_INK_DARK, 14, Enum.TextXAlignment.Left, true)
	upGoldLbl.ZIndex = 63
	local upLevelsLbl = Theme.makeLabel(upTopPill, "Niv. actuel : 1  >>  Suivant : 2", UDim2.new(1, -170, 1, 0), UDim2.fromOffset(162, 0), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Right, true)
	upLevelsLbl.ZIndex = 63

	local oddsScroll = Instance.new("ScrollingFrame")
	oddsScroll.Position = UDim2.fromOffset(18, 82)
	oddsScroll.Size = UDim2.new(1, -36, 1, -218)
	oddsScroll.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
	oddsScroll.BorderSizePixel = 0
	oddsScroll.ScrollBarThickness = 5
	oddsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	oddsScroll.CanvasSize = UDim2.new()
	oddsScroll.ZIndex = 62
	oddsScroll.Parent = upWin
	Theme.addCorner(oddsScroll, 10)
	Theme.addStroke(oddsScroll, Theme.COL_WOOD_STROKE, 1.5)
	local oddsList = Instance.new("UIListLayout")
	oddsList.Padding = UDim.new(0, 5)
	oddsList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	oddsList.Parent = oddsScroll
	local oddsPad = Instance.new("UIPadding")
	oddsPad.PaddingTop = UDim.new(0, 8)
	oddsPad.PaddingBottom = UDim.new(0, 8)
	oddsPad.PaddingLeft = UDim.new(0, 8)
	oddsPad.PaddingRight = UDim.new(0, 8)
	oddsPad.Parent = oddsScroll

	local upStepCard = Instance.new("Frame")
	upStepCard.Position = UDim2.new(0, 18, 1, -128)
	upStepCard.Size = UDim2.new(1, -36, 0, 96)
	upStepCard.BackgroundColor3 = Theme.COL_PARCHMENT_CARD
	upStepCard.ZIndex = 62
	upStepCard.Parent = upWin
	Theme.addCorner(upStepCard, 10)
	Theme.addStroke(upStepCard, Theme.COL_WOOD_STROKE, 1.8)

	local upStepTitle = Theme.makeLabel(upStepCard, "Palier 0/2 • Forges 0/8", UDim2.new(0.56, 0, 0, 24), UDim2.fromOffset(12, 8), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Left, true)
	upStepTitle.ZIndex = 63
	local upStepSub = Theme.makeLabel(upStepCard, "Améliorez pour débloquer de meilleures raretés", UDim2.new(0.56, 0, 0, 28), UDim2.fromOffset(12, 32), Theme.COL_INK_MUTED, 11, Enum.TextXAlignment.Left, false)
	upStepSub.ZIndex = 63

	local segRow = Instance.new("Frame")
	segRow.Position = UDim2.fromOffset(12, 64)
	segRow.Size = UDim2.new(0.54, -12, 0, 18)
	segRow.BackgroundTransparency = 1
	segRow.ZIndex = 63
	segRow.Parent = upStepCard
	local segLayout = Instance.new("UIListLayout")
	segLayout.FillDirection = Enum.FillDirection.Horizontal
	segLayout.Padding = UDim.new(0, 4)
	segLayout.Parent = segRow

	local upBuyBtn = Theme.makeButton(upStepCard, "Acheter\n180 Or", UDim2.fromOffset(172, 62), UDim2.new(1, -184, 0.5, -31), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 14)
	upBuyBtn.ZIndex = 64
	upBuyBtn.MouseButton1Click:Connect(function()
		sendAction("UpgradeLantern")
	end)

	local function refreshUpgradeModal(state: Types.ClientStateSnapshot)
		local p = state.profile
		upGoldLbl.Text = `{Theme.formatNum(p.gold)} Or`
		local curLv = math.clamp(p.lanternLevel, 1, GameConfig.MAX_LANTERN_LEVEL)
		local nxtLv = math.min(GameConfig.MAX_LANTERN_LEVEL, curLv + 1)
		upLevelsLbl.Text = if curLv >= GameConfig.MAX_LANTERN_LEVEL
			then `Niveau MAX : {curLv}`
			else `Actuel : {curLv}  >>  Suivant : {nxtLv}`

		for _, ch in oddsScroll:GetChildren() do
			if ch:IsA("Frame") then
				ch:Destroy()
			end
		end

		local curWeights = GameConfig.LANTERN_LEVELS[curLv].weights
		local nxtWeights = GameConfig.LANTERN_LEVELS[nxtLv].weights
		local curTotal = 0
		local nxtTotal = 0
		for _, r in GameConfig.GEAR_RARITY_ORDER do
			curTotal += (curWeights[r] or 0)
			nxtTotal += (nxtWeights[r] or 0)
		end

		for _, r in GameConfig.GEAR_RARITY_ORDER do
			local rInfo = GameConfig.RARITIES[r]
			local cw = curWeights[r] or 0
			local nw = nxtWeights[r] or 0
			local cp = if curTotal > 0 then (cw / curTotal) * 100 else 0
			local np = if nxtTotal > 0 then (nw / nxtTotal) * 100 else 0

			local pill = Instance.new("Frame")
			pill.Size = UDim2.new(1, -4, 0, 30)
			pill.BackgroundColor3 = rInfo.color:Lerp(Color3.fromHex("#251810"), 0.25)
			pill.ZIndex = 63
			pill.Parent = oddsScroll
			Theme.addCorner(pill, 99)
			Theme.addStroke(pill, Theme.COL_WOOD_DARK, 1.5)

			local nameL = Theme.makeLabel(pill, rInfo.name, UDim2.fromScale(0.36, 1), UDim2.fromOffset(12, 0), Theme.COL_CREAM_TEXT, 13, Enum.TextXAlignment.Left, true)
			nameL.ZIndex = 64
			Theme.addTextOutline(nameL, Theme.COL_WOOD_DARK, 1.4)

			local curL = Theme.makeLabel(pill, GameConfig.formatOddsPct(cp), UDim2.fromScale(0.28, 1), UDim2.fromScale(0.38, 0), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Center, true)
			curL.ZIndex = 64
			Theme.addTextOutline(curL, Theme.COL_WOOD_DARK, 1.3)

			local arrowL = Theme.makeLabel(pill, ">>", UDim2.fromScale(0.08, 1), UDim2.fromScale(0.64, 0), Theme.COL_GOLD_LIGHT, 12, Enum.TextXAlignment.Center, true)
			arrowL.ZIndex = 64

			local nxtColor = if np > cp then Theme.COL_GREEN_LIGHT elseif np < cp then Theme.COL_RED_LIGHT else Theme.COL_CREAM_TEXT
			local nxtL = Theme.makeLabel(pill, GameConfig.formatOddsPct(np), UDim2.fromScale(0.26, 1), UDim2.fromScale(0.72, 0), nxtColor, 12, Enum.TextXAlignment.Center, true)
			nxtL.ZIndex = 64
			Theme.addTextOutline(nxtL, Theme.COL_WOOD_DARK, 1.3)
		end

		for _, ch in segRow:GetChildren() do
			if ch:IsA("Frame") then
				ch:Destroy()
			end
		end
		if curLv >= GameConfig.MAX_LANTERN_LEVEL then
			upStepTitle.Text = "Lanterne au Niveau MAX !"
			upStepSub.Text = "Toutes les raretés Cosmiques sont actives."
			upBuyBtn.Text = "NIVEAU MAX"
		else
			upStepTitle.Text = `Palier {state.lanternStep}/{state.lanternStepsRequired} • Forges {state.lanternStepForges}/{state.lanternForgesPerStep}`
			local ready = state.lanternStepForges >= state.lanternForgesPerStep and p.gold >= state.lanternGoldPerStep
			upStepSub.Text = if ready then "Prêt ! Validez ce palier maintenant !" else `Forgez encore {math.max(0, state.lanternForgesPerStep - state.lanternStepForges)} objet(s)`
			upBuyBtn.Text = `Améliorer\n{Theme.formatNum(state.lanternGoldPerStep)} Or`
			local segCount = math.max(1, state.lanternStepsRequired)
			for i = 1, segCount do
				local seg = Instance.new("Frame")
				seg.Size = UDim2.new(1 / segCount, -4, 1, 0)
				seg.BackgroundColor3 = if i <= state.lanternStep then Theme.COL_GREEN_LIGHT else Theme.COL_WOOD_DARK
				seg.ZIndex = 64
				seg.Parent = segRow
				Theme.addCorner(seg, 4)
				Theme.addStroke(seg, Theme.COL_WOOD_DARK, 1.2)
			end
		end
	end

	-- =========================================================================
	-- 2. AUTO-ALLUMER FILTER MODAL (IMG_4882)
	-- =========================================================================
	local autoBackdrop: Frame
	autoBackdrop = ModalManager.makeDismissBackdrop(parentGui, "AutoAllumerBackdrop", 60, Color3.fromHex("#1A110B"), 0.42, function()
		autoBackdrop.Visible = false
		ModalManager.notifyClosed("LanternAuto")
	end)

	local autoWin = Instance.new("Frame")
	autoWin.AnchorPoint = Vector2.new(0.5, 0.5)
	autoWin.Position = UDim2.fromScale(0.5, 0.5)
	autoWin.Size = UDim2.fromScale(0.90, 0.78)
	autoWin.Active = true
	autoWin.ZIndex = 61
	autoWin.Parent = autoBackdrop
	Theme.styleParchment(autoWin, 14, Theme.COL_WOOD_DARK)
	local autoConstraint = Instance.new("UISizeConstraint")
	autoConstraint.MaxSize = Vector2.new(480, 520)
	autoConstraint.Parent = autoWin

	Theme.makeRibbonHeader(autoWin, "Auto-Allumer", 65)

	local autoCloseBtn = Theme.makeButton(autoWin, "X", UDim2.fromOffset(42, 42), UDim2.new(0.5, -21, 1, -20), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 18)
	autoCloseBtn.ZIndex = 68
	Theme.addCorner(autoCloseBtn, 99)
	autoCloseBtn.MouseButton1Click:Connect(function()
		autoBackdrop.Visible = false
		ModalManager.notifyClosed("LanternAuto")
	end)

	local localCfg: Types.AutoForgeConfig = {
		minRarityOrder = 3,
		filter1Enabled = true,
		filter1StatA = "Any",
		filter1StatB = "Any",
		filter2Enabled = false,
		filter2StatA = "Any",
		filter2StatB = "Any",
		batchCount = 1,
		stopOnPowerUp = true,
	}

	local innerCard = Instance.new("Frame")
	innerCard.Position = UDim2.fromOffset(18, 42)
	innerCard.Size = UDim2.new(1, -36, 1, -138)
	innerCard.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
	innerCard.ZIndex = 62
	innerCard.Parent = autoWin
	Theme.addCorner(innerCard, 12)
	Theme.addStroke(innerCard, Theme.COL_WOOD_STROKE, 1.8)

	Theme.makeLabel(innerCard, "Qualité min.", UDim2.fromOffset(110, 36), UDim2.fromOffset(14, 14), Theme.COL_INK_DARK, 14, Enum.TextXAlignment.Left, true).ZIndex = 63
	local qualBtn = Theme.makeButton(innerCard, "Rare et supérieur", UDim2.new(1, -142, 0, 36), UDim2.fromOffset(128, 14), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 13)
	qualBtn.ZIndex = 64

	Theme.makeLabel(innerCard, "Filtrage 1", UDim2.fromOffset(120, 26), UDim2.fromOffset(14, 62), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Left, true).ZIndex = 63
	local f1Chk = Theme.makeButton(innerCard, "✓", UDim2.fromOffset(28, 28), UDim2.new(1, -42, 0, 60), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 14)
	f1Chk.ZIndex = 64
	local f1BtnA = Theme.makeButton(innerCard, "Arbitraire", UDim2.new(0.46, -16, 0, 34), UDim2.fromOffset(14, 94), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 12)
	f1BtnA.ZIndex = 64
	local f1BtnB = Theme.makeButton(innerCard, "Arbitraire", UDim2.new(0.46, -16, 0, 34), UDim2.new(0.50, 4, 0, 94), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 12)
	f1BtnB.ZIndex = 64

	Theme.makeLabel(innerCard, "Filtrage 2", UDim2.fromOffset(120, 26), UDim2.fromOffset(14, 140), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Left, true).ZIndex = 63
	local f2Chk = Theme.makeButton(innerCard, "", UDim2.fromOffset(28, 28), UDim2.new(1, -42, 0, 138), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 14)
	f2Chk.ZIndex = 64
	local f2BtnA = Theme.makeButton(innerCard, "Arbitraire", UDim2.new(0.46, -16, 0, 34), UDim2.fromOffset(14, 172), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 12)
	f2BtnA.ZIndex = 64
	local f2BtnB = Theme.makeButton(innerCard, "Arbitraire", UDim2.new(0.46, -16, 0, 34), UDim2.new(0.50, 4, 0, 172), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 12)
	f2BtnB.ZIndex = 64

	Theme.makeLabel(innerCard, "Lampes par tirage", UDim2.fromOffset(160, 34), UDim2.fromOffset(14, 222), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Left, true).ZIndex = 63
	local batchMinus = Theme.makeButton(innerCard, "-", UDim2.fromOffset(34, 34), UDim2.new(1, -138, 0, 222), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 16)
	batchMinus.ZIndex = 64
	local batchLbl = Theme.makeLabel(innerCard, "1", UDim2.fromOffset(48, 34), UDim2.new(1, -98, 0, 222), Theme.COL_INK_DARK, 16, Enum.TextXAlignment.Center, true)
	batchLbl.ZIndex = 63
	local batchPlus = Theme.makeButton(innerCard, "+", UDim2.fromOffset(34, 34), UDim2.new(1, -48, 0, 222), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 16)
	batchPlus.ZIndex = 64

	local pwrChk = Theme.makeButton(innerCard, "✓", UDim2.fromOffset(28, 28), UDim2.fromOffset(14, 272), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 14)
	pwrChk.ZIndex = 64
	Theme.makeLabel(innerCard, "Arrêter si Puissance supérieure (+PWR)", UDim2.new(1, -56, 0, 28), UDim2.fromOffset(50, 272), Theme.COL_INK_DARK, 12, Enum.TextXAlignment.Left, false).ZIndex = 63

	Theme.makeLabel(innerCard, "Auto-vendre les équipements qui ne répondent pas aux conditions", UDim2.new(1, -24, 0, 24), UDim2.new(0, 12, 1, -28), Theme.COL_RED_DARK, 10, Enum.TextXAlignment.Center, false).ZIndex = 63

	local saveOnlyBtn = Theme.makeButton(autoWin, "Sauver", UDim2.fromOffset(132, 46), UDim2.new(0.5, -184, 1, -82), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 14)
	saveOnlyBtn.ZIndex = 64
	local startAutoBtn = Theme.makeButton(autoWin, "Commencer", UDim2.fromOffset(216, 46), UDim2.new(0.5, -36, 1, -82), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 16)
	startAutoBtn.ZIndex = 64

	local function refreshAutoModalVisuals()
		local rIdx = math.clamp(localCfg.minRarityOrder, 1, #GameConfig.GEAR_RARITY_ORDER)
		local rInfo = GameConfig.RARITIES[GameConfig.GEAR_RARITY_ORDER[rIdx]]
		qualBtn.Text = `{rInfo.name} et sup.`
		qualBtn.TextColor3 = rInfo.color

		local function styleChk(btn: TextButton, enabled: boolean)
			btn.Text = if enabled then "✓" else ""
			local g = btn:FindFirstChildOfClass("UIGradient")
			if g then
				g.Color = if enabled then ColorSequence.new(Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK) else ColorSequence.new(Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT)
			end
		end
		styleChk(f1Chk, localCfg.filter1Enabled)
		styleChk(f2Chk, localCfg.filter2Enabled)
		styleChk(pwrChk, localCfg.stopOnPowerUp)

		f1BtnA.Text = getStatLabel(localCfg.filter1StatA)
		f1BtnB.Text = getStatLabel(localCfg.filter1StatB)
		f2BtnA.Text = getStatLabel(localCfg.filter2StatA)
		f2BtnB.Text = getStatLabel(localCfg.filter2StatB)
		batchLbl.Text = tostring(localCfg.batchCount)

		local isRunning = latestState ~= nil and latestState.profile.autoForgeEnabled
		startAutoBtn.Text = if isRunning then "Arrêter Auto" else "Commencer"
		local sg = startAutoBtn:FindFirstChildOfClass("UIGradient")
		if sg then
			sg.Color = if isRunning then ColorSequence.new(Theme.COL_RED_LIGHT, Theme.COL_RED_DARK) else ColorSequence.new(Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK)
		end
	end

	qualBtn.MouseButton1Click:Connect(function()
		localCfg.minRarityOrder = (localCfg.minRarityOrder % #GameConfig.GEAR_RARITY_ORDER) + 1
		refreshAutoModalVisuals()
	end)
	f1Chk.MouseButton1Click:Connect(function()
		localCfg.filter1Enabled = not localCfg.filter1Enabled
		refreshAutoModalVisuals()
	end)
	f2Chk.MouseButton1Click:Connect(function()
		localCfg.filter2Enabled = not localCfg.filter2Enabled
		refreshAutoModalVisuals()
	end)
	pwrChk.MouseButton1Click:Connect(function()
		localCfg.stopOnPowerUp = not localCfg.stopOnPowerUp
		refreshAutoModalVisuals()
	end)
	f1BtnA.MouseButton1Click:Connect(function()
		localCfg.filter1StatA = cycleStatKey(localCfg.filter1StatA)
		refreshAutoModalVisuals()
	end)
	f1BtnB.MouseButton1Click:Connect(function()
		localCfg.filter1StatB = cycleStatKey(localCfg.filter1StatB)
		refreshAutoModalVisuals()
	end)
	f2BtnA.MouseButton1Click:Connect(function()
		localCfg.filter2StatA = cycleStatKey(localCfg.filter2StatA)
		refreshAutoModalVisuals()
	end)
	f2BtnB.MouseButton1Click:Connect(function()
		localCfg.filter2StatB = cycleStatKey(localCfg.filter2StatB)
		refreshAutoModalVisuals()
	end)
	batchMinus.MouseButton1Click:Connect(function()
		localCfg.batchCount = math.max(1, localCfg.batchCount - 1)
		refreshAutoModalVisuals()
	end)
	batchPlus.MouseButton1Click:Connect(function()
		localCfg.batchCount = math.min(5, localCfg.batchCount + 1)
		refreshAutoModalVisuals()
	end)
	saveOnlyBtn.MouseButton1Click:Connect(function()
		sendAction("SetAutoForgeConfig", localCfg)
		autoBackdrop.Visible = false
	end)
	startAutoBtn.MouseButton1Click:Connect(function()
		sendAction("SetAutoForgeConfig", localCfg)
		sendAction("ToggleAutoForge")
		autoBackdrop.Visible = false
	end)

	ModalManager.register("LanternUpgrade", function()
		upBackdrop.Visible = false
	end)
	ModalManager.register("LanternAuto", function()
		autoBackdrop.Visible = false
	end)

	return {
		openUpgrade = function()
			ModalManager.openExclusive("LanternUpgrade")
			if latestState then
				refreshUpgradeModal(latestState)
			end
			upBackdrop.Visible = true
		end,
		openAuto = function()
			ModalManager.openExclusive("LanternAuto")
			if latestState and latestState.profile.autoForgeConfig then
				localCfg = table.clone(latestState.profile.autoForgeConfig)
			end
			refreshAutoModalVisuals()
			autoBackdrop.Visible = true
		end,
		update = function(state: Types.ClientStateSnapshot)
			latestState = state
			if upBackdrop.Visible then
				refreshUpgradeModal(state)
			end
			if autoBackdrop.Visible then
				refreshAutoModalVisuals()
			end
		end,
	}
end

return LanternModalsUI
