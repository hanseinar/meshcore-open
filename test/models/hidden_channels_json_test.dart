import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/models/app_settings.dart';

void main() {
  test('hidden channels round-trip with their hide times', () {
    final settings = AppSettings(hiddenChannels: {'#eu': 1000, 'Public': 2000});
    final json = settings.toJson();
    expect(json['hidden_channels'], {'#eu': 1000, 'Public': 2000});
    expect(AppSettings.fromJson(json).hiddenChannels, settings.hiddenChannels);
  });

  test('missing or invalid hidden channel entries are ignored', () {
    expect(AppSettings.fromJson({}).hiddenChannels, isEmpty);
    expect(
      AppSettings.fromJson({
        'hidden_channels': {'ok': 5, 'text': 'x', 'null': null, 'double': 1.5},
      }).hiddenChannels,
      {'ok': 5},
    );
    expect(
      AppSettings.fromJson({
        'hidden_channels': ['a'],
      }).hiddenChannels,
      isEmpty,
    );
  });

  test('copyWith keeps or replaces hidden channels', () {
    final settings = AppSettings(hiddenChannels: {'#no': 1});
    expect(settings.copyWith().hiddenChannels, {'#no': 1});
    expect(settings.copyWith(hiddenChannels: {}).hiddenChannels, isEmpty);
  });

  test('kept-hidden channels survive JSON', () {
    final settings = AppSettings().copyWith(
      hiddenChannels: {'#eu': 1},
      keptHiddenChannels: ['#eu'],
    );
    final restored = AppSettings.fromJson(settings.toJson());
    expect(restored.keptHiddenChannels, ['#eu']);
    expect(AppSettings.fromJson(const {}).keptHiddenChannels, isEmpty);
  });
}
