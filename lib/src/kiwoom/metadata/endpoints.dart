import 'package:kiwoom_dart/src/core/types.dart';

const String _verifiedAt = '2026-03-05';

const EndpointProvenance _pKa10001 = EndpointProvenance(
  source: 'kiwoom-openapi-official',
  docUrl:
      'https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=01&apiId=ka10001',
  verifiedAt: _verifiedAt,
  category: 'stock-info',
  trName: 'Stock basic info',
);

const EndpointProvenance _pKa10099 = EndpointProvenance(
  source: 'kiwoom-openapi-official',
  docUrl:
      'https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=01&apiId=ka10099',
  verifiedAt: _verifiedAt,
  category: 'stock-info',
  trName: 'Stock summary list',
);

const EndpointProvenance _pKa10004 = EndpointProvenance(
  source: 'kiwoom-openapi-official',
  docUrl:
      'https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=02&apiId=ka10004',
  verifiedAt: _verifiedAt,
  category: 'market-condition',
  trName: 'Stock quote',
);

const EndpointProvenance _pKa10006 = EndpointProvenance(
  source: 'kiwoom-openapi-official',
  docUrl:
      'https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=02&apiId=ka10006',
  verifiedAt: _verifiedAt,
  category: 'market-condition',
  trName: 'Stock price',
);

const EndpointProvenance _pKa10079 = EndpointProvenance(
  source: 'kiwoom-openapi-official',
  docUrl:
      'https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=07&apiId=ka10079',
  verifiedAt: _verifiedAt,
  category: 'chart',
  trName: 'Stock tick chart',
);

const EndpointProvenance _pKa10080 = EndpointProvenance(
  source: 'kiwoom-openapi-official',
  docUrl:
      'https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=07&apiId=ka10080',
  verifiedAt: _verifiedAt,
  category: 'chart',
  trName: 'Stock minute chart',
);

const EndpointProvenance _pKa10081 = EndpointProvenance(
  source: 'kiwoom-openapi-official',
  docUrl:
      'https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=07&apiId=ka10081',
  verifiedAt: _verifiedAt,
  category: 'chart',
  trName: 'Stock daily chart',
);

const EndpointProvenance _pKa10075 = EndpointProvenance(
  source: 'kiwoom-openapi-official',
  docUrl:
      'https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=08&apiId=ka10075',
  verifiedAt: _verifiedAt,
  category: 'account',
  trName: 'Unexecuted orders',
);

const EndpointProvenance _pKa10076 = EndpointProvenance(
  source: 'kiwoom-openapi-official',
  docUrl:
      'https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=08&apiId=ka10076',
  verifiedAt: _verifiedAt,
  category: 'account',
  trName: 'Executed orders',
);

const EndpointProvenance _pKt00004 = EndpointProvenance(
  source: 'kiwoom-openapi-official',
  docUrl:
      'https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=08&apiId=kt00004',
  verifiedAt: _verifiedAt,
  category: 'account',
  trName: 'Account evaluation status',
);

const EndpointProvenance _pKt10000 = EndpointProvenance(
  source: 'kiwoom-openapi-official',
  docUrl:
      'https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=13&apiId=kt10000',
  verifiedAt: _verifiedAt,
  category: 'order',
  trName: 'Buy order',
);

const EndpointProvenance _pKt10001 = EndpointProvenance(
  source: 'kiwoom-openapi-official',
  docUrl:
      'https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=13&apiId=kt10001',
  verifiedAt: _verifiedAt,
  category: 'order',
  trName: 'Sell order',
);

const EndpointProvenance _pKt10002 = EndpointProvenance(
  source: 'kiwoom-openapi-official',
  docUrl:
      'https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=13&apiId=kt10002',
  verifiedAt: _verifiedAt,
  category: 'order',
  trName: 'Modify order',
);

const EndpointProvenance _pKt10003 = EndpointProvenance(
  source: 'kiwoom-openapi-official',
  docUrl:
      'https://openapi.kiwoom.com/m/guide/apiguide?jobTpCode=13&apiId=kt10003',
  verifiedAt: _verifiedAt,
  category: 'order',
  trName: 'Cancel order',
);

/// 키움증권 REST 엔드포인트 메타데이터 모음입니다.
///
/// 모든 항목은 각 엔드포인트의 공식 가이드 URL을 기준으로 정의됩니다.
class KiwoomEndpoints {
  const KiwoomEndpoints._();

  static const KiwoomEndpointDefinition getStockInfo = KiwoomEndpointDefinition(
    methodName: 'getStockInfo',
    path: '/api/dostk/stkinfo',
    apiId: 'ka10001',
    provenance: _pKa10001,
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

  static const KiwoomEndpointDefinition getStockInfoSummary =
      KiwoomEndpointDefinition(
    methodName: 'getStockInfoSummary',
    path: '/api/dostk/stkinfo',
    apiId: 'ka10099',
    provenance: _pKa10099,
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

  static const KiwoomEndpointDefinition getStockQuote =
      KiwoomEndpointDefinition(
    methodName: 'getStockQuote',
    path: '/api/dostk/mrkcond',
    apiId: 'ka10004',
    provenance: _pKa10004,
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

  static const KiwoomEndpointDefinition getStockPrice =
      KiwoomEndpointDefinition(
    methodName: 'getStockPrice',
    path: '/api/dostk/mrkcond',
    apiId: 'ka10006',
    provenance: _pKa10006,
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
    provenance: _pKa10079,
    bodyMap: <String, String>{
      'stk_cd': 'stkCd',
      'tic_scope': 'ticScope',
      'upd_stkpc_tp': 'updStkpcTp',
      'base_dt': 'baseDt',
    },
    headerParamMap: <String, String>{
      'cont-yn': 'contYn',
      'next-key': 'nextKey',
    },
    params: <KiwoomEndpointParam>[
      KiwoomEndpointParam(name: 'stkCd', required: true),
      KiwoomEndpointParam(name: 'ticScope', required: true),
      KiwoomEndpointParam(
          name: 'updStkpcTp', required: false, defaultValue: '0'),
      KiwoomEndpointParam(name: 'baseDt', required: false, defaultValue: ''),
      KiwoomEndpointParam(name: 'contYn', required: false, defaultValue: 'N'),
      KiwoomEndpointParam(name: 'nextKey', required: false, defaultValue: ''),
    ],
  );

  static const KiwoomEndpointDefinition getStockMinute =
      KiwoomEndpointDefinition(
    methodName: 'getStockMinute',
    path: '/api/dostk/chart',
    apiId: 'ka10080',
    provenance: _pKa10080,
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
      KiwoomEndpointParam(
          name: 'updStkpcTp', required: false, defaultValue: '0'),
      KiwoomEndpointParam(name: 'contYn', required: false, defaultValue: 'N'),
      KiwoomEndpointParam(name: 'nextKey', required: false, defaultValue: ''),
    ],
  );

  static const KiwoomEndpointDefinition getStockDaily =
      KiwoomEndpointDefinition(
    methodName: 'getStockDaily',
    path: '/api/dostk/chart',
    apiId: 'ka10081',
    provenance: _pKa10081,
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
      KiwoomEndpointParam(
          name: 'updStkpcTp', required: false, defaultValue: '1'),
      KiwoomEndpointParam(name: 'contYn', required: false, defaultValue: 'N'),
      KiwoomEndpointParam(name: 'nextKey', required: false, defaultValue: ''),
    ],
  );

  static const KiwoomEndpointDefinition getUnexecuted =
      KiwoomEndpointDefinition(
    methodName: 'getUnexecuted',
    path: '/api/dostk/acnt',
    apiId: 'ka10075',
    provenance: _pKa10075,
    bodyMap: <String, String>{
      'all_stk_tp': 'allStkTp',
      'trde_tp': 'trdeTp',
      'stex_tp': 'stexTp',
      'stk_cd': 'stkCd',
    },
    headerParamMap: <String, String>{
      'cont-yn': 'contYn',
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
    provenance: _pKa10076,
    bodyMap: <String, String>{
      'qry_tp': 'qryTp',
      'sell_tp': 'sellTp',
      'stex_tp': 'stexTp',
      'stk_cd': 'stkCd',
      'ord_no': 'ordNo',
    },
    headerParamMap: <String, String>{
      'cont-yn': 'contYn',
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

  static const KiwoomEndpointDefinition getAccountEvaluationStatus =
      KiwoomEndpointDefinition(
    methodName: 'getAccountEvaluationStatus',
    path: '/api/dostk/acnt',
    apiId: 'kt00004',
    provenance: _pKt00004,
    bodyMap: <String, String>{
      'qry_tp': 'qryTp',
      'dmst_stex_tp': 'dmstStexTp',
    },
    headerParamMap: <String, String>{
      'cont-yn': 'contYn',
      'next-key': 'nextKey',
    },
    params: <KiwoomEndpointParam>[
      KiwoomEndpointParam(name: 'qryTp', required: true),
      KiwoomEndpointParam(name: 'dmstStexTp', required: true),
      KiwoomEndpointParam(name: 'contYn', required: false, defaultValue: 'N'),
      KiwoomEndpointParam(name: 'nextKey', required: false, defaultValue: ''),
    ],
  );

  static const KiwoomEndpointDefinition requestBuyOrder =
      KiwoomEndpointDefinition(
    methodName: 'requestBuyOrder',
    path: '/api/dostk/ordr',
    apiId: 'kt10000',
    provenance: _pKt10000,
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

  static const KiwoomEndpointDefinition requestSellOrder =
      KiwoomEndpointDefinition(
    methodName: 'requestSellOrder',
    path: '/api/dostk/ordr',
    apiId: 'kt10001',
    provenance: _pKt10001,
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

  static const KiwoomEndpointDefinition requestModifyOrder =
      KiwoomEndpointDefinition(
    methodName: 'requestModifyOrder',
    path: '/api/dostk/ordr',
    apiId: 'kt10002',
    provenance: _pKt10002,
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
      KiwoomEndpointParam(
          name: 'mdfyCondUv', required: false, defaultValue: ''),
      KiwoomEndpointParam(name: 'contYn', required: false, defaultValue: 'N'),
      KiwoomEndpointParam(name: 'nextKey', required: false, defaultValue: ''),
    ],
  );

  static const KiwoomEndpointDefinition requestCancelOrder =
      KiwoomEndpointDefinition(
    methodName: 'requestCancelOrder',
    path: '/api/dostk/ordr',
    apiId: 'kt10003',
    provenance: _pKt10003,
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

  static const List<KiwoomEndpointDefinition> all = <KiwoomEndpointDefinition>[
    getStockInfo,
    getStockInfoSummary,
    getStockQuote,
    getStockPrice,
    getStockTick,
    getStockMinute,
    getStockDaily,
    getUnexecuted,
    getExecuted,
    getAccountEvaluationStatus,
    requestBuyOrder,
    requestSellOrder,
    requestModifyOrder,
    requestCancelOrder,
  ];

  static final Map<String, KiwoomEndpointDefinition> byApiId =
      Map<String, KiwoomEndpointDefinition>.unmodifiable(
    <String, KiwoomEndpointDefinition>{
      for (final endpoint in all) endpoint.apiId: endpoint,
    },
  );
}
