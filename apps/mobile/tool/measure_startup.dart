import 'dart:convert';
import 'dart:io';
import 'dart:math';

const defaultApk = 'build/app/outputs/flutter-apk/app-profile.apk';
const startupInfo = 'build/start_up_info.json';
const rawResults = 'build/startup_runs.csv';
const warmUpRuns = 3;
const studentT95 = [
  12.706,
  4.303,
  3.182,
  2.776,
  2.571,
  2.447,
  2.365,
  2.306,
  2.262,
  2.228,
  2.201,
  2.179,
  2.160,
  2.145,
  2.131,
  2.120,
  2.110,
  2.101,
  2.093,
  2.086,
  2.080,
  2.074,
  2.069,
  2.064,
  2.060,
  2.056,
  2.052,
  2.048,
  2.045,
  2.042,
];

Future<void> main(List<String> args) async {
  var runs = 15;
  var device = 'emulator-5554';
  final apks = <String>[];
  for (var i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--runs':
        runs = int.parse(args[++i]);
      case '--device':
        device = args[++i];
      case final apk:
        apks.add(apk);
    }
  }
  if (apks.isEmpty) apks.add(defaultApk);
  final missing = apks.where((apk) => !File(apk).existsSync());
  if (missing.isNotEmpty) {
    stderr.writeln(
      'Missing ${missing.join(', ')}. Build with: flutter build apk --profile --dart-define=FAKE_DATA=true',
    );
    exit(1);
  }
  final raw = File(rawResults);
  if (!raw.existsSync()) {
    raw.writeAsStringSync('time,commit,device,apk,run,first_frame_built_ms,first_frame_rasterized_ms\n');
  }
  final commit = await currentCommit();
  final name = await deviceName(device);
  final built = {for (final apk in apks) apk: <double>[]};
  final rasterized = {for (final apk in apks) apk: <double>[]};
  for (var run = 1 - warmUpRuns; run <= runs; run++) {
    for (final apk in run.isEven ? apks : apks.reversed) {
      final (frameBuilt, frameRasterized) = await coldStart(apk, device, install: apks.length > 1);
      final label = run < 1 ? 'warm-up' : 'run $run';
      stdout.writeln('$label $apk: built ${ms(frameBuilt)} ms, rasterized ${ms(frameRasterized)} ms');
      raw.writeAsStringSync(
        '${DateTime.now().toUtc().toIso8601String()},$commit,$name,$apk,$run,${ms(frameBuilt)},${ms(frameRasterized)}\n',
        mode: FileMode.append,
      );
      if (run < 1) continue;
      built[apk]!.add(frameBuilt);
      rasterized[apk]!.add(frameRasterized);
    }
  }
  stdout
    ..writeln('every run is added to $rawResults; runs 0 and below are warm-ups')
    ..writeln('cold starts per app: $runs, time from engine start, in ms');
  for (final apk in apks) {
    stdout
      ..writeln(apk)
      ..writeln('  first frame built:      ${summary(built[apk]!)}')
      ..writeln('  first frame rasterized: ${summary(rasterized[apk]!)}');
  }
}

Future<(double, double)> coldStart(String apk, String device, {required bool install}) async {
  if (install) await run('adb', ['-s', device, 'install', '-r', apk]);
  final info = File(startupInfo);
  if (info.existsSync()) info.deleteSync();
  await run('flutter', ['run', '--profile', '--trace-startup', '--use-application-binary', apk, '-d', device]);
  final json = jsonDecode(info.readAsStringSync()) as Map<String, Object?>;
  double millis(String key) => (json[key]! as int) / 1000;
  return (millis('timeToFirstFrameMicros'), millis('timeToFirstFrameRasterizedMicros'));
}

Future<String> deviceName(String device) async {
  Future<String> property(String key) async => (await run('adb', ['-s', device, 'shell', 'getprop', key])).trim();
  return '$device ${await property('ro.product.model')} API ${await property('ro.build.version.sdk')}';
}

Future<String> currentCommit() async {
  final head = (await run('git', ['rev-parse', '--short', 'HEAD'])).trim();
  final changes = (await run('git', ['status', '--porcelain'])).trim();
  return changes.isEmpty ? head : '$head+changes';
}

Future<String> run(String executable, List<String> arguments) async {
  final result = await Process.run(executable, arguments);
  if (result.exitCode == 0) return '${result.stdout}';
  stderr.writeln(result.stdout);
  throw ProcessException(executable, arguments, '${result.stderr}', result.exitCode);
}

String summary(List<double> times) {
  final n = times.length;
  final mean = times.reduce((a, b) => a + b) / n;
  final sorted = [...times]..sort();
  final median = n.isOdd ? sorted[n ~/ 2] : (sorted[n ~/ 2 - 1] + sorted[n ~/ 2]) / 2;
  final sd = sqrt(times.map((t) => pow(t - mean, 2)).reduce((a, b) => a + b) / (n - 1));
  final margin = (n - 1 <= studentT95.length ? studentT95[n - 2] : 1.96) * sd / sqrt(n);
  return 'mean ${ms(mean)}, median ${ms(median)}, sd ${ms(sd)}, '
      '95% interval ${ms(mean - margin)} – ${ms(mean + margin)}';
}

String ms(double value) => value.toStringAsFixed(1);
