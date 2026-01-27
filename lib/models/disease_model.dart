class DiseaseModel {
  final String id;
  final String name;
  final String scientificName;
  final String description;
  final List<String> symptoms;
  final List<String> affectedPlants;
  final List<TreatmentStep> treatments;
  final List<String> preventions;
  final String? imagePath;

  DiseaseModel({
    required this.id,
    required this.name,
    required this.scientificName,
    required this.description,
    required this.symptoms,
    required this.affectedPlants,
    required this.treatments,
    required this.preventions,
    this.imagePath,
  });

  factory DiseaseModel.fromJson(Map<String, dynamic> json) {
    return DiseaseModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      scientificName: json['scientificName'] ?? '',
      description: json['description'] ?? '',
      symptoms: List<String>.from(json['symptoms'] ?? []),
      affectedPlants: List<String>.from(json['affectedPlants'] ?? []),
      treatments: (json['treatments'] as List?)
              ?.map((t) => TreatmentStep.fromJson(t))
              .toList() ??
          [],
      preventions: List<String>.from(json['preventions'] ?? []),
      imagePath: json['imagePath'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'scientificName': scientificName,
      'description': description,
      'symptoms': symptoms,
      'affectedPlants': affectedPlants,
      'treatments': treatments.map((t) => t.toJson()).toList(),
      'preventions': preventions,
      'imagePath': imagePath,
    };
  }
}

class TreatmentStep {
  final String title;
  final String description;

  TreatmentStep({required this.title, required this.description});

  factory TreatmentStep.fromJson(Map<String, dynamic> json) {
    return TreatmentStep(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
    };
  }
}