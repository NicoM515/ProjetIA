# Règle d'équipe — Subagents spécialisés `projetIA`

Cette règle définit les **6 rôles de subagents** du projet *Legend of Mushroom* (`projetIA`) afin de paralléliser la réflexion, la conception, le code Luau, l'art 2D peint et les audits QA.

## 1. Roster des 6 subagents

| Nom (`TypeName`) | Lecture/Écriture | MCP | Rôle principal |
| :--- | :--- | :--- | :--- |
| `lom-game-designer` | Lecture seule | Non | Fidélité *Legend of Mushroom* (`references_lom/`, `docs/lom_database.md`), blueprints des prochains Chantiers. |
| `lom-economy-balancer` | Lecture seule | Non | Audit des formules de combat (`CombatService`), stats (`DataService.computeStats`), courbes d'économie, drops et devises. |
| `lom-luau-architect` | Écriture (`src/`) | Non | Architecture `--!strict` (`src/shared/*Config.luau`, `Types.luau`, `src/server/*Service.luau`, `Main.server.luau`), DataStore, Selene/Rojo. |
| `lom-ui-crafter` | Écriture (`src/`) | Non | Interfaces 2D bois/parchemin/or (`src/client/*UI.luau`, `GameHUD.luau`), alignement `LoMShell` 9:16, zéro SVG. |
| `lom-art-director` | Écriture (`assets/`) | Oui | Génération d'assets 2D peints (`figma_figma` / `image-generator`), détourage Node + Chrome headless, contrôle planche QA (`read_file`), upload (`upload_image`). |
| `lom-qa-reviewer` | Écriture + QA Studio | Oui | Audit de sûreté runtime Lua, revue Selene/diff, synchronisation Studio (`multi_edit`), Playtest `screen_capture` + `get_console_output` avant `save_place`. |

## 2. Quand les déployer en parallèle

- **Avant un nouveau Chantier** : lancer `lom-game-designer` + `lom-economy-balancer` en parallèle pour figer le blueprint UI/gameplay et l'équilibrage.
- **Pendant un Chantier** : séparer backend (`lom-luau-architect`) + UI (`lom-ui-crafter`) + génération 2D (`lom-art-director`) lorsqu'ils touchent des fichiers distincts.
- **Avant tout Playtest / Cloud Save** : lancer `lom-qa-reviewer` en audit statique sur les fichiers modifiés puis pour la validation visuelle en Studio.
