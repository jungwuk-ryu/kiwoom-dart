import 'package:kiwoom_open_api_rest/src/core/types.dart';
import 'package:kiwoom_open_api_rest/src/kiwoom/domain_base.dart';
import 'package:kiwoom_open_api_rest/src/kiwoom/metadata/endpoints.dart';

class MarketDomain extends KiwoomDomainBase {
  const MarketDomain(super.client);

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
