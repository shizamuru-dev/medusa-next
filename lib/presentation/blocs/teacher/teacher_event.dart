import 'package:equatable/equatable.dart';

abstract class TeacherEvent extends Equatable {
  const TeacherEvent();

  @override
  List<Object?> get props => [];
}

class SearchTeachersEvent extends TeacherEvent {
  final String query;

  const SearchTeachersEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class GetTeacherIdEvent extends TeacherEvent {
  final String name;

  const GetTeacherIdEvent(this.name);

  @override
  List<Object?> get props => [name];
}
