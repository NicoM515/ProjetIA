---
trigger: glob
globs: "**/*.luau, **/*.lua"
description: Table anti-hallucination d'API Roblox/Luau, interdictions cross-contexte et remplacements modernes obligatoires.
---

# Anti-Hallucination & Luau Moderne (`**/*.luau`, `**/*.lua`)

Ne jamais inventer de méthode, propriété, service ou énumération Roblox/Luau. En cas de doute, vérifier sur `sourcemap.json`, la documentation officielle ou `luau-lsp`.

## 1. Table des API fréquemment hallucinées (à bannir absolument)

| API hallucinée / inexistante | Équivalent réel Roblox / Luau |
| :--- | :--- |
| `RemoteEvent:FireAllClientsExcept(p, ...)` / `FireOtherClients(p, ...)` | Boucler sur `Players:GetPlayers()`, filtrer `other ~= p`, appeler `remote:FireClient(other, ...)` |
| `Instance:WaitForChildOfClass(cls)` | `instance:FindFirstChildOfClass(cls)` (ou boucle sur `ChildAdded` si attente requise) |
| `Instance:GetDescendantsOfClass(cls)` | `instance:FindFirstChildWhichIsA(cls, true)` (premier match) ou boucle sur `instance:GetDescendants()` avec `:IsA(cls)` |
| `DataStore:SaveAsync(...)` / `LoadAsync(...)` / `DataStoreService:GetPlayerDataStore()` | `dataStore:UpdateAsync(key, fn)` / `dataStore:GetAsync(key)` sur `DataStoreService:GetDataStore(name)` |
| `MarketplaceService:PlayerOwnsGamePass(...)` | `MarketplaceService:UserOwnsGamePassAsync(userId, passId)` (sous `pcall`) |
| `TweenService:Tween(obj, info, props)` | `TweenService:Create(obj, info, props):Play()` |
| `Model:SetPivot(cframe)` | `pvInstance:PivotTo(cframe)` |
| `task.sleep(sec)` / `task.yield()` | `task.wait(sec)` / `coroutine.yield()` |
| `table.contains(t, v)` | `table.find(t, v) ~= nil` |
| `table.keys(t)` | Boucle `for k in pairs(t) do` (ou `for k in t do`) |
| `string.startswith(s, prefix)` | `string.sub(s, 1, #prefix) == prefix` (ou `string.find(s, prefix, 1, true) == 1`) |
| `string.trim(s)` | `string.match(s, "^%s*(.-)%s*$")` |

## 2. Interdictions strictes & frontières de contexte

- **Cross-contexte interdit** :
  - Jamais `Players.LocalPlayer`, `UserInputService`, `StarterGui` (manipulation locale) ou `workspace.CurrentCamera` dans un script `.server.luau` ou module réservé au serveur.
  - Jamais `DataStoreService`, `ServerStorage` ou `ServerScriptService` dans un script `.client.luau` ou module client.
- **Boucles dangereuses interdites** :
  - Jamais `while wait() do` ni `while task.wait() do` comme condition de boucle : utiliser `while running do ... task.wait(...) end` ou des événements (`RunService.Heartbeat`, signaux).
  - Jamais de boucle infinie (`while true do` / `repeat ... until`) sans `yield` (`task.wait`, `RunService.*.Wait()`) sur le chemin d'exécution.
- **API éphémères / dépréciées interdites** : ne jamais appeler d'API non vérifiées, de méthodes dépréciées ou de champs privés non documentés.

## 3. Remplacements modernes obligatoires

| Ancien / déprécié | Remplacement moderne obligatoire |
| :--- | :--- |
| `Region3` / `FindPartsInRegion3` | `OverlapParams` avec `workspace:GetPartBoundsInBox()`, `GetPartBoundsInRadius()` ou `GetPartsInPart()` |
| `BodyVelocity`, `BodyPosition`, `BodyGyro`, `BodyMover`, `BasePart.Velocity` | `LinearVelocity`, `AlignPosition`, `AlignOrientation`, `BasePart.AssemblyLinearVelocity` |
| Service `Chat` (`Chat:FilterStringAsync`, `SetBubbleChatSettings`) | `TextChatService` + `TextService:FilterStringAsync()` (côté serveur uniquement) |
| `wait()`, `spawn()`, `delay()` | `task.wait()`, `task.spawn()`, `task.defer()`, `task.delay()` |
| `Ray.new` + `workspace:FindPartOnRay(...)` | `RaycastParams` + `workspace:Raycast(origin, direction, params)` |
| `Model:SetPrimaryPartCFrame()` | `pvInstance:PivotTo(cframe)` |
| `Humanoid:LoadAnimation()` | `animator:LoadAnimation(animation)` (`Animator` enfant du `Humanoid` / `AnimationController`) |
| `instance:Remove()` | `instance:Destroy()` |
| `Instance.new(className, parent)` | Configurer toutes les propriétés d'abord, puis assigner `instance.Parent = parent` en dernier |
