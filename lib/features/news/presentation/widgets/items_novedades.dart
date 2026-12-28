import 'package:eco_ushuaia/core/theme/colors.dart';
import 'package:eco_ushuaia/features/calendar/domain/entities/calendarios.dart';
import 'package:eco_ushuaia/features/calendar/domain/entities/recordatorio_personal.dart';
import 'package:eco_ushuaia/features/calendar/presentation/viewmodels/categoria_noticias_viewmodel.dart';
import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ItemsNovedades extends StatefulWidget{
  final List<Calendarios> listaNovedades;
  final List<({DateTime fecha, RecordatorioPersonal reminder})> recordatorios;
  final ValueChanged<Calendarios> expand;

  const ItemsNovedades({
    super.key,
    required this.listaNovedades,
    this.recordatorios = const [],
    required this.expand,
  });

  @override
  State<ItemsNovedades> createState() => _ItemsNovedadesState();
}

class _ItemsNovedadesState extends State<ItemsNovedades> with SingleTickerProviderStateMixin{

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final catsVm = context.watch<CategoriaNoticiasViewmodel>();
    final openReminder = context.read<void Function(RecordatorioPersonal, DateTime)?>();
    final entries = <({DateTime fecha, Duration? hora, String titulo, Calendarios? noticia, VoidCallback? onTap})>[
      for (final n in widget.listaNovedades)
        (fecha: n.fecha, hora: n.hora, titulo: n.titulo, noticia: n, onTap: () => widget.expand(n)),
      for (final item in widget.recordatorios)
        (
          fecha: item.fecha,
          hora: item.reminder.horaAviso,
          titulo: item.reminder.titulo,
          noticia: null,
          onTap: openReminder == null ? null : () => openReminder(item.reminder, item.fecha),
        ),
    ];
    if (widget.recordatorios.isNotEmpty) {
      entries.sort((a, b) {
        final date = a.fecha.compareTo(b.fecha);
        if (date != 0) return date;
        return (a.hora ?? Duration.zero).compareTo(b.hora ?? Duration.zero);
      });
    }

    return Column(
      children: [
        ...List.generate(entries.length, (index) {
          final n = entries[index];
          final noticia = n.noticia;
          final mes = DateFormat.MMM(locale).format(n.fecha);
          final dia = n.fecha.day.toString().padLeft(2, '0');
          final time = n.hora;
          final hora = time == null
              ? 'Sin hora'
              : '${time.inHours.toString().padLeft(2, '0')}:${(time.inMinutes % 60).toString().padLeft(2, '0')}';
          final colorCategoria = noticia == null
              ? colorRecordatorioPersonal
              : catsVm.colorFor(noticia.categoriaNoticiaId) ?? camarone600;
      
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: GestureDetector(
                  onTap: n.onTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(16)),
                      border: Border.all(width: .3, color: Colors.grey[300]!)
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 4,
                          height: 52,
                          decoration: BoxDecoration(
                            color: colorCategoria,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(n.titulo.toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.labelMedium,
                                    ),
                                    Text(hora, style: Theme.of(context).textTheme.bodyMedium),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Mouth day and icon
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('$mes $dia',
                                    style: Theme.of(context).textTheme.bodyMedium
                                  ),
                                  const SizedBox(width: 20),
                                  if (noticia == null)
                                    const Icon(Icons.notifications_outlined,
                                      size: 20,
                                      color: colorRecordatorioPersonal,
                                      semanticLabel: 'Recordatorio personal',
                                    )
                                  else
                                    Icon(Icons.arrow_forward_ios,
                                      size: 16,
                                      color: Colors.black,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ]
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ],
    );
  }
}
