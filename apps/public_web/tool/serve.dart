import 'dart:io';

Future<void> main(List<String> args) async {
  final root = Directory.fromUri(Platform.script.resolve('../build/jaspr/')).path;
  final port = args.isEmpty ? 8084 : int.parse(args.first);
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  stdout.writeln('Serving $root at http://localhost:$port');
  await for (final request in server) {
    final path = Uri.decodeComponent(request.uri.path);
    var file = File('$root${path.substring(1)}');
    if (path.endsWith('/') || FileSystemEntity.isDirectorySync(file.path)) file = File('${file.path}/index.html');
    final found = !path.contains('..') && file.existsSync();
    final response = request.response..statusCode = found ? HttpStatus.ok : HttpStatus.notFound;
    if (!found) file = File('${root}404.html');
    response.headers.contentType = _types[file.path.split('.').last] ?? ContentType.binary;
    await response.addStream(file.openRead());
    await response.close();
    stdout.writeln('${response.statusCode} ${request.uri.path}');
  }
}

final _types = {
  'html': ContentType.html,
  'css': ContentType('text', 'css', charset: 'utf-8'),
  'js': ContentType('text', 'javascript', charset: 'utf-8'),
  'mjs': ContentType('text', 'javascript', charset: 'utf-8'),
  'wasm': ContentType('application', 'wasm'),
  'json': ContentType.json,
  'svg': ContentType('image', 'svg+xml'),
  'ttf': ContentType('font', 'ttf'),
  'txt': ContentType.text,
};
