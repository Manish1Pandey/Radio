import 'dart:convert';

import 'package:http/http.dart' as http;

import 'station.dart';

typedef Country = ({String code, String name});

/// The community-run Radio Browser directory.
class Directory {
  static const _hosts = [
    'de1.api.radio-browser.info',
    'de2.api.radio-browser.info',
    'fi1.api.radio-browser.info',
  ];

  Future<List<dynamic>> _get(String path, Map<String, String> query) async {
    Object? failure;
    for (final host in _hosts) {
      try {
        final response = await http.get(
          Uri.https(host, path, query),
          headers: const {'User-Agent': 'RadioApp/1.0'},
        ).timeout(const Duration(seconds: 12));
        if (response.statusCode == 200) {
          return jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
        }
        failure = 'status ${response.statusCode}';
      } catch (error) {
        failure = error;
      }
    }
    throw Exception('Station directory unreachable: $failure');
  }

  Future<List<Station>> search({
    required String country,
    String name = '',
  }) async {
    final rows = await _get('/json/stations/search', {
      if (country.isNotEmpty) 'countrycode': country,
      if (name.isNotEmpty) 'name': name,
      'order': 'clickcount',
      'reverse': 'true',
      'hidebroken': 'true',
      'limit': '100',
    });
    return [
      for (final row in rows.cast<Map<String, dynamic>>())
        if ((row['url_resolved'] as String? ?? '').isNotEmpty &&
            (row['name'] as String? ?? '').trim().isNotEmpty)
          Station.online(
            name: (row['name'] as String).trim(),
            url: row['url_resolved'] as String,
            detail: [
              row['language'] as String? ?? '',
              row['state'] as String? ?? '',
            ].where((part) => part.isNotEmpty).join(' · '),
          ),
    ];
  }

  Future<List<Country>> countries() async {
    final rows = await _get('/json/countries', {'hidebroken': 'true'});
    final byCode = <String, String>{
      for (final row in rows.cast<Map<String, dynamic>>())
        if ((row['iso_3166_1'] as String? ?? '').length == 2 &&
            row['name'] is String)
          row['iso_3166_1'] as String: row['name'] as String,
    };
    return [for (final entry in byCode.entries) (code: entry.key, name: entry.value)]
      ..sort((a, b) => a.name.compareTo(b.name));
  }
}
