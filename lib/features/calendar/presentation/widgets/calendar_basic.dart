import 'package:eco_ushuaia/features/calendar/domain/entities/calendarios.dart';
import 'package:eco_ushuaia/features/calendar/presentation/viewmodels/calendario_viewmodel.dart';
import 'package:eco_ushuaia/features/calendar/presentation/viewmodels/categoria_noticias_viewmodel.dart';
import 'package:eco_ushuaia/features/calendar/presentation/viewmodels/recordatorio_personal_viewmodel.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/calendar.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/calendar_header.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class CalendarioWidget extends StatefulWidget {
  const CalendarioWidget({
    super.key, 
    this.onDaySelectedOpenSheet, 
    this.onDaySelectedCloseSheet
  });

  final VoidCallback? onDaySelectedOpenSheet;
  final VoidCallback? onDaySelectedCloseSheet;

  @override
  State<CalendarioWidget> createState() => CalendarioWidgetState();
}

class CalendarioWidgetState extends State<CalendarioWidget> {
  CalendarFormat _format = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  final DateTime _firstDay = DateTime.utc(2024, 1, 1);
  final DateTime _lastDay = DateTime.utc(DateTime.now().year + 1, 12, 31);

  void goToday() {
    setState(() {
      _focusedDay = DateTime.now();
      _selectedDay = null;
    });
    final vm = context.read<CalendarioViewmodel>();
    vm.setVisibleMonth(_focusedDay);
    vm.setSelectedDay(null);
  }

  void selectDay(DateTime day) {
    final selected = DateTime(day.year, day.month, day.day);
    setState(() {
      _focusedDay = selected;
      _selectedDay = selected;
    });
    final vm = context.read<CalendarioViewmodel>();
    vm.setVisibleMonth(selected);
    vm.setSelectedDay(selected);
  }

  void _goPrevMonth() {
    if (_isMonthDisabled(_focusedDay.year, _focusedDay.month - 1)) return;
    setState(() => _focusedDay = DateTime(_focusedDay.year, _focusedDay.month - 1, 1));
    context.read<CalendarioViewmodel>().setSelectedDay(null);
    context.read<CalendarioViewmodel>().setVisibleMonth(_focusedDay);
  }

  void _goNextMonth() {
    if (_isMonthDisabled(_focusedDay.year, _focusedDay.month + 1)) return;
    setState(() => _focusedDay = DateTime(_focusedDay.year, _focusedDay.month + 1, 1));
    context.read<CalendarioViewmodel>().setSelectedDay(null);
    context.read<CalendarioViewmodel>().setVisibleMonth(_focusedDay);
  }

  bool _isMonthDisabled(int year, int month) {
    final firstOfMonth = DateTime(year, month, 1);
    final lastOfMonth  = DateTime(year, month + 1, 0);
    return lastOfMonth.isBefore(_firstDay) || firstOfMonth.isAfter(_lastDay);
  }

  // Devuelve los eventos del día, filtrados por categorías seleccionadas
  List<Calendarios> _eventsOfFiltered(BuildContext context, DateTime day) {
    final calVm  = context.read<CalendarioViewmodel>();
    final catsVm = context.read<CategoriaNoticiasViewmodel>();

    final allEvents   = calVm.eventsOf(day);
    final selectedIds = catsVm.selectedIds;

    // Si no hay seleccionadas, nada
    if (selectedIds.isEmpty) return [];

    return allEvents
        .where((e) => selectedIds.contains(e.categoriaNoticiaId))
        .toList();
  }

  bool _hasEventsFiltered(BuildContext context, DateTime day) {
    return _eventsOfFiltered(context, day).isNotEmpty ||
        context.read<RecordatorioPersonalViewModel>().remindersOf(day).isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final _      = context.watch<CategoriaNoticiasViewmodel>(); // Sirve para rebuild

    final titulo = DateFormat.yMMMM(locale).format(_focusedDay);
    
    return Column(
      children: [
        CalendarHeader(
          title: titulo,
          visibleYear: _focusedDay.year,
          isMonthDisabled: _isMonthDisabled,
          onMonthSelected: (month) {
            setState(() {
              _focusedDay = month;
              _selectedDay = null;
            });
            final vm = context.read<CalendarioViewmodel>();
            vm.setVisibleMonth(month);
            vm.setSelectedDay(null);
          },
          onToday: goToday,
          onPrev: _goPrevMonth,
          onNext: _goNextMonth,
          onNotifications: () {
            // TODO: acción de notificaciones
          },
        ),

        Expanded(
          child: Calendar(
            firstDay: _firstDay,
            lastDay: _lastDay,
            focusedDay: _focusedDay,
            selectedDay: _selectedDay,
            format: _format,
            rowHeight: 50,
            headerVisible: false,
            onDaySelected: (sel, foc) {
              final hasEvents = _hasEventsFiltered(context, sel);
              setState(() {
                _selectedDay = sel;
                _focusedDay = foc;
              });
              context.read<CalendarioViewmodel>().setSelectedDay(sel);
              if (hasEvents) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  widget.onDaySelectedOpenSheet?.call();
                });
              }
            },
            onPageChanged: (foc) {
              _focusedDay = foc;
              final vm = context.read<CalendarioViewmodel>();
              final selected = vm.selectedDay;
              if (selected != null &&
                  (selected.year != foc.year || selected.month != foc.month)) {
                _selectedDay = null;
                vm.setSelectedDay(null);
              }
              vm.setVisibleMonth(foc);
            },
            onFormatChanged: (fmt) {
              if (_format != fmt) setState(() => _format = fmt);
            },
            eventLoader: (day) => _eventsOfFiltered(context, day),
            hasEvents:  (day) => _hasEventsFiltered(context, day),
          ),
        ),
      ],
    );
  }
}
