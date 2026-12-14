import 'dart:io';

import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:sparin_backend/app.dart';

Future<void> main() async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final server = await shelf_io.serve(
    createServerHandler(),
    InternetAddress.anyIPv4,
    port,
  );
  stdout.writeln('Sparin backend aktif di http://${server.address.host}:${server.port}');
}
