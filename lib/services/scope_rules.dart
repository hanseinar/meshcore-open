import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart' show rootBundle;

import '../models/channel.dart';
import '../storage/region_store.dart';

/// A hashtag channel from the rule file and the region it is scoped to.
class ScopeChannel {
  final String name;
  final String scope;
  final String kind;
  final String secretHex;

  const ScopeChannel({
    required this.name,
    required this.scope,
    required this.kind,
    required this.secretHex,
  });

  String get hashtag => '#$name';
}

class ScopePlaceChannel {
  final ScopeChannel channel;
  final bool neighbour;

  const ScopePlaceChannel(this.channel, this.neighbour);
}

/// One postcode and the channels the rules give it.
class ScopePlace {
  final String post;
  final String name;
  final String kommune;
  final double lat;
  final double lon;
  final List<ScopePlaceChannel> channels;

  const ScopePlace({
    required this.post,
    required this.name,
    required this.kommune,
    required this.lat,
    required this.lon,
    required this.channels,
  });
}

/// Channel and region rules per Norwegian postcode, from
/// https://github.com/hanseinar/meshcore-no-scopes (MeshNO standard).
class ScopeRules {
  static const String assetPath = 'assets/scopes/scopes.json';

  final String standard;
  final String built;
  final List<ScopeChannel> channels;
  final List<ScopePlace> places;
  final Map<String, ScopeChannel> _byName;
  final Map<String, ScopePlace> _byPost;

  ScopeRules._(this.standard, this.built, this.channels, this.places)
    : _byName = {for (final c in channels) c.name: c},
      _byPost = {for (final p in places) p.post: p};

  static Future<ScopeRules> load() async {
    final text = await rootBundle.loadString(assetPath);
    return ScopeRules.fromJson(jsonDecode(text) as Map<String, dynamic>);
  }

  factory ScopeRules.fromJson(Map<String, dynamic> json) {
    final channels = [
      for (final c in json['channels'] as List)
        ScopeChannel(
          name: c['name'] as String,
          scope: c['scope'] as String,
          kind: c['kind'] as String,
          secretHex: c['secret'] as String,
        ),
    ];
    final places = [
      for (final p in json['places'] as List)
        ScopePlace(
          post: p['post'] as String,
          name: p['name'] as String,
          kommune: p['kommune'] as String,
          lat: (p['lat'] as num).toDouble(),
          lon: (p['lon'] as num).toDouble(),
          channels: [
            for (final ref in p['ch'] as List)
              ScopePlaceChannel(
                channels[(ref as List)[0] as int],
                (ref[1] as int) == 1,
              ),
          ],
        ),
    ];
    return ScopeRules._(
      json['standard'] as String? ?? '',
      json['built'] as String? ?? '',
      channels,
      places,
    );
  }

  ScopePlace? placeByPost(String post) => _byPost[post.trim()];

  /// The rule for a channel name, with or without '#', any case.
  ScopeChannel? channelForName(String name) {
    final key = name.trim().replaceFirst(RegExp(r'^#'), '').toLowerCase();
    return _byName[key];
  }

  /// The postcode point nearest to [lat], [lon], with its distance in km.
  ({ScopePlace place, double km})? nearest(double lat, double lon) {
    ScopePlace? best;
    var bestKm = double.infinity;
    for (final p in places) {
      final km = distanceKm(lat, lon, p.lat, p.lon);
      if (km < bestKm) {
        bestKm = km;
        best = p;
      }
    }
    return best == null ? null : (place: best, km: bestKm);
  }

  static double distanceKm(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    final dLat = _rad(lat2 - lat1);
    final dLon = _rad(lon2 - lon1);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(_rad(lat1)) *
            math.cos(_rad(lat2)) *
            math.pow(math.sin(dLon / 2), 2);
    return 2 * r * math.asin(math.min(1.0, math.sqrt(a)));
  }

  static double _rad(double deg) => deg * math.pi / 180;
}

enum WashState { ok, missing, wrongRegion, wrongKey }

/// One channel the check looked at.
class WashItem {
  final ScopeChannel channel;

  /// True when the rules give this channel to the chosen place.
  final bool expected;
  final bool neighbour;
  final WashState state;

  /// The radio slot holding the channel, null when it is missing.
  final int? slot;

  /// The region the app has on the channel now ('' for none).
  final Region currentRegion;

  const WashItem({
    required this.channel,
    required this.expected,
    required this.neighbour,
    required this.state,
    required this.slot,
    required this.currentRegion,
  });
}

class WashPlan {
  final List<WashItem> items;

  /// Channels on the radio that the rules do not cover; left unchanged.
  final List<Channel> others;

  const WashPlan(this.items, this.others);
}

/// Compares the radio's channels and the app's channel regions with the
/// rules for [place]. Hashtag channels from the rules that are on the radio
/// but not given to [place] are checked too, since a channel name has one
/// region everywhere.
WashPlan planWash(
  ScopeRules rules,
  ScopePlace place,
  List<Channel> radioChannels,
  Region Function(int slot) regionOf,
) {
  final channels = radioChannels.where((c) => !c.isEmpty).toList();
  final used = <int>{};
  final items = <WashItem>[];

  WashItem judge(ScopeChannel rule, bool expected, bool neighbour) {
    final byKey = channels.where(
      (c) => !used.contains(c.index) && c.pskHex == rule.secretHex,
    );
    if (byKey.isNotEmpty) {
      final c = byKey.first;
      used.add(c.index);
      final region = regionOf(c.index);
      return WashItem(
        channel: rule,
        expected: expected,
        neighbour: neighbour,
        state: region == rule.scope ? WashState.ok : WashState.wrongRegion,
        slot: c.index,
        currentRegion: region,
      );
    }
    final byName = channels.where(
      (c) =>
          !used.contains(c.index) &&
          c.name.trim().toLowerCase() == rule.hashtag,
    );
    if (byName.isNotEmpty) {
      final c = byName.first;
      used.add(c.index);
      return WashItem(
        channel: rule,
        expected: expected,
        neighbour: neighbour,
        state: WashState.wrongKey,
        slot: c.index,
        currentRegion: regionOf(c.index),
      );
    }
    return WashItem(
      channel: rule,
      expected: expected,
      neighbour: neighbour,
      state: WashState.missing,
      slot: null,
      currentRegion: '',
    );
  }

  for (final pc in place.channels) {
    items.add(judge(pc.channel, true, pc.neighbour));
  }
  final others = <Channel>[];
  for (final c in channels) {
    if (used.contains(c.index)) continue;
    final rule = c.isHashtagChannel ? rules.channelForName(c.name) : null;
    if (rule == null) {
      others.add(c);
      continue;
    }
    items.add(judge(rule, false, false));
  }
  return WashPlan(items, others);
}
