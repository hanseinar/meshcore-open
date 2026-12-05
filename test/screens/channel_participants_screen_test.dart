import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/models/channel.dart';
import 'package:meshcore_open/models/channel_message.dart';
import 'package:meshcore_open/screens/channel_participants_screen.dart';
import 'package:provider/provider.dart';

class _FakeConnector extends MeshCoreConnector {
  _FakeConnector(this.history);

  final List<ChannelMessage> history;

  @override
  Future<List<ChannelMessage>> allChannelMessagesForSearch(
    int channelIndex,
  ) async => history;
}

ChannelMessage _msg(String name, int minute) => ChannelMessage(
  senderName: name,
  text: 'hi',
  timestamp: DateTime.utc(2026, 12, 5, 10, minute),
  isOutgoing: false,
  channelIndex: 0,
);

/// Opens the page; [picked] gets the name it returns.
Future<void> _open(
  WidgetTester tester,
  List<ChannelMessage> history,
  ValueNotifier<String?> picked,
) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<MeshCoreConnector>.value(
      value: _FakeConnector(history),
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                picked.value = await Navigator.push<String>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChannelParticipantsScreen(
                      channel: Channel.empty(0),
                    ),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lists senders and returns the tapped name', (tester) async {
    final picked = ValueNotifier<String?>(null);
    addTearDown(picked.dispose);
    await _open(tester, [
      _msg('Ola', 1),
      _msg('Kari', 2),
      _msg('Ola', 3),
    ], picked);
    expect(find.text('2 participants'), findsOneWidget);
    expect(find.text('Ola'), findsOneWidget);
    expect(find.textContaining('2 messages'), findsOneWidget);

    await tester.tap(find.text('Kari'));
    await tester.pumpAndSettle();
    expect(picked.value, 'Kari');
    expect(find.byType(ChannelParticipantsScreen), findsNothing);
  });

  testWidgets('shows the empty state without senders', (tester) async {
    final picked = ValueNotifier<String?>(null);
    addTearDown(picked.dispose);
    await _open(tester, [], picked);
    expect(find.text('No one has written here yet'), findsOneWidget);
  });
}
