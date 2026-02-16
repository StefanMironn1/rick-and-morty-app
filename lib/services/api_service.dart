import 'dart:convert';
import 'package:http/http.dart' as http;


class ApiService {


  static Future<Map<String, dynamic>> fetchCharacters({int page = 1}) async {
    final uri = Uri.parse('https://rickandmortyapi.com/api/character')
        .replace(queryParameters: {'page': '$page'});

    final res = await http.get(uri);

    if (res.statusCode != 200) {
      throw Exception('Failed to load characters');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }
  //--------------------------------------------------------------------------------------------------
  static Future<Map<String, dynamic>> fetchEpisodeByUrl(String url) async {
    final res = await http.get(Uri.parse(url));
    if (res.statusCode != 200) {
      throw Exception('Failed to load episode: ${res.statusCode}');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }
  //--------------------------------------------------------------------------------------------------
  static Future<Map<String, dynamic>> fetchSingleCharacter(int characterId) async {
    final uri = Uri.parse(
        'https://rickandmortyapi.com/api/character/$characterId');
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Failed to load character. status=${res.statusCode}');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

}

