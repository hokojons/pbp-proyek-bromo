import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:sparin_backend/app.dart';
import 'package:test/test.dart';

Future<Response> _send(
  Handler handler,
  String method,
  String path, [
  Map<String, dynamic>? body,
]) async {
  return handler(
    Request(
      method,
      Uri.parse('http://localhost$path'),
      headers: {'Content-Type': 'application/json'},
      body: body == null ? null : jsonEncode(body),
    ),
  );
}

void main() {
  test('register, login, and activities CRUD work end-to-end', () async {
    final handler = createServerHandler(store: InMemoryStore());

    final reg = await _send(handler, 'POST', '/register', {
      'name': 'Budi',
      'phone': '081234567890',
      'email': 'budi@sparin.id',
      'password': 'rahasia123',
    });
    expect(reg.statusCode, 201);
    final regJson = jsonDecode(await reg.readAsString()) as Map<String, dynamic>;
    expect(regJson['token'], isNotEmpty);
    expect(regJson['user']['name'], 'Budi');

    final badLogin = await _send(handler, 'POST', '/login', {
      'email': 'budi@sparin.id',
      'password': 'salah',
    });
    expect(badLogin.statusCode, 401);

    final okLogin = await _send(handler, 'POST', '/login', {
      'email': 'budi@sparin.id',
      'password': 'rahasia123',
    });
    expect(okLogin.statusCode, 200);

    final listRes = await _send(handler, 'GET', '/activities');
    expect(listRes.statusCode, 200);
    final list = jsonDecode(await listRes.readAsString()) as List<dynamic>;
    expect(list.length, 2);

    final createRes = await _send(handler, 'POST', '/activities', {
      'title': 'Sparing Basket Sore',
      'sport_category': 'Basketball',
      'venue_location': 'GOR Cempaka',
      'schedule': '2026-12-20T17:00:00.000',
      'slot_quota': 10,
    });
    expect(createRes.statusCode, 201);
  });
}
