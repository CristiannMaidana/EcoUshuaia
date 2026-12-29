import 'package:eco_ushuaia/features/calendar/domain/entities/recordatorio_personal.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/calendar_option_dropdown.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/widgets_of_reminder/button_selected.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/widgets_of_reminder/description_of_reminder.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/widgets_of_reminder/title_of_reminder.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/widgets_of_reminder/wheel_picker_of_time.dart';
import 'package:flutter/material.dart';

class ContentOfReminderTimeAndDateValues {
  static const repeatOptions = {
    'No repetir': FrecuenciaRecordatorio.ninguna,
    'Todos los días': FrecuenciaRecordatorio.diaria,
    'Cada semana': FrecuenciaRecordatorio.semanal,
    'Cada mes': FrecuenciaRecordatorio.mensual,
  };
  static const notificationOptions = {
    'En el momento': 0,
    '5 minutos antes': 5,
    '10 minutos antes': 10,
    '15 minutos antes': 15,
    '30 minutos antes': 30,
    '1 hora antes': 60,
    '2 horas antes': 120,
  };

  final String reminderTitle;
  final String reminderDescription;
  final DateTime selectedDateTime;
  final bool hasTime;
  final String? selectedRepeatOption;
  final int? avisoPrevioMinutos;

  FrecuenciaRecordatorio get frecuencia =>
      repeatOptions[selectedRepeatOption] ?? FrecuenciaRecordatorio.ninguna;

  const ContentOfReminderTimeAndDateValues({
    required this.reminderTitle,
    required this.reminderDescription,
    required this.selectedDateTime,
    required this.hasTime,
    required this.selectedRepeatOption,
    required this.avisoPrevioMinutos,
  });
}

class ContentOfReminderTimeAndDate extends StatefulWidget {
  const ContentOfReminderTimeAndDate({super.key, this.initialReminder});

  final RecordatorioPersonal? initialReminder;

  @override
  ContentOfReminderTimeAndDateState createState() =>
      ContentOfReminderTimeAndDateState();
}

class ContentOfReminderTimeAndDateState
    extends State<ContentOfReminderTimeAndDate> {
  final TitleOfReminderController _titleOfReminderController =
      TitleOfReminderController();
  final DescriptionOfReminderController _descriptionOfReminderController =
      DescriptionOfReminderController();
  late final WheelPickerOfTimeController _wheelPickerOfTimeController;
  final _notificationOptions = <String, int?>{
    ...ContentOfReminderTimeAndDateValues.notificationOptions,
  };
  bool _hasTime = true;
  String? _selectedRepeatOption;
  String? _selectedNotificationOption;

  @override
  void initState() {
    super.initState();
    final reminder = widget.initialReminder;
    if (reminder == null) {
      _wheelPickerOfTimeController = WheelPickerOfTimeController();
      return;
    }
    _titleOfReminderController.text = reminder.titulo;
    _descriptionOfReminderController.text = reminder.descripcion ?? '';
    _hasTime = reminder.horaAviso != null;
    _wheelPickerOfTimeController = WheelPickerOfTimeController(
      initialDateTime: reminder.fechaInicio.add(
        reminder.horaAviso ?? Duration.zero,
      ),
    );
    _selectedRepeatOption = ContentOfReminderTimeAndDateValues
        .repeatOptions
        .entries
        .firstWhere((option) => option.value == reminder.frecuencia)
        .key;
    _notificationOptions['Sin notificación'] = null;
    final minutes = reminder.avisoPrevioMinutos;
    if (!_notificationOptions.containsValue(minutes)) {
      _notificationOptions['$minutes minutos antes'] = minutes;
    }
    _selectedNotificationOption = _notificationOptions.entries
        .firstWhere((option) => option.value == minutes)
        .key;
  }

  ContentOfReminderTimeAndDateValues get reminderValues {
    return ContentOfReminderTimeAndDateValues(
      reminderTitle: _titleOfReminderController.reminderTitle,
      reminderDescription: _descriptionOfReminderController.reminderDescription,
      selectedDateTime: _wheelPickerOfTimeController.selectedDateTime,
      hasTime: _hasTime,
      selectedRepeatOption: _selectedRepeatOption,
      avisoPrevioMinutos: _notificationOptions[_selectedNotificationOption],
    );
  }

  @override
  void dispose() {
    _titleOfReminderController.dispose();
    _descriptionOfReminderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            'Para tus tareas y actividades del día a día',
            textAlign: TextAlign.start,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 18,
              height: 1.4,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 16),

        TitleOfReminder(controller: _titleOfReminderController),
        const SizedBox(height: 10),

        DescriptionOfReminder(controller: _descriptionOfReminderController),
        const SizedBox(height: 16),

        CalendarOptionDropdown(
          title: 'Fecha',
          subtitle: _wheelPickerOfTimeController.formattedSelectedDate,
          icon: Icons.calendar_today_outlined,
          position: CalendarOptionDropdownPosition.top,
          expandedChild: Padding(
            padding: const EdgeInsets.all(16),
            child: WheelPickerOfTime(
              controller: _wheelPickerOfTimeController,
              mode: WheelPickerOfTimeMode.date,
              onSelectedDateTimeChanged: (_) => setState(() {}),
            ),
          ),
        ),
        CalendarOptionDropdown(
          title: 'Hora',
          subtitle: _hasTime
              ? _wheelPickerOfTimeController.formattedSelectedTime
              : 'Sin hora',
          icon: Icons.access_time_outlined,
          position: CalendarOptionDropdownPosition.bottom,
          expandedChild: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (widget.initialReminder != null &&
                    widget.initialReminder!.horaAviso == null)
                  SwitchListTile(
                    title: const Text('Definir hora'),
                    value: _hasTime,
                    onChanged: (value) => setState(() => _hasTime = value),
                  ),
                if (_hasTime)
                  WheelPickerOfTime(
                    controller: _wheelPickerOfTimeController,
                    mode: WheelPickerOfTimeMode.time,
                    onSelectedDateTimeChanged: (_) => setState(() {}),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        CalendarOptionDropdown(
          title: 'Repetir',
          subtitle: _selectedRepeatOption ?? 'Seleccioná una frecuencia',
          icon: Icons.repeat,
          expandedChild: _buildSelectableOptions(
            options: ContentOfReminderTimeAndDateValues.repeatOptions.keys,
            selectedOption: _selectedRepeatOption,
            onOptionSelected: (option) {
              setState(() => _selectedRepeatOption = option);
            },
          ),
        ),
        const SizedBox(height: 16),

        CalendarOptionDropdown(
          title: 'Notificación',
          subtitle: _selectedNotificationOption ?? 'Seleccioná cuándo avisarte',
          icon: Icons.notifications_outlined,
          expandedChild: _buildSelectableOptions(
            options: _notificationOptions.keys,
            selectedOption: _selectedNotificationOption,
            onOptionSelected: (option) {
              setState(() => _selectedNotificationOption = option);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSelectableOptions({
    required Iterable<String> options,
    required String? selectedOption,
    required ValueChanged<String> onOptionSelected,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: options.map((option) {
        return ButtonSelected(
          text: option,
          isSelected: option == selectedOption,
          onPressed: () => onOptionSelected(option),
        );
      }).toList(),
    );
  }
}
