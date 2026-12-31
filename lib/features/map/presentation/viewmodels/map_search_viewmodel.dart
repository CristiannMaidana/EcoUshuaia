import 'dart:async';
import 'dart:collection';
import 'package:eco_ushuaia/features/map/data/sources/local/recent_address_store.dart';
import 'package:eco_ushuaia/features/map/domain/entities/place_location.dart';
import 'package:eco_ushuaia/features/map/presentation/services/mapbox_search_service.dart';
import 'package:flutter/foundation.dart';

class MapSearchViewModel extends ChangeNotifier {
  final AddressSearchService svc;
  MapSearchViewModel(this.svc);

  bool loading = false;
  String? error;

  // Lista de resultados y sugerencias de búsqueda direcciones
  List<PlaceLocation> results = const [];
  List<PlaceLocation> suggestions = const [];

  Timer? _debounce;
  // Conserva nombre para no tener que rebuscar en la api siempre
  final LinkedHashMap<int, String?> _reverseNameCache = LinkedHashMap();
  final Map<int, Future<String?>> _reverseNameInFlight = {};

  final _history = RecentAddressStore();
  Future<void>? _historyQueue;
  bool _disposed = false;
  List<PlaceLocation> recentAddresses = const [];
  String? selectedStreet;

  void loadRecentAddresses() {
    _historyQueue ??= _updateHistory(_history.load);
  }

  void rememberAddress(PlaceLocation place) {
    if (place.isSuggestion ||
        !(place.lat.abs() <= 90 && place.lon.abs() <= 180)) {
      return;
    }
    final address = place.address?.trim() ?? '';
    final street = address.isEmpty ? place.name?.trim() ?? '' : address;
    selectedStreet = street.isEmpty ? null : street;
    if (street.isEmpty) return;
    final saved = PlaceLocation(
      address: street,
      lat: place.lat,
      lon: place.lon,
    );
    _cacheAddress(_coordKey(place.lat, place.lon), street);
    loadRecentAddresses();
    _historyQueue = _historyQueue!.then(
      (_) => _updateHistory(() => _history.remember(saved)),
    );
  }

  Future<void> _updateHistory(Future<void> Function() operation) async {
    try {
      await operation();
    } catch (_) {
      // El buscador y la navegación siguen disponibles sin almacenamiento.
      debugPrint('No se pudo actualizar el historial local de direcciones.');
    }
    if (_disposed) return;
    recentAddresses = _history.addresses;
    notifyListeners();
  }

  // Buscar y devolver el primer resultado
  Future<PlaceLocation?> searchFirst(String query) async {
    if (query.trim().isEmpty) return null;
    loading = true;
    error = null;
    notifyListeners();
    try {
      results = await svc.search(query);
      return results.isNotEmpty ? results.first : null;
    } catch (e) {
      error = e.toString();
      results = const [];
      return null;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<PlaceLocation?> resolveSuggestion(PlaceLocation suggestion) async {
    if (!suggestion.isSuggestion) return suggestion;
    loading = true;
    error = null;
    notifyListeners();
    try {
      return await svc.selectSuggestion(suggestion);
    } catch (e) {
      error = e.toString();
      return null;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // Sugerencias mientras escribe
  void onQueryChanged(String query) {
    _debounce?.cancel();
    if (query.trim().isEmpty) {
      suggestions = const [];
      notifyListeners();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      try {
        suggestions = await svc.suggestions(query);
      } catch (_) {
        suggestions = const [];
      }
      notifyListeners();
    });
  }

  // Limpiar sugerencias
  void clearSuggestions() {
    suggestions = const [];
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }

  String getDireccionFromPoint(double? lat, double? lon) {
    if (lat == null || lon == null) return '';

    final key = _coordKey(lat, lon);
    if (_reverseNameCache.containsKey(key)) {
      return _reverseNameCache[key] ?? '';
    }
    if (_reverseNameInFlight.containsKey(key)) return '';

    _reverseNameInFlight[key] = svc
        .addressFromPoint(lat, lon)
        .then((name) {
          _cacheAddress(key, name);
          notifyListeners();
          return name;
        })
        .catchError((_) {
          notifyListeners();
          return null;
        })
        .whenComplete(() => _reverseNameInFlight.remove(key));

    return '';
  }

  void _cacheAddress(int key, String? name) {
    _reverseNameCache.remove(key);
    _reverseNameCache[key] = name;
    if (_reverseNameCache.length > 128) {
      _reverseNameCache.remove(_reverseNameCache.keys.first);
    }
  }

  int _coordKey(double lat, double lon) {
    final latE5 = (lat * 100000).round();
    final lonE5 = (lon * 100000).round();
    return Object.hash(latE5, lonE5);
  }
}
