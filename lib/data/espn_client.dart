import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Petit client HTTP au-dessus de l'API publique ESPN.
///
/// ESPN renvoie parfois une page d'erreur HTML au lieu du JSON attendu
/// (limitation de débit passagère) : on retente une fois, puis on rend `null`
/// plutôt que de faire planter l'écran appelant.
class EspnClient {
  EspnClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String site = 'https://site.api.espn.com/apis/site/v2/sports/soccer';
  static const String siteV2 = 'https://site.api.espn.com/apis/v2/sports/soccer';
  static const String core = 'https://sports.core.api.espn.com/v2/sports/soccer';

  Future<Map<String, dynamic>?> getJson(String url) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final res = await _client
            .get(Uri.parse(url))
            .timeout(const Duration(seconds: 15));
        if (res.statusCode != 200) continue;
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) return decoded;
      } catch (e) {
        debugPrint('[ESPN] échec $url : $e');
      }
    }
    return null;
  }

  void close() => _client.close();
}
