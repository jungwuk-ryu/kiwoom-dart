import 'package:kiwoom_dart/src/core/errors.dart';
import 'package:kiwoom_dart/src/core/types.dart';
import 'package:kiwoom_dart/src/kiwoom/domain_base.dart';
import 'package:kiwoom_dart/src/kiwoom/metadata/endpoints.dart';

/// 주문(국내주식) 도메인 API입니다.
class OrderDomain extends KiwoomDomainBase {
  OrderDomain(super.client);

  final Set<String> _seenIdempotencyKeys = <String>{};

  /// 키움증권 REST API `api-id: kt10000` 호출 래퍼입니다.
  ///
  /// - TR명: `주식 매수주문`
  /// - Method/Path: `POST /api/dostk/ordr`
  /// - Guide: `https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=13&apiId=kt10000`
  ///
  /// 파라미터 설명(공식 요청 항목 기준):
  /// - `dmstStexTp`: 국내거래소구분 (`dmst_stex_tp`), `KRX`, `NXT`, `SOR`
  /// - `stkCd`: 종목코드 (`stk_cd`)
  /// - `ordQty`: 주문수량 (`ord_qty`)
  /// - `trdeTp`: 매매구분 (`trde_tp`)
  ///   - `0`: 보통, `3`: 시장가, `5`: 조건부지정가
  ///   - `81`: 장마감후시간외, `61`: 장시작전시간외, `62`: 시간외단일가
  ///   - `6`: 최유리지정가, `7`: 최우선지정가
  ///   - `10`: 보통(IOC), `13`: 시장가(IOC), `16`: 최유리(IOC)
  ///   - `20`: 보통(FOK), `23`: 시장가(FOK), `26`: 최유리(FOK)
  ///   - `28`: 스톱지정가, `29`: 중간가, `30`: 중간가(IOC), `31`: 중간가(FOK)
  /// - `ordUv`: 주문단가 (`ord_uv`)
  /// - `condUv`: 조건단가 (`cond_uv`)
  /// - `contYn`: 연속조회여부 (`cont-yn`)
  /// - `nextKey`: 연속조회키 (`next-key`)
  ///
  /// 추가 안전 기능:
  /// - `dryRun == true`면 원격 호출 없이 준비된 요청 본문/헤더를 반환합니다.
  /// - `idempotencyKey`가 중복되면 `KiwoomValidationError`를 발생시킵니다.
  Future<KiwoomResponse<JsonMap>> buy({
    required String dmstStexTp,
    required String stkCd,
    required int ordQty,
    required String trdeTp,
    String ordUv = '',
    String condUv = '',
    String contYn = 'N',
    String nextKey = '',
    String? idempotencyKey,
    bool dryRun = false,
  }) {
    _validateQuantity(ordQty);
    _validateOrderAmount(ordQty: ordQty, unitPrice: ordUv);
    return _submitOrder(
      endpoint: KiwoomEndpoints.requestBuyOrder,
      input: <String, dynamic>{
        'dmstStexTp': dmstStexTp,
        'stkCd': stkCd,
        'ordQty': ordQty,
        'trdeTp': trdeTp,
        'ordUv': ordUv,
        'condUv': condUv,
      },
      contYn: contYn,
      nextKey: nextKey,
      idempotencyKey: idempotencyKey,
      dryRun: dryRun,
    );
  }

  /// 키움증권 REST API `api-id: kt10001` 호출 래퍼입니다.
  ///
  /// - TR명: `주식 매도주문`
  /// - Method/Path: `POST /api/dostk/ordr`
  /// - Guide: `https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=13&apiId=kt10001`
  ///
  /// 파라미터 설명(공식 요청 항목 기준):
  /// - `dmstStexTp`: 국내거래소구분 (`dmst_stex_tp`), `KRX`, `NXT`, `SOR`
  /// - `stkCd`: 종목코드 (`stk_cd`)
  /// - `ordQty`: 주문수량 (`ord_qty`)
  /// - `trdeTp`: 매매구분 (`trde_tp`)
  ///   - `0`: 보통, `3`: 시장가, `5`: 조건부지정가
  ///   - `81`: 장마감후시간외, `61`: 장시작전시간외, `62`: 시간외단일가
  ///   - `6`: 최유리지정가, `7`: 최우선지정가
  ///   - `10`: 보통(IOC), `13`: 시장가(IOC), `16`: 최유리(IOC)
  ///   - `20`: 보통(FOK), `23`: 시장가(FOK), `26`: 최유리(FOK)
  ///   - `28`: 스톱지정가, `29`: 중간가, `30`: 중간가(IOC), `31`: 중간가(FOK)
  /// - `ordUv`: 주문단가 (`ord_uv`)
  /// - `condUv`: 조건단가 (`cond_uv`)
  /// - `contYn`: 연속조회여부 (`cont-yn`)
  /// - `nextKey`: 연속조회키 (`next-key`)
  ///
  /// 추가 안전 기능:
  /// - `dryRun == true`면 원격 호출 없이 준비된 요청 본문/헤더를 반환합니다.
  /// - `idempotencyKey`가 중복되면 `KiwoomValidationError`를 발생시킵니다.
  Future<KiwoomResponse<JsonMap>> sell({
    required String dmstStexTp,
    required String stkCd,
    required int ordQty,
    required String trdeTp,
    String ordUv = '',
    String condUv = '',
    String contYn = 'N',
    String nextKey = '',
    String? idempotencyKey,
    bool dryRun = false,
  }) {
    _validateQuantity(ordQty);
    _validateOrderAmount(ordQty: ordQty, unitPrice: ordUv);
    return _submitOrder(
      endpoint: KiwoomEndpoints.requestSellOrder,
      input: <String, dynamic>{
        'dmstStexTp': dmstStexTp,
        'stkCd': stkCd,
        'ordQty': ordQty,
        'trdeTp': trdeTp,
        'ordUv': ordUv,
        'condUv': condUv,
      },
      contYn: contYn,
      nextKey: nextKey,
      idempotencyKey: idempotencyKey,
      dryRun: dryRun,
    );
  }

  /// 키움증권 REST API `api-id: kt10002` 호출 래퍼입니다.
  ///
  /// - TR명: `주식 정정주문`
  /// - Method/Path: `POST /api/dostk/ordr`
  /// - Guide: `https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=13&apiId=kt10002`
  ///
  /// 파라미터 설명(공식 요청 항목 기준):
  /// - `dmstStexTp`: 국내거래소구분 (`dmst_stex_tp`), `KRX`, `NXT`, `SOR`
  /// - `origOrdNo`: 원주문번호 (`orig_ord_no`)
  /// - `stkCd`: 종목코드 (`stk_cd`)
  /// - `mdfyQty`: 정정수량 (`mdfy_qty`)
  /// - `mdfyUv`: 정정단가 (`mdfy_uv`)
  /// - `mdfyCondUv`: 정정조건단가 (`mdfy_cond_uv`)
  /// - `contYn`: 연속조회여부 (`cont-yn`)
  /// - `nextKey`: 연속조회키 (`next-key`)
  ///
  /// 추가 안전 기능:
  /// - `dryRun == true`면 원격 호출 없이 준비된 요청 본문/헤더를 반환합니다.
  /// - `idempotencyKey`가 중복되면 `KiwoomValidationError`를 발생시킵니다.
  Future<KiwoomResponse<JsonMap>> modify({
    required String dmstStexTp,
    required String origOrdNo,
    required String stkCd,
    required int mdfyQty,
    required String mdfyUv,
    String mdfyCondUv = '',
    String contYn = 'N',
    String nextKey = '',
    String? idempotencyKey,
    bool dryRun = false,
  }) {
    _validateQuantity(mdfyQty);
    _validateOrderAmount(ordQty: mdfyQty, unitPrice: mdfyUv);
    return _submitOrder(
      endpoint: KiwoomEndpoints.requestModifyOrder,
      input: <String, dynamic>{
        'dmstStexTp': dmstStexTp,
        'origOrdNo': origOrdNo,
        'stkCd': stkCd,
        'mdfyQty': mdfyQty,
        'mdfyUv': mdfyUv,
        'mdfyCondUv': mdfyCondUv,
      },
      contYn: contYn,
      nextKey: nextKey,
      idempotencyKey: idempotencyKey,
      dryRun: dryRun,
    );
  }

  /// 키움증권 REST API `api-id: kt10003` 호출 래퍼입니다.
  ///
  /// - TR명: `주식 취소주문`
  /// - Method/Path: `POST /api/dostk/ordr`
  /// - Guide: `https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=13&apiId=kt10003`
  ///
  /// 파라미터 설명(공식 요청 항목 기준):
  /// - `dmstStexTp`: 국내거래소구분 (`dmst_stex_tp`), `KRX`, `NXT`, `SOR`
  /// - `origOrdNo`: 원주문번호 (`orig_ord_no`)
  /// - `stkCd`: 종목코드 (`stk_cd`)
  /// - `cnclQty`: 취소수량 (`cncl_qty`), `0` 입력 시 잔량 전체 취소
  /// - `contYn`: 연속조회여부 (`cont-yn`)
  /// - `nextKey`: 연속조회키 (`next-key`)
  ///
  /// 추가 안전 기능:
  /// - `dryRun == true`면 원격 호출 없이 준비된 요청 본문/헤더를 반환합니다.
  /// - `idempotencyKey`가 중복되면 `KiwoomValidationError`를 발생시킵니다.
  Future<KiwoomResponse<JsonMap>> cancel({
    required String dmstStexTp,
    required String origOrdNo,
    required String stkCd,
    required int cnclQty,
    String contYn = 'N',
    String nextKey = '',
    String? idempotencyKey,
    bool dryRun = false,
  }) {
    _validateQuantity(cnclQty);
    return _submitOrder(
      endpoint: KiwoomEndpoints.requestCancelOrder,
      input: <String, dynamic>{
        'dmstStexTp': dmstStexTp,
        'origOrdNo': origOrdNo,
        'stkCd': stkCd,
        'cnclQty': cnclQty,
      },
      contYn: contYn,
      nextKey: nextKey,
      idempotencyKey: idempotencyKey,
      dryRun: dryRun,
    );
  }

  Future<KiwoomResponse<JsonMap>> _submitOrder({
    required KiwoomEndpointDefinition endpoint,
    required JsonMap input,
    required String contYn,
    required String nextKey,
    required String? idempotencyKey,
    required bool dryRun,
  }) async {
    _assertIdempotencyKeyIsAvailable(idempotencyKey);

    final prepared = client.prepareRequest(
      endpoint,
      input,
      contYn: contYn,
      nextKey: nextKey,
    );

    final hook = client.orderSafety.beforeOrderHook;
    if (hook != null) {
      await hook(
        OrderRequestContext(
          apiId: endpoint.apiId,
          payload: prepared.body,
          headers: prepared.headers,
          dryRun: dryRun,
        ),
      );
    }

    if (dryRun) {
      return KiwoomResponse<JsonMap>(
        headers: const <String, String>{},
        body: <String, dynamic>{
          'dryRun': true,
          'apiId': endpoint.apiId,
          'path': endpoint.path,
          'payload': prepared.body,
          'headers': prepared.headers,
        },
      );
    }

    if (idempotencyKey != null && idempotencyKey.isNotEmpty) {
      _seenIdempotencyKeys.add(idempotencyKey);
    }

    return client.invokePrepared(prepared);
  }

  void _validateQuantity(int quantity) {
    if (quantity <= 0) {
      throw KiwoomValidationError('Order quantity must be greater than zero');
    }

    final maxOrderQuantity = client.orderSafety.maxOrderQuantity;
    if (maxOrderQuantity != null && quantity > maxOrderQuantity) {
      throw KiwoomValidationError(
        'Order quantity $quantity exceeds maxOrderQuantity $maxOrderQuantity',
      );
    }
  }

  void _validateOrderAmount({
    required int ordQty,
    required String unitPrice,
  }) {
    final maxOrderAmount = client.orderSafety.maxOrderAmount;
    if (maxOrderAmount == null) {
      return;
    }
    if (unitPrice.isEmpty) {
      return;
    }

    final parsedPrice = num.tryParse(unitPrice);
    if (parsedPrice == null) {
      throw KiwoomValidationError('Invalid unit price: $unitPrice');
    }

    final amount = parsedPrice * ordQty;
    if (amount > maxOrderAmount) {
      throw KiwoomValidationError(
        'Order amount $amount exceeds maxOrderAmount $maxOrderAmount',
      );
    }
  }

  void _assertIdempotencyKeyIsAvailable(String? idempotencyKey) {
    if (idempotencyKey == null || idempotencyKey.isEmpty) {
      return;
    }

    if (_seenIdempotencyKeys.contains(idempotencyKey)) {
      throw KiwoomValidationError(
        'Duplicate idempotencyKey: $idempotencyKey',
      );
    }
  }
}
