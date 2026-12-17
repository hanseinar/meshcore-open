import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/models/app_settings.dart';

void main() {
  test('pause between parts defaults to 30 s', () {
    expect(AppSettings().multipartGapSeconds, 30);
    expect(AppSettings.fromJson(const {}).multipartGapSeconds, 30);
  });

  test('pause between parts survives JSON', () {
    final settings = AppSettings().copyWith(multipartGapSeconds: 45);
    final restored = AppSettings.fromJson(settings.toJson());
    expect(restored.multipartGapSeconds, 45);
  });

  test('a stored pause outside 5 to 120 s is clamped', () {
    expect(
      AppSettings.fromJson(const {
        'multipart_gap_seconds': 1,
      }).multipartGapSeconds,
      5,
    );
    expect(
      AppSettings.fromJson(const {
        'multipart_gap_seconds': 600,
      }).multipartGapSeconds,
      120,
    );
  });

  test('combining message parts is on by default and survives JSON', () {
    expect(AppSettings().combineMessageParts, isTrue);
    expect(AppSettings.fromJson(const {}).combineMessageParts, isTrue);
    final off = AppSettings().copyWith(combineMessageParts: false);
    expect(AppSettings.fromJson(off.toJson()).combineMessageParts, isFalse);
  });
}
