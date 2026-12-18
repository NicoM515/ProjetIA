---
trigger: glob
globs: "src/server/**/*.luau"
description: Autorité serveur, validation en couches des Remotes, persistance DataStore sécurisée, ProcessReceipt et cycle de vie joueurs.
---

# Sécurité Serveur & DataStore (`src/server/**/*.luau`)

## 1. Autorité serveur & cloisonnement
- **Client non fiable** : le client envoie uniquement une **intention** (ex. id d'action, cible demandée), jamais un prix, une récompense, des dégâts, un cooldown ou un état final. Tous les calculs autoritaires vivent dans `src/server/` (`Main.server.luau`, `DataService.luau`, `MonetizationService.luau`, `*Service.luau`).
- **Zéro logique sensible en partagé** : ne jamais cacher de logique métier critique, de secrets ou de mutations d'état derrière `if RunService:IsServer()` dans un module de `src/shared/` (`ReplicatedStorage.Shared`).

## 2. Validation en couches sur chaque `OnServerEvent` / `OnServerInvoke`
Appliquer systématiquement cet ordre de validation avant toute mutation :
1. **Rate-limit par joueur** : vérifier le cooldown / quota de requêtes par `player` avant tout traitement.
2. **Type strict (`typeof()`)** : valider le type de chaque argument reçu ; rejeter tout argument inattendu.
3. **Nombres finis (`math.isfinite()`)** : bloquer impérativement `NaN` (`x ~= x`), `math.huge`, `-math.huge` (`-1/0`), les négatifs illégaux et vérifier les bornes (`math.clamp` ou rejet explicite).
4. **Chaînes & tables** : contrôler `utf8.len(str)` (rejeter les séquences UTF-8 invalides), la longueur maximale en octets/caractères et le nombre max d'entrées/profondeur d'une table.
5. **Instances** : vérifier `typeof(inst) == "Instance"`, `inst:IsA(expectedClass)` et l'ascendance autorisée (`inst:IsDescendantOf(...)`).
6. **Métier & monde** : vérifier les permissions, l'appartenance, la distance maximale et la ligne de vue (`workspace:Raycast`) lorsque pertinent.

## 3. Anti-duplication & concurrence
- **Verrous avant `yield`** : toujours poser les verrous, états en cours et timestamps de cooldown **avant le premier `yield`** (`task.wait`, `WaitForChild`, `GetAsync`, `UpdateAsync`, `FilterStringAsync`, etc.) afin d'empêcher les doubles dépenses ou duplications par appels concurrents.
- Libérer les verrous proprement (y compris en cas d'erreur sous `pcall`).

## 4. Réseau & Remotes
- **Interdiction absolue** de `RemoteFunction:InvokeClient()` (risque de blocage infini ou d'erreur client non maîtrisée). Utiliser un `RemoteEvent` (`FireClient`) si le serveur doit notifier un client.
- Utiliser `UnreliableRemoteEvent` pour la télémétrie ou effets visuels haute fréquence tolérants aux pertes.

## 5. Persistance DataStore & Monétisation
- **Sauvegarde sécurisée** : utiliser `ProfileStore` (si ajouté au projet) ou `DataStore:UpdateAsync(key, transformFn)` encapsulé dans `pcall` avec retries + backoff exponentiel. Bannir `SetAsync` brut pour les profils critiques.
- **Callback pur dans `UpdateAsync`** : ne jamais exécuter d'opération qui `yield` à l'intérieur du callback de transformation passé à `UpdateAsync`.
- **Protection anti-écrasement** : ne jamais sauvegarder les données d'un joueur dont le chargement initial a échoué (marquer explicitement `loaded == true` avant toute écriture).
- **Fermeture propre** : enregistrer `game:BindToClose()` et traiter les sauvegardes des joueurs encore connectés en parallèle (`task.spawn`) pour rester largement sous le plafond des 30 secondes.
- **Monétisation (`MonetizationService.luau`)** : assigner `MarketplaceService.ProcessReceipt` **une seule fois** côté serveur ; vérifier l'idempotence via le `PurchaseId`, **octroyer et enregistrer l'achat avant** de retourner `Enum.ProductPurchaseDecision.PurchaseGranted`, sinon retourner `Enum.ProductPurchaseDecision.NotProcessedYet`.

## 6. Cycle de vie joueurs & entités
- **Solo Studio & joueurs déjà présents** : toujours itérer sur `Players:GetPlayers()` au démarrage en plus de connecter `Players.PlayerAdded`.
- **Nettoyage systématique** : déconnecter toute `RBXScriptConnection` (ou nettoyer via `Trove`/`Janitor`), annuler les tâches en cours et purger caches, verrous et états temporaires sur `Players.PlayerRemoving` ainsi que sur `CollectionService:GetInstanceRemovedSignal(tag)`.
