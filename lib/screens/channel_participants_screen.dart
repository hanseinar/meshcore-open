import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/channel_participants.dart';
import '../l10n/l10n.dart';
import '../models/channel.dart';
import '../widgets/adaptive_app_bar_title.dart';
import '../widgets/empty_state.dart';
import '../widgets/mesh_ui.dart';

/// Who has written in [channel], from its stored history, newest first.
/// Tapping a name returns it, so the chat can mention them.
class ChannelParticipantsScreen extends StatefulWidget {
  final Channel channel;

  const ChannelParticipantsScreen({super.key, required this.channel});

  @override
  State<ChannelParticipantsScreen> createState() =>
      _ChannelParticipantsScreenState();
}

class _ChannelParticipantsScreenState extends State<ChannelParticipantsScreen> {
  late final Future<List<ChannelParticipant>> _participants = context
      .read<MeshCoreConnector>()
      .allChannelMessagesForSearch(widget.channel.index)
      .then(channelParticipants);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final when = DateFormat.MMMd(locale).add_Hm();
    return Scaffold(
      appBar: AppBar(
        title: AdaptiveAppBarTitle(l10n.channelParticipants_title),
      ),
      body: SafeArea(
        top: false,
        child: FutureBuilder<List<ChannelParticipant>>(
          future: _participants,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final people = snapshot.data ?? const <ChannelParticipant>[];
            if (people.isEmpty) {
              return EmptyState(
                icon: Icons.groups_outlined,
                title: l10n.channelParticipants_emptyTitle,
                subtitle: l10n.channelParticipants_emptySubtitle,
              );
            }
            return ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                SectionHeader(
                  l10n.channelParticipants_count(people.length),
                  description: l10n.channelParticipants_description,
                ),
                MeshCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final (i, person) in people.indexed) ...[
                        if (i > 0) const Divider(height: 1, indent: 72),
                        ListTile(
                          leading: AvatarCircle(name: person.name),
                          title: Text(
                            person.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            l10n.channelParticipants_summary(
                              person.messageCount,
                              when.format(person.lastMessageAt.toLocal()),
                            ),
                          ),
                          trailing: Icon(
                            Icons.alternate_email,
                            semanticLabel: l10n.channelParticipants_mention,
                          ),
                          onTap: () => Navigator.pop(context, person.name),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
