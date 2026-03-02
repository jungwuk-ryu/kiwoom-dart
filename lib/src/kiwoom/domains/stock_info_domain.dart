import 'package:kiwoom_open_api_rest/src/core/types.dart';
import 'package:kiwoom_open_api_rest/src/kiwoom/domain_base.dart';
import 'package:kiwoom_open_api_rest/src/kiwoom/metadata/endpoints.dart';

class StockInfoDomain extends KiwoomDomainBase {
  const StockInfoDomain(super.client);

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
