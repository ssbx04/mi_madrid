/// Source de l'heure courante, remplaçable dans les tests.
///
/// Sans ce point d'entrée, toute capture contenant un compte à rebours
/// diffère d'une exécution à l'autre et le test échoue en permanence.
class Clock {
  Clock._();

  static DateTime Function() _source = DateTime.now;

  static DateTime now() => _source();

  /// Fige l'heure. Rendre `null` restaure l'horloge réelle.
  static void freeze(DateTime? instant) {
    _source = instant == null ? DateTime.now : () => instant;
  }
}
