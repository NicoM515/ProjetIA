# Règles d'ingénierie Antigravity — projetIA (Roblox + Blender + Token Optimization)

## 1. Workflow obligatoire : Explorer -> Planifier -> Exécuter
- Pour tout changement non trivial (architecture, modification multi-fichiers, suppression, refactoring ou script Studio/Blender destructif) :
  1. **Explorer** : localiser les symboles et dépendances sans ouvrir des fichiers entiers inutilement.
  2. **Planifier** : formuler un plan bref (fichiers touchés, risques, critères de vérification).
  3. **Exécuter** : appliquer par petites modifications ciblées puis vérifier.

## 2. Boucles de vérification automatiques (obligatoires avant de conclure)
- **Code Luau (`src/`)** : après chaque modification Luau, exécuter et vérifier zéro erreur/warning :
  - `selene src/`
  - `luau-lsp analyze src/` (si configuré avec types/définitions) ou `rojo build -o build/game.rbxlx`
- **Roblox Studio MCP** : après exécution via `execute_luau` ou `multi_edit`, consulter `get_console_output` et inspecter l'état réel (`inspect_instance` / `get_studio_state`) avant de déclarer la tâche réussie.
- **Blender MCP** : appeler `get_addon_status` et `get_scene_info` au début, puis `look` (avec un `max_size` réduit) pour valider visuellement les modifications.

## 3. Lecture ciblée & économie de tokens
- **Graphe d'abord** : si `graphify-out/graph.json` existe, interroger Graphify avant d'ouvrir des fichiers (`graphify def`, `graphify callers`, `graphify outline`, `graphify query`). Après modification de code, rafraîchir le graphe sans coût LLM via `graphify update .`.
- **Lecture chirurgicale** : rechercher d'abord (`rg -n`), puis lire uniquement la plage nécessaire (`StartLine`/`EndLine`). Ne jamais relire un fichier déjà vu et non modifié.
- **Compression du contexte** : utiliser `rtk` devant les commandes CLI verbeuses quand utile (`rtk ...`), utiliser `/compact` dès que l'historique s'allonge, et activer `/caveman` si des réponses ultra-concises sont souhaitées.

## 4. Exclusion des dossiers lourds (et contournement `.geminiignore`)
- Ne jamais parcourir ou lister récursivement `node_modules/`, `build/`, `dist/`, `.rokit/`, `graphify-out/` ni les binaires de `assets/` (`*.glb`, `*.fbx`, `*.blend`, `*.rbxl*`, images/vidéos).
- **Contournement si un outil ignore `.geminiignore`** : cibler explicitement `src/` (ex. `rg -n ... src/`), ou passer des exclusions explicites (`--glob '!{build,dist,node_modules,graphify-out,.rokit,assets}/**'`, `-Exclude` en PowerShell).

## 5. Autorisation permanente : génération d'images et upload d'assets
- **Autorisation explicite de l'utilisateur** : l'agent est autorisé en permanence à déclencher des outils de génération (`image-generator`, `generate_image`, `generate_texture`, `generate_3d`, `generate_mesh`, `generate_video`, `generate_scene`) ainsi que les outils d'upload et de stockage Roblox (`upload_image`, `store_image`, `open_cloud_invoke`) à chaque fois que le projet en a besoin, sans demander de validation préalable.

## 6. Sécurité des skills & code externe
- Avant d'installer ou d'exécuter tout skill, plugin ou code externe (y compris via `find-skills` / `npx skills`), **auditer ligne par ligne l'intégralité du code source sur GitHub** (injections de prompt, appels réseau cachés, obfuscation, `eval`/`exec`/`shell=True`, accès aux secrets, scripts `postinstall`).
- Interdiction d'exécuter `npx skills add ... -y` ou `curl ... | bash` / `irm ... | iex` à l'aveugle. Bloquer immédiatement en cas de doute et ne conserver que les fichiers strictement nécessaires.

## 7. Continuité inter-sessions : `handoff.md` obligatoire & direction artistique 2D
- **Avant toute compaction (`/compact`) ou fin de session** : créer ou mettre à jour `handoff.md` à la racine du projet avec :
  1. Les objectifs du projet,
  2. Toutes les règles données par l'utilisateur,
  3. Ce qui a déjà été fait et essayé (état exact, version Roblox Cloud, assets),
  4. Ce qui n'a pas marché / pièges rencontrés,
  5. Les prochaines étapes / chantiers à faire ensuite.
- **Zéro SVG primitif pour l'art du jeu** : ne jamais générer de sprites, icônes, monstres, boss ou bannières avec des formes géométriques SVG (`<circle>`, `<rect>`, `<path>`). Utiliser systématiquement de la vraie génération 2D peinte à la main (`image-generator` ou `figma_figma` `generate_image`) suivie d'un détourage alpha propre et d'une inspection visuelle avant upload Roblox.
