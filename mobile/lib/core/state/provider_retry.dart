/// Politique de relance des providers en erreur, pour toute l'app.
///
/// Riverpod 3 relance par défaut un provider en erreur, avec un délai
/// croissant. L'app n'en veut pas : les relances réseau sont déjà le travail de
/// `RetryInterceptor` (Dio), et un `.future` en attente de relance bloquait
/// les parcours qui doivent échouer vite (connexion hors ligne, C21) — l'écran
/// affiche l'erreur, l'utilisateur relance.
Duration? noProviderRetry(int retryCount, Object error) => null;
