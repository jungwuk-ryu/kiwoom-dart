import 'package:kiwoom_dart/src/core/types.dart';
import 'package:kiwoom_dart/src/kiwoom/metadata/endpoints.dart';

/// 공식 메타데이터 검증 매니페스트입니다.
class KiwoomMetadataManifest {
  const KiwoomMetadataManifest({
    required this.source,
    required this.docUrl,
    required this.verifiedAt,
    required this.endpointCount,
    required this.signature,
  });

  final String source;
  final String docUrl;
  final String verifiedAt;
  final int endpointCount;
  final String signature;
}

const KiwoomMetadataManifest kiwoomMetadataManifest = KiwoomMetadataManifest(
  source: 'kiwoom-openapi-official',
  docUrl: 'https://openapi.kiwoom.com/m/guide/apiguide?dummyVal=0',
  verifiedAt: '2026-03-05',
  endpointCount: 14,
  signature: '-39a24b360ba7dae4',
);

/// 엔드포인트 메타데이터 집합의 서명을 계산합니다.
String computeEndpointSignature(Iterable<KiwoomEndpointDefinition> endpoints) {
  final normalized = endpoints.map((endpoint) {
    final bodyEntries = endpoint.bodyMap.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final headerEntries = endpoint.headerParamMap.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final params = endpoint.params
        .map((param) =>
            '${param.name}:${param.required}:${param.defaultValue ?? ''}')
        .toList()
      ..sort();

    return <String>[
      endpoint.apiId,
      endpoint.methodName,
      endpoint.path,
      bodyEntries.map((entry) => '${entry.key}=${entry.value}').join('&'),
      headerEntries.map((entry) => '${entry.key}=${entry.value}').join('&'),
      params.join('&'),
      endpoint.provenance.source,
      endpoint.provenance.docUrl,
      endpoint.provenance.verifiedAt,
      endpoint.provenance.category,
      endpoint.provenance.trName,
    ].join('|');
  }).toList()
    ..sort();

  final payload = normalized.join('\n');
  return _fnv1a64Hex(payload);
}

String _fnv1a64Hex(String input) {
  const int prime = 0x100000001b3;
  const int offsetBasis = 0xcbf29ce484222325;
  const int mask = 0xffffffffffffffff;

  var hash = offsetBasis;
  for (final codeUnit in input.codeUnits) {
    hash ^= codeUnit;
    hash = (hash * prime) & mask;
  }

  return hash.toRadixString(16).padLeft(16, '0');
}

/// 현재 코드의 메타데이터가 매니페스트와 일치하는지 검증합니다.
bool validateManifestAgainstCurrentMetadata() {
  final computed = computeEndpointSignature(KiwoomEndpoints.all);
  return kiwoomMetadataManifest.endpointCount == KiwoomEndpoints.all.length &&
      kiwoomMetadataManifest.signature == computed;
}
