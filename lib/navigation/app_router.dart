
import 'package:go_router/go_router.dart';
import 'package:myapp/features/auth/presentation/providers/auth_provider.dart';
import 'package:myapp/features/auth/presentation/screens/login_screen.dart';
import 'package:myapp/features/auth/presentation/screens/signup_screen.dart';
import 'package:myapp/features/booking/presentation/screens/booking_screen.dart';
import 'package:myapp/features/delivery/presentation/screens/delivery_home_screen.dart';
import 'package:myapp/features/delivery/presentation/screens/delivery_signup_screen.dart';
import 'package:myapp/features/home/presentation/screens/home_screen.dart';
import 'package:myapp/features/payment/presentation/screens/payment_screen.dart';
import 'package:myapp/features/tracking/presentation/screens/tracking_screen.dart';
import 'package:myapp/shared_widgets/loading_screen.dart';

class AppRouter {
  final AuthProvider authProvider;
  late final GoRouter router;

  AppRouter(this.authProvider) {
    router = GoRouter(
      refreshListenable: authProvider,
      initialLocation: '/login',
      routes: [
        GoRoute(
          path: '/loading',
          builder: (context, state) => const LoadingScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/signup',
          builder: (context, state) => const SignupScreen(),
        ),
        GoRoute(
          path: '/delivery-signup',
          builder: (context, state) => const DeliverySignupScreen(),
        ),
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/delivery-home',
          builder: (context, state) => const DeliveryHomeScreen(),
        ),
        GoRoute(
          path: '/booking',
          builder: (context, state) => const BookingScreen(),
        ),
        GoRoute(
          path: '/payment',
          builder: (context, state) {
            final bookingDetails = state.extra as Map<String, dynamic>? ?? {};
            return PaymentScreen(bookingDetails: bookingDetails);
          },
        ),
        GoRoute(
          path: '/tracking',
          builder: (context, state) => const TrackingScreen(),
        ),
      ],
      redirect: (context, state) {
        final authState = authProvider.authState;

        final onLoginPage = state.matchedLocation == '/login';
        final onSignupPage = state.matchedLocation == '/signup';
        final onDeliverySignupPage =
            state.matchedLocation == '/delivery-signup';

        if (authState is AuthLoading) {
          return '/loading';
        }

        if (authState is Unauthenticated) {
          if (onLoginPage || onSignupPage || onDeliverySignupPage) return null;
          return '/login';
        }

        if (authState is Authenticated) {
          if (onLoginPage || onSignupPage || onDeliverySignupPage) {
            if (authState.user.role == 'delivery') {
              return '/delivery-home';
            }
            return '/';
          }
        }

        return null;
      },
    );
  }
}
