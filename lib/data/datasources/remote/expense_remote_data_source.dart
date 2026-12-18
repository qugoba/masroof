import 'dart:convert';

class NetworkException implements Exception {
  const NetworkException(this.message);

  final String message;

  @override
  String toString() => 'NetworkException: $message';
}

/// Server contract. In production this would be a small REST or serverless
/// API; the prototype uses [FakeExpenseRemoteDataSource].
abstract interface class ExpenseRemoteDataSource {
  Future<void> upsert(Map<String, Object?> json);

  Future<void> delete(String id);

  Future<List<Map<String, Object?>>> fetchAll();
}

/// Simulated cloud back end. Records are kept as JSON strings so that every
/// call goes through real serialisation, and a switch lets the demo turn the
/// "network" off to show offline-first behaviour.
class FakeExpenseRemoteDataSource implements ExpenseRemoteDataSource {
  FakeExpenseRemoteDataSource({
    this.latency = const Duration(milliseconds: 500),
    bool Function()? isOnline,
  }) : _isOnline = isOnline ?? (() => true);

  final Duration latency;
  final bool Function() _isOnline;
  final Map<String, String> _store = {};

  /// Number of records on the "server" (used by tests).
  int get storedCount => _store.length;

  /// Lets tests simulate a change made on another device.
  void seed(Map<String, Object?> json) =>
      _store[json['id']! as String] = jsonEncode(json);

  Future<void> _network() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (!_isOnline()) throw const NetworkException('No internet connection');
  }

  @override
  Future<void> upsert(Map<String, Object?> json) async {
    await _network();
    seed(json);
  }

  @override
  Future<void> delete(String id) async {
    await _network();
    _store.remove(id); // Idempotent: deleting twice is harmless.
  }

  @override
  Future<List<Map<String, Object?>>> fetchAll() async {
    await _network();
    return _store.values
        .map((s) => (jsonDecode(s) as Map).cast<String, Object?>())
        .toList();
  }
}
