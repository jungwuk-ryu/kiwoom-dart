import 'package:kiwoom_open_api_rest/src/core/errors.dart';
import 'package:kiwoom_open_api_rest/src/core/types.dart';
import 'package:kiwoom_open_api_rest/src/kiwoom/domain_base.dart';
import 'package:kiwoom_open_api_rest/src/kiwoom/metadata/endpoints.dart';

class OrderDomain extends KiwoomDomainBase {
  OrderDomain(super.client);

  final Set<String> _seenIdempotencyKeys = <String>{};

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
