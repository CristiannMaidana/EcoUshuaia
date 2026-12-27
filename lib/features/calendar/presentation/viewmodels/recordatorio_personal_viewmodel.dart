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

    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final nota = descripcion.trim();
      return await repo.create(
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
    } on ServerException catch (e) {
      _error = e.message;
    } on NetworkException catch (e) {
      _error = e.message;
    } on ParseException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'No se pudo confirmar la creación del recordatorio.';
    } finally {
      _loading = false;
      notifyListeners();
    }
    return null;
  }
}
