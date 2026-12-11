import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'station.dart';

/// Favourites, scan results and last choices, kept on the phone.
class Store extends ChangeNotifier {
  Store(this._prefs)
      : favourites = [
          for (final item in _prefs.getStringList('favourites') ?? <String>[])
            Station.fromJson(jsonDecode(item) as Map<String, Object?>),
        ],
        scanned = [
          for (final item in _prefs.getStringList('scanned') ?? <String>[])
            int.parse(item),
        ];

  final SharedPreferences _prefs;
  final List<Station> favourites;
  List<int> scanned;

  int get frequency => _prefs.getInt('frequency') ?? 98100;
  set frequency(int khz) => _prefs.setInt('frequency', khz);

  String get country => _prefs.getString('country') ?? 'IN';
  set country(String code) => _prefs.setString('country', code);

  bool isFavourite(Station station) =>
      favourites.any((item) => item.id == station.id);

  void toggleFavourite(Station station) {
    if (isFavourite(station)) {
      favourites.removeWhere((item) => item.id == station.id);
    } else {
      favourites.add(station);
    }
    _prefs.setStringList('favourites', [
      for (final item in favourites) jsonEncode(item.toJson()),
    ]);
    notifyListeners();
  }

  void saveScan(List<int> stations) {
    scanned = stations;
    _prefs.setStringList('scanned', [for (final khz in stations) '$khz']);
    notifyListeners();
  }
}
