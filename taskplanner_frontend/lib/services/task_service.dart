import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task_item.dart';
import 'api_service.dart';

class TaskService {
  Future<List<TaskItem>> getUserTasks(int userId) async {
    final url = Uri.parse('${ApiService.baseUrl}/tasks/user/$userId');

    final response = await http.get(url);

    if (response.statusCode != 200) {
      return [];
    }

    final List data = jsonDecode(response.body);

    return data.map((task) {
      return TaskItem(
        id: task['id'],
        title: task['title'],
        description: task['description'],
        taskDate: DateTime.parse(task['taskDate']),
        isDone: task['isDone'],
      );
    }).toList();
  }

  Future<bool> createTask({
    required String title,
    String? description,
    required DateTime taskDate,
    required int userId,
  }) async {
    final url = Uri.parse('${ApiService.baseUrl}/tasks');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'title': title,
        'description': description,
        'taskDate': taskDate.toIso8601String(),
        'userId': userId,
      }),
    );

    return response.statusCode == 200;
  }

  Future<bool> updateTaskStatus({
    required int taskId,
    required bool isDone,
  }) async {
    final url = Uri.parse('${ApiService.baseUrl}/tasks/$taskId/status');

    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'isDone': isDone}),
    );

    return response.statusCode == 200;
  }

  Future<bool> deleteTask(int taskId) async {
    final url = Uri.parse('${ApiService.baseUrl}/tasks/$taskId');

    final response = await http.delete(url);

    return response.statusCode == 200;
  }
}
