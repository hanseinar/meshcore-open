import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/app_settings.dart';
import '../models/coverage_layer.dart';
import '../services/app_settings_service.dart';
import '../theme/mesh_theme.dart';
import '../widgets/app_bar.dart';
import '../widgets/mesh_nav_tile.dart';
import '../widgets/mesh_ui.dart';
import '../widgets/settings_reveal.dart';

/// Settings for one antenna coverage layer. Changes apply when the page is
/// closed; the page returns the edited layer.
class AntennaCoverageSettingsPage extends StatefulWidget {
  final CoverageLayer layer;

  const AntennaCoverageSettingsPage({super.key, required this.layer});

  @override
  State<AntennaCoverageSettingsPage> createState() =>
      _AntennaCoverageSettingsPageState();
}

class _AntennaCoverageSettingsPageState
    extends State<AntennaCoverageSettingsPage> {
  static const double _metersToFeet = 3.28084;
  static const double _kmToMiles = 0.621371;

  late CoverageLayer _layer = widget.layer;

  int _toDisplayHeight(double meters, bool isImperial) {
    return (isImperial ? meters * _metersToFeet : meters).round();
  }

  double _toMeters(int display, bool isImperial) {
    return isImperial ? display / _metersToFeet : display.toDouble();
  }

  String _radiusLabel(double meters, bool isImperial) {
    final km = meters / 1000;
    final value = isImperial ? km * _kmToMiles : km;
    final text = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);
    final unit = isImperial ? context.l10n.units_mi : context.l10n.units_km;
    return context.l10n.coverage_radiusValue(text, unit);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.watch<AppSettingsService>().settings;
    final isImperial = settings.unitSystem == UnitSystem.imperial;
    final heightUnit = isImperial ? l10n.units_ft : l10n.units_m;
    final maxHeight = _toDisplayHeight(
      CoverageLayer.maxAntennaHeightMeters,
      isImperial,
    );
    final siteHeight = _toDisplayHeight(
      _layer.transmitterHeightMeters,
      isImperial,
    );
    final receiverHeight = _toDisplayHeight(
      _layer.receiverHeightMeters,
      isImperial,
    );

    return PopScope<CoverageLayer>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _layer);
      },
      child: Scaffold(
        appBar: AppBar(
          title: AppBarTitle(l10n.coverage_layerSettings),
          centerTitle: true,
        ),
        body: MeshSettingsTileTheme(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              SectionHeader(_layer.name),
              // Same row shape as SettingsValueSlider: icon and title, with
              // the dropdown under the title (six options do not fit a
              // segmented button on small screens).
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                leading: const Icon(Icons.radar, size: 24),
                title: Text(l10n.coverage_radius),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: DropdownButtonFormField<double>(
                    key: const ValueKey('coverage_radius_dropdown'),
                    initialValue:
                        CoverageLayer.radiusOptions.contains(
                          _layer.radiusMeters,
                        )
                        ? _layer.radiusMeters
                        : CoverageLayer.defaultRadiusMeters,
                    isExpanded: true,
                    items: [
                      for (final r in CoverageLayer.radiusOptions)
                        DropdownMenuItem(
                          value: r,
                          child: Text(
                            _radiusLabel(r, isImperial),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _layer = _layer.copyWith(radiusMeters: value);
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SettingsValueSlider(
                icon: Icons.cell_tower,
                title: l10n.coverage_siteHeight('$siteHeight', heightUnit),
                subtitle: l10n.coverage_heightHint,
                value: siteHeight,
                min: 0,
                max: maxHeight,
                onChanged: (value) {
                  setState(() {
                    _layer = _layer.copyWith(
                      transmitterHeightMeters: _toMeters(value, isImperial),
                    );
                  });
                },
              ),
              SettingsValueSlider(
                icon: Icons.settings_input_antenna,
                title: l10n.coverage_receiverHeight(
                  '$receiverHeight',
                  heightUnit,
                ),
                subtitle: l10n.coverage_heightHint,
                value: receiverHeight,
                min: 0,
                max: maxHeight,
                onChanged: (value) {
                  setState(() {
                    _layer = _layer.copyWith(
                      receiverHeightMeters: _toMeters(value, isImperial),
                    );
                  });
                },
              ),
              SectionHeader(l10n.coverage_color),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Wrap(
                  children: [
                    for (var i = 0; i < CoveragePalette.layers.length; i++)
                      _ColorChoice(
                        color: CoveragePalette.layers[i],
                        label: l10n.coverage_colorOption(i + 1),
                        selected:
                            CoveragePalette.layers[i].toARGB32() ==
                            _layer.colorValue,
                        onTap: () {
                          setState(() {
                            _layer = _layer.copyWith(
                              colorValue: CoveragePalette.layers[i].toARGB32(),
                            );
                          });
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ColorChoice({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: label,
      selected: selected,
      button: true,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? scheme.onSurface : scheme.outlineVariant,
                  width: selected ? 3 : 1,
                ),
              ),
              child: selected
                  ? const Icon(
                      Icons.check,
                      color: MapPalette.textPrimary,
                      size: 20,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
