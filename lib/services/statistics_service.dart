import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StatisticsService {
  static const String _keyScanCount = 'scan_count';
  static const String _keyDiagnosticCount = 'diagnostic_count';
  static const String _keyPlantList = 'plant_list';
  static const String _keyScanHistory = 'scan_history';

  // Incrémenter le nombre de scans
  Future<void> incrementScanCount() async {
    final prefs = await SharedPreferences.getInstance();
    final currentCount = prefs.getInt(_keyScanCount) ?? 0;
    await prefs.setInt(_keyScanCount, currentCount + 1);
  }

  // Obtenir le nombre de scans
  Future<int> getScanCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyScanCount) ?? 0;
  }

  // Incrémenter le nombre de diagnostics (quand une maladie est détectée)
  Future<void> incrementDiagnosticCount() async {
    final prefs = await SharedPreferences.getInstance();
    final currentCount = prefs.getInt(_keyDiagnosticCount) ?? 0;
    await prefs.setInt(_keyDiagnosticCount, currentCount + 1);
  }

  // Obtenir le nombre de diagnostics
  Future<int> getDiagnosticCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyDiagnosticCount) ?? 0;
  }

  // Ajouter une plante à la liste (si elle n'existe pas déjà)
  Future<void> addPlant(String plantName) async {
    final prefs = await SharedPreferences.getInstance();
    final plantListJson = prefs.getString(_keyPlantList);
    List<String> plantList = [];

    if (plantListJson != null) {
      plantList = List<String>.from(json.decode(plantListJson));
    }

    // Ajouter seulement si la plante n'existe pas déjà
    if (!plantList.contains(plantName)) {
      plantList.add(plantName);
      await prefs.setString(_keyPlantList, json.encode(plantList));
    }
  }

  // Obtenir le nombre de plantes uniques
  Future<int> getPlantCount() async {
    final prefs = await SharedPreferences.getInstance();
    final plantListJson = prefs.getString(_keyPlantList);
    
    if (plantListJson == null) return 0;
    
    final plantList = List<String>.from(json.decode(plantListJson));
    return plantList.length;
  }

  // Sauvegarder un scan dans l'historique
  Future<void> saveScan({
    required String plantName,
    required String diseaseName,
    required bool isHealthy,
    required String imagePath,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString(_keyScanHistory);
    List<Map<String, dynamic>> history = [];

    if (historyJson != null) {
      history = List<Map<String, dynamic>>.from(
        json.decode(historyJson).map((item) => Map<String, dynamic>.from(item)),
      );
    }

    history.add({
      'plantName': plantName,
      'diseaseName': diseaseName,
      'isHealthy': isHealthy,
      'imagePath': imagePath,
      'timestamp': DateTime.now().toIso8601String(),
    });

    await prefs.setString(_keyScanHistory, json.encode(history));
  }

  // Obtenir l'historique des scans
  Future<List<Map<String, dynamic>>> getScanHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString(_keyScanHistory);
    
    if (historyJson == null) return [];
    
    return List<Map<String, dynamic>>.from(
      json.decode(historyJson).map((item) => Map<String, dynamic>.from(item)),
    );
  }

  // Effacer toutes les statistiques
  Future<void> clearAllStatistics() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyScanCount);
    await prefs.remove(_keyDiagnosticCount);
    await prefs.remove(_keyPlantList);
    await prefs.remove(_keyScanHistory);
  }

  // Obtenir toutes les statistiques en une fois
  Future<Map<String, int>> getAllStatistics() async {
    final scanCount = await getScanCount();
    final diagnosticCount = await getDiagnosticCount();
    final plantCount = await getPlantCount();

    return {
      'scans': scanCount,
      'diagnostics': diagnosticCount,
      'plants': plantCount,
    };
  }

  // Obtenir la liste des noms de plantes scannées
  Future<List<String>> getPlantList() async {
    final prefs = await SharedPreferences.getInstance();
    final plantListJson = prefs.getString(_keyPlantList);
    
    if (plantListJson == null) return [];
    
    return List<String>.from(json.decode(plantListJson));
  }
  // Répartition de la santé des plantes (Pie Chart)
  Future<Map<String, int>> getHealthDistribution() async {
    final history = await getScanHistory();
    int healthy = 0;
    int diseased = 0;
    
    for (var scan in history) {
      if (scan['isHealthy'] == true) {
        healthy++;
      } else {
        diseased++;
      }
    }
    
    return {
      'Sain': healthy,
      'Malade': diseased,
    };
  }

  // Activité hebdomadaire (Bar Chart)
  Future<List<int>> getWeeklyActivity() async {
    final history = await getScanHistory();
    final List<int> weeklyCounts = List.filled(7, 0);
    final now = DateTime.now();
    
    for (var scan in history) {
      if (scan['timestamp'] != null) {
        final date = DateTime.parse(scan['timestamp']);
        final difference = now.difference(date).inDays;
        
        // Si c'est dans les 7 derniers jours (0 à 6)
        if (difference >= 0 && difference < 7) {
            // Index 6 = aujourd'hui, Index 0 = il y a 6 jours
            final index = 6 - difference;
            weeklyCounts[index]++;
        }
      }
    }
    
    return weeklyCounts;
  }
}

