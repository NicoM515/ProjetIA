--!strict
-- Rich 2D Illustrated Sprite Icons for Nav, Currencies, Skills, Dungeons & Shop Bundles

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local AssetIds = require(Shared:WaitForChild("AssetIds") :: ModuleScript)
local Theme = require(script.Parent.Theme)

local ArtIcons = {}

local function makeImg(parent: Instance, imageId: string, size: UDim2, pos: UDim2, z: number, rot: number?, tint: Color3?): ImageLabel
	local img = Instance.new("ImageLabel")
	img.AnchorPoint = Vector2.new(0.5, 0.5)
	img.Size = size
	img.Position = pos
	img.BackgroundTransparency = 1
	img.Image = imageId
	img.ScaleType = Enum.ScaleType.Fit
	img.ZIndex = z
	if rot then
		img.Rotation = rot
	end
	if tint then
		img.ImageColor3 = tint
	end
	img.Parent = parent

	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1
	ratio.Parent = img
	return img
end

function ArtIcons.build(parent: Instance, kind: string, size: UDim2, pos: UDim2, accent: Color3?, baseZ: number?): Frame
	local z = baseZ or (if parent:IsA("GuiObject") then parent.ZIndex + 2 else 15)
	local col = accent or Theme.COL_GOLD_MAIN
	local box = Instance.new("Frame")
	box.Name = `Icon_{kind}`
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Size = size
	box.Position = pos
	box.BackgroundTransparency = 1
	box.ZIndex = z
	box.Parent = parent

	local boxRatio = Instance.new("UIAspectRatioConstraint")
	boxRatio.AspectRatio = 1
	boxRatio.Parent = box

	local iconId = AssetIds.UI_ICONS[kind]
	local gemId = AssetIds.UI_ICONS.Diamond
	local coinId = AssetIds.UI_ICONS.GoldCoin
	local petTicketId = AssetIds.UI_ICONS.PetTicket
	local skillTicketId = AssetIds.UI_ICONS.SkillTicket

	if kind == "GemPileMed" then
		makeImg(box, gemId, UDim2.fromScale(0.68, 0.68), UDim2.fromScale(0.35, 0.56), z, -14)
		makeImg(box, gemId, UDim2.fromScale(0.76, 0.76), UDim2.fromScale(0.64, 0.44), z + 1, 10)
	elseif kind == "GemPileRoyal" then
		makeImg(box, gemId, UDim2.fromScale(0.62, 0.62), UDim2.fromScale(0.24, 0.56), z, -16, Color3.fromHex("#A5F3FC"))
		makeImg(box, gemId, UDim2.fromScale(0.62, 0.62), UDim2.fromScale(0.76, 0.56), z, 16, Color3.fromHex("#E9D5FF"))
		makeImg(box, gemId, UDim2.fromScale(0.84, 0.84), UDim2.fromScale(0.50, 0.46), z + 1, 0)
	elseif kind == "SummonCrate" then
		makeImg(box, AssetIds.PROPS.Chest, UDim2.fromScale(0.86, 0.86), UDim2.fromScale(0.50, 0.58), z)
		makeImg(box, petTicketId, UDim2.fromScale(0.48, 0.48), UDim2.fromScale(0.32, 0.28), z + 1, -18)
		makeImg(box, skillTicketId, UDim2.fromScale(0.48, 0.48), UDim2.fromScale(0.68, 0.28), z + 2, 16)
	elseif kind == "DungeonChest" then
		makeImg(box, AssetIds.PROPS.Chest, UDim2.fromScale(0.88, 0.88), UDim2.fromScale(0.50, 0.56), z)
		makeImg(box, coinId, UDim2.fromScale(0.42, 0.42), UDim2.fromScale(0.74, 0.30), z + 1, 10)
	elseif kind == "StarterChest" then
		makeImg(box, AssetIds.PROPS.Chest, UDim2.fromScale(0.88, 0.88), UDim2.fromScale(0.50, 0.56), z)
		makeImg(box, gemId, UDim2.fromScale(0.44, 0.44), UDim2.fromScale(0.74, 0.28), z + 1, 12)
	elseif kind == "SlotPlus" then
		makeImg(box, petTicketId, UDim2.fromScale(0.92, 0.92), UDim2.fromScale(0.46, 0.50), z)
		local plus = Theme.makeLabel(box, "+3", UDim2.fromScale(0.46, 0.42), UDim2.fromScale(0.56, 0.58), Theme.COL_GOLD_LIGHT, 14, Enum.TextXAlignment.Center, true)
		plus.ZIndex = z + 2
	elseif iconId and iconId ~= "" then
		makeImg(box, iconId, UDim2.fromScale(0.98, 0.98), UDim2.fromScale(0.50, 0.50), z)
	else
		makeImg(box, coinId, UDim2.fromScale(0.92, 0.92), UDim2.fromScale(0.50, 0.50), z, nil, col)
	end

	return box
end

return ArtIcons
