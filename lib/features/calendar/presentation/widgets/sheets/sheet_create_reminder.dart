import 'package:eco_ushuaia/core/theme/colors.dart';
import 'package:eco_ushuaia/core/ui/widgets/barra_agarre.dart';
import 'package:eco_ushuaia/core/ui/widgets/sheet_generic.dart';
import 'package:eco_ushuaia/features/calendar/presentation/viewmodels/recordatorio_personal_viewmodel.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/circle_icon.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/widgets_of_reminder/button_icon_show_text.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/widgets_of_reminder/content_of_reminder_container.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/widgets_of_reminder/content_of_reminder_time_and_date.dart';
import 'package:eco_ushuaia/features/shell/presentation/viewmodels/usuario_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

enum _ReminderCategory { personal, container, collection }

class SheetCreateReminder extends SheetGeneric {
  const SheetCreateReminder({
    super.key,
    super.initialSheetSize = 0.00,
    super.minSheetSize = 0.00,
    super.maxSheetSize = 0.99,
  });

  @override
  State<SheetCreateReminder> createState() => SheetCreateReminderState();
}

class SheetCreateReminderState extends SheetGenericState<SheetCreateReminder> {
  _ReminderCategory _selectedCategory = _ReminderCategory.personal;
  ContentOfReminderContainer _containerForm = const ContentOfReminderContainer();
  var _personalKey = GlobalKey<ContentOfReminderTimeAndDateState>();

  Future<void> _createPersonalReminder() async {
    final form = _personalKey.currentState;
    final reminders = context.read<RecordatorioPersonalViewModel>();
    if (form == null || reminders.loading) return;

    FocusScope.of(context).unfocus();
    final user = context.read<UsuarioViewModel>();
    if (!user.hasUsuario) {
      await user.load();
      if (!mounted || !form.mounted || !isExpandedSheet() || reminders.loading) {
        return;
      }
    }

    final values = form.reminderValues;
    final created = await reminders.create(
      idUsuario: user.usuario?.idUsuario,
      titulo: values.reminderTitle,
      descripcion: values.reminderDescription,
      fechaHora: values.selectedDateTime,
      frecuencia: values.frecuencia,
      avisoPrevioMinutos: values.avisoPrevioMinutos,
    );
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    if (created == null) {
      final error = reminders.error;
      if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    setState(() {
      _personalKey = GlobalKey<ContentOfReminderTimeAndDateState>();
    });
    collapseSheet();
    messenger.showSnackBar(const SnackBar(content: Text('Recordatorio creado.')));
  }

  @override
  Widget build(BuildContext context) {
    final saving =
        context.watch<RecordatorioPersonalViewModel?>()?.loading ?? false;
    return AbsorbPointer(absorbing: saving, child: super.build(context));
  }

  void _selectCategory(_ReminderCategory category) {
    if (_selectedCategory == category) return;
    setState(() => _selectedCategory = category);
  }

  @override
  Future<void> expandSheet() {
    _containerForm = const ContentOfReminderContainer();
    _selectCategory(_ReminderCategory.personal);
    return super.expandSheet();
  }

  Future<void> expandForFavoriteContainers() {
    setState(() {
      _selectedCategory = _ReminderCategory.container;
      _containerForm = ContentOfReminderContainer(
        key: UniqueKey(),
        forFavorites: true,
      );
    });
    return super.expandSheet();
  }

  @override
  Widget headerOfSheet(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BarraAgarre(),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nuevo recordatorio',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Elegí el tipo de recordatorio que querés crear.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: const Color(0xFF737985),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              CircleIcon(icon: Icons.close, onPressed: collapseSheet),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget bodyOfSheet(BuildContext context, ScrollController scrollController) {
    final body = Expanded(
      child: SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ButtonIconShowText(
                    icon: Icons.insert_drive_file_outlined,
                    text: 'Recordatorio personal',
                    isSelected: _selectedCategory == _ReminderCategory.personal,
                    onSelected: () async =>
                        _selectCategory(_ReminderCategory.personal),
                    selectedColor: verde500,
                  ),
                  const SizedBox(width: 12),
                  ButtonIconShowText(
                    icon: Icons.delete_outline,
                    text: 'Recordatorio de contenedor',
                    isSelected:
                        _selectedCategory == _ReminderCategory.container,
                    onSelected: () async =>
                        _selectCategory(_ReminderCategory.container),
                    selectedColor: verde500,
                  ),
                  const SizedBox(width: 12),
                  ButtonIconShowText(
                    icon: Icons.local_shipping_outlined,
                    text: 'Recordatorio de recolección',
                    isSelected:
                        _selectedCategory == _ReminderCategory.collection,
                    onSelected: () async =>
                        _selectCategory(_ReminderCategory.collection),
                    selectedColor: verde500,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            switch (_selectedCategory) {
              _ReminderCategory.personal =>
                ContentOfReminderTimeAndDate(key: _personalKey),
              _ReminderCategory.container => _containerForm,
              _ReminderCategory.collection => const _CollectionReminderNotice(),
            },
          ],
        ),
      ),
    );

    final footer = _buildReminderFooter(context);
    return Expanded(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [
              body,
              if (footer != null)
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: constraints.maxHeight),
                  child: SingleChildScrollView(
                    primary: false,
                    physics: const NeverScrollableScrollPhysics(),
                    child: footer,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget? footerOfSheet(BuildContext context) => null;

  Widget? _buildReminderFooter(BuildContext context) {
    if (_selectedCategory == _ReminderCategory.collection) return null;
    final personal = _selectedCategory == _ReminderCategory.personal;
    final loading =
        personal && (context.watch<UsuarioViewModel?>()?.loading ?? false);
    final saving = personal &&
        (context.watch<RecordatorioPersonalViewModel?>()?.loading ?? false);
    final onCreate = personal ? _createPersonalReminder : collapseSheet;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
      child: ElevatedButton(
        onPressed: loading || saving ? null : onCreate,
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 48),
        ),
        child: Text(saving ? 'Guardando…' : 'Crear recordatorio'),
      ),
    );
  }
}

class _CollectionReminderNotice extends StatelessWidget {
  const _CollectionReminderNotice();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            const Icon(
              Icons.local_shipping_outlined,
              size: 56,
              color: camarone700,
            ),
            const SizedBox(height: 16),
            Text(
              'Recordatorio de recolección',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'La configuración de avisos de recolección estará disponible próximamente.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
