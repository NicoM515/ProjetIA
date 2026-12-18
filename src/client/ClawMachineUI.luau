--!strict
-- Chantier J: Animated Mushroom Claw Machine Gacha UI (IMG_4940)
-- Hand-painted cabinet, animated pincer claw & floating rarity capsules, mixed Ticket+Gem pulls & 3x/day free summon

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local AssetIds = require(Shared:WaitForChild("AssetIds") :: ModuleScript)
local GameConfig = require(Shared:WaitForChild("GameConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)

local AudioFeedback = require(script.Parent.AudioFeedback)
local ModalManager = require(script.Parent.ModalManager)
local Theme = require(script.Parent.Theme)

local ClawMachineUI = {}

export type ClawMode = "Skill" | "Pet"

export type Controller = {
	open: (initialMode: ClawMode?) -> (),
	close: () -> (),
	update: (state: Types.ClientStateSnapshot) -> (),
}

function ClawMachineUI.mount(
	parentGui: ScreenGui,
	sendAction: (action: string, arg1: any?, arg2: any?) -> (),
	onOpenRates: (kind: "Pet" | "Skill") -> ()
): Controller
	local currentMode: ClawMode = "Skill"
	local selectedBanner: Types.AnimeId = "JJK"
	local latestState: Types.ClientStateSnapshot? = nil
	local busyPulling = false
	local awaitingReveal = false
	local lastSeenSignature = ""

	local backdrop: Frame
	backdrop = ModalManager.makeDismissBackdrop(parentGui, "ClawMachineBackdrop", 50, Color3.fromHex("#120A07"), 0.25, function()
		backdrop.Visible = false
		ModalManager.notifyClosed("ClawMachineUI")
	end)

	local win = Instance.new("Frame")
	win.Name = "ClawMachineWindow"
	win.AnchorPoint = Vector2.new(0.5, 0.5)
	win.Position = UDim2.fromScale(0.5, 0.5)
	win.Size = UDim2.fromOffset(486, 650)
	win.Active = true
	win.BackgroundColor3 = Color3.fromHex("#3B1C20")
	win.ZIndex = 51
	win.Parent = backdrop
	Theme.addCorner(win, 20)
	Theme.addStroke(win, Theme.COL_GOLD_MAIN, 3)

	local cabBg = Instance.new("ImageLabel")
	cabBg.Name = "CabinetBg"
	cabBg.Size = UDim2.fromScale(1, 1)
	cabBg.BackgroundTransparency = 1
	cabBg.Image = AssetIds.CLAW_MACHINE.CabinetBg
	cabBg.ScaleType = Enum.ScaleType.Stretch
	cabBg.ZIndex = 51
	cabBg.Parent = win
	Theme.addCorner(cabBg, 18)

	-- Top Currency Strip (Gems, Skill Tickets, Pet Tickets)
	local topCurrRow = Instance.new("Frame")
	topCurrRow.Position = UDim2.fromOffset(14, 10)
	topCurrRow.Size = UDim2.new(1, -28, 0, 28)
	topCurrRow.BackgroundTransparency = 1
	topCurrRow.ZIndex = 53
	topCurrRow.Parent = win

	local function makeCurrChip(xScale: number, widthScale: number, iconId: string): TextLabel
		local f = Instance.new("Frame")
		f.Position = UDim2.fromScale(xScale, 0)
		f.Size = UDim2.fromScale(widthScale, 1)
		f.BackgroundColor3 = Theme.COL_WOOD_DARK
		f.BackgroundTransparency = 0.14
		f.ZIndex = 53
		f.Parent = topCurrRow
		Theme.addCorner(f, 99)
		Theme.addStroke(f, Theme.COL_GOLD_DARK, 1.5)

		local ic = Instance.new("ImageLabel")
		ic.Position = UDim2.fromOffset(6, 3)
		ic.Size = UDim2.fromOffset(22, 22)
		ic.BackgroundTransparency = 1
		ic.Image = iconId
		ic.ScaleType = Enum.ScaleType.Fit
		ic.ZIndex = 54
		ic.Parent = f

		local lbl = Theme.makeLabel(f, "0", UDim2.new(1, -34, 1, 0), UDim2.fromOffset(30, 0), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Center, true)
		lbl.ZIndex = 54
		return lbl
	end

	local gemsChipLbl = makeCurrChip(0.01, 0.31, AssetIds.UI_ICONS.Diamond)
	local skillChipLbl = makeCurrChip(0.345, 0.31, AssetIds.UI_ICONS.SkillTicket)
	local petChipLbl = makeCurrChip(0.68, 0.31, AssetIds.UI_ICONS.PetTicket)

	-- Mushroom Cap Dual Mode Tabs ("Compétence" | "Acolyte")
	local tabHolder = Instance.new("Frame")
	tabHolder.AnchorPoint = Vector2.new(0.5, 0)
	tabHolder.Position = UDim2.fromScale(0.5, 0.115)
	tabHolder.Size = UDim2.fromOffset(296, 42)
	tabHolder.BackgroundColor3 = Color3.fromHex("#C85A17")
	tabHolder.ZIndex = 53
	tabHolder.Parent = win
	Theme.addCorner(tabHolder, 12)
	Theme.addStroke(tabHolder, Theme.COL_WOOD_DARK, 2.5)

	local skillTabBtn = Instance.new("TextButton")
	skillTabBtn.Name = "ClawSkillTabBtn"
	skillTabBtn.Position = UDim2.fromOffset(4, 4)
	skillTabBtn.Size = UDim2.new(0.5, -6, 1, -8)
	skillTabBtn.Text = "Compétence"
	skillTabBtn.Font = Theme.FONT_DISPLAY
	skillTabBtn.TextSize = 15
	skillTabBtn.ZIndex = 54
	skillTabBtn.Parent = tabHolder
	Theme.addCorner(skillTabBtn, 9)

	local petTabBtn = Instance.new("TextButton")
	petTabBtn.Name = "ClawPetTabBtn"
	petTabBtn.Position = UDim2.new(0.5, 2, 0, 4)
	petTabBtn.Size = UDim2.new(0.5, -6, 1, -8)
	petTabBtn.Text = "Acolyte"
	petTabBtn.Font = Theme.FONT_DISPLAY
	petTabBtn.TextSize = 15
	petTabBtn.ZIndex = 54
	petTabBtn.Parent = tabHolder
	Theme.addCorner(petTabBtn, 9)

	-- Compact Universe Filter Row when Acolyte mode is active
	local banBar = Instance.new("Frame")
	banBar.AnchorPoint = Vector2.new(0.5, 0)
	banBar.Position = UDim2.fromScale(0.5, 0.184)
	banBar.Size = UDim2.fromOffset(370, 26)
	banBar.BackgroundTransparency = 1
	banBar.Visible = false
	banBar.ZIndex = 54
	banBar.Parent = win

	local banLayout = Instance.new("UIListLayout")
	banLayout.FillDirection = Enum.FillDirection.Horizontal
	banLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	banLayout.Padding = UDim.new(0, 4)
	banLayout.Parent = banBar

	local banBtns: { [Types.AnimeId]: TextButton } = {}
	local BAN_SHORT: { [Types.AnimeId]: string } = {
		JJK = "JJK",
		DBZ = "DBZ",
		Naruto = "Naruto",
		OnePiece = "One Piece",
		DemonSlayer = "Slayer",
		SoloLeveling = "Solo",
	}

	local function refreshBannerButtons()
		for id, b in pairs(banBtns) do
			local active = (id == selectedBanner)
			b.BackgroundColor3 = if active then Theme.COL_GOLD_MAIN else Theme.COL_WOOD_BOT
			b.TextColor3 = if active then Theme.COL_WOOD_DARK else Theme.COL_CREAM_TEXT
		end
	end

	for _, bId in GameConfig.ANIME_ORDER do
		local bb = Instance.new("TextButton")
		bb.Size = UDim2.fromOffset(58, 24)
		bb.Text = BAN_SHORT[bId] or bId
		bb.Font = Theme.FONT_DISPLAY
		bb.TextSize = 10
		bb.ZIndex = 55
		bb.Parent = banBar
		Theme.addCorner(bb, 6)
		Theme.addStroke(bb, Theme.COL_WOOD_DARK, 1.5)
		bb.MouseButton1Click:Connect(function()
			AudioFeedback.play("Click")
			selectedBanner = bId
			refreshBannerButtons()
		end)
		banBtns[bId] = bb
	end
	refreshBannerButtons()

	-- Glass Showcase Window (Capsules + Animated Claw Arm)
	local showcase = Instance.new("Frame")
	showcase.Name = "GlassShowcase"
	showcase.Position = UDim2.fromScale(0.115, 0.228)
	showcase.Size = UDim2.fromScale(0.77, 0.355)
	showcase.BackgroundTransparency = 1
	showcase.ClipsDescendants = true
	showcase.ZIndex = 52
	showcase.Parent = win

	local CAPSULE_IDS = {
		AssetIds.CLAW_MACHINE.CapsuleBlue,
		AssetIds.CLAW_MACHINE.CapsulePurple,
		AssetIds.CLAW_MACHINE.CapsuleGold,
	}

	type CapsuleSpec = {
		x: number,
		y: number,
		sz: number,
		kindIdx: number,
		rot: number,
	}

	local CAPSULE_LAYOUT: { CapsuleSpec } = {
		{ x = 0.22, y = 0.34, sz = 44, kindIdx = 2, rot = -8 },
		{ x = 0.50, y = 0.33, sz = 46, kindIdx = 3, rot = 4 },
		{ x = 0.78, y = 0.34, sz = 44, kindIdx = 1, rot = 9 },
		{ x = 0.17, y = 0.78, sz = 58, kindIdx = 1, rot = -12 },
		{ x = 0.34, y = 0.84, sz = 64, kindIdx = 2, rot = 6 },
		{ x = 0.52, y = 0.77, sz = 66, kindIdx = 3, rot = -5 },
		{ x = 0.69, y = 0.84, sz = 62, kindIdx = 1, rot = 11 },
		{ x = 0.84, y = 0.79, sz = 56, kindIdx = 2, rot = -7 },
	}

	local capsuleImgs: { ImageLabel } = {}
	for idx, spec in ipairs(CAPSULE_LAYOUT) do
		local cImg = Instance.new("ImageLabel")
		cImg.Name = `ShowcaseCapsule_{idx}`
		cImg.AnchorPoint = Vector2.new(0.5, 0.5)
		cImg.Position = UDim2.fromScale(spec.x, spec.y)
		cImg.Size = UDim2.fromOffset(spec.sz, spec.sz)
		cImg.Rotation = spec.rot
		cImg.BackgroundTransparency = 1
		cImg.Image = CAPSULE_IDS[spec.kindIdx]
		cImg.ScaleType = Enum.ScaleType.Fit
		cImg.ZIndex = 53
		cImg.Parent = showcase
		table.insert(capsuleImgs, cImg)
	end

	-- Hanging Mechanical Claw Arm
	local clawArm = Instance.new("ImageLabel")
	clawArm.Name = "ClawArm"
	clawArm.AnchorPoint = Vector2.new(0.5, 0)
	clawArm.Position = UDim2.fromScale(0.28, -0.02)
	clawArm.Size = UDim2.fromOffset(96, 118)
	clawArm.BackgroundTransparency = 1
	clawArm.Image = AssetIds.CLAW_MACHINE.ClawArm
	clawArm.ScaleType = Enum.ScaleType.Fit
	clawArm.ZIndex = 55
	clawArm.Parent = showcase

	-- Grabbed Capsule held inside Claw during lift
	local grabbedCap = Instance.new("ImageLabel")
	grabbedCap.AnchorPoint = Vector2.new(0.5, 0.5)
	grabbedCap.Position = UDim2.fromScale(0.5, 0.76)
	grabbedCap.Size = UDim2.fromOffset(52, 52)
	grabbedCap.BackgroundTransparency = 1
	grabbedCap.Image = AssetIds.CLAW_MACHINE.CapsuleGold
	grabbedCap.ScaleType = Enum.ScaleType.Fit
	grabbedCap.Visible = false
	grabbedCap.ZIndex = 54
	grabbedCap.Parent = clawArm

	-- Showcase Flash Burst
	local flashOverlay = Instance.new("Frame")
	flashOverlay.Size = UDim2.fromScale(1, 1)
	flashOverlay.BackgroundColor3 = Theme.COL_GOLD_LIGHT
	flashOverlay.BackgroundTransparency = 1
	flashOverlay.ZIndex = 56
	flashOverlay.Parent = showcase

	-- Banner Level Strip + Info Button (IMG_4940 center purple/gold pill)
	local lvStrip = Instance.new("Frame")
	lvStrip.AnchorPoint = Vector2.new(0.5, 0)
	lvStrip.Position = UDim2.fromScale(0.5, 0.592)
	lvStrip.Size = UDim2.fromOffset(338, 34)
	lvStrip.BackgroundColor3 = Color3.fromHex("#5A426E")
	lvStrip.ZIndex = 53
	lvStrip.Parent = win
	Theme.addCorner(lvStrip, 99)
	Theme.addStroke(lvStrip, Theme.COL_WOOD_DARK, 2)

	local bannerLvLbl = Theme.makeLabel(lvStrip, "Lv.1", UDim2.fromOffset(66, 30), UDim2.fromOffset(6, 2), Theme.COL_CREAM_TEXT, 15, Enum.TextXAlignment.Center, true)
	bannerLvLbl.ZIndex = 54
	Theme.addTextOutline(bannerLvLbl, Theme.COL_WOOD_DARK, 1.5)

	local xpBg = Instance.new("Frame")
	xpBg.Position = UDim2.fromOffset(74, 7)
	xpBg.Size = UDim2.new(1, -118, 0, 20)
	xpBg.BackgroundColor3 = Color3.fromHex("#2B2135")
	xpBg.BorderSizePixel = 0
	xpBg.ZIndex = 54
	xpBg.Parent = lvStrip
	Theme.addCorner(xpBg, 99)
	Theme.addStroke(xpBg, Theme.COL_WOOD_DARK, 1.5)

	local xpFill = Instance.new("Frame")
	xpFill.Size = UDim2.fromScale(0, 1)
	xpFill.BackgroundColor3 = Theme.COL_GREEN_LIGHT
	xpFill.BorderSizePixel = 0
	xpFill.ZIndex = 55
	xpFill.Parent = xpBg
	Theme.addCorner(xpFill, 99)

	local xpTextLbl = Theme.makeLabel(xpBg, "0/60", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 12, Enum.TextXAlignment.Center, true)
	xpTextLbl.ZIndex = 56
	Theme.addTextOutline(xpTextLbl, Theme.COL_WOOD_DARK, 1.5)

	local ratesInfoBtn = Instance.new("TextButton")
	ratesInfoBtn.Name = "ClawRatesInfoBtn"
	ratesInfoBtn.Position = UDim2.new(1, -34, 0.5, -14)
	ratesInfoBtn.Size = UDim2.fromOffset(28, 28)
	ratesInfoBtn.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
	ratesInfoBtn.Text = "i"
	ratesInfoBtn.TextColor3 = Theme.COL_WOOD_DARK
	ratesInfoBtn.Font = Theme.FONT_DISPLAY
	ratesInfoBtn.TextSize = 15
	ratesInfoBtn.ZIndex = 55
	ratesInfoBtn.Parent = lvStrip
	Theme.addCorner(ratesInfoBtn, 99)
	Theme.addStroke(ratesInfoBtn, Theme.COL_WOOD_DARK, 2)
	ratesInfoBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		onOpenRates(currentMode)
	end)

	-- 3 Gold Arcade Pull Buttons matching IMG_4940
	local function makePullBtn(name: string, pos: UDim2, size: UDim2, titleTxt: string): (TextButton, ImageLabel, TextLabel)
		local btn = Instance.new("TextButton")
		btn.Name = name
		btn.Position = pos
		btn.Size = size
		btn.BackgroundColor3 = Theme.COL_GOLD_MAIN
		btn.Text = ""
		btn.ZIndex = 54
		btn.Parent = win
		Theme.addCorner(btn, 12)
		Theme.addStroke(btn, Theme.COL_WOOD_DARK, 2.5)

		local grad = Instance.new("UIGradient")
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Theme.COL_GOLD_LIGHT),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#E08B1F")),
		})
		grad.Rotation = 90
		grad.Parent = btn

		local tLbl = Theme.makeLabel(btn, titleTxt, UDim2.new(1, -8, 0, 22), UDim2.fromOffset(4, 4), Theme.COL_CREAM_TEXT, 15, Enum.TextXAlignment.Center, true)
		tLbl.ZIndex = 55
		Theme.addTextOutline(tLbl, Theme.COL_WOOD_DARK, 1.5)

		local subRow = Instance.new("Frame")
		subRow.AnchorPoint = Vector2.new(0.5, 0)
		subRow.Position = UDim2.new(0.5, 0, 0, 28)
		subRow.Size = UDim2.new(1, -16, 0, 24)
		subRow.BackgroundTransparency = 1
		subRow.ZIndex = 55
		subRow.Parent = btn

		local costIcon = Instance.new("ImageLabel")
		costIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		costIcon.Position = UDim2.fromScale(0.28, 0.5)
		costIcon.Size = UDim2.fromOffset(22, 22)
		costIcon.BackgroundTransparency = 1
		costIcon.Image = AssetIds.UI_ICONS.SkillTicket
		costIcon.ScaleType = Enum.ScaleType.Fit
		costIcon.ZIndex = 56
		costIcon.Parent = subRow

		local costLbl = Theme.makeLabel(subRow, "15", UDim2.fromScale(0.68, 1), UDim2.fromScale(0.32, 0), Theme.COL_CREAM_TEXT, 14, Enum.TextXAlignment.Left, true)
		costLbl.ZIndex = 56
		Theme.addTextOutline(costLbl, Theme.COL_WOOD_DARK, 1.5)

		return btn, costIcon, costLbl
	end

	local freePullBtn, freeCostIcon, freeCostLbl = makePullBtn("FreePullBtn", UDim2.fromOffset(38, 444), UDim2.fromOffset(198, 56), "Invoquer 15 fois")
	local pull15Btn, p15Icon, p15Lbl = makePullBtn("Pull15Btn", UDim2.fromOffset(250, 444), UDim2.fromOffset(198, 56), "Invoquer 15 fois")
	local pull35Btn, p35Icon, p35Lbl = makePullBtn("Pull35Btn", UDim2.fromOffset(124, 514), UDim2.fromOffset(238, 56), "Invoquer 35 fois")

	freeCostIcon.Image = AssetIds.DAILY_GIFT_ICON

	-- Bottom circular red Close button
	local closeBtn = Theme.makeButton(win, "X", UDim2.fromOffset(44, 44), UDim2.new(0.5, -22, 1, -34), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 18)
	closeBtn.Name = "CloseClawBtn"
	closeBtn.ZIndex = 57
	Theme.addCorner(closeBtn, 99)
	closeBtn.MouseButton1Click:Connect(function()
		backdrop.Visible = false
		ModalManager.notifyClosed("ClawMachineUI")
	end)

	-- Parchment Reveal Popup inside Claw Machine Backdrop (ZIndex 58-59, below BannerRatesOverlay 75)
	local revealBox = Instance.new("Frame")
	revealBox.Name = "ClawRevealBox"
	revealBox.AnchorPoint = Vector2.new(0.5, 0.5)
	revealBox.Position = UDim2.fromScale(0.5, 0.49)
	revealBox.Size = UDim2.fromOffset(456, 372)
	revealBox.Visible = false
	revealBox.ZIndex = 58
	revealBox.Parent = backdrop
	Theme.styleParchment(revealBox, 16, Theme.COL_GOLD_MAIN)

	local revealTitle = Theme.makeLabel(revealBox, "CAPSULES OUVERTES !", UDim2.new(1, -24, 0, 30), UDim2.fromOffset(12, 10), Theme.COL_INK_DARK, 18, Enum.TextXAlignment.Center, true)
	revealTitle.ZIndex = 59

	local revealGrid = Instance.new("Frame")
	revealGrid.Position = UDim2.fromOffset(14, 46)
	revealGrid.Size = UDim2.new(1, -28, 1, -108)
	revealGrid.BackgroundTransparency = 1
	revealGrid.ZIndex = 59
	revealGrid.Parent = revealBox

	local rgLayout = Instance.new("UIGridLayout")
	rgLayout.CellSize = UDim2.fromOffset(101, 122)
	rgLayout.CellPadding = UDim2.fromOffset(6, 8)
	rgLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	rgLayout.Parent = revealGrid

	local revealOkBtn = Theme.makeButton(revealBox, "Continuer", UDim2.fromOffset(180, 40), UDim2.new(0.5, -90, 1, -50), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 15)
	revealOkBtn.Name = "ClawRevealOkBtn"
	revealOkBtn.ZIndex = 59
	revealOkBtn.MouseButton1Click:Connect(function()
		revealBox.Visible = false
	end)

	-- Idle Sway Loop for Claw Arm
	local swayPhase = 0
	task.spawn(function()
		while true do
			task.wait(0.85)
			if backdrop.Visible and not busyPulling then
				swayPhase = 1 - swayPhase
				local targetX = if swayPhase == 0 then 0.25 else 0.74
				TweenService:Create(clawArm, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					Position = UDim2.fromScale(targetX, -0.02),
				}):Play()
			end
		end
	end)

	local function buildPullSignature(pulls: { Types.GachaPullResult }): string
		local parts = table.create(math.min(6, #pulls) + 1)
		table.insert(parts, tostring(#pulls))
		for i = 1, math.min(6, #pulls) do
			table.insert(parts, `{pulls[i].kind}:{pulls[i].id}`)
		end
		return table.concat(parts, "|")
	end

	local function showReveal(pulls: { Types.GachaPullResult })
		for _, c in revealGrid:GetChildren() do
			if not c:IsA("UIGridLayout") then
				c:Destroy()
			end
		end

		type Agg = {
			kind: string,
			id: string,
			name: string,
			rarity: Types.RarityId,
			colorHex: string,
			count: number,
			anyNew: boolean,
		}
		local map: { [string]: Agg } = {}
		local list: { Agg } = {}
		for _, pull in pulls do
			local k = `{pull.kind}:{pull.id}`
			local entry = map[k]
			if entry then
				entry.count += 1
				if pull.isNew then
					entry.anyNew = true
				end
			else
				entry = {
					kind = pull.kind,
					id = pull.id,
					name = pull.name,
					rarity = pull.rarity,
					colorHex = pull.colorHex,
					count = 1,
					anyNew = pull.isNew,
				}
				map[k] = entry
				table.insert(list, entry)
			end
		end
		table.sort(list, function(a, b)
			return GameConfig.RARITIES[a.rarity].order > GameConfig.RARITIES[b.rarity].order
		end)

		local topN = math.min(8, #list)
		for i = 1, topN do
			local g = list[i]
			local rInfo = GameConfig.RARITIES[g.rarity]
			local tile = Instance.new("Frame")
			tile.BackgroundColor3 = Color3.fromHex("#2B1A12")
			tile.ZIndex = 59
			tile.Parent = revealGrid
			Theme.addCorner(tile, 10)
			Theme.addStroke(tile, rInfo.color, 2.5)

			local capImg = Instance.new("ImageLabel")
			capImg.AnchorPoint = Vector2.new(0.5, 0)
			capImg.Position = UDim2.new(0.5, 0, 0, 4)
			capImg.Size = UDim2.fromOffset(48, 48)
			capImg.BackgroundTransparency = 1
			if rInfo.order >= 5 then
				capImg.Image = AssetIds.CLAW_MACHINE.CapsuleGold
			elseif rInfo.order >= 3 then
				capImg.Image = AssetIds.CLAW_MACHINE.CapsulePurple
			else
				capImg.Image = AssetIds.CLAW_MACHINE.CapsuleBlue
			end
			capImg.ScaleType = Enum.ScaleType.Fit
			capImg.ZIndex = 60
			capImg.Parent = tile

			local cntLbl = Theme.makeLabel(tile, `x{g.count}`, UDim2.new(1, -6, 0, 16), UDim2.fromOffset(0, 4), Theme.COL_GOLD_LIGHT, 11, Enum.TextXAlignment.Right, true)
			cntLbl.ZIndex = 61
			Theme.addTextOutline(cntLbl, Theme.COL_WOOD_DARK, 1.5)

			local nameL = Theme.makeLabel(tile, g.name, UDim2.new(1, -6, 0, 32), UDim2.fromOffset(3, 54), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
			nameL.ZIndex = 60

			local tagTxt = if g.anyNew then "NOUVEAU !" else rInfo.name
			local tagCol = if g.anyNew then Theme.COL_GOLD_LIGHT else rInfo.color
			local tagL = Theme.makeLabel(tile, tagTxt, UDim2.new(1, -4, 0, 16), UDim2.fromOffset(2, 92), tagCol, 10, Enum.TextXAlignment.Center, true)
			tagL.ZIndex = 60
		end

		revealTitle.Text = `TIRAGE x{#pulls} ({topN} MEILLEURES CAPSULES)`
		revealBox.Visible = true
	end

	local function refreshModeVisuals()
		local isSkill = (currentMode == "Skill")
		skillTabBtn.BackgroundColor3 = if isSkill then Theme.COL_GOLD_LIGHT else Color3.fromHex("#A94A14")
		skillTabBtn.TextColor3 = if isSkill then Theme.COL_WOOD_DARK else Theme.COL_CREAM_TEXT
		petTabBtn.BackgroundColor3 = if not isSkill then Theme.COL_GOLD_LIGHT else Color3.fromHex("#A94A14")
		petTabBtn.TextColor3 = if not isSkill then Theme.COL_WOOD_DARK else Theme.COL_CREAM_TEXT
		banBar.Visible = not isSkill

		if not latestState then
			return
		end
		local p = latestState.profile
		gemsChipLbl.Text = Theme.formatNum(p.gems)
		skillChipLbl.Text = Theme.formatNum(p.skillTickets)
		petChipLbl.Text = Theme.formatNum(p.petTickets)

		local ban = if isSkill then p.skillBanner else p.petBanner
		local lvDef = GameConfig.BANNER_LEVELS[math.clamp(ban.level, 1, GameConfig.MAX_BANNER_LEVEL)]
		local needed = math.max(1, lvDef.xpRequired)
		bannerLvLbl.Text = `Lv.{ban.level}`
		xpFill.Size = UDim2.fromScale(math.clamp(ban.xp / needed, 0, 1), 1)
		xpTextLbl.Text = `{ban.xp}/{needed}`

		local freeLeft = if isSkill then (latestState.freeGachaSkillLeft or 0) else (latestState.freeGachaPetLeft or 0)
		freeCostLbl.Text = `({freeLeft}/3)`
		freePullBtn.BackgroundColor3 = if freeLeft > 0 then Theme.COL_GOLD_MAIN else Color3.fromHex("#9E8D7B")

		local tickets = if isSkill then p.skillTickets else p.petTickets
		local tickImg = if isSkill then AssetIds.UI_ICONS.SkillTicket else AssetIds.UI_ICONS.PetTicket
		p15Icon.Image = tickImg
		p35Icon.Image = tickImg

		if tickets >= 15 then
			p15Lbl.Text = "15"
		elseif tickets > 0 then
			p15Lbl.Text = `{tickets} + {(15 - tickets) * 55}💎`
		else
			p15Icon.Image = AssetIds.UI_ICONS.Diamond
			p15Lbl.Text = "800"
		end

		if tickets >= 35 then
			p35Lbl.Text = "35"
		elseif tickets > 0 then
			p35Lbl.Text = `{tickets} + {(35 - tickets) * 55}💎`
		else
			p35Icon.Image = AssetIds.UI_ICONS.Diamond
			p35Lbl.Text = "1800"
		end
	end

	local function playClawGrabAndSend(actionName: string, arg1: any, arg2: any)
		if busyPulling then
			return
		end
		busyPulling = true
		awaitingReveal = true
		revealBox.Visible = false
		AudioFeedback.play("Click")

		task.spawn(function()
			local targetIdx = math.random(4, 8)
			local spec = CAPSULE_LAYOUT[targetIdx]
			grabbedCap.Image = CAPSULE_IDS[spec.kindIdx]

			TweenService:Create(clawArm, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.fromScale(spec.x, 0.04),
			}):Play()
			task.wait(0.22)

			TweenService:Create(clawArm, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.fromScale(spec.x, 0.42),
			}):Play()
			task.wait(0.25)

			grabbedCap.Visible = true
			capsuleImgs[targetIdx].Visible = false
			TweenService:Create(clawArm, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Position = UDim2.fromScale(0.50, 0.02),
			}):Play()
			task.wait(0.24)

			flashOverlay.BackgroundTransparency = 0.25
			TweenService:Create(flashOverlay, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				BackgroundTransparency = 1,
			}):Play()
			AudioFeedback.play("Mythic")

			grabbedCap.Visible = false
			capsuleImgs[targetIdx].Visible = true
			busyPulling = false

			sendAction(actionName, arg1, arg2)
		end)
	end

	skillTabBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		currentMode = "Skill"
		refreshModeVisuals()
	end)

	petTabBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		currentMode = "Pet"
		refreshModeVisuals()
	end)

	freePullBtn.MouseButton1Click:Connect(function()
		if not latestState then
			return
		end
		local left = if currentMode == "Skill" then (latestState.freeGachaSkillLeft or 0) else (latestState.freeGachaPetLeft or 0)
		if left <= 0 then
			AudioFeedback.play("Error")
			return
		end
		playClawGrabAndSend("FreeSummon", currentMode, if currentMode == "Pet" then selectedBanner else nil)
	end)

	pull15Btn.MouseButton1Click:Connect(function()
		if currentMode == "Skill" then
			playClawGrabAndSend("SummonSkills", 15, nil)
		else
			playClawGrabAndSend("SummonPets", 15, selectedBanner)
		end
	end)

	pull35Btn.MouseButton1Click:Connect(function()
		if currentMode == "Skill" then
			playClawGrabAndSend("SummonSkills", 35, nil)
		else
			playClawGrabAndSend("SummonPets", 35, selectedBanner)
		end
	end)

	ModalManager.register("ClawMachineUI", function()
		backdrop.Visible = false
	end)

	return {
		open = function(initialMode: ClawMode?)
			ModalManager.openExclusive("ClawMachineUI")
			if initialMode == "Skill" or initialMode == "Pet" then
				currentMode = initialMode
			end
			revealBox.Visible = false
			awaitingReveal = false
			backdrop.Visible = true
			refreshModeVisuals()
		end,
		close = function()
			backdrop.Visible = false
			ModalManager.notifyClosed("ClawMachineUI")
		end,
		update = function(state: Types.ClientStateSnapshot)
			latestState = state
			refreshModeVisuals()
			if state.lastGachaPulls and #state.lastGachaPulls > 0 then
				local sig = buildPullSignature(state.lastGachaPulls)
				if sig ~= lastSeenSignature then
					lastSeenSignature = sig
					if backdrop.Visible and awaitingReveal then
						awaitingReveal = false
						showReveal(state.lastGachaPulls)
					end
				end
			end
		end,
	}
end

return ClawMachineUI
