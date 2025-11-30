import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/customer/data/models/customer_model.dart';
import '../../features/customer/data/models/measurement_model.dart';
import '../../features/jobs/data/models/job_model.dart';
import '../../features/gallery/data/models/gallery_item_model.dart';
import '../../features/orders/data/models/order_model.dart';
import '../../features/appointments/data/models/appointment_model.dart';
import '../../features/payments/data/models/payment_model.dart';
import '../../features/quotes/data/models/quote_model.dart';
import '../../features/notifications/data/models/notification_model.dart';
import '../../features/portfolio/data/models/portfolio_item_model.dart';
import '../../features/auth/data/models/user_profile_model.dart';

class StorageService {
  static Future<void> init() async {
    await Hive.initFlutter();

    // Register Adapters - Existing
    Hive.registerAdapter(MeasurementModelAdapter());
    Hive.registerAdapter(CustomerModelAdapter());
    Hive.registerAdapter(JobModelAdapter());
    Hive.registerAdapter(GalleryItemModelAdapter());

    // Register Adapters - New Features
    Hive.registerAdapter(OrderModelAdapter());
    Hive.registerAdapter(AppointmentModelAdapter());
    Hive.registerAdapter(PaymentModelAdapter());
    Hive.registerAdapter(QuoteModelAdapter());
    Hive.registerAdapter(NotificationModelAdapter());
    Hive.registerAdapter(PortfolioItemModelAdapter());
    Hive.registerAdapter(UserProfileModelAdapter());

    // Open core boxes - Existing
    await Hive.openBox<CustomerModel>('customers');
    await Hive.openBox<JobModel>('jobs');
    await Hive.openBox<GalleryItemModel>('gallery');
    await Hive.openBox('settings');

    // Open new feature boxes
    await Hive.openBox<OrderModel>('orders');
    await Hive.openBox<AppointmentModel>('appointments');
    await Hive.openBox<PaymentModel>('payments');
    await Hive.openBox<QuoteModel>('quotes');
    await Hive.openBox<NotificationModel>('notifications');
    await Hive.openBox<PortfolioItemModel>('portfolio');
    await Hive.openBox<UserProfileModel>('user_profile');
  }
}

final storageServiceProvider = Provider((ref) => StorageService());

final customerBoxProvider = Provider<Box<CustomerModel>>((ref) {
  return Hive.box<CustomerModel>('customers');
});

final jobBoxProvider = Provider<Box<JobModel>>((ref) {
  return Hive.box<JobModel>('jobs');
});

final galleryBoxProvider = Provider<Box<GalleryItemModel>>((ref) {
  return Hive.box<GalleryItemModel>('gallery');
});

// New Feature Box Providers
final orderBoxProvider = Provider<Box<OrderModel>>((ref) {
  return Hive.box<OrderModel>('orders');
});

final appointmentBoxProvider = Provider<Box<AppointmentModel>>((ref) {
  return Hive.box<AppointmentModel>('appointments');
});

final paymentBoxProvider = Provider<Box<PaymentModel>>((ref) {
  return Hive.box<PaymentModel>('payments');
});

final quoteBoxProvider = Provider<Box<QuoteModel>>((ref) {
  return Hive.box<QuoteModel>('quotes');
});

final notificationBoxProvider = Provider<Box<NotificationModel>>((ref) {
  return Hive.box<NotificationModel>('notifications');
});

final portfolioBoxProvider = Provider<Box<PortfolioItemModel>>((ref) {
  return Hive.box<PortfolioItemModel>('portfolio');
});

final userProfileBoxProvider = Provider<Box<UserProfileModel>>((ref) {
  return Hive.box<UserProfileModel>('user_profile');
});
