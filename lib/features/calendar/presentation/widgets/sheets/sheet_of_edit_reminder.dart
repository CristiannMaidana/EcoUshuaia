import 'package:eco_ushuaia/core/ui/widgets/barra_agarre.dart';
import 'package:eco_ushuaia/core/ui/widgets/sheet_generic.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/circle_icon.dart';
import 'package:flutter/material.dart';

class SheetOfEditReminder extends SheetGeneric {
  const SheetOfEditReminder({
    super.key,
    super.initialSheetSize = 0.00,
    super.minSheetSize = 0.00,
    super.maxSheetSize = 0.95,
  });

  @override
  State<SheetOfEditReminder> createState() => SheetOfEditReminderState();
}

class SheetOfEditReminderState extends SheetGenericState<SheetOfEditReminder> {
  @override
  Widget headerOfSheet(BuildContext context) {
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
                    Text('Editar recordatorio',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold
                      )
                    ),
                    Text('Personalizá los detalles de tu recordatorio.', 
                      style: Theme.of(context).textTheme.labelLarge
                    ),
                  ],
                ),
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
    return Expanded(
      child: SingleChildScrollView(
        controller: scrollController,
      ),
    );
  }

  @override
  Widget footerOfSheet(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
      child: Row(
        children: [
          OutlinedButton(
            onPressed: collapseSheet,
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.grey[400]!, width: 1),
            ),
            child: Text('Cancelar', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.black)),
          ),
          ElevatedButton(
            onPressed: () {
              //TODO: create the post for the reminder
              collapseSheet();
            },
            child: Text('Crear recordatorio', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
