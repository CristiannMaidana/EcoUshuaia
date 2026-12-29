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

  const SheetForShowAllTheFavoritesContainers({
    super.key,
    super.initialSheetSize = 0.00,
    super.minSheetSize = 0.00,
    super.maxSheetSize = 0.93,
    required this.goToContainer,
  });

  @override
  State<SheetForShowAllTheFavoritesContainers> createState() => SheetForShowAllTheFavoritesContainersState();
}

class SheetForShowAllTheFavoritesContainersState extends SheetGenericState<SheetForShowAllTheFavoritesContainers> {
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
                onPressed: () {},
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
    final favoritos = vmFavoritos.favoritos;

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
              onPressed: collapseSheet,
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
              onPressed: collapseSheet,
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
