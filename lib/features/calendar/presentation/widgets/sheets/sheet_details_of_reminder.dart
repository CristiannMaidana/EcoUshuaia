import 'package:eco_ushuaia/core/theme/colors.dart';
import 'package:eco_ushuaia/core/ui/widgets/barra_agarre.dart';
import 'package:eco_ushuaia/features/calendar/domain/entities/recordatorio_personal.dart';
import 'package:eco_ushuaia/features/calendar/presentation/viewmodels/recordatorio_personal_viewmodel.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/circle_icon.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/line_divider.dart';
import 'package:flutter/material.dart';
import 'package:eco_ushuaia/core/ui/widgets/sheet_generic.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class SheetDetailsOfReminder extends SheetGeneric {
  const SheetDetailsOfReminder({
    super.key,
    required this.onEdit,
    super.initialSheetSize = 0.00,
    super.minSheetSize = 0.00,
    super.maxSheetSize = 0.82,
  });

  final ValueChanged<RecordatorioPersonal> onEdit;

  @override
  State<SheetDetailsOfReminder> createState() => SheetDetailsOfReminderState();
}

class SheetDetailsOfReminderState extends SheetGenericState<SheetDetailsOfReminder> {
  static const _dateLocale = 'es_AR';
  ({RecordatorioPersonal reminder, DateTime date})? _selection;
  bool _isClosing = false;

  @override
  Color get backdropColor =>
      _isClosing ? Colors.transparent : Colors.black.withValues(alpha: 0.55);

  @override
  Future<void> collapseSheet() {
    if (isExpandedSheet() && !_isClosing) {
      setState(() => _isClosing = true);
    }
    return super.collapseSheet();
  }

  @override
  Future<void> expandSheet() {
    if (_isClosing) setState(() => _isClosing = false);
    return super.expandSheet();
  }

  @override
  void initState() {
    super.initState();
    initializeDateFormatting(_dateLocale);
  }

  Future<void> showReminder(RecordatorioPersonal reminder, DateTime date) {
    setState(() => _selection = (reminder: reminder, date: date));
    return expandSheet();
  }

  Future<void> _editReminder() async {
    final selection = _selection;
    if (selection == null || _isClosing) return;
    await collapseSheet();
    if (mounted && _isClosing) widget.onEdit(selection.reminder);
  }

  Future<void> _deleteReminder() async {
    final reminder = _selection?.reminder;
    final reminders = context.read<RecordatorioPersonalViewModel>();
    if (reminder == null || _isClosing || reminders.loading) return;
    final deleted = await reminders.delete(reminder);
    if (!mounted || _isClosing || !isExpandedSheet() ||
        _selection?.reminder.idRecordatorioPersonal != reminder.idRecordatorioPersonal) {
      return;
    }
    if (deleted) {
      await collapseSheet();
    } else if (reminders.error case final message?) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  DateTime _dateAtTime(DateTime date, Duration time) => DateTime(
    date.year,
    date.month,
    date.day,
    time.inHours,
    time.inMinutes % 60,
    time.inSeconds % 60,
  );

  DateTime? _nextNotification(RecordatorioPersonal reminder, DateTime now) {
    final time = reminder.horaAviso;
    final minutes = reminder.avisoPrevioMinutos;
    if (!reminder.activo || time == null || minutes == null) return null;

    final advance = Duration(minutes: minutes);
    var day = DateUtils.dateOnly(now.add(advance));
    if (day.isBefore(reminder.fechaInicio)) day = reminder.fechaInicio;

    while (true) {
      if (reminder.occursOn(day)) {
        final notification = _dateAtTime(day, time).subtract(advance);
        if (!notification.isBefore(now)) return notification;
      }
      if (reminder.frecuencia == FrecuenciaRecordatorio.ninguna) return null;
      day = DateTime(day.year, day.month, day.day + 1);
    }
  }

  @override
  Widget headerOfSheet(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
      child: Column(
        children: [
          BarraAgarre(),
          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton(
                onPressed: context.watch<RecordatorioPersonalViewModel>().loading ? null : _editReminder,
                child: Text('Editar'),
              ),
              CircleIcon(icon: Icons.close, onPressed: collapseSheet),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget bodyOfSheet(BuildContext context, ScrollController scrollController) {
    final selection = _selection;
    if (selection == null) {
      return Expanded(child: SingleChildScrollView(controller: scrollController));
    }

    final (:reminder, :date) = selection;
    final now = DateTime.now();
    final time = reminder.horaAviso;
    final dateLabel = DateFormat(
      "EEEE d 'de' MMMM 'de' y",
      _dateLocale,
    ).format(date);
    final String timeLabel;
    if (time == null) {
      timeLabel = 'Sin hora';
    } else {
      final formattedTime = DateFormat('HH:mm', _dateLocale).format(_dateAtTime(date, time));
      timeLabel = DateUtils.isSameDay(date, now)
          ? 'Hoy a las $formattedTime'
          : 'A las $formattedTime';
    }
    final frequency = switch (reminder.frecuencia) {
      FrecuenciaRecordatorio.ninguna => 'No repetir',
      FrecuenciaRecordatorio.diaria => 'Todos los días',
      FrecuenciaRecordatorio.semanal => 'Cada semana',
      FrecuenciaRecordatorio.mensual => 'Cada mes',
    };
    final notification = switch (reminder.avisoPrevioMinutos) {
      null => 'Sin notificación',
      0 => 'En el momento',
      1 => '1 minuto antes',
      final minutes => '$minutes minutos antes',
    };
    final nextNotification = _nextNotification(reminder, now);
    final nextNotificationLabel = nextNotification == null
        ? 'Sin próximo aviso'
        : DateFormat('EEE d/M, HH:mm', _dateLocale).format(nextNotification);

    return Expanded(
      child: SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(reminder.titulo, style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: 6),
            Text(dateLabel, style: Theme.of(context).textTheme.titleMedium),
            SizedBox(height: 3),
            Text(timeLabel, style: Theme.of(context).textTheme.titleMedium),
            SizedBox(height: 30),
            
            Text('Nota del recordatorio', style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: 6),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 110),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE1E6EB)),
              ),
              child: Text(
                reminder.descripcion ?? '',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            SizedBox(height: 26),


            Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFE7EDF1)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEDF3ED),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.repeat, color: camarone800, size: 20),
                              ),
                              SizedBox(width: 20),
                              Text('Repetir', style: Theme.of(context).textTheme.titleMedium),
                      
                            ],
                          ),
                          Flexible(
                            child: Text(frequency, textAlign: TextAlign.end, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: const Color(0xFF858993))),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      lineDivider(),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEDF3ED),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.notifications_outlined, color: camarone800, size: 20),
                              ),
                              SizedBox(width: 20),
                              Text('Notificación', style: Theme.of(context).textTheme.titleMedium),
                      
                            ],
                          ),
                          Flexible(
                            child: Text(notification, textAlign: TextAlign.end, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: const Color(0xFF858993))),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      
                      lineDivider(),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEDF3ED),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.access_time, color: camarone800, size: 20),
                              ),
                              SizedBox(width: 20),
                              Text('Proximo aviso', style: Theme.of(context).textTheme.titleMedium),
                      
                            ],
                          ),
                          Flexible(
                            child: Text(nextNotificationLabel, textAlign: TextAlign.end, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: const Color(0xFF858993))),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              ],
            ),

          SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: context.watch<RecordatorioPersonalViewModel>().loading ? null : _deleteReminder,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: Text('Eliminar'),
            ),
          ),
          ]
        ),
      ),
    );
  }

  @override
  Widget? footerOfSheet(BuildContext context) => null;
}
