import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/model.dart';

class ApiService {
  Uri _uri(String path) {
    final host = kIsWeb
        ? 'localhost'
        : defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : 'localhost';

    return Uri.parse('http://$host:5000$path');
  }

  Future<List<GameModel>> fetchGames([String? token]) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    final response = await http.get(_uri('/api/games'), headers: headers);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);
      if (decoded is List) {
        return decoded
            .map((e) => GameModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      throw Exception('Format data game tidak valid.');
    }

    throw Exception('Gagal mengambil game (${response.statusCode}).');
  }
}
