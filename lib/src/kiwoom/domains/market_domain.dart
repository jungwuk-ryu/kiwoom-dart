import 'package:kiwoom_dart/src/core/types.dart';
import 'package:kiwoom_dart/src/kiwoom/domain_base.dart';
import 'package:kiwoom_dart/src/kiwoom/metadata/endpoints.dart';

/// 시세(국내주식) 도메인 API입니다.
class MarketDomain extends KiwoomDomainBase {
  const MarketDomain(super.client);

  /// 키움증권 REST API `api-id: ka10004` 호출 래퍼입니다.
  ///
  /// - TR명: `주식호가요청`
  /// - Method/Path: `POST /api/dostk/mrkcond`
  /// - Guide: `https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=02&apiId=ka10004`
  ///
  /// 파라미터 설명(공식 요청 항목 기준):
  /// - `stkCd`: 종목코드 (`stk_cd`), 거래소별 종목코드
  ///   (예: `KRX:039490`, `NXT:039490_NX`, `SOR:039490_AL`)
  /// - `contYn`: 연속조회여부 (`cont-yn`)
  /// - `nextKey`: 연속조회키 (`next-key`)
  Future<KiwoomResponse<JsonMap>> getStockQuote({
    required String stkCd,
    String contYn = 'N',
    String nextKey = '',
  }) {
    return invoke(
      KiwoomEndpoints.getStockQuote,
      <String, dynamic>{
        'stkCd': stkCd,
      },
      contYn: contYn,
      nextKey: nextKey,
    );
  }

  /// 키움증권 REST API `api-id: ka10006` 호출 래퍼입니다.
  ///
  /// - TR명: `주식시분요청`
  /// - Method/Path: `POST /api/dostk/mrkcond`
  /// - Guide: `https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=02&apiId=ka10006`
  ///
  /// 파라미터 설명(공식 요청 항목 기준):
  /// - `stkCd`: 종목코드 (`stk_cd`), 거래소별 종목코드
  ///   (예: `KRX:039490`, `NXT:039490_NX`, `SOR:039490_AL`)
  /// - `contYn`: 연속조회여부 (`cont-yn`)
  /// - `nextKey`: 연속조회키 (`next-key`)
  Future<KiwoomResponse<JsonMap>> getStockPrice({
    required String stkCd,
    String contYn = 'N',
    String nextKey = '',
  }) {
    return invoke(
      KiwoomEndpoints.getStockPrice,
      <String, dynamic>{
        'stkCd': stkCd,
      },
      contYn: contYn,
      nextKey: nextKey,
    );
  }
}
