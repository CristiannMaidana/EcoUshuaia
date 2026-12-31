import 'dart:convert';

import 'package:eco_ushuaia/features/map/domain/entities/place_location.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecentAddressStore {
  static const _orderKey = 'map.recentAddresses.v1';
  static final _slots = List.generate(10, (i) => '$_orderKey.$i');
  static const _keychain = FlutterSecureStorage(
    iOptions: IOSOptions(
      accountName: 'eco_ushuaia.recentAddresses',
      accessibility: KeychainAccessibility.unlocked_this_device,
      synchronizable: false,
    ),
  );

  // En iOS las preferencias solo guardan el orden, nunca datos de ubicación.
  final _useKeychain = defaultTargetPlatform == TargetPlatform.iOS;
  late final _prefs = SharedPreferencesAsync();
  var _entries = <String, PlaceLocation>{};

  List<PlaceLocation> get addresses => List.unmodifiable(_entries.values);

  Future<void> load() async {
    final order = await _prefs.getStringList(_orderKey);
    if (order == null || order.isEmpty) return;
    final values = _useKeychain
        ? await _keychain.readAll()
        : await _prefs.getAll(allowList: _slots.toSet());
    for (final key in order.where(_slots.contains)) {
      final raw = values[key];
      if (raw is! String) continue;
      try {
        final data = jsonDecode(raw);
        if (data case {
          'street': String street,
          'lat': num lat,
          'lon': num lon,
        }) {
          if (street.trim().isEmpty || !(lat.abs() <= 90 && lon.abs() <= 180)) {
            continue;
          }
          _entries[key] = PlaceLocation(
            address: street,
            lat: lat.toDouble(),
            lon: lon.toDouble(),
          );
        }
      } on FormatException {
        // Una entrada dañada no invalida las otras direcciones.
        continue;
      }
    }
  }

  Future<void> remember(PlaceLocation place) async {
    final existing = _entries.keys.where((key) {
      final previous = _entries[key]!;
      return previous.lat == place.lat && previous.lon == place.lon;
    }).firstOrNull;
    final key =
        existing ??
        (_entries.length == _slots.length
            ? _entries.keys.last
            : _slots.firstWhere((slot) => !_entries.containsKey(slot)));
    final previous = _entries.remove(key);
    _entries = {key: place, ..._entries};
    if (previous?.address != place.address || existing == null) {
      final value = jsonEncode({
        'street': place.address,
        'lat': place.lat,
        'lon': place.lon,
      });
      if (_useKeychain) {
        await _keychain.write(key: key, value: value);
      } else {
        await _prefs.setString(key, value);
      }
    }
    await _prefs.setStringList(_orderKey, _entries.keys.toList());
  }
}
