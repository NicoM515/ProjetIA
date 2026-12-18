---
trigger: glob
globs: "src/client/**/*.luau"
description: Règles client UI/UX, responsivité mobile 9:16, design tokens centralisés (Theme.luau) et hygiène mémoire.
---

# Client, UI & UX (`src/client/**/*.luau`)

## 1. Séparation stricte client / serveur
- Le client gère uniquement la **présentation**, la **capture des entrées** (`UserInputService` / UI) et la **prédiction visuelle / feedback** (tweens, VFX, audio).
- Aucune logique métier critique (validation d'achat, calcul de loot, octroi de récompense, autorité de combat) ne doit reposer sur le client.

## 2. UI responsive & multi-écrans (mobile 9:16 + desktop)
- Privilégier `UDim2.fromScale` (`Scale`), `UIListLayout`, `UIGridLayout`, `UIPadding` et `UIAspectRatioConstraint`.
- Éviter les dimensions/positions en offsets fixes en pixels (`Offset`) pour les conteneurs principaux afin de préserver la lisibilité en portrait 9:16 (`LoMShell`) comme en widescreen desktop.
- Vérifier les zones tactiles et éviter toute superposition de boutons/modales en passant systématiquement les fenêtres par `src/client/ModalManager.luau`.

## 3. Cohérence visuelle & design tokens
- Centraliser les couleurs, typographies, rayons, bordures, styles 9-slice et fabriques de boutons/panneaux dans `src/client/Theme.luau` plutôt que de dupliquer des valeurs en dur dans les modules `*UI.luau`.
- Respecter la direction artistique 2D peinte du projet (`AssetIds.luau` + `Theme.luau`) sans formes vectorielles primitives de remplacement.

## 4. Hygiène mémoire & connexions
- Stocker et déconnecter toutes les `RBXScriptConnection` (UI, `UserInputService`, `RunService.RenderStepped` / `Heartbeat`, écouteurs de `PlayerGui` ou `Remotes`) via `:Disconnect()` (ou `Trove`/`Janitor` si ajouté au projet) lors de la fermeture de l'écran ou destruction de l'instance.
- Ne jamais empiler de nouvelles connexions à chaque réouverture d'une modale ou mise à jour d'un panneau réutilisé.
