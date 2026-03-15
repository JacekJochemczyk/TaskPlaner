class TaskItem {
  final String title;
  final String? description;
  final DateTime taskDate;
  bool isDone;

  TaskItem({
    required this.title,
    this.description,
    required this.taskDate,
    this.isDone = false,
  });
}