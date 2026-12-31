import 'package:eco_ushuaia/core/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'floating_dropdown.dart';

class MonthDropdown extends StatelessWidget {
  const MonthDropdown({
    super.key,
    required this.visibleYear,
    required this.isMonthDisabled,
    required this.onMonthSelected,
    required this.onToday,
    required this.buttonBuilder,
  });

  final int visibleYear;
  final bool Function(int year, int month) isMonthDisabled;
  final ValueChanged<DateTime> onMonthSelected;
  final VoidCallback onToday;
  final Widget Function(VoidCallback toggle) buttonBuilder;

  @override
  Widget build(BuildContext context) {
    return FloatingDropdown(
      buttonBuilder: buttonBuilder,
      menuBuilder: (_) => _MonthMenu(dropdown: this),
    );
  }
}

class _MonthMenu extends StatefulWidget {
  const _MonthMenu({required this.dropdown});
  final MonthDropdown dropdown;

  @override
  State<_MonthMenu> createState() => _MonthMenuState();
}

class _MonthMenuState extends State<_MonthMenu> {
  late int year = widget.dropdown.visibleYear;

  @override
  Widget build(BuildContext context) {
    final format = DateFormat.MMM(Localizations.localeOf(context).toString());
    final menu = MenuController.maybeOf(context);
    final style = OutlinedButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      side: const BorderSide(width: .5, color: Colors.grey),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      textStyle: Theme.of(context).textTheme.labelMedium,
    );

    return FloatingDropdownContent(
      headerVerticalPadding: 0,
      header: Row(
        children: [
          IconButton(
            tooltip: 'Año anterior',
            onPressed: () => setState(() => year--),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Text(
              '$year',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            tooltip: 'Año siguiente',
            onPressed: () => setState(() => year++),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      body: Column(
        spacing: 5,
        children: [
          for (var start = 1; start <= 12; start += 3)
            Row(
              spacing: 8,
              children: [
                for (var month = start; month < start + 3; month++)
                  Expanded(
                    child: OutlinedButton(
                      style: style,
                      onPressed: widget.dropdown.isMonthDisabled(year, month)
                          ? null
                          : () {
                              menu?.close();
                              widget.dropdown.onMonthSelected(
                                DateTime(year, month),
                              );
                            },
                      child: Text(
                        format.format(DateTime(year, month)).toUpperCase(),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
      footer: Center(
        child: TextButton.icon(
          icon: const Icon(Icons.calendar_today_outlined, color: camarone800),
          label: Text('Ir al mes actual', style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold, color: camarone800
          )),
          onPressed: () {
            menu?.close();
            widget.dropdown.onToday();
          },
        ),
      ),
    );
  }
}
