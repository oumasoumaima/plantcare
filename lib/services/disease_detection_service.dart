import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class DiseaseDetectionService {
  Interpreter? _interpreter;
  List<String> _labels = [];
  bool _isInitialized = false;

  // Charge le modèle et les labels
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      print('🔄 Chargement du modèle TFLite...');

      // Charge le modèle
      _interpreter = await Interpreter.fromAsset('assets/icon/model/plant_disease_model.tflite');
      
      // Charge les labels
      final labelsData = await rootBundle.loadString('assets/icon/model/labels.txt');
      _labels = labelsData.split('\n').where((label) => label.isNotEmpty).toList();

      _isInitialized = true;
      print('✅ Modèle chargé avec ${_labels.length} classes');
    } catch (e) {
      print('❌ Erreur de chargement du modèle : $e');
      rethrow;
    }
  }

  // Prédiction
  Future<Map<String, dynamic>> detectDisease(File imageFile) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      // 1. Charge et prétraite l'image
      final imageBytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(imageBytes);
      
      if (image == null) {
        throw Exception('Impossible de lire l\'image');
      }

      // 2. Redimensionne à 224x224 (taille attendue par MobileNetV2)
      img.Image resizedImage = img.copyResize(image, width: 224, height: 224);

      // 3. Convertit en Float32 et normalise [0-255] → [0-1]
      final input = _imageToByteListFloat32(resizedImage);

      // 4. Prépare la sortie (liste 2D directement)
      final output = [List<double>.filled(_labels.length, 0.0)];

      // 5. Exécute l'inférence
      _interpreter!.run(input.reshape([1, 224, 224, 3]), output);

      // 6. Récupère les résultats
      final probabilities = output[0];
      
      // 7. Trouve les 3 meilleures prédictions
      final topResults = _getTopPredictions(probabilities, 3);

      print('🎯 Prédiction : ${topResults[0]['label']} (${(topResults[0]['confidence'] * 100).toStringAsFixed(1)}%)');

      return {
        'topPrediction': topResults[0],
        'allPredictions': topResults,
        'isHealthy': _isHealthyPlant(topResults[0]['label']),
      };
    } catch (e) {
      print('❌ Erreur de détection : $e');
      rethrow;
    }
  }

  // Convertit l'image en Float32List normalisé
  Float32List _imageToByteListFloat32(img.Image image) {
    final inputSize = 224;
    final input = Float32List(1 * inputSize * inputSize * 3);
    int pixelIndex = 0;

    for (int y = 0; y < inputSize; y++) {
      for (int x = 0; x < inputSize; x++) {
        final pixel = image.getPixel(x, y);
        
        // Normalise RGB [0-255] → [0-1]
        input[pixelIndex++] = pixel.r / 255.0;
        input[pixelIndex++] = pixel.g / 255.0;
        input[pixelIndex++] = pixel.b / 255.0;
      }
    }

    return input;
  }

  // Récupère les N meilleures prédictions
  List<Map<String, dynamic>> _getTopPredictions(List<double> probabilities, int topK) {
    final results = <Map<String, dynamic>>[];
    
    for (int i = 0; i < probabilities.length; i++) {
      results.add({
        'label': _labels[i],
        'confidence': probabilities[i],
        'index': i,
      });
    }

    // Trie par confiance décroissante
    results.sort((a, b) => (b['confidence'] as double).compareTo(a['confidence'] as double));
    
    return results.take(topK).toList();
  }

  // Vérifie si c'est une plante saine
  bool _isHealthyPlant(String label) {
    final healthyKeywords = ['healthy', 'sain', 'good', 'normal'];
    return healthyKeywords.any((keyword) => label.toLowerCase().contains(keyword));
  }

  // Libère les ressources
  void dispose() {
    _interpreter?.close();
    _isInitialized = false;
  }
}

// Extension pour reshape
extension ReshapeList on Float32List {
  List<List<List<List<double>>>> reshape(List<int> shape) {
    if (shape.length != 4) throw ArgumentError('Shape must be 4D');
    
    final result = List.generate(
      shape[0],
      (_) => List.generate(
        shape[1],
        (_) => List.generate(
          shape[2],
          (_) => List<double>.filled(shape[3], 0.0),
        ),
      ),
    );

    int index = 0;
    for (int i = 0; i < shape[0]; i++) {
      for (int j = 0; j < shape[1]; j++) {
        for (int k = 0; k < shape[2]; k++) {
          for (int l = 0; l < shape[3]; l++) {
            result[i][j][k][l] = this[index++];
          }
        }
      }
    }

    return result;
  }
}