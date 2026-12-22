import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/screens/remote_radio_screen.dart';
import 'package:meshcore_open/screens/share_radio_screen.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:meshcore_open/services/remote_radio/remote_radio_models.dart';
import 'package:meshcore_open/services/remote_radio/remote_radio_store.dart';
import 'package:meshcore_open/services/remote_radio/remote_share_service.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeConnector extends MeshCoreConnector {
  @override
  Future<List<String>> listUsbPorts() async => [
    'COM7 - T1000-E - USB VID:PID=2886:0057',
  ];

  MeshCoreConnectionState fakeState = MeshCoreConnectionState.disconnected;
  String? host;
  int disconnects = 0;

  @override
  MeshCoreConnectionState get state => fakeState;

  @override
  bool get isConnected => fakeState == MeshCoreConnectionState.connected;

  @override
  Future<void> connectTcp({required String host, required int port}) async {
    this.host = host;
    fakeState = MeshCoreConnectionState.connected;
  }

  @override
  Future<void> disconnect({
    bool manual = true,
    bool skipBleDeviceDisconnect = false,
  }) async {
    disconnects++;
  }
}

Widget _app(Widget home, {_FakeConnector? connector}) => MultiProvider(
  providers: [
    ChangeNotifierProvider<MeshCoreConnector>(
      create: (_) => connector ?? _FakeConnector(),
    ),
    ChangeNotifierProvider(create: (_) => AppSettingsService()),
  ],
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  testWidgets('offers the plugged-in radio, not shared yet', (tester) async {
    await tester.pumpWidget(
      _app(ShareRadioScreen(service: RemoteShareService())),
    );
    await tester.pump();
    expect(find.text('T1000-E (COM7)'), findsOneWidget);
    expect(find.text('Not shared'), findsOneWidget);
    final add = tester.widget<FilledButton>(
      find.byKey(const ValueKey('share_radio_add_phone')),
    );
    expect(add.onPressed, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a phone can be blocked from the list', (tester) async {
    await RemoteRadioStore().savePhones([
      const RemotePhone(id: 'a', name: 'Phone 1'),
    ]);
    final service = RemoteShareService();
    await tester.pumpWidget(_app(ShareRadioScreen(service: service)));
    await tester.pump();
    await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();
    expect(find.text('Blocked'), findsOneWidget);
    expect(service.phones.single.blocked, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a connection outlives the page that made it', (tester) async {
    await RemoteRadioStore().savePc(const RemotePc(id: 'a', name: 'Home PC'));
    final connector = _FakeConnector();
    await tester.pumpWidget(
      _app(const RemoteRadioScreen(), connector: connector),
    );
    await tester.tap(find.text('Home PC'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(connector.host, remoteHostFor('a'));
    expect(find.byType(RemoteRadioScreen), findsNothing);
    expect(connector.disconnects, 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('lists paired PCs and removes one', (tester) async {
    await RemoteRadioStore().savePc(const RemotePc(id: 'a', name: 'Home PC'));
    await tester.pumpWidget(_app(const RemoteRadioScreen()));
    expect(find.text('Home PC'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Home PC'), findsNothing);
    expect(RemoteRadioStore().loadPcs(), isEmpty);
    await tester.pumpWidget(const SizedBox());
  });
}
