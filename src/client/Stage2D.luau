--!strict
-- Full-Bleed Animated 2D Battle Stage:
-- Rarity-Reactive Hero Equipment Overlays, Mount/Warpport Visuals, Ambient Particles,
-- 3 Anime Companions w/ Skins & Signature Effects, Dramatic Spell & KO VFX

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local AssetIds = require(Shared:WaitForChild("AssetIds") :: ModuleScript)
local GameConfig = require(Shared:WaitForChild("GameConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)
local AnimeRenderer = require(script.Parent.AnimeRenderer)
local AudioFeedback = require(script.Parent.AudioFeedback)
local Theme = require(script.Parent.Theme)

local Stage2D = {}

export type StageController = {
	applyState: (state: Types.ClientStateSnapshot) -> (),
	playCombatTick: (combat: Types.CombatSnapshot) -> (),
	playForgeVfx: (rarityColor: Color3) -> (),
	playRarityCinematic: (rarityName: string, rarityColor: Color3, subtitle: string) -> (),
	destroy: () -> (),
}

-- 5 Companion Anchors arranged cleanly in a crescent behind/around the mounted Hero (LoM Style)
local PAL_ANCHORS = {
	UDim2.fromScale(0.13, 0.62),
	UDim2.fromScale(0.19, 0.81),
	UDim2.fromScale(0.11, 0.78),
	UDim2.fromScale(0.22, 0.56),
	UDim2.fromScale(0.15, 0.89),
}

local function makeDoubleShadow(parent: Instance, size: UDim2, pos: UDim2, z: number?): Frame
	local baseZ = z or 3
	local outer = Instance.new("Frame")
	outer.AnchorPoint = Vector2.new(0.5, 0.5)
	outer.Size = size
	outer.Position = pos
	outer.BackgroundColor3 = Color3.fromHex("#160D08")
	outer.BackgroundTransparency = 0.74
	outer.BorderSizePixel = 0
	outer.ZIndex = baseZ
	outer.Parent = parent
	Theme.addCorner(outer, 99)

	local core = Instance.new("Frame")
	core.AnchorPoint = Vector2.new(0.5, 0.5)
	core.Size = UDim2.fromScale(0.68, 0.62)
	core.Position = UDim2.fromScale(0.5, 0.5)
	core.BackgroundColor3 = Color3.fromHex("#120905")
	core.BackgroundTransparency = 0.48
	core.BorderSizePixel = 0
	core.ZIndex = baseZ
	core.Parent = outer
	Theme.addCorner(core, 99)
	return outer
end

local function computeAverageRarityOrder(equipped: { [string]: Types.GearItem }): number
	local sum = 0
	local count = 0
	for _, slot in GameConfig.SLOTS do
		local it = equipped[slot]
		if it then
			sum += GameConfig.RARITIES[it.rarity].order
			count += 1
		end
	end
	if count == 0 then
		return 1
	end
	return sum / count
end

-- Reusable 2D Hero illustration frame with layered customizable body, Mount underneath, flapping Wings, Weapon, Helmet & floating Artifact
function Stage2D.buildHeroGraphic(
	parent: Instance,
	equipped: { [string]: Types.GearItem },
	heroClass: Types.ClassId?,
	mountSkinId: string?,
	wingSkinId: string?,
	heroAuraId: string?,
	wardrobe: Types.WardrobeConfig?,
	artifactId: string?
): Frame
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.fromScale(1, 1)
	wrap.BackgroundTransparency = 1
	wrap.Parent = parent

	local clsDef = GameConfig.getClassDef(heroClass or "novice")
	local clsCol = Color3.fromHex(clsDef.colorHex)

	local wpnItem = equipped.Weapon
	local helmItem = equipped.Helmet
	local armItem = equipped.Armor
	local shdItem = equipped.Shield
	local cloakItem = equipped.Cloak
	local avgOrder = computeAverageRarityOrder(equipped)

	local showMount = not wardrobe or wardrobe.showMount ~= false
	local showWings = not wardrobe or wardrobe.showWings ~= false
	local showAura = not wardrobe or wardrobe.showAura ~= false
	local showHelmet = not wardrobe or wardrobe.showHelmet ~= false
	local showArtifact = not wardrobe or wardrobe.showArtifact ~= false

	local hasMount = showMount and mountSkinId ~= nil and GameConfig.getMountSkinDef(mountSkinId) ~= nil
	local heroYShift = if hasMount then -0.14 else 0

	-- 0. Hero Aura Ring behind hero
	if showAura and heroAuraId then
		local aDef = GameConfig.getHeroAuraDef(heroAuraId)
		if aDef then
			local auraWrap = AnimeRenderer.buildHeroAuraVisual(wrap, aDef, 4, true)
			auraWrap.AnchorPoint = Vector2.new(0.5, 0.5)
			auraWrap.Position = UDim2.fromScale(0.5, 0.5 + heroYShift)
			auraWrap:SetAttribute("AnimateAura", true)
		end
	end

	-- 0B. Mount / Warpport Skin UNDERNEATH the hero so hero visibly rides on top!
	if hasMount and mountSkinId then
		local mDef = GameConfig.getMountSkinDef(mountSkinId)
		if mDef then
			local mWrap = AnimeRenderer.buildMountVisual(wrap, mDef, 5, true)
			mWrap.Position = UDim2.fromScale(0, 0.16)
			mWrap.Size = UDim2.fromScale(1.08, 0.80)
			mWrap:SetAttribute("AnimateMount", true)
			mWrap:SetAttribute("BaseY", 0.16)
		end
	end

	-- 0C. Back Wings right behind hero shoulders (with smooth flapping animation attribute)
	if showWings and wingSkinId then
		local wDef = GameConfig.getWingSkinDef(wingSkinId)
		if wDef then
			local wWrap = AnimeRenderer.buildWingVisual(wrap, wDef, 6, true)
			wWrap.AnchorPoint = Vector2.new(0.5, 0.5)
			wWrap.Position = UDim2.fromScale(0.47, 0.45 + heroYShift)
			wWrap.Size = UDim2.fromScale(1.14, 0.86)
			wWrap:SetAttribute("AnimateWing", true)
		end
	end

	-- 0D. Billowing Royal Cloak behind shoulders (rarity-tinted when Cloak is equipped, or class mantle)
	local cloakAsset = AssetIds.HERO_ACCESSORIES and AssetIds.HERO_ACCESSORIES.Cloak
	if cloakAsset and cloakAsset ~= "" and (cloakItem ~= nil or clsDef.tier >= 2) then
		local cloakCol = if cloakItem
			then Color3.new(1, 1, 1):Lerp(GameConfig.RARITIES[cloakItem.rarity].color, 0.72)
			else Color3.new(1, 1, 1):Lerp(clsCol, 0.65)
		local cImg = Instance.new("ImageLabel")
		cImg.Name = "HeroCloakOverlay"
		cImg.AnchorPoint = Vector2.new(0.5, 0)
		cImg.Position = UDim2.fromScale(0.44, 0.44 + heroYShift)
		cImg.Size = if cloakItem then UDim2.fromScale(0.68, 0.58) else UDim2.fromScale(0.54, 0.46)
		cImg.Rotation = -4
		cImg.BackgroundTransparency = 1
		cImg.Image = cloakAsset
		cImg.ImageColor3 = cloakCol
		cImg.ScaleType = Enum.ScaleType.Fit
		cImg.ZIndex = 7
		cImg:SetAttribute("AnimateCloak", true)
		cImg.Parent = wrap
	end

	-- 1. Subtle Back Class / Armor Aura
	local armOrder = if armItem then GameConfig.RARITIES[armItem.rarity].order else 1
	local armCol = if armItem then GameConfig.RARITIES[armItem.rarity].color else clsCol
	if armOrder >= 3 or clsDef.tier >= 2 then
		local backAura = Instance.new("Frame")
		backAura.AnchorPoint = Vector2.new(0.5, 0.5)
		backAura.Position = UDim2.fromScale(0.49, 0.52 + heroYShift)
		local auraScale = 0.84 + math.min(0.24, (armOrder - 1) * 0.025 + (clsDef.tier - 1) * 0.02)
		backAura.Size = UDim2.fromScale(auraScale, auraScale)
		backAura.BackgroundColor3 = armCol:Lerp(clsCol, 0.4)
		backAura.BackgroundTransparency = math.clamp(0.90 - (armOrder * 0.018), 0.72, 0.92)
		backAura.BorderSizePixel = 0
		backAura.ZIndex = 6
		backAura.Parent = wrap
		Theme.addCorner(backAura, 99)
	end

	-- 2. Dynamic Hero Class Body Sprite (Auto from evolved class tier OR Wardrobe bodyStyle override)
	local bodyAsset = if wardrobe and wardrobe.bodyStyle and wardrobe.bodyStyle ~= "Auto"
		then ((AssetIds.HERO_CLASSES and AssetIds.HERO_CLASSES[wardrobe.bodyStyle]) or AssetIds.getHeroClassSprite(heroClass or "novice", clsDef.branch))
		else AssetIds.getHeroClassSprite(heroClass or "novice", clsDef.branch)
	if bodyAsset ~= "" then
		local img = Instance.new("ImageLabel")
		img.Name = "HeroBodySprite"
		img.AnchorPoint = Vector2.new(0.5, 0.5)
		img.Position = UDim2.fromScale(0.48, 0.52 + heroYShift)
		img.Size = UDim2.fromScale(0.88, 0.88)
		img.BackgroundTransparency = 1
		img.Image = bodyAsset
		img.ScaleType = Enum.ScaleType.Fit
		img.ZIndex = 8
		img.Parent = wrap
	end

	-- 3. Large Layered Accessories (Helmet, Weapon, Shield, Floating Artifact)
	-- Helmet / Crown on top of head (always visible when equipped or transmogged!)
	local helmOrder = if helmItem then GameConfig.RARITIES[helmItem.rarity].order else 1
	local helmIcon = if wardrobe and wardrobe.helmetTransmog and wardrobe.helmetTransmog ~= ""
		then wardrobe.helmetTransmog
		elseif helmItem then AssetIds.getGearIcon("Helmet", helmOrder)
		else nil
	if showHelmet and helmIcon and helmIcon ~= "" then
		local hImg = Instance.new("ImageLabel")
		hImg.Name = "HeroHelmetOverlay"
		hImg.AnchorPoint = Vector2.new(0.5, 0.5)
		hImg.Position = UDim2.fromScale(0.48, 0.12 + heroYShift)
		hImg.Size = UDim2.fromScale(0.46, 0.46)
		hImg.Rotation = -6
		hImg.BackgroundTransparency = 1
		hImg.Image = helmIcon
		hImg.ScaleType = Enum.ScaleType.Fit
		hImg.ZIndex = 11
		hImg.Parent = wrap
	end

	-- Weapon in right hand (only when equipped or weapon appearance override is active)
	local hasCustomWeaponTransmog = wardrobe and wardrobe.weaponTransmog and wardrobe.weaponTransmog ~= ""
	if wpnItem or hasCustomWeaponTransmog then
		local wpnOrder = if wpnItem then GameConfig.RARITIES[wpnItem.rarity].order else 1
		local wpnIcon = if hasCustomWeaponTransmog
			then (wardrobe :: any).weaponTransmog
			else AssetIds.getGearIcon("Weapon", wpnOrder)
		if wpnIcon ~= "" then
			local wImg = Instance.new("ImageLabel")
			wImg.Name = "HeroWeaponOverlay"
			wImg.AnchorPoint = Vector2.new(0.5, 0.5)
			wImg.Position = UDim2.fromScale(0.77, 0.54 + heroYShift)
			wImg.Size = UDim2.fromScale(0.46, 0.46)
			wImg.Rotation = -14
			wImg.BackgroundTransparency = 1
			wImg.Image = wpnIcon
			wImg.ScaleType = Enum.ScaleType.Fit
			wImg.ZIndex = 12
			wImg:SetAttribute("AnimateWeapon", true)
			wImg.Parent = wrap
		end
	end

	-- Shield in left hand when equipped
	if shdItem then
		local shdOrder = GameConfig.RARITIES[shdItem.rarity].order
		local sIcon = AssetIds.getGearIcon("Shield", shdOrder)
		if sIcon ~= "" then
			local sImg = Instance.new("ImageLabel")
			sImg.Name = "HeroShieldOverlay"
			sImg.AnchorPoint = Vector2.new(0.5, 0.5)
			sImg.Position = UDim2.fromScale(0.19, 0.55 + heroYShift)
			sImg.Size = UDim2.fromScale(0.40, 0.40)
			sImg.BackgroundTransparency = 1
			sImg.Image = sIcon
			sImg.ScaleType = Enum.ScaleType.Fit
			sImg.ZIndex = 11
			sImg.Parent = wrap
		end
	end

	-- Floating Artifact behind/above left shoulder (clean cutout, no flat circle backdrop)
	if showArtifact and artifactId then
		local aDef = GameConfig.getArtifactDef(artifactId)
		local aImgId = AssetIds.ARTIFACTS and AssetIds.ARTIFACTS[artifactId]
		if aDef and aImgId and aImgId ~= "" then
			local aImg = Instance.new("ImageLabel")
			aImg.Name = "HeroArtifactOverlay"
			aImg.AnchorPoint = Vector2.new(0.5, 0.5)
			aImg.Position = UDim2.fromScale(0.14, 0.25 + heroYShift)
			aImg.Size = UDim2.fromScale(0.36, 0.36)
			aImg.Rotation = -14
			aImg.BackgroundTransparency = 1
			aImg.Image = aImgId
			aImg.ScaleType = Enum.ScaleType.Fit
			aImg.ZIndex = 11
			aImg:SetAttribute("AnimateArtifact", true)
			aImg:SetAttribute("BaseY", 0.25 + heroYShift)
			aImg.Parent = wrap
		end
	end

	if avgOrder >= 5 then
		local rCol = if avgOrder >= 7 then Color3.fromHex("#FFF07A") elseif avgOrder >= 6 then Color3.fromHex("#FF4B5C") else Theme.COL_GOLD_LIGHT
		local crestRing = Instance.new("Frame")
		crestRing.AnchorPoint = Vector2.new(0.5, 0.5)
		crestRing.Position = UDim2.fromScale(0.50, 0.52 + heroYShift)
		crestRing.Size = UDim2.fromScale(0.98, 0.98)
		crestRing.BackgroundTransparency = 1
		crestRing.ZIndex = 6
		crestRing.Parent = wrap
		Theme.addCorner(crestRing, 99)
		Theme.addStroke(crestRing, rCol, 1.8)
	end

	return wrap
end

function Stage2D.mount(parentGui: ScreenGui, sendAction: ((action: string, arg1: any?, arg2: any?) -> ())?): StageController
	local stage = Instance.new("Frame")
	stage.Name = "BattleStage2D"
	stage.Size = UDim2.fromScale(1, 1)
	stage.Position = UDim2.fromOffset(0, 0)
	stage.BackgroundColor3 = Color3.fromHex("#6EC7FF")
	stage.ClipsDescendants = true
	stage.ZIndex = 1
	stage.Parent = parentGui

	-- === 1. MULTI-BIOME 2D BACKDROP ===
	local bgContainer = Instance.new("Frame")
	bgContainer.Size = UDim2.fromScale(1, 1)
	bgContainer.BackgroundColor3 = Color3.fromHex("#6EC7FF")
	bgContainer.ZIndex = 1
	bgContainer.Parent = stage
	local skyGrad = Theme.addGradient(bgContainer, Color3.fromHex("#67C5FF"), Color3.fromHex("#BEEBFF"), 90)

	local bgImg = Instance.new("ImageLabel")
	bgImg.Size = UDim2.fromScale(1, 1)
	bgImg.BackgroundTransparency = 1
	bgImg.ScaleType = Enum.ScaleType.Crop
	bgImg.Visible = false
	bgImg.ZIndex = 2
	bgImg.Parent = stage

	local bgVeil = Instance.new("Frame")
	bgVeil.Size = UDim2.fromScale(1, 1)
	bgVeil.BackgroundColor3 = Color3.fromHex("#1E120A")
	bgVeil.BackgroundTransparency = 0.86
	bgVeil.BorderSizePixel = 0
	bgVeil.ZIndex = 3
	bgVeil.Parent = stage

	-- Warm atmospheric shading veil over lower 54% smoothly fading from transparent sky edge to dark vignette
	local lowerVeil = Instance.new("Frame")
	lowerVeil.Name = "LowerAtmosphericVeil"
	lowerVeil.Position = UDim2.fromScale(0, 0.46)
	lowerVeil.Size = UDim2.fromScale(1, 0.54)
	lowerVeil.BackgroundColor3 = Color3.new(1, 1, 1)
	lowerVeil.BackgroundTransparency = 0
	lowerVeil.BorderSizePixel = 0
	lowerVeil.ZIndex = 3
	lowerVeil.Parent = stage
	local lvGrad = Instance.new("UIGradient")
	lvGrad.Color = ColorSequence.new(Color3.fromHex("#2B180D"), Color3.fromHex("#160B06"))
	lvGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.18, 0.36),
		NumberSequenceKeypoint.new(1, 0.12),
	})
	lvGrad.Rotation = 90
	lvGrad.Parent = lowerVeil

	local fallbackScenery = Instance.new("Frame")
	fallbackScenery.Size = UDim2.fromScale(1, 1)
	fallbackScenery.BackgroundTransparency = 1
	fallbackScenery.ZIndex = 2
	fallbackScenery.Parent = stage

	local hills = Instance.new("Frame")
	hills.Position = UDim2.fromScale(0, 0.36)
	hills.Size = UDim2.fromScale(1, 0.22)
	hills.BackgroundColor3 = Color3.fromHex("#70C173")
	hills.BorderSizePixel = 0
	hills.ZIndex = 2
	hills.Parent = fallbackScenery

	local templeWall = Instance.new("Frame")
	templeWall.AnchorPoint = Vector2.new(0.5, 0)
	templeWall.Position = UDim2.fromScale(0.5, 0.14)
	templeWall.Size = UDim2.fromScale(0.46, 0.34)
	templeWall.BackgroundColor3 = Color3.fromHex("#D8C9A3")
	templeWall.ZIndex = 2
	templeWall.Parent = fallbackScenery
	Theme.addCorner(templeWall, 10)
	Theme.addStroke(templeWall, Theme.COL_WOOD_STROKE, 2.5)
	for _, ax in { 0.20, 0.50, 0.80 } do
		local arch = Instance.new("Frame")
		arch.AnchorPoint = Vector2.new(0.5, 1)
		arch.Position = UDim2.fromScale(ax, 0.96)
		arch.Size = UDim2.fromScale(0.20, 0.72)
		arch.BackgroundColor3 = Color3.fromHex("#FFE78C")
		arch.ZIndex = 3
		arch.Parent = templeWall
		Theme.addCorner(arch, 16)
		Theme.addStroke(arch, Theme.COL_WOOD_STROKE, 2)
	end

	local waterBand = Instance.new("Frame")
	waterBand.Position = UDim2.fromScale(0, 0.48)
	waterBand.Size = UDim2.fromScale(1, 0.14)
	waterBand.BackgroundColor3 = Color3.fromHex("#3BB7E8")
	waterBand.BorderSizePixel = 0
	waterBand.ZIndex = 3
	waterBand.Parent = fallbackScenery

	local grassLane = Instance.new("Frame")
	grassLane.Position = UDim2.fromScale(0, 0.58)
	grassLane.Size = UDim2.fromScale(1, 0.42)
	grassLane.BackgroundColor3 = Color3.fromHex("#57B947")
	grassLane.BorderSizePixel = 0
	grassLane.ZIndex = 3
	grassLane.Parent = fallbackScenery
	local grassGrad = Theme.addGradient(grassLane, Color3.fromHex("#6AD658"), Color3.fromHex("#429639"), 90)

	local treeCanopies: { Frame } = {}
	for _, tx in { 0.04, 0.11, 0.89, 0.96 } do
		local trunk = Instance.new("Frame")
		trunk.AnchorPoint = Vector2.new(0.5, 1)
		trunk.Position = UDim2.fromScale(tx, 0.62)
		trunk.Size = UDim2.fromScale(0.03, 0.22)
		trunk.BackgroundColor3 = Color3.fromHex("#7D4E32")
		trunk.ZIndex = 3
		trunk.Parent = fallbackScenery
		Theme.addStroke(trunk, Theme.COL_WOOD_DARK, 2)

		local top = Instance.new("Frame")
		top.AnchorPoint = Vector2.new(0.5, 0.5)
		top.Position = UDim2.fromScale(tx, 0.38)
		top.Size = UDim2.fromScale(0.11, 0.24)
		top.BackgroundColor3 = Color3.fromHex("#3E9F4C")
		top.ZIndex = 4
		top.Parent = fallbackScenery
		Theme.addCorner(top, 99)
		Theme.addStroke(top, Theme.COL_WOOD_DARK, 2.5)
		table.insert(treeCanopies, top)
	end

	-- Centered Combat Arena constrained cleanly to upper 53% matching LoM HUD column
	local combatArena = Instance.new("Frame")
	combatArena.Name = "CombatArena"
	combatArena.AnchorPoint = Vector2.new(0.5, 0)
	combatArena.Position = UDim2.fromScale(0.5, 0)
	combatArena.Size = UDim2.fromScale(1, 0.53)
	combatArena.BackgroundTransparency = 1
	combatArena.ZIndex = 4
	combatArena.Parent = stage
	local arenaMax = Instance.new("UISizeConstraint")
	arenaMax.MaxSize = Vector2.new(1020, 2000)
	arenaMax.Parent = combatArena

	-- === 2. FOREGROUND TREASURE CHEST ===
	makeDoubleShadow(combatArena, UDim2.fromOffset(72, 18), UDim2.fromScale(0.52, 0.89), 4)
	local chestFrame = Instance.new("Frame")
	chestFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	chestFrame.Position = UDim2.fromScale(0.52, 0.84)
	chestFrame.Size = UDim2.fromOffset(56, 46)
	chestFrame.BackgroundTransparency = 1
	chestFrame.ZIndex = 10
	chestFrame.Parent = combatArena
	if AssetIds.PROPS.Chest ~= "" then
		local ci = Instance.new("ImageLabel")
		ci.Size = UDim2.fromScale(1, 1)
		ci.BackgroundTransparency = 1
		ci.Image = AssetIds.PROPS.Chest
		ci.ScaleType = Enum.ScaleType.Fit
		ci.ZIndex = 10
		ci.Parent = chestFrame
	else
		local cBase = Instance.new("Frame")
		cBase.Size = UDim2.fromScale(1, 0.72)
		cBase.Position = UDim2.fromScale(0, 0.26)
		cBase.BackgroundColor3 = Color3.fromHex("#8F5428")
		cBase.ZIndex = 10
		cBase.Parent = chestFrame
		Theme.addCorner(cBase, 8)
		Theme.addStroke(cBase, Theme.COL_WOOD_DARK, 2.5)
	end

	-- === 3. 2D ANIMATED HERO (Clean Ground Shadow + HP Bar + Cosmetics + 5 COMPANIONS) ===
	makeDoubleShadow(combatArena, UDim2.fromOffset(104, 22), UDim2.fromScale(0.29, 0.86), 4)

	local heroHolder = Instance.new("Frame")
	heroHolder.AnchorPoint = Vector2.new(0.5, 0.5)
	heroHolder.Position = UDim2.fromScale(0.29, 0.72)
	heroHolder.Size = UDim2.fromOffset(124, 124)
	heroHolder.BackgroundTransparency = 1
	heroHolder.ZIndex = 8
	heroHolder.Parent = combatArena
	local heroGraphic = Stage2D.buildHeroGraphic(heroHolder, {}, "novice", nil, nil, nil)
	local lastHeroSig = ""
	local currentAuraColor = Color3.fromHex("#A55EFF")

	local heroStageHpBg = Instance.new("Frame")
	heroStageHpBg.AnchorPoint = Vector2.new(0.5, 0.5)
	heroStageHpBg.Position = UDim2.fromScale(0.50, -0.20)
	heroStageHpBg.Size = UDim2.fromOffset(78, 8)
	heroStageHpBg.BackgroundColor3 = Theme.COL_WOOD_DARK
	heroStageHpBg.ZIndex = 13
	heroStageHpBg.Parent = heroHolder
	Theme.addCorner(heroStageHpBg, 99)
	Theme.addStroke(heroStageHpBg, Theme.COL_WOOD_DARK, 1.5)
	local heroStageHpFill = Instance.new("Frame")
	heroStageHpFill.Size = UDim2.fromScale(1, 1)
	heroStageHpFill.BackgroundColor3 = Theme.COL_GREEN_LIGHT
	heroStageHpFill.BorderSizePixel = 0
	heroStageHpFill.ZIndex = 14
	heroStageHpFill.Parent = heroStageHpBg
	Theme.addCorner(heroStageHpFill, 99)
	Theme.addGradient(heroStageHpFill, Theme.COL_GREEN_LIGHT, Theme.COL_GREEN_DARK, 90)

	local heroShieldDome = Instance.new("Frame")
	heroShieldDome.AnchorPoint = Vector2.new(0.5, 0.5)
	heroShieldDome.Position = UDim2.fromScale(0.5, 0.52)
	heroShieldDome.Size = UDim2.fromScale(1.16, 1.16)
	heroShieldDome.BackgroundColor3 = Color3.fromHex("#FFD859")
	heroShieldDome.BackgroundTransparency = 0.72
	heroShieldDome.BorderSizePixel = 0
	heroShieldDome.Visible = false
	heroShieldDome.ZIndex = 12
	heroShieldDome.Parent = heroHolder
	Theme.addCorner(heroShieldDome, 99)
	Theme.addStroke(heroShieldDome, Color3.fromHex("#FFF3A8"), 2.5)

	local petsContainer = Instance.new("Frame")
	petsContainer.Size = UDim2.fromScale(1, 1)
	petsContainer.BackgroundTransparency = 1
	petsContainer.ZIndex = 7
	petsContainer.Parent = combatArena
	local petSlots: { { id: string, frame: Frame, basePos: UDim2, color: Color3 } } = {}
	local lastPetSig = ""

	-- === 4. MARCHING 2D ENEMY / BOSS + HP BAR + TAUNT BUBBLE ===
	local enemyAnchor = Instance.new("Frame")
	enemyAnchor.AnchorPoint = Vector2.new(0.5, 0.5)
	enemyAnchor.Position = UDim2.fromScale(0.76, 0.72)
	enemyAnchor.Size = UDim2.fromOffset(114, 114)
	enemyAnchor.BackgroundTransparency = 1
	enemyAnchor.ZIndex = 9
	enemyAnchor.Parent = combatArena

	local enemyShadow = makeDoubleShadow(enemyAnchor, UDim2.fromScale(0.88, 0.24), UDim2.fromScale(0.5, 0.94), 7)
	enemyShadow.ZIndex = 7

	local bossAura = Instance.new("Frame")
	bossAura.AnchorPoint = Vector2.new(0.5, 0.5)
	bossAura.Position = UDim2.fromScale(0.5, 0.88)
	bossAura.Size = UDim2.fromScale(1.18, 0.36)
	bossAura.BackgroundColor3 = Color3.fromHex("#FF3B5C")
	bossAura.BackgroundTransparency = 0.58
	bossAura.BorderSizePixel = 0
	bossAura.Visible = false
	bossAura.ZIndex = 7
	bossAura.Parent = enemyAnchor
	Theme.addCorner(bossAura, 99)
	Theme.addStroke(bossAura, Theme.COL_GOLD_LIGHT, 2.2)

	local enemyImg = Instance.new("ImageLabel")
	enemyImg.Size = UDim2.fromScale(1, 1)
	enemyImg.BackgroundTransparency = 1
	enemyImg.ScaleType = Enum.ScaleType.Fit
	enemyImg.Visible = false
	enemyImg.ZIndex = 9
	enemyImg.Parent = enemyAnchor

	local enemyFallback = Instance.new("Frame")
	enemyFallback.AnchorPoint = Vector2.new(0.5, 0.5)
	enemyFallback.Position = UDim2.fromScale(0.5, 0.56)
	enemyFallback.Size = UDim2.fromScale(0.78, 0.74)
	enemyFallback.BackgroundColor3 = Color3.fromHex("#57C96F")
	enemyFallback.ZIndex = 9
	enemyFallback.Parent = enemyAnchor
	Theme.addCorner(enemyFallback, 99)
	Theme.addStroke(enemyFallback, Theme.COL_WOOD_DARK, 3)

	local enemyNameLbl = Theme.makeLabel(enemyAnchor, "", UDim2.fromOffset(150, 16), UDim2.new(0.5, -75, 0, -28), Theme.COL_CREAM_TEXT, 10, Enum.TextXAlignment.Center, true)
	enemyNameLbl.ZIndex = 13
	Theme.addTextOutline(enemyNameLbl, Theme.COL_WOOD_DARK, 1.5)

	local enemyHpBg = Instance.new("Frame")
	enemyHpBg.AnchorPoint = Vector2.new(0.5, 0.5)
	enemyHpBg.Position = UDim2.fromScale(0.5, -0.04)
	enemyHpBg.Size = UDim2.fromOffset(92, 12)
	enemyHpBg.BackgroundColor3 = Theme.COL_WOOD_DARK
	enemyHpBg.ZIndex = 12
	enemyHpBg.Parent = enemyAnchor
	Theme.addCorner(enemyHpBg, 99)
	Theme.addStroke(enemyHpBg, Theme.COL_WOOD_DARK, 1.8)
	local enemyHpFill = Instance.new("Frame")
	enemyHpFill.Size = UDim2.fromScale(1, 1)
	enemyHpFill.BackgroundColor3 = Theme.COL_RED_LIGHT
	enemyHpFill.BorderSizePixel = 0
	enemyHpFill.ZIndex = 13
	enemyHpFill.Parent = enemyHpBg
	Theme.addCorner(enemyHpFill, 99)
	local enemyHpTxt = Theme.makeLabel(enemyHpBg, "", UDim2.fromScale(1, 1), UDim2.new(), Theme.COL_CREAM_TEXT, 9, Enum.TextXAlignment.Center, true)
	enemyHpTxt.ZIndex = 14

	local tauntBubble = Theme.makeLabel(enemyAnchor, "", UDim2.fromOffset(168, 24), UDim2.new(0.5, -84, 0, -60), Theme.COL_INK_DARK, 10, Enum.TextXAlignment.Center, true)
	tauntBubble.BackgroundColor3 = Theme.COL_PARCHMENT_TOP
	tauntBubble.BackgroundTransparency = 0
	tauntBubble.Visible = false
	tauntBubble.ZIndex = 11
	Theme.addCorner(tauntBubble, 8)
	Theme.addStroke(tauntBubble, Theme.COL_WOOD_DARK, 2)

	-- Ambient particle layer + Combat VFX layer + Red KO Flash
	local ambientLayer = Instance.new("Frame")
	ambientLayer.Size = UDim2.fromScale(1, 1)
	ambientLayer.BackgroundTransparency = 1
	ambientLayer.ZIndex = 15
	ambientLayer.Parent = combatArena

	local vfxLayer = Instance.new("Frame")
	vfxLayer.Size = UDim2.fromScale(1, 1)
	vfxLayer.BackgroundTransparency = 1
	vfxLayer.ZIndex = 19
	vfxLayer.Parent = combatArena

	local koFlash = Instance.new("Frame")
	koFlash.Size = UDim2.fromScale(1, 1)
	koFlash.BackgroundColor3 = Color3.fromHex("#DC2626")
	koFlash.BackgroundTransparency = 1
	koFlash.BorderSizePixel = 0
	koFlash.ZIndex = 24
	koFlash.Parent = stage

	-- === 4. COUNTDOWN 3-2-1 OVERLAY & CHALLENGE RESULT OVERLAY ===
	local countdownBox = Instance.new("Frame")
	countdownBox.Name = "ChallengeCountdownBox"
	countdownBox.AnchorPoint = Vector2.new(0.5, 0.5)
	countdownBox.Position = UDim2.fromScale(0.50, 0.56)
	countdownBox.Size = UDim2.fromOffset(310, 118)
	countdownBox.Visible = false
	countdownBox.ZIndex = 28
	countdownBox.Parent = combatArena
	Theme.styleWood(countdownBox, 16, Theme.COL_GOLD_MAIN)

	local cdModeLbl = Theme.makeLabel(countdownBox, "DÉFI DE BOSS", UDim2.new(1, -20, 0, 24), UDim2.fromOffset(10, 8), Theme.COL_GOLD_LIGHT, 12, Enum.TextXAlignment.Center, true)
	cdModeLbl.ZIndex = 29
	local cdDigitLbl = Theme.makeLabel(countdownBox, "3", UDim2.new(1, -20, 0, 54), UDim2.fromOffset(10, 32), Theme.COL_CREAM_TEXT, 46, Enum.TextXAlignment.Center, true)
	cdDigitLbl.ZIndex = 29
	Theme.addTextOutline(cdDigitLbl, Theme.COL_WOOD_DARK, 3)
	local cdSubLbl = Theme.makeLabel(countdownBox, "Préparez vos sorts et compagnons !", UDim2.new(1, -20, 0, 18), UDim2.new(0, 10, 1, -24), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, false)
	cdSubLbl.ZIndex = 29

	local resultCard = Instance.new("Frame")
	resultCard.Name = "ChallengeResultCard"
	resultCard.AnchorPoint = Vector2.new(0.5, 0.5)
	resultCard.Position = UDim2.fromScale(0.50, 0.66)
	resultCard.Size = UDim2.fromOffset(400, 174)
	resultCard.Visible = false
	resultCard.Active = true
	resultCard.ZIndex = 30
	resultCard.Parent = combatArena
	Theme.styleWood(resultCard, 16, Theme.COL_GOLD_MAIN)

	local resInner = Instance.new("Frame")
	resInner.Position = UDim2.fromOffset(8, 8)
	resInner.Size = UDim2.new(1, -16, 1, -16)
	resInner.ZIndex = 31
	resInner.Parent = resultCard
	Theme.styleParchment(resInner, 12, Theme.COL_WOOD_STROKE)

	local resTitleLbl = Theme.makeLabel(resInner, "VICTOIRE !", UDim2.new(1, -20, 0, 28), UDim2.fromOffset(10, 6), Theme.COL_GREEN_DARK, 19, Enum.TextXAlignment.Center, true)
	resTitleLbl.ZIndex = 32
	local resSubLbl = Theme.makeLabel(resInner, "", UDim2.new(1, -20, 0, 22), UDim2.fromOffset(10, 36), Theme.COL_INK_DARK, 12, Enum.TextXAlignment.Center, true)
	resSubLbl.ZIndex = 32
	local resRewLbl = Theme.makeLabel(resInner, "", UDim2.new(1, -20, 0, 38), UDim2.fromOffset(10, 60), Color3.fromHex("#047857"), 12, Enum.TextXAlignment.Center, true)
	resRewLbl.ZIndex = 32

	local resBtnRow = Instance.new("Frame")
	resBtnRow.Position = UDim2.new(0, 12, 1, -48)
	resBtnRow.Size = UDim2.new(1, -24, 0, 38)
	resBtnRow.BackgroundTransparency = 1
	resBtnRow.ZIndex = 32
	resBtnRow.Parent = resInner

	local retryBtn = Theme.makeButton(resBtnRow, "Réessayer", UDim2.fromScale(0.32, 1), UDim2.fromScale(0, 0), Theme.COL_BLUE_LIGHT, Theme.COL_BLUE_DARK, Theme.COL_WOOD_DARK, 13)
	retryBtn.ZIndex = 33
	local nextBtn = Theme.makeButton(resBtnRow, "Suivant ▶", UDim2.fromScale(0.32, 1), UDim2.fromScale(0.34, 0), Theme.COL_GOLD_LIGHT, Theme.COL_GOLD_DARK, Theme.COL_WOOD_DARK, 13)
	Theme.setDarkButtonText(nextBtn, true)
	nextBtn.ZIndex = 33
	local exitBtn = Theme.makeButton(resBtnRow, "Retour", UDim2.fromScale(0.32, 1), UDim2.fromScale(0.68, 0), Theme.COL_RED_LIGHT, Theme.COL_RED_DARK, Theme.COL_WOOD_DARK, 13)
	exitBtn.ZIndex = 33

	retryBtn.MouseButton1Click:Connect(function()
		if sendAction then
			sendAction("ChallengeRetry")
		end
	end)
	nextBtn.MouseButton1Click:Connect(function()
		if sendAction then
			sendAction("ChallengeNext")
		end
	end)
	exitBtn.MouseButton1Click:Connect(function()
		if sendAction then
			sendAction("ChallengeExit")
		end
	end)

	local currentEnemyBaseX = 0.76
	local currentEnemyBaseY = 0.70
	local lastShownCd: number? = nil

	local function spawnFloatingPopup(posScale: UDim2, text: string, color: Color3, big: boolean)
		local lbl = Theme.makeLabel(vfxLayer, text, UDim2.fromOffset(260, 52), posScale, color, if big then 28 else 21, Enum.TextXAlignment.Center, true)
		lbl.AnchorPoint = Vector2.new(0.5, 0.5)
		lbl.Rotation = if big then -5 else 0
		lbl.ZIndex = 22
		Theme.addTextOutline(lbl, Color3.fromHex("#241108"), if big then 3.2 else 2.6)
		local popSize = if big then 32 else 23
		local popTw = TweenService:Create(lbl, TweenInfo.new(0.10, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			TextSize = popSize,
		})
		popTw:Play()
		local tw = TweenService:Create(lbl, TweenInfo.new(0.72, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromScale(posScale.X.Scale + (math.random() - 0.5) * 0.04, posScale.Y.Scale - 0.15),
			TextTransparency = 1,
		})
		tw:Play()
		tw.Completed:Connect(function()
			lbl:Destroy()
		end)
	end

	local function spawnShockwave(posScale: UDim2, tint: Color3, maxPx: number)
		local ring = Instance.new("ImageLabel")
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.Position = posScale
		ring.Size = UDim2.fromOffset(52, 52)
		ring.BackgroundTransparency = 1
		ring.Image = AssetIds.VFX.ShockwaveRing
		ring.ImageColor3 = tint
		ring.ScaleType = Enum.ScaleType.Fit
		ring.ZIndex = 19
		ring.Parent = vfxLayer
		local tw = TweenService:Create(ring, TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(maxPx, maxPx),
			Rotation = 25,
			ImageTransparency = 1,
		})
		tw:Play()
		tw.Completed:Connect(function()
			ring:Destroy()
		end)
	end

	local function spawnAmbientMote(originX: number, originY: number, color: Color3)
		local mote = Instance.new("Frame")
		mote.AnchorPoint = Vector2.new(0.5, 0.5)
		local sz = math.random(6, 11)
		mote.Size = UDim2.fromOffset(sz, sz)
		mote.Position = UDim2.fromScale(originX + (math.random() - 0.5) * 0.08, originY + 0.06)
		mote.Rotation = 45
		mote.BackgroundColor3 = color
		mote.BackgroundTransparency = 0.25
		mote.BorderSizePixel = 0
		mote.ZIndex = 15
		mote.Parent = ambientLayer
		Theme.addCorner(mote, 99)
		local tw = TweenService:Create(mote, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromScale(originX + (math.random() - 0.5) * 0.12, originY - 0.14),
			Size = UDim2.fromOffset(2, 2),
			BackgroundTransparency = 1,
		})
		tw:Play()
		tw.Completed:Connect(function()
			mote:Destroy()
		end)
	end

	local curBiome = -1
	local lastAct: number? = nil
	local wasBoss = false
	local currentEnemyPx = 114
	local enemyCurX = 0.76
	local shakeMag = 0
	local ambientAcc = 0
	local activeBanner: Frame? = nil
	local heartbeatConn: RBXScriptConnection

	local function spawnCoinShower()
		local coinAsset = AssetIds.VFX.GoldCoin or AssetIds.UI_ICONS.GoldCoin
		for i = 1, 7 do
			local startX = enemyCurX + (math.random() - 0.5) * 0.06
			local peakX = (startX + 0.52) * 0.5 + (i - 4) * 0.025
			local peakY = 0.46 + math.random() * 0.10
			local c = Instance.new("ImageLabel")
			c.AnchorPoint = Vector2.new(0.5, 0.5)
			c.Position = UDim2.fromScale(startX, 0.68)
			c.Size = UDim2.fromOffset(24, 24)
			c.BackgroundTransparency = 1
			c.Image = coinAsset
			c.ScaleType = Enum.ScaleType.Fit
			c.ZIndex = 19
			c.Parent = vfxLayer
			local upTw = TweenService:Create(c, TweenInfo.new(0.22 + i * 0.02, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.fromScale(peakX, peakY),
				Rotation = math.random(-45, 45),
				Size = UDim2.fromOffset(28, 28),
			})
			upTw:Play()
			upTw.Completed:Connect(function()
				if not c.Parent then
					return
				end
				local downTw = TweenService:Create(c, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					Position = UDim2.fromScale(0.52, 0.84),
					Size = UDim2.fromOffset(18, 18),
					ImageTransparency = 0.25,
				})
				downTw:Play()
				downTw.Completed:Connect(function()
					c:Destroy()
					if i == 7 and chestFrame.Parent then
						local pop = TweenService:Create(chestFrame, TweenInfo.new(0.08, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(66, 52) })
						pop:Play()
						pop.Completed:Connect(function()
							if chestFrame.Parent then
								TweenService:Create(chestFrame, TweenInfo.new(0.12), { Size = UDim2.fromOffset(56, 46) }):Play()
							end
						end)
					end
				end)
			end)
		end
	end

	local function showBanner(title: string, subtitle: string, accentColor: Color3, duration: number, withFlash: boolean)
		if activeBanner and activeBanner.Parent then
			activeBanner:Destroy()
			activeBanner = nil
		end

		if withFlash then
			local flash = Instance.new("Frame")
			flash.Size = UDim2.fromScale(1, 1)
			flash.BackgroundColor3 = accentColor
			flash.BackgroundTransparency = 0.62
			flash.BorderSizePixel = 0
			flash.ZIndex = 25
			flash.Parent = stage
			local ftw = TweenService:Create(flash, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
			ftw:Play()
			ftw.Completed:Connect(function()
				flash:Destroy()
			end)
		end

		local banner = Instance.new("Frame")
		banner.Name = "CinematicBanner"
		banner.AnchorPoint = Vector2.new(0.5, 0.5)
		banner.Position = UDim2.fromScale(0.5, 0.42)
		banner.Size = UDim2.fromOffset(210, 48)
		banner.ZIndex = 26
		banner.Parent = combatArena
		Theme.styleWood(banner, 12, accentColor)
		activeBanner = banner

		local titleLbl = Theme.makeLabel(banner, title, UDim2.new(1, -24, 0, 26), UDim2.fromOffset(12, 6), accentColor, 17, Enum.TextXAlignment.Center, true)
		titleLbl.ZIndex = 28
		Theme.addTextOutline(titleLbl, Theme.COL_WOOD_DARK, 2.2)

		local subLbl = Theme.makeLabel(banner, subtitle, UDim2.new(1, -24, 0, 18), UDim2.fromOffset(12, 34), Theme.COL_CREAM_TEXT, 11, Enum.TextXAlignment.Center, false)
		subLbl.ZIndex = 28
		Theme.addTextOutline(subLbl, Theme.COL_WOOD_DARK, 1.4)

		local popTw = TweenService:Create(banner, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(300, 58),
		})
		popTw:Play()

		task.delay(duration, function()
			if not banner.Parent then
				return
			end
			local outTw = TweenService:Create(banner, TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.fromScale(0.5, 0.34),
				Size = UDim2.fromOffset(250, 46),
			})
			TweenService:Create(titleLbl, TweenInfo.new(0.24), { TextTransparency = 1 }):Play()
			TweenService:Create(subLbl, TweenInfo.new(0.24), { TextTransparency = 1 }):Play()
			outTw:Play()
			outTw.Completed:Connect(function()
				if activeBanner == banner then
					activeBanner = nil
				end
				if banner.Parent then
					banner:Destroy()
				end
			end)
		end)
	end

	local function spawnSlashVfx(posScale: UDim2, color: Color3, big: boolean, doubleArc: boolean)
		-- Real hand-painted Hit Starburst flash + Slash Arcs
		local star = Instance.new("ImageLabel")
		star.AnchorPoint = Vector2.new(0.5, 0.5)
		star.Position = posScale
		star.Size = if big then UDim2.fromOffset(74, 74) else UDim2.fromOffset(48, 48)
		star.Rotation = math.random(-20, 20)
		star.BackgroundTransparency = 1
		star.Image = AssetIds.VFX.HitStarburst
		star.ImageColor3 = if big then color else Color3.new(1, 1, 1)
		star.ZIndex = 20
		star.Parent = vfxLayer
		local stw = TweenService:Create(star, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = if big then UDim2.fromOffset(145, 145) else UDim2.fromOffset(96, 96),
			ImageTransparency = 1,
		})
		stw:Play()
		stw.Completed:Connect(function()
			star:Destroy()
		end)

		local angles = if doubleArc then { -24, 28 } else { -18 }
		for _, rot in angles do
			local arc = Instance.new("ImageLabel")
			arc.AnchorPoint = Vector2.new(0.5, 0.5)
			arc.Position = posScale
			arc.Size = if big then UDim2.fromOffset(118, 118) else UDim2.fromOffset(88, 88)
			arc.Rotation = rot
			arc.BackgroundTransparency = 1
			arc.Image = AssetIds.VFX.SlashArc
			arc.ImageColor3 = if big then color else Color3.new(1, 1, 1)
			arc.ZIndex = 21
			arc.Parent = vfxLayer
			local tw = TweenService:Create(arc, TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = if big then UDim2.fromOffset(168, 168) else UDim2.fromOffset(124, 124),
				Rotation = rot + 24,
				ImageTransparency = 1,
			})
			tw:Play()
			tw.Completed:Connect(function()
				arc:Destroy()
			end)
		end
	end

	local function spawnProjectileBeam(fromPos: UDim2, toPos: UDim2, tint: Color3, big: boolean)
		local dx = toPos.X.Scale - fromPos.X.Scale
		local dy = toPos.Y.Scale - fromPos.Y.Scale
		local beam = Instance.new("ImageLabel")
		beam.AnchorPoint = Vector2.new(0, 0.5)
		beam.Position = fromPos
		beam.Size = UDim2.fromScale(math.max(0.12, math.abs(dx) * 0.88), if big then 0.16 else 0.10)
		beam.Rotation = math.deg(math.atan2(dy, dx))
		beam.BackgroundTransparency = 1
		beam.Image = AssetIds.VFX.EnergyBeam
		beam.ImageColor3 = tint
		beam.ZIndex = 20
		beam.Parent = vfxLayer
		local tw = TweenService:Create(beam, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			ImageTransparency = 1,
			Size = UDim2.fromScale(math.max(0.16, math.abs(dx) * 0.96), if big then 0.22 else 0.14),
		})
		tw:Play()
		tw.Completed:Connect(function()
			beam:Destroy()
		end)
	end

	local function flashEnemy()
		enemyCurX = math.min(0.77, enemyCurX + 0.03)
		enemyImg.ImageColor3 = Color3.fromHex("#FFB6B6")
		local sq = TweenService:Create(enemyAnchor, TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(math.floor(currentEnemyPx * 1.12), math.floor(currentEnemyPx * 0.88)),
		})
		sq:Play()
		sq.Completed:Connect(function()
			if enemyAnchor.Parent then
				TweenService:Create(enemyAnchor, TweenInfo.new(0.11, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Size = UDim2.fromOffset(currentEnemyPx, currentEnemyPx),
				}):Play()
			end
		end)
		task.delay(0.09, function()
			if enemyImg.Parent then
				enemyImg.ImageColor3 = Color3.new(1, 1, 1)
			end
		end)
	end

	-- Dramatic 7-type Hand-Painted Anime Spell VFX
	local function playSpellAnimation(kind: Types.SkillKind, sCol: Color3)
		spawnShockwave(UDim2.fromScale(0.29, 0.72), sCol, 150)
		if kind == "HealShield" then
			local smoke = Instance.new("ImageLabel")
			smoke.AnchorPoint = Vector2.new(0.5, 0.5)
			smoke.Position = UDim2.fromScale(0.28, 0.72)
			smoke.Size = UDim2.fromOffset(110, 110)
			smoke.BackgroundTransparency = 1
			smoke.Image = AssetIds.VFX.MagicSmoke
			smoke.ImageColor3 = sCol
			smoke.ZIndex = 20
			smoke.Parent = vfxLayer
			local tw = TweenService:Create(smoke, TweenInfo.new(0.50), { Size = UDim2.fromOffset(240, 220), ImageTransparency = 1 })
			tw:Play()
			tw.Completed:Connect(function()
				smoke:Destroy()
			end)
			spawnFloatingPopup(UDim2.fromScale(0.28, 0.46), "BOUCLIER SACRÉ !", sCol, true)
		elseif kind == "Invincible" then
			spawnShockwave(UDim2.fromScale(0.29, 0.70), Color3.fromHex("#FDE047"), 230)
			local dome = Instance.new("Frame")
			dome.AnchorPoint = Vector2.new(0.5, 0.5)
			dome.Position = UDim2.fromScale(0.29, 0.70)
			dome.Size = UDim2.fromOffset(92, 92)
			dome.BackgroundColor3 = Color3.fromHex("#FDE047")
			dome.BackgroundTransparency = 0.62
			dome.BorderSizePixel = 0
			dome.ZIndex = 20
			dome.Parent = vfxLayer
			Theme.addCorner(dome, 99)
			Theme.addStroke(dome, Color3.fromHex("#FEF08A"), 3)
			local dtw = TweenService:Create(dome, TweenInfo.new(0.55), { Size = UDim2.fromOffset(156, 156), BackgroundTransparency = 1 })
			dtw:Play()
			dtw.Completed:Connect(function()
				dome:Destroy()
			end)
			spawnFloatingPopup(UDim2.fromScale(0.29, 0.44), "INVINCIBLE !", Color3.fromHex("#FDE047"), true)
		elseif kind == "Haste" then
			spawnShockwave(UDim2.fromScale(0.29, 0.72), Color3.fromHex("#38BDF8"), 200)
			spawnProjectileBeam(UDim2.fromScale(0.32, 0.66), UDim2.fromScale(enemyCurX, 0.68), sCol, false)
			spawnFloatingPopup(UDim2.fromScale(0.29, 0.44), "VITESSE +45% !", Color3.fromHex("#38BDF8"), true)
			flashEnemy()
		elseif kind == "Stun" then
			shakeMag = 6
			spawnShockwave(UDim2.fromScale(enemyCurX, 0.68), sCol, 220)
			spawnSlashVfx(UDim2.fromScale(enemyCurX, 0.66), sCol, true, true)
			spawnFloatingPopup(UDim2.fromScale(enemyCurX, 0.40), "ÉTOURDI !", Color3.fromHex("#C084FC"), true)
			flashEnemy()
		elseif kind == "Meteor" then
			shakeMag = 8
			local meteor = Instance.new("ImageLabel")
			meteor.AnchorPoint = Vector2.new(0.5, 0.5)
			meteor.Position = UDim2.fromScale(enemyCurX + 0.14, 0.05)
			meteor.Size = UDim2.fromOffset(96, 96)
			meteor.BackgroundTransparency = 1
			meteor.Image = AssetIds.VFX.FireExplosion
			meteor.ZIndex = 20
			meteor.Parent = vfxLayer
			local mtw = TweenService:Create(meteor, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.fromScale(enemyCurX, 0.68),
			})
			mtw:Play()
			mtw.Completed:Connect(function()
				meteor:Destroy()
				local crater = Instance.new("ImageLabel")
				crater.AnchorPoint = Vector2.new(0.5, 0.5)
				crater.Position = UDim2.fromScale(enemyCurX, 0.68)
				crater.Size = UDim2.fromOffset(110, 110)
				crater.BackgroundTransparency = 1
				crater.Image = AssetIds.VFX.FireExplosion
				crater.ZIndex = 21
				crater.Parent = vfxLayer
				local ctw = TweenService:Create(crater, TweenInfo.new(0.36, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Size = UDim2.fromOffset(280, 280),
					ImageTransparency = 1,
				})
				ctw:Play()
				ctw.Completed:Connect(function()
					crater:Destroy()
				end)
			end)
			flashEnemy()
		elseif kind == "Lightning" then
			shakeMag = 7
			for idx = 1, 2 do
				local bolt = Instance.new("ImageLabel")
				bolt.AnchorPoint = Vector2.new(0.5, 1)
				bolt.Position = UDim2.fromScale(enemyCurX + (idx - 1.5) * 0.04, 0.78)
				bolt.Size = UDim2.fromOffset(120, 340)
				bolt.Rotation = if idx == 1 then -8 else 8
				bolt.BackgroundTransparency = 1
				bolt.Image = AssetIds.VFX.LightningBolt
				bolt.ImageColor3 = sCol:Lerp(Color3.new(1, 1, 1), 0.55)
				bolt.ZIndex = 21
				bolt.Parent = vfxLayer
				local btw = TweenService:Create(bolt, TweenInfo.new(0.30), { Size = UDim2.fromOffset(80, 360), ImageTransparency = 1 })
				btw:Play()
				btw.Completed:Connect(function()
					bolt:Destroy()
				end)
			end
			spawnSlashVfx(UDim2.fromScale(enemyCurX, 0.66), sCol, true, false)
			flashEnemy()
		elseif kind == "Frost" then
			shakeMag = 5
			spawnShockwave(UDim2.fromScale(enemyCurX, 0.68), Color3.fromHex("#7CE8FF"), 210)
			for idx = 1, 2 do
				local bolt = Instance.new("ImageLabel")
				bolt.AnchorPoint = Vector2.new(0.5, 0.5)
				bolt.Position = UDim2.fromScale(enemyCurX + (idx - 1.5) * 0.05, 0.68)
				bolt.Size = UDim2.fromOffset(92, 92)
				bolt.Rotation = (idx - 1.5) * 28
				bolt.BackgroundTransparency = 1
				bolt.Image = AssetIds.VFX.StarBurst
				bolt.ImageColor3 = Color3.fromHex("#7CE8FF")
				bolt.ZIndex = 20
				bolt.Parent = vfxLayer
				local stw = TweenService:Create(bolt, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Size = UDim2.fromOffset(172, 172),
					ImageTransparency = 1,
				})
				stw:Play()
				stw.Completed:Connect(function()
					bolt:Destroy()
				end)
			end
			flashEnemy()
		elseif kind == "Cyclone" then
			shakeMag = 6
			spawnShockwave(UDim2.fromScale(enemyCurX, 0.72), sCol, 220)
			local tor = Instance.new("ImageLabel")
			tor.AnchorPoint = Vector2.new(0.5, 1)
			tor.Position = UDim2.fromScale(enemyCurX, 0.78)
			tor.Size = UDim2.fromOffset(128, 170)
			tor.BackgroundTransparency = 1
			tor.Image = AssetIds.VFX.Tornado
			tor.ImageColor3 = sCol:Lerp(Color3.new(1, 1, 1), 0.35)
			tor.ScaleType = Enum.ScaleType.Fit
			tor.ZIndex = 21
			tor.Parent = vfxLayer
			local tw = TweenService:Create(tor, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(180, 240),
				Position = UDim2.fromScale(enemyCurX, 0.74),
				ImageTransparency = 1,
			})
			tw:Play()
			tw.Completed:Connect(function()
				tor:Destroy()
			end)
			flashEnemy()
		elseif kind == "Berserk" then
			shakeMag = 5
			local flame = Instance.new("ImageLabel")
			flame.AnchorPoint = Vector2.new(0.5, 0.5)
			flame.Position = UDim2.fromScale(0.28, 0.72)
			flame.Size = UDim2.fromOffset(120, 120)
			flame.BackgroundTransparency = 1
			flame.Image = AssetIds.VFX.FireExplosion
			flame.ImageColor3 = sCol
			flame.ZIndex = 20
			flame.Parent = vfxLayer
			local tw = TweenService:Create(flame, TweenInfo.new(0.40), { Size = UDim2.fromOffset(240, 240), Rotation = 45, ImageTransparency = 1 })
			tw:Play()
			tw.Completed:Connect(function()
				flame:Destroy()
			end)
			flashEnemy()
		else
			-- Nova / Energy Beam + Painted StarBurst Explosion + Shockwave
			shakeMag = 7
			spawnProjectileBeam(UDim2.fromScale(0.32, 0.66), UDim2.fromScale(enemyCurX, 0.68), sCol:Lerp(Color3.new(1, 1, 1), 0.35), true)
			spawnShockwave(UDim2.fromScale(enemyCurX, 0.68), sCol, 240)
			local burst = Instance.new("ImageLabel")
			burst.AnchorPoint = Vector2.new(0.5, 0.5)
			burst.Position = UDim2.fromScale(enemyCurX, 0.66)
			burst.Size = UDim2.fromOffset(96, 96)
			burst.BackgroundTransparency = 1
			burst.Image = AssetIds.VFX.StarBurst
			burst.ImageColor3 = sCol:Lerp(Color3.new(1, 1, 1), 0.3)
			burst.ZIndex = 21
			burst.Parent = vfxLayer
			local tw = TweenService:Create(burst, TweenInfo.new(0.36), { Size = UDim2.fromOffset(250, 250), Rotation = 35, ImageTransparency = 1 })
			tw:Play()
			tw.Completed:Connect(function()
				burst:Destroy()
			end)
			flashEnemy()
		end
	end

	heartbeatConn = RunService.RenderStepped:Connect(function(dt: number)
		if not stage.Parent then
			heartbeatConn:Disconnect()
			return
		end
		local t = os.clock()
		if shakeMag > 0.2 then
			shakeMag = math.max(0, shakeMag - dt * 28)
			stage.Position = UDim2.fromOffset(math.sin(t * 65) * shakeMag, math.cos(t * 52) * shakeMag * 0.6)
		else
			shakeMag = 0
			stage.Position = UDim2.fromOffset(0, 0)
		end
		if enemyCurX > currentEnemyBaseX then
			enemyCurX = math.max(currentEnemyBaseX, enemyCurX - dt * 0.55)
		elseif enemyCurX < currentEnemyBaseX then
			enemyCurX = math.min(currentEnemyBaseX, enemyCurX + dt * 0.55)
		end
		local hop = math.abs(math.sin(t * 5.0)) * (if currentEnemyPx >= 200 then 0.014 else 0.025)
		enemyAnchor.Position = UDim2.fromScale(enemyCurX, currentEnemyBaseY - hop)
		bossAura.Size = UDim2.fromScale(1.12 + math.sin(t * 4) * 0.08, 0.36)

		local heroBob = math.sin(t * 3.2) * 0.012
		if heroHolder:GetAttribute("Attacking") ~= true then
			heroHolder.Position = UDim2.fromScale(0.29, 0.72 + heroBob)
		end

		-- Animate layered Hero Aura, Wings, Mount, Cloak, Weapon & Floating Artifact
		for _, ch in heroGraphic:GetChildren() do
			if ch:IsA("GuiObject") then
				if ch:GetAttribute("AnimateAura") == true then
					ch.Rotation = (t * 18) % 360
				elseif ch:GetAttribute("AnimateWing") == true then
					local flap = 1 + math.sin(t * 7.2) * 0.11
					ch.Size = UDim2.fromScale(1.14 * flap, 0.86 * (1 - math.sin(t * 7.2) * 0.04))
				elseif ch:GetAttribute("AnimateMount") == true then
					local baseY = (ch:GetAttribute("BaseY") :: number?) or 0.16
					ch.Position = UDim2.fromScale(0, baseY + math.sin(t * 4.2) * 0.018)
				elseif ch:GetAttribute("AnimateCloak") == true then
					ch.Rotation = -4 + math.sin(t * 4.5) * 5.5
				elseif ch:GetAttribute("AnimateArtifact") == true then
					local baseY = (ch:GetAttribute("BaseY") :: number?) or 0.25
					ch.Position = UDim2.fromScale(0.14, baseY + math.sin(t * 3.8) * 0.035)
					ch.Rotation = -14 + math.sin(t * 2.5) * 5
				elseif ch:GetAttribute("AnimateWeapon") == true and heroHolder:GetAttribute("Attacking") ~= true then
					ch.Rotation = -14 + math.sin(t * 3.2) * 4
				end
			end
		end

		for i, ps in petSlots do
			if ps.frame:GetAttribute("Attacking") ~= true then
				local pbob = math.sin(t * 4.2 + i * 1.3) * 0.018
				local sway = math.sin(t * 3.6 + i * 1.4) * 4.5
				local breath = math.sin(t * 4.2 + i) * 2.5
				ps.frame.Position = UDim2.fromScale(ps.basePos.X.Scale, ps.basePos.Y.Scale + pbob)
				ps.frame.Rotation = sway
				ps.frame.Size = UDim2.fromOffset(66 + breath, 66 - breath)
			end
		end

		-- Ambient floating motes around hero & pets
		ambientAcc += dt
		if ambientAcc >= 0.32 then
			ambientAcc = 0
			spawnAmbientMote(0.28, 0.72, currentAuraColor)
			if #petSlots > 0 then
				local ps = petSlots[math.random(1, #petSlots)]
				spawnAmbientMote(ps.basePos.X.Scale, ps.basePos.Y.Scale, ps.color)
			end
		end
	end)

	local function updateVisuals(c: Types.CombatSnapshot)
		local bgAsset = AssetIds.BACKGROUNDS[c.biomeIndex] or AssetIds.BACKGROUNDS[1] or ""
		if c.mode == "Dungeon" and c.dungeonId then
			local dDef = GameConfig.getDungeonDef(c.dungeonId)
			local dCol = if dDef then Color3.fromHex(dDef.accentHex) else Theme.COL_GOLD_MAIN
			if bgAsset ~= "" then
				bgImg.Image = bgAsset
				bgImg.ImageColor3 = dCol:Lerp(Color3.fromHex("#7D74B8"), 0.45)
				bgImg.Visible = true
				fallbackScenery.Visible = false
			else
				bgImg.Visible = false
				fallbackScenery.Visible = true
				skyGrad.Color = ColorSequence.new(dCol:Lerp(Color3.fromHex("#2E2040"), 0.55), Color3.fromHex("#4B3666"))
			end
			curBiome = -99
		elseif bgAsset ~= "" then
			bgImg.Image = bgAsset
			bgImg.ImageColor3 = Color3.new(1, 1, 1)
			bgImg.Visible = true
			fallbackScenery.Visible = false
		elseif c.biomeIndex ~= curBiome then
			curBiome = c.biomeIndex
			bgImg.Visible = false
			fallbackScenery.Visible = true
			local b = GameConfig.getBiomeDef(c.act)
			skyGrad.Color = ColorSequence.new(Color3.fromHex(b.skyHex), Color3.fromHex("#D8F1FF"))
			waterBand.BackgroundColor3 = Color3.fromHex(b.waterHex)
			grassGrad.Color = ColorSequence.new(Color3.fromHex(b.grassHex), Color3.fromHex(b.grassHex):Lerp(Color3.new(0, 0, 0), 0.25))
			templeWall.BackgroundColor3 = Color3.fromHex(b.stoneHex)
			for _, tc in treeCanopies do
				tc.BackgroundColor3 = Color3.fromHex(b.foliageHex)
			end
		end

		local scaleKind = c.enemyScaleKind or (if c.isBoss then "StoryBoss" else "Normal")
		local sizePx = 114
		if scaleKind == "GiantBoss" then
			local arenaH = combatArena.AbsoluteSize.Y
			sizePx = if arenaH > 80 then math.clamp(math.floor(arenaH * 0.58), 185, 230) else 210
			currentEnemyBaseX = 0.74
			currentEnemyBaseY = 0.63
			enemyHpBg.Size = UDim2.fromOffset(176, 13)
			enemyNameLbl.TextSize = 12
			enemyNameLbl.Size = UDim2.fromOffset(230, 18)
			enemyNameLbl.Position = UDim2.new(0.5, -115, 0, -24)
		elseif scaleKind == "StoryBoss" then
			sizePx = 172
			currentEnemyBaseX = 0.75
			currentEnemyBaseY = 0.64
			enemyHpBg.Size = UDim2.fromOffset(124, 12)
			enemyNameLbl.TextSize = 11
			enemyNameLbl.Size = UDim2.fromOffset(170, 18)
			enemyNameLbl.Position = UDim2.new(0.5, -85, 0, -30)
		elseif scaleKind == "ArenaHero" then
			sizePx = 138
			currentEnemyBaseX = 0.74
			currentEnemyBaseY = 0.70
			enemyHpBg.Size = UDim2.fromOffset(120, 12)
			enemyNameLbl.TextSize = 11
			enemyNameLbl.Size = UDim2.fromOffset(170, 18)
			enemyNameLbl.Position = UDim2.new(0.5, -85, 0, -30)
		else
			sizePx = 114
			currentEnemyBaseX = 0.76
			currentEnemyBaseY = 0.72
			enemyHpBg.Size = UDim2.fromOffset(92, 12)
			enemyNameLbl.TextSize = 10
			enemyNameLbl.Size = UDim2.fromOffset(150, 16)
			enemyNameLbl.Position = UDim2.new(0.5, -75, 0, -28)
		end
		currentEnemyPx = sizePx
		enemyAnchor.Size = UDim2.fromOffset(sizePx, sizePx)
		bossAura.Visible = c.isBoss
		enemyNameLbl.Text = c.enemyName or ""
		local spriteId = ""
		if c.enemySpriteId and c.enemySpriteId ~= "" then
			spriteId = c.enemySpriteId
		elseif c.isBoss then
			spriteId = (AssetIds.BOSSES_BY_BIOME and AssetIds.BOSSES_BY_BIOME[c.biomeIndex]) or AssetIds.BOSS
		else
			local bIdx = c.biomeIndex
			local primary = (AssetIds.ENEMIES_BY_BIOME and AssetIds.ENEMIES_BY_BIOME[bIdx]) or AssetIds.ENEMY
			local alt = (AssetIds.ENEMIES_ALT_BY_BIOME and AssetIds.ENEMIES_ALT_BY_BIOME[bIdx]) or primary
			local extra = AssetIds.ENEMIES_EXTRA_BY_BIOME and AssetIds.ENEMIES_EXTRA_BY_BIOME[bIdx]
			if extra and c.wave % 3 == 0 then
				spriteId = extra
			elseif c.wave % 2 == 0 then
				spriteId = alt
			else
				spriteId = primary
			end
		end

		if c.countdownSeconds and c.countdownSeconds > 0 then
			countdownBox.Visible = true
			cdModeLbl.Text = c.modeTitle or "DÉFI DE BOSS"
			cdDigitLbl.Text = tostring(c.countdownSeconds)
			if lastShownCd ~= c.countdownSeconds then
				lastShownCd = c.countdownSeconds
				AudioFeedback.play("Click")
				cdDigitLbl.TextSize = 62
				TweenService:Create(cdDigitLbl, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					TextSize = 46,
				}):Play()
			end
		else
			if lastShownCd ~= nil then
				lastShownCd = nil
				spawnFloatingPopup(UDim2.fromScale(0.50, 0.42), "COMBAT !", Theme.COL_GOLD_LIGHT, true)
			end
			countdownBox.Visible = false
		end

		if c.challengeResult then
			local res = c.challengeResult
			resultCard.Visible = true
			resTitleLbl.Text = res.title
			resTitleLbl.TextColor3 = if res.won then Theme.COL_GREEN_DARK else Theme.COL_RED_DARK
			resSubLbl.Text = res.subtitle
			resRewLbl.Text = res.rewardText
			retryBtn.Visible = res.canRetry
			nextBtn.Visible = res.canNext
			if not res.canNext and res.canRetry then
				retryBtn.Size = UDim2.fromScale(0.48, 1)
				retryBtn.Position = UDim2.fromScale(0, 0)
				exitBtn.Size = UDim2.fromScale(0.48, 1)
				exitBtn.Position = UDim2.fromScale(0.52, 0)
			elseif not res.canNext and not res.canRetry then
				exitBtn.Size = UDim2.fromScale(0.60, 1)
				exitBtn.Position = UDim2.fromScale(0.20, 0)
			else
				retryBtn.Size = UDim2.fromScale(0.32, 1)
				retryBtn.Position = UDim2.fromScale(0, 0)
				nextBtn.Size = UDim2.fromScale(0.32, 1)
				nextBtn.Position = UDim2.fromScale(0.34, 0)
				exitBtn.Size = UDim2.fromScale(0.32, 1)
				exitBtn.Position = UDim2.fromScale(0.68, 0)
			end
		else
			resultCard.Visible = false
		end
		if spriteId ~= "" then
			enemyImg.Image = spriteId
			enemyImg.Visible = true
			enemyFallback.Visible = false
		else
			enemyImg.Visible = false
			enemyFallback.Visible = true
			enemyFallback.BackgroundColor3 = Color3.fromHex(c.enemyColorHex)
		end

		local ratio = math.clamp(c.enemyHp / math.max(1, c.enemyMaxHp), 0, 1)
		enemyHpFill.Size = UDim2.fromScale(ratio, 1)
		enemyHpTxt.Text = `{Theme.formatNum(c.enemyHp)}/{Theme.formatNum(c.enemyMaxHp)}`

		local hRatio = math.clamp(c.heroHp / math.max(1, c.heroMaxHp), 0, 1)
		heroStageHpFill.Size = UDim2.fromScale(hRatio, 1)

		heroShieldDome.Visible = (c.heroShield or 0) > 0
		if c.isBoss and c.enemyTaunt then
			tauntBubble.Visible = true
			tauntBubble.Text = c.enemyTaunt
		else
			tauntBubble.Visible = false
		end
	end

	local function applyState(state: Types.ClientStateSnapshot)
		local p = state.profile
		local clsDef = GameConfig.getClassDef(p.heroClass or "novice")
		currentAuraColor = Color3.fromHex(clsDef.colorHex)

		local sigParts: { string } = {
			p.heroClass or "novice",
			p.equippedMountSkin or "none",
			p.equippedWingSkin or "none",
			p.equippedHeroAura or "none",
			p.equippedArtifact or "none",
			if p.wardrobe then `{p.wardrobe.bodyStyle}:{tostring(p.wardrobe.showHelmet)}:{tostring(p.wardrobe.showWings)}:{tostring(p.wardrobe.showMount)}:{tostring(p.wardrobe.showArtifact)}:{tostring(p.wardrobe.showAura)}:{p.wardrobe.weaponTransmog or ""}:{p.wardrobe.helmetTransmog or ""}` else "def",
		}
		for _, slot in GameConfig.SLOTS do
			local it = p.equipped[slot]
			table.insert(sigParts, if it then `{slot}:{it.rarity}` else `{slot}:n`)
		end
		local sig = table.concat(sigParts, "|")
		if sig ~= lastHeroSig then
			lastHeroSig = sig
			heroGraphic:Destroy()
			heroGraphic = Stage2D.buildHeroGraphic(heroHolder, p.equipped, p.heroClass, p.equippedMountSkin, p.equippedWingSkin, p.equippedHeroAura, p.wardrobe, p.equippedArtifact)
		end

		local pSig = table.concat(p.equippedPets, ",") .. "|" .. (p.equippedPetSkin or "none")
		if pSig ~= lastPetSig then
			lastPetSig = pSig
			petsContainer:ClearAllChildren()
			petSlots = {}
			for i, petId in p.equippedPets do
				if i > #PAL_ANCHORS then
					break
				end
				local def = GameConfig.getPetDef(petId)
				if def then
					local col = Color3.fromHex(def.visual.auraHex)
					local anchor = PAL_ANCHORS[i]
					local pf = Instance.new("Frame")
					pf.AnchorPoint = Vector2.new(0.5, 0.5)
					pf.Position = anchor
					pf.Size = UDim2.fromOffset(66, 66)
					pf.BackgroundTransparency = 1
					pf.ZIndex = 7
					pf.Parent = petsContainer
					AnimeRenderer.buildAnimePet(pf, def, p.equippedPetSkin, 7)
					table.insert(petSlots, { id = petId, frame = pf, basePos = anchor, color = col })
				end
			end
		end

		updateVisuals(state.combat)
	end

	local function playCombatTick(c: Types.CombatSnapshot)
		if c.enemyDefeated then
			enemyCurX = 1.08
			spawnCoinShower()
			-- Subtle parallax scroll march between waves
			if bgImg.Visible then
				bgImg.Position = UDim2.fromOffset(0, 0)
				bgImg.Size = UDim2.fromScale(1.08, 1)
				local marchTw = TweenService:Create(bgImg, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Position = UDim2.fromScale(-0.06, 0),
				})
				marchTw:Play()
				marchTw.Completed:Connect(function()
					if bgImg.Parent then
						bgImg.Position = UDim2.fromOffset(0, 0)
						bgImg.Size = UDim2.fromScale(1, 1)
					end
				end)
			end
			if wasBoss then
				AudioFeedback.play("Victory")
				shakeMag = math.max(shakeMag, 8)
				showBanner("BOSS VAINCU !", "Butin & Progression débloqués", Theme.COL_GOLD_LIGHT, 1.8, true)
			end
		end
		if lastAct ~= nil and c.act ~= lastAct and c.mode ~= "Dungeon" then
			local bDef = GameConfig.getBiomeDef(c.act)
			AudioFeedback.play("RareDrop")
			showBanner(`ACTE {c.act}`, bDef.name, Color3.fromHex(bDef.skyHex):Lerp(Theme.COL_GOLD_LIGHT, 0.5), 2.1, false)
		end
		lastAct = c.act
		wasBoss = c.isBoss
		updateVisuals(c)

		if c.heroDied then
			shakeMag = 9
			koFlash.BackgroundTransparency = 0.45
			TweenService:Create(koFlash, TweenInfo.new(0.55), { BackgroundTransparency = 1 }):Play()
			spawnFloatingPopup(UDim2.fromScale(0.28, 0.42), "HÉROS KO !", Theme.COL_RED_LIGHT, true)
		end

		if c.classPassiveProc then
			spawnFloatingPopup(UDim2.fromScale(0.28, 0.36), `{c.classPassiveProc}!`, Color3.fromHex("#FFE066"), false)
		end
		if c.artifactProc then
			spawnFloatingPopup(UDim2.fromScale(0.34, 0.40), `★ {c.artifactProc}`, Color3.fromHex("#38BDF8"), true)
			spawnProjectileBeam(UDim2.fromScale(0.32, 0.56), UDim2.fromScale(enemyCurX, 0.66), Color3.fromHex("#38BDF8"), true)
		end
		if c.mountProc then
			spawnFloatingPopup(UDim2.fromScale(0.24, 0.30), `⚡ {c.mountProc}`, Color3.fromHex("#A855F7"), true)
		end
		if c.heroStunnedEnemy then
			spawnFloatingPopup(UDim2.fromScale(enemyCurX, 0.38), "ÉTOURDI !", Color3.fromHex("#C084FC"), true)
		end

		if c.skillTriggered then
			local skDef = GameConfig.getSkillDef(c.skillTriggered)
			local sCol = if skDef then Color3.fromHex(skDef.colorHex) else Color3.fromHex("#FF8A2B")
			AudioFeedback.play("Spell")
			if skDef then
				playSpellAnimation(skDef.kind, sCol)
			end
			if c.skillDamage then
				local tag = if skDef then `{skDef.shortTag} -{Theme.formatNum(c.skillDamage)}!` else `-{c.skillDamage}`
				spawnFloatingPopup(UDim2.fromScale(enemyCurX, 0.44), tag, sCol, true)
			end
		end

		if c.palAttackId then
			for _, ps in petSlots do
				if ps.id == c.palAttackId then
					local pCol = if c.palColorHex then Color3.fromHex(c.palColorHex) else ps.color
					-- Companion forward lunge + bounce
					ps.frame:SetAttribute("Attacking", true)
					ps.frame.Rotation = 0
					local pLunge = TweenService:Create(ps.frame, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Position = UDim2.fromScale(ps.basePos.X.Scale + 0.05, ps.basePos.Y.Scale - 0.03),
						Size = UDim2.fromOffset(74, 74),
					})
					pLunge:Play()
					pLunge.Completed:Connect(function()
						if ps.frame.Parent then
							local pRet = TweenService:Create(ps.frame, TweenInfo.new(0.12), {
								Position = ps.basePos,
								Size = UDim2.fromOffset(66, 66),
							})
							pRet:Play()
							pRet.Completed:Connect(function()
								ps.frame:SetAttribute("Attacking", false)
							end)
						end
					end)

					local effKind = c.palEffectKind
					if effKind == "ShieldHeal" then
						spawnShockwave(UDim2.fromScale(0.29, 0.70), pCol, 140)
						local smoke = Instance.new("ImageLabel")
						smoke.AnchorPoint = Vector2.new(0.5, 0.5)
						smoke.Position = UDim2.fromScale(0.29, 0.70)
						smoke.Size = UDim2.fromOffset(68, 68)
						smoke.BackgroundTransparency = 1
						smoke.Image = AssetIds.VFX.MagicSmoke
						smoke.ImageColor3 = pCol
						smoke.ZIndex = 20
						smoke.Parent = vfxLayer
						local stw = TweenService:Create(smoke, TweenInfo.new(0.32), { Size = UDim2.fromOffset(148, 140), ImageTransparency = 1 })
						stw:Play()
						stw.Completed:Connect(function()
							smoke:Destroy()
						end)
					elseif effKind == "Lightning" then
						local bolt = Instance.new("ImageLabel")
						bolt.AnchorPoint = Vector2.new(0.5, 1)
						bolt.Position = UDim2.fromScale(enemyCurX, 0.76)
						bolt.Size = UDim2.fromOffset(74, 210)
						bolt.BackgroundTransparency = 1
						bolt.Image = AssetIds.VFX.LightningBolt
						bolt.ImageColor3 = pCol:Lerp(Color3.new(1, 1, 1), 0.4)
						bolt.ZIndex = 20
						bolt.Parent = vfxLayer
						local btw = TweenService:Create(bolt, TweenInfo.new(0.24), { Size = UDim2.fromOffset(52, 224), ImageTransparency = 1 })
						btw:Play()
						btw.Completed:Connect(function()
							bolt:Destroy()
						end)
					elseif effKind == "GoldSurge" then
						for g = 1, 3 do
							local coin = Instance.new("ImageLabel")
							coin.AnchorPoint = Vector2.new(0.5, 0.5)
							coin.Position = UDim2.fromScale(enemyCurX + (g - 2) * 0.03, 0.64)
							coin.Size = UDim2.fromOffset(26, 26)
							coin.BackgroundTransparency = 1
							coin.Image = AssetIds.VFX.GoldCoin
							coin.ZIndex = 20
							coin.Parent = vfxLayer
							local ctw = TweenService:Create(coin, TweenInfo.new(0.34, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
								Position = UDim2.fromScale(enemyCurX + (g - 2) * 0.05, 0.46),
								ImageTransparency = 1,
							})
							ctw:Play()
							ctw.Completed:Connect(function()
								coin:Destroy()
							end)
						end
					else
						local isBlast = effKind == "InfinityBlast" or effKind == "Burst"
						local dx = enemyCurX - ps.basePos.X.Scale
						local dy = 0.68 - ps.basePos.Y.Scale
						local proj = Instance.new("ImageLabel")
						proj.AnchorPoint = Vector2.new(0.5, 0.5)
						proj.Position = ps.basePos
						proj.Size = if isBlast then UDim2.fromOffset(58, 42) else UDim2.fromOffset(44, 34)
						proj.Rotation = math.deg(math.atan2(dy, dx))
						proj.BackgroundTransparency = 1
						proj.Image = if isBlast then AssetIds.VFX.EnergyBeam else AssetIds.VFX.HitStarburst
						proj.ImageColor3 = pCol
						proj.ZIndex = 19
						proj.Parent = vfxLayer
						local tw = TweenService:Create(proj, TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
							Position = UDim2.fromScale(enemyCurX, 0.68),
						})
						tw:Play()
						tw.Completed:Connect(function()
							proj:Destroy()
							if not vfxLayer.Parent then
								return
							end
							if effKind == "BurnDot" then
								local fire = Instance.new("ImageLabel")
								fire.AnchorPoint = Vector2.new(0.5, 0.5)
								fire.Position = UDim2.fromScale(enemyCurX, 0.68)
								fire.Size = UDim2.fromOffset(56, 56)
								fire.BackgroundTransparency = 1
								fire.Image = AssetIds.VFX.FireExplosion
								fire.ImageColor3 = pCol
								fire.ZIndex = 20
								fire.Parent = vfxLayer
								local ftw = TweenService:Create(fire, TweenInfo.new(0.22), { Size = UDim2.fromOffset(118, 118), ImageTransparency = 1 })
								ftw:Play()
								ftw.Completed:Connect(function()
									fire:Destroy()
								end)
							elseif effKind == "MultiHit" or effKind == "CritStrike" or effKind == "ShadowStrike" then
								spawnSlashVfx(UDim2.fromScale(enemyCurX, 0.66), pCol, effKind == "CritStrike", effKind == "MultiHit")
							else
								spawnShockwave(UDim2.fromScale(enemyCurX, 0.68), pCol, 150)
								local pop = Instance.new("ImageLabel")
								pop.AnchorPoint = Vector2.new(0.5, 0.5)
								pop.Position = UDim2.fromScale(enemyCurX, 0.68)
								pop.Size = UDim2.fromOffset(42, 42)
								pop.BackgroundTransparency = 1
								pop.Image = AssetIds.VFX.HitStarburst
								pop.ImageColor3 = pCol
								pop.ZIndex = 20
								pop.Parent = vfxLayer
								local ptw = TweenService:Create(pop, TweenInfo.new(0.15), { Size = UDim2.fromOffset(78, 78), ImageTransparency = 1 })
								ptw:Play()
								ptw.Completed:Connect(function()
									pop:Destroy()
								end)
							end
						end)
					end
					if c.palEffectName then
						spawnFloatingPopup(UDim2.fromScale(ps.basePos.X.Scale, ps.basePos.Y.Scale - 0.08), c.palEffectName, pCol, false)
					end
					break
				end
			end
		end

		if c.heroDealt then
			heroHolder:SetAttribute("Attacking", true)
			local wpnObj = heroGraphic:FindFirstChild("HeroWeaponOverlay")
			if wpnObj and wpnObj:IsA("ImageLabel") then
				TweenService:Create(wpnObj, TweenInfo.new(0.08), { Rotation = 44 }):Play()
			end
			local dash = TweenService:Create(heroHolder, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.fromScale(0.37, 0.71),
				Size = UDim2.fromOffset(132, 118),
			})
			dash:Play()
			dash.Completed:Connect(function()
				if wpnObj and wpnObj.Parent and wpnObj:IsA("ImageLabel") then
					TweenService:Create(wpnObj, TweenInfo.new(0.12), { Rotation = -14 }):Play()
				end
				local back = TweenService:Create(heroHolder, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Position = UDim2.fromScale(0.29, 0.72),
					Size = UDim2.fromOffset(124, 124),
				})
				back:Play()
				back.Completed:Connect(function()
					heroHolder:SetAttribute("Attacking", false)
				end)
			end)
			local popCol = if c.heroCombo then Color3.fromHex("#FFB627") elseif c.heroCrit then Color3.fromHex("#FF5252") else Color3.new(1, 1, 1)
			local prefix = if c.heroCombo then "Combo " elseif c.heroCrit then "CRIT " else ""
			local isBig = (c.heroCrit or c.heroCombo) == true
			AudioFeedback.play(if isBig then "Crit" else "Hit")
			if c.heroClassBranch == "Archer" or c.heroClassBranch == "Mage" then
				local bCol = if c.heroClassBranch == "Archer" then Color3.fromHex("#7CE8FF") else Color3.fromHex("#C084FC")
				spawnProjectileBeam(UDim2.fromScale(0.33, 0.66), UDim2.fromScale(enemyCurX, 0.68), bCol, isBig)
			end
			spawnSlashVfx(UDim2.fromScale(enemyCurX, 0.66), popCol, isBig, c.heroCombo == true)
			flashEnemy()
			if isBig then
				shakeMag = math.max(shakeMag, 4)
				spawnShockwave(UDim2.fromScale(enemyCurX, 0.66), popCol, 175)
			end
			if c.heroCombo then
				spawnFloatingPopup(UDim2.fromScale(0.29, 0.44), "Combo", Color3.fromHex("#FFE062"), true)
			end
			spawnFloatingPopup(UDim2.fromScale(enemyCurX - 0.03, 0.66), `{prefix}-{Theme.formatNum(c.heroDealt)}`, popCol, isBig)
		end

		if c.enemyDealt and c.enemyDealt > 0 then
			enemyCurX = math.max(0.68, enemyCurX - 0.06)
			local bodyObj = heroGraphic:FindFirstChild("HeroBodySprite")
			if bodyObj and bodyObj:IsA("ImageLabel") then
				bodyObj.ImageColor3 = Color3.fromHex("#FF9C9C")
				task.delay(0.10, function()
					if bodyObj.Parent then
						bodyObj.ImageColor3 = Color3.new(1, 1, 1)
					end
				end)
			end
			spawnFloatingPopup(UDim2.fromScale(0.28, 0.54), `-{c.enemyDealt}`, Color3.fromHex("#FF6B6B"), false)
		elseif c.heroDodged then
			enemyCurX = math.max(0.68, enemyCurX - 0.05)
			if heroHolder:GetAttribute("Attacking") ~= true then
				heroHolder:SetAttribute("Attacking", true)
				local ev = TweenService:Create(heroHolder, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Position = UDim2.fromScale(0.24, 0.71),
				})
				ev:Play()
				ev.Completed:Connect(function()
					if heroHolder.Parent then
						local evBack = TweenService:Create(heroHolder, TweenInfo.new(0.11), { Position = UDim2.fromScale(0.29, 0.72) })
						evBack:Play()
						evBack.Completed:Connect(function()
							heroHolder:SetAttribute("Attacking", false)
						end)
					end
				end)
			end
			spawnFloatingPopup(UDim2.fromScale(0.28, 0.48), "Évasion", Color3.fromHex("#50C8FF"), true)
		end

		if c.heroCounter then
			spawnShockwave(UDim2.fromScale(enemyCurX, 0.66), Color3.fromHex("#FF8A2B"), 165)
			spawnFloatingPopup(UDim2.fromScale(enemyCurX, 0.48), "Contre !", Color3.fromHex("#FF8A2B"), true)
		end
	end

	local function playForgeVfx(rarityColor: Color3)
		AudioFeedback.play("Forge")
		local cPop = TweenService:Create(chestFrame, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(68, 56) })
		cPop:Play()
		cPop.Completed:Connect(function()
			TweenService:Create(chestFrame, TweenInfo.new(0.14), { Size = UDim2.fromOffset(56, 46) }):Play()
		end)
		local ring = Instance.new("Frame")
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.Position = UDim2.fromScale(0.29, 0.72)
		ring.Size = UDim2.fromOffset(40, 40)
		ring.BackgroundTransparency = 1
		ring.ZIndex = 19
		ring.Parent = vfxLayer
		Theme.addCorner(ring, 99)
		Theme.addStroke(ring, rarityColor, 4)
		local tw = TweenService:Create(ring, TweenInfo.new(0.36), { Size = UDim2.fromOffset(195, 195) })
		tw:Play()
		tw.Completed:Connect(function()
			ring:Destroy()
		end)
	end

	local function playRarityCinematic(rarityName: string, rarityColor: Color3, subtitle: string)
		local isTop = rarityName ~= "Légendaire" and rarityName ~= "Legendary"
		AudioFeedback.play(if isTop then "Victory" else "RareDrop")
		shakeMag = math.max(shakeMag, 6)
		showBanner(`★ {string.upper(rarityName)} ★`, subtitle, rarityColor, 2.0, true)
	end

	return {
		applyState = applyState,
		playCombatTick = playCombatTick,
		playForgeVfx = playForgeVfx,
		playRarityCinematic = playRarityCinematic,
		destroy = function()
			heartbeatConn:Disconnect()
			stage:Destroy()
		end,
	}
end

return Stage2D
