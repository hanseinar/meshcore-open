import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../l10n/l10n.dart';
import '../models/app_settings.dart';
import '../models/coverage_layer.dart';
import '../services/app_settings_service.dart';
import '../services/coverage/antenna_coverage_service.dart';
import '../services/map_tile_cache_service.dart';
import '../storage/coverage_layer_store.dart';
import '../theme/mesh_theme.dart';
import '../utils/app_logger.dart';
import '../widgets/app_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/mesh_ui.dart';
import '../widgets/path_map_scaffold.dart';
import 'antenna_coverage_settings_page.dart';
import 'line_of_sight_map_screen.dart';

/// Antenna coverage map: one line-of-sight layer per antenna site, drawn on
/// top of each other so overlaps show where links between sites are possible.
class AntennaCoverageScreen extends StatefulWidget {
  /// Nodes with a position that can be tapped to add a site.
  final List<LineOfSightEndpoint> candidates;

  /// Injected in tests.
  final AntennaCoverageService? service;
  final CoverageLayerStore? store;

  const AntennaCoverageScreen({
    super.key,
    required this.candidates,
    this.service,
    this.store,
  });

  @override
  State<AntennaCoverageScreen> createState() => _AntennaCoverageScreenState();
}

class _LayerStatus {
  bool pending = false;
  int loaded = 0;
  int total = 0;
  Object? error;
  CoverageOverlay? overlay;
}

class _AntennaCoverageScreenState extends State<AntennaCoverageScreen> {
  static const double _metersToFeet = 3.28084;
  static const double _kmToMiles = 0.621371;

  late final AntennaCoverageService _service =
      widget.service ?? AntennaCoverageService();
  late final CoverageLayerStore _store = widget.store ?? CoverageLayerStore();
  final MapController _mapController = MapController();
  final Map<String, _LayerStatus> _status = {};
  List<CoverageLayer> _layers = [];
  Future<void> _queue = Future<void>.value();

  @override
  void initState() {
    super.initState();
    _layers = _store.load();
    for (final layer in _layers) {
      if (layer.visible) _scheduleCalculation(layer);
    }
  }

  CoverageLayer? _layerById(String id) {
    for (final layer in _layers) {
      if (layer.id == id) return layer;
    }
    return null;
  }

  _LayerStatus _statusOf(String id) =>
      _status.putIfAbsent(id, _LayerStatus.new);

  int _overlayColor(CoverageLayer layer) {
    return (CoveragePalette.overlayAlpha << 24) | (layer.colorValue & 0xFFFFFF);
  }

  void _scheduleCalculation(CoverageLayer layer) {
    _statusOf(layer.id)
      ..pending = true
      ..loaded = 0
      ..total = 0
      ..error = null
      ..overlay = null;
    _queue = _queue.then((_) => _calculate(layer));
  }

  Future<void> _calculate(CoverageLayer layer) async {
    if (!mounted) return;
    final current = _layerById(layer.id);
    if (current == null || current.needsRecalculation(layer)) return;
    final status = _statusOf(layer.id);
    try {
      final overlay = await _service.calculate(
        CoverageRequest(
          latitude: layer.latitude,
          longitude: layer.longitude,
          radiusMeters: layer.radiusMeters,
          transmitterHeightMeters: layer.transmitterHeightMeters,
          receiverHeightMeters: layer.receiverHeightMeters,
          colorArgb: _overlayColor(layer),
        ),
        onProgress: (loaded, total) {
          if (!mounted) return;
          setState(() {
            status.loaded = loaded;
            status.total = total;
          });
        },
      );
      if (!mounted) return;
      final latest = _layerById(layer.id);
      if (latest == null || latest.needsRecalculation(layer)) return;
      setState(() {
        status.overlay = overlay;
        status.pending = false;
      });
    } catch (e) {
      appLogger.warn('Antenna coverage failed: $e', tag: 'Coverage');
      if (!mounted) return;
      final latest = _layerById(layer.id);
      if (latest == null || latest.needsRecalculation(layer)) return;
      setState(() {
        status.error = e;
        status.pending = false;
      });
    }
  }

  void _saveLayers() {
    unawaited(_store.save(_layers));
  }

  void _replaceLayer(CoverageLayer updated) {
    final index = _layers.indexWhere((l) => l.id == updated.id);
    if (index < 0) return;
    final previous = _layers[index];
    setState(() {
      _layers = [..._layers]..[index] = updated;
    });
    _saveLayers();
    final status = _statusOf(updated.id);
    final needsOverlay = status.overlay == null && !status.pending;
    if (updated.visible &&
        (previous.needsRecalculation(updated) || needsOverlay)) {
      _scheduleCalculation(updated);
    }
  }

  void _addLayer(LatLng point, {String? name}) {
    const palette = CoveragePalette.layers;
    final layer = CoverageLayer(
      id: const Uuid().v4(),
      name: name ?? context.l10n.coverage_siteName(_layers.length + 1),
      latitude: point.latitude,
      longitude: point.longitude,
      colorValue: palette[_layers.length % palette.length].toARGB32(),
    );
    setState(() {
      _layers = [..._layers, layer];
    });
    _saveLayers();
    _scheduleCalculation(layer);
  }

  Future<void> _removeLayer(CoverageLayer layer) async {
    final l10n = context.l10n;
    final confirmed = await _confirm(
      title: l10n.coverage_removeTitle,
      body: l10n.coverage_removeBody(layer.name),
      action: l10n.common_remove,
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _layers = _layers.where((l) => l.id != layer.id).toList();
      _status.remove(layer.id);
    });
    _saveLayers();
  }

  Future<void> _removeAllLayers() async {
    final l10n = context.l10n;
    final confirmed = await _confirm(
      title: l10n.coverage_removeAllTitle,
      body: l10n.coverage_removeAllBody,
      action: l10n.common_deleteAll,
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _layers = [];
      _status.clear();
    });
    _saveLayers();
  }

  Future<bool> _confirm({
    required String title,
    required String body,
    required String action,
  }) async {
    final scheme = Theme.of(context).colorScheme;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.common_cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: scheme.error),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _renameLayer(CoverageLayer layer) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _RenameSiteDialog(initialName: layer.name),
    );
    if (name == null || name.isEmpty || !mounted) return;
    _replaceLayer(layer.copyWith(name: name));
  }

  Future<void> _openSettings(CoverageLayer layer) async {
    final updated = await Navigator.push<CoverageLayer>(
      context,
      MaterialPageRoute(
        builder: (_) => AntennaCoverageSettingsPage(layer: layer),
      ),
    );
    if (updated == null || !mounted) return;
    _replaceLayer(updated);
  }

  void _goToLayer(CoverageLayer layer) {
    final overlay = _statusOf(layer.id).overlay;
    if (overlay != null) {
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: overlay.bounds,
          padding: const EdgeInsets.all(24),
        ),
      );
    } else {
      _mapController.move(LatLng(layer.latitude, layer.longitude), 11);
    }
  }

  Future<void> _showLayerActions(CoverageLayer layer) async {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final action = await showMeshSheet<String>(
      context,
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BottomSheetHeader(title: layer.name),
          ListTile(
            leading: const Icon(Icons.tune),
            title: Text(l10n.coverage_layerSettings),
            onTap: () => Navigator.pop(sheetContext, 'settings'),
          ),
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: Text(l10n.coverage_rename),
            onTap: () => Navigator.pop(sheetContext, 'rename'),
          ),
          ListTile(
            leading: const Icon(Icons.center_focus_strong),
            title: Text(l10n.coverage_goToSite),
            onTap: () => Navigator.pop(sheetContext, 'goto'),
          ),
          ListTile(
            leading: Icon(Icons.delete_outline, color: scheme.error),
            title: Text(
              l10n.common_remove,
              style: TextStyle(color: scheme.error),
            ),
            onTap: () => Navigator.pop(sheetContext, 'remove'),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'settings':
        await _openSettings(layer);
      case 'rename':
        await _renameLayer(layer);
      case 'goto':
        _goToLayer(layer);
      case 'remove':
        await _removeLayer(layer);
    }
  }

  void _toggleVisible(CoverageLayer layer) {
    _replaceLayer(layer.copyWith(visible: !layer.visible));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.watch<AppSettingsService>().settings;
    final isImperial = settings.unitSystem == UnitSystem.imperial;
    final tileCache = context.watch<MapTileCacheService>();

    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(l10n.coverage_title),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            tooltip: l10n.coverage_menuTooltip,
            onSelected: (value) {
              if (value == 'removeAll') _removeAllLayers();
            },
            itemBuilder: (menuContext) => [
              PopupMenuItem(
                value: 'removeAll',
                enabled: _layers.isNotEmpty,
                child: MeshMenuItemRow(
                  icon: Icons.delete_outline,
                  label: l10n.coverage_removeAll,
                  color: Theme.of(menuContext).colorScheme.error,
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(child: _buildMap(tileCache)),
            _buildLayerPanel(isImperial),
          ],
        ),
      ),
    );
  }

  Widget _buildMap(MapTileCacheService tileCache) {
    final sites = [for (final l in _layers) LatLng(l.latitude, l.longitude)];
    final LatLng initialCenter;
    double initialZoom = 2;
    if (sites.isNotEmpty) {
      initialCenter = sites.first;
      initialZoom = 10;
    } else if (widget.candidates.isNotEmpty) {
      initialCenter = widget.candidates.first.point;
      initialZoom = 10;
    } else {
      initialCenter = const LatLng(0, 0);
    }
    final bounds = sites.length > 1 ? LatLngBounds.fromPoints(sites) : null;

    final overlays = <BaseOverlayImage>[
      for (final layer in _layers)
        if (layer.visible)
          if (_statusOf(layer.id).overlay case final overlay?)
            OverlayImage(
              bounds: overlay.bounds,
              imageProvider: MemoryImage(overlay.png),
              gaplessPlayback: true,
            ),
    ];

    return FlutterMap(
      mapController: _mapController,
      options: buildPathMapOptions(
        initialCenter: initialCenter,
        initialZoom: initialZoom,
        bounds: bounds,
        onLongPress: (_, point) => _addLayer(point),
        onSecondaryTap: (_, point) => _addLayer(point),
      ),
      children: [
        tileCache.buildTileLayer(context),
        OverlayImageLayer(overlayImages: overlays),
        MarkerLayer(markers: _buildMarkers()),
        _TerrainAttribution(text: context.l10n.coverage_attribution),
      ],
    );
  }

  List<Marker> _buildMarkers() {
    final l10n = context.l10n;
    return [
      for (final candidate in widget.candidates)
        Marker(
          point: candidate.point,
          width: 48,
          height: 48,
          child: Tooltip(
            message: candidate.label,
            child: IconButton(
              icon: Icon(candidate.icon, color: candidate.color, size: 22),
              onPressed: () =>
                  _addLayer(candidate.point, name: candidate.label),
            ),
          ),
        ),
      for (final layer in _layers)
        Marker(
          point: LatLng(layer.latitude, layer.longitude),
          width: 48,
          height: 48,
          alignment: Alignment.topCenter,
          child: IconButton(
            tooltip: l10n.coverage_layerActions,
            icon: Icon(
              Icons.cell_tower,
              size: 32,
              color: Color(layer.colorValue),
              shadows: const [
                Shadow(color: MapPalette.markerShadow, blurRadius: 4),
              ],
            ),
            onPressed: () => _showLayerActions(layer),
          ),
        ),
    ];
  }

  Widget _buildLayerPanel(bool isImperial) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.4;
    return Material(
      color: scheme.surfaceContainerLow,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: _layers.isEmpty
            ? SingleChildScrollView(
                child: EmptyState(
                  icon: Icons.cell_tower,
                  title: l10n.coverage_emptyTitle,
                  subtitle: l10n.coverage_emptyHint,
                ),
              )
            : ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: 8),
                children: [
                  SectionHeader(
                    l10n.coverage_layersHeader,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  ),
                  for (final layer in _layers)
                    _buildLayerTile(layer, isImperial),
                ],
              ),
      ),
    );
  }

  Widget _buildLayerTile(CoverageLayer layer, bool isImperial) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final status = _statusOf(layer.id);
    final heightUnit = isImperial ? l10n.units_ft : l10n.units_m;
    final radiusUnit = isImperial ? l10n.units_mi : l10n.units_km;
    final summary = l10n.coverage_layerSummary(
      _formatRadius(layer.radiusMeters, isImperial),
      radiusUnit,
      _formatHeight(layer.transmitterHeightMeters, isImperial),
      _formatHeight(layer.receiverHeightMeters, isImperial),
      heightUnit,
    );

    final Widget detail;
    if (!layer.visible && status.overlay == null && !status.pending) {
      detail = Text(l10n.coverage_notCalculated);
    } else if (status.error != null) {
      detail = Row(
        children: [
          Expanded(
            child: Text(
              l10n.coverage_failed,
              style: TextStyle(color: scheme.error),
            ),
          ),
          TextButton(
            onPressed: () => _scheduleCalculationAndRefresh(layer),
            child: Text(l10n.common_retry),
          ),
        ],
      );
    } else if (status.pending) {
      final loading = status.total > 0 && status.loaded < status.total;
      detail = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loading
                ? l10n.coverage_loadingTerrain(status.loaded, status.total)
                : l10n.coverage_calculating,
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: loading ? status.loaded / status.total : null,
          ),
        ],
      );
    } else if (status.overlay case final overlay?) {
      detail = Text(
        l10n.coverage_inSight(
          (overlay.visibleFraction * 100).round().toString(),
          _formatHeight(overlay.siteElevationMeters, isImperial),
          heightUnit,
        ),
      );
    } else {
      detail = const SizedBox.shrink();
    }

    return ListTile(
      leading: Icon(Icons.cell_tower, color: Color(layer.colorValue)),
      title: Text(layer.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(summary), detail],
      ),
      onTap: () => _showLayerActions(layer),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: layer.visible
                ? l10n.coverage_hideLayer
                : l10n.coverage_showLayer,
            icon: Icon(layer.visible ? Icons.visibility : Icons.visibility_off),
            onPressed: () => _toggleVisible(layer),
          ),
          IconButton(
            tooltip: l10n.coverage_layerActions,
            icon: const Icon(Icons.more_vert),
            onPressed: () => _showLayerActions(layer),
          ),
        ],
      ),
    );
  }

  void _scheduleCalculationAndRefresh(CoverageLayer layer) {
    setState(() => _scheduleCalculation(layer));
  }

  String _formatRadius(double meters, bool isImperial) {
    final km = meters / 1000;
    final value = isImperial ? km * _kmToMiles : km;
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);
  }

  String _formatHeight(double meters, bool isImperial) {
    final value = isImperial ? meters * _metersToFeet : meters;
    return math.max(0, value).round().toString();
  }
}

/// Credits the terrain data in the corner of the map, wrapping on narrow
/// screens.
class _TerrainAttribution extends StatelessWidget {
  final String text;

  const _TerrainAttribution({required this.text});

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

class _RenameSiteDialog extends StatefulWidget {
  final String initialName;

  const _RenameSiteDialog({required this.initialName});

  @override
  State<_RenameSiteDialog> createState() => _RenameSiteDialogState();
}

class _RenameSiteDialogState extends State<_RenameSiteDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.coverage_renameTitle),
      content: TextField(
        controller: _controller,
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          labelText: context.l10n.coverage_siteNameLabel,
        ),
        autofocus: true,
        onSubmitted: (value) => Navigator.pop(context, value.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.common_cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text(context.l10n.common_save),
        ),
      ],
    );
  }
}
