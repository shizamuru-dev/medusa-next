import 'package:equatable/equatable.dart';

class Auditorium extends Equatable {
  final String id;
  final String name;

  const Auditorium({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}
