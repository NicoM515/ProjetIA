# Roadmap d'Amélioration *Legend of Mushroom* — projetIA

## ✅ Livré en v0.9 (Session en cours)
- **Arsenal de Skills & Anti-"AI-Slop"** :
  - 17 skills spécialisés dans `.agents/skills/` (`ai-game-art-pipeline`, `create-game-assets`, `roblox-ui`, `roblox-ui-implementation`, `game-ui-ux`, `roblox-game-ux`, `game-feel`, `roblox-animation-audio-feedback`, `audio-design`, `roblox-simulator-economy`, `roblox-asset-pipeline`, `roblox-creator-store-security-audit`, `roblox-studio-workflow`, `roblox-mobile-playtest`, `blender-image-to-3d`, `roblox-dev-skill`, plus notre skill maison `lom-visual-craft`).
  - Contrats verrouillés [design/ART_DIRECTION.md](file:///c:/Users/melko/OneDrive/Documents/projetIA/design/ART_DIRECTION.md) et [design/DESIGN.md](file:///c:/Users/melko/OneDrive/Documents/projetIA/design/DESIGN.md).
- **Refonte Chrome UI 9-Slice Sculpté** :
  - 3 textures 9-slice peintes à la main générées, nettoyées en PNG RGBA transparent et uploadées sur Roblox Cloud (`AssetIds.UI_FRAMES` : `WoodGold`, `Parchment`, `GoldButton`).
  - Intégration dans `Theme.styleWood`, `Theme.styleParchment`, `Theme.makeButton` avec hover/press squash & stretch et son de clic.
- **Audio & Game Feel (`AudioFeedback.luau`)** :
  - SFX combat (Hit, Crit, Spell), Forge, RareDrop, Victory et Click UI avec cooldown anti-saturation et bouton `SFX: ON/OFF` dans `GameHUD`.
- **Cinématiques & Réactivité (`Stage2D.luau`, `GameHUD.luau`, `Main.client.luau`)** :
  - Squash & stretch d'impact sur les ennemis/boss, bannière animée **Boss Vaincu**, bannière de **Transition d'Acte / Biome**, et **Cinématique Rareté (Légendaire+ / Level-Up)**.

---

## 🎯 Prochaines étapes (Prêtes pour la suite)
1. **Système de Guilde** :
   - Création / adhésion de guilde, dons quotidiens (Or/Gemmes), niveau de guilde et bonus passifs partagés (+ATK/+Or/+XP), Boss de Guilde à dégâts cumulés et Boutique de Guilde.
2. **Rétention & Croissance Roblox** :
   - Récompenses de connexion **7 jours**, missions quotidiennes/hebdomadaires, système de **Codes Promo**, **Récompense Groupe Roblox** (`player:IsInGroup`) et bannière d'objectifs communautaires (*Like Goals* conforme aux règles Roblox).
3. **Endgame & Compétition** :
   - **Arbre de Talents / Reliques** (puits d'or endgame) et **Classement (Leaderboard)** Puissance / Acte / Guilde.
4. **Pass Visuel v2 (`lom-visual-craft` + `ai-game-art-pipeline`)** :
   - Spritesheets animés multi-frames (Héros, Boss, Compagnons), fonds `Stage2D` en parallaxe multi-couches, icônes illustrées unifiées et Playtest responsive mobile complet (`roblox-mobile-playtest`).
