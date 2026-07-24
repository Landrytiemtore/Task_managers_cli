import 'package:test/test.dart';
import 'package:task_manager_cli/models/priority.dart';
import 'package:task_manager_cli/models/task.dart';
import 'package:task_manager_cli/exceptions/task_exceptions.dart';

void main() {
  group('SimpleTask', () {
    test('se crée correctement et expose ses champs', () {
      final task = SimpleTask(
        id: '1',
        title: 'Faire les courses',
        priority: Priority.medium,
      );

      expect(task.title, 'Faire les courses');
      expect(task.priority, Priority.medium);
      expect(task.isDone, isFalse);
      expect(task.type, 'simple');
    });

    test('lève InvalidTaskException si le titre est vide', () {
      expect(
        () => SimpleTask(id: '1', title: '   ', priority: Priority.low),
        throwsA(isA<InvalidTaskException>()),
      );
    });

    test('toJson / Task.fromJson sont symétriques', () {
      final original = SimpleTask(
        id: '42',
        title: 'Écrire le README',
        priority: Priority.high,
        deadline: DateTime(2026, 8, 1),
      );

      final json = original.toJson();
      final restored = Task.fromJson(json);

      expect(restored, isA<SimpleTask>());
      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.priority, original.priority);
      expect(restored.deadline, original.deadline);
    });

    test('markDone() passe isDone à true', () {
      final task = SimpleTask(id: '1', title: 'Test', priority: Priority.low);
      expect(task.isDone, isFalse);
      task.markDone();
      expect(task.isDone, isTrue);
    });
  });

  group('UrgentTask (héritage)', () {
    test('est bien une sous-classe de Task', () {
      final task = UrgentTask(
        id: '9',
        title: 'Livrer le projet',
        priority: Priority.high,
      );
      expect(task, isA<Task>());
      expect(task.type, 'urgent');
    });

    test('isOverdue est vrai si la deadline est passée et la tâche non faite', () {
      final task = UrgentTask(
        id: '9',
        title: 'Tâche en retard',
        priority: Priority.high,
        deadline: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(task.isOverdue, isTrue);
    });

    test('isOverdue est faux si la tâche est terminée, même en retard', () {
      final task = UrgentTask(
        id: '9',
        title: 'Tâche finie',
        priority: Priority.high,
        deadline: DateTime.now().subtract(const Duration(days: 1)),
        isDone: true,
      );
      expect(task.isOverdue, isFalse);
    });

    test('round-trip JSON conserve escalateAfterHours et le type urgent', () {
      final original = UrgentTask(
        id: '7',
        title: 'Corriger le bug critique',
        priority: Priority.high,
        escalateAfterHours: 6,
      );
      final restored = Task.fromJson(original.toJson());

      expect(restored, isA<UrgentTask>());
      expect((restored as UrgentTask).escalateAfterHours, 6);
    });
  });

  group('Tri par priorité (Comparable)', () {
    test('compareTo trie high avant medium avant low', () {
      final low = SimpleTask(id: '1', title: 'a', priority: Priority.low);
      final high = SimpleTask(id: '2', title: 'b', priority: Priority.high);
      final medium = SimpleTask(id: '3', title: 'c', priority: Priority.medium);

      final tasks = [low, high, medium]..sort();

      expect(tasks, [high, medium, low]);
    });
  });

  group('priorityFromString', () {
    test('lève InvalidTaskException pour une valeur inconnue', () {
      expect(
        () => priorityFromString('urgentissime'),
        throwsA(isA<InvalidTaskException>()),
      );
    });
  });
}
