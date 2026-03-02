import 'package:kiwoom_open_api_rest/src/core/types.dart';
import 'package:kiwoom_open_api_rest/src/kiwoom/domain_base.dart';
import 'package:kiwoom_open_api_rest/src/kiwoom/metadata/endpoints.dart';

class AccountDomain extends KiwoomDomainBase {
  const AccountDomain(super.client);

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
