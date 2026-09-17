import 'package:go_router/go_router.dart';
import 'package:cropai/features/auth/screens/splash_screen.dart';
import 'package:cropai/features/auth/screens/onboarding_screen.dart';
import 'package:cropai/features/auth/screens/register_screen.dart';
import 'package:cropai/features/auth/screens/login_screen.dart';
import 'package:cropai/features/home/home_screen.dart';
import 'package:cropai/features/farm/screens/farm_list_screen.dart';
import 'package:cropai/features/soil/screens/soil_input_screen.dart';
import 'package:cropai/features/crop/screens/crop_selection_screen.dart';
import 'package:cropai/features/weather/screens/weather_screen.dart';
import 'package:cropai/features/prediction/screens/prediction_dashboard_screen.dart';
import 'package:cropai/features/prediction/screens/visualization_screen.dart';
import 'package:cropai/features/prediction/screens/reports_screen.dart';
import 'package:cropai/features/alerts/screens/alerts_screen.dart';
import 'package:cropai/features/satellite/screens/satellite_screen.dart';
import 'package:cropai/features/admin/screens/admin_dashboard_screen.dart';
import 'package:cropai/features/records/screens/records_screen.dart';
import 'package:cropai/features/profile/screens/profile_screen.dart';
import 'package:cropai/features/crop/screens/crop_health_screen.dart' as crop_health;
import 'package:cropai/features/prediction/screens/camera_screen.dart';
import 'package:cropai/features/vendor/screens/vendor_dashboard_screen.dart';
import 'package:cropai/features/common/screens/not_found_screen.dart';
import 'package:cropai/features/legal/screens/terms_conditions_screen.dart';
import 'package:cropai/features/legal/screens/privacy_policy_screen.dart';
import 'package:cropai/features/legal/screens/cookie_policy_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    errorBuilder: (ctx, state) => NotFoundScreen(
      uri: state.uri.toString(),
      errorMessage: state.error?.toString(),
    ),
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (ctx, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (ctx, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (ctx, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (ctx, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (ctx, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/farms',
        name: 'farms',
        builder: (ctx, state) => const FarmListScreen(),
      ),
      GoRoute(
        path: '/farm-setup',
        name: 'farm-setup',
        builder: (ctx, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return FarmSetupScreen(existingFarmId: extra?['farmId']);
        },
      ),
      GoRoute(
        path: '/soil-input',
        name: 'soil-input',
        builder: (ctx, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return SoilInputScreen(farmId: extra?['farmId'] ?? '');
        },
      ),
      GoRoute(
        path: '/crop-selection',
        name: 'crop-selection',
        builder: (ctx, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return CropSelectionScreen(farmId: extra?['farmId'] ?? '');
        },
      ),
      GoRoute(
        path: '/weather',
        name: 'weather',
        builder: (ctx, state) => const WeatherScreen(),
      ),
      GoRoute(
        path: '/prediction',
        name: 'prediction',
        builder: (ctx, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return PredictionDashboardScreen(
            farmId: extra?['farmId'] ?? '',
            cropId: extra?['cropId'] ?? 'wheat',
            cropName: extra?['cropName'] ?? 'Wheat',
          );
        },
      ),
      GoRoute(
        path: '/visualization',
        name: 'visualization',
        builder: (ctx, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return VisualizationScreen(predictionId: extra?['predictionId'] ?? '');
        },
      ),
      GoRoute(
        path: '/reports',
        name: 'reports',
        builder: (ctx, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: '/alerts',
        name: 'alerts',
        builder: (ctx, state) => const AlertsScreen(),
      ),
      GoRoute(
        path: '/satellite',
        name: 'satellite',
        builder: (ctx, state) => const SatelliteScreen(),
      ),
      GoRoute(
        path: '/admin',
        name: 'admin',
        builder: (ctx, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/records',
        name: 'records',
        builder: (ctx, state) => const RecordsScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (ctx, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/crop-health',
        name: 'crop-health',
        builder: (ctx, state) => const crop_health.CropHealthScreen(), 
      ),
      GoRoute(
        path: '/camera',
        name: 'camera',
        builder: (ctx, state) => const CameraScreen(),
      ),
      GoRoute(
        path: '/vendor',
        name: 'vendor',
        builder: (ctx, state) => const VendorDashboardScreen(),
      ),
      GoRoute(
        path: '/404',
        name: '404',
        builder: (ctx, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return NotFoundScreen(
            uri: extra?['uri'],
            errorMessage: extra?['errorMessage'],
          );
        },
      ),
      GoRoute(
        path: '/terms',
        name: 'terms',
        builder: (ctx, state) => const TermsConditionsScreen(),
      ),
      GoRoute(
        path: '/privacy',
        name: 'privacy',
        builder: (ctx, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: '/cookies',
        name: 'cookies',
        builder: (ctx, state) => const CookiePolicyScreen(),
      ),
    ],
  );
}
