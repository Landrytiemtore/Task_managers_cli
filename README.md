# Task Manager CLI

Application en ligne de commande de gestion de tâches, écrite en **Dart pur** (sans Flutter).

## Fonctionnalités

- Ajouter une tâche (titre, priorité `low`/`medium`/`high`, date limite optionnelle)
- Lister toutes les tâches, triées par priorité ou par date limite
- Marquer une tâche comme terminée
- Supprimer une tâche
- Persistance automatique dans un fichier JSON local (`tasks.json`)

## Concepts Dart mis en œuvre

| Exigence | Où |
|---|---|
| Classe abstraite + héritage | `Task` (abstraite) → `SimpleTask`, `UrgentTask` dans `lib/models/task.dart` |
| Interface | `Task implements Comparable<Task>` et `TaskRepository implements Repository<Task>` |
| Générique | `abstract class Repository<T>` dans `lib/repository/repository.dart` |
| Exceptions personnalisées | `lib/exceptions/task_exceptions.dart` (`TaskNotFoundException`, `InvalidTaskException`, `DuplicateTaskException`, `StorageException`) |
| Tests unitaires | `test/task_test.dart` et `test/repository_test.dart` (13 tests au total) |

## Prérequis

- [Dart SDK](https://dart.dev/get-dart) installé (`dart --version` doit fonctionner, version ≥ 3.0.0).

## Installation

```bash
git clone <url-de-ton-repo>
cd task_manager_cli
dart pub get
```

## Lancer l'application

L'appli fonctionne de deux façons :

### Mode "une commande" (recommandé pour scripter)

```bash
dart run bin/main.dart add "Réviser Dart" medium
dart run bin/main.dart list
```

Chaque appel exécute une action puis se termine — c'est normal, ce n'est pas une appli qui reste ouverte.

### Mode interactif (pratique pour tester à la main)

Si tu lances le programme **sans aucun argument**, il ouvre une invite qui reste active :

```bash
dart run bin/main.dart
```

```
=== Gestionnaire de tâches (mode interactif) ===
Tape "help" pour voir les commandes, "exit" pour quitter.

> add "Réviser Dart" medium
Tâche ajoutée : [ ] MEDIUM #ky3f2a1  Réviser Dart
> list
Tâches (triées par priority) :
  [ ] MEDIUM #ky3f2a1  Réviser Dart
> exit
À bientôt !
```

Tape `exit` ou `quit` pour fermer proprement.

### Exemples de commandes (les deux modes acceptent la même syntaxe)

```bash
# Aide
help

# Ajouter une tâche simple
add "Réviser Dart" medium

# Ajouter une tâche urgente avec date limite
add "Livrer le projet" high --due 2026-08-01 --urgent

# Lister les tâches (triées par priorité par défaut)
list

# Lister triées par date limite
list --sort deadline

# Marquer une tâche comme terminée (utiliser l'id affiché par "list")
done <id>

# Supprimer une tâche
delete <id>
```

Les tâches sont sauvegardées dans un fichier `tasks.json` créé dans le
dossier courant au premier lancement.

## Lancer les tests

```bash
dart test
```

Cela exécute tous les tests du dossier `test/` :
- `test/task_test.dart` : modèles, héritage, sérialisation JSON, tri.
- `test/repository_test.dart` : persistance, exceptions, générique `Repository<T>`.

## Structure du projet

```
task_manager_cli/
├── bin/
│   └── main.dart               # point d'entrée
├── lib/
│   ├── cli/
│   │   └── cli_runner.dart     # parsing des commandes
│   ├── exceptions/
│   │   └── task_exceptions.dart
│   ├── models/
│   │   ├── priority.dart
│   │   └── task.dart           # Task (abstraite), SimpleTask, UrgentTask
│   ├── repository/
│   │   ├── repository.dart     # interface générique Repository<T>
│   │   └── task_repository.dart
│   └── services/
│       └── task_service.dart
├── test/
│   ├── task_test.dart
│   └── repository_test.dart
├── pubspec.yaml
└── README.md
```

## Notes de conception

- La persistance réécrit entièrement le fichier JSON à chaque modification
  (`add`, `done`, `delete`) : simple et suffisant pour un usage CLI local.
- `UrgentTask` illustre l'héritage avec un comportement propre : elle sait
  détecter si elle est en retard (`isOverdue`) et affiche un marqueur visuel
  dans `toString()`.
- Les tests de repository utilisent un dossier temporaire système
  (`Directory.systemTemp`) pour ne jamais toucher au vrai fichier `tasks.json`
  ni polluer le dépôt git.
