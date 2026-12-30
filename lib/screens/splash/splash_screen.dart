import 'package:flutter/material.dart';
import 'dart:async';
import '../../core/constants/app_colors.dart';
import '../../core/session/app_session.dart';
import '../../services/attendance_service.dart';
import '../../services/customer_portal_service.dart';
import '../attendance/attendance_screen.dart';
import '../home/home_screen.dart';
import '../auth/login_screen.dart';
import '../installment/customer_ledger_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();

    Timer(const Duration(seconds: 3), () {
      _navigateNext();
    });
  }

  /// If this phone already has a customer's ledger QR saved (see
  /// [CustomerPortalService]), skip Login entirely and go straight to
  /// their ledger — that's the whole point of the customer QR flow:
  /// scan once, never see the staff login screen again. Otherwise fall
  /// back to the normal staff Login screen.
  Future<void> _navigateNext() async {
    final savedLedgerUrl = await CustomerPortalService.getSavedLedgerUrl();

    if (!mounted) return;

    Widget target;
    if (savedLedgerUrl != null) {
      target = CustomerLedgerScreen(url: savedLedgerUrl, isPortalMode: true);
    } else {
      // Auto-login if a valid staff session is saved on this device
      final hasSession = await AppSession.loadSavedSession();
      if (hasSession) {
        try {
          await AttendanceService.fetchStatus();
          AttendanceService.startLiveLocationLoop();
          target = AppSession.attendanceLocked
              ? const AttendanceScreen(isMandatoryLock: true)
              : const HomeScreen();
        } catch (_) {
          await AppSession.clearPersistedSession();
          target = const LoginScreen();
        }
      } else {
        target = const LoginScreen();
      }
    }

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => target,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navyDark,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Opacity(
              opacity: _fadeAnimation.value,
              child: Transform.scale(
                scale: _scaleAnimation.value,
                child: child,
              ),
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gold.withOpacity(0.25),
                      blurRadius: 24,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 220,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                "POS Admin Panel",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 13,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}