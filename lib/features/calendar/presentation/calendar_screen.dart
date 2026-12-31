import 'package:eco_ushuaia/features/calendar/domain/entities/calendarios.dart';
import 'package:eco_ushuaia/features/calendar/domain/entities/recordatorio_personal.dart';
import 'package:eco_ushuaia/features/calendar/presentation/controllers/calendar_sheet_flow_controller.dart';
import 'package:eco_ushuaia/features/calendar/presentation/viewmodels/calendario_viewmodel.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/calendar_basic.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/detail_news.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/drag_sheet_container.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/news_category_dropdown.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/sheets/sheet_create_reminder.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/sheets/sheet_details_of_reminder.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/sheets/sheet_of_edit_reminder.dart';
import 'package:eco_ushuaia/features/news/presentation/widgets/list_news.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class CalenderScreen extends StatefulWidget {
  final Calendarios? initialNews;

  const CalenderScreen({super.key, this.initialNews});

  @override
  State<CalenderScreen> createState() => _CalenderScreenState();
}

class _CalenderScreenState extends State<CalenderScreen> {
  final GlobalKey<CalendarioWidgetState> _calendarKey = GlobalKey<CalendarioWidgetState>();
  final GlobalKey<DragSheetContainerState> _sheetKey = GlobalKey<DragSheetContainerState>();
  final GlobalKey<SheetCreateReminderState> _sheetCreateReminderKey = GlobalKey<SheetCreateReminderState>();
  final GlobalKey<SheetOfEditReminderState> _sheetEditReminderKey = GlobalKey<SheetOfEditReminderState>();
  final _sheetDetailsOfReminderKey = GlobalKey<SheetDetailsOfReminderState>();
  final _calendarSheetFlow = CalendarSheetFlowController();

  Calendarios? _selectedCal;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final initialNews = widget.initialNews;
      if (initialNews == null) return;
      _calendarKey.currentState?.selectDay(initialNews.fecha);
      _onNovedadTap(initialNews);
    });
  }

  void _onNovedadTap(Calendarios c) {
    setState(() => _selectedCal = c);
    _sheetKey.currentState?.expand();
  }

  void _openPersonalReminderDetails(RecordatorioPersonal reminder, DateTime date) {
    _calendarSheetFlow.startReminderDetails(reminder, date);
    _sheetDetailsOfReminderKey.currentState?.showReminder(reminder, date);
  }

  void _openPersonalReminderEdit(RecordatorioPersonal reminder) {
    _calendarSheetFlow.openEditFromDetails();
    _sheetEditReminderKey.currentState?.showReminder(reminder);
  }

  void _returnToPersonalReminderDetails() {
    final details = _calendarSheetFlow.cancelEdit();
    if (details == null) return;
    _sheetDetailsOfReminderKey.currentState?.showReminder(
      details.reminder,
      details.date,
    );
  }

  void _closeSheet() {
    _sheetKey.currentState?.collapse();
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final String fechaHoy = DateFormat(
      "d 'de' MMMM 'de' y",
      locale,
    ).format(DateTime.now());
    final calendarioVm = context.watch<CalendarioViewmodel>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (calendarioVm.consumeFavoriteContainerReminder()) {
        _sheetCreateReminderKey.currentState?.expandForFavoriteContainers();
        return;
      }
      final pendingNews = calendarioVm.consumePendingOpenedNews();
      if (pendingNews == null) return;
      _calendarKey.currentState?.selectDay(pendingNews.fecha);
      _onNovedadTap(pendingNews);
    });
    final visibleMonth = calendarioVm.visibleMonth;
    final selectedDay = calendarioVm.selectedDay;
    final firstDayOfMonth = DateTime(visibleMonth.year, visibleMonth.month, 1);
    final daysInMonth = DateTime(
      visibleMonth.year,
      visibleMonth.month + 1,
      0,
    ).day;
    final leadingDays = firstDayOfMonth.weekday - DateTime.monday;
    final weekRows = ((leadingDays + daysInMonth) / 7).ceil();
    final calendarHeight = (85 + (weekRows * 50));
    final bool showSelectedDay =
        selectedDay != null &&
        selectedDay.year == visibleMonth.year &&
        selectedDay.month == visibleMonth.month;
    final String newsHeaderText = showSelectedDay
        ? DateFormat('d MMMM', locale).format(selectedDay)
        : DateFormat('MMMM', locale).format(visibleMonth);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                // AppBar
                SizedBox(
                  child: AppBar(
                    primary: false,
                    scrolledUnderElevation: 0,
                    title: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Calendario',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(fechaHoy,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ),
                    actions: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 15,
                        ),
                        child: Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(color: Color(0xFFE7EFE5), width: 1),
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.add,
                                  color: Colors.black,
                                  size: 22,
                                ),
                                onPressed: () => _sheetCreateReminderKey.currentState?.expandSheet(),
                              ),
                            ),
                            const SizedBox(width: 10),
                            NewsCategoryDropdown(
                              buttonBuilder: (toggle) => Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: Color(0xFFE7EFE5),
                                    width: 1,
                                  ),
                                ),
                                child: IconButton(
                                  icon: const Icon(Icons.edit_calendar_sharp),
                                  onPressed: toggle,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(color: Color(0xFFE7EFE5), width: 1),
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.notifications),
                                onPressed: () {},
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                //Body
                Expanded(
                  child: Column(
                    children: [
                      //Calendar
                      AnimatedContainer(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 20,
                        ),
                        height: calendarHeight.toDouble(),
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: Color(0xFFFCFEFC),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: Color(0xFFE7EFE5), width: 1),
                        ),
                        child: CalendarioWidget(key: _calendarKey),
                      ),

                      //Texto noticias
                      Padding(
                        padding: const EdgeInsets.only(left: 15),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Noticias de: $newsHeaderText',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),

                            // Boton "Hoy"
                            SafeArea(
                              child: Container(
                                margin: const EdgeInsets.only(right: 15),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: Color(0xFFE7EFE5),
                                    width: 1,
                                  ),
                                ),
                                child: TextButton(
                                  onPressed: () {
                                    _calendarKey.currentState?.goToday();
                                    context
                                        .read<CalendarioViewmodel>()
                                        .setSelectedDay(DateTime.now());
                                  },
                                  child: Text('Hoy',
                                    style: Theme.of(context).textTheme.labelMedium,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      //News list
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(15, 0, 15, 3),
                          child: Provider<void Function(RecordatorioPersonal, DateTime)>.value(
                            value: _openPersonalReminderDetails,
                            child: CustomNovedades(expand: _onNovedadTap),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            //Sheet de detalle de noticia
            DragSheetContainer(
              key: _sheetKey,
              child: DetailNews(
                newCalendar: _selectedCal,
                onClose: _closeSheet,
              ),
            ),

            SheetOfEditReminder(
              key: _sheetEditReminderKey,
              onDateChanged: (date) => _calendarKey.currentState?.selectDay(date),
              onCancel: _returnToPersonalReminderDetails,
              onSaved: _calendarSheetFlow.finishEdit,
            ),

            SheetDetailsOfReminder(
              key: _sheetDetailsOfReminderKey,
              onEdit: _openPersonalReminderEdit,
            ),

            SheetCreateReminder(
              key: _sheetCreateReminderKey,
            ),
          ],
        ),
      ),
    );
  }
}
