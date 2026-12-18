import 'package:connectivity_plus/connectivity_plus.dart';

/// Abstraction over network reachability for foreground connectivity-triggered sync.
abstract interface class ConnectivityMonitor {
  Future<bool> checkIsOnline();

  Stream<bool> watchIsOnline();
}

/// Production implementation powered by `connectivity_plus`.
class ConnectivityPlusMonitor implements ConnectivityMonitor {
  ConnectivityPlusMonitor([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> checkIsOnline() async {
    final results = await _connectivity.checkConnectivity();
    return _hasConnection(results);
  }

  @override
  Stream<bool> watchIsOnline() {
    return _connectivity.onConnectivityChanged.map(_hasConnection).distinct();
  }

  static bool _hasConnection(List<ConnectivityResult> results) {
    return results.any((r) => r != ConnectivityResult.none);
  }
}

/// Deterministic connectivity monitor for headless tests.
class StaticConnectivityMonitor implements ConnectivityMonitor {
  const StaticConnectivityMonitor({this.isOnline = true});

  final bool isOnline;

  @override
  Future<bool> checkIsOnline() async => isOnline;

  @override
  Stream<bool> watchIsOnline() => Stream<bool>.value(isOnline);
}
