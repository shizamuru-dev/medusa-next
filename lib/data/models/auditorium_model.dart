import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/auditorium.dart';

part 'auditorium_model.g.dart';

@JsonSerializable()
class AuditoriumModel {
  @JsonKey(name: 'id')
  final String id;

  @JsonKey(name: 'name')
  final String name;

  AuditoriumModel({required this.id, required this.name});

  factory AuditoriumModel.fromJson(Map<String, dynamic> json) =>
      _$AuditoriumModelFromJson(json);

  Map<String, dynamic> toJson() => _$AuditoriumModelToJson(this);

  Auditorium toEntity() => Auditorium(id: id, name: name);
}
