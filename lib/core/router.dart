import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tailor_assistant/features/dashboard/presentation/dashboard_screen.dart';
import 'package:tailor_assistant/features/dashboard/presentation/home_screen.dart';
import 'package:tailor_assistant/features/customer/presentation/customer_list_screen.dart';
import 'package:tailor_assistant/features/customer/presentation/add_customer_screen.dart';
import 'package:tailor_assistant/features/customer/presentation/customer_details_screen.dart';
import 'package:tailor_assistant/features/jobs/presentation/job_list_screen.dart';
import 'package:tailor_assistant/features/jobs/presentation/add_job_screen.dart';
import 'package:tailor_assistant/features/jobs/presentation/job_details_screen.dart';
import 'package:tailor_assistant/features/gallery/presentation/gallery_screen.dart';
import 'package:tailor_assistant/features/settings/presentation/settings_screen.dart';
import 'package:tailor_assistant/features/settings/presentation/shop_branding_settings.dart';
import 'package:tailor_assistant/features/settings/presentation/ai_config_settings.dart';
import 'package:tailor_assistant/features/settings/presentation/api_keys_settings.dart';
import 'package:tailor_assistant/features/settings/presentation/database_settings.dart';
import 'package:tailor_assistant/features/settings/presentation/appearance_settings.dart';
import 'package:tailor_assistant/features/settings/presentation/notification_settings.dart';
import 'package:tailor_assistant/features/settings/presentation/business_hours_settings.dart';
import 'package:tailor_assistant/features/settings/presentation/default_pricing_settings.dart';
import 'package:tailor_assistant/features/inspiration/presentation/inspiration_screen.dart';
import 'package:tailor_assistant/features/onboarding/presentation/splash_screen.dart';
import 'package:tailor_assistant/features/onboarding/presentation/onboarding_screen.dart';
import 'package:tailor_assistant/features/auth/presentation/login_screen.dart';
import 'package:tailor_assistant/features/auth/presentation/register_screen.dart';
import 'package:tailor_assistant/features/auth/presentation/profile_setup_screen.dart';
import 'package:tailor_assistant/features/appointments/presentation/appointments_list_screen.dart';
import 'package:tailor_assistant/features/orders/presentation/orders_list_screen.dart';
import 'package:tailor_assistant/features/orders/presentation/order_details_screen.dart';
import 'package:tailor_assistant/features/quotes/presentation/quotes_list_screen.dart';
import 'package:tailor_assistant/features/quotes/presentation/quote_details_screen.dart';
import 'package:tailor_assistant/features/notifications/presentation/notifications_screen.dart';
import 'package:tailor_assistant/features/portfolio/presentation/portfolio_screen.dart';
import 'package:tailor_assistant/features/customer/presentation/customer_details_enhanced_screen.dart';
import 'package:tailor_assistant/features/customer_portal/presentation/my_orders_screen.dart';
import 'package:tailor_assistant/features/customer_portal/presentation/order_tracking_screen.dart';
import 'package:tailor_assistant/features/customer_portal/presentation/customer_profile_screen.dart';
import 'package:tailor_assistant/features/customer_portal/presentation/customer_dashboard_screen.dart';
import 'package:tailor_assistant/features/admin/presentation/send_notification_screen.dart';
import 'package:tailor_assistant/features/settings/presentation/fcm_token_screen.dart';
import 'package:tailor_assistant/features/ai_features/presentation/ai_fashion_advisor_screen.dart';
import 'package:tailor_assistant/features/ai_features/presentation/ai_funny_critique_screen.dart';
import 'package:tailor_assistant/features/ai_features/presentation/ai_copywriter_screen.dart';
import 'package:tailor_assistant/features/updates/presentation/app_update_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash', // Start with Splash
    routes: [
      // Auth & Onboarding Routes
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/profile-setup',
        builder: (context, state) {
          final userId = state.uri.queryParameters['userId'] ?? '';
          final email = state.uri.queryParameters['email'];
          return ProfileSetupScreen(userId: userId, email: email);
        },
      ),

      // Main App Shell
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => DashboardScreen(child: child),
        routes: [
          GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
          GoRoute(
            path: '/customers',
            builder: (context, state) => const CustomerListScreen(),
          ),
          GoRoute(
            path: '/jobs',
            builder: (context, state) => const JobListScreen(),
            routes: [
              GoRoute(
                path: 'add',
                builder: (context, state) => const AddJobScreen(),
              ),
              GoRoute(
                path: ':id',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) =>
                    JobDetailsScreen(jobId: state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: '/gallery',
            builder: (context, state) => const GalleryScreen(),
          ),
          GoRoute(
            path: '/inspiration',
            builder: (context, state) => const InspirationScreen(),
          ),
          GoRoute(
            path: '/appointments',
            builder: (context, state) => const AppointmentsListScreen(),
          ),
          GoRoute(
            path: '/orders',
            builder: (context, state) => const OrdersListScreen(),
          ),
          GoRoute(
            path: '/quotes',
            builder: (context, state) => const QuotesListScreen(),
          ),
          GoRoute(
            path: '/notifications',
            builder: (context, state) => const NotificationsScreen(),
          ),
          GoRoute(
            path: '/portfolio',
            builder: (context, state) => const PortfolioScreen(),
          ),
          GoRoute(
            path: '/add-customer',
            builder: (context, state) => const AddCustomerScreen(),
          ),
          // Customer Portal Routes
          GoRoute(
            path: '/my-orders',
            builder: (context, state) => const MyOrdersScreen(),
          ),
          GoRoute(
            path: '/customer-dashboard',
            builder: (context, state) => const CustomerDashboardScreen(),
          ),
          GoRoute(
            path: '/customer-profile',
            builder: (context, state) => const CustomerProfileScreen(),
          ),
          // AI Features Routes
          GoRoute(
            path: '/ai-fashion-advisor',
            builder: (context, state) => const AIFashionAdvisorScreen(),
          ),
          GoRoute(
            path: '/ai-funny-critique',
            builder: (context, state) => const AIFunnyCritiqueScreen(),
          ),
          GoRoute(
            path: '/ai-copywriter',
            builder: (context, state) => const AICopywriterScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
            routes: [
              GoRoute(
                path: 'branding',
                builder: (context, state) => const ShopBrandingSettings(),
              ),
              GoRoute(
                path: 'ai',
                builder: (context, state) => const AIConfigSettings(),
              ),
              GoRoute(
                path: 'api-keys',
                builder: (context, state) => const APIKeysSettings(),
              ),
              GoRoute(
                path: 'database',
                builder: (context, state) => const DatabaseSettings(),
              ),
              GoRoute(
                path: 'appearance',
                builder: (context, state) => const AppearanceSettings(),
              ),
              GoRoute(
                path: 'notifications',
                builder: (context, state) => const NotificationSettings(),
              ),
              GoRoute(
                path: 'business-hours',
                builder: (context, state) => const BusinessHoursSettings(),
              ),
              GoRoute(
                path: 'pricing',
                builder: (context, state) => const DefaultPricingSettings(),
              ),
              GoRoute(
                path: 'fcm-token',
                builder: (context, state) => const FcmTokenScreen(),
              ),
              GoRoute(
                path: 'updates',
                builder: (context, state) => const AppUpdateScreen(),
              ),
            ],
          ),
        ],
      ),

      // Admin Routes
      GoRoute(
        path: '/admin/send-notification',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SendNotificationScreen(),
      ),

      // Full Screen Routes
      GoRoute(
        path: '/customer/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final enhanced = state.uri.queryParameters['enhanced'];
          if (enhanced == 'true') {
            return CustomerDetailsEnhancedScreen(customerId: id);
          }
          return CustomerDetailsScreen(customerId: id);
        },
      ),
      GoRoute(
        path: '/order/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return OrderDetailsScreen(orderId: id);
        },
      ),
      GoRoute(
        path: '/quote/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return QuoteDetailsScreen(quoteId: id);
        },
      ),
      GoRoute(
        path: '/order-tracking/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return OrderTrackingScreen(orderId: id);
        },
      ),
    ],
  );
});
