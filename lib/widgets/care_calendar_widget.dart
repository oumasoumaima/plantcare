import 'dart:io';
import 'package:flutter/material.dart';
import '../models/plant_reminder.dart';

class CareCalendarWidget extends StatelessWidget {
  final List<PlantReminder> reminders;
  final void Function(String id, bool completed) onToggle;
  final void Function(String id)? onDelete;

  const CareCalendarWidget({
    super.key,
    required this.reminders,
    required this.onToggle,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = reminders.where((r) => _isSameDay(r.dueDate, now)).toList();
    final tomorrow = reminders
        .where((r) => _isSameDay(r.dueDate, now.add(const Duration(days: 1))))
        .toList();
    final upcoming = reminders
        .where((r) => r.dueDate.isAfter(now.add(const Duration(days: 1))))
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (today.isNotEmpty) _section(context, 'Aujourd\'hui', today),
        if (tomorrow.isNotEmpty) _section(context, 'Demain', tomorrow),
        if (upcoming.isNotEmpty) _section(context, 'Prochainement', upcoming),
        if (today.isEmpty && tomorrow.isEmpty && upcoming.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Aucun rappel pour le moment'),
            ),
          ),
      ],
    );
  }

  Widget _section(BuildContext context, String title, List<PlantReminder> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...items.map(
          (r) => _ReminderCard(
            reminder: r,
            onToggle: onToggle,
            onDelete: onDelete,
          ),
        ),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _ReminderCard extends StatelessWidget {
  final PlantReminder reminder;
  final void Function(String id, bool completed) onToggle;
  final void Function(String id)? onDelete;

  const _ReminderCard({
    required this.reminder,
    required this.onToggle,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final time =
        '${reminder.dueDate.hour.toString().padLeft(2, '0')}:${reminder.dueDate.minute.toString().padLeft(2, '0')}';
    final isDone = reminder.isCompleted;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: isDone ? Colors.grey.shade100 : Colors.white,
      child: ListTile(
        leading: _buildAvatar(),
        title: Text(
          _titleFor(reminder),
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: isDone ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(time),
        trailing: Checkbox(
          value: isDone,
          onChanged: (v) => onToggle(reminder.id, v ?? false),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        onLongPress: onDelete != null ? () => onDelete!(reminder.id) : null,
      ),
    );
  }

  Widget _buildAvatar() {
    if (reminder.imagePath != null && reminder.imagePath!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          File(reminder.imagePath!),
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback(),
        ),
      );
    }
    return _fallback();
  }

  Widget _fallback() {
    IconData icon;
    switch (reminder.typeOfCare) {
      case CareType.water:
        icon = Icons.water_drop;
        break;
      case CareType.fertilize:
        icon = Icons.eco;
        break;
      case CareType.repot:
        icon = Icons.local_florist;
        break;
      case CareType.custom:
      default:
        icon = Icons.calendar_today;
    }
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: Colors.green),
    );
  }

  String _titleFor(PlantReminder r) {
    switch (r.typeOfCare) {
      case CareType.water:
        return 'Arroser ${r.plantName}';
      case CareType.fertilize:
        return 'Fertiliser ${r.plantName}';
      case CareType.repot:
        return 'Rempoter ${r.plantName}';
      case CareType.custom:
      default:
        return 'Soin ${r.plantName}';
    }
  }
}