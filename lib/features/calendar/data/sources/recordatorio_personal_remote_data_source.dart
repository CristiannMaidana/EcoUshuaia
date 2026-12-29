import 'package:eco_ushuaia/core/errors/exceptions.dart';
import 'package:eco_ushuaia/core/network/http_client.dart';
import 'package:eco_ushuaia/features/calendar/data/models/recordatorio_personal_dto.dart';

class RecordatorioPersonalRemoteDataSource {
  final ApiClient api;

  RecordatorioPersonalRemoteDataSource(this.api);

  Future<List<RecordatorioPersonalDto>> listByUsuario(int idUsuario) async {
    final data = await api.get('/recordatorio_personal/');
    final rows = data is Map ? data['results'] : data;
    if (rows is! List) {
      throw ParseException('Respuesta de recordatorios inválida.');
    }
    return rows
        .cast<Map<String, dynamic>>()
        .where((row) => row['id_usuario_recordatorio_personal'] == idUsuario)
        .map(RecordatorioPersonalDto.fromJson)
        .toList(growable: false);
  }

  Future<RecordatorioPersonalDto> create(RecordatorioPersonalDto dto) async {
    final data = await api.post(
      '/recordatorio_personal/',
      body: dto.toCreateJson(),
    );
    if (data is! Map<String, dynamic> ||
        data['id_recordatorio_personal'] is! int) {
      throw ParseException(
        'No se pudo confirmar la creación del recordatorio.',
      );
    }
    return RecordatorioPersonalDto.fromJson(data);
  }

  Future<RecordatorioPersonalDto> update(
    int id,
    Map<String, dynamic> changes,
  ) async {
    final data = await api.patch('/recordatorio_personal/$id/', body: changes);
    if (data is! Map<String, dynamic> ||
        data['id_recordatorio_personal'] != id) {
      throw ParseException('No se pudo confirmar la edición del recordatorio.');
    }
    return RecordatorioPersonalDto.fromJson(data);
  }

  Future<void> delete(int id) async {
    await api.delete('/recordatorio_personal/$id/');
  }
}
