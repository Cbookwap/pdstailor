import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tailor_assistant/core/services/supabase_service.dart';
import '../../domain/entities/notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../models/notification_model.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final Box<NotificationModel> _box;
  final SupabaseClient? _supabase;

  NotificationRepositoryImpl(this._box) : _supabase = SupabaseService().client;

  @override
  Future<List<AppNotification>> getNotifications() async {
    final localData = _box.values.map((e) => e.toEntity()).toList();
    localData.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _syncFromSupabase();
    return localData;
  }

  Future<void> _syncFromSupabase() async {
    if (_supabase == null) return;

    try {
      final response = await _supabase
          .from('notifications')
          .select()
          .order('created_at', ascending: false);
      final List<dynamic> data = response as List<dynamic>;

      for (var item in data) {
        final model = NotificationModel.fromJson(item);
        await _box.put(model.id, model);
      }
    } catch (e) {
      // Silent fail
    }
  }

  @override
  Future<AppNotification?> getNotification(String id) async {
    final model = _box.get(id);
    return model?.toEntity();
  }

  @override
  Future<void> saveNotification(AppNotification notification) async {
    final model = NotificationModel.fromEntity(notification);
    await _box.put(notification.id, model);

    if (_supabase != null) {
      try {
        await _supabase.from('notifications').upsert(model.toJson());
      } catch (e) {
        // Queue for sync
      }
    }
  }

  @override
  Future<void> deleteNotification(String id) async {
    await _box.delete(id);

    if (_supabase != null) {
      try {
        await _supabase.from('notifications').delete().eq('id', id);
      } catch (e) {
        // Queue for sync
      }
    }
  }

  @override
  Future<List<AppNotification>> getUnreadNotifications() async {
    return _box.values
        .where((e) => !e.isRead)
        .map((e) => e.toEntity())
        .toList();
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    final notification = await getNotification(notificationId);
    if (notification == null) return;

    final updated = notification.copyWith(isRead: true, readAt: DateTime.now());

    await saveNotification(updated);
  }

  @override
  Future<void> markAllAsRead() async {
    final unread = await getUnreadNotifications();
    for (var notification in unread) {
      await markAsRead(notification.id);
    }
  }

  @override
  Future<int> getUnreadCount() async {
    return _box.values.where((e) => !e.isRead).length;
  }
}
