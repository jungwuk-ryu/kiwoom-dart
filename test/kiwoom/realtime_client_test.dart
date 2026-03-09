import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:kiwoom_dart/kiwoom_dart.dart';
import 'package:test/test.dart';

import '../support/fake_token_provider.dart';

void main() {
  group('KiwoomRealtimeClient', () {
    test('connects and sends LOGIN payload', () async {
      final server = await _MockRealtimeServer.start();
      addTearDown(server.close);

      final client = _newClient(server.uri);
      addTearDown(client.dispose);

      await client.realtime.connect();

      final login = await server.nextMessage('LOGIN');
      expect(login['token'], 'token-1');
      expect(client.realtime.isConnected, isTrue);
    });

    test('echoes PING frames back to the server', () async {
      final server = await _MockRealtimeServer.start();
      addTearDown(server.close);

      final client = _newClient(server.uri);
      addTearDown(client.dispose);

      await client.realtime.connect();
      await server.send(<String, dynamic>{'trnm': 'PING'});

      final echoed = await server.nextMessage('PING');
      expect(echoed['trnm'], 'PING');
    });

    test('fetches condition search lists and parses entries', () async {
      final server = await _MockRealtimeServer.start(
        onMessage: (message, socket) {
          if (message['trnm'] == 'CNSRLST') {
            socket.add(
              jsonEncode(<String, dynamic>{
                'trnm': 'CNSRLST',
                'return_code': 0,
                'return_msg': '',
                'data': <List<String>>[
                  <String>['0', 'Condition A'],
                  <String>['1', 'Condition B'],
                ],
              }),
            );
          }
        },
      );
      addTearDown(server.close);

      final client = _newClient(server.uri);
      addTearDown(client.dispose);

      final lists = await client.realtime.fetchConditionList();

      expect(lists, hasLength(2));
      expect(lists.first.sequence, '0');
      expect(lists.first.name, 'Condition A');
    });

    test('registers realtime subscriptions and emits REAL events', () async {
      final server = await _MockRealtimeServer.start(
        onMessage: (message, socket) {
          if (message['trnm'] == 'REG') {
            socket.add(
              jsonEncode(<String, dynamic>{
                'trnm': 'REG',
                'return_code': 0,
                'return_msg': '',
              }),
            );
            socket.add(
              jsonEncode(<String, dynamic>{
                'trnm': 'REAL',
                'data': <JsonMap>[
                  <String, dynamic>{
                    'type': '0B',
                    'name': '주식체결',
                    'item': '005930',
                    'values': <String, dynamic>{
                      '20': '165208',
                      '10': '-20800',
                    },
                  },
                ],
              }),
            );
          }
        },
      );
      addTearDown(server.close);

      final client = _newClient(server.uri);
      addTearDown(client.dispose);

      final eventFuture = client.realtime.events.first;
      await client.realtime.register(
        groupNo: '1',
        data: const <KiwoomRealtimeRegistration>[
          KiwoomRealtimeRegistration(
            items: <String>['005930'],
            types: <String>['0B'],
          ),
        ],
      );

      final event = await eventFuture;
      expect(event.type, '0B');
      expect(event.item, '005930');
      expect(event.values['10'], '-20800');

      final reg = await server.nextMessage('REG');
      final regData = (reg['data'] as List<dynamic>).first as Map<dynamic, dynamic>;
      expect(regData['item'], <String>['005930']);
      expect(regData['type'], <String>['0B']);
    });

    test('requests realtime condition search and clears it', () async {
      final server = await _MockRealtimeServer.start(
        onMessage: (message, socket) {
          if (message['trnm'] == 'CNSRREQ') {
            socket.add(
              jsonEncode(<String, dynamic>{
                'trnm': 'CNSRREQ',
                'seq': message['seq'],
                'return_code': 0,
                'data': <JsonMap>[
                  <String, dynamic>{'jmcode': 'A005930'},
                  <String, dynamic>{'jmcode': 'A000660'},
                ],
              }),
            );
          }
          if (message['trnm'] == 'CNSRCLR') {
            socket.add(
              jsonEncode(<String, dynamic>{
                'trnm': 'CNSRCLR',
                'seq': message['seq'],
                'return_code': 0,
                'return_msg': '',
              }),
            );
          }
        },
      );
      addTearDown(server.close);

      final client = _newClient(server.uri);
      addTearDown(client.dispose);

      final result = await client.realtime.requestConditionRealtime(
        sequence: '4',
      );
      expect(result.sequence, '4');
      expect(result.rows, hasLength(2));
      expect(result.rows.first['jmcode'], 'A005930');

      final clear = await client.realtime.clearConditionRealtime(sequence: '4');
      expect(clear.trnm, 'CNSRCLR');
      expect(clear.returnCode, 0);
    });

    test('sends REMOVE payload for registered subscriptions', () async {
      final server = await _MockRealtimeServer.start(
        onMessage: (message, socket) {
          if (message['trnm'] == 'REMOVE') {
            socket.add(
              jsonEncode(<String, dynamic>{
                'trnm': 'REMOVE',
                'return_code': 0,
                'return_msg': '',
              }),
            );
          }
        },
      );
      addTearDown(server.close);

      final client = _newClient(server.uri);
      addTearDown(client.dispose);

      await client.realtime.remove(
        groupNo: '9',
        data: const <KiwoomRealtimeRegistration>[
          KiwoomRealtimeRegistration(
            items: <String>['005930'],
            types: <String>['0B'],
          ),
        ],
      );

      final remove = await server.nextMessage('REMOVE');
      expect(remove['grp_no'], '9');
    });

    test('throws authentication error when LOGIN fails', () async {
      final server = await _MockRealtimeServer.start(loginReturnCode: 401);
      addTearDown(server.close);

      final client = _newClient(server.uri);
      addTearDown(client.dispose);

      await expectLater(
        client.realtime.connect,
        throwsA(isA<KiwoomAuthenticationError>()),
      );
    });
  });
}

KiwoomClient _newClient(Uri realtimeUri) {
  return KiwoomClient.withTokenProvider(
    tokenProvider: FakeTokenProvider('token-1'),
    options: KiwoomClientOptions(
      env: KiwoomEnv.mock,
      realtimeUri: realtimeUri,
    ),
  );
}

class _MockRealtimeServer {
  _MockRealtimeServer._(this._server, this._onMessage);

  final HttpServer _server;
  final void Function(JsonMap message, WebSocket socket)? _onMessage;
  final StreamController<JsonMap> _messages =
      StreamController<JsonMap>.broadcast();
  final List<JsonMap> _history = <JsonMap>[];

  WebSocket? _socket;

  Uri get uri => Uri.parse('ws://127.0.0.1:${_server.port}/api/dostk/websocket');

  static Future<_MockRealtimeServer> start({
    void Function(JsonMap message, WebSocket socket)? onMessage,
    int loginReturnCode = 0,
  }) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final mock = _MockRealtimeServer._(server, onMessage)
      .._loginReturnCode = loginReturnCode;
    server.listen(mock._handleRequest);
    return mock;
  }

  int _loginReturnCode = 0;

  Future<JsonMap> nextMessage(String trnm) {
    final existing = _history.where((message) => message['trnm'] == trnm);
    if (existing.isNotEmpty) {
      return Future<JsonMap>.value(existing.last);
    }
    return _messages.stream.firstWhere((message) => message['trnm'] == trnm);
  }

  Future<void> send(JsonMap payload) async {
    final socket = _socket;
    if (socket == null) {
      throw StateError('WebSocket has not connected yet.');
    }
    socket.add(jsonEncode(payload));
  }

  Future<void> close() async {
    await _socket?.close();
    await _server.close(force: true);
    await _messages.close();
  }

  Future<void> _handleRequest(HttpRequest request) async {
    final socket = await WebSocketTransformer.upgrade(request);
    _socket = socket;
    socket.listen((data) {
      final decoded = jsonDecode(data.toString()) as Map;
      final message = decoded.map(
        (key, value) => MapEntry(key.toString(), value),
      );
      _history.add(message);
      _messages.add(message);

      if (message['trnm'] == 'LOGIN') {
        socket.add(
          jsonEncode(<String, dynamic>{
            'trnm': 'LOGIN',
            'return_code': _loginReturnCode,
            'return_msg': _loginReturnCode == 0 ? '' : 'login failed',
          }),
        );
      }

      _onMessage?.call(message, socket);
    });
  }
}
