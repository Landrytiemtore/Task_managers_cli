import 'dart:io';

import 'package:test/test.dart';
import 'package:task_manager_cli/exceptions/task_exceptions.dart';
import 'package:task_manager_cli/models/priority.dart';
import 'package:task_manager_cli/models/task.dart';
import 'package:task_manager_cli/repository/task_repository.dart';
import 'package:task_manager_cli/services/task_service.dart';

void main() {
  late Directory tempDir;
  late String filePath;
  late TaskRepository repository;

  setUp(() {
    // Chaque test utilise un dossier temporaire isolé : pas d'effets de bord
    // entre les tests, et rien n'est écrit dans le repo git.
    tempDir = Directory.systemTemp.createTempSync('task_repo_test_');
    filePath = '${tempDir.path}/tasks.json';
    repository = TaskRepository(filePath);
  });

  tearDown(() {
    tempDir.deleteSync(recursive: true);
  });

  group('TaskRepository (Repository<Task>)', () {
    test('add() puis getAll() retrouve la tâche ajoutée', () {
      final task = SimpleTask(id: '1', title: 'Test', priority: Priority.low);
      repository.add(task);

      expect(repository.getAll(), hasLength(1));
      expect(repository.getAll().first.id, '1');
    });

    test('add() persiste sur disque : un nouveau repository relit le fichier', () {
      repository.add(SimpleTask(id: '1', title: 'Persistée', priority: Priority.high));

      final reloaded = TaskRepository(filePath);
      expect(reloaded.getAll(), hasLength(1));
      expect(reloaded.getAll().first.title, 'Persistée');
    });

    test('add() lève DuplicateTaskException sur un id déjà présent', () {
      repository.add(SimpleTask(id: '1', title: 'Original', priority: Priority.low));

      expect(
        () => repository.add(SimpleTask(id: '1', title: 'Doublon', priority: Priority.low)),
        throwsA(isA<DuplicateTaskException>()),
      );
    });

    test('deleteById() lève TaskNotFoundException si l\'id est inconnu', () {
      expect(
        () => repository.deleteById('inexistant'),
        throwsA(isA<TaskNotFoundException>()),
      );
    });

    test('deleteById() retire bien la tâche de la liste', () {
      repository.add(SimpleTask(id: '1', title: 'À supprimer', priority: Priority.low));
      repository.deleteById('1');

      expect(repository.getAll(), isEmpty);
    });

    test('sortedByPriority() trie du plus urgent au moins urgent', () {
      repository.add(SimpleTask(id: '1', title: 'Basse', priority: Priority.low));
      repository.add(SimpleTask(id: '2', title: 'Haute', priority: Priority.high));

      final sorted = repository.sortedByPriority();
      expect(sorted.first.priority, Priority.high);
      expect(sorted.last.priority, Priority.low);
    });
  });

  group('TaskService', () {
    test('addTask() avec urgent:true crée bien une UrgentTask', () {
      final service = TaskService(repository);
      final task = service.addTask(title: 'Bug prod', priorityStr: 'high', urgent: true);

      expect(task, isA<UrgentTask>());
      expect(repository.getAll(), hasLength(1));
    });

    test('completeTask() marque la tâche comme terminée et persiste', () {
      final service = TaskService(repository);
      final task = service.addTask(title: 'À finir', priorityStr: 'medium');

      service.completeTask(task.id);

      final reloaded = repository.findById(task.id);
      expect(reloaded!.isDone, isTrue);
    });
  });
}
