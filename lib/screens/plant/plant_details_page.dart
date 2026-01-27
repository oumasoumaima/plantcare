import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import '../../models/plant_model.dart';
import '../../disease/disease_details_page.dart';

class PlantDetailsPage extends StatefulWidget {
  final PlantModel plant;

  const PlantDetailsPage({
    super.key,
    required this.plant,
  });

  @override
  State<PlantDetailsPage> createState() => _PlantDetailsPageState();
}

class _PlantDetailsPageState extends State<PlantDetailsPage> {
  bool _isFavorite = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // En-tête avec image de la plante
          Container(
            height: 350,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.primary,
                  AppColors.primary.withOpacity(0.8),
                ],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // Barre de navigation
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back,
                              color: Colors.white, size: 28),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Text(
                          'Fiche Plante',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            _isFavorite ? Icons.star : Icons.star_border,
                            color: Colors.white,
                            size: 28,
                          ),
                          onPressed: () {
                            setState(() => _isFavorite = !_isFavorite);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  _isFavorite
                                      ? 'Ajouté aux favoris'
                                      : 'Retiré des favoris',
                                ),
                                duration: const Duration(seconds: 1),
                                backgroundColor: AppColors.primary,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Image/Emoji de la plante
                  Text(
                    widget.plant.emoji,
                    style: const TextStyle(fontSize: 120),
                  ),
                ],
              ),
            ),
          ),

          // Contenu scrollable
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nom de la plante
                    Row(
                      children: [
                        Text(
                          widget.plant.emoji,
                          style: const TextStyle(fontSize: 32),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.plant.name,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textDark,
                                ),
                              ),
                              Text(
                                widget.plant.scientificName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: AppColors.textLight,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Besoins en eau
                    _buildInfoCard(
                      icon: Icons.water_drop,
                      iconColor: Colors.blue,
                      title: 'Besoins en eau',
                      description: widget.plant.waterNeeds,
                    ),

                    const SizedBox(height: 16),

                    // Lumière
                    _buildInfoCard(
                      icon: Icons.wb_sunny,
                      iconColor: Colors.orange,
                      title: 'Lumière',
                      description: widget.plant.sunlight,
                    ),

                    const SizedBox(height: 16),

                    // Température
                    _buildInfoCard(
                      icon: Icons.thermostat,
                      iconColor: Colors.red,
                      title: 'Température',
                      description: widget.plant.temperature,
                    ),

                    const SizedBox(height: 32),

                    // Maladies courantes
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.red.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.warning_amber_rounded,
                                  color: Colors.red,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'Maladies courantes',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ...widget.plant.commonDiseases.map((disease) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: InkWell(
                                onTap: () {
                                  // Naviguer vers les détails de la maladie
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => DiseaseDetailsPage(
                                        diseaseData: {
                                          'name': disease,
                                          'scientificName':
                                              _getScientificName(disease),
                                          'description':
                                              _getDiseaseDescription(disease),
                                          'affectedPlants': [widget.plant.name],
                                        },
                                      ),
                                    ),
                                  );
                                },
                                child: Row(
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        disease,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          color: Colors.red,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_forward_ios,
                                      color: Colors.red,
                                      size: 16,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getScientificName(String disease) {
    final Map<String, String> scientificNames = {
      'Mildiou': 'Phytophthora infestans',
      'Fusariose': 'Fusarium oxysporum',
      'Pourriture apicale': 'Calcium deficiency',
      'Oïdium': 'Erysiphales',
      'Rouille': 'Puccinia spp.',
      'Tache noire': 'Diplocarpon rosae',
      'Pucerons': 'Aphidoidea',
      'Alternariose': 'Alternaria solani',
      'Gale': 'Streptomyces scabies',
      'Mouche de la carotte': 'Psila rosae',
      'Pourriture grise': 'Botrytis cinerea',
      'Anthracnose': 'Colletotrichum spp.',
      'Verticilliose': 'Verticillium spp.',
      'Pourriture des fruits': 'Various fungi',
      'Cochenilles': 'Coccoidea',
      'Feu de la tulipe': 'Botrytis tulipae',
      'Moniliose': 'Monilinia spp.',
      'Chancre': 'Various fungi and bacteria',
      'Pourriture des racines': 'Various pathogens',
      'Chenille processionnaire': 'Thaumetopoea pityocampa',
      'Charançon rouge': 'Rhynchophorus ferrugineus',
      'Mouche de l\'olivier': 'Bactrocera oleae',
      'Flétrissement': 'Various wilting diseases',
    };
    return scientificNames[disease] ?? 'Pathogène végétal';
  }

  String _getDiseaseDescription(String disease) {
    final Map<String, String> descriptions = {
      'Mildiou':
          'Le mildiou est une maladie fongique grave causée par Phytophthora infestans. Elle se développe dans des conditions humides et fraîches, provoquant des taches brunes sur les feuilles et les fruits.',
      'Fusariose':
          'La fusariose est une maladie fongique qui provoque le flétrissement et la mort de la plante en bloquant les vaisseaux conducteurs. Elle est particulièrement problématique dans les sols chauds.',
      'Pourriture apicale':
          'La pourriture apicale est un trouble physiologique causé par une carence en calcium, souvent liée à un arrosage irrégulier. Elle se manifeste par des taches noires sur le bout des fruits.',
      'Oïdium':
          'L\'oïdium est une maladie fongique qui se manifeste par un feutrage blanc poudreux sur les feuilles. Elle se développe particulièrement par temps chaud et sec.',
      'Rouille':
          'La rouille est une maladie fongique caractérisée par des pustules orange ou brunes sur les feuilles. Elle affaiblit la plante et peut causer la chute prématurée des feuilles.',
      'Tache noire':
          'La tache noire est une maladie fongique qui provoque des taches noires circulaires sur les feuilles. Elle est favorisée par l\'humidité et peut défeuiller complètement les rosiers.',
      'Pucerons':
          'Les pucerons sont des insectes suceurs de sève qui affaiblissent les plantes et transmettent des virus. Ils sécrètent du miellat qui favorise la fumagine.',
      'Alternariose':
          'L\'alternariose provoque des taches brunes circulaires avec des anneaux concentriques sur les feuilles. C\'est une maladie fongique favorisée par l\'humidité.',
      'Gale':
          'La gale de la pomme de terre provoque des lésions liégeuses sur les tubercules. Elle est favorisée par un pH alcalin du sol et l\'humidité.',
      'Mouche de la carotte':
          'La mouche de la carotte pond ses œufs au collet, et les larves creusent des galeries dans les racines, les rendant impropres à la consommation.',
      'Pourriture grise':
          'La pourriture grise (Botrytis) est une maladie fongique qui attaque les parties aériennes de la plante, créant un duvet gris caractéristique.',
      'Anthracnose':
          'L\'anthracnose provoque des lésions nécrotiques sur les feuilles, tiges et fruits. C\'est une maladie fongique favorisée par l\'humidité.',
      'Verticilliose':
          'La verticilliose est une maladie vasculaire qui provoque le flétrissement de la plante en obstruant les vaisseaux conducteurs.',
      'Pourriture des fruits':
          'La pourriture des fruits est causée par divers champignons qui se développent sur les fruits mûrs, surtout en conditions humides.',
      'Cochenilles':
          'Les cochenilles sont des insectes piqueurs-suceurs qui s\'attaquent aux tiges et feuilles, affaiblissant la plante et sécrétant du miellat.',
      'Feu de la tulipe':
          'Le feu de la tulipe est une maladie fongique dévastatrice qui provoque des taches sur les feuilles et la pourriture des bulbes.',
      'Moniliose':
          'La moniliose est une maladie fongique des arbres fruitiers qui provoque la pourriture des fruits et le dessèchement des rameaux.',
      'Chancre':
          'Le chancre est une maladie qui provoque des lésions sur l\'écorce, pouvant entraîner la mort de branches entières.',
      'Pourriture des racines':
          'La pourriture des racines est causée par divers pathogènes du sol et est favorisée par l\'excès d\'eau et le mauvais drainage.',
      'Chenille processionnaire':
          'La chenille processionnaire du pin est un ravageur qui défeuille les arbres et dont les poils urticants sont dangereux pour l\'homme et les animaux.',
      'Charançon rouge':
          'Le charançon rouge est un coléoptère ravageur très destructeur des palmiers, pouvant entraîner leur mort.',
      'Mouche de l\'olivier':
          'La mouche de l\'olivier pond ses œufs dans les olives, rendant les fruits impropres à la consommation et à la production d\'huile.',
      'Flétrissement':
          'Le flétrissement peut avoir diverses causes (maladies, stress hydrique, etc.) et se manifeste par un affaissement et un jaunissement de la plante.',
    };
    return descriptions[disease] ??
        'Maladie végétale commune nécessitant une surveillance attentive et un traitement approprié.';
  }
}
