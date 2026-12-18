--!strict
-- 28 Authentic Hand-Painted 2D Companions across 6 Rotating Universe Banners + 12 Mounts + 8 Wings + 8 Hero Auras + 10 Pet Skins

local Types = require(script.Parent.Types)

local AnimePetsConfig = {}

AnimePetsConfig.ROTATION_SECONDS = 1800 -- 30 minutes rotating Featured Secret banner

AnimePetsConfig.ANIME_ORDER = {
	"JJK",
	"DragonBall",
	"Naruto",
	"OnePiece",
	"DemonSlayer",
	"SoloLeveling",
} :: { Types.AnimeId }

AnimePetsConfig.ANIME_LABELS = {
	JJK = "Jujutsu Kaisen",
	DragonBall = "Dragon Ball",
	Naruto = "Naruto",
	OnePiece = "One Piece",
	DemonSlayer = "Demon Slayer",
	SoloLeveling = "Solo Leveling",
} :: { [Types.AnimeId]: string }

AnimePetsConfig.BANNER_META = {
	JJK = {
		id = "JJK",
		title = "Bannière Jujutsu",
		subtitle = "Fléaux & Énergie Occulte • Secret: Gojo",
		accentHex = "#45D4FF",
		featuredSecretId = "gojo",
	},
	DragonBall = {
		id = "DragonBall",
		title = "Bannière Saiyans",
		subtitle = "Ki Divin & Ultra Instinct • Secret: Goku UI",
		accentHex = "#FF9F43",
		featuredSecretId = "goku_ui",
	},
	Naruto = {
		id = "Naruto",
		title = "Bannière Shinobis",
		subtitle = "Sharingan & Mode Baryon • Secret: Naruto Baryon",
		accentHex = "#FF6B2B",
		featuredSecretId = "naruto_baryon",
	},
	OnePiece = {
		id = "OnePiece",
		title = "Bannière Pirates",
		subtitle = "Haki des Rois & Gear 5 • Secret: Luffy Gear 5",
		accentHex = "#E63946",
		featuredSecretId = "luffy_g5",
	},
	DemonSlayer = {
		id = "DemonSlayer",
		title = "Bannière Pourfendeurs",
		subtitle = "Souffle du Soleil • Secret: Yoriichi",
		accentHex = "#20C997",
		featuredSecretId = "yoriichi",
	},
	SoloLeveling = {
		id = "SoloLeveling",
		title = "Bannière Ombres",
		subtitle = "Chevaliers d'Ombre • Secret: Igris Rouge",
		accentHex = "#8B5CF6",
		featuredSecretId = "igris",
	},
} :: { [Types.AnimeId]: { id: Types.AnimeId, title: string, subtitle: string, accentHex: string, featuredSecretId: string } }

local function makePet(
	id: string,
	name: string,
	anime: Types.AnimeId,
	role: Types.PetRole,
	powerRank: number,
	rarity: Types.RarityId,
	colorHex: string,
	accentHex: string,
	bonusType: Types.PetBonusType,
	baseValue: number,
	perLevel: number,
	ownedAtkBonus: number,
	effectName: string,
	effectKind: Types.PetEffectKind,
	effectPower: number,
	description: string,
	auraHex: string
): Types.PetDef
	return {
		id = id,
		name = name,
		anime = anime,
		animeLabel = AnimePetsConfig.ANIME_LABELS[anime],
		role = role,
		powerRank = powerRank,
		rarity = rarity,
		colorHex = colorHex,
		accentHex = accentHex,
		bonusType = bonusType,
		baseValue = baseValue,
		perLevel = perLevel,
		ownedAtkBonus = ownedAtkBonus,
		effectName = effectName,
		effectKind = effectKind,
		effectPower = effectPower,
		description = description,
		visual = {
			hairStyle = "spiky",
			hairHex = colorHex,
			skinHex = "#FFE3CA",
			outfitHex = colorHex,
			accentHex = accentHex,
			eyeHex = accentHex,
			auraHex = auraHex,
		},
	}
end

-- 28 Classic Cozy Fantasy Companions (Legend of Mushroom Style) across 7 Gacha Rarities (Common -> Uncommon -> Rare -> Epic -> Legendary -> Mythic -> Secret)
-- Keeps existing pet IDs for seamless save compatibility!
AnimePetsConfig.PETS = {
	-- Groupe 1 (Common -> Secret)
	makePet("nobara", "Poussin Agile", "JJK", "Support", 1, "Common", "#D97A54", "#F9C784", "critPct", 5, 0.9, 1.0, "Bec Vif", "CritStrike", 0.92, "+Crit • Picore les points faibles", "#D97A54"),
	makePet("megumi", "Loup des Mousses", "JJK", "Tank", 2, "Rare", "#3E6B89", "#74B9FF", "hpPct", 14, 2.2, 3.0, "Crocs Sylvestres", "ShadowStrike", 1.08, "+PV • Gardien de la clairière", "#4B7BEC"),
	makePet("yuji", "Panda Apprenti", "JJK", "DPS", 3, "Epic", "#F26B8A", "#FF9F43", "atkPct", 17, 2.8, 5.0, "Poing Bambou", "Burst", 1.24, "+ATK • Frappe martiale", "#FF4757"),
	makePet("yuta", "Hibou Mystique", "JJK", "Support", 4, "Mythic", "#7C6BFF", "#D0BFFF", "skillPct", 28, 4.2, 14.0, "Regard Astral", "ShadowStrike", 1.48, "+Sorts • Sagesse ancienne", "#9B7BFF"),
	makePet("gojo", "Esprit des Neiges", "JJK", "DPS", 5, "Secret", "#45D4FF", "#E6B8FF", "atkPct", 36, 5.5, 22.0, "Blizzard Pur", "InfinityBlast", 1.72, "SECRET • Fée glaciale céleste", "#63E6FF"),

	-- Groupe 2 (Common -> Secret)
	makePet("krillin", "Champi Doré", "DragonBall", "Farm", 1, "Common", "#FF8C3B", "#FFE066", "goldPct", 9, 1.8, 1.0, "Pluie d'Or", "GoldSurge", 0.90, "+Or • Chercheur de trésors", "#FFAA3B"),
	makePet("piccolo", "Tortue Bourgeon", "DragonBall", "Tank", 2, "Uncommon", "#49C96D", "#C77DFF", "hpPct", 11, 1.9, 1.8, "Carapace Verte", "ShieldHeal", 0.98, "+PV & Bouclier • Régénération", "#57E07D"),
	makePet("gohan", "Renard Rubis", "DragonBall", "Support", 3, "Rare", "#9C5BFF", "#FFE066", "skillPct", 15, 2.5, 3.0, "Flamme Douce", "Burst", 1.12, "+Sorts • Magie des bois", "#B87BFF"),
	makePet("vegeta", "Dragon Saphir", "DragonBall", "DPS", 4, "Legendary", "#3B9EFF", "#7CE8FF", "critPct", 18, 2.6, 8.5, "Souffle Azur", "CritStrike", 1.38, "+Crit • Écailles célestes", "#38B6FF"),
	makePet("goku_ui", "Dragon Trésor", "DragonBall", "DPS", 5, "Secret", "#C7ECFF", "#FFFFFF", "atkPct", 38, 5.6, 22.0, "Rugissement Royal", "InfinityBlast", 1.75, "SECRET • Gardien draconique", "#D8F3FF"),

	-- Groupe 3 (Common -> Secret)
	makePet("rock_lee", "Renardeau Vif", "Naruto", "DPS", 1, "Common", "#3DAE5C", "#FF922B", "comboPct", 6, 1.1, 1.0, "Double Bond", "MultiHit", 0.92, "+Combo • Coups rapides", "#51CF66"),
	makePet("kakashi", "Renard Éclair", "Naruto", "DPS", 2, "Uncommon", "#5C89D6", "#DCE4F2", "critPct", 8, 1.4, 1.8, "Étincelle", "Lightning", 1.02, "+Crit • Foudre vive", "#66B2FF"),
	makePet("sasuke", "Chouette Orage", "Naruto", "Support", 3, "Rare", "#7857FF", "#4DA6FF", "skillPct", 15, 2.5, 3.0, "Aile Tonnerre", "Lightning", 1.14, "+Sorts • Appel de l'orage", "#845EF7"),
	makePet("itachi", "Hibou Écarlate", "Naruto", "DPS", 4, "Mythic", "#E03131", "#212529", "critPct", 22, 3.2, 14.0, "Braise Pourpre", "BurnDot", 1.50, "+Crit • Flammes ardentes", "#FF3B3B"),
	makePet("naruto_baryon", "Renard Alpin", "Naruto", "Support", 5, "Secret", "#FF6B2B", "#FFE066", "atkPct", 35, 5.4, 22.0, "Grâce Polaire", "Burst", 1.70, "SECRET • Maître des cimes", "#FF7B29"),

	-- Groupe 4 (Common -> Secret)
	makePet("chopper", "Gelée Rosée", "OnePiece", "Support", 1, "Common", "#FF7AA2", "#5DADE2", "hpPct", 8, 1.5, 1.0, "Soin Doux", "ShieldHeal", 0.90, "+PV & Soin • Compagnon soigneur", "#FF8FB1"),
	makePet("sanji", "Cactus Braise", "OnePiece", "DPS", 2, "Uncommon", "#FFD147", "#FF6B2B", "comboPct", 9, 1.5, 1.8, "Épines Chaudes", "BurnDot", 1.02, "+Combo • Brûlure piquante", "#FF922B"),
	makePet("zoro", "Cactus Cowboy", "OnePiece", "DPS", 3, "Rare", "#39B56A", "#9B59B6", "critPct", 12, 1.9, 3.0, "Rafale Épines", "MultiHit", 1.15, "+Crit • Trio d'aiguilles", "#40C057"),
	makePet("shanks", "Renard Corsaire", "OnePiece", "DPS", 4, "Legendary", "#D9383A", "#1E222D", "atkPct", 23, 3.6, 8.5, "Assaut Marin", "Burst", 1.40, "+ATK • Frappe du capitaine", "#E63946"),
	makePet("luffy_g5", "Panda Floral", "OnePiece", "Farm", 5, "Secret", "#FFFFFF", "#B197FC", "goldPct", 36, 5.5, 22.0, "Fête du Bambou", "InfinityBlast", 1.72, "SECRET • Fortune & Or massif", "#E5DBFF"),

	-- Groupe 5 (Uncommon -> Secret)
	makePet("zenitsu", "Chouette Dorée", "DemonSlayer", "DPS", 1, "Uncommon", "#FFD43B", "#FF922B", "comboPct", 9, 1.5, 1.8, "Piqué Éclair", "Lightning", 1.02, "+Combo • Vitesse foudroyante", "#FFE066"),
	makePet("inosuke", "Cactus Bête", "DemonSlayer", "DPS", 2, "Rare", "#5C9EFF", "#A58A6D", "critPct", 12, 1.9, 3.0, "Charge Sauvage", "MultiHit", 1.14, "+Crit • Doubles épines", "#5C9EFF"),
	makePet("tanjiro", "Slime Solaire", "DemonSlayer", "DPS", 3, "Epic", "#20C997", "#FF5733", "atkPct", 18, 2.9, 5.0, "Danse Chaleur", "BurnDot", 1.26, "+ATK • Soleil & rosée", "#FF6B35"),
	makePet("rengoku", "Dragon Braise", "DemonSlayer", "Support", 4, "Legendary", "#FF6B2B", "#FFE066", "skillPct", 23, 3.6, 8.5, "Cœur Ardent", "BurnDot", 1.38, "+Sorts • Souffle flamboyant", "#FF5722"),
	makePet("yoriichi", "Dragon Solaires", "DemonSlayer", "DPS", 5, "Secret", "#E63946", "#FFD166", "critPct", 28, 4.4, 22.0, "Aube Éternelle", "CritStrike", 1.74, "SECRET • Lumière originelle", "#FF3D52"),

	-- Groupe 6 (Uncommon -> Secret)
	makePet("tank", "Tortue Blindée", "SoloLeveling", "Tank", 1, "Uncommon", "#4E6E9E", "#74C0FC", "hpPct", 12, 2.0, 1.8, "Bastion Lourd", "ShieldHeal", 1.00, "+PV • Carapace d'acier", "#4DABF7"),
	makePet("iron", "Slime Chevalier", "SoloLeveling", "Tank", 2, "Epic", "#4C6EF5", "#91A7FF", "hpPct", 19, 3.0, 5.0, "Cri Protecteur", "ShieldHeal", 1.24, "+PV & Bouclier • Gardien", "#5C7CFA"),
	makePet("igris", "Hibou Royal", "SoloLeveling", "DPS", 3, "Secret", "#D63031", "#6C5CE7", "atkPct", 35, 5.4, 22.0, "Lame Nocturne", "ShadowStrike", 1.72, "SECRET • Gardien du crépuscule", "#A259FF"),
} :: { Types.PetDef }

-- 12 Mount / Warpport Skins (Cosmetics like Legend of Mushroom)
AnimePetsConfig.MOUNT_SKINS = {
	{ id = "mount_cloud", name = "Nuage Kinto-Un", subtitle = "Monture Aérienne Dorée", rarity = "Rare", visualKind = "Cloud", primaryHex = "#FFD43B", accentHex = "#FFF3BF", gemCost = 320, atkPct = 8, hpPct = 10, critPct = 3, speedBonus = 0.06, description = "Nuage doré (+8% ATK, +10% PV, +3% Crit).", activeEffectDesc = "Actif: Tous les 12s, rafale +35% Dégâts + +10% Vit." },
	{ id = "mount_jade_cloud", name = "Nuage Jade Céleste", subtitle = "Monture Vent Émeraude", rarity = "Rare", visualKind = "Cloud", primaryHex = "#34D399", accentHex = "#A7F3D0", gemCost = 380, atkPct = 10, hpPct = 12, critPct = 4, speedBonus = 0.07, description = "Brume de jade (+10% ATK, +12% PV, +4% Crit).", activeEffectDesc = "Actif: Tous les 11s, soigne 4% PV Max + souffle Jade." },
	{ id = "mount_blade_surf", name = "Lame Céleste Volante", subtitle = "Monture Épée Spirituelle", rarity = "Epic", visualKind = "FlyingBlade", primaryHex = "#4DABF7", accentHex = "#A5F3FC", gemCost = 650, atkPct = 14, hpPct = 12, critPct = 6, speedBonus = 0.08, description = "Épée runique (+14% ATK, +6% Crit).", activeEffectDesc = "Actif: Tous les 10s, pluie d'épées 120% ATK." },
	{ id = "mount_solar_blade", name = "Lame Solaire Dorée", subtitle = "Épée Flamboyante", rarity = "Epic", visualKind = "FlyingBlade", primaryHex = "#F59E0B", accentHex = "#FEF08A", gemCost = 760, atkPct = 16, hpPct = 14, critPct = 7, speedBonus = 0.09, description = "Lame du soleil (+16% ATK, +7% Crit).", activeEffectDesc = "Actif: Tous les 10s, entaille solaire 145% ATK + brûlure." },
	{ id = "mount_shadow_wolf", name = "Loup des Ombres", subtitle = "Bête d'Ombre du Monarque", rarity = "Legendary", visualKind = "ShadowWolf", primaryHex = "#6D28D9", accentHex = "#38BDF8", gemCost = 1200, atkPct = 22, hpPct = 18, critPct = 8, speedBonus = 0.12, description = "Loup spectral (+22% ATK, +18% PV, +8% Crit).", activeEffectDesc = "Actif: Tous les 9s, morsure d'ombre 180% ATK + vol de vie." },
	{ id = "mount_frost_wolf", name = "Loup Givre Boréal", subtitle = "Gardien Polaire", rarity = "Legendary", visualKind = "ShadowWolf", primaryHex = "#38BDF8", accentHex = "#E0F2FE", gemCost = 1350, atkPct = 24, hpPct = 20, critPct = 9, speedBonus = 0.13, description = "Bête glaciale (+24% ATK, +20% PV, +9% Crit).", activeEffectDesc = "Actif: Tous les 9s, croc givré 190% ATK + Bouclier 6% PV." },
	{ id = "mount_mecha_wings", name = "Planeur Cyber-Mecha", subtitle = "Propulseurs Photoniques", rarity = "Legendary", visualKind = "MechaWings", primaryHex = "#06B6D4", accentHex = "#FACC15", gemCost = 1450, atkPct = 25, hpPct = 20, critPct = 10, speedBonus = 0.14, description = "Lame cyber (+25% ATK, +10% Crit, +14% Vit).", activeEffectDesc = "Actif: Tous les 8s, barrage laser 210% ATK." },
	{ id = "mount_warp_portal", name = "Portail Warp Dimensionnel", subtitle = "Skin de Warpport Runique", rarity = "Mythic", visualKind = "WarpPortal", primaryHex = "#D946EF", accentHex = "#22D3EE", gemCost = 1850, atkPct = 30, hpPct = 26, critPct = 12, speedBonus = 0.15, description = "Warpport violet (+30% ATK, +26% PV, +12% Crit).", activeEffectDesc = "Actif: Tous les 8s, faille cosmique 260% ATK." },
	{ id = "mount_crimson_warp", name = "Portail Faille Pourpre", subtitle = "Warpport Démoniaque", rarity = "Mythic", visualKind = "WarpPortal", primaryHex = "#F43F5E", accentHex = "#FBBF24", gemCost = 2100, atkPct = 33, hpPct = 28, critPct = 13, speedBonus = 0.16, description = "Portail écarlate (+33% ATK, +28% PV, +13% Crit).", activeEffectDesc = "Actif: Tous les 8s, cataclysme 285% ATK." },
	{ id = "mount_phoenix_throne", name = "Nuage du Phénix Solaire", subtitle = "Flammes Éternelles", rarity = "Mythic", visualKind = "PhoenixWings", primaryHex = "#FF5722", accentHex = "#FFE066", gemCost = 2300, atkPct = 35, hpPct = 30, critPct = 14, speedBonus = 0.16, description = "Nuée ardente (+35% ATK, +30% PV, +14% Crit).", activeEffectDesc = "Actif: Tous les 8s, supernova phénix 300% ATK + soin 6%." },
	{ id = "mount_celestial_stag", name = "Cerf Céleste", subtitle = "Monture Grand Voyage", rarity = "Mythic", visualKind = "CelestialHalo", primaryHex = "#E0F2FE", accentHex = "#38BDF8", gemCost = 2800, atkPct = 28, hpPct = 24, critPct = 11, speedBonus = 0.15, description = "ÉVÉNEMENT • Cerf étoilé (+28% ATK, +24% PV, +11% Crit).", activeEffectDesc = "Actif: Tous les 7s, charge étoilée 310% ATK + soin 8%." },
	{ id = "mount_abyss_dragon", name = "Cerbère des Abysses", subtitle = "Monture Draconique", rarity = "Secret", visualKind = "AbyssDragon", primaryHex = "#E11D48", accentHex = "#38BDF8", gemCost = 3400, atkPct = 46, hpPct = 38, critPct = 18, speedBonus = 0.19, description = "SECRET • Bête abyssale (+46% ATK, +18% Crit).", activeEffectDesc = "Actif: Tous les 7s, souffle du dragon 380% ATK + soin 7%." },
	{ id = "mount_celestial_halo", name = "Warpport Divin Suprême", subtitle = "Relique Céleste Ultime", rarity = "Secret", visualKind = "CelestialHalo", primaryHex = "#FFF07A", accentHex = "#67E8F9", gemCost = 4400, atkPct = 56, hpPct = 48, critPct = 22, speedBonus = 0.22, description = "SECRET • Anneau astral (+56% ATK, +22% Crit).", activeEffectDesc = "Actif: Tous les 6s, jugement divin 460% ATK + Bouclier 12%." },
	{ id = "mount_astral_throne", name = "Trône Astral Éternel", subtitle = "Exclusif Défilé Palier 100", rarity = "Secret", visualKind = "CelestialHalo", primaryHex = "#38BDF8", accentHex = "#FDE047", shopOnly = true, atkPct = 62, hpPct = 54, critPct = 24, speedBonus = 0.24, description = "FOREVER PACK • Meilleure monture (+62% ATK, +54% PV, +24% Crit).", activeEffectDesc = "Actif: Tous les 6s, impact astral 520% ATK + Soin 10%." },
} :: { Types.MountSkinDef }

-- 9 Hero Wings / Back Cosmetics
AnimePetsConfig.WING_SKINS = {
	{ id = "wing_fairy", name = "Ailes Sylvestres", subtitle = "Plumes Émeraude", rarity = "Uncommon", style = "Feather", primaryHex = "#6EE7B7", accentHex = "#D1FAE5", gemCost = 260, atkPct = 6, hpPct = 8, dodgePct = 2, description = "Légères ailes de fée (+6% ATK, +8% PV, +2% Esquive)." },
	{ id = "wing_angel", name = "Ailes Séraphiques", subtitle = "Plumes Sacrées Blanches", rarity = "Rare", style = "Feather", primaryHex = "#F8FAFC", accentHex = "#FDE047", gemCost = 480, atkPct = 10, hpPct = 14, dodgePct = 4, description = "Plumes célestes (+10% ATK, +14% PV, +4% Esquive)." },
	{ id = "wing_demon", name = "Ailes du Fléau", subtitle = "Membranes Pourpres", rarity = "Epic", style = "Demon", primaryHex = "#DC2626", accentHex = "#FCA5A5", gemCost = 820, atkPct = 16, hpPct = 14, dodgePct = 5, description = "Ailes démoniaques (+16% ATK, +14% PV, +5% Esquive)." },
	{ id = "wing_cyber", name = "Ailes Hologramme", subtitle = "Propulseurs Néon", rarity = "Epic", style = "Demon", primaryHex = "#22D3EE", accentHex = "#A855F7", gemCost = 920, atkPct = 18, hpPct = 15, dodgePct = 6, description = "Ailes cyber néon (+18% ATK, +15% PV, +6% Esquive)." },
	{ id = "wing_monarch", name = "Ailes du Monarque", subtitle = "Ombres d'Igris", rarity = "Legendary", style = "Demon", primaryHex = "#7C3AED", accentHex = "#38BDF8", gemCost = 1450, atkPct = 24, hpPct = 22, dodgePct = 8, description = "Ailes d'ombre royale (+24% ATK, +22% PV, +8% Esquive)." },
	{ id = "wing_phoenix", name = "Ailes du Phénix", subtitle = "Braises Solaires", rarity = "Mythic", style = "Feather", primaryHex = "#F97316", accentHex = "#FEF08A", gemCost = 2100, atkPct = 32, hpPct = 26, dodgePct = 10, description = "Plumes enflammées (+32% ATK, +26% PV, +10% Esquive)." },
	{ id = "wing_nika", name = "Nuée du Dieu Nika", subtitle = "Vapeur Blanche Libre", rarity = "Mythic", style = "Feather", primaryHex = "#E9D5FF", accentHex = "#FFFFFF", gemCost = 2500, atkPct = 36, hpPct = 30, dodgePct = 12, description = "Aura libre Gear 5 (+36% ATK, +30% PV, +12% Esquive)." },
	{ id = "wing_cosmic", name = "Ailes Cosmiques Infinity", subtitle = "Relique Secrète", rarity = "Secret", style = "Demon", primaryHex = "#FF2E93", accentHex = "#67E8F9", gemCost = 3800, atkPct = 48, hpPct = 40, dodgePct = 16, description = "SECRET • Ailes infinies (+48% ATK, +40% PV, +16% Esquive)." },
	{ id = "wing_eternal_seraph", name = "Ailes Séraphin Éternel", subtitle = "Exclusif Défilé Palier 30", rarity = "Secret", style = "Feather", primaryHex = "#FEF08A", accentHex = "#38BDF8", shopOnly = true, atkPct = 54, hpPct = 46, dodgePct = 18, description = "FOREVER PACK • Ailes ultimes (+54% ATK, +46% PV, +18% Esquive)." },
} :: { Types.WingSkinDef }

-- 8 Hero Aura Rings
AnimePetsConfig.HERO_AURAS = {
	{ id = "aura_sakura", name = "Cercle Pétales Sakura", subtitle = "Aura Printanière", rarity = "Uncommon", ringArtKey = "pskin_sakura", primaryHex = "#F472B6", accentHex = "#FBCFE8", gemCost = 240, atkPct = 6, critPct = 3, skillPct = 8, description = "Couronne florale (+6% ATK, +3% Crit, +8% Sorts)." },
	{ id = "aura_thunder", name = "Circuit Éclair Divin", subtitle = "Aura Néon Cyan", rarity = "Rare", ringArtKey = "pskin_cyber", primaryHex = "#38BDF8", accentHex = "#E0F2FE", gemCost = 460, atkPct = 10, critPct = 5, skillPct = 12, description = "Anneau cyber éclair (+10% ATK, +5% Crit, +12% Sorts)." },
	{ id = "aura_solar", name = "Cercle Flamme Solaire", subtitle = "Souffle du Soleil", rarity = "Epic", ringArtKey = "pskin_cursed", primaryHex = "#F97316", accentHex = "#FEF08A", gemCost = 850, atkPct = 16, critPct = 7, skillPct = 18, description = "Anneau ardent (+16% ATK, +7% Crit, +18% Sorts)." },
	{ id = "aura_cursed", name = "Domaine Énergie Occulte", subtitle = "Aura Jujutsu", rarity = "Legendary", ringArtKey = "pskin_cursed", primaryHex = "#8B5CF6", accentHex = "#F43F5E", gemCost = 1350, atkPct = 22, critPct = 9, skillPct = 26, description = "Flammes occultes (+22% ATK, +9% Crit, +26% Sorts)." },
	{ id = "aura_royal", name = "Sceau du Monarque", subtitle = "Couronne Glaciale", rarity = "Legendary", ringArtKey = "pskin_shadow", primaryHex = "#6366F1", accentHex = "#38BDF8", gemCost = 1550, atkPct = 25, critPct = 10, skillPct = 28, description = "Sceau royal (+25% ATK, +10% Crit, +28% Sorts)." },
	{ id = "aura_ultra", name = "Halo Ultra Instinct", subtitle = "Ki Argenté Divin", rarity = "Mythic", ringArtKey = "pskin_cyber", primaryHex = "#E0F2FE", accentHex = "#93C5FD", gemCost = 2200, atkPct = 34, critPct = 13, skillPct = 36, description = "Aura argentée UI (+34% ATK, +13% Crit, +36% Sorts)." },
	{ id = "aura_void", name = "Vide Infini Pourpre", subtitle = "Expansion Territoire", rarity = "Mythic", ringArtKey = "pskin_shadow", primaryHex = "#A855F7", accentHex = "#F43F5E", gemCost = 2600, atkPct = 38, critPct = 15, skillPct = 42, description = "Vide infini (+38% ATK, +15% Crit, +42% Sorts)." },
	{ id = "aura_cosmic", name = "Couronne Céleste Secrète", subtitle = "Relique Absolue", rarity = "Secret", ringArtKey = "pskin_sakura", primaryHex = "#FDE047", accentHex = "#FF2E93", gemCost = 3900, atkPct = 50, critPct = 18, skillPct = 55, description = "SECRET • Aura suprême (+50% ATK, +18% Crit, +55% Sorts)." },
	{ id = "aura_primordial_crown", name = "Aura Couronne Primordiale", subtitle = "Exclusif Défilé Palier 60", rarity = "Secret", ringArtKey = "pskin_cyber", primaryHex = "#38BDF8", accentHex = "#FDE047", shopOnly = true, atkPct = 56, critPct = 20, skillPct = 62, description = "FOREVER PACK • Aura ultime (+56% ATK, +20% Crit, +62% Sorts)." },
} :: { Types.HeroAuraDef }

-- 10 Companion Skins (Visual Aura + Passive & Active Multiplier for Companions)
AnimePetsConfig.PET_SKINS = {
	{ id = "pskin_sakura", name = "Aura Pétales Sakura", subtitle = "Skin Compagnon Printanier", rarity = "Rare", auraKind = "Sakura", primaryHex = "#F472B6", accentHex = "#FBCFE8", gemCost = 320, petPowerMultPct = 15, description = "Pétales roses autour des compagnons (+15% puissance Pets)." },
	{ id = "pskin_emerald", name = "Aura Brise Sylvestre", subtitle = "Skin Compagnon Forêt", rarity = "Rare", auraKind = "Sakura", primaryHex = "#34D399", accentHex = "#A7F3D0", gemCost = 420, petPowerMultPct = 20, description = "Feuillage d'émeraude (+20% puissance Pets)." },
	{ id = "pskin_cyber", name = "Hologramme Néon", subtitle = "Skin Compagnon Futuriste", rarity = "Epic", auraKind = "Cyber", primaryHex = "#22D3EE", accentHex = "#A855F7", gemCost = 620, petPowerMultPct = 25, description = "Bouclier néon cybernétique (+25% puissance Pets)." },
	{ id = "pskin_thunder", name = "Orage Foudroyant", subtitle = "Skin Compagnon Foudre", rarity = "Epic", auraKind = "Cyber", primaryHex = "#FACC15", accentHex = "#38BDF8", gemCost = 780, petPowerMultPct = 30, description = "Arcs électriques (+30% puissance Pets)." },
	{ id = "pskin_cursed", name = "Énergie Occulte", subtitle = "Skin Compagnon Fléau", rarity = "Legendary", auraKind = "Cursed", primaryHex = "#8B5CF6", accentHex = "#F43F5E", gemCost = 1100, petPowerMultPct = 38, description = "Flammes occultes Jujutsu (+38% puissance Pets)." },
	{ id = "pskin_amaterasu", name = "Flammes Amaterasu", subtitle = "Skin Compagnon Uchiha", rarity = "Legendary", auraKind = "Cursed", primaryHex = "#EF4444", accentHex = "#18181B", gemCost = 1350, petPowerMultPct = 44, description = "Brasier écarlate (+44% puissance Pets)." },
	{ id = "pskin_shadow", name = "Manteau du Monarque", subtitle = "Skin Compagnon Ombre", rarity = "Mythic", auraKind = "Shadow", primaryHex = "#4C1D95", accentHex = "#38BDF8", gemCost = 1650, petPowerMultPct = 52, description = "Brume d'ombre royale (+52% puissance Pets)." },
	{ id = "pskin_prism", name = "Halo Prismatique", subtitle = "Skin Compagnon Arc-en-Ciel", rarity = "Mythic", auraKind = "Cyber", primaryHex = "#F472B6", accentHex = "#67E8F9", gemCost = 2050, petPowerMultPct = 62, description = "Anneau prismatique (+62% puissance Pets)." },
	{ id = "pskin_golden", name = "Éveil Super Doré", subtitle = "Skin Compagnon Saiyan", rarity = "Secret", auraKind = "Golden", primaryHex = "#FACC15", accentHex = "#FEF08A", gemCost = 2800, petPowerMultPct = 76, description = "SECRET • Aura dorée flamboyante (+76% puissance Pets)." },
	{ id = "pskin_celestial", name = "Couronne Céleste Divine", subtitle = "Skin Compagnon Divin", rarity = "Secret", auraKind = "Celestial", primaryHex = "#E0F2FE", accentHex = "#FDE047", gemCost = 3600, petPowerMultPct = 95, description = "SECRET • Halo divin ultime (+95% puissance Pets)." },
} :: { Types.PetSkinDef }

local petById: { [string]: Types.PetDef } = {}
for _, p in AnimePetsConfig.PETS do
	petById[p.id] = p
end

local mountById: { [string]: Types.MountSkinDef } = {}
for _, m in AnimePetsConfig.MOUNT_SKINS do
	mountById[m.id] = m
end

local wingById: { [string]: Types.WingSkinDef } = {}
for _, w in AnimePetsConfig.WING_SKINS do
	wingById[w.id] = w
end

local auraById: { [string]: Types.HeroAuraDef } = {}
for _, a in AnimePetsConfig.HERO_AURAS do
	auraById[a.id] = a
end

local petSkinById: { [string]: Types.PetSkinDef } = {}
for _, s in AnimePetsConfig.PET_SKINS do
	petSkinById[s.id] = s
end

function AnimePetsConfig.getPetDef(id: string): Types.PetDef?
	return petById[id]
end

function AnimePetsConfig.getMountSkinDef(id: string): Types.MountSkinDef?
	return mountById[id]
end

function AnimePetsConfig.getWingSkinDef(id: string): Types.WingSkinDef?
	return wingById[id]
end

function AnimePetsConfig.getHeroAuraDef(id: string): Types.HeroAuraDef?
	return auraById[id]
end

function AnimePetsConfig.getPetSkinDef(id: string): Types.PetSkinDef?
	return petSkinById[id]
end

function AnimePetsConfig.getPetsForBanner(animeId: Types.AnimeId): { Types.PetDef }
	local out: { Types.PetDef } = {}
	for _, p in AnimePetsConfig.PETS do
		if p.anime == animeId then
			table.insert(out, p)
		end
	end
	return out
end

function AnimePetsConfig.getFeaturedBannerInfo(nowUnix: number?): { bannerId: Types.AnimeId, secretPetId: string, secondsLeft: number }
	local t = nowUnix or os.time()
	local slot = (math.floor(t / AnimePetsConfig.ROTATION_SECONDS) % #AnimePetsConfig.ANIME_ORDER) + 1
	local bannerId = AnimePetsConfig.ANIME_ORDER[slot]
	local meta = AnimePetsConfig.BANNER_META[bannerId]
	local secondsLeft = AnimePetsConfig.ROTATION_SECONDS - (t % AnimePetsConfig.ROTATION_SECONDS)
	return {
		bannerId = bannerId,
		secretPetId = meta.featuredSecretId,
		secondsLeft = secondsLeft,
	}
end

return AnimePetsConfig
