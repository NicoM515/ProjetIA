--!strict
-- Legend of Mushroom Voyage Lointain Event UI (IMG_4892)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local AssetIds = require(Shared:WaitForChild("AssetIds") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)
local VoyageConfig = require(Shared:WaitForChild("VoyageConfig") :: ModuleScript)
local AudioFeedback = require(script.Parent.AudioFeedback)
local ModalManager = require(script.Parent.ModalManager)
local Theme = require(script.Parent.Theme)

local VoyageUI = {}

export type Controller = {
	open: () -> (),
	close: () -> (),
	update: (state: Types.ClientStateSnapshot) -> (),
}

local function formatCountdown(sec: number): string
	local s = math.max(0, math.floor(sec))
	local d = math.floor(s / 86400)
	local h = math.floor((s % 86400) / 3600)
	local m = math.floor((s % 3600) / 60)
	local rem = s % 60
	return `{d} j {h} h {m} m {rem} s`
end

function VoyageUI.mount(
	parentGui: ScreenGui,
	sendAction: (action: string, arg1: any?, arg2: any?) -> ()
): Controller
	local latestState: Types.ClientStateSnapshot? = nil

	local backdrop: Frame
	backdrop = ModalManager.makeDismissBackdrop(parentGui, "VoyageBackdrop", 65, Color3.fromHex("#160E09"), 0.36, function()
		backdrop.Visible = false
		ModalManager.notifyClosed("VoyageUI")
	end)

	local win = Instance.new("Frame")
	win.Name = "VoyageWindow"
	win.AnchorPoint = Vector2.new(0.5, 0.5)
	win.Position = UDim2.fromScale(0.5, 0.5)
	win.Size = UDim2.fromScale(0.92, 0.85)
	win.Active = true
	win.ClipsDescendants = true
	win.ZIndex = 66
	win.Parent = backdrop
	Theme.styleWood(win, 14, Theme.COL_GOLD_MAIN)
	local winMax = Instance.new("UISizeConstraint")
	winMax.MaxSize = Vector2.new(540, 690)
	winMax.Parent = win

	-- Full-bleed Cozy Mushroom Village Map Background (IMG_4892)
	local mapBg = Instance.new("ImageLabel")
	mapBg.Size = UDim2.fromScale(1, 1)
	mapBg.BackgroundTransparency = 1
	mapBg.Image = AssetIds.VOYAGE.MapBg
	mapBg.ScaleType = Enum.ScaleType.Crop
	mapBg.ZIndex = 67
	mapBg.Parent = win

	-- Top Red/Wood Sculpted Banner: Voyage Lointain + (i)
	local hdrBanner = Instance.new("Frame")
	hdrBanner.AnchorPoint = Vector2.new(0.5, 0)
	hdrBanner.Position = UDim2.new(0.5, 0, 0, 12)
	hdrBanner.Size = UDim2.fromOffset(310, 44)
	hdrBanner.BackgroundColor3 = Color3.fromHex("#A53A26")
	hdrBanner.ZIndex = 70
	hdrBanner.Parent = win
	Theme.addCorner(hdrBanner, 12)
	Theme.addStroke(hdrBanner, Theme.COL_GOLD_LIGHT, 2.2)

	local hdrGrad = Instance.new("UIGradient")
	hdrGrad.Rotation = 90
	hdrGrad.Color = ColorSequence.new(Color3.fromHex("#C84E32"), Color3.fromHex("#822719"))
	hdrGrad.Parent = hdrBanner

	local hdrTitle = Theme.makeLabel(hdrBanner, "Voyage Lointain", UDim2.new(1, -54, 1, 0), UDim2.fromOffset(14, 0), Theme.COL_CREAM_TEXT, 19, Enum.TextXAlignment.Center, true)
	hdrTitle.Font = Theme.FONT_DISPLAY
	hdrTitle.ZIndex = 71
	Theme.addTextOutline(hdrTitle, Theme.COL_WOOD_DARK, 2)

	local infoBtn = Theme.makeButton(hdrBanner, "i", UDim2.fromOffset(28, 28), UDim2.new(1, -36, 0.5, -14), Theme.COL_PARCHMENT_TOP, Theme.COL_PARCHMENT_BOT, Theme.COL_WOOD_DARK, 14)
	infoBtn.Name = "VoyageInfoBtn"
	Theme.setDarkButtonText(infoBtn, true)
	infoBtn.ZIndex = 72
	Theme.addCorner(infoBtn, 99)

	-- Countdown Bar
	local cdPill = Instance.new("Frame")
	cdPill.AnchorPoint = Vector2.new(0.5, 0)
	cdPill.Position = UDim2.new(0.5, 0, 0, 62)
	cdPill.Size = UDim2.fromOffset(360, 24)
	cdPill.BackgroundColor3 = Color3.fromHex("#1F120C")
	cdPill.BackgroundTransparency = 0.25
	cdPill.ZIndex = 70
	cdPill.Parent = win
	Theme.addCorner(cdPill, 99)
	local cdLbl = Theme.makeLabel(cdPill, "⏳ Compte à rebours : 3 j 0 h 49 m", UDim2.fromScale(1, 1), UDim2.new(), Color3.fromHex("#A9F25E"), 12, Enum.TextXAlignment.Center, true)
	cdLbl.ZIndex = 71

	-- 5 Village Location Pins around the Sanctuary
	local PIN_COORDS = {
		{ x = 0.22, y = 0.30, label = "A" },
		{ x = 0.58, y = 0.22, label = "B" },
		{ x = 0.86, y = 0.48, label = "C" },
		{ x = 0.14, y = 0.52, label = "D" },
		{ x = 0.78, y = 0.67, label = "E" },
	}
	for _, pt in PIN_COORDS do
		local pin = Instance.new("Frame")
		pin.AnchorPoint = Vector2.new(0.5, 0.5)
		pin.Position = UDim2.fromScale(pt.x, pt.y)
		pin.Size = UDim2.fromOffset(36, 36)
		pin.BackgroundColor3 = Color3.fromHex("#7D4E2A")
		pin.ZIndex = 68
		pin.Parent = win
		Theme.addCorner(pin, 99)
		Theme.addStroke(pin, Theme.COL_GOLD_LIGHT, 1.8)
		local pImg = Instance.new("ImageLabel")
		pImg.AnchorPoint = Vector2.new(0.5, 0.5)
		pImg.Position = UDim2.fromScale(0.5, 0.5)
		pImg.Size = UDim2.fromScale(0.76, 0.76)
		pImg.BackgroundTransparency = 1
		pImg.Image = AssetIds.VOYAGE.CompassIcon
		pImg.ScaleType = Enum.ScaleType.Fit
		pImg.ZIndex = 69
		pImg.Parent = pin
	end

	-- Central Celestial Stag Bubble Showcase (IMG_4892)
	local bubble = Instance.new("Frame")
	bubble.AnchorPoint = Vector2.new(0.5, 0.5)
	bubble.Position = UDim2.fromScale(0.5, 0.42)
	bubble.Size = UDim2.fromOffset(172, 172)
	bubble.BackgroundColor3 = Color3.fromHex("#FDE68A")
	bubble.BackgroundTransparency = 0.65
	bubble.ZIndex = 69
	bubble.Parent = win
	Theme.addCorner(bubble, 99)
	Theme.addStroke(bubble, Color3.fromHex("#FB923C"), 3)

	local stagImg = Instance.new("ImageLabel")
	stagImg.AnchorPoint = Vector2.new(0.5, 0.5)
	stagImg.Position = UDim2.fromScale(0.5, 0.5)
	stagImg.Size = UDim2.fromScale(0.86, 0.86)
	stagImg.BackgroundTransparency = 1
	stagImg.Image = AssetIds.VOYAGE.StagMount
	stagImg.ScaleType = Enum.ScaleType.Fit
	stagImg.ZIndex = 70
	stagImg.Parent = bubble

	-- Translucent Red Notice Banner under Stag
	local noticeBar = Instance.new("Frame")
	noticeBar.AnchorPoint = Vector2.new(0.5, 0)
	noticeBar.Position = UDim2.fromScale(0.5, 0.55)
	noticeBar.Size = UDim2.new(0.82, 0, 0, 42)
	noticeBar.BackgroundColor3 = Color3.fromHex("#B91C1C")
	noticeBar.BackgroundTransparency = 0.25
	noticeBar.ZIndex = 71
	noticeBar.Parent = win
	Theme.addCorner(noticeBar, 10)
	Theme.addStroke(noticeBar, Color3.fromHex("#FCA5A5"), 1.4)
	Theme.makeLabel(noticeBar, "Le résultat sera annoncé lundi à 20 h 00.", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 13, Enum.TextXAlignment.Center, true).ZIndex = 72

	local descLbl = Theme.makeLabel(win, "Investissez des Coordonnées pour obtenir des récompenses aléatoires !", UDim2.new(0.9, 0, 0, 34), UDim2.fromScale(0.05, 0.635), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Center, true)
	descLbl.ZIndex = 71
	Theme.addTextOutline(descLbl, Theme.COL_WOOD_DARK, 1.8)

	-- Silver Glossy Invest Button (IMG_4892)
	local investBtn = Theme.makeButton(win, "Investir", UDim2.fromOffset(178, 46), UDim2.new(0.5, -89, 0.71, 0), Color3.fromHex("#F1F5F9"), Color3.fromHex("#94A3B8"), Theme.COL_WOOD_DARK, 17)
	investBtn.Name = "VoyageInvestBtn"
	investBtn.TextColor3 = Theme.COL_INK_DARK
	investBtn.ZIndex = 72
	Theme.addCorner(investBtn, 99)
	investBtn.MouseButton1Click:Connect(function()
		sendAction("VoyageInvest")
	end)

	local compassBadge = Instance.new("ImageLabel")
	compassBadge.AnchorPoint = Vector2.new(0, 0.5)
	compassBadge.Position = UDim2.new(0, 12, 0.5, 0)
	compassBadge.Size = UDim2.fromOffset(26, 26)
	compassBadge.BackgroundTransparency = 1
	compassBadge.Image = AssetIds.VOYAGE.CompassIcon
	compassBadge.ScaleType = Enum.ScaleType.Fit
	compassBadge.ZIndex = 73
	compassBadge.Parent = investBtn

	local countPill = Instance.new("Frame")
	countPill.AnchorPoint = Vector2.new(0.5, 0)
	countPill.Position = UDim2.fromScale(0.5, 0.79)
	countPill.Size = UDim2.fromOffset(250, 26)
	countPill.BackgroundColor3 = Color3.fromHex("#1F120C")
	countPill.BackgroundTransparency = 0.22
	countPill.ZIndex = 71
	countPill.Parent = win
	Theme.addCorner(countPill, 99)
	local countLbl = Theme.makeLabel(countPill, "Possession : 3   Investi : 0", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_GOLD_LIGHT, 13, Enum.TextXAlignment.Center, true)
	countLbl.ZIndex = 72

	local lastRollLbl = Theme.makeLabel(win, "", UDim2.new(0.88, 0, 0, 20), UDim2.fromScale(0.06, 0.84), Color3.fromHex("#A9F25E"), 12, Enum.TextXAlignment.Center, true)
	lastRollLbl.ZIndex = 71
	Theme.addTextOutline(lastRollLbl, Theme.COL_WOOD_DARK, 1.5)

	-- Bottom Event Action Bar (Don du Grand Voyage | Récompense | Aperçu ultime | Retour)
	local dock = Instance.new("Frame")
	dock.Position = UDim2.new(0, 8, 1, -70)
	dock.Size = UDim2.new(1, -16, 0, 62)
	dock.BackgroundTransparency = 1
	dock.ZIndex = 72
	dock.Parent = win

	local dailyBtn = Theme.makeButton(dock, "Don du Voyage\n(+2 Coords)", UDim2.fromOffset(110, 52), UDim2.fromOffset(0, 4), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 11)
	dailyBtn.Name = "VoyageDailyBtn"
	dailyBtn.ZIndex = 73
	dailyBtn.MouseButton1Click:Connect(function()
		sendAction("VoyageClaimDaily")
	end)
	local dailyDot = Instance.new("Frame")
	dailyDot.Position = UDim2.new(1, -10, 0, -2)
	dailyDot.Size = UDim2.fromOffset(12, 12)
	dailyDot.BackgroundColor3 = Theme.COL_RED_LIGHT
	dailyDot.ZIndex = 74
	dailyDot.Parent = dailyBtn
	Theme.addCorner(dailyDot, 99)
	Theme.addStroke(dailyDot, Theme.COL_CREAM_TEXT, 1.4)

	local milestonesBtn = Theme.makeButton(dock, "Récompenses\n(Paliers)", UDim2.fromOffset(110, 52), UDim2.fromOffset(118, 4), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 11)
	milestonesBtn.Name = "VoyageMilestonesBtn"
	milestonesBtn.ZIndex = 73

	local previewBtn = Theme.makeButton(dock, "Aperçu ultime\n(Cerf Céleste)", UDim2.fromOffset(114, 52), UDim2.fromOffset(236, 4), Theme.COL_PURPLE_LIGHT, Theme.COL_PURPLE_DARK, Theme.COL_WOOD_DARK, 11)
	previewBtn.Name = "VoyagePreviewBtn"
	previewBtn.ZIndex = 73

	local closeBtn = Theme.makeButton(dock, "↩", UDim2.fromOffset(56, 52), UDim2.new(1, -58, 0, 4), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 20)
	closeBtn.Name = "CloseVoyageBtn"
	closeBtn.ZIndex = 73

	-- =========================================================================
	-- OVERLAYS: MILESTONES / PREVIEW / INFO
	-- =========================================================================
	local function makeOverlay(name: string, titleText: string): (Frame, Frame)
		local ov = Instance.new("Frame")
		ov.Name = name
		ov.AnchorPoint = Vector2.new(0.5, 0.5)
		ov.Position = UDim2.fromScale(0.5, 0.5)
		ov.Size = UDim2.fromScale(0.90, 0.62)
		ov.Visible = false
		ov.ZIndex = 80
		ov.Parent = win
		Theme.styleParchment(ov, 14, Theme.COL_WOOD_DARK)
		Theme.makeRibbonHeader(ov, titleText, 83)
		local xBtn = Theme.makeButton(ov, "X", UDim2.fromOffset(34, 34), UDim2.new(1, -24, 0, -10), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 15)
		xBtn.ZIndex = 84
		Theme.addCorner(xBtn, 99)
		xBtn.MouseButton1Click:Connect(function()
			ov.Visible = false
		end)
		local inner = Instance.new("Frame")
		inner.Position = UDim2.fromOffset(12, 34)
		inner.Size = UDim2.new(1, -24, 1, -46)
		inner.BackgroundTransparency = 1
		inner.ZIndex = 81
		inner.Parent = ov
		return ov, inner
	end

	local msOverlay, msBody = makeOverlay("VoyageMilestonesOverlay", "Paliers d'Investissement")
	local msLayout = Instance.new("UIListLayout")
	msLayout.Padding = UDim.new(0, 8)
	msLayout.Parent = msBody

	type MsRow = { lbl: TextLabel, btn: TextButton }
	local msRows: { MsRow } = {}
	for _, m in VoyageConfig.MILESTONES do
		local idx = m.index
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 58)
		row.ZIndex = 82
		row.Parent = msBody
		Theme.styleDarkCard(row, 10, Theme.COL_GOLD_MAIN)
		local lbl = Theme.makeLabel(row, `Investir {m.count}x -> {m.label}`, UDim2.new(1, -124, 1, 0), UDim2.fromOffset(12, 0), Theme.COL_CREAM_TEXT, 13, Enum.TextXAlignment.Left, true)
		lbl.ZIndex = 83
		local btn = Theme.makeButton(row, "Réclamer", UDim2.fromOffset(104, 36), UDim2.new(1, -112, 0.5, -18), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 12)
		btn.ZIndex = 84
		btn.MouseButton1Click:Connect(function()
			sendAction("VoyageClaimMilestone", idx)
		end)
		table.insert(msRows, { lbl = lbl, btn = btn })
	end

	local prevOverlay, prevBody = makeOverlay("VoyagePreviewOverlay", "Cerf Céleste Ultime")
	local prevImg = Instance.new("ImageLabel")
	prevImg.AnchorPoint = Vector2.new(0.5, 0)
	prevImg.Position = UDim2.new(0.5, 0, 0, 8)
	prevImg.Size = UDim2.fromOffset(150, 150)
	prevImg.BackgroundTransparency = 1
	prevImg.Image = AssetIds.VOYAGE.StagMount
	prevImg.ScaleType = Enum.ScaleType.Fit
	prevImg.ZIndex = 82
	prevImg.Parent = prevBody
	Theme.makeLabel(prevBody, "Récompense Ultime (Palier 10 investissements) :\n• Débloque la Monture Céleste (+25% ATQ, +20% PV)\n• +500 Diamants & +20 Charges de Lanterne !", UDim2.new(1, -12, 0, 80), UDim2.fromOffset(6, 168), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Center, false).ZIndex = 82

	local infoOverlay, infoBody = makeOverlay("VoyageInfoOverlay", "Règles du Voyage")
	local infoTxt = "1. Récupérez +2 Coordonnées gratuites par jour via Don du Voyage.\n\n2. Chaque Investissement donne un lot aléatoire (💎, Lampes, Fruits, Éclats, Tickets).\n\n3. Atteignez 10 investissements pour débloquer le Cerf Céleste !"
	Theme.makeLabel(infoBody, infoTxt, UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Left, false).ZIndex = 82

	local function closeOverlays()
		msOverlay.Visible = false
		prevOverlay.Visible = false
		infoOverlay.Visible = false
	end

	milestonesBtn.MouseButton1Click:Connect(function()
		local was = msOverlay.Visible
		closeOverlays()
		msOverlay.Visible = not was
	end)
	previewBtn.MouseButton1Click:Connect(function()
		local was = prevOverlay.Visible
		closeOverlays()
		prevOverlay.Visible = not was
	end)
	infoBtn.MouseButton1Click:Connect(function()
		local was = infoOverlay.Visible
		closeOverlays()
		infoOverlay.Visible = not was
	end)
	closeBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		closeOverlays()
		backdrop.Visible = false
		ModalManager.notifyClosed("VoyageUI")
	end)

	local function refresh(state: Types.ClientStateSnapshot)
		local v = state.profile.voyage
		if not v then
			return
		end
		cdLbl.Text = `⏳ Compte à rebours : {formatCountdown(VoyageConfig.getSecondsUntilMonday20h())}`
		countLbl.Text = `Possession : {v.coords}   Investi : {v.invested}`
		if v.lastReward and v.lastReward ~= "" then
			lastRollLbl.Text = `Dernier tirage : {v.lastReward}`
		else
			lastRollLbl.Text = ""
		end
		local today = VoyageConfig.getUtcDayKey()
		dailyDot.Visible = v.lastDailyDay ~= today
		for i, m in VoyageConfig.MILESTONES do
			local row = msRows[i]
			if row then
				local claimed = v.claimedMilestones[tostring(m.index)] == true
				local ready = v.invested >= m.count
				if claimed then
					row.btn.Text = "Reçu ✓"
				elseif ready then
					row.btn.Text = "Réclamer !"
				else
					row.btn.Text = `{v.invested}/{m.count}`
				end
			end
		end
	end

	ModalManager.register("VoyageUI", function()
		closeOverlays()
		backdrop.Visible = false
	end)

	return {
		open = function()
			ModalManager.openExclusive("VoyageUI")
			closeOverlays()
			backdrop.Visible = true
			if latestState then
				refresh(latestState)
			end
		end,
		close = function()
			closeOverlays()
			backdrop.Visible = false
			ModalManager.notifyClosed("VoyageUI")
		end,
		update = function(state: Types.ClientStateSnapshot)
			latestState = state
			if backdrop.Visible then
				refresh(state)
			end
		end,
	}
end

return VoyageUI
