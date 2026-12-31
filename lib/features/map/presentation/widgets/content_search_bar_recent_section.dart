import 'package:eco_ushuaia/core/theme/colors.dart';
import 'package:eco_ushuaia/features/map/domain/entities/place_location.dart';
import 'package:eco_ushuaia/features/map/presentation/viewmodels/map_search_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ContentSearchBarRecentSection extends StatefulWidget {
  const ContentSearchBarRecentSection({super.key, required this.onSelected});

  final ValueChanged<PlaceLocation> onSelected;

  @override
  State<ContentSearchBarRecentSection> createState() =>
      _ContentSearchBarRecentSectionState();
}

class _ContentSearchBarRecentSectionState
    extends State<ContentSearchBarRecentSection> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final recent = context.select(
      (MapSearchViewModel vm) => vm.recentAddresses,
    );
    return Padding(
      padding: EdgeInsetsGeometry.symmetric(vertical: 10, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Búsquedas recientes',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              if (recent.length > 3)
                TextButton(
                  onPressed: () => setState(() => _showAll = !_showAll),
                  child: Text(
                    _showAll ? 'Ver menos' : 'Ver todas',
                    style: Theme.of(
                      context,
                    ).textTheme.labelLarge?.copyWith(color: camarone700),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (recent.isEmpty)
            Text(
              'No hay direcciones recientes',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          for (final place in _showAll ? recent : recent.take(3))
            _RecentAddressTile(
              street: place.address!,
              onTap: () {
                if (_showAll) setState(() => _showAll = false);
                widget.onSelected(place);
              },
            ),
        ],
      ),
    );
  }
}

class _RecentAddressTile extends StatelessWidget {
  const _RecentAddressTile({required this.street, required this.onTap});

  final String street;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.shade300),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onTap,
          leading: const Icon(Icons.history, color: camarone700),
          title: Text(street, maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: const Icon(Icons.arrow_forward, color: camarone700),
        ),
      ),
    );
  }
}
