enum FrecuenciaRecordatorio { ninguna, diaria, semanal, mensual }

class RecordatorioPersonal {
  final int? idRecordatorioPersonal;
  final String titulo;
  final String? descripcion;
  final DateTime fechaInicio;
  final Duration? horaAviso;
  final int? avisoPrevioMinutos;
  final FrecuenciaRecordatorio frecuencia;
  final bool activo;
  final int idUsuarioRecordatorioPersonal;

  const RecordatorioPersonal({
    this.idRecordatorioPersonal,
    required this.titulo,
    this.descripcion,
    required this.fechaInicio,
    this.horaAviso,
    this.avisoPrevioMinutos,
    required this.frecuencia,
    required this.activo,
    required this.idUsuarioRecordatorioPersonal,
  });
}
