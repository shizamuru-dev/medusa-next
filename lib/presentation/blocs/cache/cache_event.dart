part of 'cache_bloc.dart';

abstract class CacheEvent extends Equatable {
  const CacheEvent();

  @override
  List<Object?> get props => [];
}

class CheckCacheExpiry extends CacheEvent {
  final String cacheKey;
  final Duration ttl;

  const CheckCacheExpiry({required this.cacheKey, required this.ttl});

  @override
  List<Object?> get props => [cacheKey, ttl];
}

class ClearScheduleCache extends CacheEvent {
  final String? cacheKey;

  const ClearScheduleCache({this.cacheKey});

  @override
  List<Object?> get props => [cacheKey];
}

class ListenToNetworkStatus extends CacheEvent {
  const ListenToNetworkStatus();
}
