/// Exceptions personnalisées utilisées dans toute l'application.
///
/// On implémente [Exception] (plutôt qu'étendre [Error]) car ce sont
/// des erreurs "attendues" liées à la logique métier, pas des bugs.
library task_exceptions;

/// Levée quand on cherche une tâche par id et qu'elle n'existe pas.
class TaskNotFoundException implements Exception {
  final String message;
  TaskNotFoundException(this.message);

  @override
  String toString() => 'TaskNotFoundException: $message';
}

/// Levée quand les données fournies pour créer/modifier une tâche
/// sont invalides (titre vide, priorité inconnue, date invalide...).
class InvalidTaskException implements Exception {
  final String message;
  InvalidTaskException(this.message);

  @override
  String toString() => 'InvalidTaskException: $message';
}

/// Levée quand on tente d'ajouter une tâche dont l'id existe déjà.
class DuplicateTaskException implements Exception {
  final String message;
  DuplicateTaskException(this.message);

  @override
  String toString() => 'DuplicateTaskException: $message';
}

/// Levée en cas de problème de lecture/écriture du fichier JSON.
class StorageException implements Exception {
  final String message;
  StorageException(this.message);

  @override
  String toString() => 'StorageException: $message';
}
