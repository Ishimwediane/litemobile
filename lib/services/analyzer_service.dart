import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:image/image.dart' as img;
import 'api_config.dart';

// ─── Inference mode ───────────────────────────────────────────────────────────
enum InferenceMode { online, offline }

// ─── Result model ─────────────────────────────────────────────────────────────
class AnalysisResult {
  final String stage1Label;
  final double stage1Confidence;
  final String? stage2Label;
  final double? stage2Confidence;
  final InferenceMode mode; // which path was taken

  const AnalysisResult({
    required this.stage1Label,
    required this.stage1Confidence,
    this.stage2Label,
    this.stage2Confidence,
    this.mode = InferenceMode.online,
  });

  bool get isLeaf     => stage1Label == 'leaf';
  bool get isHealthy  => stage2Label == 'healthy';
  bool get isDiseased => stage2Label == 'early_blight' || stage2Label == 'late_blight';
  bool get isRejected => !isLeaf || stage2Label == 'not_potato_leaf';
  bool get isOffline  => mode == InferenceMode.offline;

  String get verdict {
    if (!isLeaf) return 'Not a Leaf';
    switch (stage2Label) {
      case 'early_blight':    return 'Early Blight';
      case 'late_blight':     return 'Late Blight';
      case 'healthy':         return 'Healthy Potato';
      case 'not_potato_leaf': return 'Not a Potato Leaf';
      default:                return 'Leaf Detected';
    }
  }

  String get advice {
    switch (stage2Label) {
      case 'early_blight':
        return 'Apply copper-based fungicide. Remove infected lower leaves. Ensure good air circulation around plants.';
      case 'late_blight':
        return 'Urgent: Apply fungicide immediately. Remove and destroy all infected plant material. Avoid overhead watering.';
      case 'healthy':
        return 'Your potato plant looks healthy! Continue regular monitoring every 3–5 days.';
      case 'not_potato_leaf':
        return 'This appears to be a leaf from a different plant species, not a potato.';
      default:
        return 'Take a clear, well-lit photo of a potato leaf and try again.';
    }
  }
}

// ─── Analyzer Service ─────────────────────────────────────────────────────────
class AnalyzerService {
  // Cached interpreters — loaded once, reused
  static Interpreter? _leafValidator;
  static Interpreter? _diseaseDetector;

  static const int _timeoutSeconds = 10; // backend timeout

  // Stage 1 classes
  static const List<String> _leafClasses = ['not_leaf', 'leaf'];

  // Stage 2 classes  
  static const List<String> _diseaseClasses = [
    'early_blight',
    'healthy',
    'late_blight',
    'not_potato_leaf',
  ];

  /// Main entry point — tries backend first, falls back to on-device TFLite.
  static Future<AnalysisResult> analyze({required Uint8List imageBytes}) async {
    final isOnline = await _hasInternet();

    if (isOnline) {
      try {
        return await _analyzeOnline(imageBytes);
      } catch (_) {
        // Backend unreachable or timed out → fall back silently
        return await _analyzeOffline(imageBytes);
      }
    } else {
      return await _analyzeOffline(imageBytes);
    }
  }

  // ── Check connectivity ──────────────────────────────────────────────────────
  static Future<bool> _hasInternet() async {
    try {
      final result = await Connectivity().checkConnectivity();
      return result.contains(ConnectivityResult.mobile) ||
             result.contains(ConnectivityResult.wifi) ||
             result.contains(ConnectivityResult.ethernet);
    } catch (_) {
      return false;
    }
  }

  // ── Online path — FastAPI backend ───────────────────────────────────────────
  static Future<AnalysisResult> _analyzeOnline(Uint8List imageBytes) async {
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString('current_user_phone') ?? '';

    final uri = Uri.parse('${ApiConfig.baseUrl}/diagnose');
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll(ApiConfig.headers(phone))
      ..files.add(http.MultipartFile.fromBytes(
        'file', imageBytes, filename: 'scan.jpg',
      ));

    final streamed = await request.send()
        .timeout(const Duration(seconds: _timeoutSeconds));
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode != 200) {
      throw Exception('Backend error ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return AnalysisResult(
      stage1Label:       data['stage1Label'] ?? 'not_leaf',
      stage1Confidence:  (data['stage1Confidence'] ?? 0.0 as num).toDouble(),
      stage2Label:       data['stage2Label'],
      stage2Confidence:  data['stage2Confidence'] != null
          ? (data['stage2Confidence'] as num).toDouble()
          : null,
      mode: InferenceMode.online,
    );
  }

  // ── Offline path — on-device TFLite ────────────────────────────────────────
  static Future<AnalysisResult> _analyzeOffline(Uint8List imageBytes) async {
    await _loadModels();

    // Stage 1 — Leaf Validator expects 32x32 input shape
    final s1Input = _preprocessImage(imageBytes, 32);
    final s1Output = List.filled(1 * _leafClasses.length, 0.0)
        .reshape([1, _leafClasses.length]);
    _leafValidator!.run(s1Input, s1Output);

    final s1Probs   = List<double>.from(s1Output[0]);
    final s1Idx     = _argmax(s1Probs);
    final s1Label   = _leafClasses[s1Idx];
    final s1Conf    = s1Probs[s1Idx];

    if (s1Label != 'leaf') {
      return AnalysisResult(
        stage1Label: s1Label,
        stage1Confidence: s1Conf,
        mode: InferenceMode.offline,
      );
    }

    // Stage 2 — Disease Detector expects 96x96 input shape
    final s2Input = _preprocessImage(imageBytes, 96);
    final s2Output = List.filled(1 * _diseaseClasses.length, 0.0)
        .reshape([1, _diseaseClasses.length]);
    _diseaseDetector!.run(s2Input, s2Output);

    final s2Probs = List<double>.from(s2Output[0]);
    final s2Idx   = _argmax(s2Probs);

    return AnalysisResult(
      stage1Label:      s1Label,
      stage1Confidence: s1Conf,
      stage2Label:      _diseaseClasses[s2Idx],
      stage2Confidence: s2Probs[s2Idx],
      mode: InferenceMode.offline,
    );
  }

  // ── Load TFLite models from assets ─────────────────────────────────────────
  static Future<void> _loadModels() async {
    await initializeWeb();
    _leafValidator ??= await Interpreter.fromAsset(
      'assets/models/kd_mobilenetv2_leaf_validator_float16.tflite',
    );
    _diseaseDetector ??= await Interpreter.fromAsset(
      'assets/models/kd_mobilenetv2_potato_disease_float16.tflite',
    );
  }

  // ── Preprocess image to target dimension ────────────────────────────────────
  static List _preprocessImage(Uint8List bytes, int targetSize) {
    img.Image? decoded = img.decodeImage(bytes);
    if (decoded == null) throw Exception("Failed to decode image");

    // 1. Center crop to square
    final w = decoded.width;
    final h = decoded.height;
    final m = w < h ? w : h;
    final cropX = (w - m) ~/ 2;
    final cropY = (h - m) ~/ 2;
    img.Image cropped = img.copyCrop(decoded, x: cropX, y: cropY, width: m, height: m);

    // 2. Resize to target dimension
    img.Image resized = img.copyResize(cropped, width: targetSize, height: targetSize, interpolation: img.Interpolation.linear);

    // Shape: [1, targetSize, targetSize, 3]
    final input = List.generate(
      1,
      (_) => List.generate(
        targetSize,
        (y) => List.generate(
          targetSize,
          (x) {
            final pixel = resized.getPixel(x, y);
            return [
              pixel.r / 255.0,
              pixel.g / 255.0,
              pixel.b / 255.0,
            ];
          },
        ),
      ),
    );
    return input;
  }

  // ── Argmax helper ───────────────────────────────────────────────────────────
  static int _argmax(List<double> probs) {
    int maxIdx = 0;
    for (int i = 1; i < probs.length; i++) {
      if (probs[i] > probs[maxIdx]) maxIdx = i;
    }
    return maxIdx;
  }

  /// Free model memory (call on app dispose if needed)
  static void dispose() {
    _leafValidator?.close();
    _diseaseDetector?.close();
    _leafValidator = null;
    _diseaseDetector = null;
  }
}
