import 'package:kiwoom_open_api_rest/src/core/types.dart';

class KiwoomEndpoints {
  const KiwoomEndpoints._();

  static const KiwoomEndpointDefinition getStockInfo = KiwoomEndpointDefinition(
    methodName: 'getStockInfo',
    path: '/api/dostk/stkinfo',
    apiId: 'ka10001',
    bodyMap: <String, String>{
      'stk_cd': 'stkCd',
    },
    headerParamMap: <String, String>{
      'cont-yn': 'contYn',
      'next-key': 'nextKey',
    },
    params: <KiwoomEndpointParam>[
      KiwoomEndpointParam(name: 'stkCd', required: true),
      KiwoomEndpointParam(name: 'contYn', required: false, defaultValue: 'N'),
      KiwoomEndpointParam(name: 'nextKey', required: false, defaultValue: ''),
    ],
  );

  static const KiwoomEndpointDefinition getStockInfoSummary = KiwoomEndpointDefinition(
    methodName: 'getStockInfoSummary',
    path: '/api/dostk/stkinfo',
    apiId: 'ka10099',
    bodyMap: <String, String>{
      'mrkt_tp': 'mrktTp',
    },
    headerParamMap: <String, String>{
      'cont-yn': 'contYn',
      'next-key': 'nextKey',
    },
    params: <KiwoomEndpointParam>[
      KiwoomEndpointParam(name: 'mrktTp', required: true),
      KiwoomEndpointParam(name: 'contYn', required: false, defaultValue: 'N'),
      KiwoomEndpointParam(name: 'nextKey', required: false, defaultValue: ''),
    ],
  );

  static const KiwoomEndpointDefinition getStockQuote = KiwoomEndpointDefinition(
    methodName: 'getStockQuote',
    path: '/api/dostk/mrkcond',
    apiId: 'ka10004',
    bodyMap: <String, String>{
      'stk_cd': 'stkCd',
    },
    headerParamMap: <String, String>{
      'cont-yn': 'contYn',
      'next-key': 'nextKey',
    },
    params: <KiwoomEndpointParam>[
      KiwoomEndpointParam(name: 'stkCd', required: true),
      KiwoomEndpointParam(name: 'contYn', required: false, defaultValue: 'N'),
      KiwoomEndpointParam(name: 'nextKey', required: false, defaultValue: ''),
    ],
  );

  static const KiwoomEndpointDefinition getStockPrice = KiwoomEndpointDefinition(
    methodName: 'getStockPrice',
    path: '/api/dostk/mrkcond',
    apiId: 'ka10006',
    bodyMap: <String, String>{
      'stk_cd': 'stkCd',
    },
    headerParamMap: <String, String>{
      'cont-yn': 'contYn',
      'next-key': 'nextKey',
    },
    params: <KiwoomEndpointParam>[
      KiwoomEndpointParam(name: 'stkCd', required: true),
      KiwoomEndpointParam(name: 'contYn', required: false, defaultValue: 'N'),
      KiwoomEndpointParam(name: 'nextKey', required: false, defaultValue: ''),
    ],
  );

  static const KiwoomEndpointDefinition getStockTick = KiwoomEndpointDefinition(
    methodName: 'getStockTick',
    path: '/api/dostk/chart',
    apiId: 'ka10079',
    bodyMap: <String, String>{
      'stk_cd': 'stkCd',
      'tic_scope': 'ticScope',
      'upd_stkpc_tp': 'updStkpcTp',
    },
    headerParamMap: <String, String>{
      'cont-yn': 'contYn',
      'next-key': 'nextKey',
    },
    params: <KiwoomEndpointParam>[
      KiwoomEndpointParam(name: 'stkCd', required: true),
      KiwoomEndpointParam(name: 'ticScope', required: true),
      KiwoomEndpointParam(name: 'updStkpcTp', required: false, defaultValue: '0'),
      KiwoomEndpointParam(name: 'contYn', required: false, defaultValue: 'N'),
      KiwoomEndpointParam(name: 'nextKey', required: false, defaultValue: ''),
    ],
  );

  static const KiwoomEndpointDefinition getStockMinute = KiwoomEndpointDefinition(
    methodName: 'getStockMinute',
    path: '/api/dostk/chart',
    apiId: 'ka10080',
    bodyMap: <String, String>{
      'stk_cd': 'stkCd',
      'tic_scope': 'ticScope',
      'upd_stkpc_tp': 'updStkpcTp',
    },
    headerParamMap: <String, String>{
      'cont-yn': 'contYn',
      'next-key': 'nextKey',
    },
    params: <KiwoomEndpointParam>[
      KiwoomEndpointParam(name: 'stkCd', required: true),
      KiwoomEndpointParam(name: 'ticScope', required: true),
      KiwoomEndpointParam(name: 'updStkpcTp', required: false, defaultValue: '0'),
      KiwoomEndpointParam(name: 'contYn', required: false, defaultValue: 'N'),
      KiwoomEndpointParam(name: 'nextKey', required: false, defaultValue: ''),
    ],
  );

  static const KiwoomEndpointDefinition getStockDaily = KiwoomEndpointDefinition(
    methodName: 'getStockDaily',
    path: '/api/dostk/chart',
    apiId: 'ka10081',
    bodyMap: <String, String>{
      'stk_cd': 'stkCd',
      'base_dt': 'baseDt',
      'upd_stkpc_tp': 'updStkpcTp',
    },
    headerParamMap: <String, String>{
      'cont-yn': 'contYn',
      'next-key': 'nextKey',
    },
    params: <KiwoomEndpointParam>[
      KiwoomEndpointParam(name: 'stkCd', required: true),
      KiwoomEndpointParam(name: 'baseDt', required: true),
      KiwoomEndpointParam(name: 'updStkpcTp', required: false, defaultValue: '1'),
      KiwoomEndpointParam(name: 'contYn', required: false, defaultValue: 'N'),
      KiwoomEndpointParam(name: 'nextKey', required: false, defaultValue: ''),
    ],
  );

  static const KiwoomEndpointDefinition getUnexecuted = KiwoomEndpointDefinition(
    methodName: 'getUnexecuted',
    path: '/api/dostk/acnt',
    apiId: 'ka10075',
    bodyMap: <String, String>{
      'all_stk_tp': 'allStkTp',
      'trde_tp': 'trdeTp',
      'stex_tp': 'stexTp',
      'stk_cd': 'stkCd',
    },
    headerParamMap: <String, String>{
      'con-yn': 'contYn',
      'next-key': 'nextKey',
    },
    params: <KiwoomEndpointParam>[
      KiwoomEndpointParam(name: 'allStkTp', required: true),
      KiwoomEndpointParam(name: 'trdeTp', required: true),
      KiwoomEndpointParam(name: 'stexTp', required: true),
      KiwoomEndpointParam(name: 'stkCd', required: false, defaultValue: ''),
      KiwoomEndpointParam(name: 'contYn', required: false, defaultValue: 'N'),
      KiwoomEndpointParam(name: 'nextKey', required: false, defaultValue: ''),
    ],
  );

  static const KiwoomEndpointDefinition getExecuted = KiwoomEndpointDefinition(
    methodName: 'getExecuted',
    path: '/api/dostk/acnt',
    apiId: 'ka10076',
    bodyMap: <String, String>{
      'qry_tp': 'qryTp',
      'sell_tp': 'sellTp',
      'stex_tp': 'stexTp',
      'stk_cd': 'stkCd',
      'ord_no': 'ordNo',
    },
    headerParamMap: <String, String>{
      'con-yn': 'contYn',
      'next-key': 'nextKey',
    },
    params: <KiwoomEndpointParam>[
      KiwoomEndpointParam(name: 'qryTp', required: true),
      KiwoomEndpointParam(name: 'sellTp', required: true),
      KiwoomEndpointParam(name: 'stexTp', required: true),
      KiwoomEndpointParam(name: 'stkCd', required: false, defaultValue: ''),
      KiwoomEndpointParam(name: 'ordNo', required: false, defaultValue: ''),
      KiwoomEndpointParam(name: 'contYn', required: false, defaultValue: 'N'),
      KiwoomEndpointParam(name: 'nextKey', required: false, defaultValue: ''),
    ],
  );

  static const KiwoomEndpointDefinition getAccountEvaluationStatus = KiwoomEndpointDefinition(
    methodName: 'getAccountEvaluationStatus',
    path: '/api/dostk/acnt',
    apiId: 'kt00004',
    bodyMap: <String, String>{
      'qry_tp': 'qryTp',
      'dmst_stex_tp': 'dmstStexTp',
    },
    headerParamMap: <String, String>{
      'con-yn': 'contYn',
      'next-key': 'nextKey',
    },
    params: <KiwoomEndpointParam>[
      KiwoomEndpointParam(name: 'qryTp', required: true),
      KiwoomEndpointParam(name: 'dmstStexTp', required: true),
      KiwoomEndpointParam(name: 'contYn', required: false, defaultValue: 'N'),
      KiwoomEndpointParam(name: 'nextKey', required: false, defaultValue: ''),
    ],
  );

  static const KiwoomEndpointDefinition requestBuyOrder = KiwoomEndpointDefinition(
    methodName: 'requestBuyOrder',
    path: '/api/dostk/ordr',
    apiId: 'kt10000',
    bodyMap: <String, String>{
      'dmst_stex_tp': 'dmstStexTp',
      'stk_cd': 'stkCd',
      'ord_qty': 'ordQty',
      'trde_tp': 'trdeTp',
      'ord_uv': 'ordUv',
      'cond_uv': 'condUv',
    },
    headerParamMap: <String, String>{
      'cont-yn': 'contYn',
      'next-key': 'nextKey',
    },
    params: <KiwoomEndpointParam>[
      KiwoomEndpointParam(name: 'dmstStexTp', required: true),
      KiwoomEndpointParam(name: 'stkCd', required: true),
      KiwoomEndpointParam(name: 'ordQty', required: true),
      KiwoomEndpointParam(name: 'trdeTp', required: true),
      KiwoomEndpointParam(name: 'ordUv', required: false, defaultValue: ''),
      KiwoomEndpointParam(name: 'condUv', required: false, defaultValue: ''),
      KiwoomEndpointParam(name: 'contYn', required: false, defaultValue: 'N'),
      KiwoomEndpointParam(name: 'nextKey', required: false, defaultValue: ''),
    ],
  );

  static const KiwoomEndpointDefinition requestSellOrder = KiwoomEndpointDefinition(
    methodName: 'requestSellOrder',
    path: '/api/dostk/ordr',
    apiId: 'kt10001',
    bodyMap: <String, String>{
      'dmst_stex_tp': 'dmstStexTp',
      'stk_cd': 'stkCd',
      'ord_qty': 'ordQty',
      'trde_tp': 'trdeTp',
      'ord_uv': 'ordUv',
      'cond_uv': 'condUv',
    },
    headerParamMap: <String, String>{
      'cont-yn': 'contYn',
      'next-key': 'nextKey',
    },
    params: <KiwoomEndpointParam>[
      KiwoomEndpointParam(name: 'dmstStexTp', required: true),
      KiwoomEndpointParam(name: 'stkCd', required: true),
      KiwoomEndpointParam(name: 'ordQty', required: true),
      KiwoomEndpointParam(name: 'trdeTp', required: true),
      KiwoomEndpointParam(name: 'ordUv', required: false, defaultValue: ''),
      KiwoomEndpointParam(name: 'condUv', required: false, defaultValue: ''),
      KiwoomEndpointParam(name: 'contYn', required: false, defaultValue: 'N'),
      KiwoomEndpointParam(name: 'nextKey', required: false, defaultValue: ''),
    ],
  );

  static const KiwoomEndpointDefinition requestModifyOrder = KiwoomEndpointDefinition(
    methodName: 'requestModifyOrder',
    path: '/api/dostk/ordr',
    apiId: 'kt10002',
    bodyMap: <String, String>{
      'dmst_stex_tp': 'dmstStexTp',
      'orig_ord_no': 'origOrdNo',
      'stk_cd': 'stkCd',
      'mdfy_qty': 'mdfyQty',
      'mdfy_uv': 'mdfyUv',
      'mdfy_cond_uv': 'mdfyCondUv',
    },
    headerParamMap: <String, String>{
      'cont-yn': 'contYn',
      'next-key': 'nextKey',
    },
    params: <KiwoomEndpointParam>[
      KiwoomEndpointParam(name: 'dmstStexTp', required: true),
      KiwoomEndpointParam(name: 'origOrdNo', required: true),
      KiwoomEndpointParam(name: 'stkCd', required: true),
      KiwoomEndpointParam(name: 'mdfyQty', required: true),
      KiwoomEndpointParam(name: 'mdfyUv', required: true),
      KiwoomEndpointParam(name: 'mdfyCondUv', required: false, defaultValue: ''),
      KiwoomEndpointParam(name: 'contYn', required: false, defaultValue: 'N'),
      KiwoomEndpointParam(name: 'nextKey', required: false, defaultValue: ''),
    ],
  );

  static const KiwoomEndpointDefinition requestCancelOrder = KiwoomEndpointDefinition(
    methodName: 'requestCancelOrder',
    path: '/api/dostk/ordr',
    apiId: 'kt10003',
    bodyMap: <String, String>{
      'dmst_stex_tp': 'dmstStexTp',
      'orig_ord_no': 'origOrdNo',
      'stk_cd': 'stkCd',
      'cncl_qty': 'cnclQty',
    },
    headerParamMap: <String, String>{
      'cont-yn': 'contYn',
      'next-key': 'nextKey',
    },
    params: <KiwoomEndpointParam>[
      KiwoomEndpointParam(name: 'dmstStexTp', required: true),
      KiwoomEndpointParam(name: 'origOrdNo', required: true),
      KiwoomEndpointParam(name: 'stkCd', required: true),
      KiwoomEndpointParam(name: 'cnclQty', required: true),
      KiwoomEndpointParam(name: 'contYn', required: false, defaultValue: 'N'),
      KiwoomEndpointParam(name: 'nextKey', required: false, defaultValue: ''),
    ],
  );
}
