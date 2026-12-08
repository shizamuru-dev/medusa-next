import 'package:equatable/equatable.dart';

class Schedule extends Equatable {
  final Map<String, dynamic> schedule;

  const Schedule({required this.schedule});

  @override
  List<Object?> get props => [schedule];
}
