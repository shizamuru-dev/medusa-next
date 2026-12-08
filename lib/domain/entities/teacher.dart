import 'package:equatable/equatable.dart';

class Teacher extends Equatable {
  final int id;
  final String name;
  final String? rank;
  final String? department;
  final String? faculty;

  const Teacher({
    required this.id,
    required this.name,
    this.rank,
    this.department,
    this.faculty,
  });

  @override
  List<Object?> get props => [id, name, rank, department, faculty];
}
