import 'package:kiwoom_dart/src/core/types.dart';
import 'package:kiwoom_dart/src/kiwoom/domain_base.dart';
import 'package:kiwoom_dart/src/kiwoom/metadata/endpoints.dart';

/// 계좌(국내주식) 도메인 API입니다.
class AccountDomain extends KiwoomDomainBase {
  const AccountDomain(super.client);

  /// 키움증권 REST API `api-id: ka10075` 호출 래퍼입니다.
  ///
  /// - TR명: `미체결요청`
  /// - Method/Path: `POST /api/dostk/acnt`
  /// - Guide: `https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=08&apiId=ka10075`
  ///
  /// 파라미터 설명(공식 요청 항목 기준):
  /// - `allStkTp`: 전체종목구분 (`all_stk_tp`), `0`:전체, `1`:종목
  /// - `trdeTp`: 매매구분 (`trde_tp`), `0`:전체, `1`:매도, `2`:매수
  /// - `stexTp`: 거래소구분 (`stex_tp`), `0`:통합, `1`:KRX, `2`:NXT
  /// - `stkCd`: 종목코드 (`stk_cd`)
  /// - `contYn`: 연속조회여부 (`cont-yn`)
  /// - `nextKey`: 연속조회키 (`next-key`)
  Future<KiwoomResponse<JsonMap>> getUnexecuted({
    required String allStkTp,
    required String trdeTp,
    required String stexTp,
    String stkCd = '',
    String contYn = 'N',
    String nextKey = '',
  }) {
    return invoke(
      KiwoomEndpoints.getUnexecuted,
      <String, dynamic>{
        'allStkTp': allStkTp,
        'trdeTp': trdeTp,
        'stexTp': stexTp,
        'stkCd': stkCd,
      },
      contYn: contYn,
      nextKey: nextKey,
    );
  }

  /// 키움증권 REST API `api-id: ka10076` 호출 래퍼입니다.
  ///
  /// - TR명: `체결요청`
  /// - Method/Path: `POST /api/dostk/acnt`
  /// - Guide: `https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=08&apiId=ka10076`
  ///
  /// 파라미터 설명(공식 요청 항목 기준):
  /// - `qryTp`: 조회구분 (`qry_tp`), `0`:전체, `1`:종목
  /// - `sellTp`: 매도수구분 (`sell_tp`), `0`:전체, `1`:매도, `2`:매수
  /// - `stexTp`: 거래소구분 (`stex_tp`), `0`:통합, `1`:KRX, `2`:NXT
  /// - `stkCd`: 종목코드 (`stk_cd`)
  /// - `ordNo`: 주문번호 (`ord_no`)
  /// - `contYn`: 연속조회여부 (`cont-yn`)
  /// - `nextKey`: 연속조회키 (`next-key`)
  Future<KiwoomResponse<JsonMap>> getExecuted({
    required String qryTp,
    required String sellTp,
    required String stexTp,
    String stkCd = '',
    String ordNo = '',
    String contYn = 'N',
    String nextKey = '',
  }) {
    return invoke(
      KiwoomEndpoints.getExecuted,
      <String, dynamic>{
        'qryTp': qryTp,
        'sellTp': sellTp,
        'stexTp': stexTp,
        'stkCd': stkCd,
        'ordNo': ordNo,
      },
      contYn: contYn,
      nextKey: nextKey,
    );
  }

  /// 키움증권 REST API `api-id: kt00004` 호출 래퍼입니다.
  ///
  /// - TR명: `계좌평가현황요청`
  /// - Method/Path: `POST /api/dostk/acnt`
  /// - Guide: `https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=08&apiId=kt00004`
  ///
  /// 파라미터 설명(공식 요청 항목 기준):
  /// - `qryTp`: 상장폐지조회구분 (`qry_tp`), `0`:전체, `1`:상장폐지종목제외
  /// - `dmstStexTp`: 국내거래소구분 (`dmst_stex_tp`), `KRX` 또는 `NXT`
  /// - `contYn`: 연속조회여부 (`cont-yn`)
  /// - `nextKey`: 연속조회키 (`next-key`)
  Future<KiwoomResponse<JsonMap>> getAccountEvaluationStatus({
    required String qryTp,
    required String dmstStexTp,
    String contYn = 'N',
    String nextKey = '',
  }) {
    return invoke(
      KiwoomEndpoints.getAccountEvaluationStatus,
      <String, dynamic>{
        'qryTp': qryTp,
        'dmstStexTp': dmstStexTp,
      },
      contYn: contYn,
      nextKey: nextKey,
    );
  }
}
