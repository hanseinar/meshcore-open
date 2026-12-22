// CI check without a window: `dart run tool/peer.dart host|client|both <seed>`.
// Host and client run on two different GitHub machines and derive the same key
// from <seed>, so the client only knows the host's public key and has to find
// it the same way a phone does.
import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:iroh_quic/iroh_quic.dart';
import 'package:meshcore_fjerntest/link.dart';

Future<void> main(List<String> args) async {
  await Iroh.init();
  final key = SecretKey.fromBytes(sha256.convert(args[1].codeUnits).bytes);
  final role = args[0];
  if (role != 'client') {
    final host = Host(log: (l) => stdout.writeln('PC: $l'), onChange: () {});
    await host.start(key);
    if (role == 'host') {
      await Future<void>.delayed(const Duration(minutes: 8));
      stdout.writeln('RESULT host echoed=${host.echoed}');
      exit(host.echoed > 0 ? 0 : 1);
    }
    while (!host.relayOnline) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    final code = decodeCode(host.code!);
    if (code.id != key.publicKey || code.relayUrls.isEmpty) exit(1);
  }
  final client = Client(log: (l) => stdout.writeln('Mobil: $l'), onChange: () {});
  unawaited(client.run(EndpointAddr(key.publicKey)));
  final deadline = DateTime.now().add(const Duration(minutes: 7));
  while (client.received < 15 && DateTime.now().isBefore(deadline)) {
    await Future<void>.delayed(const Duration(seconds: 1));
  }
  stdout.writeln('RESULT ${client.summary().replaceAll('\n', '; ')}');
  exit(client.received >= 15 ? 0 : 1);
}
