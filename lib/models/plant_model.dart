class PlantModel {
  final String id;
  final String name;
  final String scientificName;
  final String category;
  final String emoji;
  final String waterNeeds;
  final String sunlight;
  final String temperature;
  final List<String> commonDiseases;
  // Fréquences en jours (par défaut si non spécifié)
  final int waterFrequencyDays;
  final int fertilizeFrequencyDays;
  final int repotFrequencyDays;

  PlantModel({
    required this.id,
    required this.name,
    required this.scientificName,
    required this.category,
    required this.emoji,
    required this.waterNeeds,
    required this.sunlight,
    required this.temperature,
    required this.commonDiseases,
    this.waterFrequencyDays = 7,
    this.fertilizeFrequencyDays = 30,
    this.repotFrequencyDays = 365,
  });

  factory PlantModel.fromJson(Map<String, dynamic> json) {
    return PlantModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      scientificName: json['scientificName'] ?? '',
      category: json['category'] ?? '',
      emoji: json['emoji'] ?? '🌱',
      waterNeeds: json['waterNeeds'] ?? '',
      sunlight: json['sunlight'] ?? '',
      temperature: json['temperature'] ?? '',
      commonDiseases: List<String>.from(json['commonDiseases'] ?? []),
      waterFrequencyDays: json['waterFrequencyDays'] ?? 7,
      fertilizeFrequencyDays: json['fertilizeFrequencyDays'] ?? 30,
      repotFrequencyDays: json['repotFrequencyDays'] ?? 365,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'scientificName': scientificName,
      'category': category,
      'emoji': emoji,
      'waterNeeds': waterNeeds,
      'sunlight': sunlight,
      'temperature': temperature,
      'commonDiseases': commonDiseases,
      'waterFrequencyDays': waterFrequencyDays,
      'fertilizeFrequencyDays': fertilizeFrequencyDays,
      'repotFrequencyDays': repotFrequencyDays,
    };
  }
}

// Base de données de plantes pré-remplies
class PlantDatabase {
  static final List<PlantModel> _plants = [
    // LÉGUMES
    PlantModel(
      id: '1',
      name: 'Tomate',
      scientificName: 'Solanum lycopersicum',
      category: 'Légumes',
      emoji: '🍅',
      waterNeeds: 'Modérés (2-3x/semaine)',
      sunlight: 'Plein soleil (6-8h/jour)',
      temperature: '18-25°C optimal',
      commonDiseases: ['Mildiou', 'Fusariose', 'Pourriture apicale'],
      waterFrequencyDays: 3,
      fertilizeFrequencyDays: 14,
      repotFrequencyDays: 0,
    ),
    PlantModel(
      id: '2',
      name: 'Pomme de terre',
      scientificName: 'Solanum tuberosum',
      category: 'Légumes',
      emoji: '🥔',
      waterNeeds: 'Réguliers (2-3x/semaine)',
      sunlight: 'Plein soleil (6-8h/jour)',
      temperature: '15-20°C optimal',
      commonDiseases: ['Mildiou', 'Alternariose', 'Gale'],
      waterFrequencyDays: 3,
      fertilizeFrequencyDays: 30,
      repotFrequencyDays: 0,
    ),
    PlantModel(
      id: '3',
      name: 'Carotte',
      scientificName: 'Daucus carota',
      category: 'Légumes',
      emoji: '🥕',
      waterNeeds: 'Réguliers et légers',
      sunlight: 'Plein soleil (4-6h/jour)',
      temperature: '16-21°C optimal',
      commonDiseases: ['Mouche de la carotte', 'Oïdium'],
      waterFrequencyDays: 4,
      fertilizeFrequencyDays: 30,
      repotFrequencyDays: 0,
    ),
    PlantModel(
      id: '4',
      name: 'Laitue',
      scientificName: 'Lactuca sativa',
      category: 'Légumes',
      emoji: '🥬',
      waterNeeds: 'Réguliers et abondants',
      sunlight: 'Mi-ombre (3-5h/jour)',
      temperature: '15-20°C optimal',
      commonDiseases: ['Mildiou', 'Pourriture grise'],
      waterFrequencyDays: 2,
      fertilizeFrequencyDays: 21,
      repotFrequencyDays: 0,
    ),
    PlantModel(
      id: '5',
      name: 'Poivron',
      scientificName: 'Capsicum annuum',
      category: 'Légumes',
      emoji: '🫑',
      waterNeeds: 'Modérés et réguliers',
      sunlight: 'Plein soleil (6-8h/jour)',
      temperature: '20-27°C optimal',
      commonDiseases: ['Anthracnose', 'Oïdium'],
      waterFrequencyDays: 3,
      fertilizeFrequencyDays: 21,
      repotFrequencyDays: 0,
    ),
    PlantModel(
      id: '6',
      name: 'Aubergine',
      scientificName: 'Solanum melongena',
      category: 'Légumes',
      emoji: '🍆',
      waterNeeds: 'Abondants et réguliers',
      sunlight: 'Plein soleil (6-8h/jour)',
      temperature: '20-30°C optimal',
      commonDiseases: ['Mildiou', 'Verticilliose'],
      waterFrequencyDays: 3,
      fertilizeFrequencyDays: 21,
      repotFrequencyDays: 0,
    ),
    PlantModel(
      id: '7',
      name: 'Concombre',
      scientificName: 'Cucumis sativus',
      category: 'Légumes',
      emoji: '🥒',
      waterNeeds: 'Abondants (3-4x/semaine)',
      sunlight: 'Plein soleil (6-8h/jour)',
      temperature: '18-28°C optimal',
      commonDiseases: ['Oïdium', 'Mildiou'],
      waterFrequencyDays: 2,
      fertilizeFrequencyDays: 14,
      repotFrequencyDays: 0,
    ),
    PlantModel(
      id: '8',
      name: 'Courge',
      scientificName: 'Cucurbita pepo',
      category: 'Légumes',
      emoji: '🎃',
      waterNeeds: 'Abondants et réguliers',
      sunlight: 'Plein soleil (6-8h/jour)',
      temperature: '18-30°C optimal',
      commonDiseases: ['Oïdium', 'Pourriture des fruits'],
      waterFrequencyDays: 3,
      fertilizeFrequencyDays: 21,
      repotFrequencyDays: 0,
    ),

    // FLEURS
    PlantModel(
      id: '9',
      name: 'Rose',
      scientificName: 'Rosa',
      category: 'Fleurs',
      emoji: '🌹',
      waterNeeds: 'Réguliers (2-3x/semaine)',
      sunlight: 'Plein soleil (6h/jour min)',
      temperature: '15-25°C optimal',
      commonDiseases: ['Tache noire', 'Oïdium', 'Rouille'],
      waterFrequencyDays: 3,
      fertilizeFrequencyDays: 30,
      repotFrequencyDays: 365,
    ),
    PlantModel(
      id: '10',
      name: 'Tulipe',
      scientificName: 'Tulipa',
      category: 'Fleurs',
      emoji: '🌷',
      waterNeeds: 'Modérés',
      sunlight: 'Plein soleil (4-6h/jour)',
      temperature: '10-20°C optimal',
      commonDiseases: ['Feu de la tulipe', 'Pourriture grise'],
      waterFrequencyDays: 5,
      fertilizeFrequencyDays: 30,
      repotFrequencyDays: 0,
    ),
    PlantModel(
      id: '11',
      name: 'Tournesol',
      scientificName: 'Helianthus annuus',
      category: 'Fleurs',
      emoji: '🌻',
      waterNeeds: 'Modérés à abondants',
      sunlight: 'Plein soleil (6-8h/jour)',
      temperature: '20-25°C optimal',
      commonDiseases: ['Mildiou', 'Rouille'],
      waterFrequencyDays: 2,
      fertilizeFrequencyDays: 21,
      repotFrequencyDays: 0,
    ),
    PlantModel(
      id: '12',
      name: 'Hibiscus',
      scientificName: 'Hibiscus rosa-sinensis',
      category: 'Fleurs',
      emoji: '🌺',
      waterNeeds: 'Réguliers et abondants',
      sunlight: 'Plein soleil (5-7h/jour)',
      temperature: '18-30°C optimal',
      commonDiseases: ['Pucerons', 'Cochenilles'],
      waterFrequencyDays: 3,
      fertilizeFrequencyDays: 30,
      repotFrequencyDays: 365,
    ),
    PlantModel(
      id: '13',
      name: 'Cerisier',
      scientificName: 'Prunus serrulata',
      category: 'Fleurs',
      emoji: '🌸',
      waterNeeds: 'Modérés',
      sunlight: 'Plein soleil (6h/jour)',
      temperature: '15-23°C optimal',
      commonDiseases: ['Moniliose', 'Chancre'],
      waterFrequencyDays: 7,
      fertilizeFrequencyDays: 60,
      repotFrequencyDays: 0,
    ),
    PlantModel(
      id: '14',
      name: 'Orchidée',
      scientificName: 'Orchidaceae',
      category: 'Fleurs',
      emoji: '🌼',
      waterNeeds: 'Faibles (1x/semaine)',
      sunlight: 'Lumière indirecte',
      temperature: '18-25°C optimal',
      commonDiseases: ['Pourriture des racines', 'Cochenilles'],
      waterFrequencyDays: 7,
      fertilizeFrequencyDays: 30,
      repotFrequencyDays: 730,
    ),

    // ARBRES
    PlantModel(
      id: '15',
      name: 'Chêne',
      scientificName: 'Quercus',
      category: 'Arbres',
      emoji: '🌳',
      waterNeeds: 'Modérés (établi: résiste sécheresse)',
      sunlight: 'Plein soleil',
      temperature: '5-25°C optimal',
      commonDiseases: ['Oïdium', 'Chancre'],
      waterFrequencyDays: 14,
      fertilizeFrequencyDays: 365,
      repotFrequencyDays: 0,
    ),
    PlantModel(
      id: '16',
      name: 'Pin',
      scientificName: 'Pinus',
      category: 'Arbres',
      emoji: '🌲',
      waterNeeds: 'Faibles (résiste sécheresse)',
      sunlight: 'Plein soleil',
      temperature: '0-30°C toléré',
      commonDiseases: ['Chenille processionnaire', 'Rouille'],
      waterFrequencyDays: 14,
      fertilizeFrequencyDays: 365,
      repotFrequencyDays: 0,
    ),
    PlantModel(
      id: '17',
      name: 'Palmier',
      scientificName: 'Arecaceae',
      category: 'Arbres',
      emoji: '🌴',
      waterNeeds: 'Modérés à abondants',
      sunlight: 'Plein soleil',
      temperature: '15-35°C optimal',
      commonDiseases: ['Charançon rouge', 'Pourriture des racines'],
      waterFrequencyDays: 5,
      fertilizeFrequencyDays: 60,
      repotFrequencyDays: 730,
    ),
    PlantModel(
      id: '18',
      name: 'Olivier',
      scientificName: 'Olea europaea',
      category: 'Arbres',
      emoji: '🫒',
      waterNeeds: 'Faibles (résiste sécheresse)',
      sunlight: 'Plein soleil',
      temperature: '15-30°C optimal',
      commonDiseases: ['Mouche de l\'olive', 'Verticilliose'],
      waterFrequencyDays: 10,
      fertilizeFrequencyDays: 90,
      repotFrequencyDays: 0,
    ),
    PlantModel(
      id: '19',
      name: 'Érable',
      scientificName: 'Acer',
      category: 'Arbres',
      emoji: '🍁',
      waterNeeds: 'Modérés',
      sunlight: 'Soleil à mi-ombre',
      temperature: '5-25°C optimal',
      commonDiseases: ['Anthracnose', 'Verticilliose'],
      waterFrequencyDays: 7,
      fertilizeFrequencyDays: 90,
      repotFrequencyDays: 0,
    ),

    // HERBES AROMATIQUES
    PlantModel(
      id: '20',
      name: 'Basilic',
      scientificName: 'Ocimum basilicum',
      category: 'Herbes',
      emoji: '🌿',
      waterNeeds: 'Réguliers (2-3x/semaine)',
      sunlight: 'Plein soleil (6h/jour)',
      temperature: '20-25°C optimal',
      commonDiseases: ['Mildiou', 'Fusariose'],
      waterFrequencyDays: 2,
      fertilizeFrequencyDays: 30,
      repotFrequencyDays: 0,
    ),
    PlantModel(
      id: '21',
      name: 'Menthe',
      scientificName: 'Mentha',
      category: 'Herbes',
      emoji: '🌱',
      waterNeeds: 'Abondants et réguliers',
      sunlight: 'Mi-ombre (3-5h/jour)',
      temperature: '15-25°C optimal',
      commonDiseases: ['Rouille', 'Pucerons'],
      waterFrequencyDays: 2,
      fertilizeFrequencyDays: 30,
      repotFrequencyDays: 0,
    ),
    PlantModel(
      id: '22',
      name: 'Romarin',
      scientificName: 'Rosmarinus officinalis',
      category: 'Herbes',
      emoji: '🌿',
      waterNeeds: 'Faibles (1-2x/semaine)',
      sunlight: 'Plein soleil (6h/jour)',
      temperature: '15-30°C optimal',
      commonDiseases: ['Oïdium', 'Pourriture des racines'],
      waterFrequencyDays: 5,
      fertilizeFrequencyDays: 90,
      repotFrequencyDays: 0,
    ),
    PlantModel(
      id: '23',
      name: 'Thym',
      scientificName: 'Thymus vulgaris',
      category: 'Herbes',
      emoji: '🌿',
      waterNeeds: 'Faibles (résiste sécheresse)',
      sunlight: 'Plein soleil (6-8h/jour)',
      temperature: '15-30°C optimal',
      commonDiseases: ['Rouille', 'Pourriture grise'],
      waterFrequencyDays: 7,
      fertilizeFrequencyDays: 90,
      repotFrequencyDays: 0,
    ),
    PlantModel(
      id: '24',
      name: 'Persil',
      scientificName: 'Petroselinum crispum',
      category: 'Herbes',
      emoji: '🌿',
      waterNeeds: 'Réguliers',
      sunlight: 'Mi-ombre à soleil',
      temperature: '15-25°C optimal',
      commonDiseases: ['Mouche de la carotte', 'Mildiou'],
      waterFrequencyDays: 3,
      fertilizeFrequencyDays: 30,
      repotFrequencyDays: 0,
    ),
    PlantModel(
      id: '25',
      name: 'Coriandre',
      scientificName: 'Coriandrum sativum',
      category: 'Herbes',
      emoji: '🌿',
      waterNeeds: 'Modérés',
      sunlight: 'Plein soleil (4-6h/jour)',
      temperature: '15-25°C optimal',
      commonDiseases: ['Oïdium', 'Flétrissement'],
      waterFrequencyDays: 3,
      fertilizeFrequencyDays: 30,
      repotFrequencyDays: 0,
    ),
  ];

  static List<PlantModel> getAllPlants() {
    return _plants;
  }

  static List<PlantModel> getPlantsByCategory(String category) {
    if (category == 'Tous') return _plants;
    return _plants.where((plant) => plant.category == category).toList();
  }

  static PlantModel? getPlantById(String id) {
    try {
      return _plants.firstWhere((plant) => plant.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<PlantModel> searchPlants(String query) {
    final lowerQuery = query.toLowerCase();
    return _plants.where((plant) {
      return plant.name.toLowerCase().contains(lowerQuery) ||
          plant.scientificName.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  static List<String> getAllCategories() {
    return ['Tous', 'Légumes', 'Fleurs', 'Arbres', 'Herbes', 'Mes Plantes'];
  }

  // Fusionner les plantes statiques avec les plantes trouvées par l'utilisateur
  static List<PlantModel> getCombinedPlants(List<String> userPlants) {
    final List<PlantModel> combined = List.from(_plants);
    
    for (final plantName in userPlants) {
      // Vérifier si la plante existe déjà dans la liste statique
      final exists = combined.any((p) => p.name.toLowerCase() == plantName.toLowerCase());
      
      if (!exists) {
        // Ajouter une entrée générique pour la plante utilisateur
        combined.add(PlantModel(
          id: 'user_${plantName.hashCode}',
          name: plantName,
          scientificName: 'Plante scannée',
          category: 'Mes Plantes',
          emoji: '📸',
          waterNeeds: 'À définir',
          sunlight: 'À définir',
          temperature: 'À définir',
          commonDiseases: [],
          waterFrequencyDays: 7, // Défaut
        ));
      }
    }
    
    // Trier par nom
    combined.sort((a, b) => a.name.compareTo(b.name));
    
    return combined;
  }
}