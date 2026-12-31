import 'package:eco_ushuaia/core/ui/widgets/barra_agarre.dart';
import 'package:eco_ushuaia/core/ui/widgets/sheet_generic.dart';
import 'package:eco_ushuaia/features/calendar/domain/entities/recordatorio_personal.dart';
import 'package:eco_ushuaia/features/calendar/presentation/viewmodels/recordatorio_personal_viewmodel.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/circle_icon.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/widgets_of_reminder/content_of_reminder_time_and_date.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SheetOfEditReminder extends SheetGeneric {
  const SheetOfEditReminder({
    super.key,
    required this.onDateChanged,
    this.onCancel,
    this.onSaved,
    super.initialSheetSize = 0.00,
    super.minSheetSize = 0.00,
    super.maxSheetSize = 0.84,

  });

  final ValueChanged<DateTime> onDateChanged;
  final VoidCallback? onCancel;
  final VoidCallback? onSaved;

  @override
  State<SheetOfEditReminder> createState() => SheetOfEditReminderState();
}

class SheetOfEditReminderState extends SheetGenericState<SheetOfEditReminder> {
  final _personalKey = GlobalKey<ContentOfReminderTimeAndDateState>();
  RecordatorioPersonal? _reminder;
  bool _saving = false;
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

  Future<void> showReminder(RecordatorioPersonal reminder) {
    setState(() => _reminder = reminder);
    return expandSheet();
  }

  @override
  void onSheetChanged() {
    super.onSheetChanged();
    if (!isExpandedSheet()) _reminder = null;
  }

  Future<void> _cancel() async {
    if (_saving || _isClosing || !isExpandedSheet()) return;
    await collapseSheet();
    if (mounted && !isExpandedSheet()) widget.onCancel?.call();
  }

  Future<void> _save() async {
    final original = _reminder;
    final form = _personalKey.currentState;
    final reminders = context.read<RecordatorioPersonalViewModel>();
    if (original == null || form == null || _saving || reminders.loading) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final values = form.reminderValues;
    final saved = await reminders.update(
      original: original,
      titulo: values.reminderTitle,
      descripcion: values.reminderDescription,
      fechaHora: values.selectedDateTime,
      hasTime: values.hasTime,
      frecuencia: values.frecuencia,
      avisoPrevioMinutos: values.avisoPrevioMinutos,
    );
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    if (saved == null) {
      setState(() => _saving = false);
      final error = reminders.error;
      if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    if (!DateUtils.isSameDay(original.fechaInicio, saved.fechaInicio)) {
      widget.onDateChanged(saved.fechaInicio);
    }
    widget.onSaved?.call();
    await collapseSheet();
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return AbsorbPointer(absorbing: _saving, child: super.build(context));
  }

  @override
  Widget headerOfSheet(BuildContext context) {
    final frequency = _reminder?.frecuencia ?? FrecuenciaRecordatorio.ninguna;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
      child: Column(
        children: [
          BarraAgarre(),
          const SizedBox(height: 8),

          // Header row with title and close button
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Editar recordatorio',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      frequency == FrecuenciaRecordatorio.ninguna
                          ? 'Personalizá los detalles de tu recordatorio.'
                          : 'Los cambios se aplican a todas las repeticiones.',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ],
                ),
              ),
              CircleIcon(icon: Icons.close, onPressed: _cancel),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget bodyOfSheet(BuildContext context, ScrollController scrollController) {
    return Expanded(
      child: SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: _reminder == null
            ? null
            : ContentOfReminderTimeAndDate(
                key: _personalKey,
                initialReminder: _reminder,
              ),
      ),
    );
  }

  @override
  Widget? footerOfSheet(BuildContext context) {
    if (!isExpandedSheet() || draggableControllerOfSheet.size < snapMidpoint) {
      return null;
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _saving ? null : _cancel,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.grey[400]!, width: 1),
              ),
              child: const Text('Cancelar'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Guardando…' : 'Guardar'),
            ),
          ),
        ],
      ),
    );
  }
}
