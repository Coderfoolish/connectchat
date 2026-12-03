import 'dart:io';

Future<void> main() async {
  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  stdout.writeln('ConnectChat server listening on port ${server.port}');

  await for (final request in server) {
    final response = request.response;
    if (request.method == 'GET' && request.uri.path == '/health') {
      response.headers.contentType = ContentType.json;
      response.write('{"status":"ok"}');
    } else {
      response.statusCode = HttpStatus.notFound;
    }
    await response.close();
  }
}
