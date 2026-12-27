import 'package:eco_ushuaia/core/errors/exceptions.dart';
import 'package:eco_ushuaia/core/network/http_client.dart';
import 'package:eco_ushuaia/features/calendar/data/models/recordatorio_personal_dto.dart';

class RecordatorioPersonalRemoteDataSource {
  final ApiClient api;

  RecordatorioPersonalRemoteDataSource(this.api);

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
}
