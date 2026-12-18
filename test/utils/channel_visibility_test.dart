import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/utils/channel_visibility.dart';

void main() {
  final hiddenAt = DateTime(2026, 12, 4, 20);

  group('isHidden', () {
    test('a channel that was never hidden is shown', () {
      expect(ChannelVisibility.isHidden(null, null), isFalse);
      expect(ChannelVisibility.isHidden(null, hiddenAt), isFalse);
    });

    test('a hidden channel without messages stays hidden', () {
      expect(ChannelVisibility.isHidden(hiddenAt, null), isTrue);
    });

    test('messages from before the hide keep it hidden', () {
      expect(
        ChannelVisibility.isHidden(
          hiddenAt,
          hiddenAt.subtract(const Duration(minutes: 1)),
        ),
        isTrue,
      );
      expect(ChannelVisibility.isHidden(hiddenAt, hiddenAt), isTrue);
    });

    test('a message after the hide shows it again', () {
      expect(
        ChannelVisibility.isHidden(
          hiddenAt,
          hiddenAt.add(const Duration(milliseconds: 1)),
        ),
        isFalse,
      );
    });
  });

  group('mergeManualOrder', () {
    test('hidden slots keep their positions', () {
      // Slots 1 and 3 are hidden; the user moves 4 to the top.
      expect(ChannelVisibility.mergeManualOrder([0, 1, 2, 3, 4], [4, 0, 2]), [
        4,
        1,
        0,
        3,
        2,
      ]);
    });

    test('without hidden slots the new order is used as is', () {
      expect(ChannelVisibility.mergeManualOrder([0, 1, 2], [2, 0, 1]), [
        2,
        0,
        1,
      ]);
    });

    test('unknown visible slots are appended', () {
      expect(ChannelVisibility.mergeManualOrder([0, 1], [5, 0]), [0, 1, 5]);
    });
  });

  test('a kept-hidden channel stays hidden whatever arrives', () {
    final hiddenAt = DateTime(2026, 12, 18, 12);
    expect(
      ChannelVisibility.isHidden(
        hiddenAt,
        hiddenAt.add(const Duration(hours: 1)),
        keep: true,
      ),
      isTrue,
    );
    expect(ChannelVisibility.isHidden(null, null, keep: true), isTrue);
  });
}
