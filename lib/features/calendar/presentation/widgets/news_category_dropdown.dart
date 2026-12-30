import 'package:eco_ushuaia/core/theme/colors.dart';
import 'package:eco_ushuaia/core/utils/hex_color.dart';
import 'package:eco_ushuaia/features/calendar/presentation/viewmodels/categoria_noticias_viewmodel.dart';
import 'package:eco_ushuaia/features/calendar/presentation/widgets/floating_dropdown.dart';
import 'package:eco_ushuaia/features/map/presentation/viewmodels/button_filter_viewmodel.dart';
import 'package:eco_ushuaia/features/map/presentation/widgets/custom_button_filter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NewsCategoryDropdown extends StatelessWidget {
  const NewsCategoryDropdown({super.key, required this.buttonBuilder});

  final Widget Function(VoidCallback toggle) buttonBuilder;
  static const _filterType = 'categoria_noticias';

  void _selectCategories(
    ButtonFilterViewmodel draft,
    CategoriaNoticiasViewmodel categories,
    Set<int> ids,
  ) {
    draft.clean();
    for (final category in categories.items) {
      if (ids.contains(category.idCategoriaNoticias)) {
        draft.toggle(category.categoria, _filterType, [
          category.idCategoriaNoticias,
        ]);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FloatingDropdown(
      buttonBuilder: buttonBuilder,
      menuBuilder: (context) {
        final categories = context.watch<CategoriaNoticiasViewmodel>();
        return ChangeNotifierProvider(
          key: ValueKey(categories.loadedOnce),
          create: (_) {
            final draft = ButtonFilterViewmodel();
            _selectCategories(draft, categories, categories.selectedIds);
            return draft;
          },
          child: Consumer<ButtonFilterViewmodel>(
            builder: (context, draft, _) {
              final ids = draft.filtros[_filterType] ?? const <int>[];
              final ready = !categories.loading && categories.error == null;
              return FloatingDropdownContent(
                header: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Categorías de noticias',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    Text('${ids.length} de ${categories.items.length}', style: Theme.of(context).textTheme.labelLarge),
                  ],
                ),
                body: categories.loading
                    ? const Center(child: CircularProgressIndicator())
                    : categories.error != null
                    ? Text(categories.error!)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          for (final category in categories.items)
                            SizedBox(
                              width: double.infinity,
                              child: CustomButtonFilter(
                                label: category.categoria,
                                tipoDeBoton: _filterType,
                                idEntidades: [category.idCategoriaNoticias],
                                icon: Icon(
                                  Icons.circle,
                                  size: 12,
                                  color: category.colorHex.toColor(),
                                ),
                              ),
                            ),
                        ],
                      ),
                footer: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: TextButton(
                        onPressed: ready
                            ? () => _selectCategories(
                                draft,
                                categories,
                                categories.byId.keys.toSet(),
                              )
                            : null,
                        child: Text('Mostrar todas', style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold, color: camarone800
                          ),
                        ),
                      ),
                    ),
                    Flexible(
                      child: ElevatedButton(
                        onPressed: ready
                            ? () {
                                categories.applySelectedCategories(ids);
                                MenuController.maybeOf(context)?.close();
                              }
                            : null,
                        child: const Text('Listo'),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
