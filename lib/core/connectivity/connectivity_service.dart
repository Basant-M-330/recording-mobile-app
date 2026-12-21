import 'package:connectivity_plus/connectivity_plus.dart';

/// A hint that it might be worth trying the network, nothing more.
///
/// connectivity_plus only reports whether the device has an active network
/// interface (Wi-Fi/cellular), not whether the backend is actually
/// reachable — a phone can be "connected" to Wi-Fi with no internet behind
/// it. Callers must still treat the real HTTP call's own success/failure as
/// the ground truth; this is only used to decide when it's worth retrying.
class ConnectivityService {
  ConnectivityService({Connectivity? connectivity}) : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  Stream<bool> get onMaybeOnline {
    return _connectivity.onConnectivityChanged.map(_hasAnyInterface);
  }

  Future<bool> get isMaybeOnline async {
    return _hasAnyInterface(await _connectivity.checkConnectivity());
  }

  bool _hasAnyInterface(List<ConnectivityResult> results) {
    return results.any((r) => r != ConnectivityResult.none);
  }
}
