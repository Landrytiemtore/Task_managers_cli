import '../exceptions/task_exceptions.dart';

/// Niveau de priorité d'une tâche.
///
/// L'ordre de déclaration (low, medium, high) est utilisé pour le tri :
/// on s'appuie sur `index` pour comparer deux priorités entre elles.
enum Priority { low, medium, high }

/// Fonctions utilitaires attachées à [Priority].
extension PriorityParsing on Priority {
  String get label => name;
}

/// Convertit une chaîne ("low"/"medium"/"high", insensible à la casse)
/// en [Priority]. Lève [InvalidTaskException] si la valeur est inconnue.
Priority priorityFromString(String value) {
  switch (value.trim().toLowerCase()) {
    case 'low':
      return Priority.low;
    case 'medium':
      return Priority.medium;
    case 'high':
      return Priority.high;
    default:
      throw InvalidTaskException(
        'Priorité invalide : "$value" (attendu: low, medium, high)',
      );
  }
}
