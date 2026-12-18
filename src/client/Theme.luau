--!strict
-- Warm Stylized Fantasy Theme (Legend of Mushroom aesthetic: Cream Parchment, Carved Oak Wood, Antique Gold & Layered Badges)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local AssetIds = require(Shared:WaitForChild("AssetIds") :: ModuleScript)
local AudioFeedback = require(script.Parent.AudioFeedback)

local Theme = {}

Theme.FONT_DISPLAY = Enum.Font.FredokaOne
Theme.FONT_BODY = Enum.Font.GothamBold
Theme.FONT_BODY_MED = Enum.Font.GothamMedium

Theme.COL_PARCHMENT_TOP = Color3.fromHex("#FBF3E0")
Theme.COL_PARCHMENT_BOT = Color3.fromHex("#EEDDC0")
Theme.COL_PARCHMENT_CARD = Color3.fromHex("#E3CFA9")
Theme.COL_WOOD_TOP = Color3.fromHex("#7D4E2D")
Theme.COL_WOOD_BOT = Color3.fromHex("#4D2D18")
Theme.COL_WOOD_DARK = Color3.fromHex("#341C0E")
Theme.COL_WOOD_STROKE = Color3.fromHex("#432413")
Theme.COL_DARK_CARD_TOP = Color3.fromHex("#392215")
Theme.COL_DARK_CARD_BOT = Color3.fromHex("#22130A")
Theme.COL_GOLD_LIGHT = Color3.fromHex("#FFE062")
Theme.COL_GOLD_MAIN = Color3.fromHex("#F5A623")
Theme.COL_GOLD_DARK = Color3.fromHex("#DF8B14")
Theme.COL_GREEN_LIGHT = Color3.fromHex("#7CE038")
Theme.COL_GREEN_DARK = Color3.fromHex("#459D16")
Theme.COL_RED_LIGHT = Color3.fromHex("#EE594C")
Theme.COL_RED_DARK = Color3.fromHex("#B72B24")
Theme.COL_BLUE_LIGHT = Color3.fromHex("#50A5F8")
Theme.COL_BLUE_DARK = Color3.fromHex("#2464BD")
Theme.COL_PURPLE_LIGHT = Color3.fromHex("#B86CFF")
Theme.COL_PURPLE_DARK = Color3.fromHex("#7026C2")
Theme.COL_CYAN_LIGHT = Color3.fromHex("#38BDF8")
Theme.COL_INK_DARK = Color3.fromHex("#3E2516")
Theme.COL_INK_MUTED = Color3.fromHex("#7C5D43")
Theme.COL_CREAM_TEXT = Color3.fromHex("#FFFDF5")

function Theme.addCorner(parent: Instance, radius: number?): UICorner
	local existing = parent:FindFirstChildOfClass("UICorner")
	local c = existing or Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 8)
	c.Parent = parent
	return c
end

function Theme.addStroke(parent: Instance, color: Color3, thickness: number?): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 2
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

function Theme.addTextOutline(lbl: TextLabel | TextButton, color: Color3?, thickness: number?): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color or Theme.COL_WOOD_DARK
	s.Thickness = thickness or 1.8
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	s.Parent = lbl
	return s
end

function Theme.addGradient(parent: Instance, cTop: Color3, cBot: Color3, rotation: number?): UIGradient
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(cTop, cBot)
	g.Rotation = rotation or 90
	g.Parent = parent
	return g
end

function Theme.addGloss(parent: GuiObject, radius: number?)
	local old = parent:FindFirstChild("_Gloss")
	if old then
		old:Destroy()
	end
	local gloss = Instance.new("Frame")
	gloss.Name = "_Gloss"
	gloss.Position = UDim2.fromOffset(3, 2)
	gloss.Size = UDim2.new(1, -6, 0.40, 0)
	gloss.BackgroundColor3 = Color3.new(1, 1, 1)
	gloss.BackgroundTransparency = 0.84
	gloss.BorderSizePixel = 0
	gloss.ZIndex = parent.ZIndex
	gloss.Parent = parent
	Theme.addCorner(gloss, math.max(3, (radius or 8) - 2))
end

function Theme.styleRarityTile(card: GuiObject, rarityColor: Color3, radius: number?, hasItem: boolean?): UIStroke
	for _, ch in card:GetChildren() do
		if ch:IsA("UIGradient") or ch:IsA("UIStroke") or ch:IsA("UICorner") or ch.Name == "_Bevel" or ch.Name == "_Gloss" or ch.Name == "_InnerRim" or ch.Name == "_RarityFrame" then
			ch:Destroy()
		end
	end
	local rad = radius or 7
	Theme.addCorner(card, rad)
	if hasItem ~= false then
		local topCol = rarityColor:Lerp(Color3.new(1, 1, 1), 0.34)
		local botCol = rarityColor:Lerp(Color3.fromHex("#2B1A12"), 0.14)
		card.BackgroundColor3 = Color3.new(1, 1, 1)
		card.BackgroundTransparency = 0
		Theme.addGradient(card, topCol, botCol, 90)
		Theme.addGloss(card, rad)
		local rim = Instance.new("Frame")
		rim.Name = "_InnerRim"
		rim.Position = UDim2.fromOffset(3, 3)
		rim.Size = UDim2.new(1, -6, 1, -6)
		rim.BackgroundTransparency = 1
		rim.ZIndex = card.ZIndex
		rim.Parent = card
		Theme.addCorner(rim, math.max(3, rad - 2))
		Theme.addStroke(rim, Color3.new(1, 1, 1), 1.1).Transparency = 0.52
		return Theme.addStroke(card, rarityColor:Lerp(Color3.new(1, 1, 1), 0.55), 2.2)
	else
		card.BackgroundColor3 = Color3.new(1, 1, 1)
		card.BackgroundTransparency = 0
		Theme.addGradient(card, Color3.fromHex("#E8D7B8"), Color3.fromHex("#DECAA2"), 90)
		return Theme.addStroke(card, Color3.fromHex("#C2A67A"), 1.4)
	end
end

function Theme.applySliceSkin(
	frame: GuiObject,
	assetId: string,
	sliceCenter: Rect,
	sliceScale: number?,
	tint: Color3?,
	transparency: number?
): ImageLabel?
	local old = frame:FindFirstChild("_SliceSkin")
	if old then
		old:Destroy()
	end
	if assetId == "" then
		return nil
	end
	local skin = Instance.new("ImageLabel")
	skin.Name = "_SliceSkin"
	skin.Size = UDim2.fromScale(1, 1)
	skin.BackgroundTransparency = 1
	skin.Image = assetId
	skin.ScaleType = Enum.ScaleType.Slice
	skin.SliceCenter = sliceCenter
	skin.SliceScale = sliceScale or 0.45
	skin.ImageColor3 = tint or Color3.new(1, 1, 1)
	skin.ImageTransparency = transparency or 0
	skin.ZIndex = 0
	skin.Parent = frame
	return skin
end

function Theme.styleParchment(frame: GuiObject, radius: number?, strokeColor: Color3?): UIStroke
	for _, ch in frame:GetChildren() do
		if ch:IsA("UIGradient") or ch:IsA("UIStroke") or ch:IsA("UICorner") or ch.Name == "_SliceSkin" or ch.Name == "_InnerRim" then
			ch:Destroy()
		end
	end
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	frame.BackgroundTransparency = 0
	local rad = radius or 12
	Theme.addCorner(frame, rad)
	Theme.addGradient(frame, Theme.COL_PARCHMENT_TOP, Theme.COL_PARCHMENT_BOT, 90)
	if AssetIds.LOM_KIT and AssetIds.LOM_KIT.ParchmentPanel and AssetIds.LOM_KIT.ParchmentPanel ~= "" then
		local skin = Theme.applySliceSkin(frame, AssetIds.LOM_KIT.ParchmentPanel, Rect.new(56, 56, 456, 456), 0.42, nil, 0)
		if skin then
			Theme.addCorner(skin, rad)
		end
	end
	return Theme.addStroke(frame, strokeColor or Theme.COL_WOOD_STROKE, 2.5)
end

function Theme.styleWoodPlanks(frame: GuiObject, radius: number?, strokeColor: Color3?): UIStroke
	for _, ch in frame:GetChildren() do
		if ch:IsA("UIGradient") or ch:IsA("UIStroke") or ch:IsA("UICorner") or ch.Name == "_SliceSkin" or ch.Name == "_InnerRim" then
			ch:Destroy()
		end
	end
	frame.BackgroundColor3 = Color3.fromHex("#4E2E1A")
	frame.BackgroundTransparency = 0
	local rad = radius or 14
	Theme.addCorner(frame, rad)
	if AssetIds.LOM_KIT and AssetIds.LOM_KIT.WoodPlanks and AssetIds.LOM_KIT.WoodPlanks ~= "" then
		local skin = Theme.applySliceSkin(frame, AssetIds.LOM_KIT.WoodPlanks, Rect.new(72, 72, 440, 440), 0.45, nil, 0)
		if skin then
			Theme.addCorner(skin, rad)
		end
	else
		Theme.addGradient(frame, Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, 90)
	end
	return Theme.addStroke(frame, strokeColor or Theme.COL_WOOD_DARK, 2.5)
end

function Theme.styleWood(frame: GuiObject, radius: number?, strokeColor: Color3?): UIStroke
	for _, ch in frame:GetChildren() do
		if ch:IsA("UIGradient") or ch:IsA("UIStroke") or ch:IsA("UICorner") or ch.Name == "_SliceSkin" or ch.Name == "_InnerRim" then
			ch:Destroy()
		end
	end
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	frame.BackgroundTransparency = 0
	Theme.addCorner(frame, radius or 10)
	Theme.addGradient(frame, Theme.COL_WOOD_TOP, Theme.COL_WOOD_BOT, 90)
	return Theme.addStroke(frame, strokeColor or Theme.COL_WOOD_DARK, 2.5)
end

function Theme.styleDarkCard(frame: GuiObject, radius: number?, accentColor: Color3?): UIStroke
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	Theme.addCorner(frame, radius or 12)
	Theme.addGradient(frame, Theme.COL_DARK_CARD_TOP, Theme.COL_DARK_CARD_BOT, 90)
	return Theme.addStroke(frame, accentColor or Theme.COL_GOLD_DARK, 2.2)
end

function Theme.makePillBadge(parent: Instance, text: string, bgColor: Color3, pos: UDim2, size: UDim2?): Frame
	local pill = Instance.new("Frame")
	pill.Position = pos
	pill.Size = size or UDim2.fromOffset(78, 20)
	pill.BackgroundColor3 = bgColor
	pill.ZIndex = (if parent:IsA("GuiObject") then parent.ZIndex else 10) + 3
	pill.Parent = parent
	Theme.addCorner(pill, 99)
	Theme.addStroke(pill, Theme.COL_WOOD_DARK, 1.4)
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.Font = Theme.FONT_DISPLAY
	lbl.Text = text
	lbl.TextColor3 = Theme.COL_CREAM_TEXT
	lbl.TextSize = 10
	lbl.ZIndex = pill.ZIndex + 1
	lbl.Parent = pill
	Theme.addTextOutline(lbl, Theme.COL_WOOD_DARK, 1.3)
	return pill
end

function Theme.makeLabel(
	parent: Instance,
	text: string,
	size: UDim2,
	pos: UDim2,
	color: Color3?,
	textSize: number?,
	align: Enum.TextXAlignment?,
	isDisplay: boolean?
): TextLabel
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Size = size
	lbl.Position = pos
	lbl.Font = if isDisplay then Theme.FONT_DISPLAY else Theme.FONT_BODY
	lbl.Text = text
	lbl.TextColor3 = color or Theme.COL_INK_DARK
	lbl.TextSize = textSize or 14
	lbl.TextXAlignment = align or Enum.TextXAlignment.Center
	lbl.TextWrapped = true
	lbl.Parent = parent
	return lbl
end

function Theme.makeButton(
	parent: Instance,
	text: string,
	size: UDim2,
	pos: UDim2,
	cTop: Color3,
	cBot: Color3,
	strokeCol: Color3?,
	textSize: number?
): TextButton
	local btn = Instance.new("TextButton")
	btn.Size = size
	btn.Position = pos
	btn.BackgroundColor3 = Color3.new(1, 1, 1)
	btn.BackgroundTransparency = 0
	btn.BorderSizePixel = 0
	btn.Font = Theme.FONT_DISPLAY
	btn.Text = text
	btn.TextColor3 = Theme.COL_CREAM_TEXT
	btn.TextSize = textSize or 14
	btn.TextTransparency = 1
	btn.TextStrokeTransparency = 1
	btn.AutoButtonColor = false
	btn.Parent = parent
	Theme.addCorner(btn, 10)
	Theme.addGradient(btn, cTop, cBot, 90)
	Theme.addGloss(btn, 10)
	local lip = Instance.new("Frame")
	lip.Name = "_Bevel"
	lip.Position = UDim2.new(0, 2, 1, -4)
	lip.Size = UDim2.new(1, -4, 0, 3)
	lip.BackgroundColor3 = cBot:Lerp(Color3.new(0, 0, 0), 0.48)
	lip.BackgroundTransparency = 0.25
	lip.BorderSizePixel = 0
	lip.ZIndex = btn.ZIndex
	lip.Parent = btn
	Theme.addCorner(lip, 4)
	Theme.addStroke(btn, strokeCol or Theme.COL_WOOD_DARK, 2.2)

	local sz = textSize or 14
	-- Isolate label from btn's UIGradient so gradient never darkens or tints button text
	local lbl = Instance.new("TextLabel")
	lbl.Name = "_BtnLabel"
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Font = btn.Font
	lbl.Text = text
	lbl.TextColor3 = btn.TextColor3
	lbl.TextSize = sz
	lbl.TextWrapped = true
	lbl.ZIndex = btn.ZIndex + 2
	lbl.Parent = btn
	Theme.addTextOutline(lbl, Theme.COL_WOOD_DARK, if sz <= 14 then 1.1 else 1.35)

	btn:GetPropertyChangedSignal("Text"):Connect(function()
		lbl.Text = btn.Text
	end)
	btn:GetPropertyChangedSignal("TextColor3"):Connect(function()
		lbl.TextColor3 = btn.TextColor3
	end)
	btn:GetPropertyChangedSignal("TextSize"):Connect(function()
		lbl.TextSize = btn.TextSize
	end)
	btn:GetPropertyChangedSignal("TextScaled"):Connect(function()
		lbl.TextScaled = btn.TextScaled
	end)
	btn:GetPropertyChangedSignal("Font"):Connect(function()
		lbl.Font = btn.Font
	end)
	btn:GetPropertyChangedSignal("ZIndex"):Connect(function()
		lbl.ZIndex = btn.ZIndex + 2
		lip.ZIndex = btn.ZIndex
	end)
	btn.ChildAdded:Connect(function(ch: Instance)
		if ch:IsA("UITextSizeConstraint") and not lbl:FindFirstChildOfClass("UITextSizeConstraint") then
			local clone = ch:Clone()
			clone.Parent = lbl
		end
	end)

	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(size.X.Scale, size.X.Offset + 2, size.Y.Scale, size.Y.Offset + 2),
		}):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12), { Size = size }):Play()
	end)
	btn.MouseButton1Down:Connect(function()
		AudioFeedback.play("Click")
		TweenService:Create(btn, TweenInfo.new(0.06), { Size = UDim2.new(size.X.Scale, size.X.Offset - 2, size.Y.Scale, size.Y.Offset - 2) }):Play()
	end)
	btn.MouseButton1Up:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = size }):Play()
	end)
	return btn
end

function Theme.setDarkButtonText(btn: TextButton, isDark: boolean?)
	local useDark = isDark ~= false
	btn.TextColor3 = if useDark then Theme.COL_WOOD_DARK else Theme.COL_CREAM_TEXT
	local lbl = btn:FindFirstChild("_BtnLabel")
	if lbl and lbl:IsA("TextLabel") then
		lbl.TextColor3 = btn.TextColor3
		for _, ch in lbl:GetChildren() do
			if ch:IsA("UIStroke") and ch.ApplyStrokeMode == Enum.ApplyStrokeMode.Contextual then
				ch.Enabled = not useDark
			end
		end
	else
		btn.TextStrokeTransparency = if useDark then 1 else 0.55
		for _, ch in btn:GetChildren() do
			if ch:IsA("UIStroke") and ch.ApplyStrokeMode == Enum.ApplyStrokeMode.Contextual then
				ch.Enabled = not useDark
			end
		end
	end
end

function Theme.makeRobuxButton(
	parent: Instance,
	priceText: string,
	size: UDim2,
	pos: UDim2,
	isOwned: boolean?,
	ownedText: string?,
	useGold: boolean?,
	textSize: number?
): TextButton
	local cTop = if isOwned
		then Theme.COL_WOOD_TOP
		elseif useGold then Color3.fromHex("#FFD447")
		else Color3.fromHex("#5AD44E")
	local cBot = if isOwned
		then Theme.COL_WOOD_BOT
		elseif useGold then Color3.fromHex("#D48414")
		else Color3.fromHex("#2A8C2E")

	local btn = Theme.makeButton(parent, if isOwned then (ownedText or "ACTIF ✓") else "", size, pos, cTop, cBot, Theme.COL_WOOD_DARK, textSize or 15)
	if not isOwned then
		local row = Instance.new("Frame")
		row.Name = "_RobuxContent"
		row.Size = UDim2.fromScale(1, 1)
		row.BackgroundTransparency = 1
		row.ZIndex = btn.ZIndex + 2
		row.Parent = btn

		local lay = Instance.new("UIListLayout")
		lay.FillDirection = Enum.FillDirection.Horizontal
		lay.HorizontalAlignment = Enum.HorizontalAlignment.Center
		lay.VerticalAlignment = Enum.VerticalAlignment.Center
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Padding = UDim.new(0, 6)
		lay.Parent = row

		local rIcon = Instance.new("ImageLabel")
		rIcon.Name = "_RobuxIcon"
		rIcon.LayoutOrder = 1
		rIcon.Size = UDim2.fromOffset(22, 22)
		rIcon.BackgroundTransparency = 1
		rIcon.Image = (AssetIds.SHOP_UI and AssetIds.SHOP_UI.RobuxIcon) or ""
		rIcon.ScaleType = Enum.ScaleType.Fit
		rIcon.ZIndex = btn.ZIndex + 3
		rIcon.Parent = row

		local sz = textSize or 15
		local pLbl = Theme.makeLabel(row, priceText, UDim2.fromOffset(58, 24), UDim2.new(), if useGold then Theme.COL_WOOD_DARK else Theme.COL_CREAM_TEXT, sz, Enum.TextXAlignment.Left, true)
		pLbl.LayoutOrder = 2
		pLbl.AutomaticSize = Enum.AutomaticSize.X
		pLbl.Size = UDim2.fromOffset(0, 24)
		pLbl.ZIndex = btn.ZIndex + 3
		if not useGold then
			Theme.addTextOutline(pLbl, Theme.COL_WOOD_DARK, 1.2)
		end

		btn:GetPropertyChangedSignal("ZIndex"):Connect(function()
			row.ZIndex = btn.ZIndex + 2
			rIcon.ZIndex = btn.ZIndex + 3
			pLbl.ZIndex = btn.ZIndex + 3
		end)
	end
	return btn
end

function Theme.makeRibbonHeader(parent: Instance, titleText: string, zIndex: number?): Frame
	local z = zIndex or 45
	local holder = Instance.new("Frame")
	holder.Name = "RibbonHeader"
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.new(0.5, 0, 0, 4)
	holder.Size = UDim2.fromOffset(310, 48)
	holder.BackgroundTransparency = 1
	holder.ZIndex = z
	holder.Parent = parent

	if AssetIds.UI_FRAMES and AssetIds.UI_FRAMES.RedRibbon and AssetIds.UI_FRAMES.RedRibbon ~= "" then
		local img = Instance.new("ImageLabel")
		img.Size = UDim2.fromScale(1, 1)
		img.BackgroundTransparency = 1
		img.Image = AssetIds.UI_FRAMES.RedRibbon
		img.ScaleType = Enum.ScaleType.Stretch
		img.ZIndex = z
		img.Parent = holder
	else
		Theme.styleWood(holder, 10, Theme.COL_GOLD_MAIN)
	end

	local lbl = Theme.makeLabel(holder, titleText, UDim2.fromScale(0.68, 0.62), UDim2.fromScale(0.16, 0.16), Theme.COL_GOLD_LIGHT, 18, Enum.TextXAlignment.Center, true)
	lbl.ZIndex = z + 2
	Theme.addTextOutline(lbl, Theme.COL_WOOD_DARK, 2.2)
	return holder
end

function Theme.makeGearSlotTile(
	parent: Instance,
	slot: string,
	item: any?,
	defaultLabel: string,
	zBase: number,
	onClick: () -> ()
): { card: TextButton, stroke: UIStroke, lvlBadge: TextLabel, slotLbl: TextLabel, iconImg: ImageLabel }
	local card = Instance.new("TextButton")
	card.Name = `Gear_{slot}`
	card.BackgroundColor3 = Theme.COL_PARCHMENT_CARD
	card.Text = ""
	card.AutoButtonColor = false
	card.ZIndex = zBase
	card.Parent = parent
	Theme.addCorner(card, 9)
	local stroke = Theme.addStroke(card, Theme.COL_WOOD_STROKE, 2)

	local iconImg = Instance.new("ImageLabel")
	iconImg.AnchorPoint = Vector2.new(0.5, 0.5)
	iconImg.Position = UDim2.fromScale(0.5, 0.44)
	iconImg.Size = UDim2.fromScale(0.76, 0.72)
	iconImg.BackgroundTransparency = 1
	iconImg.ScaleType = Enum.ScaleType.Fit
	iconImg.Image = AssetIds.getGearIcon(slot, if item then 3 else 1)
	iconImg.ImageTransparency = if item then 0 else 0.55
	iconImg.ZIndex = zBase + 2
	iconImg.Parent = card

	local lvlBadge = Theme.makeLabel(card, "", UDim2.fromOffset(42, 14), UDim2.new(0.5, -21, 1, -16), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
	lvlBadge.BackgroundColor3 = Theme.COL_WOOD_DARK
	lvlBadge.BackgroundTransparency = 0.18
	lvlBadge.Visible = false
	lvlBadge.ZIndex = zBase + 4
	Theme.addCorner(lvlBadge, 4)

	local slotLbl = Theme.makeLabel(card, defaultLabel, UDim2.new(1, -6, 0, 14), UDim2.new(0, 3, 1, -16), Theme.COL_CREAM_TEXT, 9, Enum.TextXAlignment.Center, true)
	slotLbl.BackgroundColor3 = Theme.COL_WOOD_DARK
	slotLbl.BackgroundTransparency = 0.28
	slotLbl.ZIndex = zBase + 3
	Theme.addCorner(slotLbl, 4)

	card.MouseButton1Click:Connect(onClick)
	return { card = card, stroke = stroke, lvlBadge = lvlBadge, slotLbl = slotLbl, iconImg = iconImg }
end

function Theme.formatNum(n: number): string
	if n >= 1000000000 then
		return string.format("%.1fB", n / 1000000000)
	elseif n >= 1000000 then
		return string.format("%.1fM", n / 1000000)
	elseif n >= 1000 then
		return string.format("%.1fK", n / 1000)
	end
	return tostring(math.floor(n))
end

local function addPiece(parent: Instance, size: UDim2, pos: UDim2, color: Color3, radius: number?, rot: number?): Frame
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Size = size
	f.Position = pos
	f.BackgroundColor3 = color
	f.BorderSizePixel = 0
	if rot then
		f.Rotation = rot
	end
	f.Parent = parent
	if radius and radius > 0 then
		Theme.addCorner(f, radius)
	end
	return f
end

-- Legacy icon wrapper kept for fallback compatibility
function Theme.makeVectorIcon(parent: Instance, kind: string, size: UDim2, pos: UDim2, accent: Color3?): Frame
	local col = accent or Theme.COL_GOLD_MAIN
	local box = Instance.new("Frame")
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Size = size
	box.Position = pos
	box.BackgroundTransparency = 1
	box.ZIndex = if parent:IsA("GuiObject") then parent.ZIndex + 1 else 12
	box.Parent = parent

	local z = box.ZIndex
	if kind == "Weapon" or kind == "Slash" or kind == "Sword" then
		local blade = addPiece(box, UDim2.fromScale(0.24, 0.72), UDim2.fromScale(0.54, 0.44), col, 4, 40)
		blade.ZIndex = z
		Theme.addStroke(blade, Theme.COL_WOOD_DARK, 1.5)
		local guard = addPiece(box, UDim2.fromScale(0.42, 0.14), UDim2.fromScale(0.38, 0.62), Theme.COL_GOLD_LIGHT, 3, 40)
		guard.ZIndex = z + 1
		Theme.addStroke(guard, Theme.COL_WOOD_DARK, 1.2)
	elseif kind == "Helmet" then
		local dome = addPiece(box, UDim2.fromScale(0.68, 0.56), UDim2.fromScale(0.5, 0.44), col, 12, 0)
		dome.ZIndex = z
		Theme.addStroke(dome, Theme.COL_WOOD_DARK, 1.5)
		addPiece(box, UDim2.fromScale(0.76, 0.18), UDim2.fromScale(0.5, 0.64), Theme.COL_GOLD_LIGHT, 4, 0).ZIndex = z + 1
		addPiece(box, UDim2.fromScale(0.42, 0.14), UDim2.fromScale(0.5, 0.46), Color3.fromHex("#3BF0FF"), 3, 0).ZIndex = z + 1
	elseif kind == "Armor" then
		local chest = addPiece(box, UDim2.fromScale(0.58, 0.64), UDim2.fromScale(0.5, 0.52), col, 6, 0)
		chest.ZIndex = z
		Theme.addStroke(chest, Theme.COL_WOOD_DARK, 1.5)
		addPiece(box, UDim2.fromScale(0.84, 0.24), UDim2.fromScale(0.5, 0.30), Theme.COL_GOLD_LIGHT, 5, 0).ZIndex = z + 1
		addPiece(box, UDim2.fromScale(0.24, 0.24), UDim2.fromScale(0.5, 0.52), Color3.fromHex("#64F4FF"), 99, 0).ZIndex = z + 2
	elseif kind == "Shield" then
		local body = addPiece(box, UDim2.fromScale(0.60, 0.70), UDim2.fromScale(0.5, 0.5), col, 10, 0)
		body.ZIndex = z
		Theme.addStroke(body, Theme.COL_WOOD_DARK, 1.6)
		addPiece(box, UDim2.fromScale(0.32, 0.40), UDim2.fromScale(0.5, 0.5), Theme.COL_GOLD_LIGHT, 6, 0).ZIndex = z + 1
	elseif kind == "Gloves" then
		local m = addPiece(box, UDim2.fromScale(0.52, 0.58), UDim2.fromScale(0.5, 0.52), col, 8, -12)
		m.ZIndex = z
		Theme.addStroke(m, Theme.COL_WOOD_DARK, 1.4)
		addPiece(box, UDim2.fromScale(0.58, 0.20), UDim2.fromScale(0.5, 0.72), Theme.COL_GOLD_LIGHT, 4, -12).ZIndex = z + 1
	elseif kind == "Boots" then
		local leg = addPiece(box, UDim2.fromScale(0.34, 0.58), UDim2.fromScale(0.42, 0.44), col, 5, 0)
		leg.ZIndex = z
		Theme.addStroke(leg, Theme.COL_WOOD_DARK, 1.4)
		local foot = addPiece(box, UDim2.fromScale(0.58, 0.28), UDim2.fromScale(0.54, 0.68), col, 6, 0)
		foot.ZIndex = z + 1
		Theme.addStroke(foot, Theme.COL_WOOD_DARK, 1.4)
	elseif kind == "Ring" then
		local ring = addPiece(box, UDim2.fromScale(0.58, 0.58), UDim2.fromScale(0.5, 0.56), Color3.fromRGB(255, 224, 120), 99, 0)
		ring.ZIndex = z
		Theme.addStroke(ring, Theme.COL_WOOD_DARK, 1.4)
		addPiece(box, UDim2.fromScale(0.28, 0.28), UDim2.fromScale(0.5, 0.56), Theme.COL_PARCHMENT_CARD, 99, 0).ZIndex = z + 1
		local gem = addPiece(box, UDim2.fromScale(0.30, 0.30), UDim2.fromScale(0.5, 0.24), col, 4, 45)
		gem.ZIndex = z + 2
		Theme.addStroke(gem, Theme.COL_WOOD_DARK, 1.2)
	elseif kind == "Amulet" then
		addPiece(box, UDim2.fromScale(0.52, 0.52), UDim2.fromScale(0.5, 0.34), Theme.COL_GOLD_LIGHT, 99, 0).ZIndex = z
		addPiece(box, UDim2.fromScale(0.38, 0.38), UDim2.fromScale(0.5, 0.34), Theme.COL_PARCHMENT_CARD, 99, 0).ZIndex = z + 1
		local p = addPiece(box, UDim2.fromScale(0.46, 0.46), UDim2.fromScale(0.5, 0.62), col, 6, 45)
		p.ZIndex = z + 2
		Theme.addStroke(p, Theme.COL_WOOD_DARK, 1.4)
	else
		local orb = addPiece(box, UDim2.fromScale(0.66, 0.66), UDim2.fromScale(0.5, 0.5), col, 99, 0)
		orb.ZIndex = z
		Theme.addStroke(orb, Theme.COL_WOOD_DARK, 1.5)
		addPiece(box, UDim2.fromScale(0.28, 0.28), UDim2.fromScale(0.42, 0.40), Color3.fromHex("#FFFFFF"), 99, 0).ZIndex = z + 1
	end

	return box
end

return Theme
