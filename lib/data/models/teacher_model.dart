import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/teacher.dart';

part 'teacher_model.g.dart';

@JsonSerializable()
class TeacherModel {
  @JsonKey(name: 'id')
  final int id;

  @JsonKey(name: 'name')
  final String name;

  @JsonKey(name: 'rank')
  final String? rank;

  @JsonKey(name: 'department')
  final String? department;

  @JsonKey(name: 'faculty')
  final String? faculty;

  TeacherModel({
    required this.id,
    required this.name,
    this.rank,
    this.department,
    this.faculty,
  });

  factory TeacherModel.fromJson(Map<String, dynamic> json) =>
      _$TeacherModelFromJson(json);

  Map<String, dynamic> toJson() => _$TeacherModelToJson(this);

  Teacher toEntity() => Teacher(
    id: id,
    name: name,
    rank: rank,
    department: department,
    faculty: faculty,
  );
}
