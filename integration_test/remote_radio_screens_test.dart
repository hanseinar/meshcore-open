// LA8DKA fork: screenshots of the remote radio pages, with a real connection
// to iroh so the code dialog can open. Run like screenshots_test.dart.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/screens/connect_screen.dart';
import 'package:meshcore_open/screens/remote_radio_screen.dart';
import 'package:meshcore_open/screens/share_radio_screen.dart';
import 'package:meshcore_open/screens/start_choice_screen.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:meshcore_open/services/remote_radio/remote_pipe.dart';
import 'package:meshcore_open/services/remote_radio/remote_radio_models.dart';
import 'package:meshcore_open/services/remote_radio/remote_radio_store.dart';
import 'package:meshcore_open/services/remote_radio/remote_share_service.dart';
import 'package:meshcore_open/services/remote_radio/shared_radio_port.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/theme/mesh_theme.dart';
import 'package:meshcore_open/utils/platform_info.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Connector extends MeshCoreConnector {
  @override
  Future<List<String>> listUsbPorts() async => [
    'COM7 - T1000-E - USB VID:PID=2886:0057',
  ];
}

/// A phone on the list that asks for the radio and then stays.
class _PhonePipe implements RemotePipe {
  final Completer<Uint8List?> _end = Completer<Uint8List?>();
  int _greeting = 0;

  @override
  String get peerId => 'a-phone-id';

  @override
  RemoteRoute get route => const RemoteRoute(
    relay: false,
    rtt: Duration(milliseconds: 24),
    address: '192.0.2.10',
  );

  @override
  Future<Uint8List?> read() => _end.future;

  @override
  Future<Uint8List> readExact(int length) async =>
      Uint8List.fromList(_greeting++ == 0 ? [0, 2] : '{}'.codeUnits);

  @override
  Future<void> write(Uint8List data) async {}

  @override
  Future<void> close() async {
    if (!_end.isCompleted) _end.complete(null);
  }

  @override
  Future<void> closeAfterWrite() => close();
}

class _Radio implements SharedRadioPort {
  final StreamController<Uint8List> _out = StreamController<Uint8List>()
    ..add(Uint8List.fromList([0x3e, 1, 0, 5]));

  @override
  Stream<Uint8List> get bytes => _out.stream;

  @override
  Future<void> write(Uint8List data) async {}

  @override
  Future<void> close() async {}
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('remote radio pages', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await PrefsManager.initialize();
    final dir = Directory(
      Platform.environment['LA8DKA_SCREENSHOT_DIR'] ?? 'build/screenshots',
    )..createSync(recursive: true);
    var key = GlobalKey();

    Future<void> show(Widget page, Size size) async {
      key = GlobalKey();
      await tester.pumpWidget(
        MultiProvider(
          key: UniqueKey(),
          providers: [
            ChangeNotifierProvider<MeshCoreConnector>(
              create: (_) => _Connector(),
            ),
            ChangeNotifierProvider(create: (_) => AppSettingsService()),
          ],
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox.fromSize(
              size: size,
              child: RepaintBoundary(
                key: key,
                child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  locale: const Locale('nb'),
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  theme: MeshTheme.dark(),
                  home: page,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
    }

    Future<void> shot(String name) async {
      await tester.pump(const Duration(milliseconds: 500));
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('${dir.path}/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    }

    const pc = Size(640, 620);
    const pcTall = Size(640, 1000);
    const phone = Size(411, 860);
    await show(const StartChoiceScreen(), pc);
    await shot('0-choice-pc');
    await show(const ConnectScreen(), pc);
    await shot('1-connect-pc');

    await RemoteRadioStore().savePhones([
      RemotePhone(
        id: 'a-phone-id',
        name: 'Mobil 1',
        lastSeen: DateTime(2026, 12, 22),
      ),
      const RemotePhone(id: 'b', name: 'Nettbrett', blocked: true),
    ]);
    final service = RemoteShareService(openRadio: (_) async => _Radio());
    await show(ShareRadioScreen(service: service, home: true), pcTall);
    await shot('2-share-off');
    await service.start(const SharedRadio.usb('COM7'));
    for (var i = 0; i < 100 && !service.online; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    expect(service.online, isTrue);
    await shot('3-share-on');
    final pipe = _PhonePipe();
    final served = service.serve(pipe);
    for (var i = 0; i < 20 && service.activeSince == null; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await shot('3-share-in-use');
    await pipe.close();
    await served;
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await shot('3-share-background');
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const ValueKey('share_radio_add_phone')));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await shot('4-share-code');
    await service.stop();

    PlatformInfo.debugIsAndroidOverride = true;
    await show(const StartChoiceScreen(), phone);
    await shot('5-choice-phone');
    await show(const RemoteRadioScreen(home: true), phone);
    await shot('6-phone-empty');
    await RemoteRadioStore().savePc(const RemotePc(id: 'a', name: 'STUE-PC'));
    await show(const RemoteRadioScreen(home: true), phone);
    await shot('7-phone-list');
    PlatformInfo.debugIsAndroidOverride = null;
    await tester.pumpWidget(const SizedBox());
  });
}
