class TaskItem {
  final int? id;
  final String title;
  final String? description;
  final DateTime taskDate;
  bool isDone;

  TaskItem({
    this.id,
    required this.title,
    this.description,
    required this.taskDate,
    this.isDone = false,
  });
}