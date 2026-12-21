import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/models/channel_message.dart';
import 'package:meshcore_open/models/contact.dart';
import 'package:meshcore_open/screens/channel_message_path_screen.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:provider/provider.dart';

class _FakeConnector extends MeshCoreConnector {
  @override
  List<Contact> get allContacts => const [];

  @override
  double? get selfLatitude => null;

  @override
  double? get selfLongitude => null;
}

ChannelMessage _message({required bool outgoing}) => ChannelMessage(
  senderName: 'Alice',
  text: 'hello',
  timestamp: DateTime.utc(2026),
  isOutgoing: outgoing,
  pathBytes: Uint8List.fromList([0xAA, 0xBC, 0x12]),
  pathHashWidth: 1,
  channelIndex: 0,
);

Future<void> _pump(WidgetTester tester, ChannelMessage message) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<MeshCoreConnector>.value(
          value: _FakeConnector(),
        ),
        ChangeNotifierProvider<AppSettingsService>(
          create: (_) => AppSettingsService(),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ChannelMessagePathScreen(message: message, channelMessage: true),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('copies the hops of a received message in reverse order', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await _pump(tester, _message(outgoing: false));
    await tester.tap(find.byKey(const ValueKey('channel_path_more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('copy_reverse_path')));
    await tester.pumpAndSettle();

    expect(copied, '12,BC,AA');
    expect(find.text('Reverse path copied: 12,BC,AA'), findsOneWidget);
  });

  testWidgets('no reverse path for an outgoing message', (tester) async {
    await _pump(tester, _message(outgoing: true));
    expect(find.byKey(const ValueKey('channel_path_more')), findsNothing);
  });
}
