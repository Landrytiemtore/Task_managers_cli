import 'dart:io';

import '../exceptions/task_exceptions.dart';
import '../models/task.dart';
import '../services/task_service.dart';

/// Analyse les arguments de la ligne de commande et exécute la bonne action.
///
/// Commandes supportées :
///   add "<titre>" <low|medium|high> [--due AAAA-MM-JJ] [--urgent]
///   list [--sort priority|deadline]
///   done <id>
///   delete <id>
///   help
class CliRunner {
  final TaskService service;

  CliRunner(this.service);

  void run(List<String> args) {
    if (args.isEmpty) {
      _printHelp();
      return;
    }

    final command = args.first;
    final rest = args.skip(1).toList();

    try {
      switch (command) {
        case 'add':
          _handleAdd(rest);
          break;
        case 'list':
          _handleList(rest);
          break;
        case 'done':
          _handleDone(rest);
          break;
        case 'delete':
          _handleDelete(rest);
          break;
        case 'help':
        case '--help':
        case '-h':
          _printHelp();
          break;
        default:
          print('Commande inconnue : "$command". Tape "help" pour la liste des commandes.');
      }
    } on InvalidTaskException catch (e) {
      print('Erreur : ${e.message}');
    } on TaskNotFoundException catch (e) {
      print('Erreur : ${e.message}');
    } on DuplicateTaskException catch (e) {
      print('Erreur : ${e.message}');
    } on StorageException catch (e) {
      print('Erreur de stockage : ${e.message}');
    }
  }

  void _handleAdd(List<String> args) {
    if (args.length < 2) {
      print('Usage : add "<titre>" <low|medium|high> [--due AAAA-MM-JJ] [--urgent]');
      return;
    }
    final title = args[0];
    final priority = args[1];
    String? due;
    var urgent = false;

    for (var i = 2; i < args.length; i++) {
      if (args[i] == '--due' && i + 1 < args.length) {
        due = args[i + 1];
        i++;
      } else if (args[i] == '--urgent') {
        urgent = true;
      }
    }

    final task = service.addTask(
      title: title,
      priorityStr: priority,
      deadlineStr: due,
      urgent: urgent,
    );
    print('Tâche ajoutée : $task');
  }

  void _handleList(List<String> args) {
    var sortBy = 'priority';
    for (var i = 0; i < args.length; i++) {
      if (args[i] == '--sort' && i + 1 < args.length) {
        sortBy = args[i + 1];
      }
    }

    final tasks = service.listTasks(sortBy: sortBy);
    if (tasks.isEmpty) {
      print('Aucune tâche pour le moment.');
      return;
    }
    print('Tâches (triées par $sortBy) :');
    for (final Task t in tasks) {
      print('  $t');
    }
  }

  void _handleDone(List<String> args) {
    if (args.isEmpty) {
      print('Usage : done <id>');
      return;
    }
    service.completeTask(args.first);
    print('Tâche ${args.first} marquée comme terminée.');
  }

  void _handleDelete(List<String> args) {
    if (args.isEmpty) {
      print('Usage : delete <id>');
      return;
    }
    service.deleteTask(args.first);
    print('Tâche ${args.first} supprimée.');
  }

  /// Mode interactif : reste ouvert et lit des commandes une à une au
  /// clavier, jusqu'à ce que l'utilisateur tape "exit" ou "quit".
  /// Utile quand l'appli est lancée sans argument (ex: double-clic,
  /// ou `dart run bin/main.dart` sans rien après).
  void runInteractive() {
    print('=== Gestionnaire de tâches (mode interactif) ===');
    print('Tape "help" pour voir les commandes, "exit" pour quitter.\n');

    while (true) {
      stdout.write('> ');
      final line = stdin.readLineSync();

      if (line == null) {
        // Ex: entrée redirigée depuis un fichier vide, ou Ctrl+D/Ctrl+Z.
        break;
      }

      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      if (trimmed == 'exit' || trimmed == 'quit') {
        print('À bientôt !');
        break;
      }

      run(_tokenize(trimmed));
    }
  }

  /// Découpe une ligne saisie en tokens, en respectant les guillemets
  /// doubles (pour que les titres avec espaces restent un seul argument).
  /// Exemple : add "Réviser Dart" high  ->  [add, Réviser Dart, high]
  List<String> _tokenize(String input) {
    final pattern = RegExp(r'"([^"]*)"|(\S+)');
    return pattern
        .allMatches(input)
        .map((m) => m.group(1) ?? m.group(2)!)
        .toList();
  }

  void _printHelp() {
    print('''
Gestionnaire de tâches — commandes disponibles :

  add "<titre>" <low|medium|high> [--due AAAA-MM-JJ] [--urgent]
      Ajoute une tâche. --urgent crée une UrgentTask.
      Exemple : add "Réviser Dart" high --due 2026-08-01 --urgent

  list [--sort priority|deadline]
      Liste les tâches, triées par priorité (défaut) ou par date limite.

  done <id>
      Marque la tâche comme terminée.

  delete <id>
      Supprime la tâche.

  help
      Affiche cette aide.

  exit / quit
      (mode interactif uniquement) Quitte le programme.
''');
  }
}
