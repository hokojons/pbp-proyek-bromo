class Activity {
  final int? activityId;
  final int? userId;
  final String title;
  final String sportCategory; // "Volleyball" or "Basketball"
  final String venueLocation;
  final DateTime schedule;
  final int slotQuota;
  final String requirements;
  final String? venuePhotoUrl;
  final String status; // "Open" | "Full" | "Completed"

  const Activity({
    this.activityId,
    this.userId,
    required this.title,
    required this.sportCategory,
    required this.venueLocation,
    required this.schedule,
    required this.slotQuota,
    this.requirements = '',
    this.venuePhotoUrl,
    this.status = 'Open',
  });

  Map<String, dynamic> toJson() {
    return {
      if (userId != null) 'user_id': userId,
      'title': title,
      'sport_category': sportCategory,
      'venue_location': venueLocation,
      'schedule': schedule.toIso8601String(),
      'slot_quota': slotQuota,
      'requirements': requirements,
      if (venuePhotoUrl != null) 'venue_photo_url': venuePhotoUrl,
      'status': status,
    };
  }

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      activityId: json['activity_id'] as int?,
      userId: json['user_id'] as int?,
      title: (json['title'] ?? '') as String,
      sportCategory: (json['sport_category'] ?? 'Volleyball') as String,
      venueLocation: (json['venue_location'] ?? '') as String,
      schedule:
          DateTime.tryParse((json['schedule'] ?? '').toString()) ?? DateTime.now(),
      slotQuota: (json['slot_quota'] ?? 1) as int,
      requirements: (json['requirements'] ?? '') as String,
      venuePhotoUrl: json['venue_photo_url'] as String?,
      status: (json['status'] ?? 'Open') as String,
    );
  }
}