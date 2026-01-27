import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../utils/constants.dart';
import '../../services/disease_detection_service.dart';
import '../../services/statistics_service.dart';
import '../../services/care_schedule_service.dart';
import '../disease/disease_details_page.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  final ImagePicker _picker = ImagePicker();
  final DiseaseDetectionService _detectionService = DiseaseDetectionService();
  final StatisticsService _statisticsService = StatisticsService();
  final CareScheduleService _careScheduleService = CareScheduleService();

  File? _selectedImage;
  bool _isAnalyzing = false;
  Map<String, dynamic>? _result;

  @override
  void initState() {
    super.initState();
    _initializeModel();
  }

  Future<void> _initializeModel() async {
    try {
      await _detectionService.initialize();
    } catch (e) {
      _showError('Erreur lors du chargement du modèle : $e');
    }
  }

  @override
  void dispose() {
    _detectionService.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile == null) return;

      setState(() {
        _selectedImage = File(pickedFile.path);
        _result = null;
      });

      _analyzeImage();
    } catch (e) {
      _showError('Erreur lors de la sélection : $e');
    }
  }

  Future<void> _analyzeImage() async {
    if (_selectedImage == null) return;

    setState(() => _isAnalyzing = true);

    try {
      final result = await _detectionService.detectDisease(_selectedImage!);
      setState(() {
        _result = result;
        _isAnalyzing = false;
      });

      // Enregistrer les statistiques
      await _recordStatistics(result);
      await _generateCareReminders(result);
    } catch (e) {
      setState(() => _isAnalyzing = false);
      _showError('Erreur d\'analyse : $e');
    }
  }

  Future<void> _recordStatistics(Map<String, dynamic> result) async {
    try {
      final topPrediction = result['topPrediction'];
      final isHealthy = result['isHealthy'] as bool;
      final diseaseName = topPrediction['label'] as String;
      
      // Extraire le nom de la plante depuis le nom de la maladie
      String plantName = _extractPlantName(diseaseName);

      // Incrémenter le nombre de scans
      await _statisticsService.incrementScanCount();

      // Si une maladie est détectée (pas sain), incrémenter les diagnostics
      if (!isHealthy) {
        await _statisticsService.incrementDiagnosticCount();
      }

      // Ajouter la plante à la liste
      if (plantName.isNotEmpty) {
        await _statisticsService.addPlant(plantName);
      }

      // Sauvegarder le scan dans l'historique
      await _statisticsService.saveScan(
        plantName: plantName,
        diseaseName: diseaseName,
        isHealthy: isHealthy,
        imagePath: _selectedImage!.path,
      );
    } catch (e) {
      debugPrint('Erreur lors de l\'enregistrement des statistiques: $e');
    }
  }

  Future<void> _generateCareReminders(Map<String, dynamic> result) async {
    try {
      final topPrediction = result['topPrediction'];
      final diseaseName = topPrediction['label'] as String;
      final plantName = _extractPlantName(diseaseName);
      await _careScheduleService.generateDefaultReminders(
        plantId: plantName,
        plantName: plantName,
        imagePath: _selectedImage?.path,
      );
    } catch (e) {
      debugPrint('Erreur lors de la génération des rappels: $e');
    }
  }

  String _extractPlantName(String diseaseName) {
    // Extraire le nom de la plante depuis le nom de la maladie
    // Exemple: "Tomato Early blight" -> "Tomato"
    if (diseaseName.toLowerCase().contains('tomato')) {
      return 'Tomate';
    } else if (diseaseName.toLowerCase().contains('potato')) {
      return 'Pomme de terre';
    } else if (diseaseName.toLowerCase().contains('pepper')) {
      return 'Poivron';
    } else if (diseaseName.toLowerCase().contains('corn')) {
      return 'Maïs';
    } else if (diseaseName.toLowerCase().contains('apple')) {
      return 'Pomme';
    } else if (diseaseName.toLowerCase().contains('cherry')) {
      return 'Cerise';
    } else if (diseaseName.toLowerCase().contains('grape')) {
      return 'Raisin';
    } else if (diseaseName.toLowerCase().contains('peach')) {
      return 'Pêche';
    } else if (diseaseName.toLowerCase().contains('strawberry')) {
      return 'Fraise';
    } else if (diseaseName.toLowerCase().contains('healthy')) {
      // Pour les plantes saines, essayer d'extraire le nom
      final parts = diseaseName.split(' ');
      if (parts.isNotEmpty) {
        return parts[0];
      }
    }
    return 'Plante';
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_selectedImage == null) ...[
                      _buildWelcomeSection(),
                      const SizedBox(height: 32),
                      _buildActionButtons(),
                    ] else ...[
                      _buildImagePreview(),
                      const SizedBox(height: 24),
                      if (_isAnalyzing) _buildAnalyzingState(),
                      if (_result != null && !_isAnalyzing) _buildResults(),
                      const SizedBox(height: 24),
                      _buildNewAnalysisButton(),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Scanner',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.camera_alt,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Column(
      children: [
        const SizedBox(height: 40),
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.photo_camera,
            size: 70,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 32),
        const Text(
          'Diagnostiquer une maladie',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        const Text(
          'Prenez une photo ou sélectionnez une image de votre plante pour identifier les maladies',
          style: TextStyle(
            fontSize: 16,
            color: AppColors.textLight,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        _buildActionButton(
          icon: Icons.camera_alt,
          label: 'Prendre une photo',
          color: AppColors.primary,
          onTap: () => _pickImage(ImageSource.camera),
        ),
        const SizedBox(height: 16),
        _buildActionButton(
          icon: Icons.photo_library,
          label: 'Choisir depuis la galerie',
          color: AppColors.accent,
          onTap: () => _pickImage(ImageSource.gallery),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    return Container(
      height: 300,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.file(
          _selectedImage!,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildAnalyzingState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
          const SizedBox(height: 24),
          const Text(
            'Analyse en cours...',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Détection de la maladie',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    final topPrediction = _result!['topPrediction'];
    final allPredictions = _result!['allPredictions'] as List;
    final isHealthy = _result!['isHealthy'] as bool;
    final confidence = (topPrediction['confidence'] * 100).toStringAsFixed(1);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isHealthy ? Colors.green.shade50 : Colors.red.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isHealthy ? Colors.green : Colors.red,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Icon(
                isHealthy ? Icons.check_circle : Icons.warning,
                color: isHealthy ? Colors.green : Colors.red,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                topPrediction['label'],
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isHealthy ? Colors.green : Colors.red,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Confiance : $confidence%',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textLight,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (!isHealthy) ...[
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DiseaseDetailsPage(
                          diseaseData: {
                            'name': topPrediction['label'],
                            'scientificName':
                                _getScientificName(topPrediction['label']),
                            'description':
                                _getDiseaseDescription(topPrediction['label']),
                            'affectedPlants':
                                _getAffectedPlants(topPrediction['label']),
                          },
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.info_outline),
                  label: const Text('Voir les détails'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Autres possibilités',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 16),
              ...allPredictions.skip(1).map((prediction) {
                final conf =
                    (prediction['confidence'] * 100).toStringAsFixed(1);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          prediction['label'],
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$conf%',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNewAnalysisButton() {
    return ElevatedButton.icon(
      onPressed: () {
        setState(() {
          _selectedImage = null;
          _result = null;
        });
      },
      icon: const Icon(Icons.refresh),
      label: const Text('Nouvelle analyse'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  String _getScientificName(String disease) {
    // Map des noms de maladies depuis ton dataset
    final scientificNames = {
      'Tomato Early blight': 'Alternaria solani',
      'Tomato Late blight': 'Phytophthora infestans',
      'Potato Late blight': 'Phytophthora infestans',
      'Tomato Leaf Mold': 'Passalora fulva',
      // Ajoute les autres selon ton labels.txt
    };
    return scientificNames[disease] ?? 'Pathogène végétal';
  }

  String _getDiseaseDescription(String disease) {
    // Descriptions basiques
    if (disease.toLowerCase().contains('blight')) {
      return 'Maladie fongique qui affecte les feuilles et les fruits. Se développe dans des conditions humides.';
    }
    return 'Maladie végétale nécessitant une surveillance et un traitement appropriés.';
  }

  List<String> _getAffectedPlants(String disease) {
    if (disease.toLowerCase().contains('tomato')) return ['Tomate'];
    if (disease.toLowerCase().contains('potato')) return ['Pomme de terre'];
    return ['Diverses plantes'];
  }
}
