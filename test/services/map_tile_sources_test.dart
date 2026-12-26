import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/models/app_settings.dart';
import 'package:meshcore_open/services/map_tile_cache_service.dart';

void main() {
  group('keyless map sources', () {
    test('OpenTopoMap and satellite round-trip by id', () {
      expect(
        MapRasterSourcePreset.fromId('opentopomap'),
        MapRasterSourcePreset.openTopoMap,
      );
      expect(
        MapRasterSourcePreset.fromId('esri_world_imagery'),
        MapRasterSourcePreset.esriWorldImagery,
      );
    });

    test('they have their own tile URLs and credits', () {
      const topo = MapRasterSourceCatalog.openTopoMap;
      expect(topo.urlTemplate, 'https://tile.opentopomap.org/{z}/{x}/{y}.png');
      expect(topo.maxNativeZoom, 17);
      expect(topo.attribution, contains('OpenTopoMap'));
      expect(topo.isStadia, isFalse);
      expect(topo.allowsBulkDownload, isFalse);

      const satellite = MapRasterSourceCatalog.esriWorldImagery;
      expect(
        satellite.urlTemplate,
        'https://server.arcgisonline.com/ArcGIS/rest/services/'
        'World_Imagery/MapServer/tile/{z}/{y}/{x}',
      );
      expect(satellite.attribution, contains('Esri'));
      expect(satellite.isStadia, isFalse);
      expect(satellite.allowsBulkDownload, isFalse);
    });

    test('OpenStreetMap and Stadia keep building their URLs', () {
      expect(MapRasterSourceCatalog.osmStandard.urlTemplate, isNull);
      expect(MapRasterSourceCatalog.outdoors.urlTemplate, isNull);
      expect(MapRasterSourceCatalog.osmStandard.maxNativeZoom, 19);
    });

    test('the dark filter is never applied to topo or satellite', () {
      for (final id in [
        'opentopomap',
        'esri_world_imagery',
        'esri_dark_gray',
      ]) {
        final settings = AppSettings(mapRasterSourceId: id);
        expect(
          MapTileCacheService.shouldApplyDarkFilterForSettings(
            settings,
            Brightness.dark,
          ),
          isFalse,
          reason: id,
        );
      }
    });

    test('every preset has a catalog entry', () {
      for (final preset in MapRasterSourcePreset.values) {
        expect(MapRasterSourceCatalog.fromPreset(preset).label, isNotEmpty);
      }
    });
  });

  group('parseCachedTileKey', () {
    test('reads OpenTopoMap tiles', () {
      final tile = MapTileCacheService.parseCachedTileKey(
        'https://tile.opentopomap.org/11/1058/597.png',
        length: 42,
      )!;
      expect(tile.sourceId, 'opentopomap');
      expect(tile.host, 'tile.opentopomap.org');
      expect([tile.zoom, tile.x, tile.y], [11, 1058, 597]);
      expect(tile.length, 42);
    });

    test('reads Esri tiles, whose path is z/y/x', () {
      final tile = MapTileCacheService.parseCachedTileKey(
        'https://server.arcgisonline.com/ArcGIS/rest/services/'
        'World_Imagery/MapServer/tile/11/597/1058',
      )!;
      expect(tile.sourceId, 'esri_world_imagery');
      expect([tile.zoom, tile.x, tile.y], [11, 1058, 597]);
    });

    test('tells the dark Esri map from the satellite one', () {
      const base =
          'https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/';
      expect(
        MapTileCacheService.parseCachedTileKey(
          '${base}World_Dark_Gray_Base/MapServer/tile/11/597/1058',
        )!.sourceId,
        'esri_dark_gray',
      );
      // Place names lie over the same tiles; counting both would double them.
      expect(
        MapTileCacheService.parseCachedTileKey(
          '${base}World_Dark_Gray_Reference/MapServer/tile/11/597/1058',
        ),
        isNull,
      );
    });

    test('still reads OpenStreetMap and Stadia tiles', () {
      final osm = MapTileCacheService.parseCachedTileKey(
        'https://tile.openstreetmap.org/11/1058/597.png',
      )!;
      expect(osm.sourceId, 'osm_standard');
      expect([osm.zoom, osm.x, osm.y], [11, 1058, 597]);

      final stadia = MapTileCacheService.parseCachedTileKey(
        'https://tiles.stadiamaps.com/tiles/outdoors/11/1058/597@2x.png',
      )!;
      expect(stadia.sourceId, 'outdoors');
      expect([stadia.zoom, stadia.x, stadia.y], [11, 1058, 597]);
    });
  });
}
