import 'package:flutter/material.dart';
import '../../utils/constants.dart';

class DiseaseDetailsPage extends StatefulWidget {
  final Map<String, dynamic> diseaseData;

  const DiseaseDetailsPage({
    super.key,
    required this.diseaseData,
  });

  @override
  State<DiseaseDetailsPage> createState() => _DiseaseDetailsPageState();
}

class _DiseaseDetailsPageState extends State<DiseaseDetailsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // En-tête personnalisé avec gradient
          Container(
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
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
                          'Détails',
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
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),

          // Contenu scrollable
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),

                  // Titre et nom scientifique
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.diseaseData['name'] ?? 'Maladie inconnue',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.diseaseData['scientificName'] ?? '',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.textLight,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Onglets
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicator: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      labelColor: Colors.white,
                      unselectedLabelColor: AppColors.textLight,
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      tabs: const [
                        Tab(text: 'Description'),
                        Tab(text: 'Traitement'),
                        Tab(text: 'Prévention'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Contenu des onglets
                  SizedBox(
                    height: 600,
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildDescriptionTab(),
                        _buildTreatmentTab(),
                        _buildPreventionTab(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Onglet Description
  Widget _buildDescriptionTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionCard(
            icon: Icons.description_outlined,
            iconColor: AppColors.primary,
            title: 'Description',
            content: widget.diseaseData['description'] ??
                'Le mildiou est une maladie fongique grave causée par Phytophthora infestans. Elle se développe dans des conditions humides et fraîches.',
          ),
          const SizedBox(height: 16),
          _buildSectionCard(
            icon: Icons.medical_services_outlined,
            iconColor: Colors.red,
            title: 'Symptômes',
            content: '',
            children: [
              _buildSymptomItem('Taches brunes irrégulières sur les feuilles'),
              _buildSymptomItem('Feutrage blanc sous les feuilles'),
              _buildSymptomItem('Nécrose des tiges et fruits'),
              _buildSymptomItem('Pourriture rapide des tubercules'),
            ],
          ),
          const SizedBox(height: 16),
          _buildSectionCard(
            icon: Icons.eco_outlined,
            iconColor: Colors.green,
            title: 'Plantes affectées',
            content: '',
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    (widget.diseaseData['affectedPlants'] as List<String>?)
                            ?.map((plant) => _buildPlantChip(plant))
                            .toList() ??
                        [
                          _buildPlantChip('Tomate'),
                          _buildPlantChip('Pomme de terre'),
                          _buildPlantChip('Aubergine'),
                        ],
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // Onglet Traitement
  Widget _buildTreatmentTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionCard(
            icon: Icons.science_outlined,
            iconColor: Colors.orange,
            title: 'Traitement biologique',
            content: '',
            children: [
              _buildTreatmentStep(
                '1',
                'Suppression des parties infectées',
                'Retirez immédiatement toutes les feuilles et tiges infectées et brûlez-les.',
              ),
              const SizedBox(height: 12),
              _buildTreatmentStep(
                '2',
                'Application de bouillie bordelaise',
                'Pulvérisez de la bouillie bordelaise (sulfate de cuivre) tous les 10-15 jours.',
              ),
              const SizedBox(height: 12),
              _buildTreatmentStep(
                '3',
                'Utilisation du bicarbonate',
                'Mélangez 1 cuillère à soupe de bicarbonate dans 1L d\'eau avec du savon noir.',
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSectionCard(
            icon: Icons.local_pharmacy_outlined,
            iconColor: Colors.blue,
            title: 'Traitement chimique',
            content: '',
            children: [
              _buildWarningBox(
                'Utilisez les fongicides en dernier recours. Privilégiez toujours les solutions biologiques.',
              ),
              const SizedBox(height: 12),
              _buildTreatmentItem('Fongicides à base de cuivre (ex: Kocide)'),
              _buildTreatmentItem('Mancozèbe (Dithane M-45)'),
              _buildTreatmentItem('Cymoxanil + Famoxadone'),
            ],
          ),
          const SizedBox(height: 16),
          _buildSectionCard(
            icon: Icons.schedule_outlined,
            iconColor: AppColors.accent,
            title: 'Fréquence d\'application',
            content:
                'Appliquez le traitement tous les 7 à 10 jours en période humide. Arrêtez le traitement 15 jours avant la récolte.',
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // Onglet Prévention
  Widget _buildPreventionTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionCard(
            icon: Icons.water_drop_outlined,
            iconColor: Colors.blue,
            title: 'Gestion de l\'arrosage',
            content: '',
            children: [
              _buildPreventionItem(
                Icons.check_circle,
                'Arrosez le matin tôt pour permettre le séchage',
              ),
              _buildPreventionItem(
                Icons.check_circle,
                'Évitez de mouiller le feuillage',
              ),
              _buildPreventionItem(
                Icons.check_circle,
                'Utilisez un arrosage goutte à goutte',
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSectionCard(
            icon: Icons.air_outlined,
            iconColor: Colors.cyan,
            title: 'Aération et espacement',
            content: '',
            children: [
              _buildPreventionItem(
                Icons.check_circle,
                'Espacez suffisamment les plants (50-80 cm)',
              ),
              _buildPreventionItem(
                Icons.check_circle,
                'Taillez pour améliorer la circulation d\'air',
              ),
              _buildPreventionItem(
                Icons.check_circle,
                'Évitez les plantations trop denses',
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSectionCard(
            icon: Icons.spa_outlined,
            iconColor: Colors.green,
            title: 'Variétés résistantes',
            content: 'Privilégiez des variétés résistantes au mildiou :',
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildVarietyChip('Crimson Crush'),
                  _buildVarietyChip('Ferline'),
                  _buildVarietyChip('Fantasio'),
                  _buildVarietyChip('Mountain Magic'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSectionCard(
            icon: Icons.cleaning_services_outlined,
            iconColor: Colors.purple,
            title: 'Hygiène culturale',
            content: '',
            children: [
              _buildPreventionItem(
                Icons.check_circle,
                'Éliminez les déchets végétaux infectés',
              ),
              _buildPreventionItem(
                Icons.check_circle,
                'Pratiquez la rotation des cultures (3-4 ans)',
              ),
              _buildPreventionItem(
                Icons.check_circle,
                'Désinfectez les outils de jardinage',
              ),
              _buildPreventionItem(
                Icons.check_circle,
                'Évitez de travailler par temps humide',
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // Widgets de construction

  Widget _buildSectionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String content,
    List<Widget>? children,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
          if (content.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              content,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textDark,
                height: 1.6,
              ),
            ),
          ],
          if (children != null) ...[
            const SizedBox(height: 12),
            ...children,
          ],
        ],
      ),
    );
  }

  Widget _buildSymptomItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 4),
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
              text,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textDark,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlantChip(String plant) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        plant,
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildTreatmentStep(String number, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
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
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textLight,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWarningBox(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.orange),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.orange,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTreatmentItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.medical_services, color: Colors.blue, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreventionItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textDark,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVarietyChip(String variety) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
      ),
      child: Text(
        variety,
        style: const TextStyle(
          color: Colors.green,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }
}
