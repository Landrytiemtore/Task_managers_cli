import 'dart:convert';
import 'dart:io';

import '../exceptions/task_exceptions.dart';
import '../models/task.dart';
import 'repository.dart';

/// Implémentation concrète de `Repository<Task>`.
///
/// - `implements Repository<Task>` : instanciation du générique avec un
///   type précis.
/// - Persiste les tâches dans un fichier JSON local (le "fichier JSON"
///   demandé par le cahier des charges).
class TaskRepository implements Repository<Task> {
  final String filePath;
  final List<Task> _tasks = [];

  TaskRepository(this.filePath) {
    _load();
  }

  /// Charge les tâches depuis le fichier JSON s'il existe.
  void _load() {
    final file = File(filePath);
    if (!file.existsSync()) {
      return; // Premier lancement : pas de fichier, liste vide.
    }
    try {
      final content = file.readAsStringSync();
      if (content.trim().isEmpty) return;
      final decoded = jsonDecode(content) as List<dynamic>;
      _tasks
        ..clear()
        ..addAll(decoded
            .map((e) => Task.fromJson(e as Map<String, dynamic>))
            .toList());
    } on FormatException catch (e) {
      throw StorageException('Fichier JSON invalide ($filePath) : ${e.message}');
    } on IOException catch (e) {
      throw StorageException('Impossible de lire $filePath : $e');
    }
  }

  /// Réécrit tout le fichier JSON avec l'état courant en mémoire.
  void _save() {
    try {
      final file = File(filePath);
      file.parent.createSync(recursive: true);
      final jsonList = _tasks.map((t) => t.toJson()).toList();
      const encoder = JsonEncoder.withIndent('  ');
      file.writeAsStringSync(encoder.convert(jsonList));
    } on IOException catch (e) {
      throw StorageException('Impossible d\'écrire dans $filePath : $e');
    }
  }

  @override
  List<Task> getAll() => List.unmodifiable(_tasks);

  @override
  void add(Task item) {
    if (_tasks.any((t) => t.id == item.id)) {
      throw DuplicateTaskException('Une tâche avec l\'id "${item.id}" existe déjà.');
    }
    _tasks.add(item);
    _save();
  }

  @override
  Task? findById(String id) {
    for (final t in _tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  @override
  void deleteById(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) {
      throw TaskNotFoundException('Aucune tâche trouvée avec l\'id "$id".');
    }
    _tasks.removeAt(index);
    _save();
  }

  @override
  void update(Task item) {
    final index = _tasks.indexWhere((t) => t.id == item.id);
    if (index == -1) {
      throw TaskNotFoundException('Aucune tâche trouvée avec l\'id "${item.id}".');
    }
    _tasks[index] = item;
    _save();
  }

  /// Retourne une copie triée par priorité décroissante (high → low).
  /// S'appuie sur `Comparable<Task>` implémenté par [Task].
  List<Task> sortedByPriority() {
    final copy = List<Task>.from(_tasks);
    copy.sort(); // utilise Task.compareTo
    return copy;
  }

  /// Retourne une copie triée par date limite croissante.
  /// Les tâches sans date limite sont placées à la fin.
  List<Task> sortedByDeadline() {
    final copy = List<Task>.from(_tasks);
    copy.sort((a, b) {
      if (a.deadline == null && b.deadline == null) return 0;
      if (a.deadline == null) return 1;
      if (b.deadline == null) return -1;
      return a.deadline!.compareTo(b.deadline!);
    });
    return copy;
  }
}
