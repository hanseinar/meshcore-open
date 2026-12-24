import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../connector/meshcore_connector.dart';
import '../../storage/last_radio_store.dart';
import 'remote_links.dart';
import 'remote_radio_models.dart';
import 'remote_radio_store.dart';

/// Whether [radio] is the one that is connected now.
bool isConnectedTo(MeshCoreConnector connector, LastRadio radio) {
  final now = connector.lastRadio;
  return connector.isConnected &&
      now != null &&
      now.transport == radio.transport &&
      now.publicKeyHex == radio.publicKeyHex;
}

bool isConnectedToHost(MeshCoreConnector connector, String host) =>
    connector.isConnected &&
    isSameRemoteHost(connector.lastRadio?.tcpHost, host);

/// What to call the radio at the top of the app: its name on the PC at home,
/// otherwise its own.
String? shownRadioName(MeshCoreConnector connector) =>
    RemoteRadioStore().nameOf(connector.lastRadio?.tcpHost) ??
    (connector.isConnected ? connector.selfName : null) ??
    connector.lastRadioName;

/// Changes to a radio at home. Asks the PC first, so a radio that does not
/// answer never costs the one in use. Throws [RemoteRadioException].
Future<void> switchToRemote(
  MeshCoreConnector connector,
  RemotePc pc,
  RemoteRadio? radio,
) async {
  if (radio != null) await RemoteLinks.instance.check(pc, radio.id);
  await _switch(
    connector,
    () => connector.connectTcp(
      host: remoteHostFor(pc.id, radio?.id),
      port: remoteRadioPort,
    ),
  );
}

/// Changes to a radio this phone has used directly before.
Future<void> switchToKnown(MeshCoreConnector connector, LastRadio radio) =>
    _switch(
      connector,
      () => radio.canReconnectBle
          ? connector.connect(
              BluetoothDevice.fromId(radio.bleRemoteId!),
              displayName: radio.bleDisplayName ?? radio.name,
            )
          : connector.connectTcp(host: radio.tcpHost!, port: radio.tcpPort!),
    );

Future<void> _switch(
  MeshCoreConnector connector,
  Future<void> Function() connect,
) async {
  final hadRadio = connector.isConnected;
  if (connector.isAutoReconnectScheduled) connector.cancelAutoReconnect();
  if (connector.state != MeshCoreConnectionState.disconnected) {
    await connector.disconnect(manual: true);
  }
  Object? error;
  try {
    await connect();
  } catch (e) {
    error = e;
  }
  if (connector.isConnected) return;
  if (connector.isAutoReconnectScheduled) connector.cancelAutoReconnect();
  // The last radio is still the one before: only a completed handshake
  // changes it.
  if (hadRadio) await connector.reconnectToLastRadio();
  throw error is RemoteRadioException
      ? error
      : const RemoteRadioException(RemoteRadioError.radio);
}
