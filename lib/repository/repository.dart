/// Interface générique pour un dépôt de données.
///
/// `Repository<T>` est un **générique** : on peut l'implémenter pour
/// n'importe quel type (`Repository<Task>`, mais aussi potentiellement
/// `Repository<User>`, etc.) sans dupliquer le contrat.
///
/// C'est une classe abstraite sans implémentation : c'est donc aussi
/// utilisée ici comme **interface** (Dart n'a pas de mot-clé `interface`,
/// toute classe peut être `implements`-ée).
abstract class Repository<T> {
  List<T> getAll();
  void add(T item);
  void deleteById(String id);
  T? findById(String id);
  void update(T item);
}
