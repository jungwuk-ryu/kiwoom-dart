import 'package:kiwoom_open_api_rest/src/core/types.dart';
import 'package:kiwoom_open_api_rest/src/kiwoom/client.dart';

abstract class KiwoomDomainBase {
  const KiwoomDomainBase(this.client);

  final KiwoomClient client;

  Future<KiwoomResponse<JsonMap>> invoke(
    KiwoomEndpointDefinition endpoint,
    JsonMap input, {
    String? contYn,
    String? nextKey,
  }) {
    return client.invokeRaw(
      endpoint,
      input,
      contYn: contYn,
      nextKey: nextKey,
    );
  }
}
