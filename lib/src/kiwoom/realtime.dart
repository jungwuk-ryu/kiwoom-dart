import 'dart:async';
import 'dart:convert';

import 'package:kiwoom_dart/src/auth/token_provider.dart';
import 'package:kiwoom_dart/src/core/errors.dart';
import 'package:kiwoom_dart/src/core/types.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class KiwoomRealtimeRegistration {
  const KiwoomRealtimeRegistration({
    required this.items,
    required this.types,
  });

  final List<String> items;
  final List<String> types;

  JsonMap toJson() {
    return <String, dynamic>{
      'item': items,
      'type': types,
    };
  }
}

class KiwoomRealtimeEntry {
  const KiwoomRealtimeEntry({
    required this.type,
    required this.name,
    required this.item,
    required this.values,
  });

  final String type;
  final String name;
  final String item;
  final JsonMap values;
}

class KiwoomRealtimeFrame {
  const KiwoomRealtimeFrame({
    required this.trnm,
    required this.data,
    required this.raw,
    this.returnCode,
    this.returnMessage,
  });

  final String trnm;
  final int? returnCode;
  final String? returnMessage;
  final List<dynamic> data;
  final JsonMap raw;

  bool get isRealtime => trnm == 'REAL';

  List<KiwoomRealtimeEntry> get realtimeEntries {
    return data
        .whereType<Map>()
        .map((entry) => entry.map(
              (key, value) => MapEntry(key.toString(), value),
            ))
        .where(
          (entry) =>
              entry.containsKey('type') &&
              entry.containsKey('name') &&
              entry.containsKey('item') &&
              entry['values'] is Map,
        )
        .map((entry) {
          final values = (entry['values'] as Map).map(
            (key, value) => MapEntry(key.toString(), value),
          );
          return KiwoomRealtimeEntry(
            type: entry['type'].toString(),
            name: entry['name'].toString(),
            item: entry['item'].toString(),
            values: values,
          );
        })
        .toList(growable: false);
  }
}

class KiwoomConditionSearchListItem {
  const KiwoomConditionSearchListItem({
    required this.sequence,
    required this.name,
  });

  final String sequence;
  final String name;
}

class KiwoomConditionSearchResult {
  const KiwoomConditionSearchResult({
    required this.sequence,
    required this.rows,
    this.contYn,
    this.nextKey,
  });

  final String sequence;
  final String? contYn;
  final String? nextKey;
  final List<JsonMap> rows;
}

class KiwoomRealtimeClient {
  KiwoomRealtimeClient.internal({
    required TokenProvider tokenProvider,
    required Uri uri,
    required Duration timeout,
  })  : _tokenProvider = tokenProvider,
        _uri = uri,
        _timeout = timeout;

  final TokenProvider _tokenProvider;
  final Uri _uri;
  final Duration _timeout;
  final StreamController<KiwoomRealtimeFrame> _framesController =
      StreamController<KiwoomRealtimeFrame>.broadcast();
  final StreamController<KiwoomRealtimeEntry> _eventsController =
      StreamController<KiwoomRealtimeEntry>.broadcast();

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Future<void> _requestChain = Future<void>.value();
  Completer<KiwoomRealtimeFrame>? _pendingRequest;
  bool Function(KiwoomRealtimeFrame frame)? _pendingMatcher;
  bool _connected = false;
  bool _disposed = false;

  Stream<KiwoomRealtimeFrame> get frames => _framesController.stream;

  Stream<KiwoomRealtimeEntry> get events => _eventsController.stream;

  bool get isConnected => _connected;

  Future<void> connect() async {
    await _enqueue(() async {
      _assertNotDisposed();
      if (_connected) {
        return;
      }
      await _openAndLogin();
    });
  }

  Future<void> _openAndLogin() async {
    _assertNotDisposed();
    if (_connected) {
      return;
    }

    final channel = WebSocketChannel.connect(_uri);
    try {
      await channel.ready.timeout(_timeout);
    } on TimeoutException catch (error) {
      throw KiwoomTimeoutError('Realtime connection timeout', cause: error);
    } catch (error) {
      throw KiwoomNetworkError('Realtime connection failed', cause: error);
    }

    _channel = channel;
    _subscription = channel.stream.listen(
      _handleMessage,
      onError: _handleError,
      onDone: _handleDone,
    );
    _connected = true;

    final token = await _tokenProvider.getToken();
    final loginFrame = await _performRequest(
      <String, dynamic>{
        'trnm': 'LOGIN',
        'token': token,
      },
      matcher: (frame) => frame.trnm == 'LOGIN',
    );
    _throwIfRequestFailed('LOGIN', loginFrame);
  }

  Future<void> disconnect() async {
    if (!_connected && _channel == null) {
      return;
    }

    _connected = false;
    final pending = _pendingRequest;
    if (pending != null && !pending.isCompleted) {
      pending.completeError(
        StateError('Realtime request was interrupted by disconnect.'),
      );
    }
    _pendingRequest = null;
    _pendingMatcher = null;

    final subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();

    final channel = _channel;
    _channel = null;
    await channel?.sink.close();
  }

  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    unawaited(disconnect());
    unawaited(_framesController.close());
    unawaited(_eventsController.close());
  }

  Future<KiwoomRealtimeFrame> register({
    required String groupNo,
    String refresh = '1',
    required List<KiwoomRealtimeRegistration> data,
  }) {
    return _request(
      <String, dynamic>{
        'trnm': 'REG',
        'grp_no': groupNo,
        'refresh': refresh,
        'data': data.map((entry) => entry.toJson()).toList(growable: false),
      },
      matcher: (frame) => frame.trnm == 'REG',
    ).then((frame) {
      _throwIfRequestFailed('REG', frame);
      return frame;
    });
  }

  Future<KiwoomRealtimeFrame> remove({
    required String groupNo,
    List<KiwoomRealtimeRegistration>? data,
  }) {
    final payload = <String, dynamic>{
      'trnm': 'REMOVE',
      'grp_no': groupNo,
    };
    if (data != null && data.isNotEmpty) {
      payload['data'] =
          data.map((entry) => entry.toJson()).toList(growable: false);
    }

    return _request(
      payload,
      matcher: (frame) => frame.trnm == 'REMOVE',
    ).then((frame) {
      _throwIfRequestFailed('REMOVE', frame);
      return frame;
    });
  }

  Future<List<KiwoomConditionSearchListItem>> fetchConditionList() async {
    final frame = await _request(
      <String, dynamic>{'trnm': 'CNSRLST'},
      matcher: (response) => response.trnm == 'CNSRLST',
    );
    _throwIfRequestFailed('CNSRLST', frame);

    return frame.data.map((entry) {
      if (entry is! List || entry.length < 2) {
        throw KiwoomValidationError(
          'Condition list response contained an invalid item.',
          responseBody: frame.raw,
        );
      }
      return KiwoomConditionSearchListItem(
        sequence: entry.first.toString(),
        name: entry[1].toString(),
      );
    }).toList(growable: false);
  }

  Future<KiwoomConditionSearchResult> requestConditionSearch({
    required String sequence,
    String searchType = '0',
    String market = 'K',
    String contYn = 'N',
    String nextKey = '',
  }) async {
    final frame = await _request(
      <String, dynamic>{
        'trnm': 'CNSRREQ',
        'seq': sequence,
        'search_type': searchType,
        'stex_tp': market,
        'cont_yn': contYn,
        'next_key': nextKey,
      },
      matcher: (response) => response.trnm == 'CNSRREQ',
    );
    _throwIfRequestFailed('CNSRREQ', frame);
    return _parseConditionSearchResult(frame);
  }

  Future<KiwoomConditionSearchResult> requestConditionRealtime({
    required String sequence,
    String market = 'K',
  }) async {
    final frame = await _request(
      <String, dynamic>{
        'trnm': 'CNSRREQ',
        'seq': sequence,
        'search_type': '1',
        'stex_tp': market,
      },
      matcher: (response) => response.trnm == 'CNSRREQ',
    );
    _throwIfRequestFailed('CNSRREQ', frame);
    return _parseConditionSearchResult(frame);
  }

  Future<KiwoomRealtimeFrame> clearConditionRealtime({
    required String sequence,
  }) {
    return _request(
      <String, dynamic>{
        'trnm': 'CNSRCLR',
        'seq': sequence,
      },
      matcher: (frame) => frame.trnm == 'CNSRCLR',
    ).then((frame) {
      _throwIfRequestFailed('CNSRCLR', frame);
      return frame;
    });
  }

  Future<KiwoomRealtimeFrame> _request(
    JsonMap payload, {
    required bool Function(KiwoomRealtimeFrame frame) matcher,
  }) {
    return _enqueue(() async {
      if (!_connected) {
        await _openAndLogin();
      }
      return _performRequest(payload, matcher: matcher);
    });
  }

  Future<KiwoomRealtimeFrame> _performRequest(
    JsonMap payload, {
    required bool Function(KiwoomRealtimeFrame frame) matcher,
  }) async {
    final completer = Completer<KiwoomRealtimeFrame>();
    _pendingRequest = completer;
    _pendingMatcher = matcher;

    try {
      _sendJson(payload);
      return await completer.future.timeout(_timeout);
    } on TimeoutException catch (error) {
      throw KiwoomTimeoutError(
        'Realtime request timeout: ${payload['trnm']}',
        cause: error,
        responseBody: payload,
      );
    } finally {
      _pendingRequest = null;
      _pendingMatcher = null;
    }
  }

  Future<T> _enqueue<T>(Future<T> Function() action) {
    final future = _requestChain.then((_) => action());
    _requestChain = future.then<void>((_) {}, onError: (_, __) {});
    return future;
  }

  void _sendJson(JsonMap payload) {
    final channel = _channel;
    if (channel == null) {
      throw StateError('Realtime channel is not connected.');
    }
    channel.sink.add(jsonEncode(payload));
  }

  void _handleMessage(dynamic rawMessage) {
    if (rawMessage is! String) {
      throw KiwoomValidationError(
        'Realtime client received a non-text WebSocket frame.',
      );
    }

    final frame = _parseFrame(rawMessage);
    if (!_framesController.isClosed) {
      _framesController.add(frame);
    }

    if (frame.trnm == 'PING') {
      _sendJson(frame.raw);
      return;
    }

    if (frame.isRealtime && !_eventsController.isClosed) {
      for (final entry in frame.realtimeEntries) {
        _eventsController.add(entry);
      }
    }

    final pending = _pendingRequest;
    final matcher = _pendingMatcher;
    if (pending != null && matcher != null && !pending.isCompleted) {
      if (matcher(frame)) {
        pending.complete(frame);
      }
    }
  }

  void _handleError(Object error, StackTrace stackTrace) {
    final pending = _pendingRequest;
    if (pending != null && !pending.isCompleted) {
      pending.completeError(
        KiwoomNetworkError('Realtime stream error', cause: error),
        stackTrace,
      );
    }
    _connected = false;
  }

  void _handleDone() {
    final pending = _pendingRequest;
    if (pending != null && !pending.isCompleted) {
      pending.completeError(
        StateError('Realtime channel closed while waiting for a response.'),
      );
    }
    _connected = false;
  }

  KiwoomRealtimeFrame _parseFrame(String rawMessage) {
    final decoded = jsonDecode(rawMessage);
    if (decoded is! Map) {
      throw KiwoomValidationError(
        'Realtime response was not a JSON object.',
        responseBody: rawMessage,
      );
    }

    final raw = decoded.map((key, value) => MapEntry(key.toString(), value));
    final data = raw['data'];
    return KiwoomRealtimeFrame(
      trnm: raw['trnm']?.toString() ?? '',
      returnCode: _parseInt(raw['return_code']),
      returnMessage: raw['return_msg']?.toString(),
      data: data is List ? List<dynamic>.from(data) : <dynamic>[],
      raw: raw,
    );
  }

  KiwoomConditionSearchResult _parseConditionSearchResult(
    KiwoomRealtimeFrame frame,
  ) {
    final rows = frame.data.whereType<Map>().map((entry) {
      return entry.map((key, value) => MapEntry(key.toString(), value));
    }).toList(growable: false);

    return KiwoomConditionSearchResult(
      sequence: frame.raw['seq']?.toString() ?? '',
      contYn: frame.raw['cont_yn']?.toString(),
      nextKey: frame.raw['next_key']?.toString(),
      rows: rows,
    );
  }

  void _throwIfRequestFailed(String requestName, KiwoomRealtimeFrame frame) {
    final code = frame.returnCode;
    if (code == null || code == 0) {
      return;
    }

    final message = frame.returnMessage ?? 'Realtime request failed.';
    if (requestName == 'LOGIN') {
      throw KiwoomAuthenticationError(message, responseBody: frame.raw);
    }
    throw KiwoomApiError(message, responseBody: frame.raw);
  }

  int? _parseInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is String) {
      return int.tryParse(value);
    }
    return null;
  }

  void _assertNotDisposed() {
    if (_disposed) {
      throw StateError('KiwoomRealtimeClient has already been disposed.');
    }
  }
}
