import 'package:shared_preferences/shared_preferences.dart';
import '../models/plant_reminder.dart';
import '../models/plant_model.dart';
import 'notification_service.dart';

class CareScheduleService {
  static const _storageKey = 'care_reminders';

  Future<List<PlantReminder>> _loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    return PlantReminder.decodeList(raw);
  }

  Future<void> _saveAll(List<PlantReminder> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, PlantReminder.encodeList(list));
  }

  // Génère des rappels par défaut pour une plante et évite les doublons plantId+type
  Future<void> generateDefaultReminders({
    required String plantId,
    required String plantName,
    String? imagePath,
  }) async {
    final now = DateTime.now();

    // Trouver les infos de la plante si possible
    final allPlants = PlantDatabase.getAllPlants();
    final plantModel = allPlants.firstWhere(
      (p) => p.name.toLowerCase() == plantName.toLowerCase() || p.id == plantId,
      orElse: () => PlantModel(
        id: 'default',
        name: plantName,
        scientificName: '',
        category: '',
        emoji: '🌱',
        waterNeeds: '',
        sunlight: '',
        temperature: '',
        commonDiseases: [],
        waterFrequencyDays: 7,
        fertilizeFrequencyDays: 30,
        repotFrequencyDays: 365,
      ),
    );

    final defaults = [
      _buildReminder(
        plantId: plantId,
        plantName: plantName,
        imagePath: imagePath,
        type: CareType.water,
        due: now.add(Duration(days: plantModel.waterFrequencyDays)),
        every: Duration(days: plantModel.waterFrequencyDays),
      ),
      if (plantModel.fertilizeFrequencyDays > 0)
        _buildReminder(
          plantId: plantId,
          plantName: plantName,
          imagePath: imagePath,
          type: CareType.fertilize,
          due: now.add(Duration(days: plantModel.fertilizeFrequencyDays)),
          every: Duration(days: plantModel.fertilizeFrequencyDays),
        ),
      if (plantModel.repotFrequencyDays > 0)
        _buildReminder(
          plantId: plantId,
          plantName: plantName,
          imagePath: imagePath,
          type: CareType.repot,
          due: now.add(Duration(days: plantModel.repotFrequencyDays)),
          every: Duration(days: plantModel.repotFrequencyDays),
        ),
    ];

    final all = await _loadAll();

    bool hasNewReminders = false;
    for (final reminder in defaults) {
      final exists = all.any((r) =>
          r.plantId == reminder.plantId && r.typeOfCare == reminder.typeOfCare);
      if (!exists) {
        all.add(reminder);
        hasNewReminders = true;
      }
    }

    if (hasNewReminders) {
      await _saveAll(all);
      await scheduleLocalNotifications();
    }
  }

  PlantReminder _buildReminder({
    required String plantId,
    required String plantName,
    required CareType type,
    required DateTime due,
    required Duration every,
    String? imagePath,
  }) {
    return PlantReminder(
      id: DateTime.now().microsecondsSinceEpoch.toString() + type.name, // unique id
      plantId: plantId,
      plantName: plantName,
      imagePath: imagePath,
      typeOfCare: type,
      dueDate: due,
      recurrence: every,
    );
  }

  Future<List<PlantReminder>> getUpcoming() async {
    final all = await _loadAll();
    all.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return all;
  }

  Future<void> toggleCompleted(String id, bool completed) async {
    final all = await _loadAll();
    final idx = all.indexWhere((r) => r.id == id);
    if (idx == -1) return;

    final reminder = all[idx];
    PlantReminder updated = reminder.copyWith(isCompleted: completed);

    all[idx] = updated;

    // Si terminé et récurrence > 0, créer le prochain rappel s'il n'existe pas déjà
    if (completed && reminder.recurrence.inMilliseconds > 0) {
      final nextDueDate = reminder.dueDate.add(reminder.recurrence);
      
      // Vérifier si le prochain existe déjà pour éviter les doublons
      final nextExists = all.any((r) => 
        r.plantId == reminder.plantId && 
        r.typeOfCare == reminder.typeOfCare && 
        r.dueDate.isAtSameMomentAs(nextDueDate)
      );

      if (!nextExists) {
        final nextReminder = _buildReminder(
          plantId: reminder.plantId,
          plantName: reminder.plantName,
          type: reminder.typeOfCare,
          due: nextDueDate,
          every: reminder.recurrence,
          imagePath: reminder.imagePath,
        );
        all.add(nextReminder);
      }
    }

    await _saveAll(all);
    await scheduleLocalNotifications();
  }

  Future<void> addManualReminder(PlantReminder reminder) async {
    final all = await _loadAll();
    all.add(reminder);
    await _saveAll(all);
    await scheduleLocalNotifications();
  }

  Future<PlantReminder?> getNextReminder(String plantId, CareType type, DateTime currentUrl) async {
    final all = await _loadAll();
    // Filter for same plant and type, but future date
    final upcoming = all.where((r) => 
      r.plantId == plantId && 
      r.typeOfCare == type && 
      r.dueDate.isAfter(currentUrl)
    ).toList();
    
    if (upcoming.isEmpty) return null;
    
    upcoming.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return upcoming.first;
  }

  Future<void> deleteReminder(String id) async {
    final all = await _loadAll();
    all.removeWhere((r) => r.id == id);
    await _saveAll(all);
    await scheduleLocalNotifications();
  }

  Future<void> deleteAllReminders() async {
    await _saveAll([]);
    await scheduleLocalNotifications();
  }

  Future<void> scheduleLocalNotifications() async {
    final notificationService = NotificationService();
    await notificationService.cancelAllNotifications();

    final all = await getUpcoming();
    final now = DateTime.now();

    int notifId = 0;
    for (final reminder in all) {
      if (!reminder.isCompleted && reminder.dueDate.isAfter(now)) {
        // Planifier seulement les 64 premières notifications (limite iOS/Android)
        if (notifId > 60) break; 
        
        await notificationService.scheduleNotification(
          id: notifId++,
          title: 'Soins: ${reminder.plantName}',
          body: 'C\'est l\'heure de : ${_getCareLabel(reminder.typeOfCare)}',
          scheduledDate: reminder.dueDate,
        );
      }
    }
  }

  String _getCareLabel(CareType type) {
    switch (type) {
      case CareType.water:
        return 'Arroser 💧';
      case CareType.fertilize:
        return 'Fertiliser 🧪';
      case CareType.repot:
        return 'Rempoter 🪴';
      case CareType.custom:
        return 'Soin personnalisé ✨';
    }
  }
}