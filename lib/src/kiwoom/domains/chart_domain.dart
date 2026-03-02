import 'package:kiwoom_open_api_rest/src/core/types.dart';
import 'package:kiwoom_open_api_rest/src/kiwoom/domain_base.dart';
import 'package:kiwoom_open_api_rest/src/kiwoom/metadata/endpoints.dart';

class ChartDomain extends KiwoomDomainBase {
  const ChartDomain(super.client);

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

  Future<KiwoomResponse<JsonMap>> getStockMinute({
    required String stkCd,
    required int ticScope,
    String updStkpcTp = '0',
    String contYn = 'N',
    String nextKey = '',
  }) {
    return invoke(
      KiwoomEndpoints.getStockMinute,
      <String, dynamic>{
        'stkCd': stkCd,
        'ticScope': ticScope,
        'updStkpcTp': updStkpcTp,
      },
      contYn: contYn,
      nextKey: nextKey,
    );
  }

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
