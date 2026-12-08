import 'package:connectivity_plus/connectivity_plus.dart';

abstract class NetworkService {
  Future<bool> isConnected();
  Stream<bool> get connectionStream;
}

class NetworkServiceImpl implements NetworkService {
  final Connectivity _connectivity;

  NetworkServiceImpl(this._connectivity);

  @override
  Future<bool> isConnected() async {
    try {
      final result = await _connectivity.checkConnectivity();
      return result.any(
        (connectivity) => connectivity != ConnectivityResult.none,
      );
    } catch (e) {
      return false;
    }
  }

  @override
  Stream<bool> get connectionStream {
    return _connectivity.onConnectivityChanged.map((result) {
      return result.any(
        (connectivity) => connectivity != ConnectivityResult.none,
      );
    }).distinct();
  }
}
