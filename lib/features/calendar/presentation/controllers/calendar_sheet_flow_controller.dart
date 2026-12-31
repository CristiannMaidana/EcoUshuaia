import 'package:eco_ushuaia/features/calendar/domain/entities/recordatorio_personal.dart';

import 'sheet_flow_navigation_controller.dart';

enum CalendarSheetDestination { reminderDetails, reminderEdit }

class CalendarSheetFlowController
    extends SheetFlowNavigationController<CalendarSheetDestination> {
  ({RecordatorioPersonal reminder, DateTime date})? _details;

  void startReminderDetails(RecordatorioPersonal reminder, DateTime date) {
    _details = (reminder: reminder, date: date);
    resetTo(CalendarSheetDestination.reminderDetails);
  }

  void openEditFromDetails() {
    if (current == CalendarSheetDestination.reminderDetails) {
      push(CalendarSheetDestination.reminderEdit);
    }
  }

  ({RecordatorioPersonal reminder, DateTime date})? cancelEdit() {
    if (current != CalendarSheetDestination.reminderEdit) return null;
    return pop() == CalendarSheetDestination.reminderDetails ? _details : null;
  }

  void finishEdit() {
    clear();
    _details = null;
  }
}
