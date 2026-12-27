import 'package:eco_ushuaia/features/calendar/domain/entities/recordatorio_personal.dart';

class RecordatorioPersonalDto {
  final RecordatorioPersonal _recordatorio;

  const RecordatorioPersonalDto.fromEntity(this._recordatorio);

  factory RecordatorioPersonalDto.fromJson(Map<String, dynamic> json) {
    final hora = json['hora_aviso'] as String?;
    final tiempo = hora == null
        ? null
        : DateTime.parse('${json['fecha_inicio']}T${hora}Z');

    return RecordatorioPersonalDto.fromEntity(
      RecordatorioPersonal(
        idRecordatorioPersonal: json['id_recordatorio_personal'] as int,
        titulo: json['titulo'] as String,
        descripcion: json['descripcion'] as String?,
        fechaInicio: DateTime.parse(json['fecha_inicio'] as String),
        horaAviso: tiempo == null
            ? null
            : Duration(
                hours: tiempo.hour,
                minutes: tiempo.minute,
                seconds: tiempo.second,
              ),
        avisoPrevioMinutos: json['aviso_previo_minutos'] as int?,
        frecuencia: FrecuenciaRecordatorio.values.byName(
          json['frecuencia'] as String,
        ),
        activo: json['activo'] as bool,
        idUsuarioRecordatorioPersonal:
            json['id_usuario_recordatorio_personal'] as int,
      ),
    );
  }

  RecordatorioPersonal toEntity() => _recordatorio;

  static String _formatTime(Duration hora) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(hora.inHours)}:${twoDigits(hora.inMinutes % 60)}:${twoDigits(hora.inSeconds % 60)}';
  }

  Map<String, dynamic> toCreateJson() {
    final hora = _recordatorio.horaAviso;
    return {
      'titulo': _recordatorio.titulo,
      'descripcion': _recordatorio.descripcion,
      'fecha_inicio': _recordatorio.fechaInicio
          .toIso8601String()
          .split('T')
          .first,
      'hora_aviso': hora == null ? null : _formatTime(hora),
      'aviso_previo_minutos': _recordatorio.avisoPrevioMinutos,
      'frecuencia': _recordatorio.frecuencia.name,
      'activo': _recordatorio.activo,
      'id_usuario_recordatorio_personal':
          _recordatorio.idUsuarioRecordatorioPersonal,
    };
  }
}
