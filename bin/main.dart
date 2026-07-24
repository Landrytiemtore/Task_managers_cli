import 'dart:io';

import 'package:task_manager_cli/cli/cli_runner.dart';
import 'package:task_manager_cli/repository/task_repository.dart';
import 'package:task_manager_cli/services/task_service.dart';

void main(List<String> arguments) {
  // Le fichier JSON est stocké à côté de l'exécutable, dans le dossier courant.
  final storagePath = '${Directory.current.path}/tasks.json';

  final repository = TaskRepository(storagePath);
  final service = TaskService(repository);
  final cli = CliRunner(service);

  if (arguments.isEmpty) {
    cli.runInteractive();
  } else {
    cli.run(arguments);
  }
}
