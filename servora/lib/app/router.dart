import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/addresses/domain/address.dart';
import '../features/addresses/presentation/screens/address_form_screen.dart';
import '../features/addresses/presentation/screens/addresses_screen.dart';
import '../features/auth/presentation/providers/auth_providers.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/otp_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/booking/domain/booking.dart';
import '../features/booking/presentation/screens/booking_detail_screen.dart';
import '../features/booking/presentation/screens/booking_screen.dart';
import '../features/booking/presentation/screens/booking_success_screen.dart';
import '../features/booking/presentation/screens/bookings_screen.dart';
import '../features/catalog/domain/service.dart';
import '../features/customer/presentation/customer_shell.dart';
import '../features/customer/presentation/screens/category_screen.dart';
import '../features/customer/presentation/screens/favourites_screen.dart';
import '../features/customer/presentation/screens/help_screen.dart';
import '../features/customer/presentation/screens/location_picker_screen.dart';
import '../features/customer/presentation/screens/reviews_screen.dart';
import '../features/customer/presentation/screens/search_screen.dart';
import '../features/customer/presentation/screens/service_detail_screen.dart';
import '../features/notifications/presentation/screens/notifications_screen.dart';
import '../features/payments/presentation/screens/payments_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref
    ..onDispose(refresh.dispose)
    ..listen(authStateProvider, (_, __) => refresh.value++);

  return GoRouter(
    initialLocation: '/welcome',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final user = auth.value;
      final location = state.uri.path;

      if (auth.isLoading) return null;

      const publicPaths = {'/welcome', '/login', '/otp', '/register'};

      if (user == null) {
        return publicPaths.contains(location) ? null : '/welcome';
      }
      // Logged-in users skip auth screens.
      if (publicPaths.contains(location)) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(
        path: '/otp',
        builder: (_, state) => OtpScreen(
          phone: state.uri.queryParameters['phone'] ?? '',
        ),
      ),
      GoRoute(
          path: '/register', builder: (_, __) => const RegisterScreen()),

      // Authenticated area
      GoRoute(path: '/home', builder: (_, __) => const CustomerShell()),
      ShellRoute(
        builder: (_, __, child) => child,
        routes: [
          GoRoute(
              path: '/search',
              builder: (_, state) => SearchScreen(
                  initialQuery:
                      state.uri.queryParameters['q'] ?? '')),
          GoRoute(
              path: '/category/:id',
              builder: (_, state) => CategoryScreen(
                    categoryId: state.pathParameters['id']!,
                    name: state.uri.queryParameters['name'],
                  )),
          GoRoute(
              path: '/service/:id',
              builder: (_, state) => ServiceDetailScreen(
                  serviceId: state.pathParameters['id']!)),
          GoRoute(
              path: '/booking/:serviceId',
              builder: (_, state) => BookingScreen(
                  serviceId: state.pathParameters['serviceId']!)),
          GoRoute(
              path: '/bookings',
              builder: (_, __) => const BookingsScreen()),
          GoRoute(
              path: '/bookings/:id',
              builder: (_, state) => BookingDetailScreen(
                  bookingId: state.pathParameters['id']!)),
          GoRoute(
            path: '/booking-success',
            builder: (_, state) {
              final extra = state.extra;
              if (extra is Map) {
                return BookingSuccessScreen(
                  booking: extra['booking'] as Booking,
                  service: extra['service'] as ServiceDetail?,
                );
              }
              // Pay-now flow from booking detail passes a Booking directly.
              return BookingSuccessScreen(
                  booking: extra! as Booking);
            },
          ),
          GoRoute(
              path: '/booking-success-pay',
              builder: (_, state) => BookingSuccessScreen(
                  booking: state.extra! as Booking)),
          GoRoute(
              path: '/location-picker',
              builder: (_, __) => const LocationPickerScreen()),
          GoRoute(
              path: '/addresses',
              builder: (_, __) => const AddressesScreen()),
          GoRoute(
            path: '/addresses/new',
            builder: (_, __) => const AddressFormScreen(),
          ),
          GoRoute(
            path: '/addresses/:id/edit',
            builder: (_, state) => AddressFormScreen(
                address: state.extra as Address?),
          ),
          GoRoute(
              path: '/payments',
              builder: (_, __) => const PaymentsScreen()),
          GoRoute(
              path: '/notifications',
              builder: (_, __) => const NotificationsScreen()),
          GoRoute(
              path: '/favourites',
              builder: (_, __) => const FavouritesScreen()),
          GoRoute(
              path: '/reviews',
              builder: (_, __) => const ReviewsScreen()),
          GoRoute(
              path: '/help', builder: (_, __) => const HelpScreen()),
        ],
      ),
    ],
  );
});


