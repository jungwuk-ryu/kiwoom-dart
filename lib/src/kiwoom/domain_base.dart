import 'package:kiwoom_dart/src/core/types.dart';
import 'package:kiwoom_dart/src/kiwoom/client.dart';

/// 모든 도메인 래퍼가 공유하는 기본 클래스입니다.
abstract class KiwoomDomainBase {
  const KiwoomDomainBase(this.client);

  final KiwoomClient client;

  /// 주어진 엔드포인트 정의와 입력으로 단건 요청을 실행합니다.
  ///
  /// `contYn`/`nextKey`를 지정하면 연속조회 헤더 입력이 우선 적용됩니다.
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
