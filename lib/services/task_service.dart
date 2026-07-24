import 'dart:math';

import '../exceptions/task_exceptions.dart';
import '../models/priority.dart';
import '../models/task.dart';
import '../repository/task_repository.dart';

/// Couche "service" : contient la logique métier et s'appuie sur
/// [TaskRepository] pour la persistance. Le CLI ne parle qu'à ce service,
/// jamais directement au repository.
class TaskService {
  final TaskRepository _repository;
  final Random _random = Random();

  TaskService(this._repository);

  String _generateId() {
    // Id court, lisible, suffisant pour un usage CLI local.
    final timestamp = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    final salt = _random.nextInt(1000).toRadixString(36);
    return '$timestamp$salt';
  }

  /// Ajoute une tâche. `urgent: true` crée une [UrgentTask], sinon une
  /// [SimpleTask]. Lève [InvalidTaskException] si le titre est vide.
  Task addTask({
    required String title,
    required String priorityStr,
    String? deadlineStr,
    bool urgent = false,
  }) {
    if (title.trim().isEmpty) {
      throw InvalidTaskException('Le titre est obligatoire.');
    }

    final priority = priorityFromString(priorityStr);

    DateTime? deadline;
    if (deadlineStr != null && deadlineStr.trim().isNotEmpty) {
      try {
        deadline = DateTime.parse(deadlineStr.trim());
      } on FormatException {
        throw InvalidTaskException(
          'Date limite invalide : "$deadlineStr" (format attendu: AAAA-MM-JJ).',
        );
      }
    }

    final id = _generateId();
    final task = urgent
        ? UrgentTask(id: id, title: title.trim(), priority: priority, deadline: deadline)
        : SimpleTask(id: id, title: title.trim(), priority: priority, deadline: deadline);

    _repository.add(task);
    return task;
  }

  List<Task> listTasks({String sortBy = 'priority'}) {
    switch (sortBy) {
      case 'deadline':
        return _repository.sortedByDeadline();
      case 'priority':
      default:
        return _repository.sortedByPriority();
    }
  }

  void completeTask(String id) {
    final task = _repository.findById(id);
    if (task == null) {
      throw TaskNotFoundException('Aucune tâche trouvée avec l\'id "$id".');
    }
    task.markDone();
    _repository.update(task);
  }

  void deleteTask(String id) => _repository.deleteById(id);
}
