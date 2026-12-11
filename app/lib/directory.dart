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
        final response = await http
            .get(
              Uri.https(host, path, query),
              headers: const {'User-Agent': 'RadioApp/1.0'},
            )
            .timeout(const Duration(seconds: 12));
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

  /// [order] is a Radio Browser sort: clickcount, votes or bitrate.
  Future<List<Station>> search({
    required String country,
    String name = '',
    String order = 'clickcount',
  }) async {
    final rows = await _get('/json/stations/search', {
      if (country.isNotEmpty) 'countrycode': country,
      if (name.isNotEmpty) 'name': name,
      'order': order,
      'reverse': 'true',
      'hidebroken': 'true',
      'limit': '100',
    });
    String text(Object? value) => value is String ? value.trim() : '';
    return [
      for (final row in rows.cast<Map<String, dynamic>>())
        if (text(row['url_resolved']).isNotEmpty &&
            text(row['name']).isNotEmpty)
          Station.online(
            name: text(row['name']),
            url: text(row['url_resolved']),
            detail: [
              text(row['language']),
              text(row['state']),
            ].where((part) => part.isNotEmpty).join(' · '),
            logo: text(row['favicon']),
            tags: [
              for (final tag in text(row['tags']).split(','))
                if (tag.trim().isNotEmpty) tag.trim().toLowerCase(),
            ].take(6).toList(),
            codec: text(row['codec']),
            bitrate: (row['bitrate'] as num?)?.toInt() ?? 0,
            country: text(row['country']),
            votes: (row['votes'] as num?)?.toInt() ?? 0,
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
    return [
      for (final entry in byCode.entries) (code: entry.key, name: entry.value),
    ]..sort((a, b) => a.name.compareTo(b.name));
  }
}
