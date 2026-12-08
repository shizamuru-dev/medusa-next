import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../data/datasources/local/cache_service.dart';
import '../../../data/services/network_service.dart';

part 'cache_event.dart';
part 'cache_state.dart';

class CacheBloc extends Bloc<CacheEvent, CacheState> {
  final LocalCacheDataSource _cacheDataSource;
  final NetworkService _networkService;

  CacheBloc(this._cacheDataSource, this._networkService)
    : super(const CacheState()) {
    on<CheckCacheExpiry>(_onCheckCacheExpiry);
    on<ClearScheduleCache>(_onClearScheduleCache);
    on<ListenToNetworkStatus>(_onListenToNetworkStatus);
  }

  Future<void> _onCheckCacheExpiry(
    CheckCacheExpiry event,
    Emitter<CacheState> emit,
  ) async {
    try {
      final isCacheValid = await _cacheDataSource.isScheduleCacheValid(
        event.cacheKey,
        event.ttl,
      );

      emit(
        state.copyWith(
          isCacheValid: isCacheValid,
          lastCacheUpdate: isCacheValid
              ? DateTime.now()
              : state.lastCacheUpdate,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isCacheValid: false));
    }
  }

  Future<void> _onClearScheduleCache(
    ClearScheduleCache event,
    Emitter<CacheState> emit,
  ) async {
    try {
      if (event.cacheKey != null) {
        await _cacheDataSource.clearScheduleCache(event.cacheKey!);
      } else {
        await _cacheDataSource.clearAllCache();
      }

      emit(state.copyWith(isCacheValid: false));
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _onListenToNetworkStatus(
    ListenToNetworkStatus event,
    Emitter<CacheState> emit,
  ) async {
    try {
      final isConnected = await _networkService.isConnected();
      emit(state.copyWith(isNetworkConnected: isConnected));

      // Listen to connection changes
      await emit.forEach(
        _networkService.connectionStream,
        onData: (isConnected) {
          return state.copyWith(isNetworkConnected: isConnected);
        },
      );
    } catch (e) {
      // Default to assuming connected
      emit(state.copyWith(isNetworkConnected: true));
    }
  }
}
