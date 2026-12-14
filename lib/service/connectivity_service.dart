import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  bool _isOnline(List<ConnectivityResult> results) {
    return results.any((r) => r != ConnectivityResult.none);
  }

  Future<bool> checkOnline() async {
    final results = await _connectivity.checkConnectivity();
    return _isOnline(results);
  }

  Stream<bool> get onlineChanges {
    return _connectivity.onConnectivityChanged.map(_isOnline).distinct();
  }
}