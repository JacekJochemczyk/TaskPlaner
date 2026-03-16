import 'package:flutter/material.dart';
import '../widgets/calendar_widget.dart';
import '../models/task_item.dart';
import '../services/auth_service.dart';
import '../services/task_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _selectedDay = DateTime.now();
  final List<TaskItem> _guestTasks = [
    TaskItem(
      title: 'Aby przetestować aplikację:',
      description:
          'Zaloguj się na konto testowe: Login: test@123, hasło: Test123!!',
      taskDate: DateTime.now(),
    ),
    TaskItem(
      title: 'Aplikacje można też przetestować',
      description: 'bez logowania, wtedy zadania nie zostaną zapisane',
      taskDate: DateTime.now().add(const Duration(days: 1)),
    ),
    TaskItem(
      title: 'Lub załóż nowe konto',
      description: 'Klikając przycisk u góry po prawej: Rejestracja',
      taskDate: DateTime.now(),
    ),
  ];

  final List<TaskItem> _userTasks = [];

  final AuthService _authService = AuthService();

  final TaskService _taskService = TaskService();

  void _onDaySelected(DateTime day) {
    setState(() {
      _selectedDay = day;
    });
  }

  bool _isLoggedIn = false;
  String? _loggedInUserEmail;
  int? _loggedInUserId;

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
              onPressed: () async {
                if (titleController.text.isEmpty) return;

                final description = descriptionController.text.isEmpty
                    ? null
                    : descriptionController.text;

                if (_isLoggedIn && _loggedInUserId != null) {
                  final success = await _taskService.createTask(
                    title: titleController.text,
                    description: description,
                    taskDate: _selectedDay,
                    userId: _loggedInUserId!,
                  );

                  if (!mounted) return;

                  if (success) {
                    await _loadUserTasks();
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Nie udało się zapisać zadania do bazy.'),
                      ),
                    );
                  }
                } else {
                  setState(() {
                    _guestTasks.add(
                      TaskItem(
                        title: titleController.text,
                        description: description,
                        taskDate: _selectedDay,
                      ),
                    );
                  });

                  Navigator.pop(context);
                }
              },
              child: const Text('Dodaj'),
            ),
          ],
        );
      },
    );
  }

  void _showLoginDialog() {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Logowanie'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Hasło'),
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
              onPressed: () async {
                try {
                  final email = emailController.text.trim();

                  final userData = await _authService.login(
                    email,
                    passwordController.text,
                  );

                  if (!mounted) return;

                  Navigator.pop(context);

                  if (userData != null) {
                    setState(() {
                      _isLoggedIn = true;
                      _loggedInUserEmail = userData['email'];
                      _loggedInUserId = userData['id'];
                    });

                    await _loadUserTasks();
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        userData != null
                            ? 'Logowanie udane'
                            : 'Nieprawidłowy email lub hasło',
                      ),
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;

                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Błąd połączenia z bazą danych.'),
                    ),
                  );
                }
              },

              child: const Text('Zaloguj'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _loadUserTasks() async {
    if (_loggedInUserId == null) return;

    final tasks = await _taskService.getUserTasks(_loggedInUserId!);

    setState(() {
      _userTasks
        ..clear()
        ..addAll(tasks);
    });
  }

  void _showRegisterDialog() {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Rejestracja'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Hasło'),
              ),
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Powtórz hasło'),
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
              onPressed: () async {
                final email = emailController.text.trim();
                final password = passwordController.text;
                final confirmPassword = confirmPasswordController.text;

                if (!email.contains('@')) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Podaj poprawny adres email.'),
                    ),
                  );
                  return;
                }

                final hasMinLength = password.length >= 8;
                final hasUpperCase = password.contains(RegExp(r'[A-Z]'));
                final hasDigit = password.contains(RegExp(r'[0-9]'));
                final hasSpecialChar = password.contains(
                  RegExp(r'[!@#$%^&*(),.?":{}|<>_\-\\/\[\]=+~`]'),
                );

                if (!hasMinLength ||
                    !hasUpperCase ||
                    !hasDigit ||
                    !hasSpecialChar) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Hasło musi mieć minimum 8 znaków, wielką literę, cyfrę i znak specjalny.',
                      ),
                    ),
                  );
                  return;
                }

                if (password != confirmPassword) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Hasła nie są takie same.')),
                  );
                  return;
                }

                try {
                  final errorMessage = await _authService.register(
                    email,
                    password,
                  );

                  if (!mounted) return;

                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(errorMessage ?? 'Rejestracja udana'),
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;

                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Błąd połączenia z backendem'),
                    ),
                  );
                }
              },
              child: const Text('Zarejestruj'),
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
    return currentTasks.where((task) {
      return task.taskDate.year == _selectedDay.year &&
          task.taskDate.month == _selectedDay.month &&
          task.taskDate.day == _selectedDay.day;
    }).toList();
  }

  List<TaskItem> get currentTasks {
    return _isLoggedIn ? _userTasks : _guestTasks;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskPlanner'),
        actions: [
          if (!_isLoggedIn) ...[
            TextButton(
              onPressed: _showLoginDialog,
              child: const Text('Logowanie'),
            ),
            TextButton(
              onPressed: _showRegisterDialog,
              child: const Text('Rejestracja'),
            ),
          ] else ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Center(
                child: Text(
                  _loggedInUserEmail ?? '',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _isLoggedIn = false;
                  _loggedInUserEmail = null;
                });
              },
              child: const Text('Wyloguj'),
            ),
          ],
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
                      tasks: currentTasks,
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
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        task.isDone
                                            ? Icons.check_circle
                                            : Icons.radio_button_unchecked,
                                        color: task.isDone
                                            ? Colors.blue
                                            : Colors.grey,
                                      ),
                                      onPressed: () async {
                                        if (_isLoggedIn && task.id != null) {
                                          final success = await _taskService
                                              .updateTaskStatus(
                                                taskId: task.id!,
                                                isDone: !task.isDone,
                                              );

                                          if (success) {
                                            await _loadUserTasks();
                                          } else {
                                            if (!mounted) return;
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Nie udało się zaktualizować statusu zadania.',
                                                ),
                                              ),
                                            );
                                          }
                                        } else {
                                          setState(() {
                                            task.isDone = !task.isDone;
                                          });
                                        }
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () async {
                                        if (_isLoggedIn && task.id != null) {
                                          final success = await _taskService
                                              .deleteTask(task.id!);

                                          if (success) {
                                            await _loadUserTasks();
                                          } else {
                                            if (!mounted) return;
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Nie udało się usunąć zadania.',
                                                ),
                                              ),
                                            );
                                          }
                                        } else {
                                          setState(() {
                                            _guestTasks.remove(task);
                                          });
                                        }
                                      },
                                    ),
                                  ],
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
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: Icon(
                                            task.isDone
                                                ? Icons.check_circle
                                                : Icons.radio_button_unchecked,
                                            color: task.isDone
                                                ? Colors.blue
                                                : Colors.grey,
                                          ),
                                          onPressed: () async {
                                            if (_isLoggedIn &&
                                                task.id != null) {
                                              final success = await _taskService
                                                  .updateTaskStatus(
                                                    taskId: task.id!,
                                                    isDone: !task.isDone,
                                                  );

                                              if (success) {
                                                await _loadUserTasks();
                                              } else {
                                                if (!mounted) return;
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'Nie udało się zaktualizować statusu zadania.',
                                                    ),
                                                  ),
                                                );
                                              }
                                            } else {
                                              setState(() {
                                                task.isDone = !task.isDone;
                                              });
                                            }
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          onPressed: () async {
                                            if (_isLoggedIn &&
                                                task.id != null) {
                                              final success = await _taskService
                                                  .deleteTask(task.id!);

                                              if (success) {
                                                await _loadUserTasks();
                                              } else {
                                                if (!mounted) return;
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'Nie udało się usunąć zadania.',
                                                    ),
                                                  ),
                                                );
                                              }
                                            } else {
                                              setState(() {
                                                _guestTasks.remove(task);
                                              });
                                            }
                                          },
                                        ),
                                      ],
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
                      tasks: currentTasks,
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
