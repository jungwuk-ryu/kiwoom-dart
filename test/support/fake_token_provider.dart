import 'package:kiwoom_open_api_rest/kiwoom_open_api_rest.dart';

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
