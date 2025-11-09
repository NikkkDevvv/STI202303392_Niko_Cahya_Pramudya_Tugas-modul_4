import 'package:floor/floor.dart';

@Entity(tableName: 'Task')
class Task {
  @PrimaryKey(autoGenerate: true)
  final int? id;

  final String title;
  final String? description;
  final bool isCompleted;

  Task({
    this.id,
    required this.title,
    this.description,
    this.isCompleted = false,
  });
}