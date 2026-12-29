import 'package:eco_ushuaia/features/calendar/domain/entities/recordatorio_personal.dart';

abstract class RecordatorioPersonalRepository {
  Future<List<RecordatorioPersonal>> listByUsuario(int idUsuario);

  Future<RecordatorioPersonal> create(RecordatorioPersonal recordatorio);

  Future<RecordatorioPersonal> update(
    RecordatorioPersonal original,
    RecordatorioPersonal edited,
  );

  Future<void> delete(int id);
}
