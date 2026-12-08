import 'package:equatable/equatable.dart';

abstract class AuditoriumEvent extends Equatable {
  const AuditoriumEvent();

  @override
  List<Object?> get props => [];
}

class FetchAuditoriumsEvent extends AuditoriumEvent {
  const FetchAuditoriumsEvent();
}
