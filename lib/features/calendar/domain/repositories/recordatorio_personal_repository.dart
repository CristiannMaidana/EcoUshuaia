import 'package:eco_ushuaia/features/calendar/domain/entities/recordatorio_personal.dart';

abstract class RecordatorioPersonalRepository {
  Future<RecordatorioPersonal> create(RecordatorioPersonal recordatorio);
}
