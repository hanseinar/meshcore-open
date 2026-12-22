import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:iroh_flutter/iroh_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'link.dart';

/// Arguments, used by the CI check on Windows only:
///   --client                 show the phone page on a PC
///   --code-file=path         the PC page writes its code there, the phone
///                            page reads it and connects
void main(List<String> args) {
  WidgetsFlutterBinding.ensureInitialized();
  final file = args
      .where((a) => a.startsWith('--code-file='))
      .map((a) => File(a.substring('--code-file='.length)))
      .firstOrNull;
  final host = !Platform.isAndroid && !args.contains('--client');
  runApp(FjerntestApp(home: host ? HostPage(codeFile: file) : ClientPage(codeFile: file)));
}

class FjerntestApp extends StatelessWidget {
  const FjerntestApp({super.key, required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'MeshCore Fjerntest',
    theme: ThemeData(colorSchemeSeed: Colors.teal),
    darkTheme: ThemeData(
      colorSchemeSeed: Colors.teal,
      brightness: Brightness.dark,
    ),
    home: home,
  );
}

String _clock() => DateTime.now().toIso8601String().substring(11, 19);

Color routeColor(NetRoute r) => switch (r) {
  NetRoute.direct => Colors.green.shade700,
  NetRoute.relay => Colors.orange.shade800,
  NetRoute.none => Colors.grey.shade700,
};

class StatusCard extends StatelessWidget {
  const StatusCard({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Card(
    color: color,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(color: Colors.white),
      ),
    ),
  );
}

class LogView extends StatelessWidget {
  const LogView({super.key, required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) => Card(
    child: ListView.builder(
      padding: const EdgeInsets.all(12),
      reverse: true,
      itemCount: lines.length,
      itemBuilder: (_, i) => Text(lines[lines.length - 1 - i]),
    ),
  );
}

void _copy(BuildContext context, String text) {
  Clipboard.setData(ClipboardData(text: text));
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(const SnackBar(content: Text('Kopiert')));
}

/// Same idea as BackgroundService in MeshCore Open: the service only has to
/// exist, so Android does not freeze the app when the screen turns off.
Future<String?> startKeepAlive() async {
  if (!Platform.isAndroid) return null;
  FlutterForegroundTask.init(
    androidNotificationOptions: AndroidNotificationOptions(
      channelId: 'fjerntest',
      channelName: 'Fjerntest',
      channelImportance: NotificationChannelImportance.LOW,
      priority: NotificationPriority.LOW,
    ),
    iosNotificationOptions: const IOSNotificationOptions(
      showNotification: false,
      playSound: false,
    ),
    foregroundTaskOptions: ForegroundTaskOptions(
      eventAction: ForegroundTaskEventAction.nothing(),
      autoRunOnBoot: false,
      allowWifiLock: false,
      allowAutoRestart: false,
    ),
  );
  if (await FlutterForegroundTask.isRunningService) return null;
  // The service also runs without this; only the notification is hidden.
  await FlutterForegroundTask.requestNotificationPermission();
  final result = await FlutterForegroundTask.startService(
    notificationTitle: 'MeshCore Fjerntest',
    notificationText: 'Holder forbindelsen til PC-en åpen',
    callback: keepAliveCallback,
  );
  return result is ServiceRequestFailure ? '${result.error}' : null;
}

Future<void> stopKeepAlive() async {
  if (Platform.isAndroid && await FlutterForegroundTask.isRunningService) {
    await FlutterForegroundTask.stopService();
  }
}

@pragma('vm:entry-point')
void keepAliveCallback() {
  FlutterForegroundTask.setTaskHandler(_KeepAlive());
}

class _KeepAlive extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}
}

class HostPage extends StatefulWidget {
  const HostPage({super.key, this.codeFile});

  final File? codeFile;

  @override
  State<HostPage> createState() => _HostPageState();
}

class _HostPageState extends State<HostPage> {
  final _log = <String>[];
  String? _error;
  late final Host _host = Host(
    log: (l) => setState(() => _log.add('${_clock()}  $l')),
    onChange: _changed,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    final code = _host.code;
    if (_host.relayOnline && code != null) {
      widget.codeFile?.writeAsStringSync(code);
    }
  }

  Future<void> _start() async {
    try {
      await Iroh.init();
      // Kept, so a phone finds the PC again after the program is restarted.
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('host_key');
      final key = saved == null
          ? SecretKey.generate()
          : SecretKey.fromBytes(base64Decode(saved));
      await prefs.setString('host_key', base64Encode(key.toBytes()));
      await _host.start(key);
    } on Exception catch (e) {
      _error = '$e';
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    unawaited(_host.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = _host.code;
    final n = _host.connections.length;
    final (text, color) = switch (_host) {
      _ when _error != null => ('Feil: $_error', Colors.red.shade800),
      _ when n > 0 => ('$n mobil tilkoblet', Colors.green.shade700),
      _ when _host.relayOnline => (
        'Klar. Skann koden med mobilen',
        Colors.teal.shade700,
      ),
      _ => (
        'Kobler til internett …${_host.relayError == null ? '' : '\n${_host.relayError}'}',
        Colors.grey.shade700,
      ),
    };
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('MeshCore Fjerntest, PC'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StatusCard(text: text, color: color),
            const SizedBox(height: 12),
            if (code != null && _host.relayOnline)
              Expanded(
                flex: 3,
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: QrImageView(
                      data: code,
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              'Pakker besvart: ${_host.echoed}, avvist: ${_host.rejected}',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Expanded(flex: 2, child: LogView(lines: _log)),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              children: [
                OutlinedButton.icon(
                  onPressed: code == null ? null : () => _copy(context, code),
                  icon: const Icon(Icons.key),
                  label: const Text('Kopier kode'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _copy(context, _log.join('\n')),
                  icon: const Icon(Icons.copy),
                  label: const Text('Kopier logg'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ClientPage extends StatefulWidget {
  const ClientPage({super.key, this.codeFile});

  final File? codeFile;

  @override
  State<ClientPage> createState() => _ClientPageState();
}

class _ClientPageState extends State<ClientPage> with WidgetsBindingObserver {
  final _log = <String>[];
  String? _code;
  Client? _client;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!(_client?.running ?? false)) return;
    if (state == AppLifecycleState.paused) {
      _addLog('Appen er i bakgrunnen eller skjermen er av');
    } else if (state == AppLifecycleState.resumed) {
      _addLog('Appen er åpen igjen');
      _client?.resumed();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_load());
  }

  Future<void> _load() async {
    final file = widget.codeFile;
    if (file != null) {
      while (!file.existsSync() || file.lengthSync() == 0) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
      return _use(file.readAsStringSync());
    }
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _code = prefs.getString('last_code'));
  }

  void _addLog(String l) {
    if (mounted) setState(() => _log.add('${_clock()}  $l'));
  }

  Future<void> _scan() async {
    final code = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const ScanPage()));
    if (code != null) await _use(code);
  }

  Future<void> _use(String text) async {
    try {
      await Iroh.init();
      final target = decodeCode(text);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_code', text.trim());
      _client?.stop();
      final client = Client(
        log: _addLog,
        onChange: () {
          if (mounted) setState(() {});
        },
      );
      setState(() {
        _code = text.trim();
        _client = client;
      });
      final problem = await startKeepAlive();
      if (problem != null) _addLog('Bakgrunnstjenesten startet ikke: $problem');
      await client.run(target);
      if (_client == client) await stopKeepAlive();
    } on FormatException catch (e) {
      _addLog(e.message);
    } on IrohException catch (e) {
      _addLog('Feil: ${e.message}');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _client?.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final client = _client;
    final running = client?.running ?? false;
    final route = client?.route ?? NetRoute.none;
    final last = client == null || client.rttMs.isEmpty
        ? ''
        : '\n${client.rttMs.last} ms';
    final text = switch (route) {
      NetRoute.direct => 'DIREKTE$last',
      NetRoute.relay => 'VIA RELÉ$last',
      NetRoute.none => running ? 'Kobler til …' : 'Ikke tilkoblet',
    };
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('MeshCore Fjerntest'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StatusCard(text: text, color: routeColor(route)),
              const SizedBox(height: 12),
              if (running)
                FilledButton.tonalIcon(
                  onPressed: client!.stop,
                  icon: const Icon(Icons.stop),
                  label: const Text('Stopp'),
                )
              else ...[
                FilledButton.icon(
                  onPressed: _scan,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Skann koden på PC-en'),
                ),
                if (_code != null) ...[
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: () => _use(_code!),
                    icon: const Icon(Icons.replay),
                    label: const Text('Koble til samme PC igjen'),
                  ),
                ],
              ],
              if (client != null) ...[
                const SizedBox(height: 12),
                Text(client.summary(), textAlign: TextAlign.center),
              ],
              const SizedBox(height: 12),
              Expanded(child: LogView(lines: _log)),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _copy(
                  context,
                  '${client?.summary() ?? ''}\n\n${_log.join('\n')}',
                ),
                icon: const Icon(Icons.copy),
                label: const Text('Kopier resultat'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  bool _done = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      centerTitle: true,
      title: const Text('Skann koden på PC-en'),
    ),
    body: MobileScanner(
      onDetect: (capture) {
        final text = capture.barcodes.firstOrNull?.rawValue;
        if (_done || text == null) return;
        _done = true;
        Navigator.of(context).pop(text);
      },
    ),
  );
}
