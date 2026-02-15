import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../models/models.dart';

class MealApi {
  final String baseUrl;
  MealApi(this.baseUrl);

  Future<List<MealItem>> analyzeUpload(File imageFile) async {
    final uri = Uri.parse("${baseUrl.replaceAll(RegExp(r'/$'), '')}/v1/meals/analyze-upload");
    final req = http.MultipartRequest('POST', uri);
    req.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
    req.headers['Accept'] = 'application/json';

    final streamed = await req.send().timeout(const Duration(seconds: 6));
    final resp = await http.Response.fromStream(streamed);

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception("Analyze failed (${resp.statusCode}): ${resp.body}");
    }

    final data = jsonDecode(resp.body);
    final items = (data['items'] as List?) ?? [];
    return items.map((e) {
      final m = Map<String, dynamic>.from(e);
      return MealItem(
        name: (m['name'] ?? 'Unknown').toString(),
        calories: (m['calories'] ?? 0).toDouble(),
        confidence: (m['confidence'] ?? 0).toDouble(),
      );
    }).toList();
  }
}
