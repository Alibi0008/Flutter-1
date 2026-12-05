/// Immutable cached JSON payload paired with its write timestamp.
class CachedPayload {
  const CachedPayload({required this.data, required this.savedAt});

  final dynamic data;
  final DateTime savedAt;
}
