import '../models/channel_message.dart';

/// Someone who has written in a channel, from the channel's stored history.
class ChannelParticipant {
  final String name;
  final int messageCount;

  /// Local arrival time of their latest message.
  final DateTime lastMessageAt;

  const ChannelParticipant({
    required this.name,
    required this.messageCount,
    required this.lastMessageAt,
  });
}

/// The senders of [messages], newest first. Channel messages carry only the
/// sender's name, so people are told apart by name. Own messages and
/// messages hidden by the message filter are left out.
List<ChannelParticipant> channelParticipants(
  Iterable<ChannelMessage> messages,
) {
  final counts = <String, int>{};
  final last = <String, DateTime>{};
  for (final message in messages) {
    if (message.isOutgoing || message.isFiltered) continue;
    final name = message.senderName.trim();
    if (name.isEmpty) continue;
    counts[name] = (counts[name] ?? 0) + 1;
    final at = message.receivedAt;
    final previous = last[name];
    if (previous == null || at.isAfter(previous)) last[name] = at;
  }
  final list = [
    for (final name in counts.keys)
      ChannelParticipant(
        name: name,
        messageCount: counts[name]!,
        lastMessageAt: last[name]!,
      ),
  ];
  list.sort((a, b) {
    final byTime = b.lastMessageAt.compareTo(a.lastMessageAt);
    return byTime != 0 ? byTime : a.name.compareTo(b.name);
  });
  return list;
}
