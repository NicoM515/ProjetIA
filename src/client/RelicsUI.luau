--!strict
-- Legend of Mushroom Relics / Connexion Spirituelle UI (6 Equipped Slots + 12 Relics Collection)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local AssetIds = require(Shared:WaitForChild("AssetIds") :: ModuleScript)
local GameConfig = require(Shared:WaitForChild("GameConfig") :: ModuleScript)
local RelicConfig = require(Shared:WaitForChild("RelicConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)
local AudioFeedback = require(script.Parent.AudioFeedback)
local ModalManager = require(script.Parent.ModalManager)
local Theme = require(script.Parent.Theme)

local RelicsUI = {}

export type Controller = {
	open: () -> (),
	close: () -> (),
	update: (state: Types.ClientStateSnapshot) -> (),
}

function RelicsUI.mount(
	parentGui: ScreenGui,
	sendAction: (action: string, arg1: any?, arg2: any?) -> ()
): Controller
	local latestState: Types.ClientStateSnapshot? = nil

	local backdrop: Frame
	backdrop = ModalManager.makeDismissBackdrop(parentGui, "RelicsBackdrop", 65, Color3.fromHex("#160E09"), 0.36, function()
		backdrop.Visible = false
		ModalManager.notifyClosed("RelicsUI")
	end)

	local win = Instance.new("Frame")
	win.Name = "RelicsWindow"
	win.AnchorPoint = Vector2.new(0.5, 0.5)
	win.Position = UDim2.fromScale(0.5, 0.5)
	win.Size = UDim2.fromScale(0.92, 0.84)
	win.Active = true
	win.ZIndex = 66
	win.Parent = backdrop
	Theme.styleParchment(win, 14, Theme.COL_WOOD_DARK)
	local winMax = Instance.new("UISizeConstraint")
	winMax.MaxSize = Vector2.new(540, 680)
	winMax.Parent = win

	if AssetIds.LOM_UI and AssetIds.LOM_UI.ParchmentLeafCorner then
		local leafL = Instance.new("ImageLabel")
		leafL.Position = UDim2.fromOffset(-8, -8)
		leafL.Size = UDim2.fromOffset(42, 42)
		leafL.BackgroundTransparency = 1
		leafL.Image = AssetIds.LOM_UI.ParchmentLeafCorner
		leafL.ScaleType = Enum.ScaleType.Fit
		leafL.ZIndex = 70
		leafL.Parent = win

		local leafR = Instance.new("ImageLabel")
		leafR.Position = UDim2.new(1, -34, 0, -8)
		leafR.Size = UDim2.fromOffset(42, 42)
		leafR.BackgroundTransparency = 1
		leafR.Image = AssetIds.LOM_UI.ParchmentLeafCorner
		leafR.ScaleType = Enum.ScaleType.Fit
		leafR.Rotation = 90
		leafR.ZIndex = 70
		leafR.Parent = win
	end

	Theme.makeRibbonHeader(win, "Connexion Spirituelle", 72)

	local closeBtn = Theme.makeButton(win, "X", UDim2.fromOffset(42, 42), UDim2.new(0.5, -21, 1, -18), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 18)
	closeBtn.Name = "CloseRelicsBtn"
	closeBtn.ZIndex = 75
	Theme.addCorner(closeBtn, 99)
	closeBtn.MouseButton1Click:Connect(function()
		AudioFeedback.play("Click")
		backdrop.Visible = false
		ModalManager.notifyClosed("RelicsUI")
	end)

	-- Top Shards & Buy Strip
	local topStrip = Instance.new("Frame")
	topStrip.Position = UDim2.fromOffset(12, 36)
	topStrip.Size = UDim2.new(1, -24, 0, 38)
	topStrip.ZIndex = 68
	topStrip.Parent = win
	Theme.styleWood(topStrip, 10, Theme.COL_GOLD_DARK)

	local shardIcon = Instance.new("ImageLabel")
	shardIcon.AnchorPoint = Vector2.new(0, 0.5)
	shardIcon.Position = UDim2.new(0, 10, 0.5, 0)
	shardIcon.Size = UDim2.fromOffset(24, 24)
	shardIcon.BackgroundTransparency = 1
	shardIcon.Image = AssetIds.RELICS.Shard
	shardIcon.ScaleType = Enum.ScaleType.Fit
	shardIcon.ZIndex = 69
	shardIcon.Parent = topStrip

	local shardLbl = Theme.makeLabel(topStrip, "Éclats : 60", UDim2.fromScale(0.52, 1), UDim2.fromOffset(40, 0), Theme.COL_GOLD_LIGHT, 14, Enum.TextXAlignment.Left, true)
	shardLbl.ZIndex = 69

	local buyShardsBtn = Theme.makeButton(topStrip, `+{RelicConfig.SHARD_PACK_AMOUNT} Éclats ({RelicConfig.SHARD_PACK_GEMS} 💎)`, UDim2.fromOffset(168, 28), UDim2.new(1, -174, 0.5, -14), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 11)
	buyShardsBtn.ZIndex = 70
	buyShardsBtn.MouseButton1Click:Connect(function()
		sendAction("RelicBuyShards")
	end)

	-- 6 Equipped Slots Rack
	local rackFrame = Instance.new("Frame")
	rackFrame.Position = UDim2.fromOffset(12, 80)
	rackFrame.Size = UDim2.new(1, -24, 0, 134)
	rackFrame.BackgroundColor3 = Color3.fromHex("#2B1C13")
	rackFrame.ZIndex = 68
	rackFrame.Parent = win
	Theme.addCorner(rackFrame, 12)
	Theme.addStroke(rackFrame, Theme.COL_GOLD_MAIN, 2)

	local rackGridHolder = Instance.new("Frame")
	rackGridHolder.Position = UDim2.fromOffset(8, 6)
	rackGridHolder.Size = UDim2.new(1, -16, 0, 90)
	rackGridHolder.BackgroundTransparency = 1
	rackGridHolder.ZIndex = 68
	rackGridHolder.Parent = rackFrame
	local rackGrid = Instance.new("UIGridLayout")
	rackGrid.CellSize = UDim2.fromScale(0.158, 1)
	rackGrid.CellPadding = UDim2.fromScale(0.01, 0)
	rackGrid.Parent = rackGridHolder

	local slotBoxes: { [string]: { titleLbl: TextLabel, eqLbl: TextLabel, stroke: UIStroke } } = {}
	for _, sd in RelicConfig.SLOTS do
		local col = Color3.fromHex(sd.colorHex)
		local box = Instance.new("Frame")
		box.BackgroundColor3 = Theme.COL_DARK_CARD_BOT
		box.ZIndex = 69
		box.Parent = rackGridHolder
		Theme.addCorner(box, 8)
		local st = Theme.addStroke(box, col, 1.8)
		local tLbl = Theme.makeLabel(box, sd.label, UDim2.new(1, -4, 0, 14), UDim2.fromOffset(2, 2), col, 9, Enum.TextXAlignment.Center, true)
		tLbl.ZIndex = 70
		local sImg = Instance.new("ImageLabel")
		sImg.AnchorPoint = Vector2.new(0.5, 0)
		sImg.Position = UDim2.new(0.5, 0, 0, 17)
		sImg.Size = UDim2.fromOffset(36, 36)
		sImg.BackgroundTransparency = 1
		sImg.Image = (AssetIds.RELICS.SlotIcons and AssetIds.RELICS.SlotIcons[sd.id]) or AssetIds.RELICS.BtnIcon
		sImg.ScaleType = Enum.ScaleType.Fit
		sImg.ZIndex = 70
		sImg.Parent = box
		local eLbl = Theme.makeLabel(box, "Vide", UDim2.new(1, -4, 0, 32), UDim2.fromOffset(2, 55), Theme.COL_CREAM_TEXT, 8, Enum.TextXAlignment.Center, false)
		eLbl.ZIndex = 70
		slotBoxes[sd.id] = { titleLbl = tLbl, eqLbl = eLbl, stroke = st }
	end

	local bonusSummaryLbl = Theme.makeLabel(rackFrame, "Bonus actifs + passifs (+25% collection) :", UDim2.new(1, -16, 0, 28), UDim2.fromOffset(8, 101), Color3.fromHex("#A9F25E"), 10, Enum.TextXAlignment.Center, true)
	bonusSummaryLbl.ZIndex = 70

	-- 12 Relics List
	local scroll = Instance.new("ScrollingFrame")
	scroll.Position = UDim2.fromOffset(12, 222)
	scroll.Size = UDim2.new(1, -24, 1, -250)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 5
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.ZIndex = 68
	scroll.Parent = win
	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 8)
	listLayout.Parent = scroll

	local relicCards: {
		[string]: {
			lvLbl: TextLabel,
			statsLbl: TextLabel,
			eqBtn: TextButton,
			upBtn: TextButton,
			stroke: UIStroke,
		},
	} = {}

	for _, rDef in RelicConfig.RELICS do
		local rid = rDef.id
		local rInfo = GameConfig.RARITIES[rDef.rarity] or GameConfig.RARITIES.Epic
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, -6, 0, 88)
		card.ZIndex = 68
		card.Parent = scroll
		local st = Theme.styleDarkCard(card, 10, rInfo.color)

		local tile = Instance.new("Frame")
		tile.Position = UDim2.fromOffset(10, 17)
		tile.Size = UDim2.fromOffset(54, 54)
		tile.ZIndex = 69
		tile.Parent = card
		Theme.styleRarityTile(tile, rInfo.color, 9, true)
		local rImg = Instance.new("ImageLabel")
		rImg.AnchorPoint = Vector2.new(0.5, 0.5)
		rImg.Position = UDim2.fromScale(0.5, 0.5)
		rImg.Size = UDim2.fromScale(0.84, 0.84)
		rImg.BackgroundTransparency = 1
		rImg.Image = (AssetIds.RELICS.SlotIcons and AssetIds.RELICS.SlotIcons[rDef.slot]) or AssetIds.RELICS.BtnIcon
		rImg.ScaleType = Enum.ScaleType.Fit
		rImg.ZIndex = 70
		rImg.Parent = tile

		local title = Theme.makeLabel(card, `{rDef.name} [{rDef.slot}]`, UDim2.new(1, -292, 0, 22), UDim2.fromOffset(74, 6), rInfo.color, 13, Enum.TextXAlignment.Left, true)
		title.ZIndex = 69
		local lvLbl = Theme.makeLabel(card, "Non débloquée", UDim2.new(1, -292, 0, 18), UDim2.fromOffset(74, 28), Theme.COL_GOLD_LIGHT, 11, Enum.TextXAlignment.Left, true)
		lvLbl.ZIndex = 69
		local statsLbl = Theme.makeLabel(card, rDef.desc, UDim2.new(1, -292, 0, 34), UDim2.fromOffset(74, 48), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Left, false)
		statsLbl.ZIndex = 69

		local eqBtn = Theme.makeButton(card, "Équiper", UDim2.fromOffset(92, 34), UDim2.new(1, -210, 0.5, -17), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 11)
		eqBtn.ZIndex = 70
		eqBtn.MouseButton1Click:Connect(function()
			sendAction("RelicEquip", rid)
		end)

		local upBtn = Theme.makeButton(card, "Débloquer", UDim2.fromOffset(106, 38), UDim2.new(1, -112, 0.5, -19), Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, Theme.COL_WOOD_DARK, 11)
		upBtn.ZIndex = 70
		upBtn.MouseButton1Click:Connect(function()
			sendAction("RelicUnlockOrUpgrade", rid)
		end)

		relicCards[rid] = {
			lvLbl = lvLbl,
			statsLbl = statsLbl,
			eqBtn = eqBtn,
			upBtn = upBtn,
			stroke = st,
		}
	end

	local function refresh(state: Types.ClientStateSnapshot)
		local r = state.profile.relics
		if not r then
			return
		end
		shardLbl.Text = `Éclats : {Theme.formatNum(r.shards)}`

		for _, sd in RelicConfig.SLOTS do
			local sb = slotBoxes[sd.id]
			local eqId = r.equipped[sd.id]
			local def = if eqId then RelicConfig.getRelicDef(eqId) else nil
			if def then
				local lv = r.owned[def.id] or 1
				sb.eqLbl.Text = `{def.name}\nNiv.{lv}`
				sb.eqLbl.TextColor3 = Theme.COL_CREAM_TEXT
				sb.stroke.Color = GameConfig.RARITIES[def.rarity].color
			else
				sb.eqLbl.Text = "Vide"
				sb.eqLbl.TextColor3 = Theme.COL_INK_MUTED
				sb.stroke.Color = Color3.fromHex(sd.colorHex)
			end
		end

		local b = RelicConfig.computeRelicBonuses(r)
		bonusSummaryLbl.Text = `Bonus : ATQ +{math.floor(b.atkPct)}% • PV +{math.floor(b.hpPct)}% • Crit +{string.format("%.1f", b.critPct)}% • Combo +{string.format("%.1f", b.comboPct)}% • Sorts +{math.floor(b.skillDmgPct)}%`

		for _, rDef in RelicConfig.RELICS do
			local rc = relicCards[rDef.id]
			local lv = r.owned[rDef.id]
			local isEq = r.equipped[rDef.slot] == rDef.id
			local sA = RelicConfig.STAT_NAMES[rDef.statA] or rDef.statA
			local sB = RelicConfig.STAT_NAMES[rDef.statB] or rDef.statB
			if lv then
				local vA = rDef.baseA + (lv - 1) * rDef.stepA
				local vB = rDef.baseB + (lv - 1) * rDef.stepB
				rc.lvLbl.Text = `Niv. {lv}/{RelicConfig.MAX_LEVEL} • {if isEq then "ÉQUIPÉE (100%)" else "Possédée (25%)"}`
				rc.statsLbl.Text = `{sA} +{string.format("%.1f", vA)}% • {sB} +{string.format("%.1f", vB)}%`
				rc.eqBtn.Visible = true
				rc.eqBtn.Text = if isEq then "Équipée ✓" else "Équiper"
				local eg = rc.eqBtn:FindFirstChildOfClass("UIGradient")
				if eg then
					eg.Color = if isEq
						then ColorSequence.new(Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK)
						else ColorSequence.new(Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK)
				end
				if lv >= RelicConfig.MAX_LEVEL then
					rc.upBtn.Text = "MAX"
				else
					rc.upBtn.Text = `Amél.\n{RelicConfig.getUpgradeCost(lv)} Éclats`
				end
				rc.stroke.Color = if isEq then Theme.COL_GREEN_LIGHT else GameConfig.RARITIES[rDef.rarity].color
			else
				rc.lvLbl.Text = "Non débloquée"
				rc.statsLbl.Text = `{sA} +{rDef.baseA}% • {sB} +{rDef.baseB}%`
				rc.eqBtn.Visible = false
				rc.upBtn.Text = `Débloquer\n{RelicConfig.UNLOCK_COST} Éclats`
				rc.stroke.Color = Theme.COL_WOOD_STROKE
			end
		end
	end

	ModalManager.register("RelicsUI", function()
		backdrop.Visible = false
	end)

	return {
		open = function()
			ModalManager.openExclusive("RelicsUI")
			backdrop.Visible = true
			if latestState then
				refresh(latestState)
			end
		end,
		close = function()
			backdrop.Visible = false
			ModalManager.notifyClosed("RelicsUI")
		end,
		update = function(state: Types.ClientStateSnapshot)
			latestState = state
			if backdrop.Visible then
				refresh(state)
			end
		end,
	}
end

return RelicsUI
