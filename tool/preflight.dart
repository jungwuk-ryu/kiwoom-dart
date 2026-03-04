import 'dart:io';

Future<void> main() async {
  final steps = <List<String>>[
    <String>['dart', 'run', 'tool/verify_official_metadata.dart'],
    <String>['dart', 'analyze'],
    <String>['dart', 'test'],
  ];

  for (final step in steps) {
    stdout.writeln('==> ${step.join(' ')}');
    final process = await Process.start(
      step.first,
      step.sublist(1),
      runInShell: Platform.isWindows,
      mode: ProcessStartMode.inheritStdio,
    );
    final exitCode = await process.exitCode;
    if (exitCode != 0) {
      stderr.writeln('Preflight failed at: ${step.join(' ')}');
      exit(exitCode);
    }
  }

  stdout.writeln('Preflight passed.');
}
