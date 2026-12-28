import 'package:eco_ushuaia/core/errors/exceptions.dart';
import 'package:eco_ushuaia/features/calendar/domain/entities/recordatorio_personal.dart';
import 'package:eco_ushuaia/features/calendar/domain/repositories/recordatorio_personal_repository.dart';
import 'package:flutter/foundation.dart';

class RecordatorioPersonalViewModel extends ChangeNotifier {
  final RecordatorioPersonalRepository repo;

  RecordatorioPersonalViewModel(this.repo);

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  int? _userId;
  int _session = 0;
  final Map<int, RecordatorioPersonal> _items = {};
  bool _loadFailed = false;
  bool get loadFailed => _loadFailed;

  void syncWithUserId(int? idUsuario) {
    if (_userId == idUsuario) return;
    _session++;
    _userId = idUsuario;
    _items.clear();
    _loading = false;
    _error = null;
    if (idUsuario == null) {
      _loadFailed = false;
      notifyListeners();
      return;
    }
    load();
  }

  Future<void> load() async {
    final id = _userId;
    if (id == null) return;
    final session = _session;
    final previousIds = _items.keys.toSet();
    _loadFailed = false;
    notifyListeners();
    try {
      final result = await repo.listByUsuario(id);
      if (session != _session) return;
      // Conserva las altas confirmadas mientras se esperaba la respuesta.
      _items.removeWhere((id, _) => previousIds.contains(id));
      for (final reminder in result) {
        _items[reminder.idRecordatorioPersonal!] = reminder;
      }
    } catch (_) {
      if (session != _session) return;
      _loadFailed = true;
    }
    notifyListeners();
  }

  Iterable<RecordatorioPersonal> remindersOf(DateTime day) =>
      _items.values.where((reminder) => reminder.occursOn(day));

  Iterable<({DateTime fecha, RecordatorioPersonal reminder})> occurrences(
    DateTime month,
    DateTime? selectedDay,
  ) sync* {
    final start = selectedDay ?? DateTime(month.year, month.month);
    final end = selectedDay ?? DateTime(month.year, month.month + 1, 0);
    for (var day = start.day; day <= end.day; day++) {
      final date = DateTime(start.year, start.month, day);
      for (final reminder in remindersOf(date)) {
        yield (fecha: date, reminder: reminder);
      }
    }
  }

  @override
  void dispose() {
    _session++;
    super.dispose();
  }

  Future<RecordatorioPersonal?> create({
    required int? idUsuario,
    required String titulo,
    required String descripcion,
    required DateTime fechaHora,
    required FrecuenciaRecordatorio frecuencia,
    required int? avisoPrevioMinutos,
  }) async {
    if (_loading) return null;

    final nombre = titulo.trim();
    if (nombre.isEmpty || nombre.runes.length > 120) {
      _error = 'Escribí un título de entre 1 y 120 caracteres.';
      notifyListeners();
      return null;
    }
    if (idUsuario == null) {
      _error = 'No se pudo obtener tu usuario. Volvé a intentarlo.';
      notifyListeners();
      return null;
    }

    final session = _session;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final nota = descripcion.trim();
      final created = await repo.create(
        RecordatorioPersonal(
          titulo: nombre,
          descripcion: nota.isEmpty ? null : nota,
          fechaInicio: DateTime(fechaHora.year, fechaHora.month, fechaHora.day),
          horaAviso: Duration(hours: fechaHora.hour, minutes: fechaHora.minute),
          avisoPrevioMinutos: avisoPrevioMinutos,
          frecuencia: frecuencia,
          activo: true,
          idUsuarioRecordatorioPersonal: idUsuario,
        ),
      );
      if (session != _session) return null;
      if (created.idUsuarioRecordatorioPersonal == _userId) {
        _items[created.idRecordatorioPersonal!] = created;
      }
      return created;
    } on ServerException catch (e) {
      if (session == _session) _error = e.message;
    } on NetworkException catch (e) {
      if (session == _session) _error = e.message;
    } on ParseException catch (e) {
      if (session == _session) _error = e.message;
    } catch (_) {
      if (session == _session) {
        _error = 'No se pudo confirmar la creación del recordatorio.';
      }
    } finally {
      if (session == _session) {
        _loading = false;
        notifyListeners();
      }
    }
    return null;
  }
}
