import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/screens/repeater_cli_screen.dart';

void main() {
  test('quick commands include blocking and allowing unscoped floods', () {
    final commands = RepeaterCliScreen.quickCommands
        .map((c) => c['command'])
        .toList();
    expect(commands, containsAll(['region denyf *', 'region allowf *']));
  });

  test('only region denyf * asks before it is sent', () {
    final confirmed = RepeaterCliScreen.quickCommands
        .where((c) => c['confirm'] == '1')
        .map((c) => c['command'])
        .toList();
    expect(confirmed, ['region denyf *']);
  });
}
