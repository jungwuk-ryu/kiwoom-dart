import 'package:kiwoom_dart/src/core/types.dart';
import 'package:kiwoom_dart/src/kiwoom/domain_base.dart';
import 'package:kiwoom_dart/src/kiwoom/metadata/endpoints.dart';

/// 차트(국내주식) 도메인 API입니다.
class ChartDomain extends KiwoomDomainBase {
  const ChartDomain(super.client);

  /// 키움증권 REST API `api-id: ka10079` 호출 래퍼입니다.
  ///
  /// - TR명: `주식틱차트조회요청`
  /// - Method/Path: `POST /api/dostk/chart`
  /// - Guide: `https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=07&apiId=ka10079`
  ///
  /// 파라미터 설명(공식 요청 항목 기준):
  /// - `stkCd`: 종목코드 (`stk_cd`), 거래소별 종목코드
  ///   (예: `KRX:039490`, `NXT:039490_NX`, `SOR:039490_AL`)
  /// - `ticScope`: 틱범위 (`tic_scope`), `1`, `3`, `5`, `10`, `30`
  /// - `updStkpcTp`: 수정주가구분 (`upd_stkpc_tp`), `0` 또는 `1`
  /// - `contYn`: 연속조회여부 (`cont-yn`)
  /// - `nextKey`: 연속조회키 (`next-key`)
  Future<KiwoomResponse<JsonMap>> getStockTick({
    required String stkCd,
    required int ticScope,
    String updStkpcTp = '0',
    String contYn = 'N',
    String nextKey = '',
  }) {
    return invoke(
      KiwoomEndpoints.getStockTick,
      <String, dynamic>{
        'stkCd': stkCd,
        'ticScope': ticScope,
        'updStkpcTp': updStkpcTp,
      },
      contYn: contYn,
      nextKey: nextKey,
    );
  }

  /// 키움증권 REST API `api-id: ka10080` 호출 래퍼입니다.
  ///
  /// - TR명: `주식분봉차트조회요청`
  /// - Method/Path: `POST /api/dostk/chart`
  /// - Guide: `https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=07&apiId=ka10080`
  ///
  /// 파라미터 설명(공식 요청 항목 기준):
  /// - `stkCd`: 종목코드 (`stk_cd`), 거래소별 종목코드
  ///   (예: `KRX:039490`, `NXT:039490_NX`, `SOR:039490_AL`)
  /// - `ticScope`: 틱범위 (`tic_scope`), `1`, `3`, `5`, `10`, `15`, `30`, `45`, `60`
  /// - `updStkpcTp`: 수정주가구분 (`upd_stkpc_tp`), `0` 또는 `1`
  /// - `baseDt`: 기준일자 (`base_dt`, 선택), `YYYYMMDD`
  /// - `contYn`: 연속조회여부 (`cont-yn`)
  /// - `nextKey`: 연속조회키 (`next-key`)
  Future<KiwoomResponse<JsonMap>> getStockMinute({
    required String stkCd,
    required int ticScope,
    String updStkpcTp = '0',
    String baseDt = '',
    String contYn = 'N',
    String nextKey = '',
  }) {
    return invoke(
      KiwoomEndpoints.getStockMinute,
      <String, dynamic>{
        'stkCd': stkCd,
        'ticScope': ticScope,
        'updStkpcTp': updStkpcTp,
        'baseDt': baseDt,
      },
      contYn: contYn,
      nextKey: nextKey,
    );
  }

  /// 키움증권 REST API `api-id: ka10081` 호출 래퍼입니다.
  ///
  /// - TR명: `주식일봉차트조회요청`
  /// - Method/Path: `POST /api/dostk/chart`
  /// - Guide: `https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=07&apiId=ka10081`
  ///
  /// 파라미터 설명(공식 요청 항목 기준):
  /// - `stkCd`: 종목코드 (`stk_cd`), 거래소별 종목코드
  ///   (예: `KRX:039490`, `NXT:039490_NX`, `SOR:039490_AL`)
  /// - `baseDt`: 기준일자 (`base_dt`), `YYYYMMDD`
  /// - `updStkpcTp`: 수정주가구분 (`upd_stkpc_tp`), `0` 또는 `1`
  /// - `contYn`: 연속조회여부 (`cont-yn`)
  /// - `nextKey`: 연속조회키 (`next-key`)
  Future<KiwoomResponse<JsonMap>> getStockDaily({
    required String stkCd,
    required String baseDt,
    String updStkpcTp = '1',
    String contYn = 'N',
    String nextKey = '',
  }) {
    return invoke(
      KiwoomEndpoints.getStockDaily,
      <String, dynamic>{
        'stkCd': stkCd,
        'baseDt': baseDt,
        'updStkpcTp': updStkpcTp,
      },
      contYn: contYn,
      nextKey: nextKey,
    );
  }
}
