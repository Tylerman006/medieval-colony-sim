import 'dart:io';

void main() async {
  final server = await HttpServer.bind('localhost', 8081);
  print('Server running on http://localhost:8081');

  await for (final request in server) {
    try {
      var path = request.uri.path;
      if (path == '/' || path == '') path = '/game.html';

      final file = File('C:/Claude Code$path');
      if (await file.exists()) {
        final ext = path.split('.').last.toLowerCase();
        final contentTypes = {
          'html': 'text/html; charset=utf-8',
          'js': 'application/javascript; charset=utf-8',
          'css': 'text/css; charset=utf-8',
          'png': 'image/png',
          'jpg': 'image/jpeg',
          'jpeg': 'image/jpeg',
          'gif': 'image/gif',
          'svg': 'image/svg+xml',
          'json': 'application/json; charset=utf-8',
        };
        request.response.headers.set('Content-Type', contentTypes[ext] ?? 'application/octet-stream');
        request.response.headers.set('Cache-Control', 'no-cache');
        await request.response.addStream(file.openRead());
      } else {
        request.response.statusCode = 404;
        request.response.write('Not found: $path');
      }
      await request.response.close();
    } catch (e) {
      try {
        request.response.statusCode = 500;
        request.response.write('Error: $e');
        await request.response.close();
      } catch (_) {}
    }
  }
}
