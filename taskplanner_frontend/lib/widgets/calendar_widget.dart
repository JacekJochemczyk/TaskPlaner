import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/task_item.dart';

class CalendarWidget extends StatefulWidget {
  final Function(DateTime) onDaySelected;
  final List<TaskItem> tasks;

  const CalendarWidget({
    super.key,
    required this.onDaySelected,
    required this.tasks,
  });

  @override
  State<CalendarWidget> createState() => _CalendarWidgetState();
}

class _CalendarWidgetState extends State<CalendarWidget> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay = DateTime.now();

  List<TaskItem> _getTasksForDay(DateTime day) {
  return widget.tasks.where((task) {
    return task.taskDate.year == day.year &&
        task.taskDate.month == day.month &&
        task.taskDate.day == day.day;
  }).toList();
}

bool _hasUnfinishedTasks(DateTime day) {
  final tasks = _getTasksForDay(day);
  return tasks.any((task) => !task.isDone);
}

bool _hasCompletedTasksOnly(DateTime day) {
  final tasks = _getTasksForDay(day);
  return tasks.isNotEmpty && tasks.every((task) => task.isDone);
}

  @override
  Widget build(BuildContext context) {
    return TableCalendar(
      locale: 'pl_PL',
      firstDay: DateTime.utc(2020, 1, 1),
      lastDay: DateTime.utc(2035, 12, 31),
      focusedDay: _focusedDay,

      // ukrywam przycisk (2 weeks)
      headerStyle: const HeaderStyle(
        formatButtonVisible: false,
      ),

      calendarBuilders: CalendarBuilders(
        markerBuilder: (context, day, events) {
          if (_hasUnfinishedTasks(day)) {
            return Positioned(
              bottom: 6,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
            );
          }

          if (_hasCompletedTasksOnly(day)) {
            return Positioned(
              bottom: 6,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
            );
          }

          return null;
        },
      ),
      
      selectedDayPredicate: (day) {
        return isSameDay(_selectedDay, day);
      },
      onDaySelected: (selectedDay, focusedDay) {
        setState(() {
          _selectedDay = selectedDay;
          _focusedDay = focusedDay;
        });

        widget.onDaySelected(selectedDay);
      },
      calendarFormat: CalendarFormat.month,
    );
  }
}