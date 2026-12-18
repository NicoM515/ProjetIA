---
name: roblox-audit
description: Checklist d'audit pré-livraison Roblox/Luau (sécurité Remotes, fuites mémoire, API hallucinées) suivie de la chaîne de vérification CLI du projet.
---

# Audit Pré-Livraison Roblox / Luau (`roblox-audit`)

Utiliser ce skill avant toute livraison, sauvegarde Roblox Cloud (`save_place`) ou fin de chantier pour vérifier la sécurité serveur, l'hygiène mémoire, l'absence d'API hallucinées et la validité statique du code Luau.

## 1. Checklist d'audit statique ciblé

1. **Sécurité Remotes & Autorité Serveur (`src/server/**/*.luau`, `src/shared/Remotes.luau`)** :
   - Chaque `OnServerEvent` / `OnServerInvoke` applique la validation en couches : rate-limit joueur -> `typeof()` -> `math.isfinite()` (aucun `NaN`/`math.huge`/`-1/0`) -> `utf8.len()` et taille max -> `IsA()` / ascendance -> permissions / distance.
   - Les verrous et cooldowns anti-duplication sont posés **avant le premier `yield`**.
   - Aucun appel à `RemoteFunction:InvokeClient()`.
   - Aucune logique critique cachée derrière `if RunService:IsServer()` dans `src/shared/`.
   - Persistance via `ProfileStore` ou `DataStore:UpdateAsync` sous `pcall` + `BindToClose()`, sans `yield` dans le callback d'`UpdateAsync`, sans écriture si le chargement initial a échoué.
   - `MarketplaceService.ProcessReceipt` idempotent et octroyant l'achat avant `PurchaseGranted`.

2. **Mémoire & Cycle de vie (`src/server/**/*.luau`, `src/client/**/*.luau`)** :
   - Chaque `RBXScriptConnection` (UI, `RunService`, `UserInputService`, `Remotes`) est stockée et déconnectée (`:Disconnect()` ou `Trove`/`Janitor`).
   - Boucle sur `Players:GetPlayers()` en plus de `Players.PlayerAdded`.
   - Nettoyage complet des tables, verrous et connexions sur `Players.PlayerRemoving` et `CollectionService:GetInstanceRemovedSignal()`.

3. **API hallucinées & Luau `--!strict` (`src/**/*.luau`)** :
   - Vérifier la ligne 1 (`--!strict`) et l'absence de `:: any` non justifié.
   - Croiser les appels avec `.agents/rules/luau-anti-hallucination.md` (aucun `wait/spawn/delay`, `BodyMover`, `FindPartOnRay`, `Region3`, `Instance:Remove()`, `Instance.new(cls, parent)`, `FireAllClientsExcept`, `SetPivot`, `PlayerOwnsGamePass`, `table.contains`, `string.trim`, etc.).
   - Vérifier l'absence d'appels cross-contexte (`LocalPlayer` côté serveur, `DataStoreService`/`ServerStorage` côté client).

## 2. Chaîne de vérification CLI du projet

Exécuter les outils présents dans l'environnement (PowerShell 5.1 : utiliser `;` et contrôler `$LASTEXITCODE`) :

1. **Sourcemap Rojo** :
   ```powershell
   rojo sourcemap default.project.json --output sourcemap.json
   ```
2. **Analyse Luau LSP** (requiert les définitions de types Roblox, ex. `globalTypes.d.luau`) :
   ```powershell
   luau-lsp analyze --sourcemap=sourcemap.json src/
   ```
   *(Si `luau-lsp analyze` échoue faute de fichier `globalTypes.d.luau`, le signaler explicitement dans le rapport.)*
3. **Linter Selene** :
   ```powershell
   selene src/
   ```
4. **Formatage StyLua** (si installé) :
   ```powershell
   stylua --check src/
   ```
   *(Si `stylua` est absent du `PATH` / `rokit.toml`, le signaler explicitement dans le rapport.)*
5. **Build Rojo** :
   ```powershell
   rojo build default.project.json -o build/game.rbxlx
   ```

## 3. Format de sortie
- Lister uniquement les anomalies bloquantes ou avertissements avec `chemin/fichier.luau:ligne` et correction attendue, suivis du statut exact de chaque commande CLI exécutée.
