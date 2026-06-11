import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_config.dart';

/// Represents a single scan stored in history.
class AnalysisHistoryItem {
  final String id;
  final Uint8List imageBytes;   // Raw bytes decoded from base64 string
  final String stage1Label;    // 'leaf' | 'not_leaf'
  final double stage1Confidence;
  final String? stage2Label;   // 'early_blight' | 'healthy' | 'late_blight' | 'not_potato_leaf' | null
  final double? stage2Confidence;
  final DateTime timestamp;

  AnalysisHistoryItem({
    required this.id,
    required this.imageBytes,
    required this.stage1Label,
    required this.stage1Confidence,
    this.stage2Label,
    this.stage2Confidence,
    required this.timestamp,
  });

  /// Serialize to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'imageBytes': base64Encode(imageBytes),
      'stage1Label': stage1Label,
      'stage1Confidence': stage1Confidence,
      'stage2Label': stage2Label,
      'stage2Confidence': stage2Confidence,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Deserialize from JSON
  factory AnalysisHistoryItem.fromJson(Map<String, dynamic> json) {
    return AnalysisHistoryItem(
      id: json['id'],
      imageBytes: base64Decode(json['imageBytes']),
      stage1Label: json['stage1Label'],
      stage1Confidence: (json['stage1Confidence'] as num).toDouble(),
      stage2Label: json['stage2Label'],
      stage2Confidence: json['stage2Confidence'] != null
          ? (json['stage2Confidence'] as num).toDouble()
          : null,
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  /// Human-readable final verdict
  String get verdict {
    if (stage1Label == 'not_leaf') return 'Not a Leaf';
    if (stage2Label == null) return 'Leaf Detected';
    switch (stage2Label) {
      case 'early_blight':    return 'Early Blight';
      case 'late_blight':     return 'Late Blight';
      case 'healthy':         return 'Healthy Potato';
      case 'not_potato_leaf': return 'Not a Potato Leaf';
      default:                return stage2Label!;
    }
  }

  bool get isHealthy  => stage2Label == 'healthy';
  bool get isDiseased => stage2Label == 'early_blight' || stage2Label == 'late_blight';
  bool get isRejected => stage1Label == 'not_leaf' || stage2Label == 'not_potato_leaf';
}

/// Backend persistent history store with offline fallback and auto-sync (singleton).
class HistoryStore {
  HistoryStore._();
  static final HistoryStore instance = HistoryStore._();

  final List<AnalysisHistoryItem> _items = [];

  List<AnalysisHistoryItem> get items => List.unmodifiable(_items);

  /// Load history
  Future<void> init() async {
    await fetch();
  }

  /// Save an item locally when offline
  Future<void> addOfflineItem(AnalysisHistoryItem item) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final phone = prefs.getString('current_user_phone') ?? '';
      if (phone.isEmpty) return;

      final key = 'offline_scans_$phone';
      final localJson = prefs.getStringList(key) ?? [];
      localJson.add(jsonEncode(item.toJson()));
      await prefs.setStringList(key, localJson);

      // Add to current in-memory list and sort
      _items.insert(0, item);
      _items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    } catch (e) {
      debugPrint('Failed to save offline item: $e');
    }
  }

  /// Sync offline scans to backend
  Future<void> syncOfflineScans() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final phone = prefs.getString('current_user_phone') ?? '';
      if (phone.isEmpty) return;

      final key = 'offline_scans_$phone';
      final localJson = prefs.getStringList(key) ?? [];
      if (localJson.isEmpty) return;

      final List<String> remainingJson = [];
      for (final jsonStr in localJson) {
        try {
          final item = AnalysisHistoryItem.fromJson(jsonDecode(jsonStr));
          
          // Send to backend /diagnose endpoint to sync
          final uri = Uri.parse('${ApiConfig.baseUrl}/diagnose');
          final request = http.MultipartRequest('POST', uri)
            ..headers.addAll(ApiConfig.headers(phone))
            ..files.add(http.MultipartFile.fromBytes(
              'file',
              item.imageBytes,
              filename: 'sync_${item.id}.jpg',
            ));

          final streamedResponse = await request.send().timeout(const Duration(seconds: 10));
          final response = await http.Response.fromStream(streamedResponse);

          if (response.statusCode != 200) {
            // Keep in local storage for next retry if it failed
            remainingJson.add(jsonStr);
          }
        } catch (e) {
          debugPrint('Failed to sync item: $e');
          remainingJson.add(jsonStr);
        }
      }

      await prefs.setStringList(key, remainingJson);
    } catch (e) {
      debugPrint('Error syncing offline scans: $e');
    }
  }

  /// Fetch history from backend + local offline scans. Returns true if online fetch succeeded.
  Future<bool> fetch() async {
    bool online = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      final phone = prefs.getString('current_user_phone') ?? '';
      if (phone.isEmpty) {
        _items.clear();
        return false;
      }

      final List<AnalysisHistoryItem> fetchedItems = [];

      // 1. Fetch online history if backend is reachable
      try {
        final url = Uri.parse('${ApiConfig.baseUrl}/history');
        final res = await http.get(url, headers: ApiConfig.headers(phone)).timeout(const Duration(seconds: 4));

        if (res.statusCode == 200) {
          online = true;
          final List decoded = jsonDecode(res.body);
          for (final item in decoded) {
            try {
              fetchedItems.add(AnalysisHistoryItem.fromJson(item));
            } catch (e) {
              debugPrint('Failed to decode history item: $e');
            }
          }
        }
      } catch (e) {
        debugPrint('Failed to fetch online history: $e');
      }

      // 2. Try syncing offline scans if backend is online
      if (online) {
        await syncOfflineScans();
      }

      // 3. Load remaining unsynced offline history
      final key = 'offline_scans_$phone';
      final localJson = prefs.getStringList(key) ?? [];
      for (final jsonStr in localJson) {
        try {
          fetchedItems.add(AnalysisHistoryItem.fromJson(jsonDecode(jsonStr)));
        } catch (e) {
          debugPrint('Failed to decode local offline item: $e');
        }
      }

      // 4. Update memory list and sort by timestamp descending
      _items.clear();
      _items.addAll(fetchedItems);
      _items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    } catch (e) {
      debugPrint('Failed to load history: $e');
    }
    return online;
  }

  /// Clear history on backend and locally
  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final phone = prefs.getString('current_user_phone') ?? '';
      if (phone.isEmpty) return;

      // Clear local offline scans
      final key = 'offline_scans_$phone';
      await prefs.remove(key);

      // Clear backend history
      try {
        final url = Uri.parse('${ApiConfig.baseUrl}/history/clear');
        final res = await http.delete(url, headers: ApiConfig.headers(phone)).timeout(const Duration(seconds: 5));
        if (res.statusCode != 200) {
          debugPrint('Failed to clear history on backend: ${res.statusCode}');
        }
      } catch (e) {
        debugPrint('Failed to clear history on backend: $e');
      }

      _items.clear();
    } catch (e) {
      debugPrint('Failed to clear history: $e');
    }
  }

  int get count => _items.length;
}
