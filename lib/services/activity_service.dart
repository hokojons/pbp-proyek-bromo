import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/activity.dart';

class ActivityService {
  final String baseUrl;

  ActivityService({
    this.baseUrl = const String.fromEnvironment('API_BASE_URL'),
  });

  static final ValueNotifier<int> refreshNotifier = ValueNotifier<int>(0);

  // shortcut: data lokal sementara saat API_BASE_URL kosong, hapus saat backend siap.
  static final List<Activity> _mockData = [
    Activity(
      activityId: 1,
      title: 'Sparing Voli Akhir Pekan',
      sportCategory: 'Volleyball',
      venueLocation: 'GOR Bromo',
      schedule: DateTime(2026, 12, 12, 16, 0),
      slotQuota: 12,
      requirements: 'Minimal 6 pemain, level menengah',
      status: 'Open',
    ),
    Activity(
      activityId: 2,
      title: 'Basket 5v5 Malam',
      sportCategory: 'Basketball',
      venueLocation: 'Lapangan Kampus',
      schedule: DateTime(2026, 12, 13, 19, 30),
      slotQuota: 10,
      requirements: 'Bawa jersey terang & gelap',
      status: 'Open',
    ),
    Activity(
      activityId: 3,
      title: 'Voli Santai Jumat Sore',
      sportCategory: 'Volleyball',
      venueLocation: 'Lapangan Cempaka',
      schedule: DateTime(2026, 12, 11, 17, 0),
      slotQuota: 12,
      requirements: 'Terbuka untuk pemula',
      status: 'Full',
    ),
  ];

  Future<List<Activity>> fetchActivities() async {
    if (baseUrl.isEmpty) return List<Activity>.unmodifiable(_mockData);

    final response = await http
        .get(Uri.parse('$baseUrl/activities'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Failed to load activities (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body);
    final List<dynamic> list =
        decoded is List ? decoded : (decoded['data'] as List<dynamic>? ?? []);
    return list
        .map((item) => Activity.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Activity> fetchActivityById(int id) async {
    if (baseUrl.isEmpty) {
      return _mockData.firstWhere(
        (item) => item.activityId == id,
        orElse: () => throw Exception('Activity not found'),
      );
    }

    final response = await http
        .get(Uri.parse('$baseUrl/activities/$id'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Failed to load activity (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final data = decoded['data'] is Map<String, dynamic>
        ? decoded['data'] as Map<String, dynamic>
        : decoded;
    return Activity.fromJson(data);
  }

  Future<Activity> createActivity(Activity activity) async {
    if (baseUrl.isEmpty) {
      final created = Activity(
        activityId: DateTime.now().millisecondsSinceEpoch,
        userId: activity.userId,
        title: activity.title,
        sportCategory: activity.sportCategory,
        venueLocation: activity.venueLocation,
        schedule: activity.schedule,
        slotQuota: activity.slotQuota,
        requirements: activity.requirements,
        venuePhotoUrl: activity.venuePhotoUrl,
        status: activity.status,
      );
      _mockData.insert(0, created);
      refreshNotifier.value++;
      return created;
    }

    final uri = Uri.parse('$baseUrl/activities');
    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(activity.toJson()),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200 || response.statusCode == 201) {
      final decoded = jsonDecode(response.body);
      final created = decoded is Map<String, dynamic>
          ? Activity.fromJson(
              decoded['data'] is Map<String, dynamic>
                  ? decoded['data'] as Map<String, dynamic>
                  : decoded,
            )
          : activity;
      refreshNotifier.value++;
      return created;
    }

    throw Exception(
      'Failed to create activity (${response.statusCode}):${response.body}',
    );
  }

  Future<Activity> updateActivity(Activity activity) async {
    if (activity.activityId == null) {
      throw Exception('Cannot update activity without activityId.');
    }

    if (baseUrl.isEmpty) {
      final index = _mockData.indexWhere(
        (item) => item.activityId == activity.activityId,
      );
      if (index != -1) {
        _mockData[index] = activity;
      }
      refreshNotifier.value++;
      return activity;
    }

    final uri = Uri.parse('$baseUrl/activities/${activity.activityId}');
    final response = await http
        .put(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(activity.toJson()),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200 || response.statusCode == 201) {
      final decoded = jsonDecode(response.body);
      final updated = decoded is Map<String, dynamic>
          ? Activity.fromJson(
              decoded['data'] is Map<String, dynamic>
                  ? decoded['data'] as Map<String, dynamic>
                  : decoded,
            )
          : activity;
      refreshNotifier.value++;
      return updated;
    }

    throw Exception(
      'Failed to update activity (${response.statusCode}):${response.body}',
    );
  }
}