import 'package:eco_ushuaia/features/calendar/domain/entities/calendarios.dart';
import 'package:eco_ushuaia/features/calendar/presentation/viewmodels/calendario_viewmodel.dart';
import 'package:eco_ushuaia/features/calendar/presentation/viewmodels/categoria_noticias_viewmodel.dart';
import 'package:eco_ushuaia/features/calendar/presentation/viewmodels/recordatorio_personal_viewmodel.dart';
import 'package:eco_ushuaia/features/news/presentation/widgets/items_novedades.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CustomNovedades extends StatefulWidget {
  final ValueChanged<Calendarios> expand;

  const CustomNovedades({super.key, required this.expand});

  @override
  State<CustomNovedades> createState() => _CustomNovedadesState();
}

class _CustomNovedadesState extends State<CustomNovedades> {
  late final ScrollController _scrollController;
  bool _showJumpTop = false;
  String? _lastScrollTarget;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScrollChange);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScrollChange)
      ..dispose();
    super.dispose();
  }

  void _onScrollChange() {
    final show = _scrollController.offset > 100;
    if (show != _showJumpTop) {
      setState(() => _showJumpTop = show);
    }
  }

  Future<void> _jumpToTop() async {
    try {
      await _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final calVm = context.watch<CalendarioViewmodel>();
    final catsVm = context.watch<CategoriaNoticiasViewmodel>();
    final reminders = context.watch<RecordatorioPersonalViewModel>();

    final DateTime? selectedDay = calVm.selectedDay;
    final String scrollTarget = selectedDay != null
        ? 'day:${selectedDay.toIso8601String()}'
        : 'month:${calVm.visibleMonth.year}-${calVm.visibleMonth.month}';
    if (_lastScrollTarget != scrollTarget) {
      _lastScrollTarget = scrollTarget;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(0);
        }
      });
    }
    final List<Calendarios> baseData = selectedDay != null
        ? calVm.eventsOf(selectedDay)
        : calVm.eventsInMonth(calVm.visibleMonth);
    final selectedIds = catsVm.selectedIds;

    final List<Calendarios> data = selectedIds.isEmpty
        ? <Calendarios>[]
        : baseData
              .where((event) => selectedIds.contains(event.categoriaNoticiaId))
              .toList();

    final personal = reminders.occurrences(calVm.visibleMonth, selectedDay).toList();

    return Stack(
      children: [
        ClipRRect(
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.only(top: 12),
            children: [
              if (reminders.loadFailed)
                TextButton(
                  onPressed: reminders.load,
                  child: const Text('Reintentar cargar los recordatorios'),
                ),
              if (selectedDay == null || data.isNotEmpty || personal.isNotEmpty)
                ItemsNovedades(
                  listaNovedades: data,
                  recordatorios: personal,
                  expand: widget.expand,
                ),
            ],
          ),
        ),
        if (_showJumpTop)
          Positioned(
            right: 16,
            bottom: 10,
            child: FloatingActionButton(
              backgroundColor: const Color.fromRGBO(0, 0, 0, 0.8),
              mini: true,
              onPressed: _jumpToTop,
              child: const Icon(
                Icons.keyboard_arrow_up,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
      ],
    );
  }
}
