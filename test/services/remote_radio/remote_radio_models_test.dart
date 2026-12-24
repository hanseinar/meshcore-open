import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/services/remote_radio/remote_radio_models.dart';

const _pc = 'abcdefghijklmnopqrstuvwxyz234567abcdefghijklmnopqrst';

void main() {
  final now = DateTime(2026, 12, 22, 12);
  RemoteRadioError? check(RemoteAccess access, String id, [String? token]) =>
      access.check(id, token, now, newName: (n) => 'Phone $n');

  test('a code survives the QR', () {
    const code = RemoteRadioCode(
      pcId: _pc,
      token: 'abcdefghijklmnopqrstuv',
      name: 'Kjøkken PC & co',
      relayUrl: 'https://relay.example.org./',
    );
    final read = RemoteRadioCode.tryParse(' ${code.encode()}\n')!;
    expect(read.pcId, code.pcId);
    expect(read.token, code.token);
    expect(read.name, code.name);
    expect(read.relayUrl, code.relayUrl);
  });

  test('other codes are refused', () {
    for (final text in [
      '',
      'hello',
      'https://example.org/?i=$_pc&t=abcdefghijklmnopqrstuv',
      'mcfjernradio://v2?i=$_pc&t=abcdefghijklmnopqrstuv',
      'mcfjernradio://v1?i=short&t=abcdefghijklmnopqrstuv',
      'mcfjernradio://v1?i=$_pc&t=short',
      'mcfjernradio://v1?i=$_pc',
      'mcfjernradio://v1?i=%zz',
    ]) {
      expect(RemoteRadioCode.tryParse(text), isNull, reason: text);
    }
  });

  test('remote hosts are told from TCP hosts', () {
    expect(remotePcIdOf(remoteHostFor(_pc)), _pc);
    expect(remoteRadioIdOf(remoteHostFor(_pc)), isNull);
    expect(remotePcIdOf(remoteHostFor(_pc, 'radio')), _pc);
    expect(remoteRadioIdOf(remoteHostFor(_pc, 'radio')), 'radio');
    expect(isSameRemoteHost(remoteHostFor(_pc), remoteHostFor(_pc, _pc)), true);
    expect(
      isSameRemoteHost(remoteHostFor(_pc), remoteHostFor(_pc, 'b')),
      false,
    );
    expect(isSameRemoteHost('192.168.0.42', '192.168.0.42'), false);
    expect(remotePcIdOf('192.168.0.42'), isNull);
    expect(remotePcIdOf(null), isNull);
  });

  test('a token lets one phone in, once', () {
    final access = RemoteAccess([]);
    final token = access.newToken(now);
    expect(check(access, 'a'), RemoteRadioError.notApproved);
    expect(check(access, 'a', token), isNull);
    expect(check(access, 'b', token), RemoteRadioError.notApproved);
    expect(check(access, 'a'), isNull);
    expect(access.phones.single.name, 'Phone 1');
  });

  test('a token expires, and a new one replaces it', () {
    final access = RemoteAccess([]);
    final old = access.newToken(now.subtract(RemoteAccess.codeLifetime));
    expect(check(access, 'a', old), RemoteRadioError.notApproved);
    final replaced = access.newToken(now);
    final current = access.newToken(now);
    expect(check(access, 'a', replaced), RemoteRadioError.notApproved);
    expect(check(access, 'a', current), isNull);
  });

  test('guessing uses up the token', () {
    final access = RemoteAccess([]);
    final token = access.newToken(now);
    for (var i = 0; i < 5; i++) {
      expect(check(access, 'a', 'wrong'), RemoteRadioError.notApproved);
    }
    expect(check(access, 'a', token), RemoteRadioError.notApproved);
  });

  test('a blocked phone stays out, also with a new code', () {
    final access = RemoteAccess([const RemotePhone(id: 'a', name: 'A')]);
    access.update(access.phones.single.copyWith(blocked: true));
    expect(check(access, 'a', access.newToken(now)), RemoteRadioError.blocked);
    access.remove('a');
    expect(check(access, 'a'), RemoteRadioError.notApproved);
  });

  test('a phone record without a clear "not blocked" is blocked', () {
    const phone = RemotePhone(id: 'a', name: 'A');
    expect(RemotePhone.fromJson(phone.toJson())!.blocked, isFalse);
    expect(RemotePhone.fromJson({'id': 'a', 'name': 'A'})!.blocked, isTrue);
  });
}
