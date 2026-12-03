import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/models/coverage_layer.dart';
import 'package:meshcore_open/storage/coverage_layer_store.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _init([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  PrefsManager.reset();
  await PrefsManager.initialize();
}

const _layer = CoverageLayer(
  id: 'a1',
  name: 'Høge Knuten',
  latitude: 59.25,
  longitude: 6.31,
  colorValue: 0xFF2563EB,
  radiusMeters: 40000,
  transmitterHeightMeters: 6,
  receiverHeightMeters: 1.5,
  visible: false,
);

void main() {
  test('save and load round-trip layers in order', () async {
    await _init();
    final store = CoverageLayerStore();
    final second = _layer.copyWith(name: 'Second', visible: true);
    await store.save([_layer, second]);

    final loaded = store.load();
    expect(loaded, hasLength(2));
    expect(loaded.first.id, 'a1');
    expect(loaded.first.name, 'Høge Knuten');
    expect(loaded.first.latitude, 59.25);
    expect(loaded.first.longitude, 6.31);
    expect(loaded.first.radiusMeters, 40000);
    expect(loaded.first.transmitterHeightMeters, 6);
    expect(loaded.first.receiverHeightMeters, 1.5);
    expect(loaded.first.colorValue, 0xFF2563EB);
    expect(loaded.first.visible, isFalse);
    expect(loaded.last.name, 'Second');
    expect(loaded.last.visible, isTrue);
  });

  test('load is empty without saved layers', () async {
    await _init();
    expect(CoverageLayerStore().load(), isEmpty);
  });

  test('load skips unreadable entries and keeps the rest', () async {
    final raw = jsonEncode([
      _layer.toJson(),
      {'id': 'b', 'name': 'No position', 'color': 1},
      {'id': 'c', 'name': 'Bad', 'lat': 120, 'lon': 6, 'color': 1},
      'not a layer',
    ]);
    await _init({CoverageLayerStore.key: raw});
    final loaded = CoverageLayerStore().load();
    expect(loaded.map((l) => l.id), ['a1']);
  });

  test('load survives invalid JSON', () async {
    await _init({CoverageLayerStore.key: '{not json'});
    expect(CoverageLayerStore().load(), isEmpty);
  });

  test('missing settings fall back to defaults', () {
    final layer = CoverageLayer.fromJson({
      'id': 'x',
      'name': 'Site',
      'lat': 59,
      'lon': 6,
      'color': 0xFF000000,
      'txHeight': -3,
      'rxHeight': 500,
    })!;
    expect(layer.radiusMeters, CoverageLayer.defaultRadiusMeters);
    expect(
      layer.transmitterHeightMeters,
      CoverageLayer.defaultTransmitterHeightMeters,
    );
    expect(layer.receiverHeightMeters, CoverageLayer.maxAntennaHeightMeters);
    expect(layer.visible, isTrue);
  });

  test('renaming or hiding a layer does not need a new calculation', () {
    expect(_layer.needsRecalculation(_layer.copyWith(name: 'New')), isFalse);
    expect(_layer.needsRecalculation(_layer.copyWith(visible: true)), isFalse);
    expect(
      _layer.needsRecalculation(_layer.copyWith(radiusMeters: 5000)),
      isTrue,
    );
    expect(
      _layer.needsRecalculation(_layer.copyWith(transmitterHeightMeters: 20)),
      isTrue,
    );
  });
}
