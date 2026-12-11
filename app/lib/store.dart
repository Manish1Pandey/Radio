import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'station.dart';

/// Favourites, scan results and last choices, kept on the phone.
class Store extends ChangeNotifier {
  Store(this._prefs)
      : favourites = [
          for (final item in _prefs.getStringList('favourites') ?? <String>[])
            ?_readStation(item),
        ],
        scanned = [
          for (final item in _prefs.getStringList('scanned') ?? <String>[])
            ?int.tryParse(item),
        ];

  static Station? _readStation(String item) {
    try {
      return Station.fromJson(jsonDecode(item) as Map<String, Object?>);
    } catch (_) {
      return null; // a damaged entry must not stop the app opening
    }
  }

  final SharedPreferences _prefs;
  final List<Station> favourites;
  List<int> scanned;

  int get frequency => _prefs.getInt('frequency') ?? 98100;
  set frequency(int khz) => _prefs.setInt('frequency', khz);

  String get country => _prefs.getString('country') ?? 'IN';
  set country(String code) => _prefs.setString('country', code);

  int get nearbyChannel => _prefs.getInt('nearbyChannel') ?? 1;
  set nearbyChannel(int number) => _prefs.setInt('nearbyChannel', number);

  String get nearbyName => _prefs.getString('nearbyName') ?? '';
  set nearbyName(String name) => _prefs.setString('nearbyName', name);

  /// Random id for this install, used by the server to block abuse.
  String get deviceId => _prefs.getString('deviceId') ?? '';
  set deviceId(String id) => _prefs.setString('deviceId', id);

  Set<String> get blockedBroadcasters =>
      (_prefs.getStringList('blockedBroadcasters') ?? <String>[]).toSet();

  void blockBroadcaster(String id) {
    if (id.isEmpty) return;
    _prefs.setStringList('blockedBroadcasters', [...blockedBroadcasters, id]);
    notifyListeners();
  }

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
