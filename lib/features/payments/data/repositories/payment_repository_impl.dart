import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tailor_assistant/core/services/supabase_service.dart';
import '../../domain/entities/payment.dart';
import '../../domain/repositories/payment_repository.dart';
import '../models/payment_model.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  final Box<PaymentModel> _box;
  final SupabaseClient? _supabase;

  PaymentRepositoryImpl(this._box) : _supabase = SupabaseService().client;

  @override
  Future<List<Payment>> getPayments() async {
    final localData = _box.values.map((e) => e.toEntity()).toList();
    _syncFromSupabase();
    return localData;
  }

  Future<void> _syncFromSupabase() async {
    if (_supabase == null) return;

    try {
      final response = await _supabase.from('payments').select();
      final List<dynamic> data = response as List<dynamic>;

      for (var item in data) {
        final model = PaymentModel.fromJson(item);
        await _box.put(model.id, model);
      }
    } catch (e) {
      // Silent fail
    }
  }

  @override
  Future<Payment?> getPayment(String id) async {
    final model = _box.get(id);
    return model?.toEntity();
  }

  @override
  Future<void> savePayment(Payment payment) async {
    final model = PaymentModel.fromEntity(payment);
    await _box.put(payment.id, model);

    if (_supabase != null) {
      try {
        await _supabase.from('payments').upsert(model.toJson());
      } catch (e) {
        // Queue for sync
      }
    }
  }

  @override
  Future<void> deletePayment(String id) async {
    await _box.delete(id);

    if (_supabase != null) {
      try {
        await _supabase.from('payments').delete().eq('id', id);
      } catch (e) {
        // Queue for sync
      }
    }
  }

  @override
  Future<List<Payment>> getPaymentsByOrder(String orderId) async {
    return _box.values
        .where((e) => e.orderId == orderId)
        .map((e) => e.toEntity())
        .toList();
  }

  @override
  Future<List<Payment>> getPaymentsByCustomer(String customerId) async {
    return _box.values
        .where((e) => e.customerId == customerId)
        .map((e) => e.toEntity())
        .toList();
  }

  @override
  Future<double> getTotalRevenue() async {
    final total = _box.values
        .where((e) => e.status == 'completed')
        .fold<double>(0.0, (sum, payment) => sum + payment.amount);
    return total;
  }

  @override
  Future<double> getRevenueByDateRange(DateTime start, DateTime end) async {
    final total = _box.values
        .where(
          (e) =>
              e.status == 'completed' &&
              e.paidAt.isAfter(start) &&
              e.paidAt.isBefore(end),
        )
        .fold<double>(0.0, (sum, payment) => sum + payment.amount);
    return total;
  }
}
