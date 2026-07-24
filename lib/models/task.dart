import 'priority.dart';
import '../exceptions/task_exceptions.dart';

/// Classe abstraite représentant une tâche.
///
/// - C'est une **classe abstraite** : impossible d'écrire `Task(...)`
///   directement, seulement via ses sous-classes ([SimpleTask], [UrgentTask]).
/// - Elle implémente l'**interface** `Comparable<Task>`, ce qui permet
///   de trier une `List<Task>` avec `list.sort()` directement (tri par priorité).
abstract class Task implements Comparable<Task> {
  final String id;
  String title;
  Priority priority;
  DateTime? deadline;
  bool isDone;

  Task({
    required this.id,
    required this.title,
    required this.priority,
    this.deadline,
    this.isDone = false,
  }) {
    if (title.trim().isEmpty) {
      throw InvalidTaskException('Le titre d\'une tâche ne peut pas être vide.');
    }
  }

  /// Chaque sous-classe sait se sérialiser elle-même en JSON.
  /// Le [TaskRepository] n'a jamais besoin de savoir si c'est une
  /// [SimpleTask] ou une [UrgentTask] : il appelle juste `task.toJson()`.
  /// (polymorphisme)
  Map<String, dynamic> toJson();

  /// Discriminant utilisé pour reconstruire le bon type concret au chargement.
  String get type;

  void markDone() => isDone = true;

  /// Comparaison par priorité décroissante (high avant low).
  /// Permet `tasks.sort()` pour trier par priorité directement.
  @override
  int compareTo(Task other) => other.priority.index.compareTo(priority.index);

  @override
  String toString() {
    final status = isDone ? '[x]' : '[ ]';
    final due = deadline != null
        ? ' (échéance: ${deadline!.toIso8601String().split('T').first})'
        : '';
    return '$status ${priority.label.toUpperCase().padRight(6)} #$id  $title$due';
  }

  /// Reconstruit le bon sous-type à partir d'un JSON, selon le champ "type".
  factory Task.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? 'simple';
    final deadlineStr = json['deadline'] as String?;

    if (type == 'urgent') {
      return UrgentTask(
        id: json['id'] as String,
        title: json['title'] as String,
        priority: priorityFromString(json['priority'] as String),
        deadline: deadlineStr != null ? DateTime.parse(deadlineStr) : null,
        isDone: json['isDone'] as bool? ?? false,
        escalateAfterHours: json['escalateAfterHours'] as int? ?? 24,
      );
    }

    return SimpleTask(
      id: json['id'] as String,
      title: json['title'] as String,
      priority: priorityFromString(json['priority'] as String),
      deadline: deadlineStr != null ? DateTime.parse(deadlineStr) : null,
      isDone: json['isDone'] as bool? ?? false,
    );
  }
}

/// Tâche "standard". C'est la sous-classe concrète la plus simple.
class SimpleTask extends Task {
  SimpleTask({
    required super.id,
    required super.title,
    required super.priority,
    super.deadline,
    super.isDone = false,
  });

  @override
  String get type => 'simple';

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'priority': priority.label,
        'deadline': deadline?.toIso8601String(),
        'isDone': isDone,
        'type': type,
      };
}

/// Tâche urgente : exemple d'**héritage** (Task → UrgentTask).
///
/// Une UrgentTask ajoute un comportement propre : elle sait dire si elle
/// est en retard (`isOverdue`) et affiche un marqueur visuel supplémentaire
/// (override de `toString`).
class UrgentTask extends Task {
  /// Nombre d'heures avant l'échéance à partir duquel on considère
  /// qu'il faut "escalader" (alerter) la tâche.
  final int escalateAfterHours;

  UrgentTask({
    required super.id,
    required super.title,
    required super.priority,
    super.deadline,
    super.isDone = false,
    this.escalateAfterHours = 24,
  });

  @override
  String get type => 'urgent';

  /// True si la deadline est dépassée et que la tâche n'est pas terminée.
  bool get isOverdue =>
      !isDone && deadline != null && DateTime.now().isAfter(deadline!);

  /// True si on entre dans la fenêtre d'escalade (proche de l'échéance).
  bool get needsEscalation {
    if (isDone || deadline == null) return false;
    final hoursLeft = deadline!.difference(DateTime.now()).inHours;
    return hoursLeft <= escalateAfterHours;
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'priority': priority.label,
        'deadline': deadline?.toIso8601String(),
        'isDone': isDone,
        'type': type,
        'escalateAfterHours': escalateAfterHours,
      };

  @override
  String toString() {
    final base = super.toString();
    if (isOverdue) return '$base ⚠️  EN RETARD';
    if (needsEscalation) return '$base ⏰ urgent';
    return base;
  }
}
