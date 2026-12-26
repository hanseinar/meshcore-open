import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../services/app_settings_service.dart';
import '../services/map_tile_cache_service.dart';
import '../theme/mesh_theme.dart';
import 'mesh_ui.dart';

/// App bar button that switches the map type for every map in the app.
class MapSourceButton extends StatelessWidget {
  const MapSourceButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.l10n.map_mapType,
      icon: const Icon(Icons.layers_outlined),
      onPressed: () => showMapSourceSheet(context),
    );
  }
}

/// The map types shown first; the rest fold away under "More maps".
const List<MapRasterSourcePreset> mainMapSources = [
  MapRasterSourcePreset.esriDarkGray,
  MapRasterSourcePreset.openTopoMap,
  MapRasterSourcePreset.osmStandard,
  MapRasterSourcePreset.esriWorldImagery,
];

/// Lists the map types and saves the one picked. Same setting as
/// App Settings → Raster Tile Source.
Future<void> showMapSourceSheet(BuildContext context) async {
  final settingsService = context.read<AppSettingsService>();
  final current = MapRasterSourcePreset.fromId(
    settingsService.settings.mapRasterSourceId,
  ).id;
  // A map picked from More maps stays on top with the main ones, so the sheet
  // opens folded whatever is chosen.
  final shown = [
    ...mainMapSources,
    for (final preset in MapRasterSourcePreset.values)
      if (preset.id == current && !mainMapSources.contains(preset)) preset,
  ];
  final others = [
    for (final preset in MapRasterSourcePreset.values)
      if (!shown.contains(preset)) preset,
  ];
  final maxHeight = MediaQuery.sizeOf(context).height * 0.7;
  final selected = await showMeshSheet<String>(
    context,
    builder: (sheetContext) => ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BottomSheetHeader(title: sheetContext.l10n.map_mapType),
          Flexible(
            child: SingleChildScrollView(
              child: RadioGroup<String>(
                groupValue: current,
                onChanged: (value) => Navigator.pop(sheetContext, value),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final preset in shown) _sourceTile(preset),
                    Theme(
                      data: Theme.of(
                        sheetContext,
                      ).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        key: const ValueKey('map_more_sources'),
                        title: Text(sheetContext.l10n.map_moreMaps),
                        children: [
                          for (final preset in others) _sourceTile(preset),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  if (selected == null || selected == current) return;
  await settingsService.setMapRasterSourceId(selected);
}

Widget _sourceTile(MapRasterSourcePreset preset) {
  final option = MapRasterSourceCatalog.fromPreset(preset);
  return RadioListTile<String>(
    value: preset.id,
    title: Text(option.label),
    subtitle: Text(option.description),
  );
}

/// Credit for the active map type, for sources that require one on the map.
class MapSourceAttribution extends StatelessWidget {
  const MapSourceAttribution({super.key});

  @override
  Widget build(BuildContext context) {
    final attribution = context.watch<MapTileCacheService>().source.attribution;
    if (attribution == null) return const SizedBox.shrink();
    return MapAttributionBox(text: attribution);
  }
}

/// Small wrapping credit box in the bottom-left corner of a map.
class MapAttributionBox extends StatelessWidget {
  final String text;

  const MapAttributionBox({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Align(
      alignment: Alignment.bottomLeft,
      child: Container(
        margin: const EdgeInsets.all(6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(MeshRadii.xs),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Text(
          text,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
