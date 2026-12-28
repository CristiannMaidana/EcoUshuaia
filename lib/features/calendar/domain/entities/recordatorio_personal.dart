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

  bool occursOn(DateTime day) {
    final date = DateTime(day.year, day.month, day.day);
    if (date == fechaInicio) return true;
    if (!activo || date.isBefore(fechaInicio)) return false;

    return switch (frecuencia) {
      FrecuenciaRecordatorio.ninguna => false,
      FrecuenciaRecordatorio.diaria => true,
      FrecuenciaRecordatorio.semanal => date.weekday == fechaInicio.weekday,
      FrecuenciaRecordatorio.mensual => date.day == fechaInicio.day,
    };
  }
}
