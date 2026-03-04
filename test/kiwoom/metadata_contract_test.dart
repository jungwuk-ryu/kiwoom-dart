import 'package:kiwoom_open_api_rest/kiwoom_open_api_rest.dart';
import 'package:test/test.dart';

void main() {
  group('Kiwoom metadata contract', () {
    test('manifest matches endpoint collection', () {
      final computed = computeEndpointSignature(KiwoomEndpoints.all);

      expect(KiwoomEndpoints.all.length, kiwoomMetadataManifest.endpointCount);
      expect(computed, kiwoomMetadataManifest.signature);
      expect(validateManifestAgainstCurrentMetadata(), isTrue);
    });

    test('api ids are unique and resolvable by map', () {
      final apiIds =
          KiwoomEndpoints.all.map((endpoint) => endpoint.apiId).toList();
      final uniqueApiIds = apiIds.toSet();

      expect(uniqueApiIds.length, apiIds.length);

      for (final endpoint in KiwoomEndpoints.all) {
        expect(KiwoomEndpoints.byApiId[endpoint.apiId], same(endpoint));
      }
    });

    test('metadata has official provenance for all endpoints', () {
      for (final endpoint in KiwoomEndpoints.all) {
        final provenance = endpoint.provenance;

        expect(provenance.source, kiwoomMetadataManifest.source);
        expect(provenance.docUrl, isNotEmpty);
        expect(provenance.docUrl, contains('openapi.kiwoom.com'));
        expect(DateTime.tryParse(provenance.verifiedAt), isNotNull);
        expect(provenance.category, isNotEmpty);
        expect(provenance.trName, isNotEmpty);
      }
    });

    test('mapped input names exist in params declarations', () {
      for (final endpoint in KiwoomEndpoints.all) {
        final paramNames = endpoint.params.map((param) => param.name).toSet();

        for (final mappedInput in endpoint.bodyMap.values) {
          expect(
            paramNames.contains(mappedInput),
            isTrue,
            reason:
                'Body mapping `$mappedInput` of `${endpoint.apiId}` is missing from params',
          );
        }

        for (final mappedInput in endpoint.headerParamMap.values) {
          expect(
            paramNames.contains(mappedInput),
            isTrue,
            reason:
                'Header mapping `$mappedInput` of `${endpoint.apiId}` is missing from params',
          );
        }
      }
    });

    test('required params are referenced by body or header mapping', () {
      for (final endpoint in KiwoomEndpoints.all) {
        final usedInputs = <String>{
          ...endpoint.bodyMap.values,
          ...endpoint.headerParamMap.values,
        };

        for (final param in endpoint.params.where((param) => param.required)) {
          expect(
            usedInputs.contains(param.name),
            isTrue,
            reason:
                'Required param `${param.name}` in `${endpoint.apiId}` is not mapped to request payload',
          );
        }
      }
    });
  });
}
