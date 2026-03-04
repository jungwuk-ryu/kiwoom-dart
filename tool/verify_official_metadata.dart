import 'dart:io';

import 'package:kiwoom_open_api_rest/src/kiwoom/metadata/endpoints.dart';
import 'package:kiwoom_open_api_rest/src/kiwoom/metadata/manifest.dart';

void main() {
  final computed = computeEndpointSignature(KiwoomEndpoints.all);

  final hasCountMismatch =
      kiwoomMetadataManifest.endpointCount != KiwoomEndpoints.all.length;
  final hasSignatureMismatch = kiwoomMetadataManifest.signature != computed;
  final hasSourceMismatch = KiwoomEndpoints.all.any((endpoint) =>
      endpoint.provenance.source != kiwoomMetadataManifest.source);

  if (hasCountMismatch || hasSignatureMismatch || hasSourceMismatch) {
    stderr.writeln('Official metadata verification failed.');
    stderr.writeln('expectedCount=${kiwoomMetadataManifest.endpointCount}');
    stderr.writeln('actualCount=${KiwoomEndpoints.all.length}');
    stderr.writeln('expectedSignature=${kiwoomMetadataManifest.signature}');
    stderr.writeln('actualSignature=$computed');
    stderr.writeln('sourceMismatch=$hasSourceMismatch');
    exitCode = 1;
    return;
  }

  stdout.writeln('Official metadata verification passed.');
  stdout.writeln('endpointCount=${KiwoomEndpoints.all.length}');
  stdout.writeln('signature=$computed');
}
