---
trigger: glob
globs: "default.project.json, **/init.meta.json"
description: Garde-fous Rojo/Studio, gestion de $ignoreUnknownInstances, limites live-sync et règles Studio MCP.
---

# Synchronisation Rojo & Roblox Studio (`default.project.json`, `**/init.meta.json`)

## 1. Protection des instances Studio (`$ignoreUnknownInstances`)
- Dès qu'un nœud dans `default.project.json` définit `"$path"`, Rojo utilise `"$ignoreUnknownInstances": false` par défaut et **supprime** les instances créées manuellement dans Studio à l'intérieur de ce service/dossier lors de la synchronisation.
- `"$ignoreUnknownInstances": true` ne protège que les **enfants directs** du nœud concerné (pas automatiquement les sous-dossiers).
- Pour préserver des instances Studio à l'intérieur d'un sous-dossier mappé par Rojo, placer un fichier `init.meta.json` dans ce sous-dossier avec :
  ```json
  {
    "ignoreUnknownInstances": true
  }
  ```
- **Interdiction** de modifier `default.project.json` sans accord explicite de l'utilisateur.

## 2. Limites connues de Rojo live-sync
- Certains types/propriétés ne se synchronisent pas proprement via live-sync : `MeshPart.MeshId`, le Terrain, les opérations CSG (`UnionOperation`), et des propriétés de services comme `HttpService.HttpEnabled` — les gérer dans Studio ou via un fichier `.rbxlx` reconstruit.
- **Prudence avec `emitLegacyScripts: false`** : sous `StarterPlayerScripts` et `StarterGui`, le passage au `RunContext` moderne peut modifier le moment d'exécution ou la duplication des scripts lors du spawn. Vérifier le comportement en Playtest avant tout changement.

## 3. Règles d'utilisation de Roblox Studio MCP
- **Ne jamais lister tous les scripts de la place** : une requête globale sur le `DataModel` risque d'inclure les `CoreScripts` / services internes et de saturer la fenêtre de contexte. Cibler uniquement `ServerScriptService.Server`, `ReplicatedStorage.Shared` et `StarterPlayer.StarterPlayerScripts.Client`.
- **Modifications en Playtest volatiles** : toute édition appliquée via Studio MCP pendant qu'un Playtest tourne est perdue dès l'arrêt (`Stop`). Éditer les scripts sur disque (Rojo) et n'exécuter `save_place` qu'une fois le Playtest arrêté et la console vérifiée.
