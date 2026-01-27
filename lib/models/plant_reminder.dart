import 'dart:convert';

enum CareType { water, fertilize, repot, custom }

class PlantReminder {
  final String id;
  final String plantId;
  final String plantName;
  final String? imagePath;
  final CareType typeOfCare;
  final DateTime dueDate;
  final bool isCompleted;
  final Duration recurrence;

  PlantReminder({
    required this.id,
    required this.plantId,
    required this.plantName,
    required this.typeOfCare,
    required this.dueDate,
    required this.recurrence,
    this.imagePath,
    this.isCompleted = false,
  });

  PlantReminder copyWith({
    String? id,
    String? plantId,
    String? plantName,
    String? imagePath,
    CareType? typeOfCare,
    DateTime? dueDate,
    bool? isCompleted,
    Duration? recurrence,
  }) {
    return PlantReminder(
      id: id ?? this.id,
      plantId: plantId ?? this.plantId,
      plantName: plantName ?? this.plantName,
      imagePath: imagePath ?? this.imagePath,
      typeOfCare: typeOfCare ?? this.typeOfCare,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      recurrence: recurrence ?? this.recurrence,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'plantId': plantId,
        'plantName': plantName,
        'imagePath': imagePath,
        'typeOfCare': typeOfCare.name,
        'dueDate': dueDate.toIso8601String(),
        'isCompleted': isCompleted,
        'recurrenceMs': recurrence.inMilliseconds,
      };

  factory PlantReminder.fromJson(Map<String, dynamic> json) {
    return PlantReminder(
      id: json['id'],
      plantId: json['plantId'],
      plantName: json['plantName'],
      imagePath: json['imagePath'],
      typeOfCare: CareType.values.firstWhere(
        (e) => e.name == (json['typeOfCare'] ?? 'water'),
        orElse: () => CareType.water,
      ),
      dueDate: DateTime.parse(json['dueDate']),
      isCompleted: json['isCompleted'] ?? false,
      recurrence: Duration(milliseconds: json['recurrenceMs'] ?? 0),
    );
  }

  static String encodeList(List<PlantReminder> list) =>
      json.encode(list.map((r) => r.toJson()).toList());

  static List<PlantReminder> decodeList(String? data) {
    if (data == null || data.isEmpty) return [];
    final parsed = json.decode(data) as List<dynamic>;
    return parsed.map((e) => PlantReminder.fromJson(e)).toList();
  }
}