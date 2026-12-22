import 'dart:typed_data';

import 'remote_radio_models.dart';

abstract class SharedRadioPort {
  Stream<Uint8List> get bytes;
  Future<void> write(Uint8List data);
  Future<void> close();

  static Future<SharedRadioPort> open(SharedRadio radio) =>
      throw UnsupportedError('Sharing a radio is not supported on web.');
}
