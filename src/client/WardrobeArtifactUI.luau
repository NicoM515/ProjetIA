--!strict
-- Hero Wardrobe (Live Layered Customization), Artifact Upgrade Modal (IMG_4931) & Detailed Stats Sheet (i)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local AssetIds = require(Shared:WaitForChild("AssetIds") :: ModuleScript)
local EnchantConfig = require(Shared:WaitForChild("EnchantConfig") :: ModuleScript)
local GameConfig = require(Shared:WaitForChild("GameConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)
local Stage2D = require(script.Parent.Stage2D)
local AnimeRenderer = require(script.Parent.AnimeRenderer)
local ModalManager = require(script.Parent.ModalManager)
local Theme = require(script.Parent.Theme)

local WardrobeArtifactUI = {}

export type Controller = {
	openWardrobe: () -> (),
	openArtifact: () -> (),
	openStats: () -> (),
	update: (state: Types.ClientStateSnapshot) -> (),
}

function WardrobeArtifactUI.mount(
	parentGui: ScreenGui,
	sendAction: (action: string, arg1: any?, arg2: any?) -> (),
	openShopSkins: () -> ()
): Controller
	local latestState: Types.ClientStateSnapshot? = nil

	-- =========================================================================
	-- 1. GARDE-ROBE & APPARENCE DU HÉROS (Live Preview + Transmogs + Toggles)
	-- =========================================================================
	local wdBackdrop: Frame
	wdBackdrop = ModalManager.makeDismissBackdrop(parentGui, "WardrobeBackdrop", 60, Color3.fromHex("#1A110B"), 0.42, function()
		wdBackdrop.Visible = false
		ModalManager.notifyClosed("Wardrobe")
	end)

	local wdWin = Instance.new("Frame")
	wdWin.AnchorPoint = Vector2.new(0.5, 0.5)
	wdWin.Position = UDim2.fromScale(0.5, 0.5)
	wdWin.Size = UDim2.fromScale(0.92, 0.84)
	wdWin.Active = true
	wdWin.ZIndex = 61
	wdWin.Parent = wdBackdrop
	Theme.styleParchment(wdWin, 14, Theme.COL_WOOD_DARK)
	local wdConstraint = Instance.new("UISizeConstraint")
	wdConstraint.MaxSize = Vector2.new(860, 560)
	wdConstraint.Parent = wdWin

	Theme.makeRibbonHeader(wdWin, "Garde-Robe & Apparence", 65)
	local wdClose = Theme.makeButton(wdWin, "X", UDim2.fromOffset(42, 42), UDim2.new(0.5, -21, 1, -20), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 18)
	wdClose.ZIndex = 68
	Theme.addCorner(wdClose, 99)
	wdClose.MouseButton1Click:Connect(function()
		wdBackdrop.Visible = false
		ModalManager.notifyClosed("Wardrobe")
	end)

	local wdStage = Instance.new("Frame")
	wdStage.Position = UDim2.fromOffset(18, 42)
	wdStage.Size = UDim2.new(0.40, -14, 1, -76)
	wdStage.BackgroundColor3 = Color3.fromHex("#2A221B")
	wdStage.ClipsDescendants = true
	wdStage.ZIndex = 62
	wdStage.Parent = wdWin
	Theme.addCorner(wdStage, 12)
	Theme.addStroke(wdStage, Theme.COL_GOLD_MAIN, 2.5)

	local wdBgImg = Instance.new("ImageLabel")
	wdBgImg.Size = UDim2.fromScale(1, 1)
	wdBgImg.BackgroundTransparency = 1
	wdBgImg.Image = AssetIds.BACKGROUNDS[1]
	wdBgImg.ScaleType = Enum.ScaleType.Crop
	wdBgImg.ZIndex = 62
	wdBgImg.Parent = wdStage

	local wdHeroHolder = Instance.new("Frame")
	wdHeroHolder.AnchorPoint = Vector2.new(0.5, 0.5)
	wdHeroHolder.Position = UDim2.fromScale(0.5, 0.52)
	wdHeroHolder.Size = UDim2.fromOffset(220, 220)
	wdHeroHolder.BackgroundTransparency = 1
	wdHeroHolder.ZIndex = 64
	wdHeroHolder.Parent = wdStage
	local wdHeroGraphic: Frame? = nil

	local wdRight = Instance.new("ScrollingFrame")
	wdRight.Position = UDim2.new(0.40, 14, 0, 42)
	wdRight.Size = UDim2.new(0.60, -32, 1, -76)
	wdRight.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
	wdRight.BorderSizePixel = 0
	wdRight.ScrollBarThickness = 5
	wdRight.AutomaticCanvasSize = Enum.AutomaticSize.Y
	wdRight.CanvasSize = UDim2.new()
	wdRight.ZIndex = 62
	wdRight.Parent = wdWin
	Theme.addCorner(wdRight, 12)
	Theme.addStroke(wdRight, Theme.COL_WOOD_STROKE, 1.8)

	local wdList = Instance.new("UIListLayout")
	wdList.SortOrder = Enum.SortOrder.LayoutOrder
	wdList.Padding = UDim.new(0, 10)
	wdList.Parent = wdRight
	local wdPad = Instance.new("UIPadding")
	wdPad.PaddingTop = UDim.new(0, 12)
	wdPad.PaddingBottom = UDim.new(0, 16)
	wdPad.PaddingLeft = UDim.new(0, 12)
	wdPad.PaddingRight = UDim.new(0, 12)
	wdPad.Parent = wdRight

	local wdOrder = 0
	local function nextWdOrder(): number
		wdOrder += 1
		return wdOrder
	end

	local function makeSectionTitle(parent: Instance, txt: string)
		local lbl = Theme.makeLabel(parent, txt, UDim2.new(1, 0, 0, 22), UDim2.new(), Theme.COL_INK_DARK, 14, Enum.TextXAlignment.Left, true)
		lbl.LayoutOrder = nextWdOrder()
		lbl.ZIndex = 63
	end

	makeSectionTitle(wdRight, "1. Style du Héros (Corps & Tenue)")
	local bodyRow = Instance.new("Frame")
	bodyRow.LayoutOrder = nextWdOrder()
	bodyRow.Size = UDim2.new(1, 0, 0, 38)
	bodyRow.BackgroundTransparency = 1
	bodyRow.ZIndex = 63
	bodyRow.Parent = wdRight
	local bodyLayout = Instance.new("UIGridLayout")
	bodyLayout.CellSize = UDim2.new(0.19, -3, 1, 0)
	bodyLayout.CellPadding = UDim2.fromScale(0.012, 0)
	bodyLayout.Parent = bodyRow

	local bodyBtns: { [string]: TextButton } = {}
	for _, bd in {
		{ key = "Auto", label = "Auto" },
		{ key = "Novice", label = "Novice" },
		{ key = "Warrior", label = "Guerrier" },
		{ key = "Archer", label = "Archer" },
		{ key = "Mage", label = "Mage" },
	} do
		local b = Theme.makeButton(bodyRow, bd.label, UDim2.new(), UDim2.new(), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 12)
		b.ZIndex = 64
		b.MouseButton1Click:Connect(function()
			sendAction("UpdateWardrobe", { bodyStyle = bd.key })
		end)
		bodyBtns[bd.key] = b
	end

	makeSectionTitle(wdRight, "2. Visibilité des Accessoires")
	local visRow = Instance.new("Frame")
	visRow.LayoutOrder = nextWdOrder()
	visRow.Size = UDim2.new(1, 0, 0, 38)
	visRow.BackgroundTransparency = 1
	visRow.ZIndex = 63
	visRow.Parent = wdRight
	local visLayout = Instance.new("UIGridLayout")
	visLayout.CellSize = UDim2.new(0.19, -3, 1, 0)
	visLayout.CellPadding = UDim2.fromScale(0.012, 0)
	visLayout.Parent = visRow

	local visBtns: { [string]: { btn: TextButton, label: string } } = {}
	for _, vd in {
		{ key = "showHelmet", label = "Casque" },
		{ key = "showWings", label = "Ailes" },
		{ key = "showMount", label = "Monture" },
		{ key = "showArtifact", label = "Artéfact" },
		{ key = "showAura", label = "Aura" },
	} do
		local b = Theme.makeButton(visRow, vd.label, UDim2.new(), UDim2.new(), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 11)
		b.ZIndex = 64
		b.MouseButton1Click:Connect(function()
			if latestState then
				local cur = (latestState.profile.wardrobe :: any)[vd.key] ~= false
				sendAction("UpdateWardrobe", { [vd.key] = not cur })
			end
		end)
		visBtns[vd.key] = { btn = b, label = vd.label }
	end

	makeSectionTitle(wdRight, "3. Apparence d'Arme (Cosmétique — garde tes stats)")
	local wpnTransRow = Instance.new("Frame")
	wpnTransRow.LayoutOrder = nextWdOrder()
	wpnTransRow.Size = UDim2.new(1, 0, 0, 68)
	wpnTransRow.BackgroundTransparency = 1
	wpnTransRow.ZIndex = 63
	wpnTransRow.Parent = wdRight
	local wpnTransGrid = Instance.new("UIGridLayout")
	wpnTransGrid.CellSize = UDim2.fromOffset(58, 64)
	wpnTransGrid.CellPadding = UDim2.fromOffset(6, 4)
	wpnTransGrid.Parent = wpnTransRow

	local WPN_TRANSMOGS = {
		{ id = "", label = "Équipé", minLevel = 1 },
		{ id = AssetIds.WEAPON_RARITY_ICONS.Common, label = "Chêne", minLevel = 1 },
		{ id = AssetIds.WEAPON_RARITY_ICONS.Rare, label = "Saphir", minLevel = 5 },
		{ id = AssetIds.WEAPON_RARITY_ICONS.Epic, label = "Runique", minLevel = 12 },
		{ id = AssetIds.WEAPON_RARITY_ICONS.Legendary, label = "Solaire", minLevel = 22 },
		{ id = AssetIds.WEAPON_RARITY_ICONS.Mythic, label = "Dragon", minLevel = 35 },
		{ id = AssetIds.WEAPON_RARITY_ICONS.Divine, label = "Divin", minLevel = 50 },
	}
	local wpnTransBtns: { { id: string, minLevel: number, label: string, stroke: UIStroke, lockOv: Frame, capLbl: TextLabel } } = {}
	for _, wt in WPN_TRANSMOGS do
		local card = Instance.new("TextButton")
		card.Text = if wt.id == "" then "Auto" else ""
		card.Font = Theme.FONT_DISPLAY
		card.TextSize = 11
		card.TextColor3 = Theme.COL_CREAM_TEXT
		card.BackgroundColor3 = Theme.COL_DARK_CARD_BOT
		card.AutoButtonColor = false
		card.ZIndex = 64
		card.Parent = wpnTransRow
		Theme.addCorner(card, 8)
		local st = Theme.addStroke(card, Theme.COL_WOOD_STROKE, 2)
		if wt.id ~= "" then
			local im = Instance.new("ImageLabel")
			im.Size = UDim2.fromScale(0.70, 0.64)
			im.Position = UDim2.fromScale(0.15, 0.06)
			im.BackgroundTransparency = 1
			im.Image = wt.id
			im.ScaleType = Enum.ScaleType.Fit
			im.ZIndex = 65
			im.Parent = card
		end
		local capLbl = Theme.makeLabel(card, wt.label, UDim2.new(1, -4, 0, 14), UDim2.new(0, 2, 1, -15), Theme.COL_GOLD_LIGHT, 8, Enum.TextXAlignment.Center, true)
		capLbl.ZIndex = 66
		local lockOv = Instance.new("Frame")
		lockOv.Size = UDim2.fromScale(1, 1)
		lockOv.BackgroundColor3 = Color3.fromHex("#0D0705")
		lockOv.BackgroundTransparency = 0.28
		lockOv.Visible = false
		lockOv.ZIndex = 67
		lockOv.Parent = card
		Theme.addCorner(lockOv, 8)
		local lockTxt = Theme.makeLabel(lockOv, `🔒\nNiv.{wt.minLevel}`, UDim2.fromScale(1, 1), UDim2.new(), Color3.fromHex("#FCA5A5"), 9, Enum.TextXAlignment.Center, true)
		lockTxt.ZIndex = 68

		card.MouseButton1Click:Connect(function()
			if not lockOv.Visible then
				sendAction("UpdateWardrobe", { weaponTransmog = wt.id })
			end
		end)
		table.insert(wpnTransBtns, { id = wt.id, minLevel = wt.minLevel, label = wt.label, stroke = st, lockOv = lockOv, capLbl = capLbl })
	end

	makeSectionTitle(wdRight, "4. Coiffe & Casque (Cosmétique — garde tes stats)")
	local hlmTransRow = Instance.new("Frame")
	hlmTransRow.LayoutOrder = nextWdOrder()
	hlmTransRow.Size = UDim2.new(1, 0, 0, 68)
	hlmTransRow.BackgroundTransparency = 1
	hlmTransRow.ZIndex = 63
	hlmTransRow.Parent = wdRight
	local hlmTransGrid = Instance.new("UIGridLayout")
	hlmTransGrid.CellSize = UDim2.fromOffset(58, 64)
	hlmTransGrid.CellPadding = UDim2.fromOffset(6, 4)
	hlmTransGrid.Parent = hlmTransRow

	local HLM_TRANSMOGS = {
		{ id = "", label = "Équipé", minLevel = 1 },
		{ id = AssetIds.HERO_ACCESSORIES.Crown, label = "Royale", minLevel = 1 },
		{ id = AssetIds.GEAR_TIER_ICONS[1].Helmet, label = "Cuir", minLevel = 5 },
		{ id = AssetIds.GEAR_TIER_ICONS[2].Helmet, label = "Acier", minLevel = 12 },
		{ id = AssetIds.GEAR_TIER_ICONS[3].Helmet, label = "Valkyrie", minLevel = 22 },
		{ id = AssetIds.GEAR_TIER_ICONS[4].Helmet, label = "Démon", minLevel = 35 },
		{ id = AssetIds.GEAR_TIER_ICONS[5].Helmet, label = "Céleste", minLevel = 50 },
	}
	local hlmTransBtns: { { id: string, minLevel: number, label: string, stroke: UIStroke, lockOv: Frame, capLbl: TextLabel } } = {}
	for _, ht in HLM_TRANSMOGS do
		local card = Instance.new("TextButton")
		card.Text = if ht.id == "" then "Auto" else ""
		card.Font = Theme.FONT_DISPLAY
		card.TextSize = 11
		card.TextColor3 = Theme.COL_CREAM_TEXT
		card.BackgroundColor3 = Theme.COL_DARK_CARD_BOT
		card.AutoButtonColor = false
		card.ZIndex = 64
		card.Parent = hlmTransRow
		Theme.addCorner(card, 8)
		local st = Theme.addStroke(card, Theme.COL_WOOD_STROKE, 2)
		if ht.id ~= "" then
			local im = Instance.new("ImageLabel")
			im.Size = UDim2.fromScale(0.70, 0.64)
			im.Position = UDim2.fromScale(0.15, 0.06)
			im.BackgroundTransparency = 1
			im.Image = ht.id
			im.ScaleType = Enum.ScaleType.Fit
			im.ZIndex = 65
			im.Parent = card
		end
		local capLbl = Theme.makeLabel(card, ht.label, UDim2.new(1, -4, 0, 14), UDim2.new(0, 2, 1, -15), Theme.COL_GOLD_LIGHT, 8, Enum.TextXAlignment.Center, true)
		capLbl.ZIndex = 66
		local lockOv = Instance.new("Frame")
		lockOv.Size = UDim2.fromScale(1, 1)
		lockOv.BackgroundColor3 = Color3.fromHex("#0D0705")
		lockOv.BackgroundTransparency = 0.28
		lockOv.Visible = false
		lockOv.ZIndex = 67
		lockOv.Parent = card
		Theme.addCorner(lockOv, 8)
		local lockTxt = Theme.makeLabel(lockOv, `🔒\nNiv.{ht.minLevel}`, UDim2.fromScale(1, 1), UDim2.new(), Color3.fromHex("#FCA5A5"), 9, Enum.TextXAlignment.Center, true)
		lockTxt.ZIndex = 68

		card.MouseButton1Click:Connect(function()
			if not lockOv.Visible then
				sendAction("UpdateWardrobe", { helmetTransmog = ht.id })
			end
		end)
		table.insert(hlmTransBtns, { id = ht.id, minLevel = ht.minLevel, label = ht.label, stroke = st, lockOv = lockOv, capLbl = capLbl })
	end

	makeSectionTitle(wdRight, "5. Monture, Ailes & Aura (Équipement Rapide)")

	local function makeQuickEquipRow(height: number): Frame
		local row = Instance.new("Frame")
		row.LayoutOrder = nextWdOrder()
		row.Size = UDim2.new(1, 0, 0, height)
		row.AutomaticSize = Enum.AutomaticSize.Y
		row.BackgroundTransparency = 1
		row.ZIndex = 63
		row.Parent = wdRight
		local grid = Instance.new("UIGridLayout")
		grid.CellSize = UDim2.fromOffset(52, 52)
		grid.CellPadding = UDim2.fromOffset(6, 6)
		grid.Parent = row
		return row
	end

	local mountLabel = Theme.makeLabel(wdRight, "Montures possédées", UDim2.new(1, 0, 0, 16), UDim2.new(), Theme.COL_INK_MUTED, 11, Enum.TextXAlignment.Left, true)
	mountLabel.LayoutOrder = nextWdOrder()
	mountLabel.ZIndex = 63
	local wdMountRow = makeQuickEquipRow(54)

	local wingLabel = Theme.makeLabel(wdRight, "Ailes possédées", UDim2.new(1, 0, 0, 16), UDim2.new(), Theme.COL_INK_MUTED, 11, Enum.TextXAlignment.Left, true)
	wingLabel.LayoutOrder = nextWdOrder()
	wingLabel.ZIndex = 63
	local wdWingRow = makeQuickEquipRow(54)

	local auraLabel = Theme.makeLabel(wdRight, "Auras possédées", UDim2.new(1, 0, 0, 16), UDim2.new(), Theme.COL_INK_MUTED, 11, Enum.TextXAlignment.Left, true)
	auraLabel.LayoutOrder = nextWdOrder()
	auraLabel.ZIndex = 63
	local wdAuraRow = makeQuickEquipRow(54)

	local lastCosmeticSig = ""

	local shopSkinsBtn = Theme.makeButton(wdRight, "Boutique Montures, Ailes & Auras ->", UDim2.new(1, 0, 0, 42), UDim2.new(), Theme.COL_PURPLE_LIGHT, Theme.COL_PURPLE_DARK, Theme.COL_WOOD_DARK, 14)
	shopSkinsBtn.LayoutOrder = nextWdOrder()
	shopSkinsBtn.ZIndex = 64
	shopSkinsBtn.MouseButton1Click:Connect(function()
		wdBackdrop.Visible = false
		openShopSkins()
	end)

	local function refreshWardrobe(state: Types.ClientStateSnapshot)
		local p = state.profile
		local wd = p.wardrobe
		wdBgImg.Image = AssetIds.BACKGROUNDS[state.combat.biomeIndex] or AssetIds.BACKGROUNDS[1]

		if wdHeroGraphic then
			wdHeroGraphic:Destroy()
		end
		wdHeroGraphic = Stage2D.buildHeroGraphic(wdHeroHolder, p.equipped, p.heroClass, p.equippedMountSkin, p.equippedWingSkin, p.equippedHeroAura, wd, p.equippedArtifact)

		for k, b in bodyBtns do
			local g = b:FindFirstChildOfClass("UIGradient")
			if g then
				g.Color = if wd.bodyStyle == k then ColorSequence.new(Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK) else ColorSequence.new(Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT)
			end
		end
		for k, info in visBtns do
			local on = (wd :: any)[k] ~= false
			info.btn.Text = if on then `{info.label} ✓` else `{info.label} ✕`
			local g = info.btn:FindFirstChildOfClass("UIGradient")
			if g then
				g.Color = if on then ColorSequence.new(Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK) else ColorSequence.new(Theme.COL_RED_LIGHT, Theme.COL_RED_DARK)
			end
		end
		local curW = wd.weaponTransmog or ""
		for _, wb in wpnTransBtns do
			local unlocked = p.level >= wb.minLevel
			wb.lockOv.Visible = not unlocked
			wb.stroke.Color = if wb.id == curW then Theme.COL_GOLD_LIGHT elseif unlocked then Theme.COL_WOOD_STROKE else Color3.fromHex("#3A251B")
			wb.capLbl.TextColor3 = if unlocked then Theme.COL_GOLD_LIGHT else Theme.COL_INK_MUTED
		end
		local curH = wd.helmetTransmog or ""
		for _, hb in hlmTransBtns do
			local unlocked = p.level >= hb.minLevel
			hb.lockOv.Visible = not unlocked
			hb.stroke.Color = if hb.id == curH then Theme.COL_GOLD_LIGHT elseif unlocked then Theme.COL_WOOD_STROKE else Color3.fromHex("#3A251B")
			hb.capLbl.TextColor3 = if unlocked then Theme.COL_GOLD_LIGHT else Theme.COL_INK_MUTED
		end

		local function populateCosmeticRow(
			row: Frame,
			defs: { any },
			ownedMap: { [string]: boolean },
			equippedId: string?,
			actionName: string,
			builder: (parent: Instance, def: any, z: number) -> Frame
		)
			for _, ch in row:GetChildren() do
				if not ch:IsA("UIGridLayout") then
					ch:Destroy()
				end
			end
			local noneCard = Instance.new("TextButton")
			noneCard.Text = "Aucun"
			noneCard.Font = Theme.FONT_DISPLAY
			noneCard.TextSize = 11
			noneCard.TextColor3 = Theme.COL_CREAM_TEXT
			noneCard.BackgroundColor3 = Theme.COL_DARK_CARD_BOT
			noneCard.AutoButtonColor = false
			noneCard.ZIndex = 64
			noneCard.Parent = row
			Theme.addCorner(noneCard, 8)
			Theme.addStroke(noneCard, if not equippedId then Theme.COL_GOLD_LIGHT else Theme.COL_WOOD_STROKE, 2)
			noneCard.MouseButton1Click:Connect(function()
				sendAction(actionName, "")
			end)

			for _, def in defs do
				if ownedMap[def.id] then
					local card = Instance.new("TextButton")
					card.Text = ""
					card.BackgroundColor3 = Theme.COL_DARK_CARD_BOT
					card.AutoButtonColor = false
					card.ZIndex = 64
					card.Parent = row
					Theme.addCorner(card, 8)
					local isEq = equippedId == def.id
					Theme.addStroke(card, if isEq then Theme.COL_GOLD_LIGHT else Theme.COL_WOOD_STROKE, if isEq then 2.6 else 1.8)
					local holder = Instance.new("Frame")
					holder.AnchorPoint = Vector2.new(0.5, 0.5)
					holder.Position = UDim2.fromScale(0.5, 0.5)
					holder.Size = UDim2.fromScale(0.84, 0.84)
					holder.BackgroundTransparency = 1
					holder.ZIndex = 65
					holder.Parent = card
					builder(holder, def, 66)
					card.MouseButton1Click:Connect(function()
						sendAction(actionName, def.id)
					end)
				end
			end
		end

		local cSigParts: { string } = {
			p.equippedMountSkin or "",
			p.equippedWingSkin or "",
			p.equippedHeroAura or "",
		}
		for k in p.ownedMountSkins do
			table.insert(cSigParts, `m:{k}`)
		end
		for k in p.ownedWingSkins do
			table.insert(cSigParts, `w:{k}`)
		end
		for k in p.ownedHeroAuras do
			table.insert(cSigParts, `a:{k}`)
		end
		table.sort(cSigParts)
		local cSig = table.concat(cSigParts, "|")
		if cSig ~= lastCosmeticSig then
			lastCosmeticSig = cSig
			populateCosmeticRow(wdMountRow, GameConfig.MOUNT_SKINS, p.ownedMountSkins, p.equippedMountSkin, "EquipMountSkin", function(h, d, z)
				return AnimeRenderer.buildMountVisual(h, d, z, false)
			end)
			populateCosmeticRow(wdWingRow, GameConfig.WING_SKINS, p.ownedWingSkins, p.equippedWingSkin, "EquipWingSkin", function(h, d, z)
				return AnimeRenderer.buildWingVisual(h, d, z, false)
			end)
			populateCosmeticRow(wdAuraRow, GameConfig.HERO_AURAS, p.ownedHeroAuras, p.equippedHeroAura, "EquipHeroAura", function(h, d, z)
				return AnimeRenderer.buildHeroAuraVisual(h, d, z, false)
			end)
		end
	end

	-- =========================================================================
	-- 2. ARTÉFACT MODAL 3 ONGLETS (Amélioration / Enchantement IMG_4932 / Transformation)
	-- =========================================================================
	local artBackdrop: Frame
	artBackdrop = ModalManager.makeDismissBackdrop(parentGui, "ArtifactBackdrop", 60, Color3.fromHex("#1A110B"), 0.42, function()
		artBackdrop.Visible = false
		ModalManager.notifyClosed("Artifact")
	end)

	local artWin = Instance.new("Frame")
	artWin.Name = "ArtifactWindow"
	artWin.AnchorPoint = Vector2.new(0.5, 0.5)
	artWin.Position = UDim2.fromScale(0.5, 0.49)
	artWin.Size = UDim2.fromScale(0.92, 0.84)
	artWin.Active = true
	artWin.ZIndex = 61
	artWin.Parent = artBackdrop
	Theme.styleParchment(artWin, 14, Theme.COL_WOOD_DARK)
	local artConstraint = Instance.new("UISizeConstraint")
	artConstraint.MaxSize = Vector2.new(540, 620)
	artConstraint.Parent = artWin

	local artRibbon = Theme.makeRibbonHeader(artWin, "Enchantement d'Artéfact", 66)
	local artRibbonLbl = artRibbon:FindFirstChildOfClass("TextLabel")
	local artClose = Theme.makeButton(artWin, "X", UDim2.fromOffset(42, 42), UDim2.new(0.5, -21, 1, -20), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 18)
	artClose.Name = "ArtCloseBtn"
	artClose.ZIndex = 69
	Theme.addCorner(artClose, 99)

	local artContent = Instance.new("Frame")
	artContent.Name = "ArtContent"
	artContent.Position = UDim2.fromOffset(14, 34)
	artContent.Size = UDim2.new(1, -28, 1, -114)
	artContent.BackgroundTransparency = 1
	artContent.ZIndex = 62
	artContent.Parent = artWin

	-- Bottom 3-tab selector (IMG_4932)
	local artTabBar = Instance.new("Frame")
	artTabBar.Name = "ArtTabBar"
	artTabBar.Position = UDim2.new(0, 14, 1, -76)
	artTabBar.Size = UDim2.new(1, -28, 0, 42)
	artTabBar.BackgroundTransparency = 1
	artTabBar.ZIndex = 65
	artTabBar.Parent = artWin
	local artTabLayout = Instance.new("UIGridLayout")
	artTabLayout.CellSize = UDim2.fromScale(0.325, 1)
	artTabLayout.CellPadding = UDim2.fromScale(0.012, 0)
	artTabLayout.Parent = artTabBar

	type ArtTabId = "Upgrade" | "Enchant" | "Transform"
	local activeArtTab: ArtTabId = "Upgrade"
	local selectedArtId = "ice_lance"
	local selectedRuneUid: string? = nil
	local drawerSlotFilter = 0 -- 0 = Tous

	local artUpgradeTab = Instance.new("Frame")
	artUpgradeTab.Name = "ArtUpgradeTab"
	artUpgradeTab.Size = UDim2.fromScale(1, 1)
	artUpgradeTab.BackgroundTransparency = 1
	artUpgradeTab.ZIndex = 62
	artUpgradeTab.Parent = artContent

	local artEnchantTab = Instance.new("Frame")
	artEnchantTab.Name = "ArtEnchantTab"
	artEnchantTab.Size = UDim2.fromScale(1, 1)
	artEnchantTab.BackgroundTransparency = 1
	artEnchantTab.Visible = false
	artEnchantTab.ZIndex = 62
	artEnchantTab.Parent = artContent

	local artTransformTab = Instance.new("Frame")
	artTransformTab.Name = "ArtTransformTab"
	artTransformTab.Size = UDim2.fromScale(1, 1)
	artTransformTab.BackgroundTransparency = 1
	artTransformTab.Visible = false
	artTransformTab.ZIndex = 62
	artTransformTab.Parent = artContent

	-- -------------------------------------------------------------------------
	-- TAB 1: AMÉLIORATION (Marteaux Divins)
	-- -------------------------------------------------------------------------
	local artHeroBanner = Instance.new("Frame")
	artHeroBanner.Position = UDim2.fromOffset(0, 0)
	artHeroBanner.Size = UDim2.new(1, 0, 0, 168)
	artHeroBanner.BackgroundColor3 = Color3.fromHex("#1B3156")
	artHeroBanner.ClipsDescendants = true
	artHeroBanner.ZIndex = 62
	artHeroBanner.Parent = artUpgradeTab
	Theme.addCorner(artHeroBanner, 12)
	Theme.addGradient(artHeroBanner, Color3.fromHex("#38BDF8"), Color3.fromHex("#253D7B"), 135)
	Theme.addStroke(artHeroBanner, Theme.COL_GOLD_MAIN, 2)

	local artNameTag = Theme.makePillBadge(artHeroBanner, "Lance Magique de Glace", Theme.COL_WOOD_BOT, UDim2.fromOffset(10, 10), UDim2.fromOffset(220, 26))
	local artNameLbl = artNameTag:FindFirstChildOfClass("TextLabel") :: TextLabel
	local artImg = Instance.new("ImageLabel")
	artImg.AnchorPoint = Vector2.new(0.5, 0.5)
	artImg.Position = UDim2.fromScale(0.5, 0.48)
	artImg.Size = UDim2.fromOffset(118, 118)
	artImg.BackgroundTransparency = 1
	artImg.ScaleType = Enum.ScaleType.Fit
	artImg.ZIndex = 64
	artImg.Parent = artHeroBanner

	local artEquipBtn = Theme.makeButton(artHeroBanner, "Équipé", UDim2.fromOffset(118, 28), UDim2.new(0.5, -59, 1, -34), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 12)
	artEquipBtn.ZIndex = 65
	artEquipBtn.MouseButton1Click:Connect(function()
		sendAction("EquipArtifact", selectedArtId)
	end)

	local artStatsCard = Instance.new("Frame")
	artStatsCard.Position = UDim2.fromOffset(0, 176)
	artStatsCard.Size = UDim2.new(1, 0, 1, -276)
	artStatsCard.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
	artStatsCard.ZIndex = 62
	artStatsCard.Parent = artUpgradeTab
	Theme.addCorner(artStatsCard, 12)
	Theme.addStroke(artStatsCard, Theme.COL_WOOD_STROKE, 1.8)

	local artPassiveLbl = Theme.makeLabel(artStatsCard, "", UDim2.new(1, -20, 0, 52), UDim2.fromOffset(10, 8), Theme.COL_INK_DARK, 13, Enum.TextXAlignment.Left, true)
	artPassiveLbl.ZIndex = 63
	local artNumbersLbl = Theme.makeLabel(artStatsCard, "", UDim2.new(1, -20, 1, -66), UDim2.fromOffset(10, 62), Theme.COL_INK_DARK, 14, Enum.TextXAlignment.Left, false)
	artNumbersLbl.TextYAlignment = Enum.TextYAlignment.Top
	artNumbersLbl.ZIndex = 63

	local artBottomWood = Instance.new("Frame")
	artBottomWood.Position = UDim2.new(0, 0, 1, -92)
	artBottomWood.Size = UDim2.new(1, 0, 0, 92)
	artBottomWood.ZIndex = 62
	artBottomWood.Parent = artUpgradeTab
	Theme.styleWood(artBottomWood, 12, Theme.COL_GOLD_DARK)

	local artHammersLbl = Theme.makeLabel(artBottomWood, "Marteaux : 25", UDim2.new(1, -24, 0, 24), UDim2.fromOffset(12, 8), Theme.COL_GOLD_LIGHT, 14, Enum.TextXAlignment.Left, true)
	artHammersLbl.ZIndex = 64
	local artUpOneBtn = Theme.makeButton(artBottomWood, "Passer au niveau sup.", UDim2.new(0.47, -8, 0, 44), UDim2.fromOffset(12, 38), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 13)
	artUpOneBtn.ZIndex = 64
	local artUpAllBtn = Theme.makeButton(artBottomWood, "Tout Marteler", UDim2.new(0.47, -8, 0, 44), UDim2.new(0.51, 0, 0, 38), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 14)
	artUpAllBtn.ZIndex = 64
	artUpOneBtn.MouseButton1Click:Connect(function()
		sendAction("UpgradeArtifact", selectedArtId, false)
	end)
	artUpAllBtn.MouseButton1Click:Connect(function()
		sendAction("UpgradeArtifact", selectedArtId, true)
	end)

	-- -------------------------------------------------------------------------
	-- TAB 2: ENCHANTEMENT (Roue dorée à 6 Pétales fidèle à IMG_4932)
	-- -------------------------------------------------------------------------
	local enchantStage = Instance.new("Frame")
	enchantStage.Name = "EnchantStage"
	enchantStage.Size = UDim2.fromScale(1, 0.48)
	enchantStage.BackgroundColor3 = Color3.fromHex("#361C12")
	enchantStage.ClipsDescendants = true
	enchantStage.ZIndex = 62
	enchantStage.Parent = artEnchantTab
	Theme.addCorner(enchantStage, 12)
	Theme.addStroke(enchantStage, Theme.COL_WOOD_STROKE, 2)

	local altarBg = Instance.new("ImageLabel")
	altarBg.Size = UDim2.fromScale(1, 1)
	altarBg.BackgroundTransparency = 1
	altarBg.Image = AssetIds.ENCHANT.AltarBg
	altarBg.ScaleType = Enum.ScaleType.Crop
	altarBg.ZIndex = 62
	altarBg.Parent = enchantStage

	local resPill = Theme.makePillBadge(enchantStage, "Pierres: 6  |  Essence: 160", Theme.COL_DARK_CARD_BOT, UDim2.fromOffset(8, 8), UDim2.fromOffset(204, 24))
	resPill.Name = "EnchantCurrencyPill"
	resPill.ZIndex = 66
	local resPillLbl = resPill:FindFirstChildOfClass("TextLabel") :: TextLabel

	local enchantInfoBtn = Theme.makeButton(enchantStage, "i", UDim2.fromOffset(30, 30), UDim2.new(1, -38, 0, 8), Theme.COL_PARCHMENT_TOP, Theme.COL_PARCHMENT_BOT, Theme.COL_WOOD_DARK, 15)
	enchantInfoBtn.Name = "EnchantInfoBtn"
	enchantInfoBtn.TextColor3 = Theme.COL_WOOD_DARK
	enchantInfoBtn.ZIndex = 67
	Theme.addCorner(enchantInfoBtn, 99)

	local wheelContainer = Instance.new("Frame")
	wheelContainer.Name = "EnchantWheel"
	wheelContainer.AnchorPoint = Vector2.new(0.5, 0.5)
	wheelContainer.Position = UDim2.fromScale(0.5, 0.53)
	wheelContainer.Size = UDim2.fromOffset(208, 208)
	wheelContainer.BackgroundTransparency = 1
	wheelContainer.ZIndex = 64
	wheelContainer.Parent = enchantStage

	local wheelRing = Instance.new("ImageLabel")
	wheelRing.Size = UDim2.fromScale(1, 1)
	wheelRing.BackgroundTransparency = 1
	wheelRing.Image = AssetIds.ENCHANT.WheelRing
	wheelRing.ScaleType = Enum.ScaleType.Fit
	wheelRing.ZIndex = 64
	wheelRing.Parent = wheelContainer

	local RUNE_ART_BY_RARITY: { [string]: string } = {
		Green = AssetIds.ENCHANT.RuneGreen,
		Blue = AssetIds.ENCHANT.RuneBlue,
		Purple = AssetIds.ENCHANT.RunePurple,
		UR = AssetIds.ENCHANT.RuneUR,
	}

	-- 6 petal angles (degrees): top-left, top-right, right, bottom-right, bottom-left, left
	local PETAL_ANGLES = { -120, -60, 0, 60, 120, 180 }
	local PETAL_RADIUS = 62
	type PetalUI = {
		btn: TextButton,
		icon: ImageLabel,
		plusLbl: TextLabel,
		lvTag: TextLabel,
	}
	local petalUIs: { [number]: PetalUI } = {}

	local enchantBagOverlay: Frame
	local refreshBagDrawer: () -> ()

	for slotIdx = 1, 6 do
		local angDeg = PETAL_ANGLES[slotIdx]
		local rad = math.rad(angDeg)
		local px = math.cos(rad) * PETAL_RADIUS
		local py = math.sin(rad) * PETAL_RADIUS

		local pBtn = Instance.new("TextButton")
		pBtn.Name = `EnchantPetal_{slotIdx}`
		pBtn.AnchorPoint = Vector2.new(0.5, 0.5)
		pBtn.Position = UDim2.new(0.5, math.floor(px + 0.5), 0.5, math.floor(py + 0.5))
		pBtn.Size = UDim2.fromOffset(62, 62)
		pBtn.BackgroundTransparency = 1
		pBtn.Text = ""
		pBtn.AutoButtonColor = false
		pBtn.ZIndex = 66
		pBtn.Parent = wheelContainer

		local pIcon = Instance.new("ImageLabel")
		pIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		pIcon.Position = UDim2.fromScale(0.5, 0.5)
		pIcon.Size = UDim2.fromOffset(58, 58)
		pIcon.BackgroundTransparency = 1
		pIcon.ScaleType = Enum.ScaleType.Fit
		pIcon.Rotation = angDeg + 90
		pIcon.Visible = false
		pIcon.ZIndex = 66
		pIcon.Parent = pBtn

		local plusBadge = Instance.new("Frame")
		plusBadge.AnchorPoint = Vector2.new(0.5, 0.5)
		plusBadge.Position = UDim2.fromScale(0.5, 0.5)
		plusBadge.Size = UDim2.fromOffset(42, 42)
		plusBadge.BackgroundColor3 = Theme.COL_WOOD_BOT
		plusBadge.ZIndex = 65
		plusBadge.Parent = pBtn
		Theme.addCorner(plusBadge, 10)
		Theme.addStroke(plusBadge, Theme.COL_GOLD_MAIN, 1.8)

		local plusLbl = Theme.makeLabel(plusBadge, "+", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 24, Enum.TextXAlignment.Center, true)
		plusLbl.ZIndex = 66

		local lvTag = Theme.makeLabel(pBtn, "", UDim2.fromOffset(54, 15), UDim2.new(0.5, -27, 1, -13), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, true)
		lvTag.ZIndex = 68
		Theme.addTextOutline(lvTag, Theme.COL_WOOD_DARK, 1.8)

		pBtn.MouseButton1Click:Connect(function()
			drawerSlotFilter = slotIdx
			if latestState then
				local eqUid = latestState.profile.enchant.equipped[tostring(slotIdx)]
				if eqUid then
					selectedRuneUid = eqUid
				end
			end
			refreshBagDrawer()
			enchantBagOverlay.Visible = true
		end)

		petalUIs[slotIdx] = {
			btn = pBtn,
			icon = pIcon,
			plusLbl = plusBadge :: any,
			lvTag = lvTag,
		}
	end

	-- Middle Parchment "Bonus d'attribut ✦" Panel
	local attrCard = Instance.new("Frame")
	attrCard.Name = "EnchantAttrCard"
	attrCard.Position = UDim2.fromScale(0, 0.495)
	attrCard.Size = UDim2.fromScale(1, 0.39)
	attrCard.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
	attrCard.ZIndex = 62
	attrCard.Parent = artEnchantTab
	Theme.addCorner(attrCard, 12)
	Theme.addStroke(attrCard, Theme.COL_WOOD_STROKE, 1.8)

	local attrTag = Instance.new("Frame")
	attrTag.Position = UDim2.fromOffset(10, 8)
	attrTag.Size = UDim2.fromOffset(156, 26)
	attrTag.BackgroundColor3 = Theme.COL_PARCHMENT_CARD
	attrTag.ZIndex = 63
	attrTag.Parent = attrCard
	Theme.addCorner(attrTag, 99)
	Theme.addStroke(attrTag, Theme.COL_INK_MUTED, 1.4)
	local attrTagLbl = Theme.makeLabel(attrTag, "Bonus d'attribut ✦", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_INK_DARK, 12, Enum.TextXAlignment.Center, true)
	attrTagLbl.ZIndex = 64

	local setTagLbl = Theme.makeLabel(attrCard, "", UDim2.new(1, -178, 0, 26), UDim2.fromOffset(172, 8), Theme.COL_GREEN_DARK, 11, Enum.TextXAlignment.Right, true)
	setTagLbl.ZIndex = 64

	local attrScroll = Instance.new("ScrollingFrame")
	attrScroll.Position = UDim2.fromOffset(10, 38)
	attrScroll.Size = UDim2.new(1, -20, 1, -44)
	attrScroll.BackgroundTransparency = 1
	attrScroll.BorderSizePixel = 0
	attrScroll.ScrollBarThickness = 4
	attrScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	attrScroll.CanvasSize = UDim2.new()
	attrScroll.ZIndex = 63
	attrScroll.Parent = attrCard
	local attrList = Instance.new("UIListLayout")
	attrList.Padding = UDim.new(0, 3)
	attrList.Parent = attrScroll

	local openEnchantDrawerBtn = Theme.makeButton(artEnchantTab, "Changer d'Enchantement", UDim2.fromOffset(220, 42), UDim2.new(0.5, -110, 0.90, 0), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 14)
	openEnchantDrawerBtn.Name = "OpenEnchantDrawerBtn"
	openEnchantDrawerBtn.ZIndex = 66
	openEnchantDrawerBtn.MouseButton1Click:Connect(function()
		drawerSlotFilter = 0
		refreshBagDrawer()
		enchantBagOverlay.Visible = true
	end)

	-- -------------------------------------------------------------------------
	-- TAB 3: TRANSFORMATION (Catalogue des Artéfacts Peints)
	-- -------------------------------------------------------------------------
	local transScroll = Instance.new("ScrollingFrame")
	transScroll.Size = UDim2.fromScale(1, 1)
	transScroll.BackgroundTransparency = 1
	transScroll.BorderSizePixel = 0
	transScroll.ScrollBarThickness = 5
	transScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	transScroll.CanvasSize = UDim2.new()
	transScroll.ZIndex = 62
	transScroll.Parent = artTransformTab
	local transList = Instance.new("UIListLayout")
	transList.Padding = UDim.new(0, 10)
	transList.Parent = transScroll

	type TransRowUI = {
		btn: TextButton,
		stroke: UIStroke,
		lvLbl: TextLabel,
	}
	local transRows: { [string]: TransRowUI } = {}
	for _, aDef in GameConfig.ARTIFACTS do
		local aid = aDef.id
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, -6, 0, 126)
		card.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
		card.ZIndex = 63
		card.Parent = transScroll
		Theme.addCorner(card, 12)
		local st = Theme.addStroke(card, Theme.COL_WOOD_STROKE, 2)

		local iconBox = Instance.new("Frame")
		iconBox.Position = UDim2.fromOffset(10, 13)
		iconBox.Size = UDim2.fromOffset(100, 100)
		iconBox.ZIndex = 64
		iconBox.Parent = card
		Theme.styleRarityTile(iconBox, Color3.fromHex(aDef.primaryHex), 10, true)
		local im = Instance.new("ImageLabel")
		im.Size = UDim2.fromScale(0.84, 0.84)
		im.Position = UDim2.fromScale(0.08, 0.08)
		im.BackgroundTransparency = 1
		im.Image = (AssetIds.ARTIFACTS and AssetIds.ARTIFACTS[aid]) or AssetIds.UI_ICONS.ArtifactIce
		im.ScaleType = Enum.ScaleType.Fit
		im.ZIndex = 65
		im.Parent = iconBox

		local tName = Theme.makeLabel(card, aDef.name, UDim2.new(1, -126, 0, 24), UDim2.fromOffset(120, 10), Theme.COL_INK_DARK, 15, Enum.TextXAlignment.Left, true)
		tName.ZIndex = 64
		local tLv = Theme.makeLabel(card, `[{aDef.rarity}] · {aDef.passiveName}`, UDim2.new(1, -126, 0, 20), UDim2.fromOffset(120, 34), Theme.COL_INK_MUTED, 12, Enum.TextXAlignment.Left, false)
		tLv.ZIndex = 64
		local tDesc = Theme.makeLabel(card, aDef.passiveDesc, UDim2.new(1, -126, 0, 30), UDim2.fromOffset(120, 52), Theme.COL_INK_DARK, 12, Enum.TextXAlignment.Left, false)
		tDesc.ZIndex = 64

		local eqBtn = Theme.makeButton(card, "Équiper", UDim2.fromOffset(136, 32), UDim2.new(1, -148, 1, -40), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 13)
		eqBtn.ZIndex = 65
		eqBtn.MouseButton1Click:Connect(function()
			selectedArtId = aid
			sendAction("EquipArtifact", aid)
		end)
		transRows[aid] = { btn = eqBtn, stroke = st, lvLbl = tLv }
	end

	-- -------------------------------------------------------------------------
	-- OVERLAY TIROIR / SAC DE RUNES (Forger, Équiper, Améliorer, Recycler)
	-- -------------------------------------------------------------------------
	enchantBagOverlay = Instance.new("Frame")
	enchantBagOverlay.Name = "EnchantBagOverlay"
	enchantBagOverlay.Size = UDim2.fromScale(1, 1)
	enchantBagOverlay.BackgroundColor3 = Color3.fromHex("#120A06")
	enchantBagOverlay.BackgroundTransparency = 0.32
	enchantBagOverlay.Visible = false
	enchantBagOverlay.ZIndex = 74
	enchantBagOverlay.Parent = artBackdrop

	local bagWin = Instance.new("Frame")
	bagWin.AnchorPoint = Vector2.new(0.5, 0.5)
	bagWin.Position = UDim2.fromScale(0.5, 0.5)
	bagWin.Size = UDim2.fromScale(0.92, 0.86)
	bagWin.ZIndex = 75
	bagWin.Parent = enchantBagOverlay
	Theme.styleParchment(bagWin, 14, Theme.COL_WOOD_DARK)
	local bagCon = Instance.new("UISizeConstraint")
	bagCon.MaxSize = Vector2.new(520, 580)
	bagCon.Parent = bagWin

	Theme.makeRibbonHeader(bagWin, "Sac & Atelier de Runes", 79)
	local bagClose = Theme.makeButton(bagWin, "X", UDim2.fromOffset(40, 40), UDim2.new(0.5, -20, 1, -18), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 17)
	bagClose.Name = "BagCloseBtn"
	bagClose.ZIndex = 82
	Theme.addCorner(bagClose, 99)
	bagClose.MouseButton1Click:Connect(function()
		enchantBagOverlay.Visible = false
	end)

	local bagTopBar = Instance.new("Frame")
	bagTopBar.Position = UDim2.fromOffset(14, 34)
	bagTopBar.Size = UDim2.new(1, -28, 0, 40)
	bagTopBar.BackgroundTransparency = 1
	bagTopBar.ZIndex = 76
	bagTopBar.Parent = bagWin

	local bagCurrencyLbl = Theme.makeLabel(bagTopBar, "Pierres : 6   Essence : 160", UDim2.fromScale(0.45, 1), UDim2.new(), Theme.COL_INK_DARK, 12, Enum.TextXAlignment.Left, true)
	bagCurrencyLbl.ZIndex = 76

	local forgeStoneBtn = Theme.makeButton(bagTopBar, "Forger (1 Pierre)", UDim2.fromOffset(108, 34), UDim2.new(0.46, 0, 0, 3), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 11)
	forgeStoneBtn.Name = "ForgeStoneBtn"
	forgeStoneBtn.ZIndex = 77
	forgeStoneBtn.MouseButton1Click:Connect(function()
		local forced = if drawerSlotFilter > 0 then drawerSlotFilter else nil
		sendAction("ForgeEnchantRune", forced, false)
	end)

	local forgeGemBtn = Theme.makeButton(bagTopBar, "40 💎", UDim2.fromOffset(66, 34), UDim2.new(0.69, 0, 0, 3), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 11)
	forgeGemBtn.Name = "ForgeGemBtn"
	forgeGemBtn.ZIndex = 77
	forgeGemBtn.MouseButton1Click:Connect(function()
		local forced = if drawerSlotFilter > 0 then drawerSlotFilter else nil
		sendAction("ForgeEnchantRune", forced, true)
	end)

	local dismantleLowBtn = Theme.makeButton(bagTopBar, "Recycler", UDim2.fromOffset(74, 34), UDim2.new(1, -74, 0, 3), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 11)
	dismantleLowBtn.Name = "DismantleLowBtn"
	dismantleLowBtn.ZIndex = 77
	dismantleLowBtn.MouseButton1Click:Connect(function()
		sendAction("DismantleLowRunes")
	end)

	-- Slot filters row
	local filterRow = Instance.new("Frame")
	filterRow.Position = UDim2.fromOffset(14, 78)
	filterRow.Size = UDim2.new(1, -28, 0, 30)
	filterRow.BackgroundTransparency = 1
	filterRow.ZIndex = 76
	filterRow.Parent = bagWin
	local filterLayout = Instance.new("UIGridLayout")
	filterLayout.CellSize = UDim2.fromScale(0.133, 1)
	filterLayout.CellPadding = UDim2.fromScale(0.011, 0)
	filterLayout.Parent = filterRow

	local filterBtns: { [number]: TextButton } = {}
	for fIdx = 0, 6 do
		local label = if fIdx == 0 then "Tous" else `S{fIdx}`
		local fb = Theme.makeButton(filterRow, label, UDim2.new(), UDim2.new(), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 11)
		fb.ZIndex = 77
		fb.MouseButton1Click:Connect(function()
			drawerSlotFilter = fIdx
			refreshBagDrawer()
		end)
		filterBtns[fIdx] = fb
	end

	-- Inspector Card
	local inspCard = Instance.new("Frame")
	inspCard.Position = UDim2.fromOffset(14, 114)
	inspCard.Size = UDim2.new(1, -28, 0, 148)
	inspCard.ZIndex = 76
	inspCard.Parent = bagWin
	Theme.styleWood(inspCard, 12, Theme.COL_GOLD_MAIN)

	local inspIcon = Instance.new("ImageLabel")
	inspIcon.Position = UDim2.fromOffset(12, 12)
	inspIcon.Size = UDim2.fromOffset(72, 72)
	inspIcon.BackgroundTransparency = 1
	inspIcon.ScaleType = Enum.ScaleType.Fit
	inspIcon.ZIndex = 77
	inspIcon.Parent = inspCard

	local inspTitle = Theme.makeLabel(inspCard, "Sélectionnez une Rune", UDim2.new(1, -104, 0, 22), UDim2.fromOffset(92, 10), Theme.COL_GOLD_LIGHT, 14, Enum.TextXAlignment.Left, true)
	inspTitle.ZIndex = 77
	local inspStats = Theme.makeLabel(inspCard, "", UDim2.new(1, -104, 0, 68), UDim2.fromOffset(92, 32), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Left, false)
	inspStats.TextYAlignment = Enum.TextYAlignment.Top
	inspStats.ZIndex = 77

	local inspEquipBtn = Theme.makeButton(inspCard, "Équiper", UDim2.fromOffset(112, 34), UDim2.fromOffset(12, 104), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 12)
	inspEquipBtn.Name = "RuneEquipBtn"
	inspEquipBtn.ZIndex = 78
	local inspUpBtn = Theme.makeButton(inspCard, "Améliorer", UDim2.fromOffset(152, 34), UDim2.fromOffset(132, 104), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 12)
	inspUpBtn.Name = "RuneUpgradeBtn"
	inspUpBtn.ZIndex = 78
	local inspLockBtn = Theme.makeButton(inspCard, "🔒", UDim2.fromOffset(48, 34), UDim2.fromOffset(292, 104), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 14)
	inspLockBtn.Name = "RuneLockBtn"
	inspLockBtn.ZIndex = 78
	local inspDismBtn = Theme.makeButton(inspCard, "Recycler", UDim2.fromOffset(112, 34), UDim2.new(1, -124, 0, 104), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 12)
	inspDismBtn.Name = "RuneDismantleBtn"
	inspDismBtn.ZIndex = 78

	inspEquipBtn.MouseButton1Click:Connect(function()
		if selectedRuneUid then
			sendAction("EquipEnchantRune", selectedRuneUid)
		end
	end)
	inspUpBtn.MouseButton1Click:Connect(function()
		if selectedRuneUid then
			sendAction("UpgradeEnchantRune", selectedRuneUid)
		end
	end)
	inspLockBtn.MouseButton1Click:Connect(function()
		if selectedRuneUid then
			sendAction("ToggleLockEnchantRune", selectedRuneUid)
		end
	end)
	inspDismBtn.MouseButton1Click:Connect(function()
		if selectedRuneUid then
			sendAction("DismantleEnchantRune", selectedRuneUid)
		end
	end)

	local bagGridScroll = Instance.new("ScrollingFrame")
	bagGridScroll.Position = UDim2.fromOffset(14, 270)
	bagGridScroll.Size = UDim2.new(1, -28, 1, -304)
	bagGridScroll.BackgroundColor3 = Theme.COL_PARCHMENT_CARD
	bagGridScroll.BorderSizePixel = 0
	bagGridScroll.ScrollBarThickness = 5
	bagGridScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	bagGridScroll.CanvasSize = UDim2.new()
	bagGridScroll.ZIndex = 76
	bagGridScroll.Parent = bagWin
	Theme.addCorner(bagGridScroll, 10)
	Theme.addStroke(bagGridScroll, Theme.COL_WOOD_STROKE, 1.5)
	local bagGridPad = Instance.new("UIPadding")
	bagGridPad.PaddingTop = UDim.new(0, 8)
	bagGridPad.PaddingBottom = UDim.new(0, 8)
	bagGridPad.PaddingLeft = UDim.new(0, 8)
	bagGridPad.PaddingRight = UDim.new(0, 8)
	bagGridPad.Parent = bagGridScroll
	local bagGridLayout = Instance.new("UIGridLayout")
	bagGridLayout.CellSize = UDim2.fromOffset(78, 86)
	bagGridLayout.CellPadding = UDim2.fromOffset(8, 8)
	bagGridLayout.Parent = bagGridScroll

	-- -------------------------------------------------------------------------
	-- OVERLAY INFO (i) ENCHANTEMENT & SETS
	-- -------------------------------------------------------------------------
	local infoOverlay = Instance.new("Frame")
	infoOverlay.Name = "EnchantInfoOverlay"
	infoOverlay.Size = UDim2.fromScale(1, 1)
	infoOverlay.BackgroundColor3 = Color3.fromHex("#120A06")
	infoOverlay.BackgroundTransparency = 0.35
	infoOverlay.Visible = false
	infoOverlay.ZIndex = 78
	infoOverlay.Parent = artBackdrop

	local infoWin = Instance.new("Frame")
	infoWin.AnchorPoint = Vector2.new(0.5, 0.5)
	infoWin.Position = UDim2.fromScale(0.5, 0.5)
	infoWin.Size = UDim2.fromScale(0.86, 0.70)
	infoWin.ZIndex = 79
	infoWin.Parent = infoOverlay
	Theme.styleParchment(infoWin, 14, Theme.COL_WOOD_DARK)
	local infoCon = Instance.new("UISizeConstraint")
	infoCon.MaxSize = Vector2.new(460, 470)
	infoCon.Parent = infoWin
	Theme.makeRibbonHeader(infoWin, "Règles & Sets de Runes", 82)
	local infoClose = Theme.makeButton(infoWin, "X", UDim2.fromOffset(38, 38), UDim2.new(0.5, -19, 1, -18), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 16)
	infoClose.ZIndex = 84
	Theme.addCorner(infoClose, 99)
	infoClose.MouseButton1Click:Connect(function()
		infoOverlay.Visible = false
	end)

	local infoLines = {
		"Règles des 6 Emplacements (Temple des Flammes) :",
		"• Slots 1, 2, 3 : stat principale fixe (PV, ATQ, DEF).",
		"• Slots 4, 5, 6 : stat principale aléatoire (Crit, Combo, Contre, Sorts, RES).",
		"• Chaque rune monte jusqu'à +18%/niv. avec 1 à 4 sous-attributs.",
		"",
		"Bonus de Sets actifs sur la Roue :",
	}
	for _, sDef in EnchantConfig.SETS do
		table.insert(infoLines, `• {sDef.name} : {sDef.desc}`)
	end
	local infoBodyLbl = Theme.makeLabel(infoWin, table.concat(infoLines, "\n"), UDim2.new(1, -32, 1, -68), UDim2.fromOffset(16, 40), Theme.COL_INK_DARK, 12, Enum.TextXAlignment.Left, false)
	infoBodyLbl.TextYAlignment = Enum.TextYAlignment.Top
	infoBodyLbl.ZIndex = 80
	enchantInfoBtn.MouseButton1Click:Connect(function()
		infoOverlay.Visible = true
	end)

	-- -------------------------------------------------------------------------
	-- TAB SWITCHING & REFRESH LOGIC
	-- -------------------------------------------------------------------------
	local artTabBtns: { [ArtTabId]: TextButton } = {}
	local TAB_META: { { id: ArtTabId, label: string, title: string } } = {
		{ id = "Upgrade", label = "Amélioration", title = "Amélioration d'Artéfact" },
		{ id = "Enchant", label = "Enchantement", title = "Enchantement d'Artéfact" },
		{ id = "Transform", label = "Transformation", title = "Transformation d'Artéfact" },
	}

	local function applyTabVisuals()
		artUpgradeTab.Visible = activeArtTab == "Upgrade"
		artEnchantTab.Visible = activeArtTab == "Enchant"
		artTransformTab.Visible = activeArtTab == "Transform"
		for _, meta in TAB_META do
			local b = artTabBtns[meta.id]
			local isSel = activeArtTab == meta.id
			if isSel and artRibbonLbl then
				artRibbonLbl.Text = meta.title
			end
			if b then
				local g = b:FindFirstChildOfClass("UIGradient")
				if g then
					g.Color = if isSel then ColorSequence.new(Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK) else ColorSequence.new(Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT)
				end
				b.TextColor3 = Theme.COL_CREAM_TEXT
			end
		end
	end

	for _, meta in TAB_META do
		local b = Theme.makeButton(artTabBar, meta.label, UDim2.new(), UDim2.new(), Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, Theme.COL_WOOD_DARK, 12)
		b.Name = `ArtTab_{meta.id}`
		b.ZIndex = 66
		b.MouseButton1Click:Connect(function()
			activeArtTab = meta.id
			applyTabVisuals()
		end)
		artTabBtns[meta.id] = b
	end
	applyTabVisuals()

	refreshBagDrawer = function()
		if not latestState then
			return
		end
		local enc = latestState.profile.enchant
		bagCurrencyLbl.Text = `Pierres : {enc.sealStones}   Essence : {enc.essence}   ({#enc.bag}/{EnchantConfig.MAX_BAG})`

		for fIdx, fb in filterBtns do
			local isSel = drawerSlotFilter == fIdx
			local g = fb:FindFirstChildOfClass("UIGradient")
			if g then
				g.Color = if isSel then ColorSequence.new(Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK) else ColorSequence.new(Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT)
			end
			fb.TextColor3 = Theme.COL_CREAM_TEXT
		end

		for _, ch in bagGridScroll:GetChildren() do
			if not ch:IsA("UIGridLayout") then
				ch:Destroy()
			end
		end

		local filtered: { Types.RuneItem } = {}
		for _, r in enc.bag do
			if drawerSlotFilter == 0 or r.slot == drawerSlotFilter then
				table.insert(filtered, r)
			end
		end

		local selRune: Types.RuneItem? = nil
		for _, r in filtered do
			if r.uid == selectedRuneUid then
				selRune = r
				break
			end
		end
		if not selRune and #filtered > 0 then
			selRune = filtered[1]
			selectedRuneUid = filtered[1].uid
		end

		for _, r in filtered do
			local rInfo = EnchantConfig.RARITIES[r.rarity] or EnchantConfig.RARITIES.Green
			local sDef = EnchantConfig.getSetDef(r.setId)
			local isEq = enc.equipped[tostring(r.slot)] == r.uid
			local isSel = selRune ~= nil and selRune.uid == r.uid

			local cell = Instance.new("TextButton")
			cell.Name = `RuneCell_{r.uid}`
			cell.Text = ""
			cell.AutoButtonColor = false
			cell.ZIndex = 77
			cell.Parent = bagGridScroll
			local st = Theme.styleRarityTile(cell, Color3.fromHex(rInfo.hex), 8, true)
			if isSel then
				st.Color = Theme.COL_GOLD_LIGHT
				st.Thickness = 3
			elseif isEq then
				st.Color = Theme.COL_GREEN_LIGHT
				st.Thickness = 2.6
			end

			local rim = Instance.new("ImageLabel")
			rim.AnchorPoint = Vector2.new(0.5, 0)
			rim.Position = UDim2.new(0.5, 0, 0, 6)
			rim.Size = UDim2.fromOffset(48, 48)
			rim.BackgroundTransparency = 1
			rim.Image = RUNE_ART_BY_RARITY[r.rarity] or AssetIds.ENCHANT.RuneGreen
			rim.ScaleType = Enum.ScaleType.Fit
			rim.ZIndex = 78
			rim.Parent = cell

			local slotTag = Theme.makeLabel(cell, `S{r.slot} · Lv.{r.level}`, UDim2.new(1, -6, 0, 14), UDim2.fromOffset(3, 55), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
			slotTag.ZIndex = 79
			Theme.addTextOutline(slotTag, Theme.COL_WOOD_DARK, 1.5)

			local setLine = Theme.makeLabel(cell, if isEq then `✓ {sDef.shortTag}` else sDef.shortTag, UDim2.new(1, -6, 0, 14), UDim2.fromOffset(3, 69), if isEq then Theme.COL_GREEN_LIGHT else Theme.COL_GOLD_LIGHT, 10, Enum.TextXAlignment.Center, false)
			setLine.ZIndex = 79

			cell.MouseButton1Click:Connect(function()
				selectedRuneUid = r.uid
				refreshBagDrawer()
			end)
		end

		if selRune then
			local rInfo = EnchantConfig.RARITIES[selRune.rarity] or EnchantConfig.RARITIES.Green
			local sDef = EnchantConfig.getSetDef(selRune.setId)
			local mMeta = EnchantConfig.STAT_META[selRune.mainKey]
			local isEq = enc.equipped[tostring(selRune.slot)] == selRune.uid
			inspIcon.Image = RUNE_ART_BY_RARITY[selRune.rarity] or AssetIds.ENCHANT.RuneGreen
			inspTitle.Text = `Slot {selRune.slot} · {rInfo.label} Lv.{selRune.level}/{rInfo.maxLevel} [{sDef.name}]`
			local subLines = {
				`Principal : {mMeta.label} {EnchantConfig.formatStatValue(selRune.mainKey, selRune.mainValue)}`,
			}
			for _, sub in selRune.subs do
				local sm = EnchantConfig.STAT_META[sub.key]
				table.insert(subLines, `  • {sm.label} {EnchantConfig.formatStatValue(sub.key, sub.value)}`)
			end
			inspStats.Text = table.concat(subLines, "\n")
			inspEquipBtn.Text = if isEq then "Retirer" else "Équiper"
			local upCost = EnchantConfig.getUpgradeCost(selRune.level)
			inspUpBtn.Text = if selRune.level >= rInfo.maxLevel then "Niveau Max" else `Amél. ({upCost} Ess.)`
			inspLockBtn.Text = if selRune.locked then "🔒" else "🔓"
			inspDismBtn.Text = `+{EnchantConfig.getDismantleEssence(selRune)} Ess.`
		else
			inspIcon.Image = ""
			inspTitle.Text = "Aucune rune dans ce filtre"
			inspStats.Text = "Cliquez sur Forger (1 Pierre) pour créer une rune du Temple des Flammes."
		end
	end

	local function refreshArtifactModal(state: Types.ClientStateSnapshot)
		local p = state.profile
		local aDef = GameConfig.getArtifactDef(selectedArtId) or GameConfig.ARTIFACTS[1]
		selectedArtId = aDef.id
		local prog = p.ownedArtifacts[aDef.id]
		local lv = if prog then prog.level else 1
		local isOwned = prog ~= nil
		local isEq = p.equippedArtifact == aDef.id

		-- Update Upgrade Tab
		artNameLbl.Text = aDef.name
		artImg.Image = (AssetIds.ARTIFACTS and AssetIds.ARTIFACTS[aDef.id]) or AssetIds.UI_ICONS.ArtifactIce
		artEquipBtn.Text = if isEq then "Équipé ✓" elseif isOwned then "Équiper" else `Débloquer {aDef.unlockCostGems} 💎`

		local curPct = aDef.baseStatPct + (lv - 1) * aDef.perLevelStatPct
		local nxtPct = curPct + aDef.perLevelStatPct
		local curPass = aDef.passiveBase + math.floor((lv - 1) / 5) * aDef.passivePer5Lv
		local nxtPass = aDef.passiveBase + math.floor(lv / 5) * aDef.passivePer5Lv
		artPassiveLbl.Text = `Passif : {aDef.passiveName} (+{curPass}% >> +{nxtPass}%)\n{aDef.passiveDesc}`
		artNumbersLbl.Text = table.concat({
			`Niveau :  {lv}  >>  {lv + 1}`,
			`Bonus PV :  +{curPct}%  >>  +{nxtPct}%`,
			`Bonus ATQ :  +{curPct}%  >>  +{nxtPct}%`,
			`Bonus DEF :  +{curPct}%  >>  +{nxtPct}%`,
		}, "\n")

		local cost = GameConfig.getArtifactHammerCost(lv)
		artHammersLbl.Text = `Marteaux : {Theme.formatNum(p.hammers)}  /  Coût niv. {lv + 1} : {cost}`

		-- Update Transform Tab
		for _, td in GameConfig.ARTIFACTS do
			local row = transRows[td.id]
			if row then
				local tProg = p.ownedArtifacts[td.id]
				local tEq = p.equippedArtifact == td.id
				row.stroke.Color = if tEq then Theme.COL_GOLD_LIGHT else Theme.COL_WOOD_STROKE
				row.stroke.Thickness = if tEq then 3 else 2
				row.lvLbl.Text = if tProg then `[{td.rarity}] Niv.{tProg.level} · {td.passiveName}` else `[{td.rarity}] Verrouillé · {td.passiveName}`
				row.btn.Text = if tEq then "Équipé ✓" elseif tProg then "Équiper" else `Débloquer {td.unlockCostGems} 💎`
			end
		end

		-- Update Enchantment Wheel Tab (IMG_4932)
		local enc = p.enchant
		resPillLbl.Text = `Pierres: {enc.sealStones}  |  Essence: {enc.essence}`
		local byUid: { [string]: Types.RuneItem } = {}
		for _, item in enc.bag do
			byUid[item.uid] = item
		end
		for sIdx = 1, 6 do
			local pUI = petalUIs[sIdx]
			local uid = enc.equipped[tostring(sIdx)]
			local rune = if uid then byUid[uid] else nil
			if rune then
				pUI.icon.Image = RUNE_ART_BY_RARITY[rune.rarity] or AssetIds.ENCHANT.RuneGreen
				pUI.icon.Visible = true
				pUI.plusLbl.Visible = false
				pUI.lvTag.Text = `Lv.{rune.level}`
			else
				pUI.icon.Visible = false
				pUI.plusLbl.Visible = true
				pUI.lvTag.Text = ""
			end
		end

		local computed = EnchantConfig.computeBonuses(enc)
		if #computed.activeSets > 0 then
			local setParts = {}
			for _, as in computed.activeSets do
				table.insert(setParts, `{as.def.shortTag} ({as.count}) +{as.bonusPct}%`)
			end
			setTagLbl.Text = table.concat(setParts, " · ")
		else
			setTagLbl.Text = "2/4 runes mêmes sets : +5% / +15%"
		end

		for _, ch in attrScroll:GetChildren() do
			if not ch:IsA("UIListLayout") then
				ch:Destroy()
			end
		end
		if #computed.displayLines == 0 then
			local emptyLbl = Theme.makeLabel(attrScroll, "Aucune rune équipée sur la Roue.", UDim2.new(1, 0, 0, 24), UDim2.new(), Theme.COL_INK_MUTED, 12, Enum.TextXAlignment.Center, false)
			emptyLbl.ZIndex = 64
		else
			for idx, dl in computed.displayLines do
				local rRow = Instance.new("Frame")
				rRow.Size = UDim2.new(1, -6, 0, 24)
				rRow.BackgroundColor3 = if idx % 2 == 1 then Theme.COL_PARCHMENT_BOT else Theme.COL_PARCHMENT_TOP
				rRow.BackgroundTransparency = if idx % 2 == 1 then 0.35 else 1
				rRow.BorderSizePixel = 0
				rRow.ZIndex = 64
				rRow.Parent = attrScroll
				Theme.addCorner(rRow, 5)
				local lLbl = Theme.makeLabel(rRow, dl.label, UDim2.new(0.66, -8, 1, 0), UDim2.fromOffset(8, 0), Theme.COL_INK_MUTED, 12, Enum.TextXAlignment.Left, false)
				lLbl.ZIndex = 65
				local vLbl = Theme.makeLabel(rRow, dl.valueText, UDim2.new(0.34, -8, 1, 0), UDim2.fromScale(0.66, 0), Theme.COL_INK_DARK, 12, Enum.TextXAlignment.Right, true)
				vLbl.ZIndex = 65
			end
		end

		if enchantBagOverlay.Visible then
			refreshBagDrawer()
		end
	end

	artClose.MouseButton1Click:Connect(function()
		enchantBagOverlay.Visible = false
		infoOverlay.Visible = false
		artBackdrop.Visible = false
		ModalManager.notifyClosed("Artifact")
	end)

	-- =========================================================================
	-- 3. FICHE STATS DÉTAILLÉES MODAL (i)
	-- =========================================================================
	local stBackdrop: Frame
	stBackdrop = ModalManager.makeDismissBackdrop(parentGui, "StatsSheetBackdrop", 60, Color3.fromHex("#1A110B"), 0.42, function()
		stBackdrop.Visible = false
		ModalManager.notifyClosed("Stats")
	end)

	local stWin = Instance.new("Frame")
	stWin.AnchorPoint = Vector2.new(0.5, 0.5)
	stWin.Position = UDim2.fromScale(0.5, 0.5)
	stWin.Size = UDim2.fromScale(0.88, 0.78)
	stWin.Active = true
	stWin.ZIndex = 61
	stWin.Parent = stBackdrop
	Theme.styleParchment(stWin, 14, Theme.COL_WOOD_DARK)
	local stConstraint = Instance.new("UISizeConstraint")
	stConstraint.MaxSize = Vector2.new(480, 540)
	stConstraint.Parent = stWin

	Theme.makeRibbonHeader(stWin, "Attributs du Héros", 65)
	local stClose = Theme.makeButton(stWin, "X", UDim2.fromOffset(42, 42), UDim2.new(0.5, -21, 1, -20), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 18)
	stClose.ZIndex = 68
	Theme.addCorner(stClose, 99)
	stClose.MouseButton1Click:Connect(function()
		stBackdrop.Visible = false
		ModalManager.notifyClosed("Stats")
	end)

	local stScroll = Instance.new("ScrollingFrame")
	stScroll.Position = UDim2.fromOffset(18, 42)
	stScroll.Size = UDim2.new(1, -36, 1, -76)
	stScroll.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
	stScroll.BorderSizePixel = 0
	stScroll.ScrollBarThickness = 5
	stScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	stScroll.CanvasSize = UDim2.new()
	stScroll.ZIndex = 62
	stScroll.Parent = stWin
	Theme.addCorner(stScroll, 12)
	Theme.addStroke(stScroll, Theme.COL_WOOD_STROKE, 1.8)
	local stLbl = Theme.makeLabel(stScroll, "", UDim2.new(1, -24, 0, 440), UDim2.fromOffset(12, 12), Theme.COL_INK_DARK, 14, Enum.TextXAlignment.Left, false)
	stLbl.TextYAlignment = Enum.TextYAlignment.Top
	stLbl.ZIndex = 63

	local function refreshStatsModal(state: Types.ClientStateSnapshot)
		local p = state.profile
		local s = state.stats
		local cls = GameConfig.getClassDef(p.heroClass or "novice")
		stLbl.Text = table.concat({
			`Classe : {cls.name} (Niv.{p.level})`,
			`Puissance Totale : {Theme.formatNum(s.power)} PWR`,
			``,
			`ATQ : {Theme.formatNum(s.atk)}`,
			`PV Max : {Theme.formatNum(s.maxHp)}`,
			`DEF : {Theme.formatNum(s.def)}`,
			`Vitesse d'ATQ : {string.format("%.2fx", s.atkSpeed)}`,
			``,
			`Taux Critique : {string.format("%.1f%%", s.critPct)}  (Dégâts x{string.format("%.2f", s.critDmgMult)})`,
			`Combo : {string.format("%.1f%%", s.comboPct)}`,
			`Contre-attaque : {string.format("%.1f%%", s.counterPct)}`,
			`Évasion / Esquive : {string.format("%.1f%%", s.dodgePct)}`,
			`Étourdissement : {string.format("%.1f%%", s.stunPct)}`,
			`Régénération : {string.format("%.1f%%/tick", s.regenPct)}`,
			``,
			`Multiplicateur Sorts : x{string.format("%.2f", s.skillMult)}`,
			`Multiplicateur Or : x{string.format("%.2f", s.goldMult)}`,
			`Possession Acolytes : +{state.ownedPetsBonusPct}%`,
			`Possession Sorts : +{state.ownedSkillsBonusPct}%`,
		}, "\n")
	end

	ModalManager.register("Wardrobe", function()
		wdBackdrop.Visible = false
	end)
	ModalManager.register("Artifact", function()
		enchantBagOverlay.Visible = false
		infoOverlay.Visible = false
		artBackdrop.Visible = false
	end)
	ModalManager.register("Stats", function()
		stBackdrop.Visible = false
	end)

	return {
		openWardrobe = function()
			ModalManager.openExclusive("Wardrobe")
			if latestState then
				refreshWardrobe(latestState)
			end
			wdBackdrop.Visible = true
		end,
		openArtifact = function()
			ModalManager.openExclusive("Artifact")
			if latestState then
				if latestState.profile.equippedArtifact then
					selectedArtId = latestState.profile.equippedArtifact
				end
				refreshArtifactModal(latestState)
			end
			artBackdrop.Visible = true
		end,
		openStats = function()
			ModalManager.openExclusive("Stats")
			if latestState then
				refreshStatsModal(latestState)
			end
			stBackdrop.Visible = true
		end,
		update = function(state: Types.ClientStateSnapshot)
			latestState = state
			if wdBackdrop.Visible then
				refreshWardrobe(state)
			end
			if artBackdrop.Visible then
				refreshArtifactModal(state)
			end
			if stBackdrop.Visible then
				refreshStatsModal(state)
			end
		end,
	}
end

return WardrobeArtifactUI
