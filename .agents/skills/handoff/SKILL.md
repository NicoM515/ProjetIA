---
name: handoff
description: Procédure de fin de session et passation inter-sessions : vérifications CLI, proposition de commit Git, mise à jour de HANDOFF.md et promotion des règles durables.
---

# Passation & Fin de Session (`handoff`)

Utiliser ce skill avant `/clear`, `/compact` ou toute fin de session afin qu'un agent repartant sans contexte puisse reprendre immédiatement sans perte d'information.

## Étapes obligatoires

1. **Exécuter les vérifications CLI disponibles** (PowerShell 5.1, séparateur `;` et vérification de `$LASTEXITCODE`) :
   ```powershell
   selene src/
   rojo build default.project.json -o build/game.rbxlx
   graphify update .
   ```
   - Si `sourcemap.json` et un fichier de types `globalTypes.d.luau` sont présents, exécuter également :
     ```powershell
     rojo sourcemap default.project.json --output sourcemap.json
     luau-lsp analyze --sourcemap=sourcemap.json --definitions=globalTypes.d.luau src/
     ```

2. **Vérifier l'état Git et proposer un commit** :
   - Exécuter `git status -sb`.
   - Si un dépôt Git existe et comporte des changements non commités, **proposer** un message de commit Conventional Commits concis à l'utilisateur sans commiter sans son accord. (Si le dossier n'est pas un dépôt Git, le noter brièvement.)

3. **Mettre à jour `HANDOFF.md` à la racine** :
   - Rédiger pour un lecteur sans historique de conversation en conservant les informations critiques du projet (Cloud version, règles utilisateur, pièges résolus) et en structurant obligatoirement autour des 5 sections suivantes :
     - `## Objectif actuel`
     - `## Fait et vérifié`
     - `## Fichiers touchés`
     - `## Décisions & pièges`
     - `## Prochaine étape concrète`

4. **Promouvoir toute nouvelle règle durable** :
   - Si la session a révélé une contrainte permanente ou un piège récurrent :
     - L'ajouter dans le fichier `.agents/rules/*.md` correspondant (ou dans `AGENTS.md` uniquement s'il s'agit d'un invariant critique, tout en gardant `AGENTS.md` **strictement < 230 mots**).
     - Éviter de dupliquer des règles temporaires dans `AGENTS.md`.
