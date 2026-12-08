import 'package:equatable/equatable.dart';

import '../../../core/error/failures.dart';
import '../../../domain/entities/auditorium.dart';

abstract class AuditoriumState extends Equatable {
  const AuditoriumState();

  @override
  List<Object?> get props => [];
}

class AuditoriumInitial extends AuditoriumState {
  const AuditoriumInitial();
}

class AuditoriumLoading extends AuditoriumState {
  const AuditoriumLoading();
}

class AuditoriumLoaded extends AuditoriumState {
  final List<Auditorium> auditoriums;

  const AuditoriumLoaded(this.auditoriums);

  @override
  List<Object?> get props => [auditoriums];
}

class AuditoriumError extends AuditoriumState {
  final Failure failure;

  const AuditoriumError(this.failure);

  @override
  List<Object?> get props => [failure];
}
