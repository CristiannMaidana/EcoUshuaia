import 'package:eco_ushuaia/core/theme/colors.dart';
import 'package:eco_ushuaia/core/ui/widgets/barra_agarre.dart';
import 'package:eco_ushuaia/core/ui/widgets/sheet_generic.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/circle_icon.dart';
import 'package:eco_ushuaia/features/map/domain/entities/contenedor.dart';
import 'package:eco_ushuaia/features/map/presentation/viewmodels/usuario_contenedores_favoritos_viewmodel.dart';
import 'package:eco_ushuaia/features/map/presentation/widgets/carta_detalles_recientes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SheetForShowAllTheFavoritesContainers extends SheetGeneric {
  final Future<void> Function(Contenedor contenedor) goToContainer;
  final Future<void> Function() showFavoritesOnMap;
  final Future<void> Function() createAvailabilityReminder;

  const SheetForShowAllTheFavoritesContainers({
    super.key,
    super.initialSheetSize = 0.00,
    super.minSheetSize = 0.00,
    super.maxSheetSize = 0.93,
    required this.goToContainer,
    required this.showFavoritesOnMap,
    required this.createAvailabilityReminder,
  });

  @override
  State<SheetForShowAllTheFavoritesContainers> createState() => SheetForShowAllTheFavoritesContainersState();
}

class SheetForShowAllTheFavoritesContainersState extends SheetGenericState<SheetForShowAllTheFavoritesContainers> {
  static final _code = RegExp(r'Z\s*(\d+)\s*-\s*(\d+)', caseSensitive: false);
  bool _byZone = false;
  List<Contenedor>? _source;
  List<Contenedor>? _recent;
  List<Contenedor>? _zoned;

  void _toggleOrder() {
    setState(() => _byZone = !_byZone);
  }

  List<Contenedor> _orderedFavorites(UsuarioContenedoresFavoritosViewModel vm) {
    // El viewmodel reemplaza la lista cuando cambia un favorito.
    if (!identical(_source, vm.favoritos)) {
      _source = vm.favoritos;
      _recent = _zoned = null;
    }
    if (_byZone) return _zoned ??= _sortByZone(vm.favoritos);
    int registration(Contenedor c) =>
        vm.favoritoRelacionIdByContenedorId(c.idContenedor) ?? 0;
    return _recent ??= (vm.favoritos.toList()
      ..sort((a, b) => registration(b).compareTo(registration(a))));
  }

  List<Contenedor> _sortByZone(List<Contenedor> favorites) {
    final entries = favorites.map((c) {
      final match = _code.firstMatch(c.nombreContenedor ?? '');
      return (
        container: c,
        zone: int.tryParse(match?[1] ?? '') ?? c.idZona,
        number: int.tryParse(match?[2] ?? '') ?? c.idContenedor,
      );
    }).toList();
    entries.sort((a, b) {
      if (a.zone != b.zone) {
        if (a.zone == null) return 1;
        if (b.zone == null) return -1;
        return a.zone!.compareTo(b.zone!);
      }
      final number = a.number.compareTo(b.number);
      if (number != 0) return number;
      return a.container.idContenedor.compareTo(b.container.idContenedor);
    });
    return entries.map((entry) => entry.container).toList(growable: false);
  }

  @override
  Widget headerOfSheet(BuildContext context) {
    final favoritos = context.watch<UsuarioContenedoresFavoritosViewModel>().favoritos;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
      child: Column(
        children: [
          const BarraAgarre(),
          const SizedBox(height: 8),
          
          // Header row with title and close button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Favoritos',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              CircleIcon(icon: Icons.close, onPressed: collapseSheet),
            ],
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text('${favoritos.length} contenedores',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton(
                onPressed: _toggleOrder,
                child: Row(
                  children: [
                    Text('Ordenar',
                      style: Theme.of(context,).textTheme.bodyLarge?.copyWith(
                        color: camarone600,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    
                    const SizedBox(width: 4),
                    const Icon(Icons.swap_vert, color: camarone600, size: 25),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget bodyOfSheet(BuildContext context, ScrollController scrollController) {
    final vmFavoritos = context.watch<UsuarioContenedoresFavoritosViewModel>();
    final favoritos = _orderedFavorites(vmFavoritos);

    final body = Expanded(
      child: SingleChildScrollView(
        controller: scrollController,
        child: Padding(
          padding: const EdgeInsetsGeometry.fromLTRB(22, 8, 22, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              favoritos.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(10),
                      child: Text('No hay contenedores guardados'),
                    )
                  : Column(
                      children: favoritos.map(
                            (contenedor) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: CartaDetallesRecientes(
                                contenedor: contenedor,
                                deleteFavorito: () =>
                                    vmFavoritos.removeFavoritoById(
                                      contenedor.idContenedor,
                                    ),
                                ir: widget.goToContainer,
                              ),
                            ),
                          ).toList(growable: false),
                    ),
            ],
          ),
        ),
      ),
    );

    final footer = _buildFavoritesFooter();
    return Expanded(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [
              body,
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

  Widget _buildFavoritesFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: widget.createAvailabilityReminder,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.notifications_none_outlined, size: 20),
                  const SizedBox(width: 10),
                  const Flexible(
                    child: Text(
                      'Crear aviso de disponibilidad',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget.showFavoritesOnMap,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.map_outlined, color: Colors.white, size: 20),
                  SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      'Ver favoritos en el mapa',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
