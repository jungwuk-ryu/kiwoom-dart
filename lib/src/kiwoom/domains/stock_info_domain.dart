import 'package:kiwoom_dart/src/core/types.dart';
import 'package:kiwoom_dart/src/kiwoom/domain_base.dart';
import 'package:kiwoom_dart/src/kiwoom/metadata/endpoints.dart';

/// 종목정보(국내주식) 도메인 API입니다.
class StockInfoDomain extends KiwoomDomainBase {
  const StockInfoDomain(super.client);

  /// 키움증권 REST API `api-id: ka10001` 호출 래퍼입니다.
  ///
  /// - TR명: `주식기본정보요청`
  /// - Method/Path: `POST /api/dostk/stkinfo`
  /// - Guide: `https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=01&apiId=ka10001`
  ///
  /// 파라미터 설명(공식 요청 항목 기준):
  /// - `stkCd`: 종목코드 (`stk_cd`), 거래소별 종목코드
  ///   (예: `KRX:039490`, `NXT:039490_NX`, `SOR:039490_AL`)
  /// - `contYn`: 연속조회여부 (`cont-yn`)
  /// - `nextKey`: 연속조회키 (`next-key`)
  Future<KiwoomResponse<JsonMap>> getStockInfo({
    required String stkCd,
    String contYn = 'N',
    String nextKey = '',
  }) {
    return invoke(
      KiwoomEndpoints.getStockInfo,
      <String, dynamic>{
        'stkCd': stkCd,
      },
      contYn: contYn,
      nextKey: nextKey,
    );
  }

  /// 키움증권 REST API `api-id: ka10099` 호출 래퍼입니다.
  ///
  /// - TR명: `종목정보 리스트`
  /// - Method/Path: `POST /api/dostk/stkinfo`
  /// - Guide: `https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=01&apiId=ka10099`
  ///
  /// 파라미터 설명(공식 요청 항목 기준):
  /// - `mrktTp`: 시장구분 (`mrkt_tp`)
  ///   - `0`: 코스피, `10`: 코스닥, `30`: K-OTC, `50`: 코넥스
  ///   - `60`: ETN, `70`: 손실제한 ETN, `80`: 금현물, `90`: 변동성 ETN
  ///   - `2`: 인프라투융자, `3`: ELW, `4`: 뮤추얼펀드, `5`: 신주인수권
  ///   - `6`: 리츠종목, `7`: 신주인수권증서, `8`: ETF, `9`: 하이일드펀드
  /// - `contYn`: 연속조회여부 (`cont-yn`)
  /// - `nextKey`: 연속조회키 (`next-key`)
  Future<KiwoomResponse<JsonMap>> getStockInfoSummary({
    required String mrktTp,
    String contYn = 'N',
    String nextKey = '',
  }) {
    return invoke(
      KiwoomEndpoints.getStockInfoSummary,
      <String, dynamic>{
        'mrktTp': mrktTp,
      },
      contYn: contYn,
      nextKey: nextKey,
    );
  }
}
