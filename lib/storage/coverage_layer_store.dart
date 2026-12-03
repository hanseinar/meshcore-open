import 'dart:convert';

import '../models/coverage_layer.dart';
import '../utils/app_logger.dart';
import 'prefs_manager.dart';

/// Saves the antenna coverage layers.
///
/// Layers are planning data, not radio data, so they are kept for the app as
/// a whole rather than per connected radio.
class CoverageLayerStore {
  static const String key = 'antenna_coverage_layers';

  List<CoverageLayer> load() {
    final raw = PrefsManager.instance.getString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return [
        for (final item in decoded)
          if (CoverageLayer.fromJson(item) case final layer?) layer,
      ];
    } catch (e) {
      appLogger.warn('Could not read coverage layers: $e');
      return [];
    }
  }

  Future<void> save(List<CoverageLayer> layers) async {
    final encoded = jsonEncode([for (final layer in layers) layer.toJson()]);
    await PrefsManager.instance.setString(key, encoded);
  }
}
