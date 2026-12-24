import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/services/remote_radio/channel_ahead.dart';

Uint8List _bytes(List<int> data) => Uint8List.fromList(data);
Uint8List _ask(int channel) => _bytes([31, channel]);
Uint8List _channel(int channel) => _bytes([18, channel, 65]);

void main() {
  late ChannelAhead ahead;
  var now = DateTime(2026);

  setUp(() {
    ahead = ChannelAhead(now: () => now);
    // DEVICE_INFO: 4 channels.
    expect(ahead.receiving(_bytes([13, 9, 175, 4])), isTrue);
  });

  test('asks for all with the first, and hands over one at a time', () {
    expect(ahead.sending(_ask(0)).$1, [_ask(0), _ask(1), _ask(2), _ask(3)]);
    expect(ahead.receiving(_channel(0)), isTrue);
    expect(ahead.receiving(_channel(1)), isFalse);
    // Here already.
    final here = ahead.sending(_ask(1));
    expect(here.$1, isEmpty);
    expect(here.$2, _channel(1));
    // On its way: given when it comes, and other data passes.
    final (send, answer) = ahead.sending(_ask(2));
    expect(send, isEmpty);
    expect(answer, isNull);
    expect(ahead.receiving(_bytes([0x83])), isTrue);
    expect(ahead.receiving(_channel(2)), isTrue);
    // Lost: the app asks again, and it is sent.
    expect(ahead.sending(_ask(3)).$1, isEmpty);
    expect(ahead.sending(_ask(3)).$1, [_ask(3)]);
    expect(ahead.receiving(_channel(3)), isTrue);
  });

  test('never gives an old channel', () {
    ahead.sending(_ask(0));
    for (var i = 0; i < 4; i++) {
      ahead.receiving(_channel(i));
    }
    // Written since.
    ahead.sending(_bytes([32, 1, 66]));
    expect(ahead.sending(_ask(1)).$1, [_ask(1)]);
    ahead.sending(_ask(0));
    ahead.receiving(_channel(2));
    now = now.add(const Duration(minutes: 1));
    expect(ahead.sending(_ask(2)).$1, [_ask(2)]);
  });

  test('one channel alone, and other commands, go as they are', () {
    expect(ahead.sending(_ask(2)).$1, [_ask(2)]);
    expect(ahead.receiving(_channel(2)), isTrue);
    expect(ahead.sending(_bytes([22, 3])).$1, [
      _bytes([22, 3]),
    ]);
    // A radio that does not tell how many it has.
    final unknown = ChannelAhead();
    expect(unknown.sending(_ask(0)).$1, [_ask(0)]);
  });
}
