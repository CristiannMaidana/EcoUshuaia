import 'package:flutter/material.dart';
import 'package:eco_ushuaia/core/theme/colors.dart';

enum MapStyle { Estandar, Satelite, Oscuro, Terreno }

class MapStylePicker extends StatelessWidget {
  final MapStyle? seleccionado;
  final ValueChanged<MapStyle>? onChanged;

  const MapStylePicker({super.key, required this.seleccionado, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.labelLarge;
    final labelSize = MediaQuery.textScalerOf(
      context,
    ).scale(labelStyle?.fontSize ?? 14);
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      mainAxisExtent: 88 + labelSize * (labelStyle?.height ?? 1.5),
      shrinkWrap: true,
      primary: false,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      children: [
        for (final (style, label, preview) in const [
          (MapStyle.Estandar, 'Estándar', 'standar'),
          (MapStyle.Satelite, 'Satélite', 'satelite'),
          (MapStyle.Oscuro, 'Oscuro', 'dark'),
          (MapStyle.Terreno, 'Terreno', 'outdoor'),
        ])
          Semantics(
            selected: style == seleccionado,
            inMutuallyExclusiveGroup: true,
            button: true,
            child: Material(
              color: Theme.of(context).colorScheme.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  width: 2,
                  color: style == seleccionado
                      ? camarone600
                      : Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: InkWell(
                onTap: onChanged == null ? null : () => onChanged!(style),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Ink.image(
                        image: AssetImage(
                          'assets/images/map_styles/mapbox-static-240x240-$preview.webp',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: labelStyle?.copyWith(
                          color: style == seleccionado
                              ? camarone800
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
