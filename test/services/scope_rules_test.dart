import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/models/channel.dart';
import 'package:meshcore_open/services/scope_rules.dart';

ScopeRules _rules() {
  String secret(String name) =>
      Channel.formatPskHex(Channel.derivePskFromHashtag(name));
  return ScopeRules.fromJson({
    'standard': 'MeshNO 2.6.4',
    'built': '2026-12-04',
    'channels': [
      for (final c in [
        ['norge', 'no', 'country'],
        ['rogaland', 'no-11', 'fylke'],
        ['hjelmeland', 'no-1133', 'kommune'],
        ['sorlandet', 'no-sor', 'landsdel'],
        ['oslo', 'no-oslo', 'city'],
      ])
        {'name': c[0], 'scope': c[1], 'kind': c[2], 'secret': secret(c[0])},
    ],
    'places': [
      {
        'post': '4130',
        'name': 'HJELMELAND',
        'kommune': '1133',
        'lat': 59.24373,
        'lon': 6.32373,
        'ch': [
          [0, 0],
          [1, 0],
          [2, 0],
          [3, 1],
        ],
      },
      {
        'post': '0150',
        'name': 'OSLO',
        'kommune': '0301',
        'lat': 59.9097,
        'lon': 10.7364,
        'ch': [
          [0, 0],
          [4, 0],
        ],
      },
    ],
  });
}

Channel _hashtag(int index, String name) =>
    Channel(index: index, name: name, psk: Channel.derivePskFromHashtag(name));

void main() {
  test('secret matches the hashtag channel key', () {
    final rules = _rules();
    expect(
      rules.channelForName('#Norge')!.secretHex,
      Channel.formatPskHex(Channel.derivePskFromHashtag('#norge')),
    );
  });

  test('lookup by postcode and nearest point', () {
    final rules = _rules();
    expect(rules.placeByPost('4130')!.kommune, '1133');
    expect(rules.placeByPost('9999'), isNull);
    final hit = rules.nearest(59.25, 6.33)!;
    expect(hit.place.post, '4130');
    expect(hit.km, lessThan(2));
  });

  test('plan finds ok, wrong region, wrong key, missing and others', () {
    final rules = _rules();
    final place = rules.placeByPost('4130')!;
    final radio = [
      Channel.fromHex(0, 'Public', Channel.publicChannelPsk),
      _hashtag(1, '#norge'),
      _hashtag(2, '#rogaland'),
      Channel(
        index: 3,
        name: '#hjelmeland',
        psk: Channel.derivePskFromHashtag('x'),
      ),
      _hashtag(4, '#oslo'),
      _hashtag(5, '#la5l'),
      Channel.empty(6),
    ];
    final regions = {1: 'no', 2: '', 4: 'no-oslo'};
    final plan = planWash(rules, place, radio, (slot) => regions[slot] ?? '');

    WashItem item(String name) =>
        plan.items.firstWhere((i) => i.channel.name == name);
    expect(item('norge').state, WashState.ok);
    expect(item('rogaland').state, WashState.wrongRegion);
    expect(item('hjelmeland').state, WashState.wrongKey);
    expect(item('hjelmeland').slot, 3);
    expect(item('sorlandet').state, WashState.missing);
    expect(item('sorlandet').neighbour, isTrue);
    expect(item('oslo').expected, isFalse);
    expect(item('oslo').state, WashState.ok);
    expect(plan.others.map((c) => c.name), ['Public', '#la5l']);
  });

  test('bundled rule file loads', () {
    final file = File('assets/scopes/scopes.json');
    final rules = ScopeRules.fromJson(
      jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
    );
    expect(rules.places.length, greaterThan(3000));
    final hjelmeland = rules.placeByPost('4130')!;
    expect(
      hjelmeland.channels.map((c) => '${c.channel.name}:${c.channel.scope}'),
      contains('hjelmeland:no-1133'),
    );
  });
}
