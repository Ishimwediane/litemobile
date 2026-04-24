import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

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

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    return AnalysisResult(
      description: json['description'] as String? ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      objects: List<String>.from(json['objects'] ?? []),
      confidence: json['confidence'] as int?,
    );
  }
}

/// AnalyzerService handles sending the image to your backend.
///
/// HOW TO CONNECT YOUR BACKEND:
/// 1. Set [useMock] to false.
/// 2. Set [backendUrl] to your API endpoint.
/// 3. Your API should accept multipart/form-data with:
///      - Field "image" — the image file
///      - Field "prompt" — the user's question
/// 4. Your API should return JSON like:
///    {
///      "description": "...",
///      "tags": ["dog", "outdoor"],
///      "objects": ["dog", "grass"],
///      "confidence": 94
///    }
///
class AnalyzerService {
  /// Toggle this to false when your backend is ready.
  static const bool useMock = true;

  /// Replace this with your real backend URL.
  static const String backendUrl = 'https://your-backend.com/api/analyze';

  static Future<AnalysisResult> analyze({
    required File imageFile,
    required String prompt,
  }) async {
    if (useMock) {
      return _mockResult(prompt);
    }
    return _callBackend(imageFile: imageFile, prompt: prompt);
  }

  // ────────────────────────────────────────────────
  // Real API call
  // ────────────────────────────────────────────────
  static Future<AnalysisResult> _callBackend({
    required File imageFile,
    required String prompt,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse(backendUrl));

    request.fields['prompt'] = prompt;
    request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));

    final streamed = await request.send().timeout(const Duration(seconds: 30));
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode != 200) {
      throw Exception('Server error: ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return AnalysisResult.fromJson(json);
  }

  // ────────────────────────────────────────────────
  // Mock (for UI testing before backend is ready)
  // ────────────────────────────────────────────────
  static Future<AnalysisResult> _mockResult(String prompt) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 1800));

    return const AnalysisResult(
      description:
          'This image shows a golden retriever dog sitting on a lush green lawn. '
          'The dog appears healthy and happy, with its tongue out, facing the camera. '
          'The background shows a sunny outdoor environment with natural lighting.',
      tags: ['dog', 'animal', 'outdoor', 'golden retriever', 'nature'],
      objects: ['Golden Retriever (dog)', 'Green lawn', 'Natural sunlight'],
      confidence: 97,
    );
  }
}
