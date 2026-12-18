--!strict
-- 2D Hand-Painted Anime Companion Renderer + Mount / Warpport Skins + Hero Wings + Hero Auras + Pet Aura Skins

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local AssetIds = require(Shared:WaitForChild("AssetIds") :: ModuleScript)
local GameConfig = require(Shared:WaitForChild("GameConfig") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)
local Theme = require(script.Parent.Theme)

local AnimeRenderer = {}

local SKIN_TINTS: { [string]: Color3 } = {
	pskin_emerald = Color3.fromHex("#6EE7B7"),
	pskin_thunder = Color3.fromHex("#FDE047"),
	pskin_amaterasu = Color3.fromHex("#EF4444"),
	pskin_prism = Color3.fromHex("#F472B6"),
	pskin_golden = Color3.fromHex("#FFE066"),
	pskin_celestial = Color3.fromHex("#E0F2FE"),
}

local MOUNT_TINTS: { [string]: Color3 } = {
	mount_jade_cloud = Color3.fromHex("#6EE7B7"),
	mount_solar_blade = Color3.fromHex("#FCD34D"),
	mount_frost_wolf = Color3.fromHex("#93C5FD"),
	mount_mecha_wings = Color3.fromHex("#A5F3FC"),
	mount_crimson_warp = Color3.fromHex("#FDA4AF"),
	mount_phoenix_throne = Color3.fromHex("#FF9F68"),
	mount_abyss_dragon = Color3.fromHex("#FB7185"),
	mount_celestial_halo = Color3.fromHex("#FEF08A"),
}

function AnimeRenderer.buildAnimePet(parent: Instance, petDef: Types.PetDef, petSkinId: string?, baseZ: number?): Frame
	local z = baseZ or (if parent:IsA("GuiObject") then parent.ZIndex + 1 else 10)
	local rCol = GameConfig.RARITIES[petDef.rarity].color
	local skinDef = if petSkinId then GameConfig.getPetSkinDef(petSkinId) else nil

	local wrap = Instance.new("Frame")
	wrap.Name = `AnimePet_{petDef.id}`
	wrap.Size = UDim2.fromScale(1, 1)
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = z
	wrap.Parent = parent

	local sh = Instance.new("Frame")
	sh.AnchorPoint = Vector2.new(0.5, 0.5)
	sh.Position = UDim2.fromScale(0.5, 0.91)
	sh.Size = UDim2.fromScale(0.64, 0.14)
	sh.BackgroundColor3 = Color3.fromHex("#1A100A")
	sh.BackgroundTransparency = 0.64
	sh.BorderSizePixel = 0
	sh.ZIndex = z
	sh.Parent = wrap
	Theme.addCorner(sh, 99)

	local skinImgId = if petSkinId then AssetIds.PET_SKINS[petSkinId] else nil
	if skinDef and skinImgId and skinImgId ~= "" then
		local auraImg = Instance.new("ImageLabel")
		auraImg.AnchorPoint = Vector2.new(0.5, 0.5)
		auraImg.Position = UDim2.fromScale(0.5, 0.50)
		auraImg.Size = UDim2.fromScale(1.08, 1.08)
		auraImg.BackgroundTransparency = 1
		auraImg.Image = skinImgId
		auraImg.ImageTransparency = 0.14
		auraImg.ScaleType = Enum.ScaleType.Fit
		if petSkinId and SKIN_TINTS[petSkinId] then
			auraImg.ImageColor3 = SKIN_TINTS[petSkinId]
		end
		auraImg.ZIndex = z + 1
		auraImg.Parent = wrap
		local aRatio = Instance.new("UIAspectRatioConstraint")
		aRatio.AspectRatio = 1
		aRatio.Parent = auraImg
	elseif petDef.powerRank >= 4 then
		local glow = Instance.new("Frame")
		glow.AnchorPoint = Vector2.new(0.5, 0.5)
		glow.Position = UDim2.fromScale(0.5, 0.54)
		glow.Size = UDim2.fromScale(0.84, 0.84)
		glow.BackgroundColor3 = rCol
		glow.BackgroundTransparency = 0.84
		glow.BorderSizePixel = 0
		glow.ZIndex = z + 1
		glow.Parent = wrap
		Theme.addCorner(glow, 99)
	end

	local petImgId = AssetIds.getCompanionSprite(petDef.id)
	local sprite = Instance.new("ImageLabel")
	sprite.Name = "PetSprite"
	sprite.AnchorPoint = Vector2.new(0.5, 0.5)
	sprite.Position = UDim2.fromScale(0.5, 0.48)
	sprite.Size = UDim2.fromScale(0.96, 0.96)
	sprite.BackgroundTransparency = 1
	sprite.Image = petImgId
	sprite.ScaleType = Enum.ScaleType.Fit
	sprite.ZIndex = z + 2
	sprite.Parent = wrap

	local sRatio = Instance.new("UIAspectRatioConstraint")
	sRatio.AspectRatio = 1
	sRatio.Parent = sprite

	return wrap
end

function AnimeRenderer.buildMountVisual(parent: Instance, mountDef: Types.MountSkinDef, baseZ: number?, isStage: boolean?): Frame
	local z = baseZ or (if parent:IsA("GuiObject") then parent.ZIndex + 1 else 6)
	local wrap = Instance.new("Frame")
	wrap.Name = `Mount_{mountDef.id}`
	wrap.Size = UDim2.fromScale(1, 1)
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = z
	wrap.Parent = parent

	local mountId = AssetIds.MOUNTS[mountDef.id] or AssetIds.UI_ICONS.Dungeons
	local img = Instance.new("ImageLabel")
	img.AnchorPoint = Vector2.new(0.5, 0.5)
	img.Position = if isStage then UDim2.fromScale(0.50, 0.68) else UDim2.fromScale(0.50, 0.50)
	img.Size = if isStage then UDim2.fromScale(1.22, 0.94) else UDim2.fromScale(0.96, 0.96)
	img.BackgroundTransparency = 1
	img.Image = mountId
	img.ScaleType = Enum.ScaleType.Fit
	local tint = if mountDef.id ~= "mount_cloud" then MOUNT_TINTS[mountDef.id] else nil
	if tint then
		img.ImageColor3 = tint
	end
	img.ZIndex = z
	img.Parent = wrap

	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1
	ratio.Parent = img

	return wrap
end

function AnimeRenderer.buildWingVisual(parent: Instance, wingDef: Types.WingSkinDef, baseZ: number?, isStage: boolean?): Frame
	local z = baseZ or (if parent:IsA("GuiObject") then parent.ZIndex + 1 else 7)
	local wrap = Instance.new("Frame")
	wrap.Name = `Wing_{wingDef.id}`
	wrap.Size = UDim2.fromScale(1, 1)
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = z
	wrap.Parent = parent

	local wingId = AssetIds.WINGS[wingDef.style] or AssetIds.WINGS.Feather
	local img = Instance.new("ImageLabel")
	img.AnchorPoint = Vector2.new(0.5, 0.5)
	img.Position = if isStage then UDim2.fromScale(0.47, 0.50) else UDim2.fromScale(0.50, 0.50)
	img.Size = if isStage then UDim2.fromScale(1.34, 0.98) else UDim2.fromScale(0.96, 0.96)
	img.BackgroundTransparency = 1
	img.Image = wingId
	img.ImageColor3 = Color3.new(1, 1, 1):Lerp(Color3.fromHex(wingDef.primaryHex), 0.45)
	img.ScaleType = Enum.ScaleType.Fit
	img.ZIndex = z
	img.Parent = wrap

	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1
	ratio.Parent = img

	return wrap
end

function AnimeRenderer.buildHeroAuraVisual(parent: Instance, auraDef: Types.HeroAuraDef, baseZ: number?, isStage: boolean?): Frame
	local z = baseZ or (if parent:IsA("GuiObject") then parent.ZIndex + 1 else 5)
	local wrap = Instance.new("Frame")
	wrap.Name = `HeroAura_{auraDef.id}`
	wrap.Size = UDim2.fromScale(1, 1)
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = z
	wrap.Parent = parent

	local auraId = AssetIds.HERO_AURAS[auraDef.id] or AssetIds.PET_SKINS.pskin_cursed
	local img = Instance.new("ImageLabel")
	img.AnchorPoint = Vector2.new(0.5, 0.5)
	img.Position = UDim2.fromScale(0.50, 0.52)
	img.Size = if isStage then UDim2.fromScale(1.16, 1.16) else UDim2.fromScale(0.96, 0.96)
	img.BackgroundTransparency = 1
	img.Image = auraId
	img.ImageColor3 = Color3.fromHex(auraDef.primaryHex)
	img.ImageTransparency = if isStage then 0.16 else 0.04
	img.ScaleType = Enum.ScaleType.Fit
	img.ZIndex = z
	img.Parent = wrap

	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1
	ratio.Parent = img

	return wrap
end

function AnimeRenderer.buildPetSkinPreview(parent: Instance, skinDef: Types.PetSkinDef, baseZ: number?): Frame
	local z = baseZ or (if parent:IsA("GuiObject") then parent.ZIndex + 1 else 10)
	local wrap = Instance.new("Frame")
	wrap.Name = `PetSkin_{skinDef.id}`
	wrap.Size = UDim2.fromScale(1, 1)
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = z
	wrap.Parent = parent

	local skinId = AssetIds.PET_SKINS[skinDef.id] or AssetIds.UI_ICONS.CloverLuck
	local img = Instance.new("ImageLabel")
	img.AnchorPoint = Vector2.new(0.5, 0.5)
	img.Position = UDim2.fromScale(0.5, 0.5)
	img.Size = UDim2.fromScale(0.96, 0.96)
	img.BackgroundTransparency = 1
	img.Image = skinId
	img.ScaleType = Enum.ScaleType.Fit
	local tint = SKIN_TINTS[skinDef.id]
	if tint then
		img.ImageColor3 = tint
	end
	img.ZIndex = z + 1
	img.Parent = wrap

	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1
	ratio.Parent = img

	return wrap
end

return AnimeRenderer
