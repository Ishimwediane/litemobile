import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:flutter_litert/flutter_litert.dart';

/// Result model returned after image analysis.
class AnalysisResult {
  final String description;
  final List<String> tags;
  final List<String> objects;
  final int? confidence;

  const AnalysisResult({
    required this.description,
    required this.tags,
    this.objects = const [],
    this.confidence,
  });
}

class AnalyzerService {
  static Interpreter? _interpreter;

  static Future<void> _loadModel() async {
    if (_interpreter == null) {
      _interpreter = await Interpreter.fromAsset('assets/models/literob_quantized.tflite');
    }
  }

  static Future<AnalysisResult> analyze({
    required File imageFile,
    required String prompt,
  }) async {
    await _loadModel();

    // 1. Read and decode image
    final imageBytes = await imageFile.readAsBytes();
    img.Image? decodedImage = img.decodeImage(imageBytes);

    if (decodedImage == null) {
      throw Exception('Failed to decode image');
    }

    // 2. Resize to 32x32 (the size expected by the LiteRob model)
    img.Image resizedImage = img.copyResize(decodedImage, width: 32, height: 32);

    // 3. Convert image to Float32List in range [0.0, 1.0]
    // The model expects shape [1, 32, 32, 3]
    var inputList = Float32List(1 * 32 * 32 * 3);
    var pixelIndex = 0;
    
    // image ^4.0.0 API allows iterating over pixels
    for (var p in resizedImage) {
      inputList[pixelIndex++] = p.r / 255.0;
      inputList[pixelIndex++] = p.g / 255.0;
      inputList[pixelIndex++] = p.b / 255.0;
    }

    // Input shape is [1, 32, 32, 3]
    var input = inputList.reshape([1, 32, 32, 3]);

    // Output shape is [1, 2] (class 0: Not-Tree, class 1: Tree)
    var output = List.filled(1 * 2, 0.0).reshape([1, 2]);

    // 4. Run inference
    _interpreter!.run(input, output);

    // 5. Interpret the result
    List<double> probabilities = (output[0] as List).cast<double>();
    double notTreeProb = probabilities[0];
    double treeProb = probabilities[1];

    bool isTree = treeProb > notTreeProb;
    int confPercent = (isTree ? treeProb * 100 : notTreeProb * 100).round();

    if (isTree) {
      return AnalysisResult(
        description: 'Based on the LiteRob model, I am $confPercent% confident that this image contains a Tree.',
        tags: ['tree', 'nature', 'plant'],
        objects: ['Tree'],
        confidence: confPercent,
      );
    } else {
      return AnalysisResult(
        description: 'Based on the LiteRob model, I am $confPercent% confident that this image does NOT contain a Tree.',
        tags: ['not tree', 'other'],
        objects: [],
        confidence: confPercent,
      );
    }
  }
}
