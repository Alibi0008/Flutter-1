/// Structured error presentation derived exhaustively from [ApiException].
class ApiErrorPresentation {
  const ApiErrorPresentation({
    required this.title,
    required this.message,
    this.isOffline = false,
    this.requiresLogin = false,
    this.isGone = false,
  });

  final String title;
  final String message;
  final bool isOffline;
  final bool requiresLogin;
  final bool isGone;
}
