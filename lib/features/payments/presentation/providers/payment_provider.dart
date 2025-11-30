import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tailor_assistant/core/services/storage_service.dart';
import '../../data/repositories/payment_repository_impl.dart';
import '../../domain/entities/payment.dart';
import '../../domain/repositories/payment_repository.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  final box = ref.watch(paymentBoxProvider);
  return PaymentRepositoryImpl(box);
});

final paymentListProvider =
    StateNotifierProvider<PaymentListController, AsyncValue<List<Payment>>>((
      ref,
    ) {
      final repository = ref.watch(paymentRepositoryProvider);
      return PaymentListController(repository);
    });

class PaymentListController extends StateNotifier<AsyncValue<List<Payment>>> {
  final PaymentRepository _repository;

  PaymentListController(this._repository) : super(const AsyncValue.loading()) {
    loadPayments();
  }

  Future<void> loadPayments() async {
    try {
      final payments = await _repository.getPayments();
      state = AsyncValue.data(payments);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addPayment(Payment payment) async {
    try {
      await _repository.savePayment(payment);
      await loadPayments();
    } catch (e) {
      rethrow;
    }
  }
}
