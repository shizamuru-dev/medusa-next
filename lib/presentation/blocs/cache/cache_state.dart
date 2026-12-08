part of 'cache_bloc.dart';

class CacheState extends Equatable {
  final bool isNetworkConnected;
  final bool isCacheValid;
  final DateTime? lastCacheUpdate;

  const CacheState({
    this.isNetworkConnected = true,
    this.isCacheValid = false,
    this.lastCacheUpdate,
  });

  CacheState copyWith({
    bool? isNetworkConnected,
    bool? isCacheValid,
    DateTime? lastCacheUpdate,
  }) {
    return CacheState(
      isNetworkConnected: isNetworkConnected ?? this.isNetworkConnected,
      isCacheValid: isCacheValid ?? this.isCacheValid,
      lastCacheUpdate: lastCacheUpdate ?? this.lastCacheUpdate,
    );
  }

  @override
  List<Object?> get props => [
    isNetworkConnected,
    isCacheValid,
    lastCacheUpdate,
  ];
}
