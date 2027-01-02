import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/screens/radios_screen.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:meshcore_open/services/remote_radio/remote_links.dart';
import 'package:meshcore_open/services/remote_radio/remote_radio_models.dart';
import 'package:meshcore_open/services/remote_radio/remote_radio_store.dart';
import 'package:meshcore_open/storage/known_radios_store.dart';
import 'package:meshcore_open/storage/last_radio_store.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/utils/platform_info.dart';
import 'package:meshcore_open/widgets/app_bar.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_remote_pc.dart';

LastRadio _radio(String host) => LastRadio(
  publicKeyHex: 'key-of-$host-0123456789',
  name: 'E7D28B91F912',
  transport: LastRadio.transportTcp,
  tcpHost: host,
  tcpPort: 1,
  savedAt: DateTime(2026),
);

class _Connector extends MeshCoreConnector {
  MeshCoreConnectionState now = MeshCoreConnectionState.disconnected;
  LastRadio? last;
  int disconnects = 0;
  bool silent = false;

  /// The PC answers for these, but the connection fails all the same.
  final Set<String> failing = {};

  @override
  MeshCoreConnectionState get state => now;

  @override
  bool get isConnected => now == MeshCoreConnectionState.connected;

  @override
  bool get isRadioSilent => isConnected && silent;

  @override
  LastRadio? get lastRadio => last;

  @override
  String? get lastRadioName => last?.name;

  @override
  String? get selfName => isConnected ? last?.name : null;

  @override
  Future<void> connectTcp({required String host, required int port}) async {
    if (failing.contains(host)) throw StateError('no SELF_INFO');
    last = _radio(host);
    now = MeshCoreConnectionState.connected;
    notifyListeners();
  }

  @override
  Future<bool> reconnectToLastRadio() async {
    await connectTcp(host: last!.tcpHost!, port: 1);
    return true;
  }

  @override
  Future<void> disconnect({
    bool manual = true,
    bool skipBleDeviceDisconnect = false,
  }) async {
    disconnects++;
    now = MeshCoreConnectionState.disconnected;
    notifyListeners();
  }
}

void main() {
  late FakeRemotePc pc;
  late _Connector connector;

  setUp(() async {
    PlatformInfo.debugIsAndroidOverride = true;
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    pc = FakeRemotePc()
      ..radios.addAll({'a': ('HE01-t1000e', true), 'b': ('HE02-Remote', true)});
    RemoteLinks.instance = pc.links();
    connector = _Connector();
    await RemoteRadioStore().savePc(const RemotePc(id: 'pc', name: 'Paired'));
  });

  tearDown(() => PlatformInfo.debugIsAndroidOverride = null);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// A main page, with the list of radios behind its title.
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: connector),
          ChangeNotifierProvider(create: (_) => AppSettingsService()),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            appBar: AppBar(title: const AppBarTitle('Channels')),
            body: const Text('main page'),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> openList(WidgetTester tester) =>
      tap(tester, find.byKey(const ValueKey('app_bar_radio')));

  Future<void> end(WidgetTester tester) async {
    await RemoteLinks.instance.close();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('one tap changes radio and goes back', (tester) async {
    await connector.connectTcp(host: remoteHostFor('pc', 'a'), port: 1);
    await open(tester);
    await openList(tester);
    expect(find.text('Connected'), findsOneWidget);
    await tap(tester, find.text('HE02-Remote'));
    expect(connector.last!.tcpHost, remoteHostFor('pc', 'b'));
    expect(find.byType(RadiosScreen), findsNothing);
    expect(find.text('main page'), findsOneWidget);
    // Its name on the PC, not the one the radio was made with.
    expect(find.text('HE02-Remote'), findsOneWidget);
    expect(connector.disconnects, 1);
    await end(tester);
  });

  testWidgets('a radio that does not answer never costs the one in use', (
    tester,
  ) async {
    pc.radios['b'] = ('HE02-Remote', false);
    await connector.connectTcp(host: remoteHostFor('pc', 'a'), port: 1);
    await open(tester);
    await openList(tester);
    await tap(tester, find.text('HE02-Remote'));
    expect(find.text('The radio does not answer'), findsOneWidget);
    expect(connector.disconnects, 0);
    expect(connector.last!.tcpHost, remoteHostFor('pc', 'a'));

    // Fails later than that: back to the one before.
    pc.radios['b'] = ('HE02-Remote', true);
    connector.failing.add(remoteHostFor('pc', 'b'));
    await tap(tester, find.text('HE02-Remote'));
    expect(find.text('The radio does not answer'), findsOneWidget);
    expect(connector.isConnected, isTrue);
    expect(connector.last!.tcpHost, remoteHostFor('pc', 'a'));
    await end(tester);
  });

  testWidgets('says when the radio in use has gone silent', (tester) async {
    await connector.connectTcp(host: remoteHostFor('pc', 'a'), port: 1);
    await open(tester);
    expect(find.text('The radio does not answer'), findsNothing);
    connector.silent = true;
    connector.notifyListeners();
    await settle(tester);
    expect(find.text('The radio does not answer'), findsOneWidget);
    await openList(tester);
    expect(find.text('The radio does not answer'), findsOneWidget);
    expect(find.text('Connected'), findsNothing);
    await end(tester);
  });

  testWidgets('says when the computer is out of reach', (tester) async {
    pc.reachable = false;
    await open(tester);
    await openList(tester);
    expect(find.text('Paired does not answer'), findsOneWidget);
    await end(tester);
  });

  testWidgets('adds a radio the computer has found', (tester) async {
    pc.found.add({'kind': 'bluetooth', 'address': 'C1', 'name': 'HE03-Ny'});
    await connector.connectTcp(host: remoteHostFor('pc', 'a'), port: 1);
    await open(tester);
    await openList(tester);
    await tap(tester, find.byKey(const ValueKey('radios_add')));
    await tap(tester, find.text('HE03-Ny'));
    await tester.enterText(find.byType(TextField), '12');
    await tap(tester, find.text('OK'));
    expect(find.text('Enter 6 digits'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '654321');
    await tap(tester, find.text('OK'));
    expect(find.text('Wrong PIN'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123456');
    await tap(tester, find.text('OK'));
    // Added, and in use at once.
    expect(connector.last!.tcpHost, remoteHostFor('pc', 'id-C1'));
    expect(find.text('main page'), findsOneWidget);
    expect(find.text('HE03-Ny'), findsOneWidget);
    await end(tester);
  });

  testWidgets('adds a radio by address', (tester) async {
    await open(tester);
    await openList(tester);
    await tap(tester, find.byKey(const ValueKey('radios_add')));
    await tap(tester, find.byKey(const ValueKey('add_address')));
    await tester.enterText(find.byType(TextField), '192.168.0.42');
    await tap(tester, find.text('OK'));
    expect(find.text('Enter address and port'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '192.168.0.42:5002');
    await tap(tester, find.text('OK'));
    expect(
      connector.last!.tcpHost,
      remoteHostFor('pc', 'id-192.168.0.42:5002'),
    );
    await end(tester);
  });

  testWidgets('renames and removes', (tester) async {
    await connector.connectTcp(host: remoteHostFor('pc', 'a'), port: 1);
    await open(tester);
    await openList(tester);
    await tap(tester, find.byTooltip('More about HE02-Remote'));
    await tap(tester, find.text('Rename'));
    await tester.enterText(find.byType(TextField), 'Hytta');
    await tap(tester, find.text('OK'));
    expect(find.text('Hytta'), findsOneWidget);
    expect(connector.disconnects, 0);

    await tester.longPress(find.text('HE01-t1000e'));
    await settle(tester);
    await tap(tester, find.text('Remove from ham-991a'));
    await tap(tester, find.widgetWithText(FilledButton, 'Remove'));
    expect(find.text('HE01-t1000e'), findsNothing);
    expect(connector.disconnects, 1);
    expect(pc.radios.keys, ['b']);

    await tester.longPress(find.text('Hytta'));
    await settle(tester);
    await tap(tester, find.text('Forget ham-991a'));
    await tap(tester, find.widgetWithText(FilledButton, 'Remove'));
    expect(find.text('No radios yet'), findsOneWidget);
    expect(RemoteRadioStore().loadPcs(), isEmpty);
    await end(tester);
  });

  testWidgets('radios used directly are on the same list', (tester) async {
    await KnownRadiosStore().remember(_radio('192.168.0.43'));
    // Radios at home are not remembered twice.
    await KnownRadiosStore().remember(_radio(remoteHostFor('pc', 'a')));
    expect(KnownRadiosStore().load(), hasLength(1));
    await open(tester);
    await openList(tester);
    await tap(tester, find.text('E7D28B91F912'));
    expect(connector.last!.tcpHost, '192.168.0.43');
    await end(tester);
  });
}
