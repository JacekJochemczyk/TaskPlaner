import 'package:flutter/material.dart';
import '../widgets/calendar_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _selectedDay = DateTime.now();

  void _onDaySelected(DateTime day) {
    setState(() {
      _selectedDay = day;
    });
  }

  String get formattedSelectedDay {
    return '${_selectedDay.day}.${_selectedDay.month}.${_selectedDay.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskPlanner'),
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text('Logowanie'),
          ),
          TextButton(
            onPressed: () {},
            child: const Text('Rejestracja'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 700) {
            return Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: CalendarWidget(
                      onDaySelected: _onDaySelected,
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    color: Colors.grey.shade200,
                    child: Center(
                      child: Text(
                        'Zadania dla dnia:\n$formattedSelectedDay',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                ),
              ],
            );
          } else {
            return Row(
              children: [
                Expanded(
                  flex: 1,
                  child: Container(
                    color: Colors.grey.shade200,
                    child: Center(
                      child: Text(
                        'Lista zadań\n$formattedSelectedDay',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CalendarWidget(
                      onDaySelected: _onDaySelected,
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