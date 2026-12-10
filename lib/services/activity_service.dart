import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/activity.dart';

class ActivityService {
  final String baseUrl;

  ActivityService({required this.baseUrl});

  Future<Activity> createActivity(Activity activity) async {
    final uri = Uri.parse('$baseUrl/activities');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(activity.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final data = decoded['data'] is Map<String, dynamic>
            ? decoded['data'] as Map<String, dynamic>
            : decoded;
        return Activity.fromJson(data);
      }
      return activity;
    }

    throw Exception(
      'Failed to create activity (${response.statusCode}): ${response.body}',
    );
  }
}