import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/helpers/channel_participants.dart';
import 'package:meshcore_open/models/channel_message.dart';

ChannelMessage _msg(
  String name,
  int minute, {
  bool outgoing = false,
  String? filterReason,
}) => ChannelMessage(
  senderName: name,
  text: 'hi',
  timestamp: DateTime.utc(2026, 12, 5, 10, minute),
  isOutgoing: outgoing,
  filterReason: filterReason,
  channelIndex: 0,
);

void main() {
  test('counts senders by name, newest first', () {
    final people = channelParticipants([
      _msg('Ola', 1),
      _msg('Kari', 2),
      _msg('Ola', 5),
      _msg(' Ola ', 3),
    ]);
    expect(people.map((p) => p.name), ['Ola', 'Kari']);
    expect(people.first.messageCount, 3);
    expect(people.first.lastMessageAt, DateTime.utc(2026, 12, 5, 10, 5));
    expect(people.last.messageCount, 1);
  });

  test('leaves out own, filtered and nameless messages', () {
    final people = channelParticipants([
      _msg('Me', 1, outgoing: true),
      _msg('Spammer', 2, filterReason: 'rule'),
      _msg('   ', 3),
      _msg('Per', 4),
    ]);
    expect(people.map((p) => p.name), ['Per']);
  });

  test('ties on time are ordered by name', () {
    final people = channelParticipants([_msg('B', 1), _msg('A', 1)]);
    expect(people.map((p) => p.name), ['A', 'B']);
  });
}
