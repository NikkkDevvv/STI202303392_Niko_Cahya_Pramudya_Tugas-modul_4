import 'package:json_annotation/json_annotation.dart';
part 'task_api_model.g.dart';

@JsonSerializable()
class TaskDto {
  final int? id;
  final String title;
  final String? description;
  final bool isCompleted;

  TaskDto({
    this.id,
    required this.title,
    this.description,
    this.isCompleted = false,
  });

  // Factory method untuk decode JSON
  factory TaskDto.fromJson(Map<String, dynamic> json) =>
      _$TaskDtoFromJson(json);

  // Method untuk encode ke JSON
  Map<String, dynamic> toJson() => _$TaskDtoToJson(this);
}