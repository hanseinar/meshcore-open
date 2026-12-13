/// One antenna site on the antenna coverage map.
class CoverageLayer {
  /// Radii offered in the layer settings, in metres.
  static const List<double> radiusOptions = [
    5000,
    10000,
    20000,
    40000,
    70000,
    100000,
    150000,
  ];

  static const double defaultRadiusMeters = 20000;
  static const double defaultTransmitterHeightMeters = 10;
  static const double defaultReceiverHeightMeters = 2;
  static const double maxAntennaHeightMeters = 120;

  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double radiusMeters;
  final double transmitterHeightMeters;
  final double receiverHeightMeters;

  /// Layer colour as opaque 0xFFRRGGBB.
  final int colorValue;
  final bool visible;

  const CoverageLayer({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.colorValue,
    this.radiusMeters = defaultRadiusMeters,
    this.transmitterHeightMeters = defaultTransmitterHeightMeters,
    this.receiverHeightMeters = defaultReceiverHeightMeters,
    this.visible = true,
  });

  /// True when [other] needs a new calculation to show this layer.
  bool needsRecalculation(CoverageLayer other) {
    return latitude != other.latitude ||
        longitude != other.longitude ||
        radiusMeters != other.radiusMeters ||
        transmitterHeightMeters != other.transmitterHeightMeters ||
        receiverHeightMeters != other.receiverHeightMeters ||
        colorValue != other.colorValue;
  }

  CoverageLayer copyWith({
    String? name,
    double? latitude,
    double? longitude,
    double? radiusMeters,
    double? transmitterHeightMeters,
    double? receiverHeightMeters,
    int? colorValue,
    bool? visible,
  }) {
    return CoverageLayer(
      id: id,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      transmitterHeightMeters:
          transmitterHeightMeters ?? this.transmitterHeightMeters,
      receiverHeightMeters: receiverHeightMeters ?? this.receiverHeightMeters,
      colorValue: colorValue ?? this.colorValue,
      visible: visible ?? this.visible,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'lat': latitude,
    'lon': longitude,
    'radius': radiusMeters,
    'txHeight': transmitterHeightMeters,
    'rxHeight': receiverHeightMeters,
    'color': colorValue,
    'visible': visible,
  };

  /// Reads a layer, or returns null when a required field is missing or out
  /// of range.
  static CoverageLayer? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final name = json['name'];
    final lat = json['lat'];
    final lon = json['lon'];
    final color = json['color'];
    if (id is! String || id.isEmpty || name is! String) return null;
    if (lat is! num || lon is! num || color is! int) return null;
    if (lat.abs() > 90 || lon.abs() > 180) return null;

    final radius = json['radius'];
    final tx = json['txHeight'];
    final rx = json['rxHeight'];
    final visible = json['visible'];
    return CoverageLayer(
      id: id,
      name: name,
      latitude: lat.toDouble(),
      longitude: lon.toDouble(),
      colorValue: color,
      radiusMeters: radius is num && radius > 0
          ? radius.toDouble()
          : defaultRadiusMeters,
      transmitterHeightMeters: _height(tx, defaultTransmitterHeightMeters),
      receiverHeightMeters: _height(rx, defaultReceiverHeightMeters),
      visible: visible is bool ? visible : true,
    );
  }

  static double _height(Object? value, double fallback) {
    if (value is! num || value < 0) return fallback;
    return value.toDouble().clamp(0, maxAntennaHeightMeters).toDouble();
  }
}
