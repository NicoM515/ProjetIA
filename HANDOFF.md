# HANDOFF — projetIA (Legend of Mushroom Roblox 2D)

**Dernière mise à jour** : **17 déc. 2026** — Synchronisé et sauvegardé sur **Roblox Cloud v32** (`FirstTest`, `placeId: 72221312781677`, `universeId: 10783855591`).
**Statut CLI** : `selene src/` (`0` erreur, `0` warning), `rojo build -o build/game.rbxlx` OK, `graphify update .` OK (`1731` nodes, `2575` edges).

---

## 1. Objectifs & Direction Artistique

- **Vision du jeu** : Recréer sur Roblox un RPG Idle 2D fidèle à *Legend of Mushroom* (`references_lom/`, `docs/lom_database.md`) en style **2D anime cozy peint à la main**, cadres bois/parchemin/or 9-slice, fluide et lisible.
- **Règles utilisateur impératives** :
  1. **Zéro SVG primitif pour l'art du jeu** : générer uniquement du 2D peint (`image-generator` ou `figma_figma.generate_image`), nettoyer en PNG RGBA `512x512` centré sans bords ni halos magenta, inspecter la planche QA (`read_file`), puis uploader vers Roblox. Toujours expliquer les dimensions avant de générer.
  2. **Autorisation permanente (`GEMINI.md` §5)** : génération d'images et upload/stockage Roblox autorisés sans demande préalable.
  3. **Synchronisation Studio obligatoire** : Rojo live-sync n'étant pas actif, toute modification dans `src/` doit aussi être poussée dans Roblox Studio via `start_stop_play(false)` -> `multi_edit(..., datamodel_type: "Edit")` -> `save_place` -> `start_stop_play(true)` + `get_console_output`.
  4. **Ne jamais modifier `default.project.json` sans accord explicite.**
  5. **Cohérence visuelle** : zéro icône dupliquée sur les 33 classes, zéro ancien thème animé dans les menus normaux (les personnages animés seront un système séparé de **Cartes à équiper** avec leurs propres bannières).

---

## 2. Tout ce qui a été fait et vérifié (Vagues 1 à 4 — Cloud v32)

### Vague 1 & 2 — Économie, Cadeaux, Défilé Infini 100 paliers, Pets Classiques & Compétences
- **6 offres de diamants bleus uniformisés** (`MonetizationConfig.luau`, `ShopDungeonsUI.luau`, `AssetIds.DIAMOND_PACKS`) : `PackTiny` (80), `PackSmall` (500), `PackMedium` (1400), `PackLarge` (3600), `PackRoyal` (9000), `PackVault` (22000) avec 6 coffres/bourses peints dédiés (`assets/painted_wave2/`).
- **Cadeaux Quotidiens sur 7 jours** (`DataService.luau`, `ShopDungeonsUI.luau`) : affichage complet J1..J7 (`claimDailyGift`).
- **Défilé Infini 100 paliers (style Pet Simulator X)** (`MonetizationConfig.luau`, `MonetizationService.luau`, `DataService.luau`, `ShopDungeonsUI.luau`) : alternance 2 gratuits puis bloc payant Robux pour les 3 suivants, récompenses exclusives aux paliers **30, 60 et 100**.
- **Évolution progressive du champignon** (`assets/painted_wave2/`, `AssetIds.HERO_CLASSES`) : petit champignon novice -> champignons moyens spécialisés -> humanoïdes avancés.
- **Purge des anciens menus/pets animés** (`AnimePetsConfig.luau`, `GameConfig.luau`, `ModalsUI.luau`, `DataService.luau`) : suppression des onglets Jutsu/Kaizen/Dragon Ball ; 28 Pets classiques + 28 Compétences LoM incluant `Invincible`, `HealShield`, `Haste`, `Stun`, `Berserk` (`CombatService.luau` + `Stage2D.luau`).
- **Fermeture automatique des sous-menus** (`ModalsUI.luau` : `closeSubOverlays()` appelé à la fermeture ou changement d'onglet pour ne plus bloquer l'Arbre des Classes devant les autres fenêtres).

### Vague 3 — Unicité 33 Classes, Auto-Forge Strict, Fumée de Lampe, Garde-Robe, Packs & Équilibrage
- **33 classes = 33 sprites 100 % uniques + 4 blasons peints** (`assets/painted_wave3/`, `src/shared/AssetIds.luau`) :
  - 14 classes ajoutées (`Warlord`..`BeastKing`) dans `AssetIds.HERO_CLASSES` et mappées 1-pour-1 dans `HERO_CLASS_SPRITE_MAP`.
  - 4 blasons peints (`ClassWarrior`, `ClassArcher`, `ClassMage`, `ClassTamer`) dans `AssetIds.UI_ICONS`.
- **Auto-Forge strict** (`src/server/ForgeService.luau`) : `matchesAutoFilter` teste `minRarityOrder` en premier (avant emplacement vide et `stopOnPowerUp`) et vend automatiquement tout objet sous le filtre au lieu de le garder en `pendingGear`.
- **Équilibrage de progression** (`src/server/DataService.luau` `computeStats` + `src/shared/GameConfig.luau` `getActStageConfig`) : stats à nu abaissées et difficulté des ennemis relevée.
- **Révélation Lampe Magique** (`src/client/GameHUD.luau` `playLampRevealVfx`) : rebond de `lampImg`, 3 panaches de `MagicSmoke` teintés selon la **couleur de rareté** + carte d'objet émergente avec ruban de rareté.
- **Rendu Héros & Garde-Robe** :
  - `src/client/Stage2D.luau` : rotation `AnimateAura`, proportions resserrées des ailes/montures, suppression du disque bleu plat `aGlow` derrière l'artéfact, épée masquée si aucune arme ni apparence personnalisée n'est active.
  - `src/client/WardrobeArtifactUI.luau` : sections renommées **« Apparence d'Arme (Cosmétique — garde tes stats) »** et **« Coiffe & Casque (Cosmétique — garde tes stats) »** avec libellés + verrous `minLevel` (1, 5, 12, 22, 35, 50).
- **DA Arbre des Classes & Packs Boutique** :
  - `src/client/ModalsUI.luau` : bannière bois/or et 4 en-têtes de branches en dégradés vifs avec les 4 blasons.
  - `src/client/ShopDungeonsUI.luau` : cartes d'offres limitées (`offersGridHolder`) haute densité avec badge `VALEUR x10`/`x15`/`PROMO -80%`, vitrine gauche, liste de récompenses à droite, prix barré et bouton Robux.

### Vague 4 — 8 Icônes de Rôles de Compétences & Refonte Cartes Compétences
- **8 icônes peintes 512×512 générées, détourées et uploadées** (`assets/painted_wave4/`, `src/shared/AssetIds.luau` `UI_ICONS`) :
  - `Invincible` (`rbxassetid://135439418804137`)
  - `HealShield` (`rbxassetid://71622757328859`)
  - `Haste` (`rbxassetid://86115596803442`)
  - `Stun` (`rbxassetid://121179218481855`)
  - `Meteor` (`rbxassetid://107055729603000`)
  - `Lightning` (`rbxassetid://101620626888036`)
  - `Frost` (`rbxassetid://119109331788606`)
  - `Berserk` (`rbxassetid://85477970976628`)
- **Helper par compétence** : `AssetIds.SKILL_ICONS` et `AssetIds.getSkillIcon(skillId, kind)` ajoutés dans `src/shared/AssetIds.luau`.
- **Refonte affichage Compétences** (`src/client/ModalsUI.luau`) : onglet/bannière renommés en **COMPÉTENCES** ; `"Sanctuaire Animé"` -> `"Sanctuaire Compagnons"` dans `GameConfig.luau` ; cartes `212x124` différenciées selon la rareté (dégradé sombre précieux + lueur pour Épique+, parchemin clair pour Commune–Rare), tuile d'icône rareté, pilule de rôle (`INVINCIBLE`, `SOIN • BOUCLIER`, `VITESSE +`, etc.) et cooldown lisible.

---

## 3. Pièges connus & État de l'environnement

- **`image-generator` (`gemini-nano-banana-3`)** : souvent en cooldown 429 (~5h). Utiliser en priorité `figma_figma.generate_image` (`fileKey: "5DX5BLnFssqnijJld9okvO"`, `model: "gpt-image-2.5-flare"`, `1024x1024`, fond `#FF00FF`) puis `process_wave*.mjs` via Node + Chrome headless (`512x512` RGBA PNG) + serveur HTTP temporaire + `Roblox_Studio.upload_image`. *(Mentionner une fois par session finale que des **crédits Figma AI** ont été utilisés.)*
- **Clip `UICorner` sur `ImageLabel`** : `ClipsDescendants = true` sur un `Frame` parent ne découpe pas un `ImageLabel` enfant en Roblox ; toujours appliquer `Theme.addCorner(img, radius)` directement sur les `ImageLabel` plein cadre.
- **Selene & PowerShell 5.1** : préférer `UDim2.fromScale(...)` à `UDim2.new(s, 0, s, 0)` ; pas de `math.isfinite` ; pas de `&&`/`||` ni `rg` en PowerShell (`;` et `Select-String`).
- **Assets locaux conservés** : `assets/raw_wave2..4` et `assets/painted_wave2..4` sont dans le workspace ; les planches QA sont dans le dossier `scratch/` de la conversation.

---

## 4. Prochaines étapes (prochaine session)

1. **Lot C — 28 icônes uniques pour les Pets classiques** : générer, détourer (`512x512`), uploader et câbler chaque pet individuellement dans `AssetIds.LOM_PETS` (`AnimePetsConfig.luau` / `AnimeRenderer.luau`) pour éliminer les doublons visuels entre pets de même archétype.
2. **Lot D — 28 icônes uniques par Compétence** (actuellement 8 icônes de rôle + `Cyclone`/`Nova` partagés) : générer des visuels dédiés pour chacune des 28 compétences et les brancher dans `AssetIds.SKILL_ICONS` + utiliser `AssetIds.getSkillIcon(def.id, def.kind)` dans `ModalsUI.luau` / `GameHUD.luau`.
3. **Nouveau Système « Cartes Animés » (à équiper sur le personnage)** : créer la config des Cartes Animés, les emplacements de cartes équipables (donnant des bonus de stats), le stockage serveur (`DataService.luau`), les bannières d'invocation dédiées uniquement aux personnages animés, et la nouvelle interface de collection/équipement.
4. **QA visuel en jeu** : capturer et inspecter `screen_capture` des écrans Boutique Packs, Garde-Robe, Arbre des 33 Classes, Compétences et Lampe Magique en Playtest.
