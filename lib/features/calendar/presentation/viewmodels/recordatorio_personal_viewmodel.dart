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
  final Set<int> _deletedIds = {};
  bool _loadFailed = false;
  bool get loadFailed => _loadFailed;

  void syncWithUserId(int? idUsuario) {
    if (_userId == idUsuario) return;
    _session++;
    _userId = idUsuario;
    _items.clear();
    _deletedIds.clear();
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
    final previous = Map.of(_items);
    _loadFailed = false;
    notifyListeners();
    try {
      final result = await repo.listByUsuario(id);
      if (session != _session) return;
      // Conserva altas y ediciones confirmadas mientras se esperaba la lista.
      _items.removeWhere((id, item) => identical(previous[id], item));
      for (final reminder in result) {
        final id = reminder.idRecordatorioPersonal!;
        if (!_deletedIds.contains(id)) _items.putIfAbsent(id, () => reminder);
      }
    } catch (_) {
      if (session != _session) return;
      _loadFailed = true;
    }
    notifyListeners();
  }

  Iterable<RecordatorioPersonal> remindersOf(DateTime day) =>
      _items.values.where((reminder) => reminder.occursOn(day));

  Future<bool> delete(RecordatorioPersonal reminder) async {
    if (_loading) return false;
    final id = reminder.idRecordatorioPersonal;
    if (id == null || reminder.idUsuarioRecordatorioPersonal != _userId ||
        !_items.containsKey(id)) {
      _error = 'El recordatorio ya no está disponible.';
      notifyListeners();
      return false;
    }

    final session = _session;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await repo.delete(id);
      if (session != _session) return false;
      _deletedIds.add(id);
      _items.remove(id);
      return true;
    } on ServerException catch (e) {
      if (session == _session) _error = e.message;
    } on NetworkException catch (e) {
      if (session == _session) _error = e.message;
    } catch (_) {
      if (session == _session) _error = 'No se pudo eliminar el recordatorio.';
    } finally {
      if (session == _session) {
        _loading = false;
        notifyListeners();
      }
    }
    return false;
  }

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
  }) => _save(
    idUsuario: idUsuario,
    titulo: titulo,
    descripcion: descripcion,
    fechaHora: fechaHora,
    frecuencia: frecuencia,
    avisoPrevioMinutos: avisoPrevioMinutos,
  );

  Future<RecordatorioPersonal?> update({
    required RecordatorioPersonal original,
    required String titulo,
    required String descripcion,
    required DateTime fechaHora,
    required bool hasTime,
    required FrecuenciaRecordatorio frecuencia,
    required int? avisoPrevioMinutos,
  }) => _save(
    original: original,
    idUsuario: original.idUsuarioRecordatorioPersonal,
    titulo: titulo,
    descripcion: descripcion,
    fechaHora: fechaHora,
    hasTime: hasTime,
    frecuencia: frecuencia,
    avisoPrevioMinutos: avisoPrevioMinutos,
  );

  Future<RecordatorioPersonal?> _save({
    RecordatorioPersonal? original,
    required int? idUsuario,
    required String titulo,
    required String descripcion,
    required DateTime fechaHora,
    bool hasTime = true,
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
    if (original != null &&
        (idUsuario != _userId ||
            !_items.containsKey(original.idRecordatorioPersonal))) {
      _error = 'El recordatorio ya no está disponible.';
      notifyListeners();
      return null;
    }
    if (!hasTime && avisoPrevioMinutos != null) {
      _error = 'Elegí una hora para recibir la notificación.';
      notifyListeners();
      return null;
    }

    final session = _session;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final nota = descripcion.trim();
      final time = hasTime
          ? Duration(hours: fechaHora.hour, minutes: fechaHora.minute)
          : null;
      // La rueda solo permite editar horas y minutos. Conservamos los segundos
      // cuando el usuario deja la hora original.
      final sameTime = original?.horaAviso?.inMinutes == time?.inMinutes;
      final sameNote = (original?.descripcion ?? '').trim() == nota;
      final reminder = RecordatorioPersonal(
        idRecordatorioPersonal: original?.idRecordatorioPersonal,
        titulo: original != null && original.titulo.trim() == nombre
            ? original.titulo
            : nombre,
        descripcion: sameNote
            ? original?.descripcion
            : (nota.isEmpty ? null : nota),
        fechaInicio: DateTime(fechaHora.year, fechaHora.month, fechaHora.day),
        horaAviso: sameTime ? original?.horaAviso : time,
        avisoPrevioMinutos: avisoPrevioMinutos,
        frecuencia: frecuencia,
        activo: original?.activo ?? true,
        idUsuarioRecordatorioPersonal: idUsuario,
      );
      final saved = original == null
          ? await repo.create(reminder)
          : await repo.update(original, reminder);
      if (session != _session) return null;
      if (saved.idUsuarioRecordatorioPersonal != idUsuario) {
        throw ParseException('El recordatorio no corresponde a tu usuario.');
      }
      if (idUsuario == _userId && !identical(saved, original)) {
        _items[saved.idRecordatorioPersonal!] = saved;
      }
      return saved;
    } on ServerException catch (e) {
      if (session == _session) _error = e.message;
    } on NetworkException catch (e) {
      if (session == _session) _error = e.message;
    } on ParseException catch (e) {
      if (session == _session) _error = e.message;
    } catch (_) {
      if (session == _session) {
        _error = original == null
            ? 'No se pudo confirmar la creación del recordatorio.'
            : 'No se pudo confirmar la edición del recordatorio.';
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
