import 'package:flutter/material.dart';
import '../widgets/calendar_widget.dart';
import '../models/task_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _selectedDay = DateTime.now();
  final List<TaskItem> _guestTasks = [
    TaskItem(
      title: 'Oddać projekt',
      description: 'Wysłać końcową wersję aplikacji',
      taskDate: DateTime.now(),
    ),
    TaskItem(
      title: 'Zakupy',
      description: 'Kupić mleko i chleb',
      taskDate: DateTime.now().add(const Duration(days: 1)),
    ),
    TaskItem(
      title: 'Nauka Fluttera',
      description: 'Poćwiczyć layout i widgety',
      taskDate: DateTime.now(),
    ),
  ];

  void _onDaySelected(DateTime day) {
    setState(() {
      _selectedDay = day;
    });
  }

  void _showAddTaskDialog() {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Dodaj zadanie'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Tytuł zadania'),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Opis (opcjonalny)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Anuluj'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isEmpty) return;

                setState(() {
                  _guestTasks.add(
                    TaskItem(
                      title: titleController.text,
                      description: descriptionController.text.isEmpty
                          ? null
                          : descriptionController.text,
                      taskDate: _selectedDay,
                    ),
                  );
                });

                Navigator.pop(context);
              },
              child: const Text('Dodaj'),
            ),
          ],
        );
      },
    );
  }

  String get formattedSelectedDay {
    return '${_selectedDay.day}.${_selectedDay.month}.${_selectedDay.year}';
  }

  List<TaskItem> get selectedDayTasks {
    return _guestTasks.where((task) {
      return task.taskDate.year == _selectedDay.year &&
          task.taskDate.month == _selectedDay.month &&
          task.taskDate.day == _selectedDay.day;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskPlanner'),
        actions: [
          TextButton(onPressed: () {}, child: const Text('Logowanie')),
          TextButton(onPressed: () {}, child: const Text('Rejestracja')),
          const SizedBox(width: 8),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 700) {
            return SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: CalendarWidget(
                      onDaySelected: _onDaySelected,
                      tasks: _guestTasks,
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 250),
                    color: Colors.grey.shade200,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Zadania - $formattedSelectedDay',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: _showAddTaskDialog,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (selectedDayTasks.isEmpty)
                          const Text('Brak zadań na wybrany dzień.')
                        else
                          ...selectedDayTasks.map(
                            (task) => Card(
                              child: ListTile(
                                title: Text(task.title),
                                subtitle: task.description != null
                                    ? Text(task.description!)
                                    : null,
                                trailing: Icon(
                                  task.isDone
                                      ? Icons.check_circle
                                      : Icons.radio_button_unchecked,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          } else {
            return Row(
              children: [
                Expanded(
                  flex: 1,
                  child: Container(
                    color: Colors.grey.shade200,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Zadania - $formattedSelectedDay',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: _showAddTaskDialog,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (selectedDayTasks.isEmpty)
                          const Text('Brak zadań na wybrany dzień.')
                        else
                          Expanded(
                            child: ListView.builder(
                              itemCount: selectedDayTasks.length,
                              itemBuilder: (context, index) {
                                final task = selectedDayTasks[index];
                                return Card(
                                  child: ListTile(
                                    title: Text(task.title),
                                    subtitle: task.description != null
                                        ? Text(task.description!)
                                        : null,
                                    trailing: Icon(
                                      task.isDone
                                          ? Icons.check_circle
                                          : Icons.radio_button_unchecked,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: CalendarWidget(
                      onDaySelected: _onDaySelected,
                      tasks: _guestTasks,
                    ),
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }
}
