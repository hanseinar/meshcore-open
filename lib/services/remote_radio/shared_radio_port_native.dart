import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import '../usb_serial_frame_codec.dart';
import '../usb_serial_service.dart';
import 'remote_radio_models.dart';

/// The raw bytes to and from the radio a PC shares. [bytes] ends, or gives an
/// error, when the radio is gone.
abstract class SharedRadioPort {
  Stream<Uint8List> get bytes;
  Future<void> write(Uint8List data);
  Future<void> close();

  static Future<SharedRadioPort> open(SharedRadio radio) async {
    final usbPort = radio.usbPort;
    if (usbPort != null) {
      final usb = UsbSerialService();
      try {
        await usb.connect(portName: usbPort);
      } catch (_) {
        usb.dispose();
        rethrow;
      }
      return _UsbPort(usb);
    }
    final socket = await Socket.connect(
      radio.host,
      radio.port!,
      timeout: const Duration(seconds: 8),
    );
    socket.setOption(SocketOption.tcpNoDelay, true);
    return _TcpPort(socket);
  }
}

class _TcpPort implements SharedRadioPort {
  _TcpPort(this._socket) {
    // A write to a socket the radio closed fails here too; [bytes] says so.
    _socket.done.ignore();
  }

  final Socket _socket;

  @override
  Stream<Uint8List> get bytes => _socket;

  @override
  Future<void> write(Uint8List data) async => _socket.add(data);

  @override
  Future<void> close() async => _socket.destroy();
}

class _UsbPort implements SharedRadioPort {
  _UsbPort(this._usb);

  final UsbSerialService _usb;

  /// The serial service has taken the framing off; the phone expects it.
  @override
  Stream<Uint8List> get bytes => _usb.frameStream.map(
    (payload) => Uint8List.fromList([
      usbSerialRxFrameStart,
      payload.length & 0xff,
      payload.length >> 8,
      ...payload,
    ]),
  );

  @override
  Future<void> write(Uint8List data) => _usb.writeRaw(data);

  @override
  Future<void> close() async {
    await _usb.disconnect();
    _usb.dispose();
  }
}
