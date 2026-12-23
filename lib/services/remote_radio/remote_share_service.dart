import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../utils/app_logger.dart';
import 'remote_endpoint.dart';
import 'remote_pipe.dart';
import 'remote_radio_models.dart';
import 'remote_radio_store.dart';
import 'shared_radio_port.dart';

typedef OpenRadio = Future<SharedRadioPort> Function(SharedRadio radio);

enum ShareEventType {
  online,
  offline,
  phoneConnected,
  phoneDisconnected,
  phoneRefused,
  radioFailed,
  radioLost,
}

/// Something that happened while sharing, for the list on the page.
class ShareEvent {
  const ShareEvent(this.time, this.type, {this.phone, this.error});

  final DateTime time;
  final ShareEventType type;

  /// The phone's name; null for a phone that is not on the list.
  final String? phone;

  /// Why a phone was refused.
  final RemoteRadioError? error;

  bool sameAs(ShareEvent other) =>
      type == other.type && phone == other.phone && error == other.error;
}

/// Shares this PC's radio with approved phones, one at a time. The radio is
/// open only while a phone uses it.
class RemoteShareService extends ChangeNotifier {
  RemoteShareService({
    RemoteRadioStore? store,
    this.openRadio = SharedRadioPort.open,
  }) : _store = store ?? RemoteRadioStore();

  static final RemoteShareService instance = RemoteShareService();

  static const Duration _greetingTimeout = Duration(seconds: 10);
  static const Duration _retryDelay = Duration(seconds: 30);

  /// Phones that have connected but not greeted yet.
  static const int _maxWaiting = 8;

  static const int _maxEvents = 20;

  final RemoteRadioStore _store;
  final OpenRadio openRadio;

  late final RemoteAccess _access = RemoteAccess(_store.loadPhones());
  RemoteEndpoint? _endpoint;
  StreamSubscription<void>? _endpointChanges;
  Timer? _retry;
  _Session? _session;
  bool _sharing = false;
  bool _radioFailed = false;
  bool _wasOnline = false;
  final List<ShareEvent> _events = [];
  int _generation = 0;
  int _waiting = 0;
  String _phoneLabel = 'Phone';

  bool get sharing => _sharing;

  @visibleForTesting
  RemoteAccess get access => _access;

  /// Phones outside the home can reach this PC.
  bool get online => _sharing && (_endpoint?.online ?? false);

  /// The radio did not open when a phone last asked for it.
  bool get radioFailed => _radioFailed;

  List<RemotePhone> get phones => _access.phones;

  String? get activePhoneId => _session?.pipe.peerId;

  /// Since when [activePhoneId] uses the radio; null while the radio opens.
  DateTime? get activeSince => _session?.since;

  RemoteRoute? get activeRoute => _session?.pipe.route;

  /// When the radio last sent something to the phone.
  DateTime? get radioLastHeard => _session?.radioLastHeard;

  /// Newest first, since the program started.
  List<ShareEvent> get events => List.unmodifiable(_events);

  void _log(ShareEventType type, {String? phoneId, RemoteRadioError? error}) {
    final event = ShareEvent(
      DateTime.now(),
      type,
      phone: phones.where((p) => p.id == phoneId).firstOrNull?.name,
      error: error,
    );
    // A phone that keeps trying fills one line, with the last time.
    if (_events.isNotEmpty && _events.first.sameAs(event)) _events.removeAt(0);
    _events.insert(0, event);
    if (_events.length > _maxEvents) _events.removeLast();
  }

  void _onEndpointChange() {
    if (_wasOnline != online) {
      _wasOnline = online;
      _log(online ? ShareEventType.online : ShareEventType.offline);
    }
    notifyListeners();
  }

  DateTime? get codeExpires => _access.codeExpires;

  SharedRadio? get radio => _store.loadSharedRadio();

  /// Goes on sharing after a restart of the program.
  Future<void> resume() async {
    final radio = _store.loadSharedRadio();
    if (_store.sharing && radio != null) await start(radio);
  }

  Future<void> start(SharedRadio radio) async {
    if (_sharing) return;
    _sharing = true;
    _radioFailed = false;
    notifyListeners();
    await _store.saveSharedRadio(radio);
    await _store.setSharing(true);
    await _bind(++_generation);
  }

  Future<void> stop() async {
    if (!_sharing) return;
    _sharing = false;
    _wasOnline = false;
    _generation++;
    _retry?.cancel();
    _access.cancelToken();
    notifyListeners();
    await _store.setSharing(false);
    await _session?.end();
    await _endpointChanges?.cancel();
    final endpoint = _endpoint;
    _endpoint = null;
    await endpoint?.close();
    notifyListeners();
  }

  Future<void> _bind(int generation) async {
    try {
      final endpoint = await RemoteEndpoint.bind(
        await _store.pcSecret(),
        listen: true,
      );
      if (generation != _generation) {
        await endpoint.close();
        return;
      }
      _endpoint = endpoint;
      _endpointChanges = endpoint.changes.listen((_) => _onEndpointChange());
      _onEndpointChange();
      unawaited(_acceptLoop(endpoint));
    } catch (e) {
      appLogger.warn('Remote radio could not start: $e');
      if (generation != _generation) return;
      _retry = Timer(_retryDelay, () => unawaited(_bind(generation)));
    }
  }

  Future<void> _acceptLoop(RemoteEndpoint endpoint) async {
    while (true) {
      final pipe = await endpoint.accept();
      if (pipe == null) return;
      unawaited(serve(pipe));
    }
  }

  /// Lets the phone at the other end of [pipe] use the radio until either
  /// side is gone, or turns it away.
  @visibleForTesting
  Future<void> serve(RemotePipe pipe) async {
    if (_waiting >= _maxWaiting) {
      await pipe.close();
      return;
    }
    final Object? token;
    _waiting++;
    try {
      token = (await readGreeting(pipe).timeout(_greetingTimeout))['token'];
    } catch (_) {
      await pipe.close();
      return;
    } finally {
      _waiting--;
    }

    final session = _Session(pipe);
    try {
      final refused = await _admit(session, token is String ? token : null);
      if (refused != null) {
        // The radio's own line says it better.
        if (refused != RemoteRadioError.radio) {
          _log(
            ShareEventType.phoneRefused,
            phoneId: pipe.peerId,
            error: refused,
          );
          notifyListeners();
        }
        await writeGreeting(pipe, {'error': refused.name});
        await pipe.closeAfterWrite();
        return;
      }
      await writeGreeting(pipe, {'ok': true});
      appLogger.info('Remote radio: ${pipe.peerId.substring(0, 8)} connected');
      session.since = DateTime.now();
      _log(ShareEventType.phoneConnected, phoneId: pipe.peerId);
      notifyListeners();
      await session.run();
    } catch (e) {
      appLogger.warn('Remote radio session ended: $e');
    } finally {
      await session.end();
      if (session.since != null) {
        _log(
          session.radioLost
              ? ShareEventType.radioLost
              : ShareEventType.phoneDisconnected,
          phoneId: pipe.peerId,
        );
      }
      if (identical(_session, session)) {
        _session = null;
        notifyListeners();
      }
    }
  }

  Future<RemoteRadioError?> _admit(_Session session, String? token) async {
    final id = session.pipe.peerId;
    final radio = _store.loadSharedRadio();
    if (!_sharing || radio == null) return RemoteRadioError.radio;
    final refused = _access.check(
      id,
      token,
      DateTime.now(),
      newName: (number) => '$_phoneLabel $number',
    );
    if (refused != null) return refused;
    unawaited(_store.savePhones(_access.phones));
    notifyListeners();

    final current = _session;
    if (current != null) {
      if (current.pipe.peerId != id) return RemoteRadioError.busy;
      // The phone is back before its old connection has timed out here.
      await current.end();
    }
    // Taken before the radio opens, so two phones never open it together.
    _session = session;
    try {
      session.radio = await openRadio(radio);
      _radioFailed = false;
    } catch (e) {
      appLogger.warn('Remote radio: the radio did not open: $e');
      _radioFailed = true;
      _log(ShareEventType.radioFailed);
    }
    notifyListeners();
    // The phone may have been blocked, or sharing stopped, while it opened.
    if (session.ended) {
      await session.radio?.close();
      return RemoteRadioError.notApproved;
    }
    return _radioFailed ? RemoteRadioError.radio : null;
  }

  /// A new code for the next phone, which will be called [phoneLabel] and a
  /// number. Null until the PC is [online].
  RemoteRadioCode? newCode({
    required String pcName,
    required String phoneLabel,
  }) {
    final endpoint = _endpoint;
    if (!online || endpoint == null) return null;
    _phoneLabel = phoneLabel;
    final code = RemoteRadioCode(
      pcId: endpoint.id,
      token: _access.newToken(DateTime.now()),
      name: pcName,
      relayUrl: endpoint.relayUrl,
    );
    notifyListeners();
    return code;
  }

  void cancelCode() {
    _access.cancelToken();
    notifyListeners();
  }

  Future<void> renamePhone(RemotePhone phone, String name) =>
      _change(() => _access.update(phone.copyWith(name: name)));

  Future<void> setBlocked(RemotePhone phone, bool blocked) => _change(() {
    _access.update(phone.copyWith(blocked: blocked));
    if (blocked) _disconnect(phone.id);
  });

  Future<void> removePhone(RemotePhone phone) => _change(() {
    _access.remove(phone.id);
    _disconnect(phone.id);
  });

  void _disconnect(String id) {
    if (_session?.pipe.peerId == id) unawaited(_session!.end());
  }

  Future<void> _change(void Function() change) async {
    change();
    notifyListeners();
    await _store.savePhones(_access.phones);
  }
}

class _Session {
  _Session(this.pipe);

  final RemotePipe pipe;
  SharedRadioPort? radio;
  StreamSubscription<Uint8List>? _fromRadio;
  Future<void> _toPhone = Future<void>.value();
  Future<void>? _ending;

  /// When the phone got the radio.
  DateTime? since;
  DateTime? radioLastHeard;
  bool radioLost = false;

  bool get ended => _ending != null;

  Future<void> run() async {
    final radio = this.radio!;
    _fromRadio = radio.bytes.listen(
      (data) {
        radioLastHeard = DateTime.now();
        // One at a time, in order.
        _toPhone = _toPhone.then((_) => pipe.write(data));
        _toPhone.catchError((_) => end()).ignore();
      },
      onError: (_) => _loseRadio(),
      onDone: _loseRadio,
    );
    while (true) {
      final data = await pipe.read();
      if (data == null) return;
      await radio.write(data);
    }
  }

  void _loseRadio() {
    if (!ended) radioLost = true;
    unawaited(end());
  }

  Future<void> end() => _ending ??= _end();

  Future<void> _end() async {
    await _fromRadio?.cancel();
    try {
      await pipe.close();
    } finally {
      await radio?.close();
    }
  }
}
