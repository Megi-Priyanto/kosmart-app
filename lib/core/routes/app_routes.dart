import 'package:flutter/material.dart';
import '../../features/booking/screens/booking_create_screen.dart';
import '../../features/booking/screens/booking_status_screen.dart';
import '../../features/booking/screens/booking_success_screen.dart';
import '../../features/booking/screens/booking_cancel_status_screen.dart';
import '../../features/rooms/screens/rooms_screen.dart';
import '../../features/rooms/screens/room_detail_screen.dart';

/// Semua named route yang membutuhkan arguments didaftarkan di sini.
/// Dipasang ke MaterialApp via: onGenerateRoute: AppRoutes.onGenerateRoute
class AppRoutes {
  AppRoutes._();

  // ── Nama-nama route ──────────────────────────────────────
  static const String rooms               = '/rooms';
  static const String roomDetail          = '/rooms/detail';
  static const String bookingCreate       = '/booking/create';
  static const String bookingStatus       = '/booking/status';
  static const String bookingSuccess      = '/booking/success';
  static const String bookingCancelStatus = '/booking/cancel-status';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {

      // ── /rooms ───────────────────────────────────────────
      // Navigator.pushNamed(context, '/rooms',
      //     arguments: {'tempat_kos_id': kos['id']})
      case rooms:
        final args  = settings.arguments as Map<String, dynamic>?;
        final kosId = args?['tempat_kos_id'];
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => RoomsScreen(
            tempatKosId: kosId is int
                ? kosId
                : int.tryParse('${kosId ?? ''}'),
          ),
        );

      // ── /rooms/detail ────────────────────────────────────
      // Navigator.pushNamed(context, '/rooms/detail',
      //     arguments: roomData)
      case roomDetail:
        final room = settings.arguments as Map<String, dynamic>;
        return _slide(RoomDetailScreen(room: room), settings);

      // ── /booking/create ──────────────────────────────────
      // Navigator.pushNamed(context, '/booking/create',
      //     arguments: roomData)
      case bookingCreate:
        final room = settings.arguments as Map<String, dynamic>;
        return _slide(BookingCreateScreen(room: room), settings);

      // ── /booking/status ──────────────────────────────────
      // Navigator.pushNamed(context, '/booking/status',
      //     arguments: rentData)
      case bookingStatus:
        final rent = settings.arguments as Map<String, dynamic>;
        return _slide(BookingStatusScreen(rent: rent), settings);

      // ── /booking/success ─────────────────────────────────
      // Navigator.pushNamed(context, '/booking/success',
      //     arguments: 'user@email.com')   // email optional
      case bookingSuccess:
        final email = settings.arguments as String?;
        return _slide(BookingSuccessScreen(userEmail: email), settings);

      // ── /booking/cancel-status ───────────────────────────
      // Navigator.pushNamed(context, '/booking/cancel-status',
      //     arguments: cancelBookingData)
      case bookingCancelStatus:
        final cancel = settings.arguments as Map<String, dynamic>;
        return _slide(BookingCancelStatusScreen(cancelBooking: cancel), settings);

      // Route tidak dikenal — kembalikan null agar Flutter
      // lanjut ke routes: {} yang didefinisikan di MaterialApp
      default:
        return null;
    }
  }

  /// Transisi slide horizontal (feel mobile yang natural)
  static PageRouteBuilder _slide(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      transitionsBuilder: (_, animation, __, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          )),
          child: child,
        );
      },
    );
  }
}