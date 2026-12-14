import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

class InMemoryStore {
  InMemoryStore({File? storageFile}) : _storageFile = storageFile {
    _load();
  }

  final File? _storageFile;
  final List<Map<String, dynamic>> users = [];
  final List<Map<String, dynamic>> activities = [];
  int _nextActivityId = 1;

  void _load() {
    final file = _storageFile;
    if (file != null && file.existsSync()) {
      try {
        final raw = jsonDecode(file.readAsStringSync());
        if (raw is Map<String, dynamic>) {
          final savedUsers = raw['users'] as List<dynamic>? ?? [];
          final savedActivities = raw['activities'] as List<dynamic>? ?? [];
          users.addAll(savedUsers.cast<Map<String, dynamic>>());
          activities.addAll(savedActivities.cast<Map<String, dynamic>>());
          _nextActivityId =
              (raw['next_activity_id'] as int?) ?? (activities.length + 1);
          return;
        }
      } catch (_) {
        // Ignore corrupt file and fall back to seed data.
      }
    }

    activities.addAll([
      {
        'activity_id': _nextActivityId++,
        'title': 'Sparing Voli Akhir Pekan',
        'sport_category': 'Volleyball',
        'venue_location': 'GOR Bromo',
        'schedule': DateTime(2026, 12, 12, 16, 0).toIso8601String(),
        'slot_quota': 12,
        'requirements': 'Minimal 6 pemain, level menengah',
        'status': 'Open',
      },
      {
        'activity_id': _nextActivityId++,
        'title': 'Basket 5v5 Malam',
        'sport_category': 'Basketball',
        'venue_location': 'Lapangan Kampus',
        'schedule': DateTime(2026, 12, 13, 19, 30).toIso8601String(),
        'slot_quota': 10,
        'requirements': 'Bawa jersey terang & gelap',
        'status': 'Open',
      },
    ]);
  }

  void save() {
    final file = _storageFile;
    if (file == null) return;
    file.writeAsStringSync(
      jsonEncode({
        'next_activity_id': _nextActivityId,
        'users': users,
        'activities': activities,
      }),
    );
  }

  int takeActivityId() => _nextActivityId++;
}

final _random = Random.secure();

String _randomHex(int bytes) =>
    List.generate(bytes, (_) => _random.nextInt(256))
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();

String _hashPassword(String password, String salt) =>
    sha256.convert(utf8.encode('$salt:$password')).toString();

Response _json(int status, Object body) => Response(
  status,
  body: jsonEncode(body),
  headers: {'Content-Type': 'application/json; charset=utf-8'},
);

Future<Map<String, dynamic>?> _readJsonBody(Request req) async {
  try {
    final text = await req.readAsString();
    if (text.trim().isEmpty) return {};
    final decoded = jsonDecode(text);
    return decoded is Map<String, dynamic> ? decoded : null;
  } catch (_) {
    return null;
  }
}

Middleware _corsMiddleware() {
  const corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Origin, Content-Type, Authorization',
  };
  return (Handler inner) {
    return (Request req) async {
      if (req.method == 'OPTIONS') {
        return Response.ok('', headers: corsHeaders);
      }
      final res = await inner(req);
      return res.change(headers: corsHeaders);
    };
  };
}

Handler createServerHandler({InMemoryStore? store}) {
  final db = store ?? InMemoryStore(storageFile: File('data.json'));
  final router = Router();

  router.get('/', (Request req) => _json(200, {'status': 'ok', 'app': 'Sparin'}));

  router.post('/register', (Request req) async {
    final body = await _readJsonBody(req);
    if (body == null) {
      return _json(400, {'message': 'Body JSON tidak valid'});
    }

    final name = (body['name'] ?? '').toString().trim();
    final phone = (body['phone'] ?? '').toString().trim();
    final email = (body['email'] ?? '').toString().trim().toLowerCase();
    final password = (body['password'] ?? '').toString();

    if (name.isEmpty || phone.isEmpty || email.isEmpty || password.length < 6) {
      return _json(400, {
        'message': 'Nama, nomor HP, email, dan kata sandi (min 6) wajib diisi',
      });
    }

    final exists = db.users.any((u) => u['email'] == email);
    if (exists) {
      return _json(409, {'message': 'Email sudah terdaftar'});
    }

    final salt = _randomHex(16);
    final user = {
      'id': db.users.length + 1,
      'name': name,
      'phone': phone,
      'email': email,
      'salt': salt,
      'password_hash': _hashPassword(password, salt),
    };
    db.users.add(user);
    db.save();

    return _json(201, {
      'token': _randomHex(24),
      'user': {'email': email, 'name': name, 'phone': phone},
    });
  });

  router.post('/login', (Request req) async {
    final body = await _readJsonBody(req);
    if (body == null) {
      return _json(400, {'message': 'Body JSON tidak valid'});
    }

    final email = (body['email'] ?? '').toString().trim().toLowerCase();
    final password = (body['password'] ?? '').toString();

    final user = db.users.cast<Map<String, dynamic>?>().firstWhere(
      (u) => u?['email'] == email,
      orElse: () => null,
    );

    if (user == null ||
        _hashPassword(password, user['salt'] as String) !=
            user['password_hash']) {
      return _json(401, {'message': 'Email atau kata sandi salah'});
    }

    return _json(200, {
      'token': _randomHex(24),
      'user': {
        'email': user['email'],
        'name': user['name'],
        'phone': user['phone'],
      },
    });
  });

  router.get('/activities', (Request req) => _json(200, db.activities));

  router.get('/activities/<id>', (Request req, String id) {
    final parsedId = int.tryParse(id);
    final item = db.activities.cast<Map<String, dynamic>?>().firstWhere(
      (a) => a?['activity_id'] == parsedId,
      orElse: () => null,
    );
    if (item == null) {
      return _json(404, {'message': 'Kegiatan tidak ditemukan'});
    }
    return _json(200, item);
  });

  router.post('/activities', (Request req) async {
    final body = await _readJsonBody(req);
    if (body == null) {
      return _json(400, {'message': 'Body JSON tidak valid'});
    }
    final title = (body['title'] ?? '').toString().trim();
    if (title.isEmpty) {
      return _json(400, {'message': 'Judul kegiatan wajib diisi'});
    }

    final created = {
      ...body,
      'activity_id': db.takeActivityId(),
      'title': title,
      'status': (body['status'] ?? 'Open').toString(),
    };
    db.activities.insert(0, created);
    db.save();
    return _json(201, created);
  });

  router.put('/activities/<id>', (Request req, String id) async {
    final parsedId = int.tryParse(id);
    final index = db.activities.indexWhere((a) => a['activity_id'] == parsedId);
    if (index == -1) {
      return _json(404, {'message': 'Kegiatan tidak ditemukan'});
    }

    final body = await _readJsonBody(req);
    if (body == null) {
      return _json(400, {'message': 'Body JSON tidak valid'});
    }

    final updated = {
      ...db.activities[index],
      ...body,
      'activity_id': parsedId,
    };
    db.activities[index] = updated;
    db.save();
    return _json(200, updated);
  });

  router.delete('/activities/<id>', (Request req, String id) {
    final parsedId = int.tryParse(id);
    final before = db.activities.length;
    db.activities.removeWhere((a) => a['activity_id'] == parsedId);
    if (db.activities.length == before) {
      return _json(404, {'message': 'Kegiatan tidak ditemukan'});
    }
    db.save();
    return _json(200, {'deleted': true});
  });

  return const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(_corsMiddleware())
      .addHandler(router.call);
}
