import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../../../domain/repositories/auditorium_repository.dart';
import 'auditorium_event.dart';
import 'auditorium_state.dart';

class AuditoriumBloc extends Bloc<AuditoriumEvent, AuditoriumState> {
  final AuditoriumRepository auditoriumRepository;

  AuditoriumBloc(this.auditoriumRepository) : super(const AuditoriumInitial()) {
    on<FetchAuditoriumsEvent>(_onFetchAuditoriums);
  }

  Future<void> _onFetchAuditoriums(
    FetchAuditoriumsEvent event,
    Emitter<AuditoriumState> emit,
  ) async {
    emit(const AuditoriumLoading());
    try {
      final auditoriums = await auditoriumRepository.getAuditoriums();
      emit(AuditoriumLoaded(auditoriums));
    } catch (e) {
      emit(AuditoriumError(_mapExceptionToFailure(e)));
    }
  }

  Failure _mapExceptionToFailure(dynamic e) {
    if (e is Failure) {
      return e;
    }
    return UnknownFailure(e.toString());
  }
}
