import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/notification_model.dart';

abstract class NotificationRepository {
  Future<List<AppNotification>> fetchNotifications(String userId);
  Future<void> markAsRead(String notificationId);
}

class SupabaseNotificationRepository implements NotificationRepository {
  final SupabaseClient? _customClient;

  SupabaseNotificationRepository({SupabaseClient? client})
      : _customClient = client;

  SupabaseClient get _client => _customClient ?? Supabase.instance.client;

  @override
  Future<List<AppNotification>> fetchNotifications(String userId) async {
    try {
      final List<dynamic> rows = await _client
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return rows.map((r) => AppNotification.fromSupabase(r as Map<String, dynamic>)).toList();
    } catch (e) {
      debugPrint('SupabaseNotificationRepository fetchNotifications error: $e');
      return [];
    }
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    try {
      await _client
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notificationId);
    } catch (e) {
      debugPrint('SupabaseNotificationRepository markAsRead error: $e');
    }
  }
}
