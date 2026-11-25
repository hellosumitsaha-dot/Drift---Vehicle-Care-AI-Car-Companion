class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String type;
  final String? bookingId;
  final bool isRead;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.bookingId,
    this.isRead = false,
    required this.createdAt,
  });

  factory AppNotification.fromSupabase(Map<String, dynamic> row) {
    return AppNotification(
      id: row['id']?.toString() ?? '',
      userId: row['user_id']?.toString() ?? '',
      title: row['title']?.toString() ?? '',
      body: row['body']?.toString() ?? '',
      type: row['type']?.toString() ?? 'general',
      bookingId: row['booking_id']?.toString(),
      isRead: row['is_read'] == true,
      createdAt: DateTime.tryParse(row['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
