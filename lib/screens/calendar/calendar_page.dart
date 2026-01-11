import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import '../../utils/constants.dart';
import '../../services/care_schedule_service.dart';
import '../../models/plant_reminder.dart';
import '../../models/plant_model.dart';
import '../../services/statistics_service.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  final CareScheduleService _careScheduleService = CareScheduleService();
  List<PlantReminder> _reminders = [];
  List<PlantModel> _availablePlants = [];

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadReminders();
    _loadAvailablePlants();
  }

  Future<void> _loadAvailablePlants() async {
    final userPlants = await StatisticsService().getPlantList();
    if (mounted) {
      setState(() {
        _availablePlants = PlantDatabase.getCombinedPlants(userPlants);
      });
    }
  }

  Future<void> _loadReminders() async {
    final allReminders = await _careScheduleService.getUpcoming();
    setState(() {
      _reminders = allReminders;
    });
  }

  List<PlantReminder> _getEventsForDay(DateTime day) {
    return _reminders.where((reminder) {
      return isSameDay(reminder.dueDate, day);
    }).toList();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F2), // Beige background
      appBar: AppBar(
        title: const Text('Calendrier', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz, color: AppColors.textDark),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          TableCalendar<PlantReminder>(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) {
              return isSameDay(_selectedDay, day);
            },
            onDaySelected: (selectedDay, focusedDay) {
              if (!isSameDay(_selectedDay, selectedDay)) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              }
            },
            eventLoader: _getEventsForDay,
            calendarStyle: CalendarStyle(
              // Simple clean style
              defaultTextStyle: const TextStyle(color: AppColors.textDark),
              weekendTextStyle: const TextStyle(color: AppColors.primary),
              selectedDecoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              todayTextStyle: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
              markerDecoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              markersMaxCount: 1, // Simple dot for events
            ),
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
              leftChevronIcon: Icon(Icons.chevron_left, color: AppColors.textDark),
              rightChevronIcon: Icon(Icons.chevron_right, color: AppColors.textDark),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(
                    _selectedDay != null 
                      ? DateFormat('EEEE, d MMM', 'fr_FR').format(_selectedDay!) 
                      : 'Aujourd\'hui',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _buildTaskList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'calendar_add_task_fab',
        onPressed: _showAddTaskDialog,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildTaskList() {
    final events = _getEventsForDay(_selectedDay!);

    if (events.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_available, size: 60, color: Colors.grey.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              'Aucune tâche pour ce jour',
              style: TextStyle(color: Colors.grey.withOpacity(0.8), fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: events.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final task = events[index];
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF1F0E8), // Beige light for cards
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Plant Image (Circle)
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  image: task.imagePath != null
                      ? DecorationImage(
                          image: FileImage(File(task.imagePath!)), 
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: task.imagePath == null
                    ? const Icon(Icons.local_florist, color: AppColors.primary)
                    : null,
              ),
              const SizedBox(width: 16),
              
              // Plant Info
              Expanded(
                child: InkWell(
                  onTap: () => _showNotificationInfo(task),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.plantName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.primary),
                            ),
                            child: Text(
                              task.typeOfCare.name, 
                              style: const TextStyle(
                                fontSize: 10, 
                                color: AppColors.textDark,
                                fontWeight: FontWeight.w500
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Time indicator
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: task.isCompleted ? Colors.green.withOpacity(0.2) : const Color(0xFFE8C5B0),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              task.isCompleted ? 'Fait' : 'À faire',
                              style: TextStyle(
                                fontSize: 10, 
                                color: task.isCompleted ? Colors.green : const Color(0xFF8D5A46),
                                fontWeight: FontWeight.w500
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Actions
              IconButton(
                icon: const Icon(Icons.info_outline, color: AppColors.primary),
                tooltip: 'Infos & Prochain rappel',
                onPressed: () => _showNotificationInfo(task),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                tooltip: 'Supprimer',
                onPressed: () => _deleteTask(task),
              ),
              InkWell(
                onTap: () async {
                  await _careScheduleService.toggleCompleted(task.id, !task.isCompleted);
                  _loadReminders();
                },
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: task.isCompleted ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: AppColors.primary,
                      width: 2,
                    ),
                  ),
                  child: task.isCompleted
                      ? const Icon(Icons.check, size: 20, color: Colors.white)
                      : null,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _deleteTask(PlantReminder task) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ?'),
        content: Text('Voulez-vous supprimer la tâche "${task.plantName}" ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Non')),
          TextButton(
            onPressed: () => Navigator.pop(context, true), 
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Oui')
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _careScheduleService.deleteReminder(task.id);
      _loadReminders();
    }
  }

  void _showNotificationInfo(PlantReminder task) async {
    // Récupérer la prochaine tâche
    final nextTask = await _careScheduleService.getNextReminder(task.plantId, task.typeOfCare, task.dueDate);
    
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               Row(
                 children: [
                   const Icon(Icons.notifications, color: AppColors.primary, size: 28),
                   const SizedBox(width: 12),
                   Text(
                    '${task.plantName} - ${task.typeOfCare.name}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                   ),
                 ],
               ),
               const Divider(height: 32),
               
               // Status
               ListTile(
                 leading: Icon(
                   task.isCompleted ? Icons.check_circle : Icons.pending,
                   color: task.isCompleted ? Colors.green : Colors.orange,
                 ),
                 title: const Text('Statut actuel'),
                 subtitle: Text(
                   task.isCompleted 
                     ? 'Tâche effectuée le ${DateFormat('dd/MM à HH:mm').format(DateTime.now())}' // Idéalement on stocke la date de complétion
                     : 'Non effectuée',
                 ),
               ),

               // Next task
               ListTile(
                 leading: const Icon(Icons.calendar_month, color: AppColors.secondary),
                 title: const Text('Prochain soin'),
                 subtitle: Text(
                   nextTask != null
                     ? DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(nextTask.dueDate)
                     : 'Aucun prochain soin planifié',
                 ),
               ),
            ],
          ),
        );
      },
    );
  }

  void _showAddTaskDialog() {
    final formKey = GlobalKey<FormState>();
    String plantName = '';
    CareType selectedType = CareType.water;
    
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter une tâche'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
               DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Plante',
                  prefixIcon: Icon(Icons.local_florist),
                ),
                items: _availablePlants.map((plant) {
                  return DropdownMenuItem(
                    value: plant.name,
                    child: Text(
                      plant.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  plantName = val ?? '';
                  // Pré-remplir les valeurs par défaut si possible
                  final plant = _availablePlants.firstWhere((p) => p.name == plantName);
                  // Ici on pourrait adapter le type de soin par défaut ou autre
                },
                validator: (value) => value == null || value.isEmpty ? 'Requis' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<CareType>(
                value: selectedType,
                decoration: const InputDecoration(
                  labelText: 'Type de soin',
                  prefixIcon: Icon(Icons.spa),
                ),
                items: CareType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.name.toUpperCase()),
                  );
                }).toList(),
                onChanged: (val) => selectedType = val!,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                // plantName est déjà mis à jour via onChanged
                
                // Utiliser la date sélectionnée (_selectedDay)
                // Si aucune date sélectionnée (ex: vue globale), on prend aujourd'hui
                final targetDate = _selectedDay ?? DateTime.now();
                
                // Créer un rappel manuel pour cette date précise
                final newReminder = PlantReminder(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  plantId: 'manual_${DateTime.now().millisecondsSinceEpoch}', // ID unique pour éviter fusion
                  plantName: plantName,
                  typeOfCare: selectedType,
                  dueDate: targetDate, // Utilise la date du calendrier
                  recurrence: const Duration(days: 7), // Défaut hebdo, pourrait être paramétrable
                  imagePath: null,
                );

                await _careScheduleService.addManualReminder(newReminder);
                
                if (mounted) {
                  Navigator.pop(context);
                  _loadReminders();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Tâche ajoutée pour ce jour !')),
                  );
                }
              }
            },
            child: const Text('Ajouter', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
