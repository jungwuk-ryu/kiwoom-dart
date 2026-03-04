import 'package:kiwoom_dart/kiwoom_dart.dart';

class FakeTokenProvider implements TokenProvider {
  FakeTokenProvider(this.token);

  String token;

  @override
  Future<String> getToken() async => token;

  @override
  Future<void> invalidate() async {
    token = '';
  }
}
